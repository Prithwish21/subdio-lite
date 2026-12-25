; Makes the setup file of Subdio Lite. It installs for the signed-in user only, so it
; needs no administrator. window.dll shows what happens; /S keeps it out of sight, and /D=folder at the end chooses another folder.

Unicode true
SetCompressor /SOLID lzma
!addplugindir /x86-unicode "build"
!include "LogicLib.nsh"

!define /ifndef NAME "Subdio Lite"
!define EXE "subdio-lite.exe"
!define /ifndef DATA "app.subdio.lite"
!define /ifndef FILES "..\build"
!define TAKES "0.2 MB"
!define ICON "..\app.ico"

!getdllversion "${FILES}\${EXE}" V
!define VERSION "${V1}.${V2}.${V3}"
!define LISTED "Software\Microsoft\Windows\CurrentVersion\Uninstall\${NAME}"
!define AT_SIGN_IN "Software\Microsoft\Windows\CurrentVersion\Run"

Name "${NAME}"
!searchreplace FILE_NAME "${NAME}" " " "_"
OutFile "build\${FILE_NAME}_setup.exe" ; Without the version, so that links to the latest one keep working.
InstallDir "$LOCALAPPDATA\${NAME}"
InstallDirRegKey HKCU "${LISTED}" "InstallLocation" ; Where it is already.
RequestExecutionLevel user
ManifestSupportedOS all
ManifestDPIAware true
Icon "${ICON}"
UninstallIcon "${ICON}"
BrandingText " "
ShowInstDetails nevershow
ShowUninstDetails nevershow
AutoCloseWindow true
VIProductVersion "${VERSION}.0"
VIAddVersionKey "ProductName" "${NAME}"
VIAddVersionKey "FileDescription" "${NAME} setup"
VIAddVersionKey "FileVersion" "${VERSION}"
VIAddVersionKey "ProductVersion" "${VERSION}"
VIAddVersionKey "LegalCopyright" " "

Var Old  ; The version that is installed already, or nothing.
Var Icon ; Whether to put an icon on the desktop.
Var Data ; Whether to remove the user's data as well.

!macro CLOSE_APP
    ${If} ${FileExists} "$INSTDIR\${EXE}"
        ExecWait '"$INSTDIR\${EXE}" --quit' ; Returns once the running one has ended.
    ${EndIf}
!macroend

Function .onInit
    ReadRegStr $Old HKCU "${LISTED}" "DisplayVersion"
    StrCpy $Icon 1
    ${If} $Old != ""
    ${AndIfNot} ${FileExists} "$DESKTOP\${NAME}.lnk"
        StrCpy $Icon 0 ; Whoever has removed the icon doesn't want it back.
    ${EndIf}
    ${If} ${Silent}
        Return
    ${EndIf}

    window::open "${NAME} setup" 42 100
    ${If} $Old == ""
        window::ask "${NAME}" "Version ${VERSION}, ${TAKES}, installed just for you." "Icon on the desktop" $Icon "Install"
    ${ElseIf} $Old == "${VERSION}"
        window::ask "${NAME}" "Version ${VERSION} is already here. Installing it again repairs it, and your settings stay." "Icon on the desktop" $Icon "Install again"
    ${Else}
        window::ask "${NAME} ${VERSION}" "You have version $Old. Your settings and readings stay." "Icon on the desktop" $Icon "Update"
    ${EndIf}
    Pop $Icon
    ${If} $Icon == "closed"
        window::close
        Quit
    ${EndIf}
    window::work "Installing"
    SetSilent silent ; From here on the window shows how far it is.
FunctionEnd

Section "Files" FILES_SECTION
    ${Do}
        window::progress 20
        !insertmacro CLOSE_APP
        SetOutPath "$INSTDIR"
        SetOverwrite try
        ClearErrors
        File "${FILES}\${EXE}"
        ${IfNot} ${Errors}
            ${ExitDo}
        ${EndIf}
        window::progress 0
        window::ask "That didn't work" "A file in $INSTDIR couldn't be replaced. Close ${NAME} and try again." "" 0 "Try again"
        Pop $0
        ${If} $0 == "closed"
            window::close
            SetErrorLevel 1
            Quit
        ${EndIf}
        window::work "Installing"
    ${Loop}
    window::progress 60
    WriteUninstaller "$INSTDIR\uninstall.exe"
    CreateShortcut "$SMPROGRAMS\${NAME}.lnk" "$INSTDIR\${EXE}"
    ${If} $Icon == 1
        CreateShortcut "$DESKTOP\${NAME}.lnk" "$INSTDIR\${EXE}"
    ${EndIf}
    window::progress 80
    WriteRegStr HKCU "${LISTED}" "DisplayName" "${NAME}"
    WriteRegStr HKCU "${LISTED}" "DisplayVersion" "${VERSION}"
    WriteRegStr HKCU "${LISTED}" "DisplayIcon" "$INSTDIR\${EXE}"
    WriteRegStr HKCU "${LISTED}" "Publisher" "Subdio"
    WriteRegStr HKCU "${LISTED}" "InstallLocation" "$INSTDIR"
    WriteRegStr HKCU "${LISTED}" "UninstallString" '"$INSTDIR\uninstall.exe"'
    WriteRegStr HKCU "${LISTED}" "QuietUninstallString" '"$INSTDIR\uninstall.exe" /S'
    SectionGetSize ${FILES_SECTION} $0
    WriteRegDWORD HKCU "${LISTED}" "EstimatedSize" $0
    WriteRegDWORD HKCU "${LISTED}" "NoModify" 1
    WriteRegDWORD HKCU "${LISTED}" "NoRepair" 1
    window::progress 100
    window::ask "${NAME} is ready" "You also find it in the Start menu." "" 0 "Open ${NAME}"
    Pop $0
    window::close
    ${If} $0 != "closed"
        SetOutPath "$INSTDIR"
        Exec '"$INSTDIR\${EXE}"'
    ${EndIf}
SectionEnd

Function un.onInit
    StrCpy $Data 0
    ${If} ${Silent}
        Return
    ${EndIf}
    window::open "Remove ${NAME}" 100 0
    window::ask "Remove ${NAME}?" "The program and its icons will be removed." "My name, key and readings too" 0 "Remove"
    Pop $Data
    ${If} $Data == "closed"
        window::close
        Quit
    ${EndIf}
    window::work "Removing"
    SetSilent silent
FunctionEnd

Section Uninstall
    window::progress 20
    !insertmacro CLOSE_APP
    Delete "$INSTDIR\${EXE}"
    Delete "$INSTDIR\uninstall.exe"
    RMDir "$INSTDIR"
    window::progress 60
    Delete "$SMPROGRAMS\${NAME}.lnk"
    Delete "$DESKTOP\${NAME}.lnk"
    DeleteRegValue HKCU "${AT_SIGN_IN}" "${NAME}"
    DeleteRegKey HKCU "${LISTED}"
    ${If} $Data == 1
        Delete "$APPDATA\${DATA}\*.txt"
        Delete "$APPDATA\${DATA}\new.tmp"
        RMDir "$APPDATA\${DATA}"
        StrCpy $1 "Nothing of it is left on this PC."
    ${Else}
        StrCpy $1 "Your settings are still here, in case you come back."
    ${EndIf}
    window::progress 100
    window::ask "${NAME} is gone" $1 "" 0 "Close"
    Pop $0
    window::close
SectionEnd

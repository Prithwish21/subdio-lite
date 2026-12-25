# Subdio Lite

A quiet weather app for old and slow PCs. It shows live readings from ground stations across India, in one 200 KB file that needs nothing else.

**[Download Subdio_Lite_setup.exe](https://github.com/Prithwish21/subdio-lite/releases/latest/download/Subdio_Lite_setup.exe)**, or see [subdio.gt.tc](https://subdio.gt.tc/lite/). It installs for your user only and needs no administrator rights. It isn't signed, so Windows may ask before it opens it.

It is the small version of [Subdio](https://github.com/Prithwish21/subdio), which has a moving sky and a map as well.

## What it does

- Shows temperature, humidity, wind and rain from the [Weather Union](https://www.weatherunion.com/) station that covers your place.
- Finds your place by name, and forgives small typos.
- Keeps your last 24 hours to look back at.
- Tells you about rain, heat, cold and strong wind, at the levels you choose.
- Has six themes.

With alerts on it waits in the tray and checks twice an hour. With alerts off, closing the window ends it. If the full Subdio is on the same PC, Lite offers to use its name, key and place.

| | |
| --- | --- |
| Memory with the window open | about 1.3 MB |
| Memory in the tray | about 0.4 MB |
| Processor | any since the Pentium |
| Windows | made for 2000, XP, Vista, 7, 8, 10 and 11 |

Memory is what the program needs for itself, measured on Windows 11. That is also the only version Lite has run on so far.

You need your own free key from the [Weather Union dashboard](https://www.weatherunion.com/dashboard/). Subdio Lite asks for it on the first start. It is stored as plain text with your other data in `%APPDATA%\app.subdio.lite`.

## Build it

It needs only MinGW:

```powershell
mingw32-make -j
mingw32-make test
```

The first makes `build\subdio-lite.exe`, the second runs the checks. `mingw32-make` in the `setup` folder then makes the setup file. That also needs [NSIS](https://nsis.sourceforge.io/).

To publish a version, raise it in `Makefile`, `app.rc` and `net.c`, then start **Release** under Actions on GitHub.

| Path | Contents |
| --- | --- |
| `app.c`, `pages.c`, `paint.c` | The window, its pages, and the drawing |
| `net.c`, `roots.h` | Connections, and the certificates they trust |
| `logic.c`, `places.c`, `test.c` | Everything that can be tested, the place search, and the tests |
| `system.c`, `win/` | What it uses from Windows |
| `bearssl/` | [BearSSL](https://bearssl.org/), because old versions of Windows can't open today's secure connections |
| `stations.txt` | The stations and where they are |
| `setup/` | The setup file and its window |

## Sources

Weather readings: [Weather Union](https://www.weatherunion.com/). Cloud cover: [Open-Meteo](https://open-meteo.com/), under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). The station list comes from [weather-union-rs](https://github.com/croyla/weather-union-rs) by Aayush Rai, used under the MIT License, whose text is in [stations-license.txt](stations-license.txt). BearSSL is by Thomas Pornin, also under the [MIT License](bearssl/LICENSE.txt).

This is an independent app, not made or endorsed by Weather Union or Zomato.

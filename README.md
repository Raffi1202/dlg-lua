# DLG – flight display for discus launch gliders (FrSky Ethos)

**English** · [Deutsch](README.de.md) · Documentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

This project is open source and free. If you like it, you can support it with a donation:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-donate.png" alt="Donate with PayPal" width="200"></a>

> **Configure on your PC with [Lua-Studio](https://github.com/Raffi1202/lua-studio)** – arrange the FLIGHT page, choose values and limits, then transfer to the radio.

**DLG** is an Ethos widget (full screen, also as compact view in smaller windows) for discus launch gliders (DLG, F3K) on FrSky radios with a colour display. It shows the active flight mode large and in colour, measures the launch height of every launch, keeps a launch list and helps with all F3K tasks with working time, announcements and score. Display, menu and voice in German and English.

| FLIGHT page (dark) | FLIGHT page (light) | Alarm |
|---|---|---|
| ![FLIGHT dark](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2027%20Englisch%20Normal.png) | ![FLIGHT light](docs/bilder-simulator/DLG%20-%20Sim%20hell%20800x480%2027%20Englisch%20Normal.png) | ![Alarm](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2019%20Englisch%20Alarm.png) |

| F3K | Launch list |
|---|---|
| ![F3K](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2020%20Englisch%20F3K.png) | ![LAUNCHES](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2028%20Englisch%20Seite%20STARTS.png) |

- **Flight mode**: name from Ethos, colour per mode, announced by name on change (Launch, Zoom, Speed, Thermal, Cruise, Landing, Normal).
- **Launch height**: highest point until the end of the launch; end selectable: automatic, switch off (e.g. snapflap) or leaving a flight mode. Announced.
- **F3K**: all tasks A–N according to FAI Sporting Code Vol. F3 (2025), working time with announcements, score, poker with target times, round survives power off.
- **Launch list**: last 50 launches with launch height and flight time, best value, every entry deletable.
- **Four pages** FLIGHT, ELECTRICS, LAUNCHES, F3K: buttons at the bottom, swiping, rotary encoder or tapping the page counter; same line as the other Lua scripts (tiles with state bar, buttons).
- **ELECTRICS**: receiver battery with cells (cell sensor), Δ and min value, link and 900 MHz link.
- **Header bar** selectable (menu › Display › Header): up to 3 pills (state, flight mode) and 3 fields (VFR, RSSI, LQ, receiver battery, radio battery, signal bars, flight time, clock, model name, flight number).
- **Vario** as display only (no vario tone, no thermal hint), altitude, receiver battery and link with warning and alarm.

## Quick start

1. Download `DLG-<version>-share.zip` from the latest release and unzip it.
2. In FrSky Suite install the package `DLG-<version>.zip` (or copy the folder `dlg` to `scripts/` on the SD card).
3. Model › Displays › full screen › widget «DLG». The sensors are assigned automatically.

The release files: `DLG-<version>.zip` is the package for FrSky Suite (folder `dlg` plus manifest), `DLG-<version>-share.zip` contains this package and the two manuals (PDF) for passing on. Both are built by the author for each release and are not part of the repository.

### Install from source

1. Copy the folder `src/dlg` of this repository to the SD card of the radio as `scripts/dlg`.
2. Restart the radio.
3. Model › Displays › full screen › widget «DLG».

## Link (reception)

The menu field **Link (VFR/LQ)** (group Sensors) shows what the widget displays as reception:

- The sensor search takes **VFR** (0xF010) first, then **RX VFR** (0xF011), otherwise **RSSI** (or an LQ sensor).
- With VFR the display is **VFR in %** («VFR 97 %»), without VFR the **RSSI in dB** («RSSI 80 dB»), in the Link tile, the header bar, the alarms and the announcements. The tile heading stays «LINK». Warning and alarm limits apply to the displayed value (% for VFR, dB for RSSI; the menu field shows the matching unit).
- When setting up and when you press «Search» in the menu, the widget takes VFR instead of an RSSI set by the search; during operation the source never changes. A source you chose by hand in the menu is never replaced, and the background search only fills empty fields.
- If a sensor is deleted in Ethos, the widget empties its field (dash on the screen, «---» in the menu); the search (or «Search») fills it again. Losing telemetry in flight never empties a field.

## Tests

Tests for Mac/Linux (Lua scripts and a windowless Ethos simulator): see [test/LIESMICH.md](test/LIESMICH.md) (German, short English paragraph at the end).

Manual: [Deutsch (PDF)](docs/DLG%20-%20Anleitung.pdf) · [English (PDF)](docs/DLG%20-%20Manual.pdf)

## Supported radios

| Display | Radios |
|---|---|
| 800 × 480, touch | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, no touch | Twin X14, X14S |
| 480 × 320, touch | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, no touch | X10, X10S, X10 Express, X12S (with Ethos) |

## License

GPL-3.0-or-later, see [LICENSE](LICENSE).

## Related projects

| Project | |
|---|---|
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos widget for gliders (vario, thermals) |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC program to configure the Luas |

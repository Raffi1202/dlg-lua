# DLG – flight display for discus launch gliders (FrSky Ethos)

**English** · [Deutsch](README.de.md) · Documentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

This project is open source and free. If you like it, you can support it with a donation:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-donate.png" alt="Donate with PayPal" width="200"></a>

> **Configure on your PC with [Lua-Studio](https://github.com/Raffi1202/lua-studio)** – arrange the FLIGHT page, choose values and limits, then transfer to the radio.

**DLG** is an Ethos widget (full screen) for discus launch gliders (DLG, F3K) on FrSky radios with a colour display. It shows the active flight mode large and in colour, measures the launch height of every launch, keeps a launch list and helps with all F3K tasks with working time, announcements and score. Display, menu and voice in German and English.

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
- **Header bar** selectable (menu › Display › Header): up to 3 pills (state, flight mode) and 3 fields (VFR, RSSI, LQ, receiver battery, radio battery, signal bars, flight time, clock, model name, flight number).
- **Vario** as display only (no vario tone, no thermal hint), altitude, receiver battery and link with warning and alarm.

## Quick start

1. Download `DLG-<version>-share.zip` from the latest release and unzip it.
2. In FrSky Suite install the package `DLG-<version>.zip` (or copy the folder `dlg` to `scripts/` on the SD card).
3. Model › Displays › full screen › widget «DLG». The sensors are assigned automatically.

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

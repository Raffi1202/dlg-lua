# Installation

1. Download `DLG-<version>-share.zip` from the [latest release](https://github.com/Raffi1202/dlg-lua/releases) and unzip it.
2. In **FrSky Suite** connect the radio and install `DLG-<version>.zip`.
   Without Suite: connect the radio as USB storage and copy the folder `dlg` to `scripts/` on the SD card.
3. Restart the radio.

The release files: `DLG-<version>.zip` is the package for FrSky Suite, `DLG-<version>-share.zip` holds this package and the two manuals (PDF). The author builds them for each release; they are not part of the repository.

**From source:** copy the folder `src/dlg` of the repository to `scripts/dlg` on the SD card, restart the radio, then choose the widget «DLG» (Model › Displays).

Requirements: FrSky radio with Ethos 26.1 or newer and a colour display, receiver with vario/altitude sensor, telemetry on.

**Update:** install the new package over the old one. Settings, launch list and a running F3K round are kept (file `scripts/dlg/daten/<model>.txt`).

**Saving:** Ethos saves the sensors with the model (widget storage); numbers, choices, switches, launch list and lasting values are in the file `scripts/dlg/daten/<model>.txt`. If a model is copied in Ethos, the sensors come along, but numbers, channels and switches do not (the model file belongs to the original).

**Remove:** delete the folder `scripts/dlg`.

Next: [Setup](Setup.md)

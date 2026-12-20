# DLG – Flug-Anzeige für Wurfgleiter (FrSky Ethos)

[English](README.md) · **Deutsch** · Dokumentation: [Wiki (English)](wiki/en/Installation.md) · [Wiki (Deutsch)](wiki/de/Installation.md)

Dieses Projekt ist Open Source und kostenlos. Wenn es dir gefällt, kannst du es mit einer Spende unterstützen:

<a href="https://paypal.me/RaphaelHunziker"><img src=".github/paypal-spenden.png" alt="Spenden mit PayPal" width="200"></a>

> **Am PC einrichten mit [Lua-Studio](https://github.com/Raffi1202/lua-studio)** – Seite FLUG anordnen, Werte und Grenzen wählen, dann auf den Sender übertragen.

**DLG** ist ein Ethos-Widget (Vollbild, auch in kleineren Fenstern als Kompaktansicht) für Wurfgleiter (DLG, F3K) auf FrSky-Sendern mit Farbdisplay. Es zeigt die aktive Flugphase gross und farbig, misst die Wurfhöhe jedes Starts, führt eine Startliste und hilft bei allen F3K-Aufgaben mit Arbeitszeit, Ansagen und Wertung. Anzeige, Menü und Ansagen deutsch und englisch.

| Seite FLUG (dunkel) | Seite FLUG (hell) | Alarm |
|---|---|---|
| ![FLUG dunkel](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2004%20Normal.png) | ![FLUG hell](docs/bilder-simulator/DLG%20-%20Sim%20hell%20800x480%2004%20Normal.png) | ![Alarm](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2006%20Alarm.png) |

| F3K | Startliste |
|---|---|
| ![F3K](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2010%20Seite%20F3K%20Runde%20laeuft.png) | ![STARTS](docs/bilder-simulator/DLG%20-%20Sim%20800x480%2012%20Seite%20STARTS.png) |

- **Flugphase**: Name aus Ethos, Farbe je Phase, Ansage beim Wechsel mit Namen (Start, Zoom, Speed, Thermik, Strecke, Landung, Normal).
- **Wurfhöhe**: höchster Punkt bis zum Wurf-Ende; Ende wählbar: automatisch, Schalter aus (z. B. Snapflap) oder Flugphase verlassen. Wird angesagt.
- **F3K**: alle Aufgaben A–N nach FAI Sporting Code Vol. F3 (2025), Arbeitszeit mit Ansagen, Wertung, Poker mit Zielzeiten, Runde übersteht das Ausschalten.
- **Vier Seiten** FLUG, ELEKTRIK, STARTS, F3K: Tasten unten, Wischen, Drehrad oder Seitenzähler antippen; gleiche Linie wie die anderen Luas (Kacheln mit Zustandsstreifen, Tasten).
- **ELEKTRIK**: Empfänger-Akku mit Zellen (Zellensensor), Δ und Min-Wert, Empfang und 900-MHz-Empfang.
- **Startliste**: letzte 50 Starts mit Wurfhöhe und Flugzeit, Bestwert, jeder Eintrag einzeln löschbar.
- **Kopfleiste** wählbar (Menü › Anzeige › Kopfleiste): bis 3 Pillen (Zustand, Flugphase) und 3 Felder (VFR, RSSI, LQ, Empfängerakku, Senderakku, Empfangsbalken, Flugzeit, Uhrzeit, Modellname, Flugnummer).
- **Vario** nur als Anzeige (kein Vario-Ton, kein Thermik-Hinweis), Höhe, Empfänger-Akku und Empfang mit Warnung und Alarm.

## Schnellstart

1. Aus dem neusten Release `DLG-<version>-share.zip` laden und entpacken.
2. In der FrSky Suite das Paket `DLG-<version>.zip` installieren (oder Ordner `dlg` nach `scripts/` kopieren).
3. Modell › Bildschirme › Vollbild › Widget «DLG». Die Sensoren werden automatisch zugewiesen.

Die Release-Dateien: `DLG-<version>.zip` ist das Paket für die FrSky Suite (Ordner `dlg` mit Manifest), `DLG-<version>-share.zip` enthält dieses Paket und die beiden Anleitungen (PDF) zum Weitergeben. Beide baut der Autor bei jedem Release; sie liegen nicht im Repository.

### Installation aus dem Quellcode

1. Den Ordner `src/dlg` dieses Repositorys auf die SD-Karte des Senders nach `scripts/dlg` kopieren.
2. Sender neu starten.
3. Modell › Bildschirme › Vollbild › Widget «DLG» wählen.

## Empfang

Das Menüfeld **Empfang (VFR/LQ)** (Gruppe Sensoren) bestimmt, was das Widget als Empfang anzeigt:

- Die Sensorsuche nimmt zuerst **VFR** (0xF010), dann **RX VFR** (0xF011), sonst **RSSI** (oder einen LQ-Sensor).
- Die Anzeige ist **VFR in %** («VFR 97 %»), ohne VFR der **RSSI in dB** («RSSI 80 dB»), in der Kachel, der Kopfleiste, den Alarmen und den Ansagen. Die Überschrift der Kachel bleibt «EMPFANG». Warn- und Alarmgrenzen gelten für den angezeigten Wert (bei VFR in %, bei RSSI in dB; das Menüfeld zeigt die passende Einheit).
- Beim Einrichten und bei «Suchen» nimmt das Lua VFR statt eines von der Suche gesetzten RSSI; im Betrieb wechselt die Quelle nie. Eine im Menü von Hand gewählte Quelle bleibt immer, die Hintergrundsuche füllt nur leere Felder.
- Wird ein Sensor in Ethos gelöscht, leert das Widget sein Feld (Strich im Bild, «---» im Menü); die Suche bzw. «Suchen» füllt es wieder. Telemetrieverlust im Flug leert nie ein Feld.

## Tests

Tests für Mac/Linux (Lua-Skripte und ein fensterloser Ethos-Simulator): siehe [test/LIESMICH.md](test/LIESMICH.md) (Deutsch, kurzer englischer Absatz am Ende).

Anleitung: [Deutsch (PDF)](docs/DLG%20-%20Anleitung.pdf) · [English (PDF)](docs/DLG%20-%20Manual.pdf)

## Unterstützte Sender

| Display | Sender |
|---|---|
| 800 × 480, Berührung | X20, X20S, X20HD, X20 Pro, X20R, X20RS, X18R, X18RS |
| 640 × 360, ohne Berührung | Twin X14, X14S |
| 480 × 320, Berührung | X18, X18S, X18SE, Twin X Lite, Twin X Lite S |
| 480 × 272, ohne Berührung | X10, X10S, X10 Express, X12S (mit Ethos) |

## Lizenz

GPL-3.0-or-later, siehe [LICENSE](LICENSE).

## Verwandte Projekte

| Projekt | |
|---|---|
| [Glider](https://github.com/Raffi1202/glider-lua) | Ethos-Widget für Segler (Vario, Thermik) |
| [Lua-Studio](https://github.com/Raffi1202/lua-studio) | PC-Programm zum Einrichten der Luas |

# Installation

1. `DLG-<version>-share.zip` aus dem [neusten Release](https://github.com/Raffi1202/dlg-lua/releases) laden und entpacken.
2. In der **FrSky Suite** den Sender verbinden und `DLG-<version>.zip` installieren.
   Ohne Suite: Sender als USB-Speicher anschliessen und den Ordner `dlg` nach `scripts/` auf die SD-Karte kopieren.
3. Sender neu starten.

Die Release-Dateien: `DLG-<version>.zip` ist das Paket für die FrSky Suite, `DLG-<version>-share.zip` enthält dieses Paket und die beiden Anleitungen (PDF). Der Autor baut sie bei jedem Release; sie liegen nicht im Repository.

**Aus dem Quellcode:** Ordner `src/dlg` des Repositorys nach `scripts/dlg` auf die SD-Karte kopieren, Sender neu starten, dann das Widget «DLG» wählen (Modell › Bildschirme).

Voraussetzungen: FrSky-Sender mit Ethos 26.1 oder neuer und Farbdisplay, Empfänger mit Vario bzw. Höhensensor, Telemetrie an.

**Update:** neues Paket über das alte installieren. Einstellungen, Startliste und eine laufende F3K-Runde bleiben (Datei `scripts/dlg/daten/<Modell>.txt`).

**Speichern:** Die Sensoren speichert Ethos mit dem Modell (Widget-Speicher); Zahlen, Auswahlen, Schalter, Startliste und dauerhafte Werte stehen in der Datei `scripts/dlg/daten/<Modell>.txt`. Wird ein Modell in Ethos kopiert, kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original).

**Entfernen:** Ordner `scripts/dlg` löschen.

Weiter: [Einrichten](Einrichten.md)

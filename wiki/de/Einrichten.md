# Einrichten

1. Modell › Bildschirme › Bildschirm mit Layout **Vollbild** anlegen, Widget **DLG** wählen.
2. Empfänger einschalten. Nach wenigen Sekunden weist DLG die Sensoren zu (oben: «n Sensoren automatisch zugewiesen»). Die Suche läuft weiter, solange eines der vier Sensorfelder (Höhe, Vario, Empfänger-Akku, Empfang) leer ist und Telemetrie da ist: die ersten 10 Versuche alle 5 s, danach alle 30 s.
3. Widget-Menü öffnen (Widget unter Modell › Bildschirme antippen) und die Gruppen prüfen:

| Gruppe | Was einstellen |
|---|---|
| Sensoren | Höhe, Vario, Empfänger-Akku, Empfang (VFR/LQ), Zellensensor RX-Akku, Empfang 900 MHz (beide für die Seite ELEKTRIK). «Sensoren automatisch suchen» › «Suchen (nur leere)» füllt leere Felder und ersetzt ein von der Suche eingetragenes RSSI durch VFR; eine von Hand gewählte Quelle bleibt (nach dem Update aus 0.6.0 oder älter gilt ein RSSI/LQ im Feld Empfang, also alles ausser VFR, als von der Suche eingetragen). Das Feld Empfang nimmt zuerst VFR (dann RX VFR, sonst RSSI/LQ), siehe [Anzeige](Anzeige.md#empfang). |
| Start und Landung | Start erkennen: automatisch (Steigen über «Wurf ab Steigen», ab Werk 4,0 m/s) oder Schalter. Landung: automatisch (unter «Landung unter Höhe», ab Werk 2 m, 5 s ruhig) oder Schalter. |
| Wurfhöhe | «Wurf endet bei»: automatisch (erstes Sinken, höchstens 6 s), Schalter aus (z. B. Snapflap) oder Flugphase verlassen (Nr. 1–8). |
| F3K | Aufgabe, Schalter Arbeitszeit, Poker Zielzeit, Arbeitszeit ansagen. |
| Flugphasen | Farbe und Ansage je Phase 1–8 (Ansage: automatisch nach Name, festes Wort oder aus). |
| Grenzwerte (0 = aus) | Warnung und Alarm für Höhe, RX-Akku, Empfang. |
| Ansagen | Wurfhöhe, Phasenwechsel, Flugzeit nach Landung. |
| Anzeige | Sprache: wie der Sender / Deutsch / English. Design: Wie Funke / Hell / Dunkel. |

![Menü](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2003%20Menue.png)

Weiter: [Anzeige](Anzeige.md)

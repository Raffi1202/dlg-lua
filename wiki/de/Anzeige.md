# Anzeige

Drei Seiten: **FLUG**, **F3K**, **STARTS**. Wechseln mit den Knöpfen unten oder durch Wischen.

## FLUG
![FLUG](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2004%20Normal.png)

- **Flugphase** oben als Band: Name aus Ethos, Farbe je Phase. Beim Wechsel wird der Name angesagt (Start, Zoom, Speed, Thermik, Strecke, Landung, Normal; sonst «Flugphase» und die Nummer).
- **Flugzeit** des laufenden Flugs (sonst des letzten) und die Nummer des Starts.
- **Wurfhöhe**: während des Wurfs live, danach der Wert dieses Starts; unten der Bestwert der Liste.
- **Vario**: Zahl und Balken (Steigen grün, Sinken in Akzentfarbe: im dunklen Design Gelborange, im hellen Orange). Nur Anzeige – kein Vario-Ton, kein Thermik-Hinweis.
- **Höhe** mit Max (höchste Höhe des Flugs), **RX-Akku** und **Empfang** mit ihren Min-Werten. Diese Nebenwerte stehen grau.
- Sendet ein Sensor nicht mehr (Ethos meldet ihn nach etwa 5 s als ausgefallen), steht ein Strich statt des letzten Werts.

## Empfang
Die Suche nimmt zuerst **VFR** (0xF010), dann **RX VFR** (0xF011), sonst **RSSI** (oder einen LQ-Sensor). Die Kachel Empfang zeigt mit VFR **«VFR 97 %»**, ohne VFR **«RSSI 80 dB»**; die Überschrift bleibt «EMPFANG». Derselbe Wert mit derselben Einheit steht in der Kopfleiste, in den Alarmen und in den Ansagen. Warn- und Alarmgrenzen gelten für den angezeigten Wert (bei VFR in %, bei RSSI in dB; das Menüfeld zeigt die passende Einheit). Ein VFR-Wert ausserhalb 0 bis 120 % gilt in Kachel und Kopfleiste als «kein Wert» (Strich).

Beim Einrichten und bei «Suchen» nimmt das Lua VFR statt eines von der Suche gesetzten RSSI (der alte Tiefstwert wird gelöscht, weil er in dB war); im Betrieb wechselt die Quelle nie, die Hintergrundsuche füllt nur leere Felder. Eine im Menü von Hand gewählte Quelle bleibt. Kommt der VFR-Sensor erst später dazu (Kopfleiste zeigt schon «VFR», die Kachel noch «RSSI»), im Menü «Suchen» drücken: dann zeigt auch die Kachel VFR.

## Werte, die DLG verwirft
Ein Wert ausserhalb seines glaubhaften Bereichs gilt als «kein Wert» (Strich) und wird nie zum Tiefst- oder Höchstwert: Höhe –500 … 5000 m, Vario ±60 m/s, Empfänger-Akku 0 … 30 V, Empfang 0 … 120. Der Empfänger-Akku (Sensor «RxBatt», 0xF104) wird von Ethos in Volt umgerechnet (Rohwert 0 … 255 × 0,0517 V, z. B. 100 = 5,17 V); DLG übernimmt den Wert von Ethos ohne eigenen Faktor.

## Kopfleiste
Oben über jeder Seite: links bis 3 **Pillen**, rechts bis 3 **Felder**, ganz rechts immer der **Seitenzähler** (z. B. 1/3). Ab Werk: Zustand · Flugphase | VFR · Flugnummer. Den VFR-Sensor sucht DLG selbst. Ohne VFR zeigt das Feld VFR den RSSI in dB (Beschriftung «RSSI»); das Feld «LQ» zeigt nur einen echten LQ-Sensor.

Menü › Anzeige › **Kopfleiste Pille 1–3** und **Kopfleiste Feld 1–3**:
- Pille: aus, Zustand, Flugphase
- Feld: aus, VFR, RSSI, LQ, Empfängerakku, Senderakku, Empfangsbalken, Flugzeit, Uhrzeit, Modellname, Flugnummer

![Menü Kopfleiste](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2003%20Menue%20Anzeige%20Kopfleiste.png)

## STARTS
Die letzten 50 Starts (neuester oben) mit Wurfhöhe und Flugzeit, der Bestwert grün. **X** löscht einen Start (Rückfrage; die Nummern danach rücken nach), **ALLE LÖSCHEN** löscht Liste und Min-Werte. Ohne Berührung: Menü «Start löschen Nr.» bzw. «Alle Starts löschen».

![STARTS](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2012%20Seite%20STARTS.png)

## Design: hell oder dunkel

Menü › Anzeige › **Design**: **Wie Funke** (ab Werk) folgt der Funke (System › Allgemein › Design) und wechselt innerhalb von etwa einer Sekunde mit. **Hell** oder **Dunkel** gelten fest. Die Farben behalten ihre Bedeutung.

![Hell](../../docs/bilder-simulator/DLG%20-%20Sim%20hell%20800x480%2004%20Normal.png)

Siehe auch: [F3K](F3K.md) · [Alarme](Alarme.md)

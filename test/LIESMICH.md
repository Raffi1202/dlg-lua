# Tests

Alle Aufrufe aus dem **Projektordner** (dem Ordner mit `src/`, `test/`, `README.md`). Die Lua-Tests laufen ohne Sender und
ohne Simulator auf dem Mac oder Linux mit **Lua 5.4** (`lua`, bei Homebrew `/opt/homebrew/opt/lua@5.4/bin/lua`). Jeder Test
legt seinen Arbeitsordner selbst an (Kopie von `src/dlg` in einem Temp-Ordner) und endet mit Exit-Code 0 bei Erfolg.
Am Ende steht «ERGEBNIS: kein Fehler» bzw. «alle Aufrufe unter dem Ziel».

## Lua-Tests (nur Lua 5.4)

| Test | Zweck | Aufruf | Braucht |
|---|---|---|---|
| `wertung-test.lua` | F3K-Wertung aller Aufgaben A–N nach FAI Sporting Code | `lua test/wertung-test.lua` | Lua 5.4 |
| `vfr-leiste-test.lua` | VFR-Quelle der Kopfleiste: gefundene Quelle bleibt im Betrieb, ein gelöschter Sensor («---») wird verworfen und neu gesucht | `lua test/vfr-leiste-test.lua` | Lua |
| `hellfarbe-test.lua` | Farbumrechnung für das helle Design (Studio-Farben) | `lua test/hellfarbe-test.lua` | Lua 5.4 |
| `standard-faelle.lua` | Standard-Layout `Standard.dlg.lua`, Laufwerke SCRIPTS:, SD:, RADIO: auf einen leeren Ordner unter /tmp | `lua test/standard-faelle.lua` | Lua 5.4 |
| `fortsetzen-faelle.lua` | Rückrufe mit nil, F3K-Runde fortsetzen, Daten bis 0.3.0, automatische Sensorsuche | `lua test/fortsetzen-faelle.lua` | Lua 5.4 |
| `suche-vfr-test.lua` | Sensorsuche für das Empfangsfeld: VFR vor RX VFR vor RSSI/LQ, Belegtes bleibt | `lua test/suche-vfr-test.lua` | Lua 5.4 |
| `empfang-test.lua` | Empfang: Art und Einheit (VFR %, RSSI dB), Kachel «VFR 97 %»/«RSSI 80 dB», Kopfleiste, Min bei 0 %, Merker «automatisch» (Hintergrundsuche ersetzt RSSI nie, «Suchen» ersetzt ihn durch VFR, Handwahl bleibt), Speichern des Merkers, Update von 0.6.0 (RSSI bekommt den Merker) | `lua test/empfang-test.lua` | Lua 5.4 |
| `menue-suche-test.lua` | «Suchen» im Menü: Knopf setzt nur den Auftrag, Suche in Schritten im wakeup (je Aufruf unter 10 000 Befehlen, 41/60/100 Sensoren), VFR ersetzt das RSSI der Suche, Hinweis am Ende | `lua test/menue-suche-test.lua` | Lua 5.4 |
| `ausfall-test.lua` | Suche läuft nach dem ersten Start weiter und ist gedrosselt, Sensor-Ausfall zeigt Strich, Platzhalter «...» nach dem Start, Befehlsgrenze der Suchschritte bei 60 Sensoren | `lua test/ausfall-test.lua` | Lua 5.4 |
| `geloescht-test.lua` | Gelöschter Telemetriesensor (Quelle meldet «---», appId nil) leert das Feld und den Merker; Telemetrieverlust nie; Schalter unberührt; höchstens ein Feld je Aufruf; Suche füllt wieder; Hintergrundsuche ersetzt nie eine belegte Quelle | `lua test/geloescht-test.lua` | Lua 5.4 |
| `geloescht-sim.json` + `makros/geloescht.lua` | Gelöschter Sensor auf echter Firmware (Simulator 26.2.0): Quelle meldet «---», DLG leert das Feld | `node test/simulator/sim.cjs test/geloescht-sim.json` | Node.js 18+, Ethos-Simulator (siehe `test/simulator/LIESMICH.md`) |
| `korrektur-test.lua` | Korrekturen nach dem Live-Test: gelöschter Sensor (Wert 0, Name «---») sofort «kein Wert» ohne Alarm/Ansage/Tiefstwert, echter Wert 0 bleibt, kein Ton im Alarm-Nachlauf, Sammelzeile in der gewählten Sprache, VFR ausserhalb 0 … 120 % als Strich, AppID 0xF010 mit Einheit dB als VFR in % | `lua test/korrektur-test.lua` | Lua 5.4 |
| `update-test.lua` | Update von der Vorversion: Einstellungen, Sensoren, Schalter (Schalterstellung SF↑, Kanal, logischer Schalter, Telemetrie-Sensor im Schalterfeld) und Startliste der Vorversion werden gelesen; Widget-Speicher nach Reihenfolge wie Ethos, nur fmt + Sensoren + ende; Zeilen `q_<feld>=` in der Datei. Rückweg: Einstellungen und Startliste bleiben; bei neuem Speicherformat (0.7.0: FORMAT 3) liest die Vorversion die Quellen nicht und weist sie neu zu (Zeile «info»). Wieder hoch: Schalter aus dem älteren Widget-Speicher gelten vor alten `q_`-Zeilen; nicht gefundene Quellen («---», leerer Name, Unsinn) bleiben leer | `lua test/update-test.lua` (Vorversion = letzter Git-Tag), `lua test/update-test.lua main` (beliebiger Git-Stand) oder `lua test/update-test.lua <felder.lua alt> <felder.lua neu> <Arbeitsordner>` | Lua 5.4 und ein **voller Git-Clone mit Tags** (ohne `.git` oder Tag bricht er mit «kein Tag gefunden» ab) |
| `speicher-update-test.lua` | Speichern über den echten Weg von Ethos (read, wakeup, write, Menü im Kern): Update mit write vor dem ersten wakeup (write schreibt zuerst die Datei), Datei nicht schreibbar (Widget-Speicher bleibt im älteren FORMAT, kein Schalter geht verloren), normaler Weg (Datei mit `q_`-Zeilen, `model.dirty`, danach FORMAT 3 mit 8 Werten), Vorrang des älteren Widget-Speichers vor alten `q_`-Zeilen, Schalter im Menü ändern + write + Neustart ohne wakeup (neuer Schalter gilt); mit zwei eingebauten Gegenproben (ohne Absicherung bzw. mit alter Reihenfolge in write müssen Schalter verloren gehen) | `lua test/speicher-update-test.lua` (Vorversion `main`) oder `lua test/speicher-update-test.lua <Git-Stand>` | Lua 5.4 und ein Git-Clone |
| `last-test.lua` | Befehlsgrenze von Ethos: zählt die Lua-Befehle je Aufruf (wakeup, paint, event, read, write, configure) im schlimmsten Fall (50 Starts, F3K-Runde, alle vier Schalter belegt (Zeilen `q_` in der Datei), write mit offener Datei, grösste Studio-Datei, sieben Fenstergrössen von 800 × 480 bis 472 × 210 im Vollbild und im Kompaktfenster, alle vier Seiten, Dunkel und Hell, Drehrad und Seitenzähler); Ziel unter 10 000, Exit 1 darüber. Jeder Zeichenbefehl von Ethos (`lcd.draw…`, `lcd.font`, `lcd.color` …) zählt als ein Befehl, wie auf dem Sender (C-Funktion) | `lua test/last-test.lua` | Lua 5.4; ruft `befehle.lua` auf (Hilfsdatei, nicht einzeln starten) und liest `test/studio/gross.dlg.lua` |

Die Dateien `test/studio/*.dlg.lua` sind Beispiel-Studio-Dateien für diese Tests, `test/stand-*` entstehen bei Abläufen (nicht im Repo).

## Simulator-Abläufe (`test/*.json`, `test/hell/*.json`)

Die 40 Ablaufdateien erzeugen die Bilder in `docs/bilder-simulator/` und prüfen den Zustand des Widgets im Ethos-Simulator
(Schritte `zustand`, `warte`, `max`, `widget`). Sie sind für einen **zustandsgesteuerten Treiber** geschrieben, der
nicht Teil dieses Repositorys ist. Der mitgelieferte `test/simulator/sim.cjs` ist **zeitgesteuert** (Schritte `t`, `tipp`,
`wisch`, `taste`, `bild`, `makro`) und kennt diese Schritte nicht. Die Abläufe sind daher hier nur als Beschreibung
der Bilder und Prüfungen zu lesen, sie laufen mit `sim.cjs` nicht. `22-suche-sensoren.json` ruft das Makro
`test/suche-makro.lua` (Sensorsuche auf echter Firmware mit per Lua angelegten Sensoren); `6-speicher.json` misst den
Lua-Speicher auf allen vier Seiten (Zeilen «SPEICHER» im Log). Neu in 0.7.0: `25-elektrik.json` und `25b-elektrik-englisch.json`
(Seite ELEKTRIK), `26-kompakt-784x316.json` und `27-kompakt-472x210.json` (alle Seiten im Kompaktfenster),
`28-drehrad-seitenzaehler.json` (Drehrad und Seitenzähler; im Simulator kam die erste Drehung nach dem Start nicht beim
Widget an, Ursache offen, am Sender prüfen; der Ablauf dreht darum zuerst einmal und erwartet danach noch Seite 1).
Der Testhaken im Widget (`local TEST = nil` in `kern.lua`, `testzustand.lua`) wird von diesen Abläufen ersetzt; auf dem Sender ist er aus.

## Test-Baukasten `test/simulator/`

Fensterloser Ethos-Simulator (WASM) mit zeitgesteuertem Treiber, Telemetrie-Bibliothek und leerer Funke.

- Braucht: Node.js 18 oder neuer, den Ethos-Simulator 26.2 (Einrichtung in `test/simulator/LIESMICH.md`).
- Aufruf: `node test/simulator/sim.cjs <ablauf.json>` aus dem Projektordner; Umgebungsvariablen: `ETHOS_SIM_JS` (Pfad zu `X18RS_EU.js`),
  `ETHOS_SIM_ABBILD` (z. B. `test/simulator/grundstand-X18RS`, spielt eine leere Funke ein).
- Die Skripte des Widgets kommen mit `"skripte": [["src/dlg", "dlg"]]` in den Simulator.
- Der Baukasten legt kein Modell mit dem Widget an: das Widget muss im Modell auf einem Bildschirm liegen (Modell › Bildschirme).

## English (short)

All Lua tests run from the project folder with Lua 5.4, e.g. `lua test/empfang-test.lua`; each prints a result line and exits with 0 on success.
`update-test.lua` needs a full git clone with tags. `last-test.lua` counts Lua instructions per widget call against the Ethos limit of 10,000.
The 40 simulator flows in `test/*.json` need a state-driven driver that is not part of the repository; `test/simulator/sim.cjs` is a
time-driven driver (Node.js and the Ethos 26.2 simulator) for new flows.

# Versionen von DLG

Die Versionsnummer steht in `src/dlg/main.lua` (`local VERSION`). Sie ist dieselbe in der Anleitung, im
Paket für die Suite und hier. Der oberste Abschnitt erscheint in der FrSky Suite als Versionshinweis.

## 0.7.0 (20.12.2026)

- Widget-Menü «Studio-Layout»: Der erste Eintrag heisst nur noch «automatisch» (bzw. «automatisch (Standard)», wenn `Standard.dlg.lua` gilt), ohne den Modellnamen in Klammern. In Lua-Studio bekommt ein Layout einen frei wählbaren Namen und wird hier einmal pro Modell gewählt.
- Einheitliche Linie aller Ethos-Luas: Farben, Schriften, Kacheln (Radius 8, Rand 1 px, bei Alarm 3 px), Knöpfe,
  Pillen, Balken und Rückfragen kommen aus dem gemeinsamen Baukasten `linie.lua` (wörtlich gleich in allen Luas).
  Werte mit genau einem Leerzeichen vor der Einheit (vorher zwei), feste Texte in Grossbuchstaben (START, BEST, MAX, MIN).
- Neue Seite ELEKTRIK (Seite 2): Empfängerakku mit einem Balken je Zelle (mit Zellensensor, LiPo 3,3–4,2 V, Δ und Tiefstwert)
  oder einem Balken für den ganzen Akku (8,4 V = voll), darunter der Empfang mit Art (VFR, LQ, RSSI) und Tiefstwert und,
  wenn zugeordnet, der Empfang 900 MHz mit Tiefstwert (nur Anzeige). Zeilen ohne Sensor entfallen.
- Tasten unten FLUG | ELEKTRIK | STARTS | F3K (STARTS jetzt Seite 3, F3K Seite 4); die Taste der offenen Seite ist gefüllt.
- Blättern auch mit dem Drehrad (rechts weiter, links zurück) und durch Antippen des Seitenzählers oben rechts (nur
  Vollbild); Wischen und Tasten wie bisher.
- Kompaktfenster (z. B. 784 × 316) mit eigener Ansicht statt gestauchter Seiten: Leiste 36 mit Flugzeit, Zustand und
  Empfang, auf FLUG das Phasenband und 2 × 4 Felder (zwei frei für Lua-Studio), ELEKTRIK, STARTS und F3K im Kompaktraster.
  Auch 472 × 210 wird verkleinert gezeichnet statt «nur im Vollbild»; unter 300 × 150 nur Name und Flugzeit.
- Seite FLUG: Kachel Empfang zeigt den Wert mit Einheit («97 %»), die Art (VFR, LQ, RSSI) und den Tiefstwert in der
  Zusatzzeile; der Balken links ist bei überwachten Werten (Grenzwert gesetzt) grün bzw. in der Zustandsfarbe, sonst Akzent.
- Seite STARTS: Spalten Nr. | Dauer | Wurfhöhe mit Kopfzeile, Bestwert grün; Löschknöpfe mit orangem Rand.
- Seite F3K: Knöpfe und Schriften nach der Linie (vorher fünf verschiedene Schriftgrössen).
- Menü: zwei neue Sensorfelder (wahlweise) «Zellensensor RX-Akku» und «Empfang 900 MHz» für die Seite ELEKTRIK; die Suche
  füllt sie nicht. Kopf in der gemeinsamen Reihenfolge: Sensoren automatisch suchen, Name und Version, Studio-Datei (Knopf
  «Zurück»), Studio-Layout, dann Starts löschen und F3K-Arbeitszeit. Keine Einstellung fällt weg.
- Speicher-Aufbau wie alle Luas (Speicherformat 3): Im Widget-Speicher von Ethos stehen nur noch die Telemetrie-Sensoren
  (8 von rund 51 Werten belegt, in 0.6.0 waren es 10). Die Schalter für Start, Landung, Wurf und Arbeitszeit stehen wie
  alle Zahlen und Auswahlen in der Datei des Modells (`scripts/dlg/daten/<Modell>.txt`). Beim Update aus 0.6.0 oder älter
  werden Sensoren und Schalter übernommen und gleich in die Datei geschrieben; bis das gelungen ist, speichert DLG den
  Widget-Speicher weiter im bisherigen Format mit allen Quellen (kein Verlust, wenn Ethos vorher speichert oder die Datei
  nicht geschrieben werden kann). Speichert Ethos das Modell (Menü zu, Modellwechsel, Ausschalten), schreibt DLG eine
  offene Datei zuerst ganz und erst dann den Widget-Speicher: Ein im Menü geänderter Schalter gilt so auch nach sofortigem
  Ausschalten. Wer zurück auf 0.6.0
  geht, muss dort Sensoren und Schalter neu zuweisen (0.6.0 kennt das neue Format nicht; Sensoren auch über «Suchen»);
  Zahlen, Auswahlen und die Startliste bleiben, nichts stürzt ab. Bekannter Nachteil: Wird ein Modell in Ethos kopiert,
  kommen die Sensoren mit, Zahlen, Kanäle und Schalter nicht (die Modelldatei gehört zum Original).
- Lua-Studio: Ansichten nach der Linie (Kachel, Balken links, Ring nur in den zwei Grössen 66/12 und 48/9, sonst als
  Zahl); die Arbeitszeit öffnet die Seite F3K (jetzt Seite 4). Reservierte Fläche im Kompaktfenster oben jetzt 0–41
  (vorher 0–51); bestehende Studio-Dateien bleiben gültig.
- Befehlsgrenze: Werte, Texte und Flächen der Studio-Plätze und der Seite STARTS werden im wakeup vorbereitet, der paint
  zeichnet nur (grösste Studio-Datei: paint höchstens 7 869, wakeup höchstens 8 149 Befehle, read höchstens 9 330, write mit offener Datei höchstens 7 501, Ziel unter 10 000). Bei vielen
  Plätzen werden je Aufruf höchstens 6 Plätze neu beschriftet, der Rest im nächsten Bild (0,2 s).
- Gelöschter Sensor gilt sofort als «kein Wert»: Meldet eine Quelle den Wert 0 und den Namen «---» (in Ethos gelöscht), rechnet DLG nicht mehr mit 0, bis die gedrosselte Löschprüfung das Feld leert. Keine Falschansage («Akku 0 V»), kein Alarm, kein Tiefstwert 0; gilt auch für die VFR-Quelle der Kopfleiste. Beim Löschen des Empfänger-Akkus wird auch sein Tiefstwert gelöscht. Ein echter Wert 0 bei vorhandenem Sensor zählt weiter (Test `test/korrektur-test.lua`).
- Alarm-Nachlauf: Ist die Ursache weg, bleibt die Meldung noch 3 s sichtbar, es kommt aber keine Ansage, kein Ton und keine Vibration mehr (vorher konnte eine Wiederholung im Nachlauf «Empfang schwach, 100 %» sagen).
- Kopfleiste VFR: Werte ausserhalb 0 bis 120 % zeigen einen Strich (vorher «VFR -1 %» oder «VFR 121 %» in der Kopfleiste, Strich in der Kachel).
- Menü «Empfang Warnung/Alarm unter»: Einheit je nach Quelle (dB bei RSSI, % bei VFR/LQ).
- Update von 0.6.0 oder älter: Eine bisher eingetragene RSSI-Quelle bleibt; wer einen VFR-Sensor hat, drückt einmal im Menü «Suchen», dann nimmt die Kachel VFR (aus 0.6.0 oder älter gilt dafür ein RSSI/LQ, also alles ausser VFR, als von der Suche gesetzt).
- Kopfleiste VFR: Die gefundene VFR-Quelle bleibt im Betrieb. Nur wenn der Sensor in Ethos gelöscht ist (Name «---»), wird sie verworfen und neu gesucht (Test `test/vfr-leiste-test.lua`).
- Automatische Sensorsuche: läuft nicht mehr nur beim allerersten Start, sondern solange eines der vier Sensorfelder (Höhe,
  Vario, Empfänger-Akku, Empfang) leer ist und Telemetrie da ist (die ersten 10 Versuche alle 5 s, danach alle 30 s). Die
  Suche besteht aus Schritten, je einer pro Aufruf, jeder weit unter der Befehlsgrenze (vorher eine Suche mit 41 Sensoren
  über 11 000 Befehle in einem Aufruf). Auch «Suchen» im Menü läuft so in Schritten (Test `test/menue-suche-test.lua`).
- Empfang: ist die Quelle VFR (0xF010, sonst RX VFR 0xF011), steht überall «VFR 97 %» (Kopfleiste, Alarme, Ansage; in
  der Kachel die Art in der Zusatzzeile), sonst «RSSI 80 dB» (auch in der Kopfleiste). Die Überschrift der Kachel bleibt
  «EMPFANG»/«LINK». Das Kopfleistenfeld
  VFR zeigt ohne VFR den RSSI in dB, das Feld LQ nur einen echten LQ-Sensor.
- Empfang auf VFR: Hat die Suche RSSI/LQ eingetragen, merkt sie sich das (Merker «lqAuto», gespeichert in der Datei des
  Modells, kein neues Speicherformat). Beim Einrichten und bei «Suchen» im Menü nimmt das Lua VFR statt eines von der Suche
  gesetzten RSSI; im Betrieb wechselt die Quelle nie. Die automatische Hintergrundsuche (auch die periodische) füllt nur
  leere Felder und ersetzt nie eine belegte Quelle. Eine im Menü von Hand gewählte Quelle bleibt und löscht den Merker.
- Gelöschter Sensor: Ist ein gespeicherter Telemetriesensor in Ethos gelöscht (Quelle meldet «---»), wird sein Feld leer
  (Strich im Bild, «---» im Menü), und die Suche darf es wieder füllen. Schalter, Geber und Kanäle bleiben unberührt,
  Telemetrieverlust im Flug leert nie ein Feld.
- Fällt ein Sensor aus (Höhe, Vario, Empfänger-Akku, Empfang; Ethos meldet ihn nach etwa 5 s als ausgefallen), zeigt das
  Widget einen Strich statt des letzten Werts.
- Empfang «Min» zeigt bei 0 % Empfang 0 statt 1 %.
- Menü «Start löschen Nr.»: Zahlenfeld und Knopf liegen auf getrennten Zeilen (vorher deckten sie sich, das Zahlenfeld
  war nicht sichtbar).
- Menü «Suchen»: am Ende erscheint der Hinweis «… Sensoren neu zugewiesen»; die Sensorfelder zeigen das Ergebnis beim nächsten Öffnen des Menüs.
- Erste Sekunden nach dem Start: statt eines leeren Bilds mit «1/1» steht «...» und der Seitenzähler «1/4».
- Doku: Installation aus dem Quellcode, Empfangsregel, Menüname «Empfang (VFR/LQ)», Wertebereiche, Empfänger-Akku
  (0xF104), Release-Dateien; test/LIESMICH.md mit allen Tests, Test-Baukasten test/simulator.

*EN: Common look of all Ethos Luas from the shared kit `linie.lua` (colours, fonts, tiles, buttons, pills, bars, dialogs), one space before units. New page ELECTRICS (page 2): receiver battery with one bar per cell (cell sensor) or one bar for the pack, link with type and minimum, 900 MHz link with minimum if assigned. Buttons FLIGHT | ELECTRICS | LAUNCHES | F3K (LAUNCHES now page 3, F3K page 4). Page change also with the rotary encoder and by tapping the page counter (full screen). Compact windows (e.g. 784 × 316, down to 472 × 210) get their own view instead of squeezed pages. Link tile shows the value with unit, the type and minimum in the extra line. LAUNCHES with column header and green best value; F3K buttons and fonts unified. Menu: two optional sensor fields (cell sensor RX battery, link 900 MHz); header in the common order; no setting removed. Storage format 2: sensors and switches from 0.6.0 are kept; going back to 0.6.0 needs the sensors assigned again. Lua-Studio views follow the common look; the reserved area at the top of the compact window is now 0–41. Values and shapes are prepared in wakeup (command limit). A deleted sensor (value 0, name «---») counts as «no value» at once: no false announcement, alarm or minimum before the throttled check empties the field. After an alarm ends, the message stays visible for 3 s but is no longer announced or vibrated. Header-bar VFR outside 0 to 120 % shows a dash. The menu unit of the link limits follows the source (dB for RSSI, % for VFR/LQ). After updating from 0.6.0 or older an RSSI source stays; press «Search» once in the menu to switch to VFR (from 0.6.0 or older an RSSI/LQ, i.e. anything but VFR, counts as entered by the search). Automatic sensor search no longer runs only on the very first start but while one of the four sensor fields is empty and telemetry is active (10 tries every 5 s, then every 30 s), in small steps below the command limit; «Search» in the menu runs in the same steps. Link: with VFR (0xF010, else RX VFR 0xF011) the display is «VFR 97 %» everywhere (tile, header bar, alarms, announcement), otherwise «RSSI 80 dB»; the tile heading stays «LINK». If the search entered RSSI, the widget takes VFR instead only when setting up and when «Search» is pressed in the menu (marker stored in the model file, no new storage format); during operation the source never changes, the background search only fills empty fields, and a source chosen by hand stays. A sensor deleted in Ethos empties its field (dash, «---» in the menu), the search can fill it again; losing telemetry in flight never empties a field. A sensor that stops sending shows a dash instead of the last value. Link «min» shows 0 at 0 %. Menu «Delete launch no.»: number field and button on separate lines. Menu «Search» shows the hint «… sensors newly assigned» when done; the sensor fields show the result the next time the menu is opened. Placeholder «...» instead of an empty screen right after start. Docs: install from source, link rule, value ranges, receiver battery, release files; test/LIESMICH.md with all tests.*

## 0.6.0 (30.11.2026)

- Kopfleiste wählbar (gemeinsam mit den anderen Luas): links bis 3 Pillen (Zustand, Flugphase), rechts bis 3 Felder
  (VFR, RSSI, LQ, Empfängerakku, Senderakku, Empfangsbalken, Flugzeit, Uhrzeit, Modellname, Flugnummer), ganz rechts
  die Seite. Menü › Anzeige › Kopfleiste Pille 1–3 / Feld 1–3. Werkseinstellung: Zustand · Flugphase | VFR ·
  Flugnummer. Der Modellname oben rechts ist jetzt ein wählbares Feld.
- Lange Pillentexte werden nie kleiner geschrieben, sondern gekürzt: erst auf das erste Wort («Standard» statt
  «Standard-Flugphase»), sonst mit Punkt.
- VFR: die Quelle wird je Modell selbst gesucht (VFR, sonst RX VFR) und nicht gespeichert.
- Update: alle Einstellungen bleiben, die Kopfleiste startet mit der Werkseinstellung; eine Vorversion liest die
  Einstellungen weiter (Speicherformat unverändert).
- Bestwert und Zeilentexte der Startliste, Kurvenpunkte und Schriftwahl der Studio-Ansicht werden im wakeup
  vorbereitet.

*EN: Selectable header bar (shared with the other widgets): up to 3 pills on the left, up to 3 fields on the right,
page number at the far right. Menu › Display › Header pill 1–3 / field 1–3. Default: state · flight mode | VFR ·
flight number. Long pill texts are shortened (first word, else with a dot), never smaller. VFR source is found per model, not stored. Settings survive the update; storage format unchanged.*

## 0.5.1 (30.11.2026)

- Die Startliste wird beim Laden nur als Text gemerkt und danach in kleinen Schritten zerlegt. Schmuck der
  Studio-Ansicht wird vorbereitet statt im ersten Bild gerechnet.
- Sicheres Speichern: erst in eine neue Datei schreiben, dann die alte ersetzen; bricht das Schreiben ab, bleibt die
  alte Datei ganz. Die rote Zeile «Datei schreiben» verschwindet nach dem nächsten gelungenen Speichern, andere
  Fehlerzeilen nach 10 s.

*EN: The launch list is parsed in small steps after loading, studio decorations are prepared ahead.
Safe saving (new file first, then replace), the "write file" error line clears after the next successful save.*

## 0.5.0 (30.11.2026)

- Einheitliches Erscheinungsbild wie Ethos 26.2: Farben nach der Ethos-Tabelle (Seite, Kachel, Rand, Haupt- und
  Nebentext, Grün/Orange/Rot), kein Blau mehr. Akzentfarbe statt Blau (dunkel Gelborange, hell Orange) für Rahmen,
  Hinweisbalken (schwarze Schrift) und Sinken im Vario-Balken. Nebenwerte (Best, Max, Min, Zeiten) in Nebentext-Farbe.
- Farbige Schrift im hellen Design in dunkleren Tönen (Grün, Orange, Rot), damit sie auf der Kachel lesbar ist.
  Schrift auf Grün, Orange, Akzent und Grau schwarz, auf Rot dunkel schwarz und hell weiss.
- Titel ohne Einheit (WURFHÖHE, VARIO, HÖHE, RX-AKKU), die Einheit steht beim Wert, bei grossen Werten mit doppeltem
  Abstand. «Tiefst» heisst jetzt «Min». Tausendertrennung erst ab 10'000, englisch ohne.
- Widget-Menü in der gemeinsamen Folge: Sensoren, DLG-eigene Gruppen, Flugphasen, Grenzwerte, Warnungen, Ansagen,
  Anzeige. Gespeicherte Einstellungen bleiben (Speicherfolge unverändert).

*EN: Common look like Ethos 26.2: Ethos colour table, no blue; accent colour (amber in dark, orange in light) for
borders, note bar and sink in the vario bar; secondary values in secondary text colour. Darker coloured text in the
light theme. Titles without unit, unit next to the value. «Lowest» is now «Min». Widget menu in the common order;
saved settings are kept.*

## 0.4.2 (29.11.2026)

- Helles Design: Schrift auf farbiger Fläche nach gemeinsamer Regel, auf Rot und Blau weiss, auf Orange, Gelb und
  Grün dunkel. Betrifft die Alarmzeile, die rote Statuspille und gefüllte Knöpfe. Der bleibende Studio-Hinweis auf
  Grau hat im hellen Design dunkle Schrift (vorher Weiss auf Hellgrau). Das dunkle Design bleibt unverändert.

*EN: Light theme: text on coloured fills follows the common rule, white on red and blue, dark on orange, yellow and
green (alarm line, red status pill, filled buttons). The lasting studio note on grey uses dark text in the light
theme. The dark theme is unchanged.*

## 0.4.1 (29.11.2026)

- Helles Design: Farben aus der Lua-Studio-Datei werden lesbar gemacht (gemeinsame Regel aller Luas). Weiss und
  helles Grau werden zur Textfarbe, andere helle Farben werden im gleichen Farbton dunkler. Plätze mit eigener
  Hintergrundfarbe behalten ihre Farben; auf dunklem eigenem Hintergrund kommen Titel und Nebentext aus der dunklen
  Tabelle. Das dunkle Design bleibt unverändert.
- Der Name der Flugphase in der Studio-Ansicht ist im hellen Design lesbar (Phasenfarbe als Schrift abgedunkelt).
- Gerechnet wird nur beim Laden und beim Designwechsel, nicht beim Zeichnen.

*EN: Light theme: colours from the Lua-Studio file are made readable (common rule of all Luas). White and light grey
become the text colour, other light colours get darker in the same hue. Places with their own background colour keep
their colours; on a dark own background, title and secondary text use the dark table. The flight mode name in the
studio view is readable in the light theme. The dark theme is unchanged.*

## 0.4.0 (29.11.2026)

- Neue Einstellung «Design» (Menü › Anzeige): «Wie Funke» (ab Werk) folgt dem Design der Funke und wechselt
  innerhalb von etwa einer Sekunde mit; «Hell» und «Dunkel» gelten fest. Helle Farben nach der gemeinsamen Tabelle
  aller Luas, das dunkle Design bleibt unverändert.
- Update ohne Verlust: Sensoren, Schalter und Einstellungen bleiben, «Design» steht danach auf «Wie Funke».

*EN: New setting «Theme» (menu › Display): «Like radio» (default) follows the radio theme and switches within about
one second; «Light» and «Dark» apply regardless of the radio. The dark theme is unchanged. Update without loss:
sensors, switches and settings stay, «Theme» is then «Like radio».*

## 0.3.3 (22.11.2026)

- F3K-Runde fortsetzen am Sender: Ethos schrieb die Uhrzeit als «2e+09», dadurch wurde die Auszeit nie abgezogen.
  Die Uhrzeit steht jetzt als zwei ganze Zahlen in der Datei. Ist sie unplausibel (alte Datei, Zukunft, älter als
  7 Tage), geht es ohne Abzug weiter, mit Hinweis «Auszeit unbekannt, ohne Abzug fortgesetzt».
- Zurück auf die erste Flugphase ohne passenden Namen: Ansage «Normal» statt «Flugphase 1».
- Anleitung: Phasenansage abschalten, wenn das Modell eigene Phasen-Ansagen abspielt.

*EN: Resuming an F3K round on the radio: Ethos wrote the clock time as «2e+09», so the off time was never deducted. The
time is now stored as two integers; an implausible value resumes without deduction and shows «Off time unknown,
resumed without deduction». Returning to the first flight mode without a matching name announces «Normal». Manual:
switch off the flight mode announcement if the model plays its own.*

## 0.3.2 (22.11.2026)

- F3K-Runde fortsetzen: Die Auszeit wurde nie abgezogen, weil beim Lesen ein leeres Feld (ohne Poker-Ziel) die
  Uhrzeit verschob. Behoben.
- Rückfrage «Runde fortsetzen?» zeigt die Restzeit nach Abzug der Auszeit. Ist die Zeit schon abgelaufen, wird die
  Runde als beendet geladen (Hinweis «F3K-Runde abgelaufen, beendet»). «Abbrechen» beendet die Runde und sichert sie.
- Solange die Rückfrage offen ist, bleibt die Runde als laufend mit der alten Uhrzeit gesichert.
- Sprachansagen werden auch nach «reload SCRIPTS» gefunden (Skriptordner, sonst relativ).
- Update von 0.3.0: Die Startliste wird einmal am alten Ort gelesen, falls im Skriptordner noch keine Datei liegt.
- Automatische Sensorsuche beim ersten Start sucht weiter, bis Höhe, Vario, RX-Akku und Empfang belegt sind.

*EN: Resume F3K round: the off time was never deducted because an empty field (no poker target) shifted the saved
clock time when reading. Fixed. «Resume round?» shows the remaining time after the deduction; an expired round loads
as ended («F3K round expired, ended»); «Cancel» ends and saves the round. While the question is open, the round stays
saved as running with the old clock time. Voice files are found after «reload SCRIPTS». Update from 0.3.0: the launch
list is read once from the old location. Automatic sensor search on first start continues until altitude, vario, RX
battery and link are assigned.*

## 0.3.1 (22.11.2026)

- Nach «reload SCRIPTS» ruft Ethos die Widget-Funktionen auch ohne Widget auf: kein Fehler mehr im Log.
- F3K-Runde: wird sofort beim Start, beim Ende und bei der Landung gesichert (nicht mehr alle 30 s); nach Neuladen
  erscheint «Runde fortsetzen?». Skriptdateien und Daten werden über den Ordner des Skripts geladen.
- Sensorsuche: RX-Akku nimmt nicht mehr «Empf.» (zweiter RSSI-Wert), sondern «Empf.-Batt.» (AppID 0xF104); Höhe
  (0x0100) und Vario (0x0110) werden über die AppID zugewiesen.

*EN: After «reload SCRIPTS» no more errors in the log (callbacks without widget). F3K round is saved at start, end and
landing and offers «Resume round?» after reload. Scripts and data load via the script folder. Sensor search: RX battery
no longer picks «Empf.» (second RSSI value) but 0xF104; altitude 0x0100 and vario 0x0110 assigned by AppID.*

## 0.3.0 (22.11.2026)

- Ein Layout für alle Modelle: `Standard.dlg.lua` gilt für jedes Modell ohne eigene Studio-Datei (gesucht an
  denselben Orten). Reihenfolge: Wahl im Menü, Datei des Modells, Standard, eingebaute Seite.
- Menü «Studio-Layout»: Eintrag «Standard (alle Modelle)», «automatisch» zeigt in Klammern, was gerade gilt.
- Änderungen am Sender (`.funke.lua`) bleiben pro Modell, auch mit Standard-Layout. Info-Datei: `studioWahl`
  «standard». Update ohne Verlust (kein neues Speicherformat).

*EN: One layout for all models: `Standard.dlg.lua` applies to every model without its own studio file. Order: menu
choice, model file, default, built-in page. Menu entry «Default (all models)», «automatic» shows what applies. Radio
changes stay per model.*

## 0.2.0 (22.11.2026)

- Flugphasen werden mit Namen angesagt (Start, Zoom, Speed, Thermik, Strecke, Landung, Normal; erkannt am Namen der
  Ethos-Flugphase, deutsch und englisch), je Phase im Menü wählbar: automatisch, festes Wort oder aus.
- F3K Poker (E) mit Zielzeiten (−/+, W = Ende Arbeitszeit) und Wertung nach Reglement.
- Laufende F3K-Runde übersteht das Ausschalten: Rückfrage «Runde fortsetzen?».
- Sprachansagen deutsch und englisch (21 Dateien je Sprache).
- Lua-Studio-Format 2 (ohne Symbole): eigene Ansicht der Seite FLUG, Grenzen, Vorlagen.
- Anleitung (deutsch, englisch), Wiki, README englisch und deutsch, Lizenz GPL-3.0.

## 0.1.0 (22.11.2026)

- Erste Fassung (Etappe 1): Seiten FLUG (Flugphase als farbiges Band, Flugzeit, Wurfhöhe mit Bestwert, Vario nur als
  Anzeige, Höhe, Empfänger-Akku, Empfang), F3K (alle Aufgaben A–N nach FAI SC4 Vol F3 2025, Arbeitszeit mit Ansagen,
  Wertung) und STARTS (letzte 50 Starts, jeder einzeln löschbar, alle löschen).
- Start und Landung automatisch oder per Schalter; Wurf endet automatisch, bei «Schalter aus» (z. B. Snapflap) oder beim
  Verlassen einer Flugphase.

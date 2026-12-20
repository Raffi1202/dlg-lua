# Display

Four pages: **FLIGHT**, **ELECTRICS**, **LAUNCHES**, **F3K**. Switch with the buttons at the bottom, by swiping, with the rotary encoder (right: next page up to page 4, left: back) or in full screen by tapping the page counter at the top right (next page, after 4 back to 1).

In smaller widget windows (e.g. 784 × 316, 472 × 210) DLG draws a **compact view**: bar with flight time, state and link, flight mode band, 2 × 4 fields (two places free for Lua-Studio) and the buttons; all four pages exist in compact form too. Below 300 × 150 pixels DLG shows only the name and the flight time.

![Compact](../../docs/bilder-simulator/DLG%20-%20Sim%20784x316%2035%20Kompakt%20FLUG.png)

## FLIGHT
![FLIGHT](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2019%20Englisch%20Alarm.png)

- **Flight mode** band on top: name from Ethos, colour per mode. On a change the name is announced (Launch, Zoom, Speed, Thermal, Cruise, Landing, Normal; otherwise «Flight mode» and the number).
- **Flight time** of the running flight (otherwise the last one) and the launch number.
- **Launch height**: live during the launch, then the value of this launch; below the best of the list.
- **Vario**: number and bar (climb green, sink in accent colour: amber in dark, orange in light). Display only – no vario tone, no thermal hint.
- **Altitude** with Max (highest altitude of the flight), **RX battery** and **Link** with their min values. These secondary values are grey.
- A sensor that stops sending (Ethos reports it lost after about 5 s) shows a dash instead of the last value.

## Link (reception)
The search takes **VFR** (0xF010) first, then **RX VFR** (0xF011), otherwise **RSSI** (or an LQ sensor). The Link tile shows the value large (**«97 %»**, without VFR **«80 dB»**) and below in small type the kind (VFR, RSSI or LQ) with the min value (in a small compact window only the min value); the heading stays «LINK». The header bar shows «VFR 97 %» or «RSSI 80 dB». The same value, with the same unit, appears in the header bar, the alarms and the announcements. Warning and alarm limits apply to the displayed value (% for VFR, dB for RSSI; the menu field shows the matching unit). A VFR value outside 0 to 120 % counts as «no value» (dash) in the tile and the header bar.

When setting up and when you press «Search» in the menu, DLG takes VFR instead of an RSSI set by the search (the old minimum is cleared because it was in dB); during operation the source never changes, and the background search only fills empty fields. A source chosen by hand in the menu stays. If the VFR sensor only appears later (the header bar already shows «VFR», the tile still «RSSI»), press «Search» in the menu: the tile then shows VFR too.

## Values DLG ignores
A value outside its plausible range counts as «no value» (dash) and never becomes a minimum or maximum: altitude –500 … 5000 m, vario ±60 m/s, receiver battery 0 … 30 V, link 0 … 120. The receiver battery (sensor «RxBatt», 0xF104) is converted to volts by Ethos (raw value 0 … 255 × 0.0517 V, e.g. 100 = 5.17 V); DLG uses the value from Ethos without any factor of its own.

## Header bar
On top of every page: up to 3 **pills** on the left, up to 3 **fields** on the right, and always the **page counter** at the far right (e.g. 1/4, tap = next page). Default: state · flight mode | VFR · flight number. DLG finds the VFR sensor by itself. Without VFR the VFR field shows the RSSI in dB (label «RSSI»); the field «LQ» only shows a real LQ sensor.

Menu › Display › **Header pill 1–3** and **Header field 1–3**:
- Pill: off, State, Flight mode
- Field: off, VFR, RSSI, LQ, Receiver battery, Radio battery, Signal bars, Flight time, Clock, Model name, Flight number

![Header bar menu (German display)](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2003%20Menue%20Anzeige%20Kopfleiste.png)

## ELECTRICS
On top the receiver battery with its voltage; with a cell sensor (menu › Sensors › «Cell sensor RX batt.») one bar per cell (empty 3.3 V, full 4.2 V), Δ between the highest and the lowest cell and the min value, otherwise one bar for the whole battery (full at 8.4 V). Below the link with its kind and min value and, if chosen, the 900 MHz link with its min value (menu › Sensors › «Link 900 MHz», display only).

![ELECTRICS](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2034%20Englisch%20Seite%20ELEKTRIK.png)

## LAUNCHES
The last 50 launches (newest on top) with launch height and flight time, the best in green. **X** deletes one launch (with question; later numbers move up), **DELETE ALL** clears the list and the min values. Without touch: menu «Delete launch no.» / «Delete all launches».

![LAUNCHES](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2028%20Englisch%20Seite%20STARTS.png)

## Theme: light or dark

Menu › Display › **Theme**: **Like radio** (default) follows the radio (System › General › Theme) and switches within about one second. **Light** or **Dark** apply regardless of the radio. The colours keep their meaning.

![Light](../../docs/bilder-simulator/DLG%20-%20Sim%20hell%20800x480%2004%20Normal.png)

See also: [F3K](F3K.md) · [Alarms](Alarms.md)

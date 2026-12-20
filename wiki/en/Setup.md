# Setup

1. Model › Displays › add a display with layout **full screen**, choose the widget **DLG**.
2. Switch on the receiver. Within a few seconds DLG assigns the sensors (note on top: «n sensors assigned automatically»). The search keeps running as long as one of the four sensor fields (altitude, vario, receiver battery, link) is empty and telemetry is active: every 5 s for the first 10 tries, then every 30 s.
3. Open the widget menu (tap the widget in Model › Displays) and check the groups:

| Group | What to set |
|---|---|
| Sensors | Altitude, Vario, Receiver battery, Link (VFR/LQ), Cell sensor RX batt., Link 900 MHz (both for the ELECTRICS page). «Find sensors automatically» › «Search (empty only)» fills empty fields and replaces an RSSI entered by the search with VFR; a source chosen by hand stays (after updating from 0.6.0 or older an RSSI/LQ in the Link field, i.e. anything but VFR, counts as entered by the search). The Link field takes VFR first (then RX VFR, otherwise RSSI/LQ); see [Display](Display.md#link-reception). |
| Launch and landing | Detect launch: automatic (climb above «Launch from climb», default 4.0 m/s) or switch. Detect landing: automatic (below «Landing below alt.», default 2 m, calm for 5 s) or switch. |
| Launch height | «Launch ends at»: automatic (first sink, max 6 s), switch off (e.g. snapflap) or leaving flight mode (no. 1–8). |
| F3K | Task, working time switch, poker target time, announce working time. |
| Flight modes | Colour and voice per flight mode 1–8 (voice: automatic by name, fixed word or off). |
| Limits (0 = off) | Warning and alarm for altitude, RX battery, link. |
| Announcements | Launch height, flight mode change, flight time on landing. |
| Display | Language: as the radio / Deutsch / English. Theme: Like radio / Light / Dark. |

![Menu](../../docs/bilder-simulator/DLG%20-%20Sim%20800x480%2003%20Menue.png)

Next: [Display](Display.md)

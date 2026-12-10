-- DLG 0.6.1: Suche für das Empfangsfeld (lq): VFR 0xF010 vor RX VFR 0xF011 vor RSSI/LQ (Name); Belegtes bleibt.
-- Aufruf im Repo: /opt/homebrew/opt/lua@5.4/bin/lua test/suche-vfr-test.lua
local fehler = 0
local function pruef(bed, text) if not bed then fehler = fehler + 1 print("FEHLER: " .. text) end end
CATEGORY_TELEMETRY_SENSOR, UNIT_METER_PER_SECOND = 1, 2
local SENS = {}
system = { getSources = function() return SENS end }
local function sensor(name, id)
  return { name = function() return name end, appId = function() return id end, unit = function() return nil end }
end
local suche = assert(loadfile("src/dlg/suche.lua"))()
local vfr, rxvfr, rssi, lq = sensor("VFR 2.4G", 0xF010), sensor("RX VFR", 0xF011), sensor("RSSI", 0xF101), sensor("LQ", 0x0E00)
local function lauf(liste, cfg) SENS = liste local w = { cfg = cfg or {} } suche(w) return w.cfg end
pruef(lauf({ rssi, vfr }).lq == vfr, "VFR vor RSSI erwartet")
pruef(lauf({ rxvfr, rssi, vfr }).lq == vfr, "VFR vor RX VFR erwartet")
pruef(lauf({ rssi, rxvfr }).lq == rxvfr, "RX VFR vor RSSI erwartet")
pruef(lauf({ rssi }).lq == rssi, "ohne VFR RSSI erwartet")
pruef(lauf({ lq }).lq == lq, "ohne VFR LQ erwartet")
pruef(lauf({ rssi, vfr }, { lq = rssi }).lq == rssi, "gesetztes Feld muss bleiben")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

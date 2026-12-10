-- Simulator-Makro: gelöschter Telemetriesensor auf echter Firmware (Ethos 26.2.0). Läuft über test/geloescht-sim.json.
-- Misst: nach sensor:drop() meldet die gemerkte Quelle name() "---", appId() nil, value() 0 (auch bei gleichnamigem
-- Neuanlage), und DLG (kern.lua, pruefeGeloescht) leert daraufhin das Feld; Schalter bleibt.
local aus, fehler = {}, 0
local function melde(t) aus[#aus + 1] = t end
local function pruefe(name, ok) if not ok then fehler = fehler + 1 melde("FEHLER " .. name) else melde("ok " .. name) end end
local function app(q) local ok, v = pcall(q.appId, q) return ok and v or nil end
local function nm(q) local ok, v = pcall(q.name, q) return ok and v or "?" end
local function val(q) local ok, v = pcall(q.value, q) return ok and v or nil end
local function neu(id, name)
  local s = model.createSensor({ type = SENSOR_TYPE_SPORT, appId = id, physId = 0 })
  if s and name then pcall(s.name, s, name) end
  return s
end
local s1 = neu(0x0100, "Alt")
local s2 = neu(0x0110, "Vario")
local liste = system.getSources(CATEGORY_TELEMETRY_SENSOR) or {}
local qAlt, qVario
for _, q in ipairs(liste) do
  if app(q) == 0x0100 then qAlt = q elseif app(q) == 0x0110 then qVario = q end
end
pruefe("Sensoren angelegt und als Quelle gefunden", qAlt ~= nil and qVario ~= nil)
local K = loadfile("/scripts/dlg/kern.lua")()
K.DIR = "/scripts/dlg/"
local w = K.neu()
w.cfg.hoehe, w.cfg.vario = qAlt, qVario
K.pruefeGeloescht(w, 100)
K.pruefeGeloescht(w, 101)
pruefe("vorhandene Sensoren bleiben im Feld", w.cfg.hoehe ~= nil and w.cfg.vario ~= nil)
pcall(s1.drop, s1)
melde(string.format("nach drop: name=%s appId=%s value=%s", nm(qAlt), tostring(app(qAlt)), tostring(val(qAlt))))
pruefe("gelöschte Quelle: name «---», appId nil", nm(qAlt) == "---" and app(qAlt) == nil)
local t = 102
for _ = 1, 8 do t = t + 1 K.pruefeGeloescht(w, t) end
pruefe("DLG leert das Feld Höhe", w.cfg.hoehe == nil)
pruefe("Feld Vario bleibt", w.cfg.vario == qVario)
local neuAlt = neu(0x0100, "Alt")
melde(string.format("nach Neuanlage: alte Quelle name=%s appId=%s", nm(qAlt), tostring(app(qAlt))))
pruefe("alte Quelle zeigt nicht auf den neuen Sensor", nm(qAlt) == "---")
melde(fehler == 0 and "MAKRO: alles bestanden" or ("MAKRO: " .. fehler .. " Fehler"))
print(table.concat(aus, "\n"))

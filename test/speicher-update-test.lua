-- DLG: Update des Speichers über den echten Weg von Ethos (K.lies = read, K.wecke = wakeup, K.schreibe = write).
-- Vorversion (älteres FORMAT im Widget-Speicher, Schalter SF↑ member 15, Kanal 4, Telemetrie-Sensor im Schalterfeld):
--   1. Ethos speichert, bevor ein wakeup lief: write bleibt beim älteren FORMAT, nach Neustart sind alle Schalter da.
--   2. Die Datei lässt sich nicht schreiben: write bleibt beim älteren FORMAT, nach Neustart sind alle Schalter da.
--   3. Normal: Datei geschrieben, danach write im neuen FORMAT (nur Sensoren), Schalter kommen aus der Datei.
--   4. Vorrang: Datei mit Schalter A (q_-Zeile), älterer Widget-Speicher mit Schalter B: es gilt B.
-- Gegenprobe: derselbe Ablauf mit abgeschalteter Absicherung (felder.lua schreibt immer das neue FORMAT) muss bei 1
-- und 2 Schalter verlieren, sonst prüft der Test nichts.
-- Aufruf aus dem Projektordner: lua test/speicher-update-test.lua [Git-Stand der Vorversion, Standard main]
local L = arg[-1] or "lua"
local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end
if arg[1] ~= "--innen" then
  local stand = arg[1] or "main"
  local p = io.popen("mktemp -d") local tmp = p:read("l") p:close()
  local skript = arg[0]
  local function kopie(name)
    local d = tmp .. "/" .. name
    assert(os.execute("mkdir -p " .. q(d .. "/daten") .. " && cp -R src/dlg/. " .. q(d)), "Kopie nicht angelegt")
    assert(os.execute("git show " .. q(stand .. ":src/dlg/felder.lua") .. " > " .. q(d .. "/felder-alt.lua")),
      "felder.lua aus " .. stand .. " fehlt (aus dem Projektordner starten)")
    return d
  end
  print("Vorversion: " .. stand)
  local d1 = kopie("normal")
  local ok1 = os.execute("cd " .. q(d1) .. " && " .. q(L) .. " " .. q(os.getenv("PWD") .. "/" .. skript) .. " --innen normal")
  -- Gegenprobe: Absicherung in der Kopie abschalten
  local d2 = kopie("gegenprobe")
  local f = assert(io.open(d2 .. "/felder.lua")) local t = f:read("a") f:close()
  local alt = "if w.speicherAlt and QUELLEN_JE_FORMAT[w.speicherAlt] then"
  assert(t:find(alt, 1, true), "Gegenprobe: Stelle in felder.lua nicht gefunden")
  t = t:gsub(alt:gsub("%p", "%%%0"), "if false then")
  f = assert(io.open(d2 .. "/felder.lua", "w")) f:write(t) f:close()
  local ok2 = os.execute("cd " .. q(d2) .. " && " .. q(L) .. " " .. q(os.getenv("PWD") .. "/" .. skript) .. " --innen gegenprobe")
  print((ok2 and "ok    " or "FEHLER ") .. "Gegenprobe: ohne Absicherung gehen Schalter verloren (Test schlägt an)")
  local gut = ok1 and ok2
  print(gut and "ERGEBNIS: kein Fehler" or "ERGEBNIS: FEHLER")
  os.exit(gut and 0 or 1)
end

-- ===== innen: läuft in einer Kopie von src/dlg =====
local GEGENPROBE = arg[2] == "gegenprobe"
local function nichts() end
lcd = setmetatable({ RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  getTextSize = function(t) return #tostring(t) * 9, 18 end, getWindowSize = function() return 800, 480 end,
  isVisible = function() return true end }, { __index = function() return nichts end })
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
CENTERED, LEFT, RIGHT = 1, 0, 2
local uhr = 0
os.clock = function() return uhr end
os.mkdir = os.mkdir or function() return true end
model = { name = function() return "Test" end, path = function() return "TEST/test.bin" end, dirty = nichts }
CATEGORY_NONE, CATEGORY_SWITCH_POSITION, CATEGORY_CHANNEL, CATEGORY_TELEMETRY_SENSOR = 0, 10, 16, 22
local REG = {}
local function Q(kat, m, name)
  local x = { value = function() return -1024 end, category = function() return kat end, member = function() return m end,
    options = function() return 0 end, name = function() return name end, stringValue = function() return "" end }
  if kat == CATEGORY_TELEMETRY_SENSOR then REG["n:" .. name] = REG["n:" .. name] or x else REG[kat .. "," .. m .. ",0"] = x end
  return x
end
system = { getVersion = function() return {} end, getLocale = function() return "de" end, playFile = nichts,
  playNumber = nichts, playTone = nichts, playHaptic = nichts, getSources = function() return {} end,
  listFiles = function() return {} end,
  getSource = function(s)                         -- wie gemessen: Fehlgriff liefert «---», Name: erster Treffer oder nil
    if type(s) == "string" then return REG["n:" .. s] end
    if type(s) == "table" and s.category and s.member then
      return REG[s.category .. "," .. s.member .. "," .. (s.options or 0)] or { value = function() return 0 end, name = function() return "---" end }
    end
    return nil
  end }
-- Widget-Speicher wie Ethos: nach Reihenfolge, der Schlüssel zählt nicht
local band, pos = {}, 0
storage = { read = function() pos = pos + 1 return band[pos] end, write = function(_, v) band[#band + 1] = v end }
local echtOpen = io.open
local sperre = false                              -- true: Datei des Modells lässt sich nicht schreiben
io.open = function(p, m)
  if sperre and type(p) == "string" and p:find("daten/") and m and m:find("w") then return nil, "gesperrt" end
  return echtOpen(p, m)
end
local fehler = 0
local function pruef(was, ok) print((ok and "ok    " or "FEHLER ") .. was) if not ok then fehler = fehler + 1 end end
local A = assert(loadfile("felder-alt.lua"))() A.DIR = ""
local N = assert(loadfile("felder.lua"))()
local function leeren() os.remove(N.datei()) os.remove(N.datei() .. ".neu") end
local K = assert(loadfile("kern.lua"))()
local KANAL = { "swStart", "swLand", "swWurf", "swAz" }
-- Vorversion: Sensor und Schalter belegt, Widget-Speicher und Datei geschrieben
local function vorversion(sw)
  leeren()
  local w = { cfg = A.standard(), dauer = {}, liste = {}, name = "DLG" }
  w.cfg.hoehe = Q(CATEGORY_TELEMETRY_SENSOR, 0, "Hoehe")
  for name, x in pairs(sw) do w.cfg[name] = x end
  w.cfg.wurfV = 77
  band = {}
  A.schreibe(w)
  assert(A.schreibeText(A.textEinst(w) .. A.textListe(w)), "Datei der Vorversion nicht geschrieben")
  return #band
end
local SW = { swStart = Q(CATEGORY_SWITCH_POSITION, 15, "SF↑"), swLand = Q(CATEGORY_CHANNEL, 3, "K4"),
  swAz = Q(CATEGORY_TELEMETRY_SENSOR, 0, "AzSensor") }
local function lies() local w = K.neu() pos = 0 K.lies(w) return w end
local function speichern(w) band = {} K.schreibe(w) end
local function wecke(w, n) for _ = 1, n do uhr = uhr + 0.25 K.wecke(w) end end
local function gleich(w, sw)
  local weg = {}
  for _, name in ipairs(KANAL) do if w.cfg[name] ~= sw[name] then weg[#weg + 1] = name end end
  return #weg == 0, table.concat(weg, ", ")
end
local verlust = 0                                 -- für die Gegenprobe: Fälle mit verlorenen Schaltern

-- 1. write ohne vorherigen wakeup
local nAlt = vorversion(SW)
local w = lies()
local ok, weg = gleich(w, SW)
pruef("1. Update gelesen: Schalter aus dem älteren Widget-Speicher", ok)
speichern(w)
if not GEGENPROBE then pruef("1. write ohne wakeup: Widget-Speicher bleibt im älteren FORMAT (" .. #band .. " Werte)", #band == nAlt and band[1] ~= N.FORMAT) end
w = lies()
ok, weg = gleich(w, SW)
if not ok then verlust = verlust + 1 end
if not GEGENPROBE then pruef("1. nach Neustart alle Schalter da" .. (ok and "" or (" (verloren: " .. weg .. ")")), ok) end

-- 2. Datei nicht schreibbar
vorversion(SW)
w = lies()
sperre = true
wecke(w, 40)
pruef("2. Datei gesperrt: Schreiben schlägt fehl (Fehlerzeile)", w.fehler == "Datei schreiben")
speichern(w)
sperre = false
if not GEGENPROBE then pruef("2. write: Widget-Speicher bleibt im älteren FORMAT", band[1] ~= N.FORMAT) end
w = lies()
ok, weg = gleich(w, SW)
if not ok then verlust = verlust + 1 end
if not GEGENPROBE then pruef("2. nach Neustart alle Schalter da" .. (ok and "" or (" (verloren: " .. weg .. ")")), ok) end

-- 3. normaler Weg: Datei geschrieben, danach neues FORMAT
if not GEGENPROBE then
  vorversion(SW)
  w = lies()
  wecke(w, 40)
  local f = echtOpen(N.datei(), "r")
  local t = f and f:read("a") or "" if f then f:close() end
  pruef("3. Datei mit q_swStart=10,15,0, q_swLand=16,3,0, q_swAz=n:AzSensor, q_swWurf=",
    t:find("\nq_swStart=10,15,0\n", 1, true) and t:find("\nq_swLand=16,3,0\n", 1, true)
    and t:find("\nq_swAz=n:AzSensor\n", 1, true) and t:find("\nq_swWurf=\n", 1, true) and true or false)
  speichern(w)
  pruef("3. danach write im neuen FORMAT: " .. #band .. " Werte (fmt + 6 Sensoren + ende)", #band == 8 and band[1] == N.FORMAT)
  w = lies()
  ok, weg = gleich(w, SW)
  pruef("3. nach Neustart Schalter aus der Datei, Sensor und Zahl erhalten" .. (ok and "" or (" (verloren: " .. weg .. ")")),
    ok and w.cfg.hoehe ~= nil and w.cfg.wurfV == 77)
  speichern(w)
  pruef("3. weiteres write bleibt im neuen FORMAT", band[1] == N.FORMAT)

  -- 4. Vorrang: Datei hat Schalter A (von eben), älterer Widget-Speicher Schalter B (Vorversion nach Rückweg)
  local B = { swStart = Q(CATEGORY_SWITCH_POSITION, 20, "SG↓"), swLand = Q(CATEGORY_CHANNEL, 5, "K6"),
    swAz = Q(CATEGORY_SWITCH_POSITION, 1, "SA-") }
  local wa = { cfg = A.standard(), dauer = {}, liste = {}, name = "DLG" }
  for name, x in pairs(B) do wa.cfg[name] = x end
  band = {}
  A.schreibe(wa)                                  -- nur Widget-Speicher (die Datei behält die q_-Zeilen mit A)
  w = lies()
  ok, weg = gleich(w, B)
  pruef("4. älterer Widget-Speicher gilt vor q_-Zeilen der Datei" .. (ok and "" or (" (" .. weg .. ")")), ok)
end

if GEGENPROBE then
  print(string.format("Gegenprobe: in %d von 2 Fällen Schalter verloren", verlust))
  os.exit(verlust == 2 and 0 or 1)
end
print(fehler == 0 and "innen: kein Fehler" or ("innen: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

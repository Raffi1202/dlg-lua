-- Ohne Arbeitsordner gestartet (kein main.lua im aktuellen Ordner): Kopie von src/dlg mit Ordner daten/ in einem
-- Temp-Ordner anlegen und den Test dort laufen lassen (Exit-Code wird weitergegeben).
do
  local h = io.open("main.lua", "r")
  if h then h:close() else
    local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end
    local skript = arg and arg[0] or ""
    local p = io.popen("cd " .. q((skript:match("^(.*)/[^/]*$") or ".") .. "/..") .. " && pwd")
    local projekt = p:read("l") p:close()
    p = io.popen("mktemp -d") local tmp = p:read("l") p:close()
    assert(os.execute("mkdir -p " .. q(tmp .. "/daten") .. " && cp -R " .. q(projekt .. "/src/dlg/.") .. " " .. q(tmp)),
      "Arbeitsordner nicht angelegt")
    local rest = ""
    for i = 1, #arg do rest = rest .. " " .. q(arg[i]) end
    if ARG_STANDARD then rest = ARG_STANDARD(projekt, rest) end
    local ok = os.execute("cd " .. q(tmp) .. " && " .. q(arg[-1] or "lua") .. " " .. q(projekt .. "/test/" .. skript:match("[^/]*$")) .. rest)
    os.exit(ok and 0 or 1)
  end
end
local function nichts() end
local HOEHE = { 12, 14, 16, 20, 26, 34, 46 }
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
local schrift, W, H = 4, 800, 480
local TEXTE = {}
lcd = setmetatable({
  drawText = function(x, y, t) TEXTE[#TEXTE + 1] = tostring(t) end,
  RGB = function(r, g, b) return r * 65536 + g * 256 + b end,
  font = function(f) schrift = f end,
  getTextSize = function(t) return #tostring(t) * HOEHE[schrift] * 0.55, HOEHE[schrift] end,
  getWindowSize = function() return W, H end,
  isVisible = function() return true end,
}, { __index = function() return nichts end })
CENTERED, LEFT, RIGHT = 1, 0, 2
UNIT_METER, UNIT_SECOND, UNIT_MINUTE, UNIT_VOLT, UNIT_PERCENT = 1, 2, 3, 4, 5
local uhr = 0
os.clock = function() return uhr end
model = { name = function() return "Test" end, path = function() return "TEST/test.bin" end }
system = { getVersion = function() return {} end, getLocale = function() return "de" end, playFile = nichts,
  playNumber = nichts, playTone = nichts, playHaptic = nichts }
UNIT_DB = 6
CATEGORY_TELEMETRY_SENSOR = 1
local fehler = 0
local function pruef(was, ok) print((ok and "ok    " or "FEHLER ") .. was) if not ok then fehler = fehler + 1 end end
local function hat(t, s) for _, x in ipairs(t) do if x:find(s, 1, true) then return true end end return false end
-- Sensor wie von Ethos: Name, Application ID, Wert, Einheit (Text), lebt (state)
local function Q(id, nm, v, einh)
  local q = { lebt = true }
  q.appId = function() return id end
  q.name = function() return nm end
  q.unit = function() return nil end
  q.stringUnit = function() return einh or "" end
  q.value = function() return v end
  q.stringValue = function() return "" end
  q.state = function() return q.lebt end
  return q
end
local K = assert(loadfile("kern.lua"))()
K.DIR = ""
storage = { read = function() return nil end, write = function() end }
-- ===== DLG 0.6.1: Sensorsuche läuft weiter, Sensor-Ausfall, Platzhalter (Mac, ohne Simulator) =====
-- Aufruf aus dem Projektordner: lua test/ausfall-test.lua (legt die Kopie von src/dlg selbst an)
local uhr0 = 0
local function lauf(w, n, dt)
  for _ = 1, n do uhr0 = uhr0 + (dt or 1) os.clock = function() return uhr0 end w.v.tele = true pcall(K.wecke, w) end
end
-- 1. Suche läuft auch nach dem ersten Start (Einstellungen waren schon gelesen), solange Felder leer sind
local sensoren = {}
system.getSources = function() return sensoren end
local w = K.neu()
w.gelesen = true                                  -- vorher: Suche nur bei «nichts gespeichert»
lauf(w, 30)
pruef("1. ohne Sensoren nichts zugewiesen, Versuche gezählt (" .. tostring(w.nAuto) .. ")", w.cfg.hoehe == nil and (w.nAuto or 0) >= 3)
local vorher = w.nAuto
sensoren = { Q(0x0100, "Alt", 3, "m"), Q(0x0110, "Vario", 1, "m/s"), Q(0xF104, "RxBatt", 8, "V"), Q(0xF010, "VFR", 97, "%") }
lauf(w, 40)
pruef("1. später erscheinen die Sensoren: alle vier Pflichtfelder zugewiesen", w.cfg.hoehe and w.cfg.vario and w.cfg.rx and w.cfg.lq)
pruef("1. mit VFR kein Merker, Suche ruht", w.dauer.lqAuto == nil and K.autoFaellig(w, uhr0 + 1000) == nil)
-- 2. Drosselung: nach 10 Versuchen nur noch alle 30 s; nie öfter als alle 5 s
local w2 = K.neu()
sensoren = {}
local zaehler = 0
system.getSources = function() zaehler = zaehler + 1 return sensoren end
lauf(w2, 600, 1)                                  -- 600 s
pruef("2. in 600 s 10 Versuche alle 5 s, dann alle 30 s: etwa 20 bis 28 (ist " .. tostring(w2.nAuto) .. ")", w2.nAuto >= 20 and w2.nAuto <= 30)
-- 3. Ausfall: Ethos meldet state() = false -> Strich (nil), kein Altwert
local alt, vario, rx = Q(0x0100, "Alt", 34, "m"), Q(0x0110, "Vario", 2, "m/s"), Q(0xF104, "RxBatt", 8.02, "V")
local w3 = K.neu()
w3.cfg.hoehe, w3.cfg.vario, w3.cfg.rx = alt, vario, rx
lauf(w3, 3)
pruef("3. Sensoren leben: Werte da", w3.v.h == 34 and w3.v.vs == 2 and w3.v.rx == 8.02)
alt.lebt, vario.lebt, rx.lebt = false, false, false
lauf(w3, 3)
pruef("3. Sensoren ausgefallen: Strich statt Altwert", w3.v.h == nil and w3.v.vs == nil and w3.v.rx == nil)
alt.lebt = true
lauf(w3, 3)
pruef("3. Höhe kommt zurück", w3.v.h == 34 and w3.v.vs == nil)
-- 4. Platzhalter: vor dem Laden der Seite zeigt das Bild «...» und der Zähler «1/4» (0.7.0: vier Seiten)
local K4 = assert(loadfile("kern.lua"))()          -- frisches Modul: noch keine Seite geladen
K4.DIR = ""
local w4 = K4.neu()
local gezeigt = false
for i = 1, 6 do
  uhr0 = uhr0 + 1 os.clock = function() return uhr0 end
  w4.v.tele = true pcall(K4.wecke, w4)
  for k in pairs(TEXTE) do TEXTE[k] = nil end
  pcall(K4.zeichne, w4)
  if hat(TEXTE, "...") and hat(TEXTE, "1/4") then gezeigt = true end
end
pruef("4. Platzhalter «...» mit Seitenzähler 1/4 gezeigt", gezeigt)
-- 5. Befehlsgrenze: jeder Suchschritt bleibt bei 60 Sensoren weit unter 10 000 Befehlen (alt: eine Suche mit 41 Sensoren 11 083)
local viele = {}
for i = 1, 59 do viele[i] = Q(0x5000 + i, "Sensor " .. i, 1, "V") end
viele[60] = Q(0xF101, "RSSI", 80, "")
sensoren = viele
local M = assert(loadfile("suche.lua"))()
local w5 = K.neu()
local J = M.neu(w5)
local groesster, summe, schritte = 0, 0, 0
local ergebnis
repeat
  local n = 0
  debug.sethook(function() n = n + 1 end, "", 1)
  ergebnis = M.schritt(w5, J)
  debug.sethook()
  groesster, summe, schritte = math.max(groesster, n), summe + n, schritte + 1
until ergebnis ~= nil
pruef("5. Suche mit 60 Sensoren: grösster Schritt " .. groesster .. " Befehle (Summe " .. summe .. " in " .. schritte .. " Schritten)",
  groesster < 5000 and w5.cfg.lq == viele[60])
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

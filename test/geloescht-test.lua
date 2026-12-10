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
-- ===== DLG 0.6.1: gelöschte Sensoren leeren das Feld; Telemetrieverlust nie; Suche ersetzt nie (Mac, ohne Simulator) =====
-- Aufruf aus dem Projektordner: lua test/geloescht-test.lua (legt die Kopie von src/dlg selbst an)
-- Nachbildung der Messung im Ethos-Simulator 26.2.0: gelöschter Sensor -> name() "---", appId() nil, value() 0.
local uhr0 = 0
local function lauf(w, n, dt) for _ = 1, n do uhr0 = uhr0 + (dt or 1) os.clock = function() return uhr0 end w.v.tele = true pcall(K.wecke, w) end end
local function loesche(q) q.name = function() return "---" end q.appId = function() return nil end q.value = function() return 0 end end
local alt, vario, rx, lq = Q(0x0100, "Alt", 34, "m"), Q(0x0110, "Vario", 2, "m/s"), Q(0xF104, "RxBatt", 8, "V"), Q(0xF010, "VFR", 97, "%")
local schalter = Q(0x0A00, "SF", 1, "")
system.getSources = function() return {} end
local function neu()
  local w = K.neu()
  w.cfg.hoehe, w.cfg.vario, w.cfg.rx, w.cfg.lq, w.cfg.swStart = alt, vario, rx, lq, schalter
  return w
end
local w = neu()
lauf(w, 6)
pruef("1. alle Sensoren da: Felder belegt", w.cfg.hoehe == alt and w.cfg.vario == vario and w.cfg.rx == rx and w.cfg.lq == lq)
-- 2. Telemetrieverlust im Flug: Signal weg, Name bleibt -> nie ein Feld leeren
for _, q in ipairs({ alt, vario, rx, lq }) do q.lebt = false q.value = function() return 0 end end
lauf(w, 30)
pruef("2. Telemetrieverlust leert kein Feld", w.cfg.hoehe == alt and w.cfg.vario == vario and w.cfg.rx == rx and w.cfg.lq == lq)
pruef("2. Telemetrieverlust zeigt Strich", w.v.h == nil and w.v.lq == nil)
for _, q in ipairs({ alt, vario, rx, lq }) do q.lebt = true end
-- 3. Sensor gelöscht (name "---", appId nil): Feld leer, Merker weg, Anzeige Strich; Schalter bleibt
w.dauer.lqAuto = 1
local nAlt = alt.value
loesche(alt) loesche(lq)
lauf(w, 12)
pruef("3. gelöschte Höhe: Feld leer", w.cfg.hoehe == nil)
pruef("3. gelöschter Empfang: Feld leer, Merker weg", w.cfg.lq == nil and w.dauer.lqAuto == nil)
pruef("3. noch vorhandene Sensoren bleiben", w.cfg.vario == vario and w.cfg.rx == rx)
pruef("3. Schalter wird nie angefasst", w.cfg.swStart == schalter)
pruef("3. Anzeige: Strich statt Wert", w.v.h == nil and w.v.lq == nil)
-- 4. Gleichnamiger Sensor neu angelegt: die alte Quelle zeigt nicht auf ihn; die Suche darf das leere Feld füllen
local alt2 = Q(0x0100, "Alt", 50, "m")
system.getSources = function() return { alt2, vario, rx } end
lauf(w, 40)
pruef("4. Suche füllt das leere Feld wieder (neuer Sensor)", w.cfg.hoehe == alt2)
-- 5. Je Aufruf höchstens ein Feld geprüft: ein Aufruf löscht nie zwei Felder
local w5 = neu()
lauf(w5, 3)
local a5, l5 = Q(0x0100, "Alt", 1, "m"), Q(0x0110, "Vario", 1, "m/s")
w5.cfg.hoehe, w5.cfg.vario = a5, l5
loesche(a5) loesche(l5)
uhr0 = uhr0 + 5 os.clock = function() return uhr0 end
K.pruefeGeloescht(w5, uhr0)
local leer = (w5.cfg.hoehe == nil and 1 or 0) + (w5.cfg.vario == nil and 1 or 0)
pruef("5. ein Aufruf prüft höchstens ein Feld (leer: " .. leer .. ")", leer <= 1)
-- 6. Hintergrundsuche ersetzt nie eine belegte Quelle (für jedes Feld)
local w6 = K.neu()
local alt6 = Q(0x0100, "Alt", 10, "m")
w6.cfg.hoehe = alt6
local besser = Q(0x0101, "Alt", 20, "m")
local v6, r6, l6 = Q(0x0110, "Vario", 1, "m/s"), Q(0xF104, "RxBatt", 8, "V"), Q(0xF010, "VFR", 97, "%")
system.getSources = function() return { besser, v6, r6, l6 } end
lauf(w6, 40)
pruef("6. belegtes Feld Höhe bleibt, leere Felder werden gefüllt", w6.cfg.hoehe == alt6 and w6.cfg.vario == v6 and w6.cfg.rx == r6 and w6.cfg.lq == l6)
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

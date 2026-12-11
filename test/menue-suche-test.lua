-- DLG: Test «Suchen» im Menü (Nachprüfung 11.12.2026). Der Knopf setzt nur den Auftrag; die Suche läuft im wakeup,
-- je Aufruf unter 10 000 Befehlen, auch mit 100 Sensoren. Ergebnis wie bisher: VFR ersetzt ein von der Suche gesetztes
-- RSSI, am Ende der Hinweis «… Sensoren neu zugewiesen». Aufruf: lua test/menue-suche-test.lua (Exit 0 = kein Fehler)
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
local uhr0 = 0
local sensoren = {}
system.getSources = function() return sensoren end
local knopf
form = setmetatable({
  addLine = function(t) return { t = t } end,
  addButton = function(_, _, o) if knopf == nil and o and o.press then knopf = o.press end return {} end,
  addExpansionPanel = function() return { open = function() end } end,
}, { __index = function() return function() return {} end end })
for _, anz in ipairs({ 41, 60, 100 }) do
  local viele = {}
  for i = 1, anz - 2 do viele[i] = Q(0x5000 + i, "Sensor " .. i, 1, "V") end
  local rssi, vfr = Q(0xF101, "RSSI", 80, "dB"), Q(0xF010, "VFR", 97, "%")
  viele[anz - 1], viele[anz] = rssi, vfr
  sensoren = viele
  local w = K.neu()
  w.cfg.hoehe, w.cfg.vario, w.cfg.rx = viele[1], viele[2], viele[3]
  w.cfg.lq, w.dauer.lqAuto, w.dauer.lqKenn = rssi, 1, 1
  w.sp = 1
  knopf = nil
  K.menue(w)
  local n = 0
  debug.sethook(function() n = n + 1 end, "", 1)
  local ok = pcall(knopf)
  debug.sethook()
  pruef(anz .. " Sensoren: Knopf «Suchen» " .. n .. " Befehle (Ziel < 10000)", ok and n < 10000)
  local hoechst, runden = 0, 0
  while w.sucheJob and runden < 200 do
    runden = runden + 1
    uhr0 = uhr0 + 1 os.clock = function() return uhr0 end
    w.v.tele = true
    n = 0
    debug.sethook(function() n = n + 1 end, "", 1)
    pcall(K.wecke, w)
    debug.sethook()
    if n > hoechst then hoechst = n end
  end
  pruef(anz .. " Sensoren: Suche im wakeup fertig, höchstens " .. hoechst .. " Befehle je Aufruf (Ziel < 10000)", w.sucheJob == nil and hoechst < 10000)
  pruef(anz .. " Sensoren: VFR ersetzt das RSSI der Suche, Merker weg", w.cfg.lq == vfr and w.dauer.lqAuto == nil)
  pruef(anz .. " Sensoren: Hinweis «" .. tostring(w.hinweis) .. "»", type(w.hinweis) == "string" and w.hinweis:find("neu zugewiesen", 1, true) ~= nil)
end
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

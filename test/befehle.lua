-- ohne Argumente: grösste Studio-Datei, Design 2 (Dunkel)
ARG_STANDARD = function(projekt, rest)
  if rest == "" then return " '" .. projekt .. "/test/studio/gross.dlg.lua' 2" end
  return rest
end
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
-- Zählt die Lua-Befehle je Aufruf von wakeup (K.wecke) und paint (K.zeichne) auf dem Mac, ohne Simulator.
-- Schlimmster Fall: 50 Starts in der Liste, Flug und Wurf laufen, F3K-Runde mit vielen Flügen, Warnungen an,
-- alle vier Seiten (Linie 0.7.0: FLUG, ELEKTRIK mit 14 Zellen und 900 MHz, STARTS, F3K), alle Displaygrössen im
-- Vollbild und im Kompaktfenster. Grenzen nach Auftrag: paint < 10 000, wakeup < 5 000.
-- Misst auch event, read, write und configure (Menü). Endet mit Exit-Code 1 über einer harten Obergrenze.
-- Einfacher Aufruf aus dem Projektordner (legt den Arbeitsordner selbst an, beide Designs):
--   /opt/homebrew/opt/lua@5.4/bin/lua test/last-test.lua
-- Direkt (in einer Kopie von src/dlg mit Ordner daten/): lua <Projekt>/test/befehle.lua <gross.dlg.lua> [design 0|1|2]
local function nichts() end
local HOEHE = { 12, 14, 16, 20, 26, 34, 46 }
FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL = 1, 2, 3, 4, 5, 6, 7
local schrift, W, H = 4, 800, 480
-- Die Zeichenbefehle von Ethos sind C-Funktionen: auf dem Sender zählt ihr Aufruf als ein Befehl, ihr Inneres nicht.
-- Darum stehen sie hier als eigene Einträge (0.7.0); ohne Eintrag ginge jeder Aufruf zusätzlich über __index (Lua) und
-- würde mitgezählt. getTextSize bleibt als Lua-Funktion (zählt weiter mit, also eher zu hoch gemessen).
lcd = setmetatable({
  drawFilledRectangle = nichts, drawFilledCircle = nichts, drawText = nichts, drawLine = nichts, drawRectangle = nichts,
  drawAnnulusSector = nichts, drawFilledTriangle = nichts, drawCircle = nichts, color = nichts, invalidate = nichts,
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
local DESIGN = tonumber(arg and arg[2]) or 2         -- 2 = Dunkel, 1 = Hell
local store = {}
storage = { write = function(k, v) store[k] = v end, read = function(k) return store[k] end }
local stub
stub = setmetatable({}, { __index = function() return function() return stub end end, __call = function() return stub end })
form = stub
EVT_TOUCH, TOUCH_START, TOUCH_MOVE, TOUCH_END = 1, 1, 2, 3
EVT_KEY, KEY_ROTARY_RIGHT, KEY_ROTARY_LEFT = 2, 101, 102
OPTION_CELL_COUNT = 1000
OPTION_CELL_INDEX = function(i) return 1000 + i end
-- Linie 0.7.0: Vollbild und Kompaktfenster (784 × 316, 630 × 258, 472 × 210)
local GROESSEN = { { 800, 480 }, { 640, 360 }, { 480, 320 }, { 480, 272 }, { 784, 316 }, { 630, 258 }, { 472, 210 } }
local SEITEN = 4
local K = assert(loadfile("kern.lua"), "kern.lua fehlt: test/last-test.lua aus dem Projektordner starten")()
local w = K.neu()
w.cfg.design = DESIGN
w.cfg.lqWarn, w.cfg.lqAlarm, w.cfg.rxWarn, w.cfg.rxAlarm, w.cfg.aufgabe = 50, 35, 72, 65, 10
local Q = function(v) return { value = function() return v end, stringValue = function() return "" end } end
w.cfg.hoehe, w.cfg.vario, w.cfg.rx, w.cfg.lq = Q(40), Q(5), Q(6.0), Q(20)
-- Seite ELEKTRIK im schlimmsten Fall: Zellensensor mit 14 Zellen, Empfang 900 MHz
w.cfg.rxZellen = { value = function(_, o) if o == OPTION_CELL_COUNT then return 14 end return o and (3.6 + (o - 1000) * 0.02) or 50 end,
  stringValue = function() return "" end }
w.cfg.lq900 = Q(76)
-- Kanäle und Schalter (ab FORMAT 3 als Zeilen «q_<feld>=» in der Datei): alle vier belegt, damit read sie liest und
-- über system.getSource sucht (Schalter aus: kein Start, keine Landung)
local function S(kat, m) return { value = function() return -1024 end, stringValue = function() return "" end,
  category = function() return kat end, member = function() return m end, options = function() return 0 end,
  name = function() return "SF" end } end
w.cfg.swStart, w.cfg.swLand, w.cfg.swWurf, w.cfg.swAz = S(3, 15), S(8, 3), S(5, 2), S(3, 17)
-- Kopfleiste (0.6.0): vier Einstellungen (Werk, Zeichen, Texte, Empfang), jede über alle Grössen und Seiten; Flugphase, VFR und
-- Senderakku haben Werte, damit jede Pille und jedes Feld gezeichnet wird
w.qPhase, w.qVfr, w.qSender = Q(4), Q(87), Q(7.6)
w.qPhase.stringValue = function() return "Standard-Flugphase Thermik" end   -- langer Name: Pille wird gekürzt
local KOPFV = { { 1, 2, 0, 1, 10, 0 }, { 1, 2, 1, 5, 6, 4 }, { 2, 1, 2, 7, 8, 9 }, { 1, 2, 0, 2, 3, 1 } }
local function kopfWahl(k)
  local e = KOPFV[(k - 1) % #KOPFV + 1]
  w.cfg.kp1, w.cfg.kp2, w.cfg.kp3, w.cfg.kf1, w.cfg.kf2, w.cfg.kf3 = e[1], e[2], e[3], e[4], e[5], e[6]
end
for i = 1, 50 do w.liste[i] = { wurf = 40 + i % 15, t = 60 + i, hmax = 50 + i % 20 } end
w.f3k = { an = true, rest = 300, t0 = 0, fl = {}, starts = 0 }
for i = 1, 30 do w.f3k.fl[i] = 20 + i end
local ort = {}
local max = { wecke = 0, zeichne = 0, ereignis = 0, lies = 0, schreibe = 0, menue = 0 }
local function zaehle(name, ...)
  local n = 0
  debug.sethook(function() n = n + 1 end, "", 1)
  K[name](...)
  debug.sethook()
  if n > max[name] then max[name], ort[name] = n, string.format("%dx%d Seite %s%s", W, H, tostring(w.seite), w.studio and " Studio" or "") end
  return n
end
for kv = 1, #KOPFV do                               -- jede Kopf-Einstellung über alle Grössen und Seiten
for _, g in ipairs(GROESSEN) do
  W, H = g[1], g[2]
  for seite = 1, SEITEN do
    w.seite = seite
    for k = 1, 30 do
      uhr = uhr + 0.21
      kopfWahl(kv)
      zaehle("wecke", w)
      local n = zaehle("zeichne", w)
      if k == 30 then print(string.format("Kopf %d %dx%d Seite %d: paint %d", kv, W, H, seite, n)) end
    end
  end
end
end
print(string.format("Ohne Studio-Datei: wakeup %d, paint %d", max.wecke, max.zeichne))

-- Schlimmster Fall mit Studio-Datei: die grösste zulässige Datei (test/studio/gross.dlg.lua: 16 Plätze, 2 Kurven,
-- 24 Schmuck-Elemente, 24 Grenzen, 20 Wert-Anpassungen, alle Einstellungen) wird in Schritten geladen und
-- angewendet; danach alle Seiten und Grössen wie oben. SCRIPTS:/studio/ zeigt auf den Ordner studio/ der Kopie.
local quelle = assert(io.open(arg and arg[1] or "../test/studio/gross.dlg.lua", "r"))
local inhalt = quelle:read("a")
quelle:close()
os.execute("mkdir -p studio")
local f = assert(io.open("studio/Test.dlg.lua", "w"))
f:write(inhalt)
f:close()
local ioOpen = io.open
io.open = function(p, m)
  if type(p) == "string" then p = p:gsub("^SCRIPTS:/studio/", "studio/"):gsub("^SD:/scripts/studio/", "studio_sd/"):gsub("^RADIO:/scripts/studio/", "studio_radio/") end
  return ioOpen(p, m)
end
CATEGORY_TELEMETRY_SENSOR, CATEGORY_NONE = 1, 0
system.getSource = function() return { value = function() return 15 end, category = function() return 1 end,
  decimals = function() return 1 end, unit = function() return 1 end, stringValue = function() return "" end } end
system.getUnitName = function() return "V" end
-- VFR-Suche (vfr.lua) mit 60 Sensoren, VFR ganz hinten: jeder Schritt zählt als wakeup
do
  local liste = {}
  for i = 1, 60 do
    local id = i == 60 and 0xF010 or (0x0100 + i)
    liste[i] = { appId = function() return id end, value = function() return 90 end }
  end
  system.getSources = function() return liste end
  w.qVfr, w.vfrJob = nil, nil
  for _ = 1, 20 do uhr = uhr + 0.21 zaehle("wecke", w) if w.qVfr then break end end
  assert(w.qVfr == liste[60], "VFR-Quelle nicht gefunden")
  print("VFR-Suche: Quelle gefunden, wakeup bisher höchstens " .. max.wecke)
end
-- read/write/configure ohne Studio-Datei (volle Liste, laufende F3K-Runde)
for _ = 1, 3 do uhr = uhr + 2.5 zaehle("wecke", w) end
w.dateiOffen = true                                -- write mit offener Datei: schreibt erst die ganze Datei
zaehle("schreibe", w)
do                                                 -- getSource für Kanäle/Schalter: Quelle mit Namen (gefunden)
  local gs = system.getSource
  system.getSource = function(s) local q = gs(s) q.name = function() return "SF" end return q end
end
zaehle("lies", w)
assert(w.listeRoh and #w.listeRoh == 50, "Startliste nicht als Rohtext gemerkt")
assert(w.cfg.swStart and w.cfg.swAz, "Kanäle/Schalter nach read nicht aus der Datei gelesen")
while w.listeRoh do uhr = uhr + 0.05 zaehle("wecke", w) end   -- Startliste in Häppchen
assert(#w.liste == 50, "Startliste nach den Häppchen nicht vollständig: " .. #w.liste)
zaehle("menue", w)
w.dialog = nil
w.cfg.design = DESIGN
print(string.format("Ohne Studio-Datei: read %d, write %d, configure %d, Starts %d", max.lies, max.schreibe, max.menue, #w.liste))
K.studioNeu(w)                                     -- Studio-Datei neu suchen und anwenden (Zustand sonst wie oben)
local schritte = 0
W, H = 800, 480
for _ = 1, 400 do
  uhr = uhr + 0.11
  zaehle("wecke", w)
  zaehle("zeichne", w)
  schritte = schritte + 1
  if w.studioFertig and w.studio and not w.infoOffen then break end
end
w.cfg.design = DESIGN                              -- die Studio-Datei setzt design = 0
print(string.format("Studio-Datei: Zustand %s, %s Fehler, nach %d Aufrufen", tostring(w.studioZustand), tostring(w.studioFehler), schritte))
assert(w.studio, "Studio-Datei nicht geladen")
for _ = 1, 700 do uhr = uhr + 0.21 K.wecke(w) end    -- Kurven füllen (120 Punkte je Kurve), ohne zu zählen
for kv = 1, #KOPFV do                               -- jede Kopf-Einstellung über alle Grössen und Seiten
for _, g in ipairs(GROESSEN) do
  W, H = g[1], g[2]
  for seite = 1, SEITEN do
    w.seite = seite
    for k = 1, 30 do
      uhr = uhr + 0.21
      kopfWahl(kv)
      zaehle("wecke", w)
      local n = zaehle("zeichne", w)
      if k == 30 then print(string.format("Studio Kopf %d %dx%d Seite %d: paint %d", kv, W, H, seite, n)) end
    end
  end
end
end
w.funkeOffen = true                                -- Änderung im Menü: .funke.lua schreiben
for _ = 1, 10 do uhr = uhr + 0.5 zaehle("wecke", w) end
-- read/write/configure mit Studio-Datei, dann event: jedes Ziel auf jeder Seite antippen und wischen
w.dateiOffen = true                                -- write mit offener Datei: schreibt erst die ganze Datei
zaehle("schreibe", w)
zaehle("lies", w)
assert(w.listeRoh and #w.listeRoh == 50, "Startliste nicht als Rohtext gemerkt")
while w.listeRoh do uhr = uhr + 0.05 zaehle("wecke", w) end   -- Startliste in Häppchen
assert(#w.liste == 50, "Startliste nach den Häppchen nicht vollständig: " .. #w.liste)
w.cfg.design = DESIGN
for _ = 1, 400 do uhr = uhr + 0.11 K.wecke(w) K.zeichne(w) if w.studioFertig and w.studio then break end end
zaehle("menue", w)
for _, g in ipairs({ { 800, 480 }, { 784, 316 } }) do
W, H = g[1], g[2]
for seite = 1, SEITEN do
  w.seite, w.dialog = seite, nil
  uhr = uhr + 0.3 K.wecke(w) K.zeichne(w)
  for i = 1, (w.nZiele or 0) do
    local z = w.ziele[i]
    local x, y = z.x + z.b / 2, z.y + z.h / 2
    if z.id ~= "s" .. seite and not tostring(z.id):find("^ja_") then
      zaehle("ereignis", w, EVT_TOUCH, TOUCH_START, x, y)
      zaehle("ereignis", w, EVT_TOUCH, TOUCH_END, x, y)
      w.dialog, w.seite = nil, seite
    end
  end
  zaehle("ereignis", w, EVT_TOUCH, TOUCH_START, 600, 300)
  zaehle("ereignis", w, EVT_TOUCH, TOUCH_MOVE, 300, 300)
  zaehle("ereignis", w, EVT_TOUCH, TOUCH_END, 300, 300)
  w.seite = seite                                  -- Drehrad (Entscheid 5): rechts und links
  zaehle("ereignis", w, EVT_KEY, KEY_ROTARY_RIGHT, 0, 0)
  zaehle("ereignis", w, EVT_KEY, KEY_ROTARY_LEFT, 0, 0)
end
end
-- Drehrad und Seitenzähler: rechts 1 -> 4, links zurück; «weiter» springt von 4 auf 1
w.seite, w.dialog = 1, nil
for _ = 1, 5 do K.ereignis(w, EVT_KEY, KEY_ROTARY_RIGHT, 0, 0) end
assert(w.seite == 4, "Drehrad rechts: Seite " .. tostring(w.seite))
for _ = 1, 5 do K.ereignis(w, EVT_KEY, KEY_ROTARY_LEFT, 0, 0) end
assert(w.seite == 1, "Drehrad links: Seite " .. tostring(w.seite))
for i = 1, 4 do K.knopf(w, "weiter", uhr) assert(w.seite == i % 4 + 1, "Seitenzähler: Seite " .. tostring(w.seite)) end
print("Drehrad und Seitenzähler: ok")
print(string.format("Mit Studio-Datei: read %d, write %d, configure %d", max.lies, max.schreibe, max.menue))
-- Rundlauf: keine .neu-Datei liegt mehr, die Startliste ist vollständig zurückgelesen (oben geprüft)
local p = io.popen("ls daten 2>/dev/null")
local dateien = p:read("a") p:close()
local rund = not dateien:find("%.neu")
print((rund and "ok     " or "FEHLER ") .. " Rundlauf: Startliste 50 zurückgelesen, keine .neu-Datei")
-- Ziel für alle Aufrufe 10 000 im schlimmsten Fall (Entscheid User 30.11.2026), seit 0.6.0 auch configure
local ZIEL = { { "wecke", "wakeup", 10000 }, { "ereignis", "event", 10000 }, { "lies", "read", 10000 },
  { "schreibe", "write", 10000 }, { "zeichne", "paint", 10000 }, { "menue", "configure", 10000 } }
local fehler = rund and 0 or 1
for _, z in ipairs(ZIEL) do
  local ok = max[z[1]] < z[3]
  if not ok then fehler = fehler + 1 end
  print(string.format("%s %s  %d Befehle (Ziel < %d)", ok and "ok    " or "FEHLER", z[2], max[z[1]], z[3]))
end
print(string.format("Design %d, Ort der Höchstwerte: paint %s, wakeup %s", DESIGN, tostring(ort.zeichne), tostring(ort.wecke)))
print(fehler == 0 and "ERGEBNIS: alle Aufrufe unter dem Ziel" or ("ERGEBNIS: " .. fehler .. " Aufruf(e) über dem Ziel"))
if fehler > 0 then os.exit(1) end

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
-- ===== DLG 0.6.1: Empfang (VFR/RSSI), Merker «automatisch», Kachel, Kopfleiste, Min (Mac, ohne Simulator) =====
-- Aufruf aus dem Projektordner: lua test/empfang-test.lua (legt die Kopie von src/dlg selbst an)
local uhr0 = 0
local function lauf(w, n) for _ = 1, n do os.clock = function() return uhr0 end uhr0 = uhr0 + 1 w.v.tele = true pcall(K.wecke, w) end end
-- 1. Art und Einheit: VFR in %, RSSI in dB, LQ nach Namen
local vfr, rssi, lq = Q(0xF010, "VFR", 97, "%"), Q(0xF101, "RSSI", 80, ""), Q(0x0E00, "LQ", 99, "%")
local w = K.neu()
w.cfg.lq = vfr lauf(w, 4)
pruef("1. VFR: Art vfr, Einheit %", w.lqArt == "vfr" and w.eh.lq == "%" and w.un.lq == UNIT_PERCENT)
w.cfg.lq = rssi w.tE = -10 lauf(w, 4)
pruef("1. RSSI: Art rssi, Einheit dB (ist " .. tostring(w.eh.lq) .. ")", w.lqArt == "rssi" and w.eh.lq == "dB" and w.un.lq == UNIT_DB)
w.cfg.lq = lq w.tE = -10 lauf(w, 4)
pruef("1. LQ: Art lq", w.lqArt == "lq")
-- 2. Kachel Empfang: Überschrift bleibt, Wert «VFR 97 %» bzw. «RSSI 80 dB»
local function kachel(art, wert, einh)
  local S = assert(loadfile("seite1.lua"))()
  local Zl = assert(loadfile("zeichnen.lua"))()
  local ww = K.neu()
  ww.lqArt, ww.eh.lq, ww.v.lq, ww.v.tele = art, einh, wert, true
  local rec = {}
  local Z = setmetatable({ C = setmetatable({}, { __index = function() return 1 end }),
    zahl = function(x, n) return string.format("%." .. (n or 0) .. "f", x) end, zeit = function() return "0:00" end,
    wert = function(L, x, y, t) rec[#rec + 1] = t end, kasten = function(L, x, y, b, h, titel) rec[#rec + 1] = "T:" .. tostring(titel) end,
  }, { __index = function() return function() return 0 end end })
  ww.cfg.hoehe = nil
  S.zeichne(ww, Zl.layout(800, 480), Z)
  return rec
end
local r = kachel("vfr", 97, "%")
pruef("2. Kachel VFR: «VFR 97 %» (" .. table.concat(r, "|") .. ")", hat(r, "VFR 97 %") and hat(r, "T:EMPFANG"))
r = kachel("rssi", 80, "dB")
pruef("2. Kachel RSSI: «RSSI 80 dB»", hat(r, "RSSI 80 dB"))
-- 3. Kopfleiste: VFR-Feld ohne VFR zeigt RSSI in dB; Feld LQ nur bei LQ-Quelle
local KOPF = assert(loadfile("kopf.lua"))()
local function kopf(v, kf)
  local ww = K.neu()
  ww.v = v ww.cfg.kf1, ww.cfg.kf2, ww.cfg.kf3, ww.cfg.kp1, ww.cfg.kp2, ww.cfg.kp3 = kf[1], kf[2], kf[3], 0, 0, 0
  ww.T = { ok = "OK" } ww.zustand = "ok"
  local rec = {}
  local Z = setmetatable({ C = setmetatable({}, { __index = function() return 1 end }), punkt = false,
    breite = function() return 10 end,
    text = function(L, x, y, t) rec[#rec + 1] = tostring(t) return 10 end,
    strich = function() rec[#rec + 1] = "--" return 10 end,
  }, { __index = function() return function() return 0 end end })
  KOPF.zeichne(ww, { s = 1, W = 800, H = 480, klein = false, sb = 40, gp = 4 }, Z)
  return rec
end
r = kopf({ vfr = 97, rssi = nil, lq = 97, lqArt = "vfr", rssiEh = "dB" }, { 1, 0, 0 })
pruef("3. Kopf mit VFR: «97 %» und «VFR» (" .. table.concat(r, "|") .. ")", hat(r, "97 %") and hat(r, "VFR"))
r = kopf({ vfr = nil, rssi = 80, lq = 80, lqArt = "rssi", rssiEh = "dB" }, { 1, 0, 0 })
pruef("3. Kopf ohne VFR: «80 dB» und «RSSI» (" .. table.concat(r, "|") .. ")", hat(r, "80 dB") and hat(r, "RSSI") and not hat(r, "VFR"))
r = kopf({ vfr = 97, lq = 97, lqArt = "vfr", rssiEh = "dB" }, { 3, 0, 0 })
pruef("3. Kopf-Feld LQ bei VFR-Quelle: Strich statt «97 %»", hat(r, "--") and not hat(r, "97 %"))
r = kopf({ lq = 99, lqArt = "lq", rssiEh = "dB" }, { 3, 0, 0 })
pruef("3. Kopf-Feld LQ bei LQ-Quelle: «99 %»", hat(r, "99 %"))
-- 4. Min: 0 % ist ein gültiger Wert
local w4 = K.neu()
local nullq = Q(0xF010, "VFR", 0, "%")
w4.cfg.lq = nullq lauf(w4, 4)
pruef("4. Min bei 0 % Empfang ist 0 (ist " .. tostring(w4.dauer.lqMin) .. ")", w4.dauer.lqMin == 0)
-- 5. Automatik: RSSI wird gemerkt, später ersetzt VFR; Handwahl behält
local liste = { Q(0x0100, "Alt", 3, "m"), Q(0x0110, "Vario", 1, "m/s"), Q(0xF104, "RxBatt", 8, "V"), rssi }
system.getSources = function() return liste end
local w5 = K.neu()
lauf(w5, 40)
pruef("5. RSSI automatisch gesetzt, Merker 1", w5.cfg.lq == rssi and w5.dauer.lqAuto == 1)
w5.dauer.lqMin = 55
liste = { Q(0x0100, "Alt", 3, "m"), Q(0x0110, "Vario", 1, "m/s"), Q(0xF104, "RxBatt", 8, "V"), rssi, vfr }
uhr0 = uhr0 + 40
lauf(w5, 40)
pruef("5. Hintergrundsuche: bei RSSI mit Merker und neu erscheinendem VFR bleibt das Feld RSSI (Quelle wechselt im Betrieb nie)", w5.cfg.lq == rssi and w5.dauer.lqAuto == 1 and w5.dauer.lqMin == 55)
-- «Suchen» im Menü (suche(w, true)): VFR ersetzt den von der Suche gesetzten RSSI, Merker weg, Min zurück
local Msuche = assert(loadfile("suche.lua"))()
Msuche(w5, true)
pruef("5. «Suchen»: Feld wird VFR, Merker weg, Min zurück", w5.cfg.lq == vfr and w5.dauer.lqAuto == nil and w5.dauer.lqMin ~= 55)
local w6 = K.neu()
w6.cfg.hoehe, w6.cfg.vario, w6.cfg.rx, w6.cfg.lq = liste[1], liste[2], liste[3], rssi    -- von Hand gewählt: kein Merker
lauf(w6, 40)
Msuche(w6, true)
pruef("5. Handwahl RSSI bleibt trotz VFR (auch bei «Suchen»)", w6.cfg.lq == rssi)
-- 5b. Menü: Handwahl löscht den Merker
local setter, zeilen = {}, {}
local formAlt = form
form = setmetatable({
  addLine = function(t) local l = { t = t } zeilen[#zeilen + 1] = l return l end,
  addSourceField = function(l, p, get, set) setter[l.t] = set end,
  addExpansionPanel = function() return { open = function() end } end,
}, { __index = function() return function() return {} end end })
local w7 = K.neu()
w7.cfg.lq, w7.dauer.lqAuto, w7.dauer.lqMin = rssi, 1, 50
w7.sp = 1
K.menue(w7)
form = formAlt
local set = setter["Empfang (VFR/LQ)"]
pruef("5. Menü: Feld Empfang gefunden", set ~= nil)
if set then set(lq) end
pruef("5. Handwahl im Menü löscht Merker und Tiefstwert", w7.cfg.lq == lq and w7.dauer.lqAuto == nil and w7.dauer.lqMin == nil)
-- 6. Merker wird gespeichert und gelesen; «Alle Starts löschen» lässt ihn stehen
local F = assert(loadfile("felder.lua"))()
local w8 = K.neu()
w8.dauer.lqAuto = 1
F.schreibeDatei(w8)
local w9 = K.neu() K.lies(w9)
pruef("6. Merker aus Datei gelesen (lqAuto " .. tostring(w9.dauer.lqAuto) .. ")", w9.dauer.lqAuto == 1)
w9.dauer.rxMin = 7
K.knopf(w9, "alle", 1) K.knopf(w9, "ja_reset", 1)
pruef("6. Reset der Starts lässt Merker, löscht Tiefstwerte", w9.dauer.lqAuto == 1 and w9.dauer.rxMin == nil)
-- 7. Update von 0.6.0 (Nachprüfung 11.12.): alte Datei ohne d_lqKenn, im Feld Empfang ein RSSI -> Merker gesetzt,
--    «Suchen» trägt danach VFR ein. Eine neue Datei (mit d_lqKenn) und Handwahl RSSI bleibt ohne Merker.
do
  local qn = {}
  for _, name in ipairs(F.folge) do local f = F.feld(name) if f and f[2] == "q" then qn[#qn + 1] = name end end
  local function speicher(lqQuelle)
    return { read = function(k)
      if k == "fmt" or k == "ende" then return F.FORMAT end
      local i = type(k) == "string" and tonumber(k:match("^q(%d+)$"))
      if i and qn[i] == "lq" then return lqQuelle end
      return nil
    end, write = function() end }
  end
  local stAlt = storage
  os.remove(F.datei())
  local wa = K.neu()
  F.schreibeDatei(wa)                                -- Datei wie aus 0.6.0: ohne d_lqKenn, ohne d_lqAuto
  local roh = io.open(F.datei(), "r") local txt = roh and roh:read("a") or "" if roh then roh:close() end
  storage = speicher(rssi)
  local wb = K.neu() K.lies(wb)
  pruef("7. Update 0.6.0: RSSI im Feld Empfang bekommt den Merker (lqAuto " .. tostring(wb.dauer.lqAuto) .. ", Datei ohne lqKenn: " .. tostring(not txt:find("lqKenn")) .. ")",
    wb.cfg.lq == rssi and wb.dauer.lqAuto == 1 and not txt:find("lqKenn"))
  liste = { Q(0x0100, "Alt", 3, "m"), Q(0x0110, "Vario", 1, "m/s"), Q(0xF104, "RxBatt", 8, "V"), rssi, vfr }
  Msuche(wb, true)
  pruef("7. Update 0.6.0: «Suchen» trägt danach VFR ein", wb.cfg.lq == vfr and wb.dauer.lqAuto == nil)
  -- neue Datei (lqKenn gespeichert), Handwahl RSSI: kein Merker
  local wc = K.neu() wc.dauer.lqKenn = 1
  F.schreibeDatei(wc)
  local wd = K.neu() K.lies(wd)
  pruef("7. neue Datei mit Handwahl RSSI: kein Merker (lqAuto " .. tostring(wd.dauer.lqAuto) .. ")", wd.cfg.lq == rssi and wd.dauer.lqAuto == nil)
  storage = stAlt
end
os.remove(F.datei())
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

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
-- ===== Korrekturen nach Live-Test: G1 gelöschter Sensor sofort «kein Wert», G2 kein Ton im Nachlauf, G3 Sprache der Meldezeile,
-- G4 / B2 VFR ausserhalb 0 … 120 % ist Strich =====
-- Aufruf aus dem Projektordner: lua test/korrektur-test.lua (legt die Kopie von src/dlg selbst an)
local uhr0 = 0
local DATEIEN, ZAHLEN = {}, {}
system.playFile = function(p) DATEIEN[#DATEIEN + 1] = p end
system.playNumber = function(x) ZAHLEN[#ZAHLEN + 1] = x end
system.getSources = function() return {} end
local function lauf(w, n, dt) for _ = 1, n do uhr0 = uhr0 + (dt or 0.25) os.clock = function() return uhr0 end w.v.tele = true pcall(K.wecke, w) end end
local function loesche(q) q.name = function() return "---" end q.appId = function() return nil end q.value = function() return 0 end end
local function leere() DATEIEN, ZAHLEN = {}, {} end
local function neu(alt, vario, rx, lq)
  local w = K.neu()
  w.cfg.hoehe, w.cfg.vario, w.cfg.rx, w.cfg.lq = alt, vario, rx, lq
  w.cfg.rxAlarm, w.cfg.lqAlarm, w.cfg.hAlarm, w.cfg.pause, w.cfg.sprache = 60, 70, 60, 5, 1
  w.cfg.zahl = true
  K.grenzen(w)
  return w
end
local function hatDatei(s) for _, d in ipairs(DATEIEN) do if d:find(s, 1, true) then return true end end return false end

-- G1: gelöschter Empfängerakku (value 0, name "---") löst keinen Alarm und keine Ansage aus, auch vor dem Leeren des Feldes
local alt, vario, rx, lq = Q(0x0100, "Alt", 20, "m"), Q(0x0110, "Vario", 2, "m/s"), Q(0xF104, "RxBatt", 8, "V"), Q(0xF010, "VFR", 97, "%")
local w = neu(alt, vario, rx, lq)
lauf(w, 16)
pruef("G1. Ausgangslage: Akku 8 V gelesen, kein Alarm", w.v.rx == 8 and not w.v.rxAlarm)
loesche(rx)
w.tGeloescht = uhr0 + 100            -- Löschprüfung (gedrosselt) kommt vorerst nicht zum Zug
leere()
lauf(w, 20, 0.2)
pruef("G1. gelöschter Akku gilt sofort als kein Wert", w.v.rx == nil)
pruef("G1. kein Akku-Alarm, keine Ansage", not w.v.rxAlarm and not hatDatei("rxakku") and #ZAHLEN == 0)
-- echte 0 V bei lebendem Sensor bleibt ein Wert (Alarm)
local rx0 = Q(0xF104, "RxBatt", 0, "V")
local w1b = neu(alt, vario, rx0, lq)
lauf(w1b, 16)
pruef("G1. echter Wert 0 V (Name bleibt) wird geglaubt, Alarm", w1b.v.rx == 0 and w1b.v.rxAlarm)
-- gelöschter Empfang: Tiefstwert nicht auf 0 gesetzt
local lq2 = Q(0xF010, "VFR", 97, "%")
local w1c = neu(alt, vario, rx, lq2)
w1c.cfg.rx = Q(0xF104, "RxBatt", 8, "V")
lauf(w1c, 12)
loesche(lq2)
w1c.tGeloescht = uhr0 + 100
lauf(w1c, 12, 0.2)
pruef("G1. gelöschter Empfang: kein Wert, Tiefstwert nicht 0, kein Alarm", w1c.v.lq == nil and w1c.v.vfr == nil
  and (w1c.dauer.lqMin or 99) > 0 and not w1c.v.lqAlarm)
-- gelöschte VFR-Quelle der Kopfleiste
local vfrq = Q(0xF010, "VFR", 90, "%")
local w1d = neu(alt, vario, Q(0xF104, "RxBatt", 8, "V"), Q(0x0200, "RSSI", 80, "dB"))
w1d.qVfr, w1d.vfrJob = vfrq, false
lauf(w1d, 4)
loesche(vfrq)
w1d.v.tele = true
lauf(w1d, 2, 0.25)
pruef("G1. gelöschte Kopfleisten-VFR-Quelle: Strich statt 0 %", w1d.v.vfr == nil)
-- Prüfung leert rxMin beim Löschen des Akkus
local rx3 = Q(0xF104, "RxBatt", 7, "V")
local w1e = neu(alt, vario, rx3, lq)
lauf(w1e, 12)
local hatMin = w1e.dauer.rxMin ~= nil
loesche(rx3)
w1e.tGeloescht = nil
lauf(w1e, 16, 1)                     -- 0.7.0: sechs Sensorfelder im Umlauf (vorher vier), darum länger
pruef("G1. gelöschter Akku: Feld und Tiefstwert zurückgesetzt", hatMin and w1e.cfg.rx == nil and w1e.dauer.rxMin == nil)

-- G2: Alarm-Ursache weg: im Nachlauf (3 s) keine Ansage mehr, Anzeige bleibt
local rx2 = Q(0xF104, "RxBatt", 4, "V")
local w2 = neu(alt, vario, rx2, lq)
lauf(w2, 20, 0.25)
pruef("G2. Akku 4 V: Alarm an und angesagt", w2.v.rxAlarm and hatDatei("rxakku_alarm"))
rx2.value = function() return 8 end
leere()
lauf(w2, 4, 0.25)                    -- 1 s: Nachlauf läuft, Wiederholung (5 s) kann fällig werden
w2.meld.rxA.tAns = uhr0 - 100        -- Wiederholung wäre sofort fällig
w2.tAnsage = nil
lauf(w2, 8, 0.25)
pruef("G2. im Nachlauf bleibt der Alarm sichtbar", w2.v.rxAlarm == true)
pruef("G2. im Nachlauf keine Ansage, keine Zahl", not hatDatei("rxakku") and #ZAHLEN == 0)
lauf(w2, 20, 0.25)
pruef("G2. nach dem Nachlauf ist der Alarm aus", not w2.v.rxAlarm)
-- dieselbe Ursache kommt zurück: wieder angesagt
rx2.value = function() return 3 end
lauf(w2, 12, 0.25)
pruef("G2. Ursache wieder da: Alarm wird angesagt", hatDatei("rxakku_alarm"))

-- G3: mehrere gleichzeitige Meldungen in der gewählten Sprache
local alt3, rx3b, lq3 = Q(0x0100, "Alt", 90, "m"), Q(0xF104, "RxBatt", 3, "V"), Q(0xF010, "VFR", 10, "%")
for sp, erw in pairs({ [1] = "HÖHE HOCH  |  RX-AKKU TIEF  |  EMPFANG SCHWACH", [2] = "ALTITUDE HIGH  |  RX BATTERY LOW  |  LINK WEAK" }) do
  local w3 = neu(alt3, vario, rx3b, lq3)
  w3.cfg.sprache = sp
  K.grenzen(w3)
  lauf(w3, 20)
  pruef("G3. Sammelzeile Sprache " .. sp .. ": " .. tostring(w3.meldText), w3.meldText == erw)
  -- Sprache im Betrieb wechseln: die Zeile folgt
  w3.cfg.sprache = 3 - sp
  K.grenzen(w3)                    -- das Menü ruft nach jeder Änderung grenzen() (Sprache neu laden)
  lauf(w3, 8)
  local erw2 = (sp == 1) and "ALTITUDE HIGH  |  RX BATTERY LOW  |  LINK WEAK" or "HÖHE HOCH  |  RX-AKKU TIEF  |  EMPFANG SCHWACH"
  pruef("G3. nach Sprachwechsel: " .. tostring(w3.meldText), w3.meldText == erw2)
end

-- G4 / B2: VFR ausserhalb 0 … 120 % gilt als kein Wert (Kopfleiste und Feld)
for _, x in ipairs({ -1, 121 }) do
  local lq4 = Q(0xF010, "VFR", x, "%")
  local w4 = neu(alt, vario, Q(0xF104, "RxBatt", 8, "V"), lq4)
  local vq = Q(0xF010, "VFR", x, "%")
  w4.qVfr, w4.vfrJob = vq, false
  lauf(w4, 12)
  pruef("B2. VFR " .. x .. " %: Kopfleiste und Feld Strich", w4.v.vfr == nil and w4.v.lq == nil)
end
local w5 = neu(alt, vario, Q(0xF104, "RxBatt", 8, "V"), Q(0xF010, "VFR", 100, "%"))
w5.qVfr, w5.vfrJob = Q(0xF010, "VFR", 100, "%"), false
lauf(w5, 12)
pruef("B2. VFR 100 % bleibt ein Wert", w5.v.vfr == 100)
-- G4: Quelle mit AppID 0xF010 und Einheit dB wird als «VFR … %» geführt
local lq6 = Q(0xF010, "VFR", 3, "dB")
local w6 = neu(alt, vario, Q(0xF104, "RxBatt", 8, "V"), lq6)
lauf(w6, 16)
pruef("G4. AppID 0xF010 mit Einheit dB: Art vfr, Einheit %", w6.lqArt == "vfr" and w6.eh.lq == "%")
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))
os.exit(fehler == 0 and 0 or 1)

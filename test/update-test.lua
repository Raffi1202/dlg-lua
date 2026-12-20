-- DLG: Update-Test am Mac (Vorversion -> aktuelle Version). Widget-Speicher (Sensoren, Schalter) und Datendatei der
-- Vorversion werden mit der neuen felder.lua gelesen: alle Werte und die Startliste bleiben. Hat die Vorversion noch
-- kein «design» (bis 0.3.3), steht es danach auf 0 (Wie Funke).
-- Der Widget-Speicher arbeitet hier wie Ethos nach Reihenfolge (der Schlüssel zählt nicht). Kanäle und Schalter
-- (ab FORMAT 3 in der Datei als «q_<feld>=<category>,<member>,<options>» bzw. «n:<Name>») findet ein nachgestelltes
-- system.getSource wieder: Schalterstellung SF↑ (member 15), Kanal, logischer Schalter und ein Telemetrie-Sensor.
-- Aufruf aus dem Projektordner: lua test/update-test.lua            (Vorversion = letzter Tag, vor jedem Release)
--                          oder: lua test/update-test.lua <Git-Stand>   (z. B. main oder ein Commit)
--                          oder: lua test/update-test.lua <felder.lua alt> <felder.lua neu> <Arbeitsordner>
local ALT, NEU, ORD = arg[1], arg[2], arg[3]
if NEU == nil then
  local p = io.popen("mktemp -d") ORD = p:read("l") p:close()
  local stand = ALT
  if stand == nil then
    p = io.popen("git describe --tags --abbrev=0 2>/dev/null") stand = p:read("l") p:close()
    assert(stand and stand ~= "", "kein Tag gefunden: aus dem Projektordner starten oder Dateien angeben")
  end
  ALT, NEU = ORD .. "/felder-alt.lua", "src/dlg/felder.lua"
  assert(os.execute("git show " .. stand .. ":src/dlg/felder.lua > '" .. ALT .. "'"), "felder.lua aus " .. stand .. " fehlt")
  print("Vorversion: " .. stand)
end
os.execute("mkdir -p '" .. ORD .. "/daten'")
local fehler = 0
local function pruef(was, ok) print((ok and "ok    " or "FEHLER ") .. was) if not ok then fehler = fehler + 1 end end
-- Widget-Speicher wie Ethos 26.1.2: nach Reihenfolge, der Schlüssel zählt nicht. Ethos speichert bei jedem
-- Speichern des Modells neu; gelesen wird von vorn (Leseposition vor jedem Lesen zurück).
local speicher, pos = {}, 0
storage = { read = function() pos = pos + 1 return speicher[pos] end, write = function(_, v) speicher[#speicher + 1] = v end }
local function speichern(F, ww) speicher = {} F.schreibe(ww) end
local function lies(F, ww) pos = 0 return F.lies(ww) end
model = { path = function() return "TEST/update.bin" end, name = function() return "Update" end }
os.mkdir = os.mkdir or function() return true end
-- Kategorien (Werte frei gewählt, nur verschieden)
CATEGORY_NONE, CATEGORY_SWITCH_POSITION, CATEGORY_LOGIC_SWITCH, CATEGORY_CHANNEL, CATEGORY_TELEMETRY_SENSOR = 0, 3, 5, 8, 11
-- Quelle als Tabelle (wie ein Sensor/Schalter von Ethos); ins Verzeichnis eingetragen, damit getSource sie wiederfindet
local REG = {}
local function Q(n, kat, mem, opt, name, frei)
  local q = setmetatable({ n = n, value = function() return 0 end, category = function() return kat end,
    member = function() return mem end, options = function() return opt end, name = function() return name end },
    { __tostring = function() return "Q" .. n end })
  if not frei then
    if kat == CATEGORY_TELEMETRY_SENSOR then REG["n:" .. name] = REG["n:" .. name] or q
    else REG[string.format("%d,%d,%d", kat, mem, opt)] = q end
  end
  return q
end
-- getSource wie gemessen: Name = erster Treffer oder nil; {category, member, options} findet nie nil, ein Fehlgriff
-- liefert ein Objekt mit Name «---» (leerer Name bei Kanälen)
local nGet = 0
system = { getVersion = function() return {} end, getSource = function(s)
  nGet = nGet + 1
  if type(s) == "string" then return REG["n:" .. s] end
  if type(s) == "table" then
    local q = REG[string.format("%d,%d,%d", s.category or -1, s.member or -1, s.options or 0)]
    if q then return q end
    return Q(-1, s.category, s.member, s.options, s.category == CATEGORY_CHANNEL and "" or "---", true)
  end
  return nil
end }
-- Kanal- und Schalterfelder: Schalterstellung SF↑ (member 15), Kanal 4, logischer Schalter L3, Telemetrie-Sensor
local KANAL_Q = {
  swStart = { CATEGORY_SWITCH_POSITION, 15, 0, "SF↑" },
  swLand = { CATEGORY_CHANNEL, 3, 0, "CH4" },
  swWurf = { CATEGORY_LOGIC_SWITCH, 2, 0, "L3" },
  swAz = { CATEGORY_TELEMETRY_SENSOR, 0, 0, "Az-Sensor" },
}
local function lade(p) local F = assert(loadfile(p))() F.DIR = ORD .. "/" return F end
local A, N = lade(ALT), lade(NEU)
-- Vorversion: alle Einstellungen auf Nicht-Werkwerte setzen, Quellen belegen, speichern
local w = { cfg = A.standard(), dauer = { rxMin = 7.4 }, liste = { { wurf = 55, t = 70, hmax = 60 } }, name = "DLG" }
local n = 0
for _, name in ipairs(A.folge) do
  local f = A.feld(name)
  n = n + 1
  if f[2] == "q" then
    local k = KANAL_Q[name]
    if k then w.cfg[name] = Q(n, k[1], k[2], k[3], k[4]) else w.cfg[name] = Q(n, CATEGORY_TELEMETRY_SENSOR, 0, 0, "Sensor" .. n) end
  elseif f[2] == "b" then w.cfg[name] = not f[4]
  elseif f[2] == "w" and type(f[5]) == "table" then w.cfg[name] = f[5][#f[5]][2]
  elseif f[2] == "z" then w.cfg[name] = f[5] or f[4] end
end
speichern(A, w)
assert(A.schreibeText(A.textEinst(w) .. A.textListe(w)), "Datei der Vorversion nicht geschrieben")
local vorher = {}
for k, v in pairs(w.cfg) do vorher[k] = v end
-- Neue Version liest
local isQ = function(v) return type(v) == "table" and v.n ~= nil end
local w2 = { name = "DLG" }
local gefunden = lies(N, w2)
if N.startHappen then while not N.startHappen(w2, 10) do end end   -- ab 0.5.1: Startliste in Häppchen
pruef("Widget-Speicher gelesen", gefunden == true)
local gleich, abw = 0, {}
for k, v in pairs(vorher) do
  local x = w2.cfg[k]
  if (isQ(v) and isQ(x) and x.n == v.n) or x == v then gleich = gleich + 1 else abw[#abw + 1] = k .. ": " .. tostring(v) .. " -> " .. tostring(x) end
end
pruef("alle " .. gleich .. " Einstellungen der Vorversion gleich" .. (#abw > 0 and (" (" .. table.concat(abw, ", ") .. ")") or ""), #abw == 0)
if A.feld("design") == nil then
  pruef("design nach Update = 0 (Wie Funke), ist " .. tostring(w2.cfg.design), w2.cfg.design == 0)
end
pruef("Startliste erhalten", w2.liste and #w2.liste == 1)
if A.FORMAT ~= N.FORMAT then
  pruef("altes Speicherformat: Datei wird gleich neu geschrieben (Kanäle und Schalter in die Datei)", w2.dateiOffen == true)
end
-- Neue Einstellungen (z. B. Kopfleiste 0.6.0) stehen nach dem Update auf Werk
local werk, alt, neuAbw, nNeu = N.standard(), {}, {}, 0
for _, k in ipairs(A.folge) do alt[k] = true end
for _, k in ipairs(N.folge) do
  if not alt[k] then
    nNeu = nNeu + 1
    if w2.cfg[k] ~= werk[k] then neuAbw[#neuAbw + 1] = k .. "=" .. tostring(w2.cfg[k]) end
  end
end
pruef(nNeu .. " neue Einstellungen auf Werk" .. (#neuAbw > 0 and (" (" .. table.concat(neuAbw, ", ") .. ")") or ""), #neuAbw == 0)
-- Rundlauf: neue Einstellungen mit Nicht-Werkwerten schreiben und wieder lesen
for _, k in ipairs(N.folge) do
  local f = N.feld(k)
  if not alt[k] and f[2] == "w" and type(f[5]) == "table" then w2.cfg[k] = f[5][#f[5]][2] end
end
local soll = {}
for k, v in pairs(w2.cfg) do soll[k] = v end
if A.FORMAT ~= N.FORMAT then
  -- Ethos speichert, bevor die Datei im neuen Aufbau steht: der Widget-Speicher bleibt im älteren FORMAT (alle Quellen)
  speichern(N, w2)
  pruef("vor der Datei: write bleibt im älteren FORMAT " .. tostring(A.FORMAT), speicher[1] == A.FORMAT)
end
local textNeu = N.textEinst(w2)
assert(N.schreibeDatei(w2), "Datei der neuen Version nicht geschrieben")   -- wie der wakeup
speichern(N, w2)
local nSensor = 0
for _, name in ipairs(N.folge) do if N.feld(name)[2] == "q" and not (N.KANAL or {})[name] then nSensor = nSensor + 1 end end
print(string.format("info   Widget-Speicher der neuen Version: %d Werte (fmt + %d Sensoren + ende)", #speicher, nSensor))
pruef("Widget-Speicher: nur fmt, Sensoren und ende", #speicher == nSensor + 2)
if N.KANAL then
  for name, k in pairs(KANAL_Q) do
    local soll = k[1] == CATEGORY_TELEMETRY_SENSOR and ("n:" .. k[4]) or string.format("%d,%d,%d", k[1], k[2], k[3])
    pruef("Datei: q_" .. name .. "=" .. soll, textNeu:find("\nq_" .. name .. "=" .. soll:gsub("%p", "%%%0") .. "\n") ~= nil)
  end
end
local w3 = { name = "DLG" }
lies(N, w3)
if N.startHappen then while not N.startHappen(w3, 10) do end end
local rAbw = {}
for k, v in pairs(soll) do
  local x = w3.cfg[k]
  if not ((isQ(v) and isQ(x) and x.n == v.n) or x == v) then rAbw[#rAbw + 1] = k end
end
pruef("Rundlauf neue Version: alle Einstellungen gleich" .. (#rAbw > 0 and (" (" .. table.concat(rAbw, ", ") .. ")") or ""), #rAbw == 0)
pruef("Rundlauf neue Version: kein sofortiges Neuschreiben der Datei", w3.dateiOffen ~= true)
-- Rückweg: die Vorversion liest die Datei der neuen Version und verliert nichts (Sensoren, Einstellungen, Starts)
local w4 = { name = "DLG" }
local g4 = lies(A, w4)
if A.startHappen then while not A.startHappen(w4, 10) do end end
-- Hat die neue Version ein neues Speicherformat (0.7.0: FORMAT 2 mit zwei neuen Quellen am Ende), kennt die
-- Vorversion es nicht: dann fehlen ihr nur die Quellen (Sensoren, Schalter; neu zuweisen oder «Suchen»), alle Zahlen,
-- Auswahlen und die Startliste aus der Datei bleiben.
local neuesFormat = A.FORMAT ~= N.FORMAT
local zAbw, qWeg = {}, 0
for k, v in pairs(vorher) do
  local x = w4.cfg[k]
  if not ((isQ(v) and isQ(x) and x.n == v.n) or x == v) then
    if neuesFormat and isQ(v) and x == nil then qWeg = qWeg + 1 else zAbw[#zAbw + 1] = k end
  end
end
pruef("Rückweg: Vorversion liest Speicher", g4 == true)
if neuesFormat then
  print(string.format("info   Rückweg: Speicherformat %s -> %s, die Vorversion verliert %d Quellen (neu zuweisen)",
    tostring(A.FORMAT), tostring(N.FORMAT), qWeg))
end
pruef("Rückweg: alle Einstellungen der Vorversion gleich" .. (neuesFormat and " (ohne Quellen)" or "")
  .. (#zAbw > 0 and (" (" .. table.concat(zAbw, ", ") .. ")") or ""), #zAbw == 0)
pruef("Rückweg: Startliste erhalten", w4.liste and #w4.liste == 1)
if neuesFormat and N.KANAL then
  -- Wieder hoch nach einem Rückweg: Die Vorversion hat neue Schalter nur in den Widget-Speicher (altes FORMAT) geschrieben,
  -- in der Datei stehen noch die q_-Zeilen von vorher. Es gilt der Widget-Speicher (der neuere Stand).
  for name in pairs(N.KANAL) do
    if w4.cfg[name] == nil and A.feld(name) then w4.cfg[name] = Q(500 + #name, CATEGORY_SWITCH_POSITION, 20 + #name, 0, "S" .. name) end
  end
  speichern(A, w4)
  local w5 = { name = "DLG" }
  lies(N, w5)
  local abw5 = {}
  for name in pairs(N.KANAL) do
    if A.feld(name) and w5.cfg[name] ~= w4.cfg[name] then abw5[#abw5 + 1] = name end
  end
  pruef("wieder hoch: Schalter aus dem Widget-Speicher der Vorversion, nicht aus alten q_-Zeilen"
    .. (#abw5 > 0 and (" (" .. table.concat(abw5, ", ") .. ")") or ""), #abw5 == 0)
  -- Kaputte oder nicht mehr vorhandene Quellen in der Datei: Feld leer, kein Fehler
  assert(N.schreibeDatei(w5), "Datei nicht geschrieben")   -- erst die Datei, dann write im neuen FORMAT
  speichern(N, w5)
  local f = assert(io.open(N.datei(), "a"))
  f:write("q_swStart=" .. CATEGORY_SWITCH_POSITION .. ",99,0\nq_swLand=" .. CATEGORY_CHANNEL .. ",77,0\n",
    "q_swWurf=abc\nq_swAz=n:Unbekannt\nq_fremd=1,2,3\n")
  f:close()
  local w6 = { name = "DLG" }
  local ok6 = pcall(lies, N, w6)
  local leer = 0
  for name in pairs(N.KANAL) do if w6.cfg and w6.cfg[name] == nil then leer = leer + 1 end end
  pruef("Fehlgriff («---», leerer Kanalname, Unsinn, unbekannter Name): Felder leer, kein Fehler", ok6 and leer == 4)
end
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))

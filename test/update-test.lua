-- DLG: Update-Test am Mac (Vorversion -> aktuelle Version). Widget-Speicher (Sensoren, Schalter) und Datendatei der
-- Vorversion werden mit der neuen felder.lua gelesen: alle Werte und die Startliste bleiben. Hat die Vorversion noch
-- kein «design» (bis 0.3.3), steht es danach auf 0 (Wie Funke).
-- Aufruf aus dem Projektordner: lua test/update-test.lua            (Vorversion = letzter Tag, vor jedem Release)
--                          oder: lua test/update-test.lua <felder.lua alt> <felder.lua neu> <Arbeitsordner>
local ALT, NEU, ORD = arg[1], arg[2], arg[3]
if ALT == nil then
  local p = io.popen("mktemp -d") ORD = p:read("l") p:close()
  p = io.popen("git describe --tags --abbrev=0 2>/dev/null") local tag = p:read("l") p:close()
  assert(tag and tag ~= "", "kein Tag gefunden: aus dem Projektordner starten oder Dateien angeben")
  ALT, NEU = ORD .. "/felder-alt.lua", "src/dlg/felder.lua"
  assert(os.execute("git show " .. tag .. ":src/dlg/felder.lua > '" .. ALT .. "'"), "felder.lua aus " .. tag .. " fehlt")
  print("Vorversion: " .. tag)
end
os.execute("mkdir -p '" .. ORD .. "/daten'")
local fehler = 0
local function pruef(was, ok) print((ok and "ok    " or "FEHLER ") .. was) if not ok then fehler = fehler + 1 end end
local speicher = {}
storage = { read = function(k) return speicher[k] end, write = function(k, v) speicher[k] = v end }
model = { path = function() return "TEST/update.bin" end, name = function() return "Update" end }
system = { getVersion = function() return {} end }
os.mkdir = os.mkdir or function() return true end
-- Quelle als Tabelle mit Namen (wie ein Sensor/Schalter von Ethos)
local function Q(n) return setmetatable({ n = n, value = function() return 0 end }, { __tostring = function() return "Q" .. n end }) end
local function lade(p) local F = assert(loadfile(p))() F.DIR = ORD .. "/" return F end
local A, N = lade(ALT), lade(NEU)
-- Vorversion: alle Einstellungen auf Nicht-Werkwerte setzen, Quellen belegen, speichern
local w = { cfg = A.standard(), dauer = { rxMin = 7.4 }, liste = { { wurf = 55, t = 70, hmax = 60 } }, name = "DLG" }
local n = 0
for _, name in ipairs(A.folge) do
  local f = A.feld(name)
  n = n + 1
  if f[2] == "q" then w.cfg[name] = Q(n)
  elseif f[2] == "b" then w.cfg[name] = not f[4]
  elseif f[2] == "w" and type(f[5]) == "table" then w.cfg[name] = f[5][#f[5]][2]
  elseif f[2] == "z" then w.cfg[name] = f[5] or f[4] end
end
A.schreibe(w)
assert(A.schreibeText(A.textEinst(w) .. A.textListe(w)), "Datei der Vorversion nicht geschrieben")
local vorher = {}
for k, v in pairs(w.cfg) do vorher[k] = v end
-- Neue Version liest
local isQ = function(v) return type(v) == "table" and v.n ~= nil end
local w2 = { name = "DLG" }
local gefunden = N.lies(w2)
if N.startHappen then while not N.startHappen(w2, 10) do end end   -- ab 0.5.1: Startliste in Häppchen
pruef("Widget-Speicher gelesen (FORMAT gleich)", gefunden == true)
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
N.schreibe(w2)
assert(N.schreibeText(N.textEinst(w2) .. N.textListe(w2)), "Datei der neuen Version nicht geschrieben")
local w3 = { name = "DLG" }
N.lies(w3)
if N.startHappen then while not N.startHappen(w3, 10) do end end
local rAbw = {}
for k, v in pairs(soll) do
  local x = w3.cfg[k]
  if not ((isQ(v) and isQ(x) and x.n == v.n) or x == v) then rAbw[#rAbw + 1] = k end
end
pruef("Rundlauf neue Version: alle Einstellungen gleich" .. (#rAbw > 0 and (" (" .. table.concat(rAbw, ", ") .. ")") or ""), #rAbw == 0)
-- Rückweg: die Vorversion liest die Datei der neuen Version und verliert nichts (Sensoren, Einstellungen, Starts)
local w4 = { name = "DLG" }
local g4 = A.lies(w4)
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
pruef("Rückweg: Vorversion liest Speicher (FORMAT gleich)", g4 == true)
if neuesFormat then
  print(string.format("info   Rückweg: Speicherformat %s -> %s, die Vorversion verliert %d Quellen (neu zuweisen)",
    tostring(A.FORMAT), tostring(N.FORMAT), qWeg))
end
pruef("Rückweg: alle Einstellungen der Vorversion gleich" .. (neuesFormat and " (ohne Quellen)" or "")
  .. (#zAbw > 0 and (" (" .. table.concat(zAbw, ", ") .. ")") or ""), #zAbw == 0)
pruef("Rückweg: Startliste erhalten", w4.liste and #w4.liste == 1)
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))

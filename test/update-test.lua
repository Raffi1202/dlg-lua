-- DLG: Update-Test 0.3.3 -> 0.4.0 am Mac. Widget-Speicher (Sensoren, Schalter) und Datendatei der Vorversion werden
-- mit der neuen felder.lua gelesen: alle Werte bleiben, «design» steht auf 0 (Wie Funke).
-- Aufruf: lua test/update-test.lua <felder.lua der Vorversion> <felder.lua neu> <Arbeitsordner>
local ALT, NEU, ORD = arg[1], arg[2], arg[3]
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
pruef("Widget-Speicher gelesen (FORMAT gleich)", gefunden == true)
local gleich, abw = 0, {}
for k, v in pairs(vorher) do
  local x = w2.cfg[k]
  if (isQ(v) and isQ(x) and x.n == v.n) or x == v then gleich = gleich + 1 else abw[#abw + 1] = k .. ": " .. tostring(v) .. " -> " .. tostring(x) end
end
pruef("alle " .. gleich .. " Einstellungen der Vorversion gleich" .. (#abw > 0 and (" (" .. table.concat(abw, ", ") .. ")") or ""), #abw == 0)
pruef("design nach Update = 0 (Wie Funke), ist " .. tostring(w2.cfg.design), w2.cfg.design == 0)
pruef("Startliste erhalten", w2.liste and #w2.liste == 1)
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))

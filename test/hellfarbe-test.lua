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
-- DLG: Regel für Farben aus der Studio-Datei im hellen Design (Z.hellFarbe), Mac. Aufruf aus dem Projektordner:
--   lua test/hellfarbe-test.lua
lcd = setmetatable({}, { __index = function() return function() return 0 end end })
local Z = assert(loadfile("zeichnen.lua"))()
local fehler = 0
local function L(c) return (0.299 * c[1] + 0.587 * c[2] + 0.114 * c[3]) / 255 end
local function pruef(was, ok) print((ok and "ok    " or "FEHLER ") .. was) if not ok then fehler = fehler + 1 end end
local function f(c) return Z.hellFarbe(c) end
local w = f({ 255, 255, 255 })
pruef("Weiss -> Haupttext 90,85,90", w[1] == 90 and w[2] == 85 and w[3] == 90)
local hg = f({ 230, 237, 243 })
pruef("Hellgrau (L >= 0,85, Spanne <= 24) -> Haupttext", hg[1] == 90 and hg[3] == 90)
for _, c in ipairs({ { 253, 224, 71 }, { 96, 165, 250 }, { 134, 239, 172 }, { 200, 200, 200 } }) do
  local h = f(c)
  pruef(string.format("(%d,%d,%d) -> (%d,%d,%d), L %.2f = 0,45", c[1], c[2], c[3], h[1], h[2], h[3], L(h)), math.abs(L(h) - 0.45) < 0.01)
end
for _, c in ipairs({ { 239, 68, 68 }, { 40, 40, 40 }, { 34, 197, 94 } }) do
  pruef(string.format("(%d,%d,%d) dunkler als L 0,6: bleibt", c[1], c[2], c[3]), f(c) == c)
end
print(fehler == 0 and "ERGEBNIS: kein Fehler" or ("ERGEBNIS: " .. fehler .. " Fehler"))

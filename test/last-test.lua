-- Lasttest DLG: misst wakeup, paint, event, read, write und configure im schlimmsten Fall (50 Starts, laufende
-- F3K-Runde, grösste Studio-Datei, vier Displaygrössen) in beiden Designs. Legt den Arbeitsordner selbst an
-- (Kopie von src/dlg in einem Temp-Ordner) und endet mit Exit-Code 1, wenn ein Aufruf sein Ziel erreicht (10 000 für alle Aufrufe).
-- Aufruf aus dem Projektordner:  /opt/homebrew/opt/lua@5.4/bin/lua test/last-test.lua
local lua = arg and arg[-1] or "lua"
local test = (arg and arg[0] or "test/lasttest.lua"):match("^(.*)/[^/]*$") or "."
local function q(s) return "'" .. tostring(s):gsub("'", "'\\''") .. "'" end
local p = io.popen("cd " .. q(test .. "/..") .. " && pwd")
local projekt = p:read("l")
p:close()
p = io.popen("mktemp -d")
local tmp = p:read("l")
p:close()
assert(tmp and tmp ~= "", "kein Temp-Ordner")
local fehler = 0
for _, d in ipairs({ { 2, "Dunkel" }, { 1, "Hell" } }) do
  local ordner = tmp .. "/" .. d[2]
  assert(os.execute("mkdir -p " .. q(ordner .. "/daten") .. " && cp -R " .. q(projekt .. "/src/dlg/.") .. " " .. q(ordner)))
  print("== Design " .. d[2])
  local ok = os.execute("cd " .. q(ordner) .. " && " .. q(lua) .. " " .. q(projekt .. "/test/befehle.lua") .. " "
    .. q(projekt .. "/test/studio/gross.dlg.lua") .. " " .. d[1] .. " | grep -E '^(ok|FEHLER|info|Design|ERGEBNIS)'; exit ${PIPESTATUS[0]}")
  if not ok then fehler = fehler + 1 end
end
print(fehler == 0 and "LASTTEST: alle Aufrufe unter dem Ziel" or "LASTTEST: ZIEL ÜBERSCHRITTEN")
os.exit(fehler == 0 and 0 or 1)

-- DLG: Sensoren automatisch zuweisen. Füllt nur leere Felder; was von Hand gesetzt ist, bleibt.
-- Rangfolge über alle Sensoren: 1. Application ID, 2. genauer Name, 3. Namensteil, 4. Einheit.
-- Eine höhere Stufe gewinnt immer, egal in welcher Reihenfolge Ethos die Sensoren liefert. Der Ausschluss einer
-- Regel gilt auch für die Einheit (die Empfängerspannung wird nie zur «Spannung», nur weil sie Volt hat).
-- Gibt die Zahl der neu zugewiesenen Felder zurück. Für ein neues Lua ändern sich nur die drei Tabellen oben.
-- Befehlsgrenze (0.6.1): die Suche besteht aus Schritten, jeder bleibt weit unter 10 000 Befehlen auch bei 60 Sensoren:
--   J = suche.neu(w)           Auftrag anlegen (nil = keine Sensorliste)
--   n = suche.schritt(w, J)    ein Schritt je Aufruf; n (Zahl neu zugewiesener Felder) erst nach dem letzten Schritt
--   suche(w)                   alle Schritte nacheinander (Menüknopf, Tests)
-- Empfang (0.6.1): VFR 0xF010 vor RX VFR 0xF011 vor RSSI/LQ. Hat die Suche RSSI/LQ eingetragen, merkt sie das
-- (w.dauer.lqAuto = 1, gespeichert). Ein später erscheinender VFR-Sensor ersetzt ihn NUR beim Einrichten und bei «Suchen»
-- im Menü (suche(w, true)); die Hintergrundsuche füllt nur leere Felder, im Betrieb wechselt die Quelle nie.
-- Handwahl im Menü löscht den Merker und bleibt immer.
local M = {}

-- 1. Application ID -> Feld (am sichersten; system.getSource beachtet die Physical ID nicht, darum hier selbst suchen)
-- Höhe und Vario gelten für alle Instanzen 0x0100–0x010F bzw. 0x0110–0x011F; 0xF104 = Empfänger-Akku (RxBatt)
local APPID = { [0x0100] = "hoehe", [0x0110] = "vario", [0xF104] = "rx" }
-- 2. genauer Name (klein geschrieben) -> Felder; gibt es den Namen zweimal, bekommt der zweite das 2. Feld
local NAMEN = { ["alt"] = { "hoehe" }, ["altitude"] = { "hoehe" }, ["vspd"] = { "vario" }, ["vario"] = { "vario" },
  ["rxbt"] = { "rx" }, ["rx batt"] = { "rx" }, ["empf.-batt."] = { "rx" }, ["rssi"] = { "lq" }, ["lq"] = { "lq" } }
local JE_AUFRUF = 10          -- Sensoren je Aufruf lesen (Name, Application ID, Einheit)

local function rufe(q, f)
  local okf, v = pcall(q[f], q)
  if okf then return v end
  return nil
end
local function hat(name, teile)
  for _, m in ipairs(teile) do
    if name:find(m, 1, true) then return true end
  end
  return false
end
local function istVfr(id) return type(id) == "number" and (math.floor(id) == 0xF010 or math.floor(id) == 0xF011) end

function M.neu(w, ersetze)
  if not (system.getSources and CATEGORY_TELEMETRY_SENSOR) then return nil end
  local ok, liste = pcall(system.getSources, CATEGORY_TELEMETRY_SENSOR)
  if not ok or type(liste) ~= "table" then return nil end
  -- 3. und 4. je Feld: Namensteile, Ausschluss (gilt für Namensteil und Einheit), Einheit (nil = nie nach Einheit)
  local REGELN = {
    { feld = "hoehe", teile = { "alt", "höhe", "hoehe", "height" }, ohne = { "gps", "galt" } },
    { feld = "vario", teile = { "vario", "vspd", "steig", "climb" }, ohne = {}, einheit = UNIT_METER_PER_SECOND },
    { feld = "rx", teile = { "rxbt", "rx batt", "rxbatt", "rx bat", "empf.-batt", "empf. batt", "empf batt", "empfbatt", "empf.batt" }, ohne = { "cell", "zelle" } },
    { feld = "lq", teile = { "rssi", "lq", "link" }, ohne = {} },
  }
  return { l = liste, i = 1, S = {}, n = 0, schritt = 0, REGELN = REGELN, lqNeu = false,
    -- RSSI durch VFR ersetzen nur beim Einrichten (alle vier Felder leer) und bei «Suchen» im Menü (ersetze = true)
    ersetze = (ersetze == true) or (w.cfg.hoehe == nil and w.cfg.vario == nil and w.cfg.rx == nil and w.cfg.lq == nil) }
end

-- Ein Schritt. Gibt nil zurück, solange noch etwas zu tun ist, danach die Zahl der neu zugewiesenen Felder.
function M.schritt(w, J)
  local c, S, REGELN = w.cfg, J.S, J.REGELN
  -- Namen, Application ID und Einheit jedes Sensors einmal lesen, JE_AUFRUF je Aufruf
  if J.i <= #J.l then
    for k = J.i, math.min(#J.l, J.i + JE_AUFRUF - 1) do
      local q = J.l[k]
      if q ~= nil then
        local name = rufe(q, "name")
        S[#S + 1] = { q = q, name = type(name) == "string" and string.lower(name) or "", id = rufe(q, "appId"),
          einheit = rufe(q, "unit") }
      end
    end
    J.i = J.i + JE_AUFRUF
    return nil
  end
  J.schritt = J.schritt + 1
  local st = J.schritt

  local function setze(feld, s)
    if c[feld] ~= nil or s.vergeben then return false end
    c[feld] = s.q
    s.vergeben = true
    J.n = J.n + 1
    if feld == "lq" then J.lqNeu = s end
    return true
  end

  if st == 1 then
    -- 0. Empfang: VFR 0xF010 vor RX VFR 0xF011 vor allem anderen (RSSI/LQ nur ohne VFR, über die Namen unten)
    for _, vid in ipairs({ 0xF010, 0xF011 }) do
      for _, s in ipairs(S) do
        if type(s.id) == "number" and math.floor(s.id) == vid then setze("lq", s) end
      end
    end
    -- Hat die Suche früher RSSI/LQ eingetragen (Merker) und gibt es jetzt VFR, ersetzt VFR den RSSI. Von Hand gewählte
    -- Quellen tragen den Merker nicht und bleiben.
    local d = w.dauer
    if J.ersetze and c.lq ~= nil and d and d.lqAuto == 1 and not J.lqNeu and not istVfr(rufe(c.lq, "appId")) then
      for _, vid in ipairs({ 0xF010, 0xF011 }) do
        local gefunden = nil
        for _, s in ipairs(S) do
          if not s.vergeben and type(s.id) == "number" and math.floor(s.id) == vid then gefunden = s break end
        end
        if gefunden then
          c.lq, gefunden.vergeben = gefunden.q, true
          J.lqNeu = gefunden
          J.n = J.n + 1
          break
        end
      end
    end
    for _, s in ipairs(S) do                         -- 1. Application ID
      local id = type(s.id) == "number" and math.floor(s.id) or nil
      local f = id and (APPID[id] or ((id >= 0x0100 and id <= 0x011F) and APPID[id - id % 16]) or nil)
      if f then setze(f, s) end
    end
  elseif st == 2 then
    for _, s in ipairs(S) do                         -- 2. genauer Name
      local felder = NAMEN[s.name]
      if felder and not s.vergeben then
        for _, f in ipairs(felder) do
          if setze(f, s) then break end
        end
      end
    end
  elseif st <= 2 + #REGELN then                      -- 3. Namensteil, eine Regel je Schritt
    local r = REGELN[st - 2]
    if c[r.feld] == nil then
      for _, s in ipairs(S) do
        if not s.vergeben and hat(s.name, r.teile) and not hat(s.name, r.ohne) and setze(r.feld, s) then break end
      end
    end
  elseif st <= 2 + 2 * #REGELN then                  -- 4. Einheit, eine Regel je Schritt
    local r = REGELN[st - 2 - #REGELN]
    if c[r.feld] == nil and r.einheit ~= nil then
      for _, s in ipairs(S) do
        if not s.vergeben and s.einheit == r.einheit and not hat(s.name, r.ohne) and setze(r.feld, s) then break end
      end
    end
  else
    -- Merker nachführen: RSSI/LQ von der Suche gesetzt -> merken (VFR kann später kommen); VFR gesetzt -> löschen
    local d, ln = w.dauer, J.lqNeu
    if ln and d then
      if istVfr(ln.id) then
        d.lqAuto, d.lqMin = nil, nil                 -- VFR: Merker weg, Tiefstwert war in der alten Einheit (dB)
      else
        d.lqAuto = 1
      end
      w.dateiOffen, w.dateiJetzt = true, true
    end
    return J.n
  end
  return nil
end

setmetatable(M, { __call = function(_, w, ersetze)
  local J = M.neu(w, ersetze)
  if not J then return 0 end
  local n
  repeat n = M.schritt(w, J) until n ~= nil
  return n
end })

return M

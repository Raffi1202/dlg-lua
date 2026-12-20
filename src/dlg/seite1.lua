-- DLG: Seite 1 FLUG nach der Linie. Oben die aktive Flugphase als farbiges Band, darunter sechs Kacheln: Flugzeit,
-- Wurfhöhe, Vario, Höhe, Empfänger-Akku, Empfang; unten die Tasten FLUG | ELEKTRIK | STARTS | F3K.
-- Vollbild 800 × 480: Phasenband 48, Kacheln 3 × 2 zu 259 / 258 / 259 × 143 (Wert Grösse 42), Knopfreihe 40.
-- Kompakt 784 × 316 (Entscheid 4 A): Leiste 36, Phasenband 33, 2 Reihen mit je 4 Feldern 95 hoch (die zwei letzten
-- bleiben frei für Lua-Studio), Tasten 32. Keine Ringe. Andere Grössen über den Faktor der Linie.
-- Texte und Farben bereitet S.vorbereiten im wakeup vor; S.zeichne zeichnet nur (Befehlsgrenze).
local S = {}

local function st(a, wn) return a and 2 or (wn and 1 or 0) end

-- Kacheln vorbereiten: w.p1 = { Flugzeit, Wurfhöhe, Vario, Höhe, RX-Akku, Empfang } als Tabellen für Z.feld
function S.vorbereiten(w, Z, L)
  local C, v, d, T, g = Z.C, w.v, w.dauer, w.T, w.g
  local f, liste = w.flug, w.liste
  local letzter = liste[#liste]
  local p = w.p1
  if p == nil then p = { {}, {}, {}, {}, {}, {} } w.p1 = p end
  local gross = not L.kompakt and 42 or nil
  local function m(x, e) return x and (Z.zahl(x, 0) .. " " .. e) end
  local eh = function(k, sonst) local e = w.eh[k] return (e and e ~= "") and e or sonst end
  local he = eh("h", "m")
  -- Flugzeit mit Startnummer
  local k = p[1]
  k.titel, k.gross, k.gr = T.flugzeit, true, gross
  k.wert = Z.zeit(f and f.t or (letzter and letzter.t) or 0)
  k.zusatz = string.format(T.startN, tostring(#liste + #(w.listeRoh or {}) + (f and 1 or 0)))
  -- Wurfhöhe: während des Wurfs live, danach der Wert des Flugs bzw. des letzten Starts; Bestwert der Liste
  k = p[2]
  k.titel, k.gross, k.gr = T.wurfhoehe, true, gross
  local wurf = f and ((f.w and f.w.peak) or f.wurf) or (letzter and letzter.wurf)
  local best = f and f.wurf
  for _, e in ipairs(liste) do if e.wurf and (best == nil or e.wurf > best) then best = e.wurf end end
  k.wert, k.zusatz = m(wurf, "m"), best and (T.best .. " " .. m(best, "m")) or nil
  -- Vario: nur Anzeige (keine Grenzwerte); Steigen grün, Säule rechts (±5 m/s)
  k = p[3]
  k.titel, k.gross, k.gr, k.vs = T.vario, true, gross, v.vs
  local steigt = v.vs and v.vs > 0.05
  k.wert = v.vs and ((steigt and "+" or "") .. Z.zahl(v.vs, w.dz.vs or 1) .. " " .. eh("vs", "m/s")) or nil
  k.farbe, k.akzent = steigt and C.sGruen or nil, steigt and C.gruen or nil
  -- Höhe mit Höchstwert des Flugs; überwacht (Grenzwert gesetzt): Balken links in der Zustandsfarbe (Entscheid 2)
  k = p[4]
  k.titel, k.gross, k.gr = T.hoehe, true, gross
  k.wert, k.st = m(v.h, he), st(v.hAlarm, v.hWarn)
  local hm = f and f.hmax or (letzter and letzter.hmax)
  k.zusatz = hm and (T.max .. " " .. m(hm, he)) or nil
  k.akzent = (g.hWarn or g.hAlarm) and C.gruen or nil
  -- Empfänger-Akku mit Tiefstwert
  k = p[5]
  k.titel, k.gross, k.gr = T.rx, true, gross
  local re = eh("rx", "V")
  k.wert = v.rx and (Z.zahl(v.rx, w.dz.rx or 1) .. " " .. re)
  k.st = st(v.rxAlarm, v.rxWarn)
  k.zusatz = d.rxMin and (T.tiefst .. " " .. Z.zahl(d.rxMin, w.dz.rx or 1) .. " " .. re) or nil
  k.akzent = (g.rxWarn or g.rxAlarm) and C.gruen or nil
  -- Empfang: Wert mit Einheit, die Art (VFR, LQ, RSSI) und der Tiefstwert in der Zusatzzeile
  k = p[6]
  k.titel, k.gross, k.gr = T.empfang, true, gross
  local le = eh("lq", "%")
  k.wert = v.lq and (Z.zahl(v.lq, 0) .. " " .. le)
  k.st = st(v.lqAlarm, v.lqWarn)
  local art = w.lqArt and (w.lqArt == "vfr" and "VFR" or (w.lqArt == "lq" and "LQ" or "RSSI")) or nil
  local mn = d.lqMin and (T.tiefst .. " " .. Z.zahl(d.lqMin, 0)) or nil
  -- Kleine Kompaktfenster (unter 600 breit): nur der Tiefstwert, sonst überdeckt die Zeile unten links den Wert
  if art and mn and L.kompakt and L.W < 600 then art = nil end
  k.zusatz = (art and mn) and (art .. " - " .. mn) or art or mn
  k.akzent = (g.lqWarn or g.lqAlarm) and C.gruen or nil
end

function S.zeichne(w, L, Z)
  local W, gp = L.W, L.gp
  local p = w.p1
  local unten = Z.tasten(w, L)
  local y = Z.phasenband(w, L, L.y0) + gp
  if p == nil then return end                      -- erste Sekunde: Kacheln noch nicht vorbereitet
  local h = (unten - gp - y - gp) / 2
  if L.kompakt then                                -- 2 × 4 Felder; die zwei letzten bleiben frei (Lua-Studio)
    for i = 1, 6 do
      local sp, zl = (i - 1) % 4 + 1, (i - 1) // 4
      local x = Z.spalte(L, sp)
      Z.feld(L, x, y + zl * (h + gp), (sp == 4) and (W - gp - x) or L.spB, h, p[i])
    end
    return
  end
  local b = (W - 4 * gp) / 3                       -- 3 × 2 Kacheln
  for i = 1, 6 do
    local sp, zl = (i - 1) % 3, (i - 1) // 3
    local x, yy = gp + sp * (b + gp), y + zl * (h + gp)
    if i == 3 then Z.vario(L, x, yy, b, h, p[i]) else Z.feld(L, x, yy, b, h, p[i]) end
  end
end

return S

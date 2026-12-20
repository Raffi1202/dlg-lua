-- DLG: Seite 2 «Elektrik» nach der Linie (Konzept Abschnitt 4). Oben der Empfängerakku (mit Zellensensor ein Balken
-- je Zelle, sonst ein waagrechter Balken für den ganzen Akku), unten der Empfang (gesamt nach der Art der Quelle
-- «Empfang», dazu 900 MHz, wenn zugeordnet; nur Zeilen mit Sensor oder Wert), ganz unten die Tasten.
-- Vollbild: Akku-Zone y 82 bis 322, Empfang y 328 bis 428, Tasten ab 434. Kompakt: Akku-Zone y 41 bis 191, Empfang
-- y 196 bis 274, Tasten ab 279. Texte und Farben bereitet S.vorbereiten im wakeup vor; S.zeichne zeichnet nur.
local S = {}
local floor, max, min = math.floor, math.max, math.min
local LEER, VOLL = 3.3, 4.2     -- Zellbalken: leer bis voll (LiPo, wie Electric ab Werk)

local function st(a, wn) return a and 2 or (wn and 1 or 0) end
local function artText(a) return a and (a == "vfr" and "VFR" or (a == "lq" and "LQ" or "RSSI")) or nil end

-- w.e2 = { akku = { titel, u, zellen = {{text, anteil}}, anteil, st, links, rechts }, z = {{name, wert, anteil,
--   farbe, klein, st}}, st }
function S.vorbereiten(w, Z, L)
  local C, v, d, T = Z.C, w.v, w.dauer, w.T
  local e = w.e2 or {}                              -- w.e2 erst am Ende setzen: der paint sieht nie einen halben Stand
  -- Empfängerakku: Spannung des Empfänger-Akkus, sonst die Summe der Zellen
  local zn = v.rxZ
  local n = zn and #zn or 0
  local u, lo, hi = v.rx, nil, nil
  local su = 0
  for i = 1, n do
    local x = zn[i]
    su = su + x
    if lo == nil or x < lo then lo = x end
    if hi == nil or x > hi then hi = x end
  end
  if u == nil and n > 0 then u = su end
  local re = (w.eh.rx or "") ~= "" and w.eh.rx or "V"
  local a = e.akku or {}
  e.akku = a
  a.titel = T.eEmpf .. (n > 0 and (" " .. n .. "S") or "")
  a.u = u and (Z.zahl(u, 1) .. " " .. re)
  a.st = st(v.rxAlarm, v.rxWarn)
  a.rechts = d.rxMin and (T.tiefst .. " " .. Z.zahl(d.rxMin, 1) .. " " .. re) or nil
  if n > 0 then
    local z = a.zellen or {}
    for i = 1, n do
      local x = zn[i]
      local q = z[i] or {}
      q[1], q[2] = Z.zahl(x, 2), max(0, min(1, (x - LEER) / (VOLL - LEER)))
      z[i] = q
    end
    for i = n + 1, #z do z[i] = nil end
    a.zellen, a.links = z, (lo and hi and n > 1) and ("Δ " .. Z.zahl(hi - lo, 2) .. " V") or nil
  else
    a.zellen, a.links = nil, nil
    a.anteil = v.rx and max(0, min(1, v.rx / 8.4)) or nil   -- ohne Zellensensor: 8,4 V = voll (wie Electric BEC)
  end
  a.farbe = Z.stufenFarbe(a.st, C.gruen)
  -- Empfang: Zeile «gesamt» (Art der Quelle «Empfang»), dann 900 MHz (wahlweise, nur Anzeige ohne Grenzwerte)
  local z = e.z or {}
  e.z = z
  local nz = 0
  local c = w.cfg
  if c.lq or v.lq then
    nz = nz + 1
    local r = z[nz] or {}
    local le = (w.eh.lq or "") ~= "" and w.eh.lq or "%"
    r[1] = artText(w.lqArt) or T.empfang
    r[2] = v.lq and (string.format("%.0f", v.lq) .. " " .. le)
    r[3] = v.lq and max(0, min(1, v.lq / 100))
    r[6] = st(v.lqAlarm, v.lqWarn)
    r[4] = Z.stufenFarbe(r[6], C.gruen)
    r[5] = d.lqMin and (T.tiefst .. " " .. string.format("%.0f", d.lqMin)) or false
    z[nz] = r
  end
  if c.lq900 or v.lq900 then
    nz = nz + 1
    local r = z[nz] or {}
    r[1] = T.e900
    local e9 = w.eh.lq900
    r[2] = v.lq900 and (string.format("%.0f", v.lq900) .. " " .. ((e9 and e9 ~= "") and e9 or "%"))
    r[3] = v.lq900 and max(0, min(1, v.lq900 / 100))
    r[4], r[6] = C.gruen, 0
    -- Art und Tiefstwert grau rechts; im kleinen Kompaktfenster (unter 600 breit) nur der Tiefstwert (wie Seite FLUG)
    local a9 = artText(w.lq900Art)
    local m9 = d.lq900Min and (T.tiefst .. " " .. string.format("%.0f", d.lq900Min)) or nil
    if a9 and m9 and L.kompakt and L.W < 600 then a9 = nil end
    r[5] = (a9 and m9) and (a9 .. " - " .. m9) or a9 or m9 or false
    z[nz] = r
  end
  for i = nz + 1, #z do z[i] = nil end
  e.st = (z[1] and z[1][6]) or 0
  w.e2 = e
end

-- Akku-Spalte: Titel links oben, Spannung rechts oben (34, Kompakt 22), darunter Zellen bzw. Balken, unten Δ und MIN
local function akku(w, L, Z, x, y, b, h, k)
  local C, s = Z.C, L.s
  local komp = L.kompakt
  Z.kachel(L, x, y, b, h, k.st == 2 and C.rot or nil)
  local ty = y + (komp and 15 or 20) * s
  local ub = Z.wert(L, x + b - 12 * s, ty, k.u, komp and 22 or 34, Z.stufenSchrift(k.st, C.weiss), RIGHT, b * 0.55, true) or 0
  Z.text(L, x + 12 * s, ty, k.titel, komp and 12 or 14, k.st == 2 and C.titelAlarm or C.titel, LEFT, b - 30 * s - ub)
  local fy = y + h - (komp and 11 or 18) * s
  if k.links then Z.text(L, x + 12 * s, fy, k.links, komp and 10 or 13, C.titel, LEFT, b * 0.48) end
  if k.rechts then Z.text(L, x + b - 12 * s, fy, k.rechts, komp and 10 or 13, C.titel, RIGHT, b * 0.48) end
  local oben = y + (komp and 30 or 44) * s
  local unten = fy - (komp and 10 or 16) * s
  local z = k.zellen
  if z then
    local n = #z
    local reihen = n >= 7 and 2 or 1
    local je = (n + reihen - 1) // reihen
    local fb = min((b - 24 * s) / je, 61 * s)             -- wenige Zellen: Abstand wie im Konzept, mittig
    local x0 = x + b / 2 - fb * je / 2
    local vg = komp and 12 or 15
    local vh = Z.hoehe(L, vg)
    local rh = (unten - oben) / reihen
    local bh = floor(min(rh - vh - 6 * s, ((reihen == 2) and (komp and 30 or 40) or (komp and 70 or 120)) * s))
    local bb = floor(min(44 * s, fb * 0.72))
    local l = lcd
    local rect, text = l.drawFilledRectangle, l.drawText
    Z.schrift(L, vg)
    local dy = (rh - bh - vh - 4 * s) / 2
    local tyz = floor(bh + 3 * s)
    for i = 1, n do
      local r = (i - 1) // je
      local j = i - 1 - r * je
      local bx = floor(x0 + fb * j + fb / 2 - bb / 2)
      local by = floor(oben + r * rh + dy)
      local q = z[i]
      l.color(C.spur)
      rect(bx, by, bb, bh)
      local fh = floor((bh - 4) * q[2])
      if fh > 0 then
        l.color(k.farbe)
        rect(bx + 2, by + bh - 2 - fh, bb - 4, fh)
      end
      l.color(C.weiss)
      text(bx + bb // 2, by + tyz, q[1], CENTERED)
    end
  else
    local bh = (komp and 22 or 34) * s                      -- ohne Zellensensor: ein waagrechter Balken
    Z.balken(L, x + 12 * s, (oben + unten) / 2 - bh / 2, b - 24 * s, bh, k.anteil, k.farbe)
  end
end

function S.zeichne(w, L, Z)
  local C, W, g, s, T = Z.C, L.W, L.gp, L.s, w.T
  local komp = L.kompakt
  local unten = Z.tasten(w, L)
  local e = w.e2
  if e and not (e.akku and e.z) then e = nil end
  local y0 = L.y0
  local platz = unten - g - y0                     -- Akku- und Empfangszone teilen den Platz wie in 800 × 480 bzw. 784 × 316
  local hA = floor(platz * (komp and 150 / 233 or 240 / 346))
  local yE = y0 + hA + g
  local hE = unten - g - yE
  if not e then
    Z.kachel(L, g, y0, W - 2 * g, hA)
    Z.kachel(L, g, yE, W - 2 * g, hE)
    return
  end
  akku(w, L, Z, g, y0, W - 2 * g, hA, e.akku)
  -- Empfang
  local bE = W - 2 * g
  Z.kachel(L, g, yE, bE, hE, e.st == 2 and C.rot or nil)
  Z.text(L, g + 12 * s, yE + (komp and 13 or 17) * s, T.empfang, komp and 12 or 14, e.st == 2 and C.titelAlarm or C.titel, LEFT, bE * 0.5)
  local z = e.z
  if #z == 0 then
    Z.strich(L, g + bE / 2, yE + hE / 2, 22, C.grau, CENTERED)
    return
  end
  local r0 = yE + hE * (komp and 0.46 or 0.48)
  local rs = min(hE * (komp and 0.33 or 0.32), (yE + hE - 10 * s - r0) / max(1, #z - 1))
  local lg, vg, kg = komp and 10 or 13, komp and 13 or 16, komp and 10 or 12
  local lx = g + 12 * s
  local nb, vb, kb2 = 0, 0, 0
  for _, r in ipairs(z) do
    nb = max(nb, Z.breite(L, r[1], lg))
    if r[2] then vb = max(vb, Z.breite(L, r[2], vg) + 4) end
    if r[5] then kb2 = max(kb2, Z.breite(L, r[5], kg)) end
  end
  local bx = lx + max(nb + 10 * s, (komp and 78 or 98) * s)
  local rechts = g + bE - 12 * s
  local wx0 = rechts - kb2 - 16 * s                          -- rechte Kante des Werts
  local bl = min(bE * 0.42, wx0 - vb - 10 * s - bx)
  local wx = bx + bl + 10 * s + vb
  local bh = max(6, floor((komp and 10 or 14) * s))
  for i, r in ipairs(z) do
    local ym = r0 + (i - 1) * rs
    Z.text(L, lx, ym, r[1], lg, C.titel, LEFT, bx - lx - 6 * s)
    if bl > 8 then Z.balken(L, bx, ym - bh / 2, bl, bh, r[3], r[4]) end
    Z.wert(L, wx, ym, r[2], vg, Z.stufenSchrift(r[6], C.weiss), RIGHT, vb + 4, true)
    if r[5] then Z.text(L, rechts, ym, r[5], kg, C.titel, RIGHT, rechts - wx - 8 * s) end
  end
end

return S

-- DLG: Seite STARTS nach der Linie (Kompakt-Raster für Listen: ein Feld über die ganze Breite). Oben der Bestwert und
-- die Knöpfe hoch, runter und ALLE LÖSCHEN (Rückfrage), darunter die Spaltennamen und die Starts (neuester oben) mit
-- Dauer und Wurfhöhe; jeder Eintrag lässt sich einzeln löschen (X, Rückfrage). Vollbild: Feld y 82 bis 428, Tasten
-- 40 hoch. Kompakt: Feld y 41 bis 274, Tasten 32 hoch.
local S = {}
local floor, max, min = math.floor, math.max, math.min

-- Knopf wie Z.knopf der Linie (Radius 8, Rand 2, nicht gefüllt), als fertige Flächen und Textschritte (Z.rundG, Z.textG)
local function knopfG(L, Z, x, y, b, h, t, gr, tf)
  local s = L.s
  local r = 8 * s
  local d = max(2, floor(2 * s + 0.5))
  local o = {}
  if t and t ~= "" then Z.textG(o, L, x + b / 2, y + h / 2, t, gr, tf, CENTERED, b - 1 - 2 * 12 * s, true) end
  return { Z.rundG(x, y, b, h, r), Z.rundG(x + d, y + d, b - 2 * d, h - 2 * d, r - d), o, x, y, b, h }
end

local function knopfZ(w, Z, k, farbe, id)
  Z.rundZ(k[1], farbe)
  Z.rundZ(k[2], Z.C.kachel)
  Z.listeZ(k[3])
  if id then Z.ziel(w, id, k[4], k[5], k[6], k[7]) end
end

-- Feste Lage der Seite je Grösse, Sprache und Design (Feld, Knöpfe, Spaltennamen, Zeilen mit X) einmal im wakeup
-- rechnen (L.st3); der paint zeichnet nur noch (Befehlsgrenze mit Kopfleiste und 6 Zeilen). Die Texte der Starts
-- und der Bestwert bleiben im paint.
local function lage(w, L, Z)
  local C, W, s, g, T = Z.C, L.W, L.s, L.gp, w.T
  local komp = L.kompakt
  local unten = Z.tastenOben(L)
  local y, fh = L.y0, unten - g - L.y0
  local fb = W - 2 * g
  local G = { gen = Z.gen, sp = w.sp, y = y, fh = fh, fb = fb }
  -- Feld wie Z.kachel (Rand 1 px, Innenfläche mit abgeschrägten Ecken)
  G.fA = Z.rundG(g, y, fb, fh, 8 * s)
  G.fI = { floor(g) + 3, floor(y) + 1, floor(fb) - 6, floor(fh) - 2, floor(g) + 1, floor(y) + 3, floor(fb) - 2, floor(fh) - 6 }

  -- Kopf: Bestwert links, rechts hoch, runter, ALLE LÖSCHEN (Löschen: oranger Rand)
  local kh = max(floor((komp and 30 or 36) * s), L.tipp)
  local ky = y + (komp and 5 or 8) * s
  local ag = komp and 12 or 14
  local tb = Z.textG({}, L, 0, 0, T.alleLoeschen, ag, C.weiss, LEFT)     -- Textbreite in der Sollschrift (nur messen)
  local ab = max(floor((komp and 120 or 140) * s), 96, floor(tb + 1 + 2 * 14 * s + 0.5))   -- Text plus Rand je Seite
  local pb = max(floor((komp and 40 or 46) * s), L.tipp)
  local xa = g + fb - 8 * s - ab
  G.alleAn = knopfG(L, Z, xa, ky, ab, kh, T.alleLoeschen, ag, C.weiss)
  G.alleAus = knopfG(L, Z, xa, ky, ab, kh, T.alleLoeschen, ag, C.grau)
  local xr, xh = xa - pb - 6 * s, xa - 2 * pb - 12 * s
  G.runter, G.hoch = knopfG(L, Z, xr, ky, pb, kh), knopfG(L, Z, xh, ky, pb, kh)
  G.pR = { xr + pb * 0.32, ky + kh * 0.36, pb * 0.36, kh * 0.28 }
  G.pH = { xh + pb * 0.32, ky + kh * 0.36, pb * 0.36, kh * 0.28 }
  G.bx, G.by, G.bgr, G.bmax = g + 12 * s, ky + kh / 2, komp and 14 or 17, xa - 2 * pb - 24 * s - g - 12 * s

  -- Spaltennamen Nr | Dauer | Wurfhöhe, Trennlinie
  local xb = max(floor((komp and 40 or 46) * s), L.tipp)        -- Breite des Löschknopfs X
  local sp = { g + 16 * s, g + fb * 0.40, g + fb * 0.68 }
  G.sp3 = sp
  local hg = komp and 10 or 12
  local yk = ky + kh + (komp and 9 or 12) * s
  local o = {}
  Z.textG(o, L, sp[1], yk, T.sNr, hg, C.titel, LEFT)
  Z.textG(o, L, sp[2], yk, T.sDauer, hg, C.titel, RIGHT)
  Z.textG(o, L, sp[3], yk, T.sWurf, hg, C.titel, RIGHT)
  local yl = floor(yk + (komp and 8 or 10) * s)
  o[#o + 1] = { false, C.linie, floor(g + 10 * s), yl, floor(fb - 20 * s + 0.5), 1 }
  G.kopfO = o

  -- Zeilen, neuester Start oben; antippbar (X) und darum nie niedriger als L.tipp
  local ys = yl + 3 * s
  local platz = y + fh - 4 * s - ys
  G.ys, G.platz = ys, platz
  G.sicht = max(1, min(6, floor(platz / L.tipp)))
  local rh = platz / G.sicht
  G.rh, G.zg = rh, komp and 15 or 20
  G.x = {}
  for k = 1, G.sicht do
    G.x[k] = knopfG(L, Z, g + fb - 10 * s - xb, ys + (k - 1) * rh + 2, xb, rh - 4, "X", komp and 13 or 15, C.weiss)
  end
  L.st3 = G
  return G
end

-- Bestwert über die ganze Liste im wakeup rechnen, nicht im paint (Befehlsgrenze mit Kopfleiste, 0.6.0).
-- Zeilentexte (Dauer, Wurfhöhe) je Eintrag ebenfalls hier bilden, nur wenn sie fehlen oder die Sprache wechselte.
function S.vorbereiten(w, Z, L)
  if L then
    local G = L.st3
    if G == nil or G.gen ~= Z.gen or G.sp ~= w.sp then lage(w, L, Z) end
  end
  local best, bi, p = nil, nil, Z.punkt
  for i, e in ipairs(w.liste) do
    if e.wurf and (best == nil or e.wurf > best) then best, bi = e.wurf, i end
    if e.tk ~= p then e.tk, e.tw, e.tz = p, e.wurf and (Z.zahl(e.wurf, 0) .. " m"), Z.zeit(e.t) end
  end
  w.best, w.bestI = best, bi
end

function S.zeichne(w, L, Z)
  local C, s, g, T = Z.C, L.s, L.gp, w.T
  local komp = L.kompakt
  local liste = w.liste
  Z.tasten(w, L)
  local G = L.st3
  if G == nil or G.gen ~= Z.gen or G.sp ~= w.sp then return end   -- Lage rechnet das wakeup (S.vorbereiten)
  Z.rundZ(G.fA, C.rand)
  local f = G.fI
  lcd.color(C.kachel)
  lcd.drawFilledRectangle(f[1], f[2], f[3], f[4])
  lcd.drawFilledRectangle(f[5], f[6], f[7], f[8])

  local n = #liste
  if n > 0 then knopfZ(w, Z, G.alleAn, C.orange, "alle") else knopfZ(w, Z, G.alleAus, C.rand) end
  knopfZ(w, Z, G.runter, C.titel, "runter")
  local p = G.pR
  Z.pfeil(p[1], p[2], p[3], p[4], false, C.weiss)
  knopfZ(w, Z, G.hoch, C.titel, "hoch")
  p = G.pH
  Z.pfeil(p[1], p[2], p[3], p[4], true, C.weiss)
  local best, bi = w.best, w.bestI
  local bt = best and string.format(T.bestwert, Z.zahl(best, 0), tostring(bi)) or T.bestLeer
  Z.text(L, G.bx, G.by, bt, G.bgr, best and C.sGruen or C.titel, LEFT, G.bmax, true)
  Z.listeZ(G.kopfO)

  local ys, sicht, rh, sp, zg = G.ys, G.sicht, G.rh, G.sp3, G.zg
  if n == 0 then
    Z.text(L, g + G.fb / 2, ys + G.platz / 2, T.keineStarts, komp and 14 or 18, C.titel, CENTERED, G.fb - 20 * s)
    return
  end
  w.oben = max(0, min(w.oben or 0, n - sicht))
  for k = 1, sicht do
    local i = n - w.oben - k + 1
    if i < 1 then break end
    local e = liste[i]
    local ym = ys + (k - 1) * rh + rh / 2
    if e.tk ~= Z.punkt then                        -- Rückfall, falls das wakeup die Texte noch nicht gebildet hat
      e.tk, e.tw, e.tz = Z.punkt, e.wurf and (Z.zahl(e.wurf, 0) .. " m"), Z.zeit(e.t)
    end
    local bestZ = i == bi
    Z.text(L, sp[1], ym, tostring(i), zg, C.titel, LEFT)
    Z.wert(L, sp[2], ym, e.tz, zg, C.weiss, RIGHT, sp[2] - sp[1] - 30 * s)
    Z.wert(L, sp[3], ym, e.tw, zg, bestZ and C.sGruen or C.weiss, RIGHT, sp[3] - sp[2] - 16 * s, bestZ)
    knopfZ(w, Z, G.x[k], C.orange, "x" .. i)
  end
end

return S

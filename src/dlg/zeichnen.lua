-- DLG: Zeichen-Baukasten. Die gemeinsamen Bausteine der Linie (Raster, Farben, Schrift, Kachel, Feld, Balken,
-- Pille, Knopf, Rückfrage, «Kein Wert», Zahl und Zeit) kommen aus linie.lua (wörtliche Kopie, nie ändern); hier steht
-- nur, was DLG allein braucht: Phasenfarben und Phasenband, Tasten FLUG | ELEKTRIK | STARTS | F3K, Kompaktleiste,
-- Vario-Kachel, Pfeile, Schriftstufen für die Studio-Plätze und die Texte der Rückfragen. Zeichnet nur, rechnet nichts.
-- kern.lua lädt linie.lua über den Skriptordner und gibt sie hier mit (nach «reload SCRIPTS» stimmt der relative
-- Pfad im Simulator nicht); ohne Übergabe (Mac-Tests) wird sie relativ geladen.
local Z = ...
if type(Z) ~= "table" then
  local f, e = loadfile("linie.lua")
  if not f then error(e, 0) end
  Z = f()
end
local floor, max, min = math.floor, math.max, math.min

-- Farben aus der Studio-Datei (und Phasenfarben als Schrift) im hellen Design, gemeinsame Regel aller Luas:
-- fast weiss/grau -> Haupttext der hellen Tabelle, andere helle Farben (L >= 0,6) im gleichen Farbton auf L = 0,45
-- abgedunkelt, dunkle bleiben. Eingabe und Ergebnis { r, g, b }; gerechnet nur im wakeup, nie im paint.
function Z.hellFarbe(c)
  local r, g, b = c[1] or 0, c[2] or 0, c[3] or 0
  local L = (0.299 * r + 0.587 * g + 0.114 * b) / 255
  if L >= 0.85 and max(r, g, b) - min(r, g, b) <= 24 then return { 90, 85, 90 } end
  if L >= 0.6 then
    local f = 0.45 / L
    return { floor(r * f + 0.5), floor(g * f + 0.5), floor(b * f + 0.5) }
  end
  return c
end

-- Farben der Flugphasen (Auswahl im Menü, Reihenfolge wie FARBEN in felder.lua): eigene Farben ohne Ethos-Rolle,
-- frei wählbar und nur als breites Band mit schwarzer Schrift (Konzept: Phasenfarben nur im Phasenband); bleiben,
-- damit gespeicherte Auswahl gleich aussieht. Als Schrift (Studio-Status) im hellen Design nach der Regel oben.
local PHASE_RGB = { { 156, 163, 175 }, { 34, 197, 94 }, { 96, 165, 250 }, { 253, 224, 71 }, { 196, 181, 253 },
  { 45, 212, 191 }, { 249, 168, 212 }, { 255, 255, 255 } }

-- Design setzen (true = hell): Farbtabelle der Linie (Z.design), dazu die Phasenfarben.
function Z.farben(hell)
  Z.design(hell == true)
  local R = lcd.RGB
  Z.PHASE, Z.PHASET = {}, {}
  for i, c in ipairs(PHASE_RGB) do
    Z.PHASE[i] = R(c[1], c[2], c[3])
    local t = Z.hell and Z.hellFarbe(c) or c
    Z.PHASET[i] = R(t[1], t[2], t[3])
  end
end
Z.farben(false)

-- Schriftstufen für die Studio-Plätze (ansicht.lua): Stufe einmal im wakeup wählen, im paint ohne Messen zeichnen.
-- Dieselbe Liste wie in linie.lua (gleich gebaut, darum gleiche Nummern wie Z.stufe).
local SCHRIFT
local function schriften()
  SCHRIFT = {}
  local kand = { FONT_XXS, FONT_XS, FONT_S, FONT_STD, FONT_L, FONT_XL, FONT_XXL }
  for i = 1, 7 do
    local f = kand[i]
    if f ~= nil then
      lcd.font(f)
      local _, h = lcd.getTextSize("0")
      local n = #SCHRIFT
      if n == 0 or h > SCHRIFT[n][2] then SCHRIFT[n + 1] = { f, h, h / 2 } end
    end
  end
end

-- Schriftstufe, in der t in maxB passt (einmal im wakeup rechnen, dann Z.textS im paint).
function Z.stufeText(L, t, gr, maxB)
  if not SCHRIFT then schriften() end
  local i = Z.stufe(L, gr)
  lcd.font(SCHRIFT[i][1])
  while i > 1 and lcd.getTextSize(t) > maxB do
    i = i - 1
    lcd.font(SCHRIFT[i][1])
  end
  return i
end

-- Text in einer schon gewählten Schriftstufe i (ohne Messen).
function Z.textS(x, ym, t, i, farbe, ausr)
  if not SCHRIFT then schriften() end
  local f = SCHRIFT[i] or SCHRIFT[1]
  lcd.font(f[1])
  lcd.color(farbe)
  lcd.drawText(floor(x), floor(ym - f[3]), t, ausr or LEFT)
end

-- Sehr kleines Fenster (unter 300 × 150): nur Name und Flugzeit (Linie: verkleinert statt «nur im Vollbild»).
function Z.zuKlein(w, L)
  local C = Z.C
  Z.text(L, L.W / 2, L.H * 0.32, tostring(w.name), 16, C.neben, CENTERED, L.W - 8)
  Z.text(L, L.W / 2, L.H * 0.68, Z.zeit(w.kopfZeit or 0), 34, C.weiss, CENTERED, L.W - 8, true)
end

-- Rechteck mit runden Ecken wie Z.rund (linie.lua), aber in zwei Schritten: Z.rundG rechnet die ganzen Zahlen einmal
-- (je Grösse gemerkt), Z.rundZ zeichnet nur noch. Spart im paint rund 50 Befehle je Fläche (Studio-Plätze, Tasten).
function Z.rundG(x, y, b, h, r)
  x, y, b, h, r = floor(x), floor(y), floor(b), floor(h), floor(r)
  if b < 1 or h < 1 then return { leer = true } end
  if r * 2 + 1 > h then r = floor((h - 1) / 2) end
  if r * 2 + 1 > b then r = floor((b - 1) / 2) end
  if r < 2 then return { x, y, b, h } end
  return { x + r, y, b - 2 * r, h, x, y + r, b, h - 2 * r, x + r, y + r, x + b - r - 1, y + h - r - 1, r }
end
function Z.rundZ(g, farbe)
  if g.leer then return end
  local l = lcd
  l.color(farbe)
  local R = l.drawFilledRectangle
  R(g[1], g[2], g[3], g[4])
  local r = g[13]
  if r == nil then return end
  R(g[5], g[6], g[7], g[8])
  local K, x1, y1, x2, y2 = l.drawFilledCircle, g[9], g[10], g[11], g[12]
  K(x1, y1, r)
  K(x2, y1, r)
  K(x1, y2, r)
  K(x2, y2, r)
end

-- Texte der Studio-Plätze vorrechnen (gleiche Schrift, Lage und Fettschrift wie Z.text, Z.wert, Z.textS und Z.strich
-- der Linie), damit der paint nur noch zeichnet (Befehlsgrenze mit 16 Plätzen). Z.textG, Z.wertG und Z.textSG hängen
-- Zeichenschritte an die Liste o (im wakeup), Z.listeZ zeichnet sie. Schritt: { Schrift, Farbe, x, y, Text,
-- Ausrichtung }, für den Strich «Kein Wert» { false, Farbe, x, y, Breite, Höhe }. Rückgabe wie Z.text: Breite, Höhe.
local function messen(i, t)
  lcd.font(SCHRIFT[i][1])
  return (lcd.getTextSize(t))
end

function Z.textG(o, L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then return 0, 0 end
  if not SCHRIFT then schriften() end
  if type(t) ~= "string" then t = tostring(t) end
  local i = Z.stufe(L, gr)
  local b = messen(i, t)
  if maxB then
    while b > maxB and i > 1 do
      i = i - 1
      b = messen(i, t)
    end
  end
  local f = SCHRIFT[i]
  local y, a = floor(ym - f[2] / 2), ausr or LEFT
  x = floor(x)
  o[#o + 1] = { f[1], farbe, x, y, t, a }
  if fett then o[#o + 1] = { f[1], farbe, x + 1, y, t, a } end
  return b, f[2]
end

function Z.wertG(o, L, x, ym, t, gr, farbe, ausr, maxB, fett)
  if t == nil then                                  -- «Kein Wert» wie Z.strich (grau)
    local b = floor(gr * 0.7 * L.s + 0.5)
    local d = max(2, floor(gr * 0.09 * L.s + 0.5))
    if ausr == CENTERED then x = x - b / 2 elseif ausr == RIGHT then x = x - b end
    if b >= 1 then o[#o + 1] = { false, Z.C.grau, floor(x), floor(ym - d / 2), floor(b + 0.5), floor(d + 0.5) } end
    return b
  end
  local a, e
  if gr >= 20 then a, e = t:match("^(.-%S) (%S+)$") end
  if not a then return Z.textG(o, L, x, ym, t, gr, farbe, ausr, maxB, fett) end
  if not SCHRIFT then schriften() end
  local i = Z.stufe(L, gr)
  local ba, be = messen(i, a), (lcd.getTextSize(e))
  local lz = floor(SCHRIFT[i][2] * 0.2)
  while maxB and ba + lz + be > maxB and i > 1 do
    i = i - 1
    ba, be = messen(i, a), (lcd.getTextSize(e))
    lz = floor(SCHRIFT[i][2] * 0.2)
  end
  local f = SCHRIFT[i]
  local bt, h = ba + lz + be, f[2]
  local x0 = floor(ausr == RIGHT and x - bt or (ausr == CENTERED and x - bt / 2 or x))
  local y = floor(ym - h / 2)
  o[#o + 1] = { f[1], farbe, x0, y, a, LEFT }
  o[#o + 1] = { f[1], farbe, x0 + ba + lz, y, e, LEFT }
  if fett then
    o[#o + 1] = { f[1], farbe, x0 + 1, y, a, LEFT }
    o[#o + 1] = { f[1], farbe, x0 + ba + lz + 1, y, e, LEFT }
  end
  return bt, h
end

function Z.textSG(o, x, ym, t, i, farbe, ausr)
  if t == nil then return end
  if not SCHRIFT then schriften() end
  local f = SCHRIFT[i] or SCHRIFT[1]
  o[#o + 1] = { f[1], farbe, floor(x), floor(ym - f[3]), t, ausr or LEFT }
end

function Z.listeZ(o)
  local l = lcd
  local F, T, R = l.font, l.drawText, l.drawFilledRectangle
  for j = 1, #o do
    local s = o[j]
    l.color(s[2])
    if s[1] then
      F(s[1])
      T(s[3], s[4], s[5], s[6])
    else
      R(s[3], s[4], s[5], s[6])
    end
  end
end

-- Tasten FLUG | ELEKTRIK | STARTS | F3K auf allen Seiten (Linie: Knopfreihe 40 hoch, Kompakt 32, nie unter 32 px).
-- Spalten wie das Raster (192, die letzte 194; Kompakt 189/190); die Taste der offenen Seite ist als Hauptknopf
-- gefüllt (grün, schwarze Schrift), die anderen Nebenknöpfe (grauer Rand, weisse Schrift). Rückgabe: Oberkante.
local TASTE = { "flug", "elektrik", "starts", "f3k" }
local function tastenH(L) return floor(max((L.kompakt and 32 or 40) * L.s, L.tipp)) end
function Z.tastenOben(L) return L.H - L.gp - tastenH(L) end   -- Oberkante der Tasten (ohne zu zeichnen)
-- Flächen der Tasten je Grösse einmal rechnen (wie Z.knopf: Radius 8, Rand 2)
local function tastenG(L)
  local G = {}
  local s, gp, kh = L.s, L.gp, tastenH(L)
  local y = L.H - gp - kh
  local r, d = 8 * s, max(2, floor(2 * s + 0.5))
  for i = 1, 4 do
    local x = Z.spalte(L, i)
    local b = (i == 4) and (L.W - gp - x) or L.spB
    G[i] = { Z.rundG(x, y, b, kh, r), Z.rundG(x + d, y + d, b - 2 * d, kh - 2 * d, r - d), x, b, x + b / 2, b - 10 * s }
  end
  L.tasteG = G
  return G
end

-- Für eine neue Fenstergrösse im wakeup: Tastenflächen und die Schriftstufen aller Grössen, die DLG zeichnet
local GROESSEN = { 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 20, 22, 24, 26, 30, 34, 42, 48, 64 }
function Z.vorrechnen(L)
  tastenG(L)
  for _, g in ipairs(GROESSEN) do Z.hoehe(L, g) end
end

function Z.tasten(w, L)
  local C, gp, T = Z.C, L.gp, w.T
  local kh = tastenH(L)
  local y = L.H - gp - kh
  local gr = L.kompakt and 14 or 15
  local G = L.tasteG or tastenG(L)
  local ym = y + kh / 2
  for i = 1, 4 do
    local g = G[i]
    local offen = i == w.seite
    Z.rundZ(g[1], offen and C.gruen or C.titel)
    if not offen then Z.rundZ(g[2], C.kachel) end
    Z.text(L, g[5], ym, T[TASTE[i]], gr, offen and C.dunkel or C.weiss, CENTERED, g[6], true)
    Z.ziel(w, "s" .. i, g[3], y, g[4], kh)
  end
  return y
end

-- Phasenband (Konzept: Vollbild 48 hoch, Kompakt 33, ganze Breite, Radius 8, Fläche in der Phasenfarbe aus dem Menü,
-- Schrift schwarz, grau ohne Phase). Links klein «PHASE», in der Mitte der Name. Rückgabe: Unterkante.
function Z.phasenband(w, L, y)
  local C, s, gp, W = Z.C, L.s, L.gp, L.W
  local komp = L.kompakt
  local ph = floor((komp and 33 or 48) * s)
  local nr = w.v.phase
  local farbe = nr and Z.PHASE[w.cfg["fp" .. nr] or 1] or C.grau
  Z.rund(gp, y, W - 2 * gp, ph, 8 * s, farbe)
  local lb = Z.text(L, gp + (komp and 11 or 14) * s, y + ph / 2, w.T.phase, komp and 12 or 14, C.dunkel, LEFT)
  Z.wert(L, W / 2, y + ph / 2, w.phaseAnz, komp and 22 or 30, C.dunkel, CENTERED, W - 2 * (gp + lb + 24 * s), true)
  return y + ph
end

-- Vario-Kachel (DLG-eigen, aus den Grundbausteinen der Linie): wie Z.feld, rechts im Vollbild die Säule
-- (16 breit, ±5 m/s = halbe Höhe, Mittelstrich), der Wert steht links davon. Kompakt ohne Säule (Z.feld).
-- k = { titel, wert, vs (m/s), farbe (Wert), akzent (Balken links) }
function Z.vario(L, x, y, b, h, k)
  if L.kompakt then return Z.feld(L, x, y, b, h, k) end
  local C, s = Z.C, L.s
  Z.kachel(L, x, y, b, h)
  Z.rechteck(x + 4 * s, y + 10 * s, max(2, floor(4 * s + 0.5)), h - 20 * s, k.akzent or C.akzent)
  Z.text(L, x + 16 * s, y + 19 * s, k.titel, 14, C.titel, LEFT, b - 28 * s)
  local sb = max(6, floor(16 * s))
  local sx = x + b - 14 * s - sb
  Z.wert(L, sx - 16 * s, y + 0.52 * h, k.wert, 42, k.farbe or C.weiss, RIGHT, sx - 16 * s - x - 16 * s, true)
  local sy, sh = y + 34 * s, h - 47 * s
  Z.rund(sx, sy, sb, sh, 3 * s, C.spur)
  local m = floor(sy + sh / 2)
  if k.vs then
    local l = min(1, math.abs(k.vs) / 5) * (sh / 2 - 2)
    if l >= 1 then
      if k.vs >= 0 then Z.rechteck(sx + 2, m - l, sb - 4, l, C.gruen) else Z.rechteck(sx + 2, m, sb - 4, l, C.akzent) end
    end
  end
  Z.rechteck(sx - 3 * s, m - 1, sb + 6 * s, 2, C.weiss)
end

-- Dreieck (Pfeil) nach oben oder unten, in x, y, b, h.
function Z.pfeil(x, y, b, h, hoch, farbe)
  lcd.color(farbe)
  if hoch then pcall(lcd.drawFilledTriangle, x, y + h, x + b, y + h, x + b / 2, y)
  else pcall(lcd.drawFilledTriangle, x, y, x + b, y, x + b / 2, y + h) end
end

-- Kompaktleiste nach der Linie (784 × 316): y 0–36, links die Flugzeit, dann die Pillen (26 hoch, Zustand mindestens
-- 90 breit, blinkt bei Alarm wie im Vollbild; die Flugphase nur, wenn das Phasenband nicht sichtbar ist), rechts der
-- Empfang. Eine Warnung, ein Alarm, ein Hinweis oder ein Studio-Hinweis ersetzt die Pillen durch eine breite Pille mit
-- dem Grund. Kein Seitenzähler (blättern mit Wischen, Tasten und Drehrad). Mit Studio-Hinweis-Rest «!» rechts.
local ZUSTAND_FARBE = { ok = "gruen", warnung = "orange", alarm = "rot" }
function Z.kopf(w, L, mitBand)
  local C, s, W, T, v = Z.C, L.s, L.W, w.T, w.v
  local sb = L.kh
  Z.rechteck(0, 0, W, sb, C.kachel)
  local x = 8 * s
  local zt = Z.zeit(w.kopfZeit or 0)
  local zb = Z.text(L, x, sb / 2, zt, 18, C.weiss, LEFT, nil, true)
  x = x + zb + 12 * s
  local rechts = W - 8 * s
  if w.sAusruf and not (w.sHinweis or w.sDauer) then        -- Studio-Datei mit Hinweis: «!» ganz rechts
    local r = max(7, floor(9 * s))
    local ym = floor(sb / 2)
    lcd.color(C.orange)
    lcd.drawFilledCircle(floor(rechts - r), ym, r)
    Z.text(L, rechts - r, ym, "!", 14, C.dunkel, CENTERED, nil, true)
    rechts = rechts - 2 * r - 8 * s
  end
  local rt = w.empT                                      -- «VFR 97 %», sonst «RSSI 80 dB», immer beschriftet
  local rb = 0
  if rt then rb = Z.text(L, rechts, sb / 2, rt, 15, C.weiss, RIGHT) end
  local rest = rechts - rb - 12 * s
  local ph = max(18, floor(26 * s))
  local py = floor((sb - ph) / 2)
  local gr = ph * 0.92 / (1.25 * s)
  local mt, mf, tf
  if (w.nAktiv or 0) > 0 and w.meldText and w.meldText ~= "" then
    mt, mf, tf = w.meldText, w.stufe == 2 and C.rot or C.orange, w.stufe == 2 and C.auf or C.dunkel
  elseif w.hinweis then
    mt, mf, tf = w.hinweis, C.akzent, C.dunkel
  elseif w.sHinweis or w.sDauer then
    mt, mf, tf = w.sHinweis or w.sDauer, w.sHinweis and C.akzent or C.grau, C.dunkel
  end
  if mt and rest - x > 40 then
    Z.rund(x, py, rest - x, ph, ph / 2, mf)
    Z.text(L, x + (rest - x) / 2, sb / 2, mt, 16, tf, CENTERED, rest - x - 12 * s)
    return
  end
  local ab = max(4, floor(6 * s))
  local function pille(t, fb, voll, mind, tf2)
    local b = max(mind or 0, Z.breite(L, t, gr) + ph * 0.8)
    if x + b > rest then b = rest - x end
    if b < ph * 1.5 then return end
    Z.pille(L, x, py, b, ph, t, fb, voll, gr, tf2)
    x = x + b + ab
  end
  pille(T[w.zustand] or "", C[ZUSTAND_FARBE[w.zustand] or "grau"], not (w.stufe == 2 and w.blink), 90 * s)
  if not mitBand and w.phaseAnz then pille(w.phaseAnz, C.akzent, false, nil, C.weiss) end
end

-- Rückfragen: { Titel, Zeile, Text Ja, Ziel Ja, Text links, Ziel links }; die Texte sind Namen aus texte.lua.
local DIALOG = {
  reset = { "resetTitel", "resetZeile", "resetJa", "ja_reset", "abbrechen", "abbrechen" },
  loesch = { "loeschTitel", "loeschZeile", "loeschJa", "ja_loesch", "abbrechen", "abbrechen" },
  f3kStopp = { "stoppTitel", "stoppZeile", "stoppJa", "ja_f3kStopp", "abbrechen", "abbrechen" },
  f3kNeu = { "neuTitel", "neuZeile", "neuJa", "ja_f3kNeu", "abbrechen", "abbrechen" },
  f3kWeiter = { "weiterTitel", "weiterZeile", "weiterJa", "ja_f3kWeiter", "abbrechen", "abbrechen" },
}

-- Rückfrage nach der Linie (Z.rueckfrage): links Abbrechen, rechts «JA, …». Nur «JA, …» ändert etwas.
function Z.dialog(w, L)
  local d = DIALOG[w.dialog]
  if d == nil then return end
  local T = w.T
  local titel = T[d[1]]
  if w.dialog == "loesch" then titel = string.format(titel, tostring(w.loeschNr)) end
  local zeile = d[2] and T[d[2]]
  if w.dialog == "f3kWeiter" and w.weiterRest then      -- Restzeit nach Abzug der Auszeit
    zeile = string.format(T.weiterRest, string.format("%d:%02d", w.weiterRest // 60, w.weiterRest % 60))
  end
  Z.rueckfrage(w, L, titel, zeile, T[d[5]], d[6], T[d[3]], d[4])
end

return Z

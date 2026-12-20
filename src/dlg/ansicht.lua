-- DLG: zeichnet die Plätze einer Ansicht aus der Studio-Datei (Lua-Studio-Format v1, Abschnitte 6.3 und 7; Format 2
-- ohne Symbole und ohne fette Einheit: nur Schmuck aus Text, Linie und Rahmen).
-- Wird nur geladen, wenn zur Fenstergrösse eine Studio-Ansicht passt. Rechnet nichts aus: Werte kommen aus
-- studio.lua (M.wert), Zustände aus den Grenzen (kern.lua bzw. studio.lua), Min/Max/Mittel und Kurven aus M.wecke.
-- Ersetzt nur die Seite FLUG; ELEKTRIK, STARTS und F3K bleiben wie ohne Studio-Datei. Kopfzeile und Seitentasten zeichnet der
-- Kern bzw. diese Datei selbst (reservierte Flächen, studio/beschreibung.json).
local A = {}
local floor, max, min = math.floor, math.max, math.min

local function rgb(t, sonst)
  if t then return lcd.RGB(t[1], t[2], t[3]) end
  return sonst
end

-- Entwurfsgrösse für Z.text aus einer gewünschten Pixelhöhe (Z.text rechnet gr × 1,25 × L.s)
local function gr(L, px) return max(6, px / (1.25 * L.s)) end

local function zahlText(Z, x, dez, eh, zeit)
  if x == nil then return nil end
  if zeit then return Z.zeit(x) end
  local t = Z.zahl(x, dez)
  if eh and eh ~= "" then t = t .. " " .. eh end
  return t
end

-- Farbe des Werts: Alarm/Warnung (Grenze des Werts) vor Farbstufen vor Grundfarbe (Farben fertig in k)
local function farbeVon(q, k, st, x)
  if st == 2 then return k.fA end
  if st == 1 then return k.fW end
  if k.stufen and x then
    local f = nil
    for _, s in ipairs(k.stufen) do if x >= s[1] then f = s[2] end end
    if f then return f end
  end
  return k.fG
end

-- Linie: Kachel Radius 8, Rand 1 px, bei Alarm 3 px in der Alarmfarbe; Hintergrund aus der Studio-Datei.
-- Die Flächen rechnet fest() einmal (k.gK, k.gI), hier wird nur gezeichnet (Befehlsgrenze mit 16 Plätzen).
local function kachel(Z, k, st)
  Z.rundZ(k.gK, st == 2 and k.fA or k.C.rand)
  local g = st == 2 and k.gIA or k.gI                -- Innenfläche: zwei Rechtecke, Ecken 2 Pixel abgeschrägt
  if g then
    local l = lcd
    l.color(k.hg)
    l.drawFilledRectangle(g[1], g[2], g[3], g[4])
    l.drawFilledRectangle(g[5], g[6], g[7], g[8])
  end
end

-- Innenfläche einer Kachel mit Rand d wie Z.innen (linie.lua), als Zahlen für kachel()
local function innenG(x, y, b, h, d)
  x, y, b, h = floor(x) + d, floor(y) + d, floor(b) - 2 * d, floor(h) - 2 * d
  if b < 5 or h < 5 then return nil end
  return { x + 2, y, b - 4, h, x, y + 2, b, h - 4 }
end

-- Linie, Entscheid 2 A: Balken links (Kachel) in der Zustandsfarbe, wenn der Wert überwacht wird, sonst in Akzent
local function balkenLinks(Z, k, st, ueber)
  local C, g = k.C, k.gB
  local l = lcd
  l.color(ueber and Z.stufenFarbe(st or 0, C.gruen) or C.akzent)
  l.drawFilledRectangle(g[1], g[2], g[3], g[4])
end

-- Ring nur in den zwei Grössen der Linie (Aussenradius 66 / Strich 12 oder 48 / 9). Rückgabe: Radius, Strich,
-- Raum oben und unten; nil = keine passt (der Platz zeigt den Wert dann als Zahl)
local function ringGroesse(L, b, h)
  local s = L.s
  for _, r in ipairs({ { 66, 12, 32, 28 }, { 48, 9, 24, 22 } }) do
    local ra = r[1] * s
    if h - (r[3] + r[4]) * s >= ra * 1.71 and b >= 2 * ra + 12 * s then return ra, r[2] * s, r[3] * s, r[4] * s end
  end
  return nil
end

-- Schriftfarbe zu einer Flächenfarbe: Rot, Orange und Grün der Linie als Schrift (hell dunkler), Grundfarbe ohne
-- eigene Farbe aus der Studio-Datei als Hinweisschrift
local function schrift(C, f, k)
  if f == C.rot then return C.sRot end
  if f == C.orange then return C.sOrange end
  if f == C.gruen then return C.sGruen end
  if f == k.fG and k.fGStd then return C.hinweisSchrift end
  return f
end

local function zusatzText(w, q, Z, dez, eh, zeit)
  if q.zusatz == "keine" then return nil end
  local z = w.studio.zx[q.w]
  if z == nil then return nil end
  local x, vor = z[2], "MAX "
  if q.zusatz == "min" then x, vor = z[1], "MIN " elseif q.zusatz == "mittel" then x, vor = (z[4] > 0 and z[3] / z[4] or nil), "Ø " end
  if x == nil then return nil end
  return vor .. zahlText(Z, x, dez, eh, zeit)
end

-- Flugphase als Status: Name der Phase (sonst «Phase n») in der Farbe der Phase aus dem Menü
local function phaseTF(w, Z)
  local v, C = w.v, Z.C
  local nr = v.phase
  local t = v.phaseName or (nr and string.format(w.T.phaseNr, tostring(nr))) or nil
  local f = nr and Z.PHASET[w.cfg["fp" .. nr] or 1] or C.grau   -- Phasenfarbe als Schrift (Studio-Status)
  return t, f
end

-- steht die Einheit schon im Titel? Nur als eigenes Wort (wie Jet und Electric).
local function imTitel(titel, eh)
  if type(titel) ~= "string" or eh == "" then return false end
  local e = eh:gsub("[%^%$%(%)%%%.%[%]%*%+%-%?]", "%%%0")
  return (" " .. titel .. " "):find("[%s%(%[]" .. e .. "[%s%)%]%%]") ~= nil
end
A.imTitel = imTitel

-- Platz, der in die Seitentasten unten reicht, einmal kürzen (gemerkt in q.kurzQ); zu niedrig: nicht zeichnen
local function gekuerzt(q, unten)
  if q.y + q.h <= unten then return q end
  local k = q.kurzQ
  if k == nil or k.unten ~= unten then
    k = {}
    for n, x in pairs(q) do if n ~= "kurzQ" and n ~= "fest" then k[n] = x end end
    k.h, k.unten = unten - q.y, unten
    q.kurzQ = k
  end
  if k.h < 24 then return nil end
  return k
end

-- Festes je Platz einmal rechnen (Befehlsgrenze in paint); neu bei anderer Sprache, Einheit oder Grösse.
-- Wird aus wakeup vorbereitet (A.vorbereiten), sonst beim ersten Zeichnen.
local function fest(w, L, Z, q, ST, eh, name)
  local C, h = Z.C, q.h
  -- eigener dunkler Hintergrund im hellen Design: der ganze Platz mit der dunklen Tabelle (Titel, Nebentext, Balken)
  local hg = q.hintergrund
  if hg and Z.hell and (0.299 * (hg[1] or 0) + 0.587 * (hg[2] or 0) + 0.114 * (hg[3] or 0)) / 255 < 0.5 then C = Z.CD end
  local def = q.art == "lua" and ST.WERTE[q.s]
  local k = { sp = w.sp, eh0 = eh, s = L.s, def = def, zeit = def and def.zeit, u = def and def.u, titel = q.titel or name }
  k.th = min(18, max(9, h * 0.2))                   -- Titelhöhe in Pixeln
  k.pad = max(4, floor(8 * L.s))
  k.tx = floor((L.kompakt and 12 or 16) * L.s)       -- Titel links: rechts vom Balken links (Linie)
  k.r8 = floor(8 * L.s)
  k.ohneEh = q.ohneEinheit or k.zeit or q.darst == "status" or (eh ~= "" and imTitel(k.titel, eh))
  k.lo = q.min or (def and def[4]) or 0
  k.hi = q.max or (def and def[5]) or 100
  if k.hi <= k.lo then k.hi = k.lo + 1 end
  k.uA, k.uW = k.u and (k.u .. "Alarm"), k.u and (k.u .. "Warn")
  k.fehltArt = q.art == "sensor" or q.art == "kanal"
  k.C = C
  k.hg, k.fA, k.fW, k.fG = rgb(q.hintergrund, C.kachel), rgb(q.farbeAlarm, C.rot), rgb(q.farbeWarn, C.orange), rgb(q.farbe, C.akzent)
  k.fGStd = q.farbe == nil
  k.rand = max(2, floor(3 * L.s + 0.5))
  if q.darst == "ring" then k.ra, k.sw, k.rob, k.run = ringGroesse(L, q.b, q.h) end
  k.d = (q.darst == "ring" and not k.ra) and "zahl" or q.darst   -- Linie: passt keine der zwei Ringgrössen, als Zahl
  local s = L.s
  k.gK = Z.rundG(q.x, q.y, q.b, q.h, k.r8)
  k.gI, k.gIA = innenG(q.x, q.y, q.b, q.h, 1), innenG(q.x, q.y, q.b, q.h, k.rand)
  if L.kompakt then k.gB = { floor(q.x + 3 * s), floor(q.y + 8 * s), max(2, floor(3 * s + 0.5)), floor(q.h - 16 * s + 0.5) }
  else k.gB = { floor(q.x + 4 * s), floor(q.y + 10 * s), max(2, floor(4 * s + 0.5)), floor(q.h - 20 * s + 0.5) } end
  -- Titel: Schriftstufe einmal wählen (paint zeichnet ohne Messen, Befehlsgrenze mit Kopfleiste, 0.6.0)
  local d, b = q.darst, q.b
  local tb = (d == "balken_w" or d == "kurve") and max(8, b * 0.5 - (k.tx - k.pad)) or max(8, b - k.tx - k.pad)
  k.tI = type(k.titel) == "string" and Z.stufeText(L, k.titel, gr(L, k.th), tb) or 1
  if q.stufen then
    k.stufen = {}
    for j, e in ipairs(q.stufen) do k.stufen[j] = { e.ab, rgb(e.farbe) } end
  end
  q.fest = k
  return k
end

-- Veränderliches eines Platzes (Wert, Stufe, Farben, Wert- und Zusatztext, Anteil) im wakeup rechnen (A.werte),
-- dazu alle Texte als fertige Zeichenschritte (Z.textG/Z.wertG, k.o) und die Flächen der Balken. Der paint zeichnet
-- nur (Befehlsgrenze: bis 16 Plätze mit runden Kacheln nach der Linie, 0.7.0 wie Electric 0.14.0). Die Texte werden
-- nur neu gerechnet, wenn sich etwas Sichtbares geändert hat; Rückgabe true = neu gerechnet (A.werte zählt mit).
local function werte(w, L, Z, q, ST, k)
  local C = k.C
  local x, eh, dez = ST.wert(w, q.w, q.art, q.s, w.sp)
  if eh ~= k.eh0 then k.dz = false return end        -- Einheit gewechselt: Festes zuerst neu (A.vorbereiten)
  local zeit = k.zeit
  local st = w.studio.st[q.w]
  local ueber = st ~= nil                          -- überwacht: Grenzen aus der Studio-Datei oder aus dem Menü
  if k.u then
    st = w.v[k.uA] and 2 or (w.v[k.uW] and 1 or 0)   -- wie Seite FLUG
    ueber = (w.g[k.uW] or w.g[k.uA]) and true or false
  end
  local fg = farbeVon(q, k, st, x)
  if k.ohneEh then eh = "" end
  local fehlt = k.fehltArt and w.studio.quellen[q.w] == false
  local vz = (q.s == "vario" and x and x > 0.05) and "+" or ""
  local tf = schrift(C, fg, k)
  k.x, k.st, k.ueber, k.fg, k.tf, k.e2 = x, st, ueber, fg, tf, eh
  local wert = fehlt and "---" or (x ~= nil and vz .. zahlText(Z, x, dez, eh, zeit) or nil)
  local zt = q.zusatz ~= "keine" and zusatzText(w, q, Z, dez, eh, zeit) or nil
  local an = x and max(0, min(1, (x - k.lo) / (k.hi - k.lo))) or nil
  k.an = an
  local d = k.d
  local t, f = nil, C.grau                         -- Status: Text und Farbe der Flugphase
  if d == "status" and q.s == "flight_phase" then t, f = phaseTF(w, Z) end
  if k.o and k.oQ == q and k.oW == wert and k.oZ == zt and k.oSt == st and k.oTf == tf and k.oT == t and k.oF == f
    and k.oAn == an then
    k.dz = true
    return false
  end
  k.oQ, k.oW, k.oZ, k.oSt, k.oTf, k.oT, k.oF, k.oAn = q, wert, zt, st, tf, t, f, an
  local x0, y0, b, h = q.x, q.y, q.b, q.h
  local titel, th, pad, tx, s = k.titel, k.th, k.pad, k.tx, L.s
  local o = {}
  if d == "status" then
    Z.textSG(o, x0 + tx, y0 + pad + th / 2, titel, k.tI, C.titel, LEFT)
    Z.wertG(o, L, x0 + b / 2, y0 + (h + th) / 2 + pad / 2, t, gr(L, min(h * 0.4, 34)), f, CENTERED, b - 2 * pad)

  elseif d == "ring" then
    -- Linie: feste Ringgrösse (66/12 oder 48/9), Titel mittig oben, Zahl 42/34 (kleiner Ring 24/20), Einheit 9
    -- darunter, Zusatz mittig unten, Streifen oben nach Entscheid 2
    local ra, sw, ob, un = k.ra, k.sw, k.rob, k.run
    local gross = ra > 60 * s
    Z.textG(o, L, x0 + b / 2, y0 + (gross and 19 or 14) * s, titel, gross and 14 or 12, st == 2 and C.titelAlarm or C.titel,
      CENTERED, b - 16 * s)
    local cx = x0 + b / 2
    local cy = y0 + ob + ra + (h - ob - un - ra * 1.71) / 2
    k.cx, k.cy = cx, cy
    local zahl = fehlt and "---" or (x ~= nil and (zeit and Z.zeit(x) or (vz .. Z.zahl(x, dez))) or nil)
    local lang = zahl and #zahl > 3
    local zg = gross and (lang and 34 or 42) or (lang and 20 or 24)
    local vy = cy - 4 * s
    local _, hw = Z.wertG(o, L, cx, vy, zahl, zg, st and st > 0 and tf or C.weiss, CENTERED, 2 * (ra - sw) - 6 * s, true)
    if eh ~= "" then
      Z.textG(o, L, cx, vy + max(hw or 0, 16 * s) / 2 + (gross and 9 or 7) * s, eh, 9, C.titel, CENTERED, 2 * (ra - sw) - 10 * s)
    end
    if zt then Z.textG(o, L, cx, y0 + h - (gross and 16 or 12) * s, zt, gross and 12 or 10, C.titel, CENTERED, b - 16 * s) end

  elseif d == "balken_w" then
    Z.textSG(o, x0 + tx, y0 + pad + th / 2, titel, k.tI, C.titel, LEFT)
    local bh = max(6, floor(h * 0.22))
    local by = y0 + h - pad - bh - (zt and th or 0)
    local vh = by - (y0 + pad + th) - pad
    Z.wertG(o, L, x0 + b - pad, y0 + pad + th / 2 + max(0, vh - th) / 2, wert, gr(L, max(th, min(vh + th, 44))), tf, RIGHT,
      b * 0.55, true)
    local bx, bb = x0 + tx, b - tx - pad              -- Balken wie Z.balken der Linie, als fertige Flächen
    k.gBs = Z.rundG(bx, by, bb, bh, 3 * s)
    local f = max(0, min(1, an or 0))
    k.gBf = f > 0 and Z.rundG(bx + 2, by + 2, max(2, (bb - 4) * f), bh - 4, 2 * s) or nil
    if zt then Z.textG(o, L, x0 + b - pad, y0 + h - pad - th / 2, zt, gr(L, th), C.titel, RIGHT, b - 2 * pad) end

  elseif d == "balken_s" then
    Z.textSG(o, x0 + b / 2, y0 + pad + th / 2, titel, k.tI, C.titel, CENTERED)
    local vh = min(30, max(12, h * 0.16))
    local zh = zt and th or 0
    local bt = y0 + 2 * pad + th
    local bhoch = y0 + h - pad - vh - zh - pad - bt
    local bb = min(b * 0.4, 40)
    local bx = x0 + (b - bb) / 2
    k.gSs, k.gSf = nil, nil
    if bhoch > 4 then                                 -- senkrechter Balken wie Z.rund und Z.rechteck der Linie
      k.gSs = Z.rundG(bx, bt, bb, bhoch, 3 * s)
      if an and an > 0 then
        local f = max(2, (bhoch - 4) * an)
        k.gSf = { floor(bx + 2), floor(bt + bhoch - 2 - f), floor(bb - 4 + 0.5), floor(f + 0.5) }
      end
    end
    Z.wertG(o, L, x0 + b / 2, y0 + h - pad - zh - vh / 2, wert, gr(L, vh), tf, CENTERED, b - 2 * pad, true)
    if zt then Z.textG(o, L, x0 + b / 2, y0 + h - pad - th / 2, zt, gr(L, th), C.titel, CENTERED, b - 2 * pad) end

  elseif d == "kurve" then
    Z.textSG(o, x0 + tx, y0 + pad + th / 2, titel, k.tI, C.titel, LEFT)
    Z.wertG(o, L, x0 + b - pad, y0 + pad + th / 2, wert, gr(L, th * 1.3), tf, RIGHT, b * 0.48, true)
    if zt then Z.textG(o, L, x0 + b - pad, y0 + h - pad - th / 2, zt, gr(L, th), C.titel, RIGHT, b - 2 * pad) end

  else                                                   -- "zahl"
    Z.textSG(o, x0 + tx, y0 + pad + th / 2, titel, k.tI, st == 2 and C.titelAlarm or C.titel, LEFT)
    local vy = y0 + pad + th + (h - 2 * pad - th - (zt and th or 0)) / 2
    Z.wertG(o, L, x0 + b - pad, vy, wert, gr(L, min(h * 0.42, 52)), tf, RIGHT, b - tx - pad, true)
    if zt then Z.textG(o, L, x0 + b - pad, y0 + h - pad - th / 2, zt, gr(L, th), C.titel, RIGHT, b - 2 * pad) end
  end
  k.o, k.zt = o, zt
  k.dz = true
  return true
end

local function zeichnePlatz(w, L, Z, q, ST, i, unten)
  q = gekuerzt(q, unten)
  if q == nil then return end
  local x0, y0, b, h = q.x, q.y, q.b, q.h
  if q.art == "leer" then lcd.color(rgb(q.hintergrund, Z.C.bg)) lcd.drawFilledRectangle(x0, y0, b, h) return end
  local k = q.fest
  if k == nil or k.sp ~= w.sp or k.s ~= L.s or k.dz == false then
    -- Festes und Werte rechnet das wakeup (A.vorbereiten, A.werte); bis dahin bleibt der Platz ein Bild lang leer
    w.festOffen = true
    return
  end
  if not k.dz then return end                      -- Werte noch nicht gerechnet (A.werte im nächsten wakeup)
  local C = k.C                                    -- Farbtabelle des Platzes (eigener dunkler Hintergrund: dunkle)
  local st, ueber, fg, d = k.st, k.ueber, k.fg, k.d
  kachel(Z, k, st)
  if d ~= "ring" and d ~= "balken_s" then balkenLinks(Z, k, st, ueber) end

  if d == "ring" then
    local s = L.s
    local ra, sw = k.ra, k.sw
    Z.rechteck(x0 + 10 * s, y0 + 3 * s, b - 20 * s, max(2, floor((ra > 60 * s and 4 or 3) * s + 0.5)),
      ueber and Z.stufenFarbe(st or 0, C.gruen) or C.akzent)
    local cx, cy, anteil = k.cx, k.cy, k.an
    Z.bogen(cx, cy, ra - sw, ra, 225, 495, C.spur)
    if anteil and anteil > 0 then Z.bogen(cx, cy, ra - sw, ra, 225, 225 + anteil * 270, fg) end

  elseif d == "balken_w" then
    if k.gBs then                                   -- Balken wie Z.balken, Flächen aus werte() (wakeup)
      Z.rundZ(k.gBs, C.spur)
      if k.gBf then Z.rundZ(k.gBf, fg) end
    end

  elseif d == "balken_s" then
    if k.gSs then
      Z.rundZ(k.gSs, C.spur)
      local g = k.gSf
      if g then
        lcd.color(fg)
        lcd.drawFilledRectangle(g[1], g[2], g[3], g[4])
      end
    end

  elseif d == "kurve" then
    local th, pad, tx = k.th, k.pad, k.tx
    local px, py, pb, ph = x0 + tx, y0 + 2 * pad + th, b - tx - pad, h - 3 * pad - th - (k.zt and th or 0)
    if ph > 4 then
      Z.rechteck(px, py + ph, pb, 1, C.rand)
      local K = w.studio.kurven[i]
      if K then
        -- Punkte rechnet das wakeup (studio.lua M.kurvePunkte) für diese Lage; hier nur die Linien (Befehlsgrenze, 0.6.0)
        local g = K.g
        local lo, hi = k.lo, k.hi
        if g == nil or g[1] ~= px or g[2] ~= py or g[3] ~= pb or g[4] ~= ph or g[5] ~= lo or g[6] ~= hi then
          K.g = { px, py, pb, ph, lo, hi }
          if lcd.invalidate then lcd.invalidate() end
        elseif K.xs and K.pg == g then
          local xs, ys = K.xs, K.ys
          lcd.color(fg)
          local lx, ly = nil, nil
          for j = 1, #xs do
            local sx = xs[j]
            if sx then
              if lx then lcd.drawLine(lx, ly, sx, ys[j]) end
              lx, ly = sx, ys[j]
            else
              lx = nil
            end
          end
        end
      end
    end
  end
  Z.listeZ(k.o)                                    -- Titel, Wert, Einheit, Zusatz (Zeichenschritte aus werte())

  -- antippbar: Starts öffnet die Seite STARTS (3), die Arbeitszeit die Seite F3K (4)
  if q.w == "lua:launches" then Z.ziel(w, "s3", x0, y0, b, h)
  elseif q.w == "lua:f3k_working_time" then Z.ziel(w, "s4", x0, y0, b, h) end
end

-- Schmuck (Format 2 §3.4, ohne Symbole): nach dem Hintergrund, vor den Plätzen; Farbe fest
local function deko(L, Z, liste)
  local C = Z.C
  for _, e in ipairs(liste) do
    local f = e.fc
    if f == nil then f = rgb(e.farbe, C.titel) e.fc = f end
    if e.art == "text" then
      if e.sS == L.s then Z.textS(e.x, e.y + e.h / 2, e.text, e.si, f, LEFT)   -- Stufe im wakeup gewählt
      else Z.text(L, e.x, e.y + e.h / 2, e.text, gr(L, e.h * 0.8), f, LEFT, e.b) end
    elseif e.art == "linie" then
      lcd.color(f)
      lcd.drawLine(e.x, e.y, e.x + e.b, e.y + e.h)
    elseif e.art == "rahmen" then
      lcd.color(f)
      lcd.drawRectangle(e.x, e.y, e.b, e.h)
    end
  end
end

-- Unterkante der Plätze: über den Tasten (wie Z.tasten, ohne zu zeichnen)
local function untenVon(Z, L)
  return Z.tastenOben(L) - L.gp
end

-- Aus wakeup: Werte der vorbereiteten Plätze rechnen (A.werte), im Bild-Takt nach A.vorbereiten. Höchstens 6 Plätze
-- mit neuen Texten je Aufruf (Befehlsgrenze mit 16 Plätzen); der nächste Aufruf macht beim nächsten Platz weiter.
local NEU_JE_AUFRUF = 6
function A.werte(w, L, Z, ans, ST)
  local unten = untenVon(Z, L)
  local P = ans.plaetze
  local N = #P
  local i0, n = ans.wI or 0, 0
  for j = 1, N do
    local i = (i0 + j - 1) % N + 1
    local q = gekuerzt(P[i], unten)
    local k = q and q.fest
    if k and q.art ~= "leer" and k.sp == w.sp and k.s == L.s and werte(w, L, Z, q, ST, k) then
      n = n + 1
      if n >= NEU_JE_AUFRUF then ans.wI = i % N return end
    end
  end
  ans.wI = 0
end

-- Aus wakeup: Festes von höchstens n Plätzen vorbereiten (damit das erste Bild nicht über die Befehlsgrenze kommt)
function A.vorbereiten(w, L, Z, ans, ST, n)
  if ans.deko and ans.dekoS ~= L.s then           -- Schmuck: Farbe und Schriftstufe einmal je Grösse
    for _, e in ipairs(ans.deko) do
      if e.fc == nil then e.fc = rgb(e.farbe, Z.C.titel) end
      if e.art == "text" then e.si, e.sS = Z.stufeText(L, e.text, gr(L, e.h * 0.8), e.b), L.s end
    end
    ans.dekoS = L.s
    return false
  end
  local unten = untenVon(Z, L)
  for _, q0 in ipairs(ans.plaetze) do
    if n <= 0 then return false end
    local q = gekuerzt(q0, unten)
    local k = q and q.fest
    if q and q.art ~= "leer" then
      local _, eh, _, name = ST.wert(w, q.w, q.art, q.s, w.sp)
      if k == nil or k.sp ~= w.sp or k.eh0 ~= eh or k.s ~= L.s then fest(w, L, Z, q, ST, eh, name) n = n - 1 end
    end
  end
  return true
end

function A.zeichne(w, L, Z, ans, ST)
  local unten = Z.tasten(w, L) - L.gp              -- Tasten FLUG | ELEKTRIK | STARTS | F3K bleiben unten (reserviert)
  if ans.deko then
    local ok, e = pcall(deko, L, Z, ans.deko)
    if not ok and not w.dekoFehler then
      w.dekoFehler = true
      print(tostring(w.name) .. ": Fehler beim Zeichnen des Schmucks: " .. tostring(e))
    end
  end
  local P = ans.plaetze
  local i = 1
  w.festOffen = false
  while i <= #P do                                 -- ein pcall für alle Plätze; nach einem Fehler weiter mit dem nächsten
    local ok, e = pcall(function()
      while i <= #P do
        zeichnePlatz(w, L, Z, P[i], ST, i, unten)
        i = i + 1
      end
    end)
    if not ok then
      if not w.platzFehler then
        w.platzFehler = true
        print(tostring(w.name) .. ": Fehler beim Zeichnen von " .. tostring(P[i] and P[i].w) .. ": " .. tostring(e))
      end
      i = i + 1
    end
  end
  if w.festOffen then ans.bereit = nil end          -- fehlende Plätze: wakeup bereitet sie vor (A.vorbereiten)
end

return A

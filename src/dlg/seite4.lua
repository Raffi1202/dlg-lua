-- DLG: Seite F3K nach der Linie (Kompakt-Raster für Listen). Links Aufgabe und Arbeitszeit (antippen: Start/Stopp),
-- bei Poker das Ziel, rechts die Flüge der Runde mit der gewerteten Zeit, unten die Wertung. Vollbild: links 45 %,
-- rechts 55 %, Felder y 82 bis 428; Kompakt: zwei Felder 384 und 385 breit, y 41 bis 274. Die Wertung rechnet
-- S.vorbereiten im wakeup (K.wertung, kurze Liste); S.zeichne zeichnet nur.
local S = {}
local floor, max = math.floor, math.max

function S.vorbereiten(w)
  local k = w.f3k
  local nr = w.cfg.aufgabe or 1
  local a = w.K.AUFGABEN[nr] or w.K.AUFGABEN[1]
  local sc, sum = w.K.wertung(a, k.fl, k.zl)
  local p = w.p4 or {}
  p.a, p.nr, p.sc, p.sum = a, nr, sc, sum
  w.p4 = p
end

function S.zeichne(w, L, Z)
  local C, W, s, g, T = Z.C, L.W, L.s, L.gp, w.T
  local komp = L.kompakt
  local k, f = w.f3k, w.flug
  if not w.p4 then S.vorbereiten(w) end
  local p = w.p4
  local a, nr = p.a, p.nr
  local unten = Z.tasten(w, L)
  local y, fh = L.y0, unten - g - L.y0

  -- links: Aufgabe, Arbeitszeit (ganze Fläche antippbar: Start / Stopp)
  local lb = komp and floor((W - 3 * g) / 2) or floor(W * 0.45)
  Z.kachel(L, g, y, lb, fh)
  Z.ziel(w, "az", g, y, lb, fh)
  local kb = max(floor((komp and 40 or 44) * s), L.tipp)
  local kh = max(floor((komp and 30 or 35) * s), L.tipp)
  local ky = y + (komp and 4 or 5) * s
  local titel = a[1] .. " " .. T["a" .. nr] .. (a[2] and (" " .. floor(a[2] / 60) .. "'") or "")
  Z.text(L, g + lb / 2, ky + kh / 2, titel, komp and 14 or 17, C.weiss, CENTERED, lb - 2 * kb - 20 * s, true)
  if not k.an then
    Z.knopf(w, L, "aufg_m", g + 6 * s, ky, kb, kh, "<", C.titel, false, komp and 15 or 18, C.weiss)
    Z.knopf(w, L, "aufg_p", g + lb - kb - 6 * s, ky, kb, kh, ">", C.titel, false, komp and 15 or 18, C.weiss)
  end
  Z.text(L, g + lb / 2, ky + kh + (komp and 9 or 18) * s, T.arbeitszeit, komp and 11 or 13, C.titel, CENTERED, lb - 20 * s)
  local zeit
  if a[2] == nil then zeit = k.lauf or 0 else zeit = k.an and k.rest or a[2] end
  local farbe = (k.an and a[2] and k.rest < 60) and C.sOrange or (k.an and C.sGruen or C.weiss)
  if k.ende and not k.an and a[2] then zeit, farbe = 0, C.titel end
  local poker = a[3] == "poker"
  Z.wert(L, g + lb / 2, y + fh * (komp and (poker and 0.42 or 0.47) or 0.48), Z.zeit(a[2] and math.ceil(zeit) or zeit),
    komp and 48 or 64, farbe, CENTERED, lb - 20 * s, true)
  if poker then                                   -- Poker: Zielzeit wählen (−/+ 5 s, W = Ende Arbeitszeit), fest ab Wurf bis erreicht
    local zh2 = max(floor((komp and 30 or 36) * s), L.tipp)
    local zy = y + fh * (komp and 0.69 or 0.72) - zh2 / 2
    local zt
    if k.zielFest then zt = (k.zielAkt == -1) and T.zielW or Z.zeit(k.zielAkt)
    else zt = k.zielW and T.zielW or Z.zeit(w.cfg.pokerZiel or 60) end
    local txb = k.zielFest and lb - 20 * s or lb - 3 * kb - 30 * s
    Z.text(L, k.zielFest and g + lb / 2 or g + 8 * s + kb + (lb - 3 * kb - 22 * s) / 2, zy + zh2 / 2, T.ziel .. " " .. zt,
      komp and 15 or 20, k.zielFest and C.sOrange or C.weiss, CENTERED, txb, true)
    if not k.zielFest then
      Z.knopf(w, L, "z_m", g + 8 * s, zy, kb, zh2, "-", C.titel, false, komp and 15 or 18, C.weiss)
      Z.knopf(w, L, "z_p", g + lb - 2 * kb - 14 * s, zy, kb, zh2, "+", C.titel, false, komp and 15 or 18, C.weiss)
      if not k.wFertig then
        Z.knopf(w, L, "z_w", g + lb - kb - 8 * s, zy, kb, zh2, T.zielW, k.zielW and C.gruen or C.titel, k.zielW == true,
          komp and 14 or 16, C.weiss)
      end
    end
  end
  local hinweis = not (L.klasse == "M" or (komp and L.klein))
  if f and f.f3k then
    Z.text(L, g + lb / 2, y + fh - (hinweis and (komp and 30 or 46) or (komp and 16 or 24)) * s,
      T.flugKurz .. " " .. Z.zeit(f.t), komp and 15 or 22, C.titel, CENTERED, lb - 20 * s)
  end
  if hinweis then Z.text(L, g + lb / 2, y + fh - (komp and 11 or 16) * s, T.tippStart, komp and 10 or 11, C.titel, CENTERED, lb - 20 * s) end

  -- rechts: Flüge der Runde
  local x2 = 2 * g + lb
  local rb = W - x2 - g
  Z.kachel(L, x2, y, rb, fh)
  Z.text(L, x2 + 12 * s, y + (komp and 17 or 18) * s, T.flugeAufgabe, komp and 14 or 17, C.weiss, LEFT, rb - 24 * s, true)
  local sc, sum = p.sc, p.sum
  local zh = (komp and 26 or 32) * s
  local oben = (komp and 40 or 48) * s
  local fuss = (komp and 28 or 36) * s
  local platz = max(1, floor((fh - oben - fuss) / zh + 0.5))
  local n = #k.fl + ((f and f.f3k) and 1 or 0)
  local ab = max(1, n - platz + 1)
  local gn, gz, gw = komp and 13 or 17, komp and 15 or 20, komp and 13 or 17
  if n == 0 then Z.text(L, x2 + rb / 2, y + fh / 2, T.noFlug, komp and 14 or 16, C.titel, CENTERED, rb - 20 * s) end
  for i = ab, n do
    local yy = y + oben + (i - ab) * zh
    Z.text(L, x2 + 14 * s, yy, tostring(i), gn, C.titel, LEFT)
    if i <= #k.fl then
      Z.text(L, x2 + rb * 0.5, yy, Z.zeit(k.fl[i]), gz, C.weiss, RIGHT)
      if sc[i] then Z.text(L, x2 + rb - 12 * s, yy, Z.zeit(sc[i]), gw, C.titel, RIGHT) end
    else
      Z.text(L, x2 + rb * 0.5, yy, Z.zeit(f.t), gz, C.weiss, RIGHT)
      Z.text(L, x2 + rb - 12 * s, yy, T.laeuft, komp and 12 or 15, C.sGruen, RIGHT)
    end
  end
  local wt = T.wertung .. " " .. Z.zeit(sum or 0)
  if poker then wt = wt .. "   " .. string.format(T.treffer, tostring(k.treffer or 0)) end
  Z.text(L, x2 + 12 * s, y + fh - (komp and 14 or 18) * s, wt, komp and 13 or 15, C.weiss, LEFT, rb - 24 * s, true)
end

return S

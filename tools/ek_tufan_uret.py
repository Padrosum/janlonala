#!/usr/bin/env python3
"""Tufan boss seridi (432x72) ve sel basmis koy meydani zemini (320x240)."""
import math
import os
import random
import numpy as np
import sprite_uret as S
import arena_uret as A

W, H = A.W, A.H

# Derin petrol mavisinden acik kopuk beyazina 6 tonluk su rampasi
SU = S.ramp('0a202c', '123442', '1b4f60', '2a7380', '5aa6ae', 'bfe9ec')
KOPUK = S.h('ebfafa')
GOZ_ACIK = S.h('ccf4fa')
GOZ_PARLAK = S.h('f6ffff')
TAHTA = S.ramp('362116', '543422', '7a4c32', '9d6744')
BRONZ = S.BRONZ
CIZGI = S.CIZGI

# Zemin paletleri (sakin, dusuk karsitlikli)
CAMUR = S.ramp('131d22', '19262d', '203038', '273a43', '2f454f')
TAS_ISLAK = S.ramp('172228', '1e2c33', '25363f', '2d414b')
SU_DERIN = S.h('101a1f')
YOSUN = S.ramp('1b2e22', '243c2c', '304c36')
CAKIL = S.ramp('233137', '2e3f47', '3d5058')
ENKAZ = S.ramp('1e1f20', '2b2824', '39322b', '483e33')
SU_IZ = S.h('35525c')
SU_KIYI = S.h('152229')
SU_KOPUK_INCE = S.h('466872')

ADA = S.ramp('384044', '4d5558', '626b6e', '798386')
BORDUR = S.ramp('2b3135', '41494d', '5a6367', '828c8f')

# (sutun, satir, genislik, yukseklik) - 16 px hucre
ADALAR = [
	(8, 6, 4, 3),
	(2, 2, 3, 3),
	(15, 2, 3, 3),
	(2, 10, 3, 3),
	(15, 10, 3, 3),
]


def _su_elips(t, cx, cy, rx, ry, pal=SU, isik=(-0.55, -0.75)):
	for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
		for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
			dx = (x - cx) / max(0.1, rx)
			dy = (y - cy) / max(0.1, ry)
			if dx * dx + dy * dy <= 1.0:
				k = dx * isik[0] + dy * isik[1]
				if k > 0.70:
					idx = min(len(pal) - 1, 5)
				elif k > 0.36:
					idx = min(len(pal) - 1, 4)
				elif k > 0.02:
					idx = min(len(pal) - 1, 3)
				elif k > -0.34:
					idx = min(len(pal) - 1, 2)
				elif k > -0.68:
					idx = 1
				else:
					idx = 0
				t.px(x, y, pal[idx])


def _su_cokgen(t, pts, pal=SU):
	ys = [p[1] for p in pts]
	for y in range(int(min(ys)), int(max(ys)) + 1):
		xs = []
		for (x1, y1), (x2, y2) in zip(pts, pts[1:] + pts[:1]):
			if (y1 <= y + 0.5) != (y2 <= y + 0.5):
				xs.append(x1 + (y + 0.5 - y1) * (x2 - x1) / (y2 - y1))
		xs.sort()
		for a, b in zip(xs[::2], xs[1::2]):
			ai, bi = int(round(a)), int(round(b))
			gen = max(1, bi - ai)
			for x in range(ai, bi):
				u = (x - ai + 0.5) / gen
				if u < 0.12:
					idx = 2
				elif u < 0.30:
					idx = 4
				elif u < 0.52:
					idx = 3
				elif u < 0.74:
					idx = 2
				elif u < 0.90:
					idx = 1
				else:
					idx = 0
				t.px(x, y, pal[idx])


def _akinti_ciz(t, faz, oy_govde, gen_daralt=0):
	"""Govdeden asagi dogru akan yumusak dalga seritleri."""
	hatlar = [
		(22 + gen_daralt, 26, 48, 0.0, SU[4], 1),
		(26, 25, 42, 0.35, SU[3], 2),
		(30, 24, 56, 0.60, SU[0], 1),
		(33, 27, 60, 0.18, SU[4], 1),
		(38, 25, 60, 0.48, SU[1], 1),
		(41, 24, 55, 0.78, SU[4], 1),
		(46, 26, 46, 0.25, SU[0], 1),
		(49 - gen_daralt, 27, 48, 0.55, SU[3], 1),
	]
	for x0, y_bas, y_son, kay, renk, kal in hatlar:
		bas = int(y_bas + oy_govde)
		son = int(min(64, y_son + oy_govde // 2))
		for y in range(bas, son):
			k = ((y - bas) * 0.26 - faz * 2.0 + kay * math.tau) % math.tau
			if k < 2.6:
				dx = round(math.sin((y + faz * 6.0) * 0.20 + kay * 4.0) * 1.6)
				xx = int(x0 + dx)
				if 0 <= xx < 72 and 0 <= y < 72 and t.a[y, xx, 3] > 0:
					t.px(xx, y, renk)
					if kal > 1 and xx + 1 < 72 and t.a[y, xx + 1, 3] > 0:
						t.px(xx + 1, y, SU[4] if k < 1.1 else renk)


def _enkaz_ciz(t, oy_govde, faz):
	"""Govde icinde secilen batmis kirik tekne tahtasi ve bronz can."""
	# Sol bel/gogus: egik kirik tekne tahtasi
	tx, ty = 22, 38 + oy_govde
	tahta_noktalar = [
		(tx, ty + 2),
		(tx + 10, ty - 2),
		(tx + 12, ty + 1),
		(tx + 10, ty + 3),
		(tx + 1, ty + 7),
		(tx - 1, ty + 4),
	]
	t.cokgen(tahta_noktalar, TAHTA)
	t.cizgi(tx, ty + 2, tx + 9, ty - 2, TAHTA[3])
	t.cizgi(tx + 1, ty + 5, tx + 10, ty + 1, TAHTA[0])
	t.px(tx + 3, ty + 3, BRONZ[2])
	t.px(tx + 7, ty + 1, BRONZ[1])
	# Alt kenarda ince su ortusu (su icinde gomulu hissi)
	for i in range(5):
		t.px(tx + 1 + i * 2, ty + 6 - i * 0.6, SU[2])
		t.px(tx + 2 + i * 2, ty + 5 - i * 0.6, SU[3])

	# Sag gogus/bel: batmis bronz can
	cx, cy = 44, 41 + oy_govde + round(math.sin(faz) * 0.5)
	t.dik(cx - 1, cy - 5, 3, 2, BRONZ[1])
	t.px(cx, cy - 5, BRONZ[3])
	t.cokgen([
		(cx - 2, cy - 3),
		(cx + 2, cy - 3),
		(cx + 4, cy + 3),
		(cx - 4, cy + 3),
	], BRONZ)
	t.dik(cx - 4, cy + 2, 9, 1, BRONZ[3])
	t.dik(cx - 3, cy + 3, 7, 1, BRONZ[0])
	t.px(cx, cy + 4, BRONZ[2])
	# Canin yanindan cikan kucuk su kabarciklari
	b1 = int(faz * 2.0) % 3
	b2 = (int(faz * 2.0) + 1) % 3
	t.px(cx + 4, cy - 1 - b1, SU[5])
	t.px(cx - 4, cy + 1 - b2, SU[4])

	# Alt girdapta kucuk batmis tahta parcasi
	t.cizgi(27, 56, 33, 55, TAHTA[1], 2)
	t.cizgi(27, 56, 32, 55, TAHTA[2], 1)


def _kopuk_tac(t, cx, y0, faz, kabarik=0):
	"""Kivrilarak kabaran dalga/kopuk taci."""
	# Alt kopuk seridi
	for dx in range(-8, 9):
		yy = y0 + round(abs(dx) * 0.22)
		t.px(cx + dx, yy, SU[4])
		t.px(cx + dx, yy - 1, SU[5])
	# Kivrak sivri dalga disleri (ortadan iki yana acilan)
	disler = [
		(-8, 5 + kabarik, -3.5),
		(-5, 7 + kabarik, -1.8),
		(-2, 6 + kabarik, -0.5),
		(0, 9 + kabarik, 0.2),
		(3, 7 + kabarik, 1.4),
		(6, 6 + kabarik, 2.8),
		(8, 4 + kabarik, 4.0),
	]
	for dx, boy, egim in disler:
		s = math.sin(faz + dx * 0.5) * 0.7
		bx = cx + dx
		ux = bx + egim + s
		uy = y0 - boy
		mx = bx + egim * 0.35
		my = y0 - boy * 0.55
		t.cizgi(bx, y0 + 1, mx, my, SU[4], 3)
		t.cizgi(mx, my, ux, uy, SU[5], 2)
		t.px(ux, uy, KOPUK)
		t.px(ux + (1 if egim >= 0 else -1), uy + 1, SU[5])


def _dalga_kol(t, omuz_x, omuz_y, dirsek_x, dirsek_y, uc_x, uc_y, sol, kol, faz):
	"""Dalga gibi kabaran, koyu su govdeli ve ucu kopuklu kivrik kol."""
	s = -1 if sol else 1
	KOL_PAL = [SU[0], SU[0], SU[1], SU[2], SU[3], SU[4]]
	# Omuz kabarmasi (dalga sirti)
	_su_elips(t, omuz_x, omuz_y, 7.2, 6.0, KOL_PAL, (-0.5, -0.75))

	# Kivrik dalga kolu (koyu petrol govde, ust kenarda ince isik)
	adimlar = 16
	for k in range(adimlar + 1):
		u = k / adimlar
		iu = 1.0 - u
		px = iu * iu * omuz_x + 2 * iu * u * dirsek_x + u * u * uc_x
		py = iu * iu * omuz_y + 2 * iu * u * dirsek_y + u * u * uc_y
		r = 5.4 - u * 1.5 + math.sin(u * math.pi) * 1.0
		if kol == -1 and u > 0.65:
			r += (u - 0.65) * 4.0
		_su_elips(t, px, py, r, r * 0.90, KOL_PAL, (-0.45, -0.80))

	# Dis ust sirt boyunca tek akici dalga kopugu damari
	for k in range(1, adimlar):
		u = k / adimlar
		iu = 1.0 - u
		px = iu * iu * omuz_x + 2 * iu * u * dirsek_x + u * u * uc_x
		py = iu * iu * omuz_y + 2 * iu * u * dirsek_y + u * u * uc_y
		r = 4.6 - u * 1.2 + math.sin(u * math.pi) * 0.8
		ox = px + s * r * 0.72
		oy = py - r * 0.55
		t.px(ox, oy, SU[5] if (sol and k % 3 != 0) else SU[4])
		if k % 4 == int(faz * 2) % 4:
			t.px(ox - s, oy + 1, SU[3])

	# Uc kisim: dalga pencesi ve kopuk sicramalari
	if kol == 1:
		# Yukari kalkmis kirilmak uzere olan sivri dalga pencesi
		t.cizgi(uc_x - 3, uc_y + 1, uc_x + 3, uc_y + 1, SU[3], 2)
		for k in range(3):
			dx = (k - 1) * 3.2
			ux = uc_x + dx + s * (1.6 if k == 2 else -0.6)
			uy = uc_y - 6.0 - (2.0 if k == 1 else 0.0)
			t.cizgi(uc_x + dx * 0.5, uc_y + 1, ux, uy, SU[4], 2)
			t.px(ux, uy - 1, KOPUK)
			t.px(ux + s, uy, SU[5])
	elif kol == -1:
		# One cokup etrafa kopuk sacan buyuk dalga darbesi
		for k in range(5):
			aci = (math.pi * 0.55 if sol else math.pi * 0.45) + s * (0.2 + k * 0.34)
			uz = 7.5 + (k % 2) * 3.0
			ax = uc_x + math.cos(aci) * uz * (-1 if sol else 1)
			ay = uc_y - abs(math.sin(aci)) * 3.5 + k * 1.4
			t.cizgi(uc_x, uc_y, ax, ay, SU[5], 2)
			t.px(ax, ay, KOPUK)
		t.dik(uc_x - 4, uc_y + 1, 8, 2, KOPUK)
		for ox, oy in ((3, -8), (7, -5), (10, -1), (-2, -10)):
			t.dik(uc_x + s * ox, uc_y + oy, 2, 2, KOPUK)
	else:
		# Salinan kivrik dalga ucu
		for k in range(3):
			tx = uc_x + s * (2.0 + k * 2.2)
			ty = uc_y + 3.0 + k * 1.4 + math.sin(faz + k) * 0.8
			t.cizgi(uc_x + (k - 1) * 1.8, uc_y, tx, ty, SU[4] if k == 2 else SU[5], 2 if k == 0 else 1)
			t.px(tx, ty, KOPUK)


def _girdap_taban(t, faz, kol):
	"""Bel hizasindan asagisi: kabaran dalga ve donen girdap."""
	gen = 28 if kol == -1 else (22 if kol == 1 else 24)
	# Ana girdap kutlesi (yandan dalga cikintili, pankek degil)
	_su_elips(t, 35.5, 62, gen, 6.4, SU, (-0.45, -0.8))
	_su_elips(t, 35.5, 55, gen - 5, 7.6, SU, (-0.45, -0.75))
	_su_elips(t, 35.5, 48, gen - 9, 7.2, SU, (-0.5, -0.75))

	# Sol ve sagda kivrilarak kabaran dalga kanatlari
	for s in (-1, 1):
		wx = 35.5 + s * (gen - 3)
		wy = 60 if kol != -1 else 58
		t.cizgi(35.5 + s * (gen - 10), 63, wx, wy - 3, SU[3 if s == -1 else 2], 5)
		t.cizgi(wx, wy - 3, wx + s * 2, wy - 7, SU[5 if s == -1 else 4], 2)
		t.px(wx + s * 2, wy - 8, KOPUK)

	# Donen capraz girdap seritleri
	for kat, (y_m, rx, ry) in enumerate(((63, gen - 2, 3.8), (56, gen - 7, 3.6), (50, gen - 11, 3.2))):
		for i in range(40):
			a = i / 40.0 * math.tau + faz * (1 if kat % 2 == 0 else -1)
			if math.sin(a) < -0.1:
				continue
			x = 35.5 + math.cos(a) * rx
			y = y_m + math.sin(a) * ry + math.cos(a) * 1.1
			if (i // 5 + kat) % 2 == 0:
				t.dik(x, y, 2, 1, SU[5] if kat == 0 else SU[4])
			else:
				t.px(x, y, SU[0])

	# Alt kopuk kenari
	for dx in range(-gen + 3, gen - 2, 4):
		yy = 66 + round(math.sin(dx * 0.45 + faz * 2.0) * 1.0)
		if yy < 69:
			t.dik(35 + dx, yy, 3, 1, SU[5])
			if abs(dx) % 8 == 3:
				t.px(36 + dx, yy - 1, KOPUK)

	if kol == -1:
		# Vurus aninda iki yana patlayan dalga duvarlari
		for s in (-1, 1):
			for k in range(4):
				sx = 35.5 + s * (26 + k * 2)
				sy = 61 - k * 3.5
				t.cizgi(35.5 + s * 20, 63, sx, sy, SU[5], 2)
				t.px(sx, sy - 1, KOPUK)


def tufan_kare(i):
	t = S.Tuval(72, 72, 0)
	faz = i / 4.0 * math.tau if i < 4 else (0.5 if i == 4 else 1.8)
	b = [0, 1, 2, 1, -2, 3][i]
	kol = 0 if i < 4 else (1 if i == 4 else -1)
	oy_govde = b
	gen_dar = 2 if kol == 1 else (-2 if kol == -1 else 0)

	# 1. Bel alti kabaran girdap
	_girdap_taban(t, faz, kol)

	# 2. Ust govde: genis omuzlu insansi su kutlesi
	govde = [
		(19 + gen_dar, 25 + oy_govde),
		(52 - gen_dar, 25 + oy_govde),
		(49 - gen_dar, 41 + oy_govde // 2),
		(46, 51),
		(25, 51),
		(22 + gen_dar, 41 + oy_govde // 2),
	]
	_su_cokgen(t, govde, SU)
	_su_elips(t, 35.5, 31 + oy_govde, 15 - gen_dar, 9.0, SU, (-0.55, -0.7))
	# Omuz ust isik hatti
	t.cizgi(22 + gen_dar, 25 + oy_govde, 32, 24 + oy_govde, SU[5], 1)

	# 3. Govde icindeki batmis nesneler
	_enkaz_ciz(t, oy_govde, faz)

	# 4. Asagi dogru akan akinti seritleri
	_akinti_ciz(t, faz, oy_govde, gen_dar)

	# 5. Bas: omuzlarla butunlesen yumusak kemerli su basligi
	bx, by = 35.5, 19 + oy_govde
	bas_pts = [
		(bx - 12, by + 8),
		(bx - 10, by - 2),
		(bx - 7, by - 8),
		(bx + 7, by - 8),
		(bx + 10, by - 2),
		(bx + 12, by + 8),
	]
	_su_cokgen(t, bas_pts, SU)
	_su_elips(t, bx, by + 1, 5.8, 6.2, [SU[0], SU[0], SU[1], SU[2]], (-0.4, -0.6))

	# Iki solgun isikli, hafif cekik goz
	t.dik(29, by - 2, 5, 2, SU[3])
	t.dik(30, by - 2, 3, 1, GOZ_ACIK)
	t.px(32, by - 2, GOZ_PARLAK)
	t.px(31, by - 1, GOZ_ACIK)

	t.dik(37, by - 2, 5, 2, SU[3])
	t.dik(38, by - 2, 3, 1, GOZ_ACIK)
	t.px(38, by - 2, GOZ_PARLAK)
	t.px(39, by - 1, GOZ_ACIK)

	# Agiz yerine asagi akan koyu/acik akinti yarigi
	agiz_uz = 12 if kol == 1 else (13 if kol == -1 else 10)
	for dy in range(agiz_uz):
		sx = round(math.sin((dy + faz * 2.5) * 0.75) * 0.9)
		t.px(bx + sx, by + 2 + dy, SU[0])
		t.px(bx + sx - 1, by + 2 + dy, SU[0] if dy < 4 else SU[1])
		if dy % 3 == (i % 3):
			t.px(bx + sx + 1, by + 2 + dy, SU[4])
		elif dy % 4 == ((i + 1) % 4):
			t.px(bx + sx + 1, by + 2 + dy, SU[5])

	# 6. Kopukten tac
	_kopuk_tac(t, bx, by - 8, faz, kabarik=1 if kol == 1 else 0)

	# 7. Dalga kollar
	s = round(math.sin(faz) * 1.6) if kol == 0 else 0
	if kol == 0:
		_dalga_kol(t, 20, 29 + oy_govde, 11, 38 + oy_govde + s, 14, 51 + oy_govde - s, True, 0, faz)
		_dalga_kol(t, 51, 29 + oy_govde, 60, 38 + oy_govde - s, 57, 51 + oy_govde + s, False, 0, faz)
	elif kol == 1:
		# Kabarip iki kolunu kaldirmis
		_dalga_kol(t, 20, 26 + oy_govde, 9, 19 + oy_govde, 14, 9, True, 1, faz)
		_dalga_kol(t, 51, 26 + oy_govde, 62, 19 + oy_govde, 57, 9, False, 1, faz)
	else:
		# One cokmus, kopuk saciyor
		_dalga_kol(t, 19, 31 + oy_govde, 8, 43 + oy_govde, 13, 55, True, -1, faz)
		_dalga_kol(t, 52, 31 + oy_govde, 63, 43 + oy_govde, 58, 55, False, -1, faz)
		# Ustten savrulan damlaciklar
		for dx, dy in ((-22, 35), (-18, 28), (18, 28), (22, 35), (-27, 46), (27, 46)):
			t.dik(35 + dx, dy, 2, 2, SU[5])
			t.px(35 + dx, dy, KOPUK)

	# 8. Koyu dis cizgi
	t.cizgile(CIZGI)
	return t


def boss_uret():
	os.makedirs(S.CIKIS, exist_ok=True)
	kareler = [tufan_kare(i) for i in range(6)]
	S.serit('boss_tufan', kareler)


def _ada_maskesi():
	m = np.zeros((H, W), dtype=bool)
	for sx, sy, gw, gh in ADALAR:
		x0, y0 = sx * 16, sy * 16
		m[y0:y0 + gh * 16, x0:x0 + gw * 16] = True
	return m


def _ada_ciz(t, r, sx, sy, gw, gh):
	x0, y0 = sx * 16, sy * 16
	ww, hh = gw * 16, gh * 16
	x1, y1 = x0 + ww, y0 + hh

	# Dis su kiyi halkasi (yumusak islak kenar, golge degil)
	for x in range(x0 - 2, x1 + 2):
		if 0 <= x < W:
			if y0 - 1 >= 0:
				t.px(x, y0 - 1, SU_KIYI)
			if y0 - 2 >= 0 and (x + r.randrange(3)) % 5 == 0:
				t.px(x, y0 - 2, SU_KOPUK_INCE)
			if y1 < H:
				t.px(x, y1, SU_KIYI)
			if y1 + 1 < H and (x + r.randrange(3)) % 6 == 0:
				t.px(x, y1 + 1, SU_KOPUK_INCE)
	for y in range(y0 - 1, y1 + 1):
		if 0 <= y < H:
			if x0 - 1 >= 0:
				t.px(x0 - 1, y, SU_KIYI)
			if x0 - 2 >= 0 and (y + r.randrange(3)) % 5 == 0:
				t.px(x0 - 2, y, SU_KOPUK_INCE)
			if x1 < W:
				t.px(x1, y, SU_KIYI)
			if x1 + 1 < W and (y + r.randrange(3)) % 6 == 0:
				t.px(x1 + 1, y, SU_KOPUK_INCE)

	# Ada ic kesme tas doseme
	t.dik(x0, y0, ww, hh, ADA[1])
	for j in range(gh):
		for i in range(gw):
			bx, by = x0 + i * 16, y0 + j * 16
			ton = r.choice([1, 2, 2, 2])
			t.dik(bx, by, 16, 16, ADA[ton])
			t.dik(bx, by, 16, 1, ADA[min(3, ton + 1)])
			t.dik(bx, by, 1, 16, ADA[min(3, ton + 1)])
			t.dik(bx, by + 15, 16, 1, ADA[0])
			t.dik(bx + 15, by, 1, 16, ADA[0])
			# Ikinci kucuk tas derzi
			if r.random() < 0.55:
				hx = bx + 8
				t.dik(hx, by + 1, 1, 14, ADA[0])
				if hx + 1 < x1:
					t.dik(hx + 1, by + 1, 1, 14, ADA[min(3, ton + 1)])
			else:
				hy = by + 8
				t.dik(bx + 1, hy, 14, 1, ADA[0])
				if hy + 1 < y1:
					t.dik(bx + 1, hy + 1, 14, 1, ADA[min(3, ton + 1)])
			for _ in range(6):
				t.px(bx + r.randrange(1, 15), by + r.randrange(1, 15), ADA[r.choice([0, 1, 3])])

	# Kenarlarda kesme tas bordur (3 px)
	t.dik(x0, y0, ww, 3, BORDUR[2])
	t.dik(x0, y0, ww, 1, BORDUR[3])
	t.dik(x0, y0 + 2, ww, 1, BORDUR[0])
	t.dik(x0, y1 - 3, ww, 3, BORDUR[1])
	t.dik(x0, y1 - 3, ww, 1, BORDUR[2])
	t.dik(x0, y1 - 1, ww, 1, BORDUR[0])
	t.dik(x0, y0 + 1, 3, hh - 2, BORDUR[2])
	t.dik(x0, y0, 1, hh, BORDUR[3])
	t.dik(x0 + 2, y0 + 2, 1, hh - 4, BORDUR[0])
	t.dik(x1 - 3, y0 + 1, 3, hh - 2, BORDUR[1])
	t.dik(x1 - 3, y0 + 2, 1, hh - 4, BORDUR[2])
	t.dik(x1 - 1, y0, 1, hh, BORDUR[0])
	for x in range(x0 + 8, x1 - 4, 8):
		t.dik(x, y0, 1, 3, BORDUR[0])
		t.dik(x, y1 - 3, 1, 3, BORDUR[0])
	for y in range(y0 + 8, y1 - 4, 8):
		t.dik(x0, y, 3, 1, BORDUR[0])
		t.dik(x1 - 3, y, 3, 1, BORDUR[0])
	for kx, ky in ((x0, y0), (x1 - 3, y0), (x0, y1 - 3), (x1 - 3, y1 - 3)):
		t.dik(kx, ky, 3, 3, BORDUR[2])
		t.px(kx, ky, BORDUR[3])
		t.px(kx + 2, ky + 2, BORDUR[0])

	# Hafif catlak (dusuk karsitlik)
	for _ in range(2):
		cx = r.randrange(x0 + 6, x1 - 6)
		cy = r.randrange(y0 + 6, y1 - 6)
		A.catlak(t, r, cx, cy, r.randint(5, 10), ADA[0], ADA[2])
	# Bordur kenarinda nemli yosun
	for _ in range(11):
		side = r.randrange(4)
		if side == 0:
			mx, my = r.randrange(x0 + 2, x1 - 3), y0 + r.choice([2, 3])
		elif side == 1:
			mx, my = r.randrange(x0 + 2, x1 - 3), y1 - r.choice([3, 4])
		elif side == 2:
			mx, my = x0 + r.choice([2, 3]), r.randrange(y0 + 2, y1 - 3)
		else:
			mx, my = x1 - r.choice([3, 4]), r.randrange(y0 + 2, y1 - 3)
		t.dik(mx, my, r.choice([1, 2]), r.choice([1, 2]), r.choice(YOSUN))


def _batik_tahta(t, maske, x, y, uz, kal, aci, civi=True):
	"""Sakin, yari suya batmis ahsap parcasi."""
	ca, sa = math.cos(aci), math.sin(aci)
	for i in range(int(uz)):
		if i > uz * 0.72 and i % 2 == 0:
			continue
		px = x + ca * i
		py = y + sa * i
		if 1 <= px < W - 2 and 1 <= py < H - 2 and not maske[int(py), int(px)]:
			for d in range(kal):
				qx, qy = int(round(px - sa * d)), int(round(py + ca * d))
				if 0 <= qx < W and 0 <= qy < H and not maske[qy, qx]:
					renk = ENKAZ[3] if d == 0 else (ENKAZ[1] if d == kal - 1 else ENKAZ[2])
					if i > uz * 0.65:
						renk = ENKAZ[0]
					t.px(qx, qy, renk)
	if civi and 0 <= int(x + ca * 2) < W and 0 <= int(y + sa * 2) < H and not maske[int(y + sa * 2), int(x + ca * 2)]:
		t.px(x + ca * 2, y + sa * 2, SU_IZ)


def zemin_uret():
	os.makedirs(A.CIKIS, exist_ok=True)
	r = random.Random(27)
	maske = _ada_maskesi()

	# Taban: islak camur ve koyu su gurultusu
	t = A.toprak(r, CAMUR)

	# Islak koyu kaldirim taslari (duzensiz kaydirilmis, cok dusuk karsitlik)
	boy = 16
	for j in range(H // boy):
		kay = 8 if j % 2 else 0
		for i in range(-1, W // boy + 1):
			x, y = i * boy + kay, j * boy
			if r.random() < 0.60:
				c = r.choice([1, 1, 2])
				for dy in range(1, boy - 1):
					for dx in range(1, boy - 1):
						px, py = x + dx, y + dy
						if 0 <= px < W and 0 <= py < H and not maske[py, px]:
							if dy == 1:
								t.px(px, py, TAS_ISLAK[min(3, c + 1)])
							elif dy == boy - 2 or dx == boy - 2:
								t.px(px, py, TAS_ISLAK[0])
							else:
								t.px(px, py, TAS_ISLAK[c])
				for _ in range(3):
					px, py = x + r.randrange(2, boy - 2), y + r.randrange(2, boy - 2)
					if 0 <= px < W and 0 <= py < H and not maske[py, px]:
						t.px(px, py, TAS_ISLAK[r.choice([0, 3])])

	# Sakin su dalga cizgileri (koyulasip acilan dogal gurultunun ustunde)
	for _ in range(95):
		x, y = r.randrange(4, W - 16), r.randrange(2, H - 2)
		if maske[y, x]:
			continue
		uz = r.randint(5, 12)
		for dx in range(uz):
			if x + dx < W and not maske[y, x + dx]:
				t.px(x + dx, y, SU_IZ if dx % 3 != 0 else CAMUR[4])

	# Yosun kumeleri
	for _ in range(44):
		cx, cy = r.randrange(6, W - 6), r.randrange(6, H - 6)
		if maske[cy, cx]:
			continue
		for _ in range(r.randint(9, 18)):
			px = int(cx + r.gauss(0, 3.4))
			py = int(cy + r.gauss(0, 2.6))
			if 0 <= px < W and 0 <= py < H and not maske[py, px]:
				t.dik(px, py, r.choice([1, 2]), 1, r.choice(YOSUN))

	# Dagilmis cakil taslari
	for _ in range(190):
		x, y = r.randrange(2, W - 3), r.randrange(2, H - 3)
		if maske[y, x]:
			continue
		t.px(x, y, r.choice(CAKIL))
		if r.random() < 0.35:
			t.px(x + 1, y, CAKIL[0])

	# Batmis ahsap parcalari (ikili/tekli kirik kalaslar, dusuk karsitlik)
	_batik_tahta(t, maske, 102, 42, 16, 3, 0.22)
	_batik_tahta(t, maske, 114, 48, 12, 2, -0.35, False)
	_batik_tahta(t, maske, 200, 48, 15, 3, -0.28)
	_batik_tahta(t, maske, 94, 178, 17, 3, -0.18)
	_batik_tahta(t, maske, 198, 184, 14, 3, 0.28)
	_batik_tahta(t, maske, 212, 178, 10, 2, 0.10, False)
	_batik_tahta(t, maske, 34, 118, 14, 3, 0.16)
	_batik_tahta(t, maske, 270, 116, 15, 3, -0.38)
	_batik_tahta(t, maske, 152, 188, 16, 3, 0.08)

	# Bes yuksek kesme tas ada
	for sx, sy, gw, gh in ADALAR:
		_ada_ciz(t, r, sx, sy, gw, gh)

	A.kaydet('zemin_tufan', t)


if __name__ == '__main__':
	boss_uret()
	zemin_uret()

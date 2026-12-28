#!/usr/bin/env python3
"""Yokluk boss'u (432x72, 6 kare) ve arenasi (320x240) -> assets/sprites/
Kullanim: python3 tools/ek_yokluk_uret.py"""
import math, os, random, sys
import numpy as np

_BU = os.path.dirname(os.path.abspath(__file__))
if _BU not in sys.path:
    sys.path.insert(0, _BU)

import sprite_uret as S
import arena_uret as A
from sprite_uret import Tuval, ramp, h, CIZGI

# Renk rampalari (koyudan aciga, 4-5 basamak)
OYUK    = (4, 3, 8, 255)
BOSLUK  = ramp('0b0a18', '13122a', '1f1d40', '2f2c59', '464278')
DUMAN   = ramp('121020', '1e1b34', '2f2a4c', '48416c', '635a8a')
PARILTI = ramp('685a99', '9688c7', 'c7bce6', 'f2eefb')
HALE    = ramp('6d657d', 'a097ad', 'cfc8d8', 'f0ebf2')

# Devrilmis boss parcalari (soluk, yutulmus ama secilebilir tonlar)
BOYNUZ_R = ramp('3a3034', '604f4a', '8c7664', 'bea68a')
KANAT_R  = ramp('261f38', '3e3357', '5b4a7a', '8772a3')
KANAT_UC = h('914458')
TAS_EL_R = ramp('323042', '504c66', '75708f', 'a49ebd')
YILDIZ   = [h('a89fd4'), h('d6d1f0'), h('90a4cc'), h('f0ebf2'), h('cdc0a6')]

# Zemin paleti (en koyu ton ~24,22,34; tam siyah yok)
ZEMIN_P  = ramp('181622', '1e1c2a', '242131', '2a2739', '312d42')
IZ_KOYU  = (24, 22, 34, 255)
IZ_SOLUK = (56, 51, 76, 255)
IZ_ORTA  = (45, 40, 62, 255)
IZ_MOR   = (62, 53, 88, 255)
IZ_SICAK = (50, 41, 54, 255)
IZ_YESIL = (38, 44, 52, 255)
IZ_BRONZ = (58, 49, 62, 255)

def _gurultu_72(seed, olcek):
    r = random.Random(seed)
    gw, gh = 72 // olcek + 2, 72 // olcek + 2
    g = np.array([[r.random() for _ in range(gw)] for _ in range(gh)])
    y, x = np.mgrid[0:72, 0:72] / olcek
    i, j = y.astype(int), x.astype(int)
    fy, fx = y - i, x - j
    fy, fx = fy * fy * (3 - 2 * fy), fx * fx * (3 - 2 * fx)
    return (g[i, j] * (1 - fx) + g[i, j + 1] * fx) * (1 - fy) + (
        g[i + 1, j] * (1 - fx) + g[i + 1, j + 1] * fx
    ) * fy

def _yokluk_govde_maskesi(i, cx, cy, en, boy, faz):
    """Bicimsiz, ustu yuksek omuzlu, alti duman gibi dagilan titrek govde maskesi."""
    y, x = np.mgrid[0:72, 0:72].astype(float)
    dx = x - cx
    dy = y - cy
    aci = np.arctan2(dy, dx)

    # Kare 0-3 tutarli ana gurultu + hafif kayan dalga (ayni karakter hissi)
    n_ana = _gurultu_72(101, 9) - 0.5
    n_det = _gurultu_72(307 + (i if i >= 4 else 0) * 13, 4) - 0.5
    n_tit = _gurultu_72(521 + i * 7, 4) - 0.5

    # Omuz ve bas civari belirgin, asagiya dogru duman etegi hafifce aciliyor
    t_alt = np.clip((y - cy) / max(1.0, (68.0 - cy)), 0.0, 1.3)
    t_ust = np.clip((cy - y) / max(1.0, cy - 8.0), 0.0, 1.3)

    if i == 4:      # ice cokmus, daralmis, sikismis
        yay = 0.82 + 0.14 * (t_alt ** 1.4)
        ust_dar = 1.0 - 0.24 * (t_ust ** 1.3)
    elif i == 5:    # patlar gibi genislemis, uclari uzamis
        yay = 0.96 + 0.42 * (t_alt ** 1.45)
        ust_dar = 1.0 - 0.16 * (t_ust ** 1.5)
    else:           # 0-3 hafif salinim, etek asagiya duman gibi acilir
        kayma = math.sin(faz) * 2.0 * (t_alt ** 1.5)
        dx = dx - kayma
        yay = 0.92 + 0.42 * (t_alt ** 1.35)
        ust_dar = 1.0 - 0.26 * (t_ust ** 1.35)

    ex = dx / (en * yay * ust_dar)
    ey = dy / boy
    r = np.hypot(ex, ey)

    dalga = (
        0.09 * np.sin(aci * 3.0 + 0.5 + (0.28 * math.sin(faz) if i < 4 else 0.0))
        + 0.07 * np.sin(aci * 5.0 - 0.8 - (0.35 * math.sin(faz) if i < 4 else 0.0))
        + 0.04 * np.sin(aci * 9.0 + faz * 0.9)
        + 0.14 * n_ana
        + 0.08 * n_det
        + 0.05 * n_tit
    )

    if i == 5:
        # Disari firlayan keskin duman/karanlik dikenleri (cercevede kalsin)
        diken = (
            np.maximum(0.0, np.cos(aci * 5.0 - 0.35)) ** 4 * 0.28
            + np.maximum(0.0, np.cos(aci * 7.0 + 1.15)) ** 5 * 0.22
        )
        dalga = dalga * 0.72 - diken
    elif i == 4:
        dalga = dalga * 0.58

    m = (r + dalga) <= 1.0
    m &= (y >= 8) & (y <= 68) & (x >= 4) & (x <= 67)

    # Alt kismi puruzsuzce 68. satira duman dili gibi dagit (kesintisiz etek)
    duman_bolge = y >= 52
    t_d = np.clip((y - 52.0) / 16.0, 0.0, 1.0)
    # 7 asimetrik duman dili yere dogru eriyerek dagilir
    diller = 0.5 + 0.5 * np.sin(dx * 0.36 + faz * 0.5 + n_ana * 4.2)
    if i == 4:
        diller = 0.5 + 0.5 * np.cos(dx * 0.44 + n_ana * 2.5)
    elif i == 5:
        diller = 0.5 + 0.5 * np.sin(dx * 0.28 + n_ana * 5.0)
    esik = (t_d ** 1.45) * 0.95
    m &= ~(duman_bolge & ((diller * 0.68 + (n_det + 0.5) * 0.44) < esik))

    return m

def _boy_parca_boynuz(t, bx, by, egim=0.0):
    """Devrilmis bosslardan: kivrik koc/boga boynuzu (sol ust)."""
    pts = []
    for k in range(15):
        f = k / 14.0
        a = 1.95 + f * 1.9 + egim
        x = bx - f * 7.8 - math.sin(f * 2.2) * 3.8 + math.cos(a) * 1.2
        y = by - f * 10.5 - math.sin(f * 1.4) * 2.8
        rad = max(0.8, 2.7 * (1.0 - f * 0.66))
        pts.append((x, y, rad, f))
    for x, y, rad, f in pts:
        # Bogumlu boynuz dokusu
        c_i = min(3, int(f * 3.2))
        if int(f * 10) % 3 == 0 and c_i > 0:
            c_i -= 1
        pal = [BOYNUZ_R[max(0, c_i - 1)], BOYNUZ_R[c_i], BOYNUZ_R[min(3, c_i + 1)], BOYNUZ_R[3 if f > 0.7 else min(3, c_i + 1)]]
        t.elips(x, y, rad, rad, pal)

def _boy_parca_kanat(t, bx, by, ac=0.0):
    """Devrilmis bosslardan: yirtik dusmus melek kanat ucu (sag ust)."""
    tuyler = [
        (0, -1, 12, -10 + ac),
        (1, 2, 14, -4 + ac),
        (1, 5, 12, 2 + ac),
        (0, 8, 9, 6 + ac),
    ]
    for j, (ox, oy, ux, uy) in enumerate(tuyler):
        x1, y1 = bx + ox, by + oy
        x2, y2 = bx + ux, by + uy
        t.cizgi(x1, y1, x2, y2, KANAT_R[1 + (j % 2)], 3 if j < 2 else 2)
        t.cizgi(x1, y1 - 1, x2, y2 - 1, KANAT_R[min(3, 2 + (j % 2))], 1)
        # Uclarda soluk kizil tuy izi
        t.px(x2, y2, KANAT_UC if j < 2 else KANAT_R[3])
        if j < 2:
            t.px(x2 - 1, y2, KANAT_R[3])
    t.cizgi(bx, by, bx + 7, by - 6 + ac * 0.7, KANAT_R[3], 1)

def _boy_parca_tas_el(t, bx, by, uzan=0.0):
    """Devrilmis bosslardan: govdeden cikan catlak, asagi uzanan tas el (sol yan/alt)."""
    ex = bx - uzan
    t.cizgi(bx + 7, by - 1, ex + 1, by, TAS_EL_R[1], 5)
    t.cizgi(bx + 7, by - 2, ex + 1, by - 1, TAS_EL_R[2], 2)
    t.elips(ex - 1.5, by + 0.5, 4.0, 3.6, TAS_EL_R)
    # 4 kose/catlak asagi egik pence parmak (eldiven gibi gorunmesin)
    parmaklar = [(-3.0, -2.5, -7.2, -2.0), (-3.8, -0.2, -8.5, 1.2), (-3.2, 2.0, -7.4, 4.6), (-1.4, 3.0, -4.5, 6.2)]
    for k, (sx, sy, fx, fy) in enumerate(parmaklar):
        t.cizgi(ex + sx * 0.6, by + sy * 0.6, ex + fx, by + fy, TAS_EL_R[2 if k < 2 else 1], 2)
        t.px(ex + fx, by + fy, TAS_EL_R[3] if k < 2 else TAS_EL_R[2])
    # Tas eklem / catlak vurgusu
    t.px(ex - 2, by - 1, TAS_EL_R[3])
    t.px(ex - 1, by, TAS_EL_R[0])
    t.px(ex, by + 1, TAS_EL_R[0])
    t.px(ex + 1, by + 2, TAS_EL_R[0])

def _yokluk_hale(t, cx, cy, rad, i):
    """Ortada kirik beyaz yarim hale (cember)."""
    n = int(rad * 14)
    for k in range(n):
        a = k / n * math.tau
        # Yarim hale: sag-altta genis aciklik, sol-ustte kucuk kirik
        if 0.18 < a < 1.32:
            continue
        if i != 4 and 4.15 < a < 4.55:
            continue
        if i == 5 and (1.95 < a < 2.52 or 5.05 < a < 5.65):
            continue
        tit = 1.4 * math.sin(a * 5.0 + 0.6) if i == 5 else 0.0
        rr = rad + tit
        x = cx + math.cos(a) * rr
        y = cy + math.sin(a) * rr * 0.90
        isik = -0.58 * math.cos(a) - 0.80 * math.sin(a)
        if i in (4, 5):
            c = HALE[3 if isik > -0.15 else 2]
        else:
            c = HALE[3 if isik > 0.30 else (2 if isik > -0.20 else (1 if isik > -0.60 else 0))]
        t.px(x, y, c)
        # Sol-ust yayi 2px kalinlastir ki kucuk boyutta cok net okunsun
        if isik > 0.05 or i == 4:
            t.px(x + math.cos(a) * 0.85, y + math.sin(a) * 0.85, HALE[3 if (i == 4 and isik > 0.1) else 2])
    # Kirik uclardan dokulen parcalar
    if i == 5:
        for a, d in ((0.12, 3.5), (1.42, 4.5), (2.25, 4.0), (5.35, 4.2)):
            t.px(cx + math.cos(a) * (rad + d), cy + math.sin(a) * (rad + d) * 0.90, HALE[3])
            t.px(cx + math.cos(a) * (rad + d + 1.8), cy + math.sin(a) * (rad + d + 1.8) * 0.90, PARILTI[2])
    elif i < 4:
        for a, d in ((0.10, 2.0), (1.40, 2.4)):
            t.px(cx + math.cos(a) * (rad + d), cy + math.sin(a) * (rad + d) * 0.90, HALE[2])

def _yokluk_kenar(t, m, i):
    """Koyu CIZGI dis cizgi + ince soluk mor-beyaz parilti kenar."""
    d = m
    n1 = np.zeros_like(d)
    n1[1:] |= d[:-1]; n1[:-1] |= d[1:]; n1[:, 1:] |= d[:, :-1]; n1[:, :-1] |= d[:, 1:]
    cizgi_m = n1 & ~d

    n2 = np.zeros_like(d)
    n2[1:] |= cizgi_m[:-1]; n2[:-1] |= cizgi_m[1:]; n2[:, 1:] |= cizgi_m[:, :-1]; n2[:, :-1] |= cizgi_m[:, 1:]
    dis_m = n2 & ~d & ~cizgi_m

    r = random.Random(700 + i * 31)
    ys, xs = np.where(cizgi_m)
    for y, x in zip(ys, xs):
        if y > 69:
            continue
        # Alt duman ucunda sert siyah dis cizgi olmasin, yumusak erisin
        if y >= 63:
            if r.random() < 0.55:
                continue
            t.a[y, x] = (DUMAN[1][0], DUMAN[1][1], DUMAN[1][2], 140)
            continue
        t.a[y, x] = CIZGI

    # Kenar pariltisi: karanlik zeminde siluetin net okunmasi icin
    ys, xs = np.where(dis_m)
    for y, x in zip(ys, xs):
        if y > 68 or y < 2:
            continue
        isik = (36.0 - x) * 0.022 + (36.0 - y) * 0.028
        if i == 4:
            isik += 0.32
        elif i == 5:
            isik += 0.42
        p = r.random()
        if y > 61 and p > 0.30:
            continue
        if p > 0.88 and i not in (4, 5):
            continue
        if isik > 0.50:
            c = PARILTI[3]
        elif isik > 0.16:
            c = PARILTI[2]
        elif isik > -0.20:
            c = PARILTI[1]
        else:
            c = PARILTI[0]
        alpha = 240 if (i in (4, 5) or isik > 0.2) else 200
        t.a[y, x] = (c[0], c[1], c[2], alpha)

    if i == 5:
        n3 = np.zeros_like(d)
        n3[1:] |= dis_m[:-1]; n3[:-1] |= dis_m[1:]; n3[:, 1:] |= dis_m[:, :-1]; n3[:, :-1] |= dis_m[:, 1:]
        ys, xs = np.where(n3 & ~d & ~cizgi_m & ~dis_m)
        for y, x in zip(ys, xs):
            if 1 <= y <= 69 and r.random() < 0.20:
                t.a[y, x] = (PARILTI[2][0], PARILTI[2][1], PARILTI[2][2], 125)

def _yokluk_kare(i):
    t = Tuval(72, 72)
    sal = [0, 1, 2, 1, 0, 0][i]
    faz = [0.0, math.pi * 0.5, math.pi, math.pi * 1.5, 0.2, 1.0][i]
    cx = 36.0
    cy = 37.5 + sal * 0.65 + (2.0 if i == 4 else (-1.5 if i == 5 else 0.0))

    if i == 4:      # ice cokmus, daralmis
        en, boy = 16.5, 23.0
        oyuk_rx, oyuk_ry = 4.0, 5.4
        hale_r = 8.4
    elif i == 5:    # patlar gibi genislemis, uclari uzamis
        en, boy = 21.5, 26.0
        oyuk_rx, oyuk_ry = 8.2, 9.8
        hale_r = 16.5
    else:           # 0-3 tutarli hafif salinim
        en = 18.8 + [0.0, 0.4, 0.0, -0.4][i]
        boy = 25.5 + [0.0, -0.4, 0.5, 0.0][i]
        oyuk_rx, oyuk_ry = 5.8, 7.2
        hale_r = 12.2 + [0.0, 0.2, 0.5, 0.2][i]

    # Devrilmis boss parcalari (once alt katmana: govdeden cikan boynuz, kanat ucu, tas el)
    p_kat = Tuval(72, 72)
    if i == 4:
        _boy_parca_boynuz(p_kat, cx - 8, cy - 11, egim=-0.10)
        _boy_parca_kanat(p_kat, cx + 9, cy - 9, ac=2.5)
        _boy_parca_tas_el(p_kat, cx - 14, cy + 5, uzan=0.0)
    elif i == 5:
        _boy_parca_boynuz(p_kat, cx - 13, cy - 13, egim=0.14)
        _boy_parca_kanat(p_kat, cx + 14, cy - 12, ac=-4.5)
        _boy_parca_tas_el(p_kat, cx - 21, cy + 7, uzan=2.5)
    else:
        b = [0.0, -0.6, 0.2, 0.7][i]
        _boy_parca_boynuz(p_kat, cx - 10, cy - 12 + b, egim=0.03 * math.sin(faz))
        _boy_parca_kanat(p_kat, cx + 11, cy - 10 - b * 0.5, ac=b * 1.5)
        _boy_parca_tas_el(p_kat, cx - 17, cy + 7 + b * 0.4, uzan=0.7 * math.sin(faz))
    p_kat.cizgile(CIZGI)
    t.a[:] = p_kat.a[:]

    # Ana govde maskesi
    m = _yokluk_govde_maskesi(i, cx, cy, en, boy, faz)

    # 5 tonlu derin lacivert golgelendirme + alt duman gecisi
    n1 = _gurultu_72(503 + (i if i >= 4 else 0) * 5, 10)
    n2 = _gurultu_72(809 + i * 3, 4)
    yy, xx = np.mgrid[0:72, 0:72].astype(float)
    dx = (xx - cx) / max(1.0, en)
    dy = (yy - cy) / max(1.0, boy)
    dist = np.hypot(dx, dy)
    isik = np.clip(-0.58 * dx - 0.62 * dy, -1.0, 1.0)
    deger = 0.40 + isik * 0.30 + (n1 - 0.5) * 0.38 + (n2 - 0.5) * 0.18 - np.clip(dist - 0.52, 0.0, 1.0) * 0.26

    ys, xs = np.where(m)
    for y, x in zip(ys, xs):
        d = deger[y, x]
        if y >= 54:
            t_d = min(1.0, (y - 54.0) / 14.0)
            # Duman uclara dogru hafif acilir ve seyrelir
            idx = int(np.clip(d * 3.8 + t_d * 0.85, 0, 4))
            c = DUMAN[idx]
            alpha = 255 if y < 65 else (215 if y < 67 else 175)
            t.a[y, x] = (c[0], c[1], c[2], alpha)
        else:
            idx = int(np.clip(d * 4.8, 0, 4))
            t.a[y, x] = BOSLUK[idx]

    # Govde ici ince isik vurgusu (sol-ust ve kivrımlarda 3B his)
    ic_kenar = np.zeros_like(m)
    ic_kenar[1:] |= ~m[:-1]; ic_kenar[:-1] |= ~m[1:]; ic_kenar[:, 1:] |= ~m[:, :-1]; ic_kenar[:, :-1] |= ~m[:, 1:]
    ys, xs = np.where(m & ic_kenar)
    for y, x in zip(ys, xs):
        if y < 56:
            if x < cx + 5 and y < cy + 6:
                t.a[y, x] = BOSLUK[4] if (x + y) % 2 == 0 else BOSLUK[3]
            elif y < cy + 12:
                t.a[y, x] = BOSLUK[3] if (x + y) % 3 == 0 else BOSLUK[2]

    # Alt etekten yere dagilan yumusak duman benekleri (ayak gibi degil, sis gibi)
    r_d = random.Random(210 + i)
    sis_en = 16 if i == 4 else (28 if i == 5 else 23)
    for _ in range(30 if i != 5 else 46):
        ox = cx + r_d.uniform(-sis_en, sis_en)
        oy = r_d.uniform(62, 68)
        px, py = int(round(ox)), int(round(oy))
        if not (3 <= px <= 68 and 60 <= py <= 68):
            continue
        uz = abs(ox - cx) / max(1.0, sis_en)
        c_s = DUMAN[2 if uz < 0.5 else 3]
        gen = 2 if (uz < 0.65 and r_d.random() < 0.55) else 1
        for k in range(gen):
            if 3 <= px + k <= 68 and t.a[py, px + k, 3] == 0:
                t.a[py, px + k] = (c_s[0], c_s[1], c_s[2], int(155 - uz * 85))

    # Dis cizgi + soluk mor-beyaz parilti (parcalar + govde birlikte sarilir)
    birlesik = t.a[:, :, 3] > 165
    _yokluk_kenar(t, birlesik, i)

    # Yuzun olmasi gereken yerde bos, daha da kara bir oyuk
    oy_cy = cy - 9.5
    oy_n = _gurultu_72(911, 4) - 0.5
    for y in range(max(0, int(oy_cy - oyuk_ry - 3)), min(72, int(oy_cy + oyuk_ry + 4))):
        for x in range(max(0, int(cx - oyuk_rx - 3)), min(72, int(cx + oyuk_rx + 4))):
            d = math.hypot((x - cx) / oyuk_rx, (y - oy_cy) / oyuk_ry) + oy_n[y, x] * 0.20
            if d <= 0.88:
                t.a[y, x] = OYUK
            elif d <= 1.08:
                t.a[y, x] = BOSLUK[0]
            elif d <= 1.24 and (x + y) % 2 == 0:
                t.a[y, x] = PARILTI[2] if i == 5 else (PARILTI[1] if i == 4 else BOSLUK[4])

    # Icinde uzak yildiz gibi solgun noktalar
    yildizlar = [
        (-8, -14, 0), (8, -13, 1), (-11, -3, 2), (11, -2, 3),
        (-6, 7, 1), (8, 8, 4), (-2, 13, 0), (12, 12, 2),
        (-13, 12, 3), (3, -18, 1), (-9, 17, 2), (6, 19, 0),
        (1, 3, 1), (-4, -2, 3),
    ]
    for k, (ox, oy, ci) in enumerate(yildizlar):
        ol = 0.72 if i == 4 else (1.22 if i == 5 else 1.0)
        sx = int(round(cx + ox * ol))
        sy = int(round(cy + oy * ol + math.sin(faz + k) * 0.5))
        if not (0 <= sx < 72 and 0 <= sy < 72):
            continue
        if math.hypot((sx - cx) / (oyuk_rx * 1.18), (sy - oy_cy) / (oyuk_ry * 1.18)) < 1.0:
            continue
        if not m[sy, sx]:
            continue
        c = YILDIZ[(ci + (1 if i in (2, 5) else 0)) % len(YILDIZ)]
        t.px(sx, sy, c)
        if ((k + i) % 5 == 0 or i == 5) and k % 3 == 0:
            for ddx, ddy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                if 0 <= sx + ddx < 72 and 0 <= sy + ddy < 72 and m[sy + ddy, sx + ddx]:
                    t.px(sx + ddx, sy + ddy, PARILTI[0])

    # Kirik beyaz yarim hale
    _yokluk_hale(t, cx, oy_cy, hale_r, i)

    # Havada suzulen cok az toz parcacigi (sinirlarda kalsin)
    r_t = random.Random(420 + i)
    toz_n = 5 if i < 4 else (3 if i == 4 else 12)
    for _ in range(toz_n):
        a = r_t.random() * math.tau
        d = r_t.uniform(hale_r + 3.5, 27 if i == 5 else 23)
        tx = int(round(cx + math.cos(a) * d))
        ty = int(round(cy + math.sin(a) * d * 0.90))
        if 2 <= tx < 70 and 3 <= ty < 67 and t.a[ty, tx, 3] == 0:
            t.a[ty, tx] = (PARILTI[2][0], PARILTI[2][1], PARILTI[2][2], 190 if i == 5 else 135)

    return t

def yokluk_boss():
    kareler = [_yokluk_kare(i) for i in range(6)]
    os.makedirs(S.CIKIS, exist_ok=True)
    S.serit('boss_yokluk', kareler)

def yokluk_zemin():
    r = random.Random(909)
    W, H = A.W, A.H
    cx, cy = 160, 120
    d = A.uzak(cx, cy, 1.15)
    t = A.toprak(r, ZEMIN_P, np.clip(0.16 - d / 560.0, -0.14, 0.14))

    def yumusak_px(x, y, c, k=0.45):
        ix, iy = int(round(x)), int(round(y))
        if 0 <= ix < W and 0 <= iy < H:
            eski = t.a[iy, ix, :3].astype(float)
            yeni = np.array(c[:3], float)
            t.a[iy, ix, :3] = np.clip(eski * (1.0 - k) + yeni * k, 0, 255).astype(np.uint8)
            t.a[iy, ix, 3] = 255

    def yumusak_cizgi(x1, y1, x2, y2, c, k=0.42):
        n = int(max(abs(x2 - x1), abs(y2 - y1), 1) * 2)
        for q in range(n + 1):
            yumusak_px(x1 + (x2 - x1) * q / n, y1 + (y2 - y1) * q / n, c, k)

    def yumusak_yay(mx, my, rad, a0, a1, c, k=0.42, bos=0):
        n = max(12, int(rad * abs(a1 - a0) * 2.2))
        for q in range(n + 1):
            if bos and (q // bos) % 2:
                continue
            a = a0 + (a1 - a0) * q / n
            yumusak_px(mx + math.cos(a) * rad, my + math.sin(a) * rad, c, k)

    # 1) Fisilti: kuzeyden dallanarak iceri uzanan silik kok izleri
    for x0, a_bas, uz in ((132, 1.25, 58), (156, 1.48, 72), (178, 1.72, 66), (202, 2.02, 52)):
        rx, ry = x0, -2.0
        a = a_bas
        for s in range(uz):
            yumusak_px(rx, ry + 1, IZ_KOYU, 0.58)
            yumusak_px(rx, ry, IZ_YESIL, 0.50)
            if s % 3 == 0:
                yumusak_px(rx - 1, ry, IZ_SOLUK, 0.22)
            if s == uz // 2:
                ba = a + r.choice([-0.55, 0.55])
                bx, by = rx, ry
                for _ in range(18):
                    yumusak_px(bx, by + 1, IZ_KOYU, 0.42)
                    yumusak_px(bx, by, IZ_YESIL, 0.36)
                    ba += r.uniform(-0.18, 0.18)
                    bx += math.cos(ba) * 0.85
                    by += math.sin(ba) * 0.85
            a += r.uniform(-0.14, 0.14)
            rx += math.cos(a) * 0.9
            ry += math.sin(a) * 0.85

    # 2) Kayin: kenarlarda parca parca silik saban izleri (tugla gibi duz olmasin)
    for j in range(22, H - 18, 16):
        faz_x = r.uniform(0, 6.28)
        for x in range(10, W - 10):
            if math.hypot(x - cx, (j - cy) * 1.15) < 82:
                continue
            if x > 98 and x < 222 and (j < 62 or j > 178):
                continue
            if math.sin(x * 0.045 + faz_x) > 0.65:
                continue
            yy = j + math.sin(x * 0.032 + j) * 1.6
            yumusak_px(x, yy, IZ_KOYU, 0.38)
            yumusak_px(x, yy + 1, IZ_SICAK, 0.28)

    # 3) Canavar: kosede silik pence izleri
    for px, py in ((54, 178), (256, 60)):
        for k in range(4):
            yumusak_cizgi(px + k * 5, py, px + k * 5 - 8, py + 18 - k * 1.5, IZ_KOYU, 0.50)
            yumusak_cizgi(px + k * 5 + 1, py, px + k * 5 - 7, py + 18 - k * 1.5, IZ_SOLUK, 0.22)

    # 4) Nephilim: silik tas halka disleri (orta cevresinde kirik)
    for q in range(20):
        a = q / 20.0 * math.tau
        if 0.3 < a < 1.35 or 3.5 < a < 4.5:
            continue
        yumusak_cizgi(
            cx + math.cos(a) * 100, cy + math.sin(a) * 86,
            cx + math.cos(a) * 112, cy + math.sin(a) * 96,
            IZ_SICAK, 0.30,
        )

    # 5) Kule: iki silik dikey oluk + kopru kaburga izi
    for x0 in (76, 244):
        for y in range(6, H - 6):
            off = math.sin(y * 0.06 + x0) * 1.5
            if abs(y - cy) > 58:
                yumusak_px(x0 + off - 6, y, IZ_KOYU, 0.42)
                yumusak_px(x0 + off + 6, y, IZ_ORTA, 0.28)
            if 96 <= y <= 144 and y % 5 == 0:
                yumusak_cizgi(x0 - 8, y, x0 + 8, y, IZ_SICAK, 0.26)

    # 6) Baal: asimetrik, yipranmis silik izgara kalintilari (4 simetrik pencere gibi durmasin)
    for bx, by, n_bar, boy_bar in ((38, 174, 4, 22), (248, 36, 4, 20), (26, 46, 3, 16)):
        for gx in range(n_bar):
            ox = bx + gx * 7
            yumusak_cizgi(ox, by, ox, by + boy_bar, IZ_KOYU, 0.46)
            yumusak_cizgi(ox + 1, by + 1, ox + 1, by + boy_bar - 2, IZ_BRONZ, 0.24)
        yumusak_cizgi(bx - 1, by, bx + (n_bar - 1) * 7 + 2, by, IZ_BRONZ, 0.25)
        yumusak_cizgi(bx + 1, by + boy_bar, bx + (n_bar - 1) * 7, by + boy_bar, IZ_KOYU, 0.36)

    # 7) Lucifer: altta soluk hali seridi + kirik sabah yildizi isinlari
    for y in range(184, H - 6):
        yumusak_px(138, y, IZ_BRONZ, 0.28)
        yumusak_px(182, y, IZ_BRONZ, 0.28)
        if y % 6 == 0:
            yumusak_px(140, y, IZ_SICAK, 0.20)
            yumusak_px(180, y, IZ_SICAK, 0.20)
    for k in range(8):
        a = k / 8.0 * math.tau - math.pi / 2.0
        uz = 32 if k % 2 == 0 else 18
        yumusak_cizgi(cx + math.cos(a) * 10, cy + math.sin(a) * 10, cx + math.cos(a) * uz, cy + math.sin(a) * uz, IZ_MOR, 0.24)

    # 8) Azazel: silik buyu cemberi parcalari + yedi koseli kirik yildiz
    yumusak_yay(cx, cy, 94, -0.3, 1.1, IZ_MOR, 0.36)
    yumusak_yay(cx, cy, 94, 1.9, 3.2, IZ_MOR, 0.34, bos=6)
    yumusak_yay(cx, cy, 94, 3.9, 5.2, IZ_MOR, 0.32)
    yumusak_yay(cx, cy, 80, 0.5, 1.7, IZ_ORTA, 0.28)
    yumusak_yay(cx, cy, 80, 2.8, 4.4, IZ_ORTA, 0.28)
    for k in range(7):
        if k in (1, 4):
            continue
        a1 = k / 7.0 * math.tau - math.pi / 2.0
        a2 = (k + 3) / 7.0 * math.tau - math.pi / 2.0
        xm1 = cx + math.cos(a1) * 78; ym1 = cy + math.sin(a1) * 78
        xm2 = cx + math.cos(a2) * 78; ym2 = cy + math.sin(a2) * 78
        yumusak_cizgi(xm1, ym1, xm1 + (xm2 - xm1) * 0.32, ym1 + (ym2 - ym1) * 0.32, IZ_MOR, 0.24)
        yumusak_cizgi(xm2, ym2, xm2 + (xm1 - xm2) * 0.22, ym2 + (ym1 - ym2) * 0.22, IZ_MOR, 0.20)

    # Ortaya dogru soluk catlak halkalar (sol-ust isikla hafif derinlik)
    for rad, kal in ((28, 1), (48, 1), (68, 2), (96, 1)):
        n = int(rad * 7)
        for q in range(n):
            a = q / n * math.tau
            if (q * 11 // n) % 4 == 0:
                continue
            tit = math.sin(a * 9.0 + rad) * 1.1
            rx = cx + math.cos(a) * (rad + tit)
            ry = cy + math.sin(a) * (rad + tit) * 0.9
            ust_sol = -0.5 * math.cos(a) - 0.7 * math.sin(a)
            yumusak_px(rx, ry, IZ_KOYU, 0.62)
            yumusak_px(rx, ry + 1, IZ_SOLUK, 0.34 + max(0.0, ust_sol) * 0.20)
            if kal == 2:
                yumusak_px(rx + math.cos(a), ry + math.sin(a), IZ_KOYU, 0.42)

    # Merkeze dogru inen cok ince catlaklar
    for a_deg in (22, 68, 118, 162, 214, 260, 305, 344):
        a = math.radians(a_deg)
        x = cx + math.cos(a) * r.uniform(74, 102)
        y = cy + math.sin(a) * r.uniform(66, 88)
        for _ in range(r.randint(24, 42)):
            yumusak_px(x, y, IZ_KOYU, 0.58)
            yumusak_px(x, y + 1, IZ_SOLUK, 0.30)
            a_yon = math.atan2(cy - y, cx - x) + r.uniform(-0.55, 0.55)
            x += math.cos(a_yon)
            y += math.sin(a_yon)

    # Uzak toz/yildiz benekleri
    for _ in range(90):
        px, py = r.randrange(W), r.randrange(H)
        yumusak_px(px, py, IZ_SOLUK, r.uniform(0.22, 0.42))

    # En koyu tonun ~24,22,34 civarinda kalmasi
    t.a[:, :, 0] = np.maximum(t.a[:, :, 0], 22)
    t.a[:, :, 1] = np.maximum(t.a[:, :, 1], 20)
    t.a[:, :, 2] = np.maximum(t.a[:, :, 2], 32)
    t.a[:, :, 3] = 255

    os.makedirs(A.CIKIS, exist_ok=True)
    A.kaydet('zemin_yokluk', t)

if __name__ == '__main__':
    yokluk_boss()
    yokluk_zemin()

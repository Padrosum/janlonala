#!/usr/bin/env python3
"""Semyaza boss seridi (432x72) ve arena zemini (320x240) uretir."""
import math
import os
import random
import sys

import numpy as np
from PIL import Image

BU_DIZIN = os.path.dirname(os.path.abspath(__file__))
if BU_DIZIN not in sys.path:
    sys.path.insert(0, BU_DIZIN)

import sprite_uret as S
import arena_uret as A
from sprite_uret import Tuval, ramp, h, CIZGI

# Renk rampalari: koyudan aciga (4-5 basamak)
ZIRH = ramp('222c3d', '384961', '5b738f', '8ea8c4', 'cfe0ef')
PELERIN = ramp('171c29', '252f42', '38465e', '4f617d', '6e82a1')
KANAT = ramp('3a4152', '626c80', '949fb3', 'c6cfd9', 'f0f4f9')
ZINCIR = ramp('2b1b14', '593622', '915e32', 'c78f4a', 'f2cb7e')
TEN = ramp('7a7d8a', 'a4a9b8', 'ccd1de', 'ebeff5')
SAC = ramp('0d1018', '1b2232', '2d3850', '495978')
GOZ = ramp('2c6294', '58a2d9', '96d6fa', 'eefbff')


def _isik_elips(t, cx, cy, rx, ry, r, isik=(-.55, -.75)):
    """Cok basamakli rampa destekleyen elips."""
    n = len(r)
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            dx, dy = (x - cx) / max(rx, .5), (y - cy) / max(ry, .5)
            if dx * dx + dy * dy <= 1.0:
                k = (dx * isik[0] + dy * isik[1] + 1.0) * 0.5
                t.px(x, y, r[int(np.clip(k * n, 0, n - 1))])


def _isik_cokgen(t, pts, r, aci_y=.08):
    """Sol ustten isikli cok basamakli cokgen."""
    ys = [p[1] for p in pts]
    y0, y1 = int(min(ys)), int(max(ys))
    dy_top = max(1, y1 - y0)
    n = len(r)
    for y in range(y0, y1 + 1):
        xs = []
        for (ax, ay), (bx, by) in zip(pts, pts[1:] + pts[:1]):
            if (ay <= y + .5) != (by <= y + .5):
                xs.append(ax + (y + .5 - ay) * (bx - ax) / (by - ay))
        xs.sort()
        fy = (y - y0) / dy_top
        for a, b in zip(xs[::2], xs[1::2]):
            a, b = int(round(a)), int(round(b))
            gen = max(1, b - a)
            for x in range(a, b):
                fx = (x - a + .5) / gen
                k = (1.0 - fx) * 0.72 + (1.0 - fy) * 0.28 - aci_y * abs(fx - .3)
                t.px(x, y, r[int(np.clip(k * n, 0, n - 1))])


def _tuy(t, x1, y1, x2, y2, r, kalin=3, koyu_kaydir=0):
    """Katmanli tek tuy: alt golge, eksen, sol ust gumus parilti."""
    uz = max(abs(x2 - x1), abs(y2 - y1), 1)
    adim = int(uz * 2) + 1
    dx, dy = (x2 - x1) / uz, (y2 - y1) / uz
    nx, ny = -dy, dx
    for i in range(adim):
        u = i / max(1, adim - 1)
        x = x1 + (x2 - x1) * u
        y = y1 + (y2 - y1) * u
        yar = kalin * (1.0 - u * 0.40)
        for s in np.linspace(-yar * .5, yar * .5, max(2, int(yar * 2))):
            px, py = x + nx * s, y + ny * s
            ton = 4 - koyu_kaydir if (s < -yar * .16 and u < .78) else (
                3 - koyu_kaydir if u < .58 else (
                2 - koyu_kaydir if u < .84 else max(0, 1 - koyu_kaydir)))
            if s > yar * .18:
                ton = max(0, ton - 1)
            t.px(px, py, r[int(np.clip(ton, 0, len(r) - 1))])
        if .12 < u < .86:
            t.px(x, y, r[max(0, 1 - koyu_kaydir)])


def _kanat_sol(t, b, acik, kare):
    """Saglam, uzun gri-beyaz kanat (izleyici solu)."""
    sal = math.sin(kare * 1.5) * (0.6 if kare < 4 else 0.0)
    ox, oy = 27, 25 + b
    if acik > 0:  # Kare 4: aciliyor, yukari kalkik
        kemer = [(ox, oy), (19, 13 + b), (11, 14 + b), (7, 22 + b)]
        tuyler = [
            (21, 15 + b, 8, 17 + b, 4.2, 0),
            (20, 18 + b, 7, 25 + b, 4.2, 0),
            (20, 22 + b, 9, 32 + b, 4.0, 0),
            (21, 27 + b, 12, 39 + b, 3.8, 1),
            (22, 31 + b, 14, 46 + b, 3.6, 1),
            (24, 35 + b, 17, 52 + b, 3.4, 1),
            (26, 39 + b, 20, 56 + b, 3.2, 2),
        ]
    elif acik < 0:  # Kare 5: geriye/asagi savrulmus
        kemer = [(ox, oy + 2), (20, 18 + b), (12, 24 + b), (9, 33 + b)]
        tuyler = [
            (22, 20 + b, 9, 26 + b, 4.0, 0),
            (21, 24 + b, 8, 34 + b, 4.0, 0),
            (21, 28 + b, 10, 41 + b, 3.8, 1),
            (22, 33 + b, 13, 48 + b, 3.6, 1),
            (23, 37 + b, 16, 53 + b, 3.4, 1),
            (25, 41 + b, 19, 58 + b, 3.2, 2),
            (27, 45 + b, 23, 61 + b, 3.0, 2),
        ]
    else:  # Kare 0-3: katlanmis, heybetli ve agir
        kemer = [(ox, oy), (21, 17 + b), (15, 24 + b), (14, 35 + b)]
        tuyler = [
            (21, 19 + b, 13, 31 + b + sal, 4.2, 0),
            (20, 23 + b, 12, 39 + b + sal, 4.2, 0),
            (20, 28 + b, 13, 46 + b + sal, 4.0, 0),
            (21, 33 + b, 14, 52 + b + sal, 3.8, 1),
            (22, 38 + b, 17, 57 + b + sal, 3.6, 1),
            (24, 42 + b, 20, 61 + b + sal, 3.4, 1),
            (26, 46 + b, 24, 63 + b, 3.2, 2),
        ]
    arka_pts = [(ox, oy + 1), kemer[1], kemer[2], (tuyler[2][2] + 3, tuyler[2][3] - 2),
                (tuyler[-1][2], tuyler[-1][3] - 3), (30, 52 + b)]
    _isik_cokgen(t, arka_pts, KANAT[:4], aci_y=.15)
    for x1, y1, x2, y2, k, kd in reversed(tuyler):
        _tuy(t, x1, y1, x2, y2, KANAT, k, kd)
    for i in range(len(kemer) - 1):
        _tuy(t, kemer[i][0], kemer[i][1], kemer[i + 1][0], kemer[i + 1][1], KANAT, 4.2, 0)
    t.cizgi(kemer[0][0], kemer[0][1], kemer[1][0], kemer[1][1] - 1, KANAT[4], 1)


def _kanat_sag_yipranmis(t, b, acik, kare):
    """Yipranmis, kertikli ve belirgin bicimde eksik kanat (izleyici sagi)."""
    sal = math.sin(kare * 1.5 + 1.0) * (0.6 if kare < 4 else 0.0)
    ox, oy = 45, 25 + b
    if acik > 0:  # Kare 4: acilirken kopukluk iyice okunur
        kemer = [(ox, oy), (53, 14 + b), (60, 17 + b), (62, 24 + b)]
        tuyler = [
            (51, 16 + b, 62, 19 + b, 3.9, 1),
            (52, 20 + b, 60, 26 + b, 3.5, 1),
            (51, 25 + b, 55, 30 + b, 2.8, 2),  # kirik kisa tuy
            # belirgin eksik tuy boslugu
            (49, 34 + b, 58, 44 + b, 3.4, 2),
            (47, 39 + b, 53, 50 + b, 3.0, 2),
        ]
    elif acik < 0:  # Kare 5: geriye savrulmus
        kemer = [(ox, oy + 2), (52, 19 + b), (58, 27 + b), (60, 34 + b)]
        tuyler = [
            (50, 22 + b, 61, 28 + b, 3.8, 1),
            (51, 26 + b, 58, 35 + b, 3.3, 1),
            (50, 31 + b, 53, 37 + b, 2.8, 2),  # kirik tuy
            (48, 38 + b, 56, 48 + b, 3.3, 2),
            (46, 43 + b, 51, 55 + b, 3.0, 2),
        ]
    else:  # Kare 0-3: katli ama yirtik ve eksikli
        kemer = [(ox, oy), (51, 18 + b), (56, 25 + b), (57, 32 + b)]
        tuyler = [
            (51, 20 + b, 58, 30 + b + sal, 3.8, 1),
            (52, 25 + b, 57, 35 + b + sal, 3.4, 1),
            (50, 30 + b, 53, 37 + b + sal, 2.7, 2),  # kirik kisa tuy
            # kertik / bosluk
            (48, 40 + b, 54, 51 + b + sal, 3.3, 2),
            (46, 45 + b, 50, 56 + b, 2.9, 2),
        ]
    arka_pts = [(ox, oy + 1), kemer[1], (kemer[2][0] - 1, kemer[2][1]),
                (tuyler[2][2] - 2, tuyler[2][3] - 2),
                (tuyler[-1][2] - 2, tuyler[-1][3] - 5), (43, 48 + b)]
    _isik_cokgen(t, arka_pts, KANAT[:3], aci_y=.22)
    for x1, y1, x2, y2, k, kd in reversed(tuyler):
        _tuy(t, x1, y1, x2, y2, KANAT, k, kd)
    for i in range(len(kemer) - 1):
        _tuy(t, kemer[i][0], kemer[i][1], kemer[i + 1][0], kemer[i + 1][1], KANAT, 3.8, 1)
    # Koyu yara izi
    t.cizgi(kemer[1][0] + 2, kemer[1][1] + 5, kemer[2][0] - 1, kemer[2][1] + 2, ZIRH[0], 1)


def _halka(t, cx, cy, aci, genis=True):
    """Kalin, birbirinden net ayrilan bronz-demir zincir halkasi."""
    ca, sa = math.cos(aci), math.sin(aci)
    if genis:
        rx, ry = 3.1, 2.1
        # Ince koyu dis kontur (halkalar ust uste okunsun)
        for k in range(18):
            th = k * math.tau / 18
            lx, ly = math.cos(th) * (rx + .45), math.sin(th) * (ry + .45)
            t.px(cx + lx * ca - ly * sa, cy + lx * sa + ly * ca, ZINCIR[0])
        for k in range(18):
            th = k * math.tau / 18
            lx, ly = math.cos(th) * rx, math.sin(th) * ry
            s = math.sin(th - 0.8)
            ton = 4 if s < -.35 else (3 if s < .2 else (2 if s < .65 else 1))
            t.px(cx + lx * ca - ly * sa, cy + lx * sa + ly * ca, ZINCIR[ton])
        for k in range(12):
            th = k * math.tau / 12
            lx, ly = math.cos(th) * 1.9, math.sin(th) * 1.15
            s = math.sin(th - 0.7)
            ton = 3 if s < -.2 else (2 if s < .5 else 0)
            t.px(cx + lx * ca - ly * sa, cy + lx * sa + ly * ca, ZINCIR[ton])
        t.px(cx, cy, CIZGI)
    else:
        ux, uy = ca * 2.7, sa * 2.7
        t.cizgi(cx - ux, cy - uy + .6, cx + ux, cy + uy + .6, ZINCIR[0], 2)
        t.cizgi(cx - ux, cy - uy, cx + ux, cy + uy, ZINCIR[2], 2)
        t.cizgi(cx - ux * .65, cy - uy * .65 - .4, cx + ux * .45, cy + uy * .45 - .4, ZINCIR[4], 1)


def _zincir_ciz(t, noktalar, uc_agirlik=True):
    """Nokta listesi boyunca kalin bronz-demir zincir + agir demir uclu bas."""
    ornek = []
    for (x1, y1), (x2, y2) in zip(noktalar[:-1], noktalar[1:]):
        uz = max(1, int(math.hypot(x2 - x1, y2 - y1)))
        for s in range(uz):
            u = s / uz
            ornek.append((x1 + (x2 - x1) * u, y1 + (y2 - y1) * u))
    ornek.append(noktalar[-1])

    aralik = 3.9
    birik = 0.0
    idx = 0
    for i in range(1, len(ornek)):
        x0, y0 = ornek[i - 1]
        x1, y1 = ornek[i]
        birik += math.hypot(x1 - x0, y1 - y0)
        if i == 1 or birik >= aralik:
            birik = 0.0
            aci = math.atan2(y1 - y0, x1 - x0)
            _halka(t, x1, y1, aci, genis=(idx % 2 == 0))
            idx += 1

    if uc_agirlik and len(ornek) >= 2:
        ex, ey = ornek[-1]
        px, py = ornek[max(0, len(ornek) - 4)]
        aci = math.atan2(ey - py, ex - px)
        ca, sa = math.cos(aci), math.sin(aci)
        nx, ny = -sa, ca
        # Agir bronz-demir baklava / kilit ucu (parmak gibi gorunmez)
        pts = [
            (ex - ca * 1.0 + nx * 2.6, ey - sa * 1.0 + ny * 2.6),
            (ex + ca * 2.0 + nx * 3.4, ey + sa * 2.0 + ny * 3.4),
            (ex + ca * 5.2, ey + sa * 5.2),
            (ex + ca * 2.0 - nx * 3.4, ey + sa * 2.0 - ny * 3.4),
            (ex - ca * 1.0 - nx * 2.6, ey - sa * 1.0 - ny * 2.6),
        ]
        _isik_cokgen(t, pts, ZINCIR, aci_y=.05)
        t.cizgi(ex + ca * 0.5, ey + sa * 0.5, ex + ca * 4.4, ey + sa * 4.4, ZINCIR[4], 1)
        t.px(ex + ca * 2.0, ey + sa * 2.0, ZINCIR[0])


def _yuz_ve_sac(t, cx, b, parilti=False):
    """Uzun koyu sacli, ince celik alin cemberli, soluk mavi gozlu yuz."""
    # Boyun
    t.dik(cx - 2, 23 + b, 4, 5, TEN[0])
    t.dik(cx - 1, 23 + b, 2, 4, TEN[1])

    # Omuzlara dokulen uzun koyu sac (arka, incelen tutamlar)
    _isik_cokgen(t, [
        (cx - 7.5, 11.5 + b), (cx + 7.5, 11.5 + b),
        (cx + 8.8, 22 + b), (cx + 7.6, 33 + b),
        (cx + 4.8, 28 + b), (cx - 4.8, 28 + b),
        (cx - 7.8, 33 + b), (cx - 8.8, 22 + b),
    ], SAC)

    # Keskin, uzun yuz (parlak solgun kul rengi, zirhtan net ayrilir)
    yuz_pts = [
        (cx - 4.6, 13 + b), (cx + 4.6, 13 + b),
        (cx + 4.4, 20 + b), (cx + 2.4, 23.5 + b),
        (cx, 24.5 + b),
        (cx - 2.4, 23.5 + b), (cx - 4.4, 20 + b),
    ]
    _isik_cokgen(t, yuz_pts, TEN, aci_y=.04)
    # Alin ve yanak isik vurgulari
    t.dik(cx - 3, 14 + b, 4, 2, TEN[3])
    t.px(cx - 3, 19 + b, TEN[3])
    t.px(cx - 2, 19 + b, TEN[2])
    t.px(cx + 2, 19 + b, TEN[1])
    # Burun cizgisi ve ince agiz
    t.cizgi(cx, 17 + b, cx, 20 + b, TEN[1], 1)
    t.px(cx - 1, 20 + b, TEN[2])
    t.dik(cx - 1, 22 + b, 3, 1, TEN[0])

    # Soluk mavi isikli gozler ve hafif catik kas
    t.px(cx - 4, 15.5 + b, SAC[0])
    t.px(cx - 3, 16 + b, SAC[0])
    t.px(cx - 2, 16.5 + b, SAC[0])
    t.px(cx + 4, 15.5 + b, SAC[0])
    t.px(cx + 3, 16 + b, SAC[0])
    t.px(cx + 2, 16.5 + b, SAC[0])
    gt = 3 if parilti else 2
    t.dik(cx - 3, 17 + b, 2, 1, GOZ[gt])
    t.dik(cx + 1, 17 + b, 2, 1, GOZ[gt])
    t.px(cx - 2, 17 + b, GOZ[3])
    t.px(cx + 1, 17 + b, GOZ[3])
    if parilti:
        t.px(cx - 4, 17 + b, GOZ[1])
        t.px(cx + 3, 17 + b, GOZ[1])
        t.px(cx - 3, 18 + b, GOZ[1])
        t.px(cx + 2, 18 + b, GOZ[1])

    # Yandan sarkan ince koyu sac tutamlari (omuzlara dogru incelir)
    _isik_cokgen(t, [(cx - 6.8, 12 + b), (cx - 4.3, 12 + b), (cx - 4.8, 28 + b), (cx - 7.3, 25 + b)], SAC)
    _isik_cokgen(t, [(cx + 4.3, 12 + b), (cx + 6.8, 12 + b), (cx + 7.3, 25 + b), (cx + 4.8, 28 + b)], SAC)
    t.cizgi(cx - 6, 17 + b, cx - 6.5, 29 + b, SAC[3], 1)
    t.cizgi(cx + 6, 18 + b, cx + 6.5, 28 + b, SAC[2], 1)
    # Tepe sac (daha dogal yuvarlak tac + ortadan ayrik kakul)
    _isik_elips(t, cx, 11.6 + b, 5.8, 3.0, SAC)
    t.cizgi(cx - 5, 11 + b, cx - 3, 15 + b, SAC[3], 1)
    t.cizgi(cx + 4, 11 + b, cx + 2.5, 14.5 + b, SAC[2], 1)

    # Ince celik alin cemberi ve soluk mavi tas
    t.cizgi(cx - 5, 13.5 + b, cx + 5, 13.5 + b, ZIRH[3], 1)
    t.cizgi(cx - 4, 13.5 + b, cx - 1, 13.5 + b, ZIRH[4], 1)
    t.px(cx, 12.5 + b, GOZ[3])
    t.px(cx, 13.5 + b, GOZ[2])


def _semyaza_kare(t, kare):
    b = [0, 1, 2, 1, -1, 2][kare]
    acik = 0 if kare < 4 else (1 if kare == 4 else -1)
    egim = 0 if kare < 4 else (-1 if kare == 4 else 1)
    cx = 36 + egim
    sal = [0.0, 0.8, 1.5, -0.7, 0.0, 0.0][kare]

    # 1. Arka katman: iki buyuk gri-beyaz kanat (sagi yipranmis)
    _kanat_sol(t, b, acik, kare)
    _kanat_sag_yipranmis(t, b, acik, kare)

    # 2. Yirtik uzun pelerin
    pel_alt = [
        (cx - 12 - sal * .4, 65),
        (cx - 9, 61 + b * .3),
        (cx - 6, 66),
        (cx - 2, 62 + b * .2),
        (cx + 2, 66),
        (cx + 6, 61 + b * .3),
        (cx + 9, 65),
        (cx + 12 + sal * .3, 62),
    ]
    pel_pts = [(cx - 9, 28 + b), (cx + 9, 28 + b), (cx + 12, 46 + b)] + list(reversed(pel_alt)) + [(cx - 12, 46 + b)]
    _isik_cokgen(t, pel_pts, PELERIN, aci_y=.06)
    for dx, ton in ((-7, PELERIN[3]), (-3, PELERIN[0]), (3, PELERIN[2]), (7, PELERIN[0])):
        t.cizgi(cx + dx, 31 + b, cx + dx + (dx // 4), 60, ton, 1)

    # 3. Zirhli bacaklar ve cizmeler (ayaklar 68. satir)
    for ox, ton in ((-4, ZIRH[3]), (4, ZIRH[2])):
        t.dik(cx + ox - 2, 57, 4, 9, ZIRH[1])
        t.dik(cx + ox - 2, 57, 2, 9, ton)
        t.dik(cx + ox - 3, 65, 6, 3, ZIRH[0])
        t.dik(cx + ox - 3, 65, 5, 1, ZIRH[3])
        t.dik(cx + ox - 2, 66, 3, 1, ZIRH[2])

    # 4. Etek zirh levhalari (faulds) + ucu sivri celik on bant (hac gibi gorunmez)
    _isik_cokgen(t, [(cx - 8, 43 + b), (cx + 8, 43 + b), (cx + 9, 55 + b * .4), (cx - 9, 55 + b * .4)], PELERIN)
    # Yan uyluk zirh levhalari
    _isik_cokgen(t, [(cx - 9, 44 + b), (cx - 4, 44 + b), (cx - 5, 54 + b * .4), (cx - 10, 52 + b * .4)], ZIRH)
    _isik_cokgen(t, [(cx + 4, 44 + b), (cx + 9, 44 + b), (cx + 10, 52 + b * .4), (cx + 5, 54 + b * .4)], ZIRH)
    # Ortada sivri uclu on kusak
    _isik_cokgen(t, [
        (cx - 3, 44 + b), (cx + 3, 44 + b),
        (cx + 2.8, 57 + b * .3), (cx, 62),
        (cx - 2.8, 57 + b * .3),
    ], ZIRH)
    t.cizgi(cx - 1, 46 + b, cx - 1, 58 + b * .3, ZIRH[4], 1)
    # Ince bronz alt isleme
    t.cizgi(cx - 8, 52 + b * .4, cx - 5, 53 + b * .4, ZINCIR[2], 1)
    t.cizgi(cx + 5, 53 + b * .4, cx + 8, 52 + b * .4, ZINCIR[2], 1)

    # 5. Gogus zirhi
    _isik_cokgen(t, [
        (cx - 9, 27 + b), (cx + 9, 27 + b),
        (cx + 8, 37 + b), (cx + 6, 44 + b),
        (cx - 6, 44 + b), (cx - 8, 37 + b),
    ], ZIRH, aci_y=.1)
    t.cizgi(cx, 29 + b, cx, 41 + b, ZIRH[0], 1)
    t.cizgi(cx - 6, 30 + b, cx, 35 + b, ZIRH[4], 1)
    t.cizgi(cx + 6, 30 + b, cx, 35 + b, ZIRH[2], 1)
    # Goguste soluk mavi goz tasi
    t.dik(cx - 1, 33 + b, 2, 3, GOZ[1])
    t.px(cx - 1, 33 + b, GOZ[3])
    # Kemer ve bronz toka
    t.dik(cx - 7, 42 + b, 14, 3, ZINCIR[1])
    t.dik(cx - 7, 42 + b, 14, 1, ZINCIR[3])
    t.dik(cx - 2, 41 + b, 4, 4, ZINCIR[3])
    t.dik(cx - 1, 42 + b, 2, 2, ZINCIR[4])

    # 6. Sol omuz ve sol kol (izleyici sagi)
    _isik_elips(t, cx + 9, 29 + b, 4.8, 4.0, ZIRH)
    t.cizgi(cx + 6, 27 + b, cx + 12, 27 + b, ZIRH[4], 1)
    if acik == 1:
        sol_dir = (cx + 14, 35 + b)
        sol_el = (cx + 16, 42 + b)
    elif acik == -1:
        sol_dir = (cx + 15, 34 + b)
        sol_el = (cx + 19, 39 + b)
    else:
        sol_dir = (cx + 12, 37 + b)
        sol_el = (cx + 11, 46 + b)
    t.cizgi(cx + 10, 31 + b, sol_dir[0], sol_dir[1], ZIRH[1], 4)
    t.cizgi(sol_dir[0], sol_dir[1], sol_el[0], sol_el[1], ZIRH[2], 3)
    _isik_elips(t, sol_el[0], sol_el[1], 2.4, 2.4, ZIRH)

    # 7. Bas, sac ve soluk mavi gozler
    _yuz_ve_sac(t, cx, b, parilti=(acik != 0))

    # 8. Sag omuz (izleyici solu) ve kalin bronz-demir zincir
    _isik_elips(t, cx - 9.5, 29 + b, 5.2, 4.3, ZIRH)
    t.cizgi(cx - 13, 27 + b, cx - 6, 27 + b, ZIRH[4], 1)
    t.cizgi(cx - 12, 30 + b, cx - 6, 29 + b, ZINCIR[2], 2)
    t.px(cx - 10, 29 + b, ZINCIR[4])

    if acik == 1:
        # Kare 4: zincir geriye/yukari savrulmus, kanatlar aciliyor
        dirsek = (cx - 16, 26 + b)
        el = (cx - 21, 18 + b)
        t.cizgi(cx - 10, 30 + b, dirsek[0], dirsek[1], ZIRH[2], 4)
        t.cizgi(dirsek[0], dirsek[1], el[0], el[1], ZIRH[3], 3)
        _isik_elips(t, el[0], el[1], 2.7, 2.5, ZIRH)
        zincir_pts = [
            (cx - 11, 29 + b),
            (cx - 18, 24 + b),
            (el[0], el[1]),
            (cx - 24, 12),
            (cx - 20, 7),
            (cx - 13, 6),
        ]
        _zincir_ciz(t, zincir_pts, uc_agirlik=True)
    elif acik == -1:
        # Kare 5: kol ileri hamle, zincir ileri/saga gergin uzanmis
        dirsek = (cx - 12, 38 + b)
        el = (cx - 6, 44 + b)
        t.cizgi(cx - 10, 31 + b, dirsek[0], dirsek[1], ZIRH[2], 4)
        t.cizgi(dirsek[0], dirsek[1], el[0], el[1], ZIRH[3], 3)
        _isik_elips(t, el[0], el[1], 2.8, 2.6, ZIRH)
        # Hafif kavisli savrulma izi (soluk mavi)
        for k in range(12):
            u = k / 11.0
            ax = cx + 6 + u * 20
            ay = 44 + b + math.sin(u * math.pi) * (-2.0) + u * 6
            t.px(ax, ay, GOZ[1 if k < 5 else 2])
        zincir_pts = [
            (cx - 11, 30 + b),
            (cx - 11, 39 + b),
            (el[0], el[1]),
            (cx + 5, 47 + b),
            (cx + 15, 50 + b),
            (cx + 24, 52 + b),
        ]
        _zincir_ciz(t, zincir_pts, uc_agirlik=True)
    else:
        # Kare 0-3: sag koldan yere kadar sarkan kalin bronz-demir zincir (cerceve ici)
        dirsek = (cx - 14, 38 + b)
        el = (cx - 16, 46 + b)
        t.cizgi(cx - 10, 31 + b, dirsek[0], dirsek[1], ZIRH[2], 4)
        t.cizgi(dirsek[0], dirsek[1], el[0], el[1], ZIRH[3], 3)
        _isik_elips(t, el[0], el[1], 2.6, 2.4, ZIRH)
        zincir_pts = [
            (cx - 11, 29 + b),
            (cx - 15, 37 + b),
            (el[0], el[1]),
            (cx - 18 + sal * .5, 53),
            (cx - 19 + sal, 59),
            (cx - 18 + sal * 1.1, 62),
        ]
        _zincir_ciz(t, zincir_pts, uc_agirlik=True)


def boss_semyaza():
    kareler = []
    for i in range(6):
        t = Tuval(72, 72, 0)
        _semyaza_kare(t, i)
        t.cizgile(CIZGI)
        kareler.append(t)
    im = np.concatenate([k.a for k in kareler], axis=1)
    os.makedirs(S.CIKIS, exist_ok=True)
    Image.fromarray(im).save(os.path.join(S.CIKIS, 'boss_semyaza.png'))


# ---------- Zemin: eski gozetleme avlusu (320x240) ----------
def _zemin_halka(t, cx, cy, rx, ry, c, kalin=1):
    n = int(max(rx, ry) * 8)
    for i in range(n):
        a = i / n * math.tau
        for k in range(kalin):
            t.px(cx + math.cos(a) * (rx - k), cy + math.sin(a) * (ry - k), c)


def _gomulu_zincir(t, r, noktalar, oyuk, tas_ic, demir, bronz_pas, isik):
    """Yere gomulu, kavisli ve halkalari acikca okunan zincir izi."""
    ornek = []
    for (x1, y1), (x2, y2) in zip(noktalar[:-1], noktalar[1:]):
        uz = max(1, int(math.hypot(x2 - x1, y2 - y1)))
        for s in range(uz):
            u = s / uz
            ornek.append((x1 + (x2 - x1) * u, y1 + (y2 - y1) * u))
    ornek.append(noktalar[-1])

    aralik = 6.2
    birik = 0.0
    idx = 0
    for i in range(1, len(ornek)):
        x0, y0 = ornek[i - 1]
        x1, y1 = ornek[i]
        birik += math.hypot(x1 - x0, y1 - y0)
        if i == 1 or birik >= aralik:
            birik = 0.0
            aci = math.atan2(y1 - y0, x1 - x0)
            ca, sa = math.cos(aci), math.sin(aci)
            if idx % 2 == 0:
                # Yatik genis oval halka (ortasinda tas gorunur)
                rx, ry = 3.8, 2.5
                for k in range(20):
                    th = k * math.tau / 20
                    lx, ly = math.cos(th) * (rx + .7), math.sin(th) * (ry + .7)
                    t.px(x1 + lx * ca - ly * sa, y1 + lx * sa + ly * ca + .5, oyuk)
                for k in range(20):
                    th = k * math.tau / 20
                    lx, ly = math.cos(th) * rx, math.sin(th) * ry
                    s = math.sin(th - 0.8)
                    c = isik if s < -.45 else (bronz_pas if (s < .15 and r.random() < .65) else demir)
                    t.px(x1 + lx * ca - ly * sa, y1 + lx * sa + ly * ca, c)
                # Ic delik (tas tabani + oyuk kenar)
                t.px(x1, y1, tas_ic)
                t.px(x1 + ca, y1 + sa, oyuk)
                t.px(x1 - ca, y1 - sa, oyuk)
            else:
                # Dik/yan gomulu baglanti halkasi
                t.cizgi(x1 - ca * 3.1, y1 - sa * 3.1 + 1, x1 + ca * 3.1, y1 + sa * 3.1 + 1, oyuk, 2)
                t.cizgi(x1 - ca * 2.9, y1 - sa * 2.9, x1 + ca * 2.9, y1 + sa * 2.9,
                        bronz_pas if r.random() < .45 else demir, 2)
                t.px(x1 - ca * 1.2, y1 - sa * 1.2 - .4, isik)
            idx += 1


def _egri_catlak(t, r, x, y, n, yon, oyuk, isik):
    """Derzden veya cemberden baslayan, ince dallanan tas catlagi."""
    for i in range(n):
        t.px(x, y, oyuk)
        if i % 3 == 0:
            t.px(x, y + 1, isik)
        if i == n // 2 and n > 14:
            dyon = yon + r.choice([-0.85, 0.85])
            bx, by = x, y
            for _ in range(n // 3):
                t.px(bx, by, oyuk)
                dyon += r.uniform(-.4, .4)
                bx += math.cos(dyon)
                by += math.sin(dyon)
        yon += r.uniform(-.42, .42)
        x += math.cos(yon)
        y += math.sin(yon)


def _egri_yol(p0, p1, p2, n=12):
    """Uc noktali yumusak kavisli zincir izi uretir."""
    pts = []
    for i in range(n + 1):
        u = i / n
        x = (1 - u) ** 2 * p0[0] + 2 * (1 - u) * u * p1[0] + u ** 2 * p2[0]
        y = (1 - u) ** 2 * p0[1] + 2 * (1 - u) * u * p1[1] + u ** 2 * p2[1]
        pts.append((x, y))
    return pts


def zemin_semyaza():
    W, H = A.W, A.H
    r = random.Random(24)
    # Sakin, orta koyulukta, dusuk karsitlikli soluk mavi-gri kesme tas
    tas = ramp('242c39', '2c3545', '343f51', '3d4a5e', '48576d')
    oyuk = h('1f2633')
    parlak = h('4f5f77')
    demir = h('232833')
    bronz_pas = h('5b4a3e')
    bronz_isik = h('7d6654')

    d = A.uzak(160, 120, 1.25)
    t = A.toprak(r, tas, np.clip(0.10 - d / 920.0, -0.13, 0.10))

    # Yumusak kesme tas derzleri
    satir_h = 16
    sutun_w = 24
    for j in range(H // satir_h + 1):
        y0 = j * satir_h
        kayma = (sutun_w // 2) if j % 2 else 0
        for i in range(-1, W // sutun_w + 2):
            x0 = i * sutun_w + kayma
            delta = r.choice([-1, 0, 0, 0, 1])
            for yy in range(y0 + 1, min(H, y0 + satir_h - 1)):
                for xx in range(max(0, x0 + 1), min(W, x0 + sutun_w - 1)):
                    v = t.a[yy, xx]
                    if delta != 0:
                        t.a[yy, xx, 0] = np.clip(int(v[0]) + delta * 4, 0, 255)
                        t.a[yy, xx, 1] = np.clip(int(v[1]) + delta * 5, 0, 255)
                        t.a[yy, xx, 2] = np.clip(int(v[2]) + delta * 6, 0, 255)
            t.dik(x0, y0, sutun_w, 1, oyuk)
            t.dik(x0, y0, 1, satir_h, oyuk)
            if r.random() < .65:
                t.dik(x0 + 1, y0 + 1, sutun_w - 2, 1, tas[3] if delta <= 0 else parlak)
            for _ in range(3):
                px = x0 + r.randrange(2, sutun_w - 2)
                py = y0 + r.randrange(2, satir_h - 2)
                if 0 <= px < W and 0 <= py < H:
                    t.px(px, py, tas[r.choice([0, 1, 3, 4])])

    # Ortada kocaman, silik 8 kollu yildiz + goz kabartmasi
    cx, cy = 160, 120
    # Dis cember kabartmasi
    _zemin_halka(t, cx + 1, cy + 1, 88, 72, parlak, 2)
    _zemin_halka(t, cx, cy, 88, 72, oyuk, 2)
    _zemin_halka(t, cx, cy, 79, 64, oyuk, 1)
    _zemin_halka(t, cx - 1, cy - 1, 78, 63, tas[4], 1)

    for k in range(12):
        a = k / 12 * math.tau
        x1, y1 = cx + math.cos(a) * 79, cy + math.sin(a) * 64
        x2, y2 = cx + math.cos(a) * 87, cy + math.sin(a) * 71
        t.cizgi(x1, y1, x2, y2, oyuk, 2)
        t.cizgi(x1 - 1, y1 - 1, x2 - 1, y2 - 1, tas[4], 1)

    # 8 kollu silik kabartma yildiz (tek tarafi acik, oteki tarafi koyu tas tonu)
    for k in range(8):
        a = k / 8 * math.tau - math.pi / 2
        uz = 75 if k % 2 == 0 else 56
        tip = (cx + math.cos(a) * uz, cy + math.sin(a) * (uz * 0.81))
        sol = (cx + math.cos(a - 0.17) * 19, cy + math.sin(a - 0.17) * 16)
        sag = (cx + math.cos(a + 0.17) * 19, cy + math.sin(a + 0.17) * 16)
        t.cokgen([(cx, cy), sol, tip], tas[4] if k % 2 == 0 else tas[3])
        t.cokgen([(cx, cy), tip, sag], tas[1])
        t.cizgi(sol[0], sol[1], tip[0], tip[1], oyuk, 1)
        t.cizgi(sag[0], sag[1], tip[0], tip[1], oyuk, 1)

    # Goz kabartmasi (badem seklinde ust ve alt yay)
    goz_w = 56
    for sx in range(-goz_w, goz_w + 1):
        u = sx / goz_w
        yu = 26 * (1.0 - u * u)
        t.px(cx + sx, cy - yu - 1, parlak)
        t.px(cx + sx, cy - yu, oyuk)
        t.px(cx + sx, cy - yu + 1, oyuk)
        t.px(cx + sx, cy + yu, oyuk)
        t.px(cx + sx, cy + yu + 1, oyuk)
        t.px(cx + sx, cy + yu + 2, parlak)
        if abs(u) < .82:
            yu2 = 20 * (1.0 - (u / .82) ** 2)
            t.px(cx + sx, cy - yu2, tas[0])
            t.px(cx + sx, cy + yu2, tas[0])

    # Goz bebegi / iris kabartmasi
    _zemin_halka(t, cx + 1, cy + 1, 19, 19, parlak, 1)
    _zemin_halka(t, cx, cy, 19, 19, oyuk, 2)
    _zemin_halka(t, cx, cy, 13, 13, tas[0], 1)
    for dy in range(-10, 11):
        gen = max(0, int(round(3.5 * (1.0 - (dy / 11.0) ** 2))))
        for dx in range(-gen, gen + 1):
            t.px(cx + dx, cy + dy, oyuk if abs(dx) < gen else tas[1])
    t.px(cx - 1, cy - 3, parlak)

    # Yere gomulu 4 kavisli zincir izi (ankrajlar dis cember elipsine simetrik oturur)
    ax_o, ay_o = 88 * math.cos(math.radians(40)), 72 * math.sin(math.radians(40))
    zincir_yollari = [
        _egri_yol((14, 28), (58, 42), (cx - ax_o, cy - ay_o), 12),
        _egri_yol((306, 26), (264, 56), (cx + ax_o, cy - ay_o), 12),
        _egri_yol((16, 214), (62, 188), (cx - ax_o, cy + ay_o), 12),
        _egri_yol((304, 210), (260, 196), (cx + ax_o, cy + ay_o), 12),
    ]
    for yol in zincir_yollari:
        _gomulu_zincir(t, r, yol, oyuk, tas[2], demir, bronz_pas, bronz_isik)
        # Uclarda yere gomulu tas demir ankraj halkasi
        ax, ay = yol[-1]
        _zemin_halka(t, ax, ay, 5, 5, oyuk, 2)
        _zemin_halka(t, ax, ay, 4, 4, bronz_pas, 1)
        t.px(ax - 2, ay - 2, bronz_isik)

    # Derzlerden ve cemberden dallanan dogal catlaklar
    catlak_bas = [
        (48, 32, 26, 0.7), (96, 64, 22, 0.9), (216, 48, 28, 2.2), (264, 96, 24, 2.8),
        (72, 128, 22, 0.3), (240, 144, 26, 2.5), (48, 176, 24, -0.5), (120, 192, 28, -0.9),
        (204, 192, 22, -2.1), (264, 176, 20, -2.6), (132, 102, 20, -2.4), (188, 138, 18, 0.6),
    ]
    for sx, sy, uz, yon in catlak_bas:
        _egri_catlak(t, r, sx, sy, uz, yon, oyuk, parlak)

    # Cok hafif toz/yosun benekleri
    for _ in range(95):
        px, py = r.randrange(W), r.randrange(H)
        t.px(px, py, tas[0] if r.random() < .5 else tas[4])

    os.makedirs(A.CIKIS, exist_ok=True)
    A.kaydet('zemin_semyaza', t)


if __name__ == '__main__':
    boss_semyaza()
    zemin_semyaza()

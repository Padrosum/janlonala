#!/usr/bin/env python3
"""Irkalla'nın bütün piksel sanatını üretir -> assets/sprites/*.png
Kullanım: python3 tools/sprite_uret.py   (Pillow + numpy)"""
import math, random, os
import numpy as np
from PIL import Image

CIKIS = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites')

def h(s):
    return tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
def ramp(*s): return [h(x) for x in s]   # koyudan açığa

KEMIK = ramp('5a4a48', '8f7d6c', 'c9b795', 'f0e4c3')
KIZIL = ramp('3d1220', '6e1b2a', 'a32c33', 'd1503f')
LAPIS = ramp('151a45', '22307a', '3452b4', '6a8fe0')
BRONZ = ramp('4a2a1c', '87502a', 'c98a3c', 'f3cf72')
KIL   = ramp('3d2322', '6d3e30', 'a3633f', 'd09058')
TAS   = ramp('2b2936', '474556', '6d6a7a', '9a97a3')
DERI  = ramp('4a1f1c', '7d3526', 'b4562f', 'df8a48')
HAYAL = ramp('1d4a55', '2f7f80', '62bfae', 'c5f5dc')
ZEHIR = ramp('1f2a1d', '39512a', '64803a', 'a3b956')
GECE  = ramp('12101f', '221c38', '3a2f5c', '5e4d8a')
SAC   = ramp('100d18', '1e1928', '342c42', '4f4660')
CIZGI = h('120c14')
ATES = ramp('8a1f1c', 'd9541e', 'f7a52b', 'fff0a0')

class Tuval:
    def __init__(s, w, hh, oy=0): s.a = np.zeros((hh, w, 4), np.uint8); s.w, s.h, s.oy = w, hh, oy   # oy: üst boşluk
    def px(s, x, y, c):
        x, y = int(round(x)), int(round(y))+s.oy
        if 0 <= x < s.w and 0 <= y < s.h: s.a[y, x] = c
    def dik(s, x, y, w, hh, c):
        for j in range(hh):
            for i in range(w): s.px(x+i, y+j, c)
    def elips(s, cx, cy, rx, ry, r, isik=(-.5, -.75)):
        for y in range(int(cy-ry)-1, int(cy+ry)+2):
            for x in range(int(cx-rx)-1, int(cx+rx)+2):
                dx, dy = (x-cx)/rx, (y-cy)/ry
                if dx*dx+dy*dy <= 1.0:
                    k = dx*isik[0]+dy*isik[1]
                    s.px(x, y, r[3 if k > .55 else 2 if k > .02 else 1 if k > -.55 else 0])
    def cokgen(s, pts, r, yatay=True):
        """Taranmış çokgen; soldan ışıklı gölgeleme."""
        ys = [p[1] for p in pts]
        for y in range(int(min(ys)), int(max(ys))+1):
            xs = []
            for (x1, y1), (x2, y2) in zip(pts, pts[1:]+pts[:1]):
                if (y1 <= y+.5) != (y2 <= y+.5):
                    xs.append(x1+(y+.5-y1)*(x2-x1)/(y2-y1))
            xs.sort()
            for a, b in zip(xs[::2], xs[1::2]):
                a, b = int(round(a)), int(round(b))
                for x in range(a, b):
                    if isinstance(r, list):
                        t = (x-a+.5)/max(1, b-a)
                        s.px(x, y, r[2 if t < .15 else 3 if t < .32 else 2 if t < .62 else 1 if t < .88 else 0])
                    else: s.px(x, y, r)
    def cizgi(s, x1, y1, x2, y2, c, kalin=1):
        n = int(max(abs(x2-x1), abs(y2-y1), 1)*2)
        for i in range(n+1):
            x, y = x1+(x2-x1)*i/n, y1+(y2-y1)*i/n
            for a in range(kalin):
                for b in range(kalin): s.px(x+a-(kalin-1)/2, y+b-(kalin-1)/2, c)
    def harita(s, x, y, satirlar, pal):
        for j, r in enumerate(satirlar):
            for i, ch in enumerate(r):
                if ch in pal: s.px(x+i, y+j, pal[ch])
    def ayna(s):
        """Sol yarıyı sağa yansıt (sağ yarı bir ton koyu)."""
        for x in range(s.w//2):
            s.a[:, s.w-1-x] = s.a[:, x]
            m = s.a[:, x, 3] > 0
            s.a[m, s.w-1-x, :3] = (s.a[m, x, :3]*.86).astype(np.uint8)
    def cizgile(s, c=CIZGI):
        d = s.a[:, :, 3] > 0; n = np.zeros_like(d)
        n[1:] |= d[:-1]; n[:-1] |= d[1:]; n[:, 1:] |= d[:, :-1]; n[:, :-1] |= d[:, 1:]
        s.a[n & ~d] = c
    def dondur(s, derece):
        t = Tuval(s.w, s.h)
        t.a = np.array(Image.fromarray(s.a).rotate(derece, Image.NEAREST)); return t

def serit(ad, kareler):
    im = np.concatenate([k.a for k in kareler], axis=1)
    Image.fromarray(im).save(os.path.join(CIKIS, ad+'.png'))

# ---------- küçük karakterler: 0-3 bekleme, 4-9 koşu ----------
def karakter(ad, ciz, w=24, hh=24, ek=None):
    k = []
    for i in range(10):
        t = Tuval(w, hh+4, 4)
        kos = i >= 4; f = (i-4)/6*math.tau if kos else i/4*math.tau
        bob = abs(math.sin(f))*-1.6 if kos else (0 if i in (0, 3) else 1)
        ciz(t, round(bob), f, kos); t.cizgile(); k.append(t)
    if ek: k += ek(k)
    serit(ad, k)

def bacak(t, cx, ust, alt, f, kos, r, ac=2, kal=2):
    for o, c in ((math.pi, r[0]), (0, r[2])):
        a = math.sin(f+o)*3.2 if kos else 0
        kalk = max(0, math.cos(f+o))*2 if kos else 0
        s = ac if o == 0 else -ac
        t.cizgi(cx+s, ust, cx+s*.6+a, alt-kalk, c, kal)
        t.px(cx+s*.6+a+1, alt-kalk, c); t.px(cx+s*.6+a+2, alt-kalk, c)

# Boyanabilir anahtar renkler: gorunus.gd bunları oyuncunun seçtikleriyle değiştirir.
TEN = ramp('6b3f2e', '96603f', 'c48a5c', 'e6b98a')
SACR = ramp('1c1410', '33241b', '4d3828', '6b5038')
GOZ = h('f3cf73')
BASLAR = ['kukuleta', 'uzun', 'kisa', 'migfer', 'maske', 'tac', 'tasmaske', 'hale', 'diken', 'keci', 'sargi']      # son altısı başarım ödülü
def oyuncu(bas):
    def c(t, b, f, kos):
        bacak(t, 11, 17, 21, f, kos, SAC, 2)
        sal = math.sin(f)*1.5 if kos else 0
        e = 1 if kos else 0
        if bas == 'uzun':                                                                    # sırta dökülen saç
            t.cokgen([(6+e, 5+b), (12+e, 5+b), (11+e, 15+b), (5-e-sal, 15+b)], SACR)
        t.cokgen([(8+e, 9+b), (15+e, 9+b), (17-sal*.3, 19+b), (5-e*2-sal, 19+b)], KIZIL)      # pelerin
        t.dik(6-e*2, 18+b, 3, 1, KIZIL[0]); t.px(10, 18+b, KIZIL[0]); t.px(13, 18+b, KIZIL[0])
        t.dik(9, 14+b, 7, 1, BRONZ[2]); t.px(12, 14+b, BRONZ[3])
        if bas == 'kukuleta':
            t.elips(11.5+e, 6.5+b, 5, 4.8, KIZIL)
            t.px(8+e, 1+b, KIZIL[2]); t.px(9+e, 1+b, KIZIL[2]); t.px(7+e, 2+b, KIZIL[1])
            t.elips(13.2+e, 7.3+b, 2.8, 2.9, [CIZGI]*4)
            t.px(13+e, 7+b, GOZ); t.px(15+e, 7+b, GOZ)
        else:
            t.elips(12+e, 6.5+b, 4.4, 4.5, TEN)
            t.px(13+e, 7+b, CIZGI); t.px(15+e, 7+b, CIZGI); t.px(13+e, 6+b, GOZ); t.px(15+e, 6+b, GOZ); t.dik(13+e, 9+b, 3, 1, TEN[0])
        if bas in ('uzun', 'kisa', 'tac', 'hale', 'diken'):
            t.elips(11+e, 3.6+b, 4.8, 2.8, SACR); t.dik(7+e, 4+b, 3, 8 if bas == 'uzun' else 4, SACR[1]); t.dik(7+e, 4+b, 1, 4, SACR[2]); t.px(14+e, 5+b, SACR[1])
            if bas == 'uzun': t.dik(7+e, 5+b, 9, 1, BRONZ[2])
        if bas == 'migfer':
            t.elips(12+e, 5+b, 5, 4.6, BRONZ); t.dik(12+e, 6+b, 5, 2, CIZGI); t.px(13+e, 6+b, GOZ); t.px(15+e, 6+b, GOZ); t.dik(14+e, 8+b, 1, 3, BRONZ[2])
            t.dik(7+e, 5+b, 3, 6, BRONZ[1]); t.cizgi(12+e, 0+b, 6+e, 2+b, KIZIL[3], 2); t.cizgi(6+e, 2+b, 4+e-sal, 7+b, KIZIL[2], 2)
        if bas == 'maske':
            t.elips(11.5+e, 5+b, 5, 4.4, SACR); t.elips(13+e, 7+b, 3.4, 3.6, KEMIK); t.dik(12+e, 6+b, 2, 2, CIZGI); t.dik(15+e, 6+b, 2, 2, CIZGI)
            t.px(13+e, 6+b, GOZ); t.px(15+e, 6+b, GOZ); t.cizgi(9+e, 2+b, 7+e, -2+b, KEMIK[2], 1); t.cizgi(14+e, 2+b, 16+e, -2+b, KEMIK[3], 1)
        if bas == 'tac':                                                                     # kırık taç: bir dişi eksik
            t.dik(7+e, 2+b, 10, 2, BRONZ[2]); t.dik(8+e, 2+b, 6, 1, BRONZ[3])
            for x, u in ((7, 3), (10, 4), (16, 2)): t.dik(x+e, 2+b-u, 1, u, BRONZ[3]); t.px(x+e+(1 if x < 16 else -1), 1+b, BRONZ[2])
            t.px(13+e, 1+b, BRONZ[1]); t.px(12+e, 3+b, h('ff5a40'))
        if bas == 'hale':
            for x in range(6, 18): t.px(x+e, (-2 if 8 <= x <= 15 else -1)+b, h('fff0b0')); t.px(x+e, (1 if 8 <= x <= 15 else 0)+b, h('e8b850'))
        if bas == 'diken':
            for x in range(6, 18): t.px(x+e, 3+b+(x % 2), KIL[2]); t.px(x+e, 4+b-(x % 2), KIL[1])
            for x in (6, 9, 12, 15, 17): t.px(x+e, 2+b, KEMIK[2]); t.px(x+e, 1+b if x % 2 else 2+b, KEMIK[3])
            t.px(14+e, 5+b, h('c01c30')); t.px(14+e, 6+b, h('8a1420'))
        if bas == 'tasmaske':
            t.elips(11.5+e, 6+b, 5.2, 5.2, TAS); t.dik(12+e, 6+b, 2, 2, CIZGI); t.dik(15+e, 6+b, 2, 2, CIZGI); t.px(13+e, 7+b, GOZ); t.px(15+e, 7+b, GOZ)
            t.dik(13+e, 10+b, 3, 1, CIZGI); t.cizgi(9+e, 2+b, 11+e, 5+b, TAS[0]); t.px(11+e, 6+b, TAS[0]); t.px(10+e, 3+b, TAS[3])
        if bas == 'keci':
            t.elips(11+e, 5+b, 4.8, 4.2, KEMIK); t.cokgen([(12+e, 4+b), (17+e, 5+b), (19+e, 10+b), (15+e, 11+b)], KEMIK)
            t.dik(13+e, 6+b, 2, 2, CIZGI); t.px(14+e, 6+b, GOZ); t.px(18+e, 9+b, CIZGI)
            for x, y in ((9, 1), (8, -1), (6, -2), (4, -1), (3, 1), (4, 3)): t.dik(x+e, y+b, 2, 2, KIL[2]); t.px(x+e, y+b, KIL[3])
        if bas == 'sargi':
            t.elips(12+e, 6.3+b, 4.8, 4.9, KEMIK)
            for y in (3, 5, 9): t.cizgi(8+e, y+b, 16+e, y-1+b, KEMIK[1])
            t.dik(12+e, 7+b, 5, 1, CIZGI); t.px(13+e, 7+b, GOZ); t.px(15+e, 7+b, GOZ)
            t.cizgi(7+e, 7+b, 4+e-sal, 9+b, KEMIK[2], 1); t.px(3+e-sal, 10+b, KEMIK[1])
        t.dik(8+e, 10+b, 8, 2, LAPIS[2]); t.dik(9+e, 10+b, 4, 1, LAPIS[3])
        for i in range(5):
            t.px(7-i+e, 11+b+math.sin(f+i*.8)*1.2, LAPIS[2 if i < 3 else 1]); t.px(7-i+e, 12+b+math.sin(f+i*.8)*1.2, LAPIS[1])
    return c

def oyuncu_ek(k):
    y = []                                       # 10-13 yuvarlanma, 14 yaralanma, 15 yerde
    for i in range(4):
        t = Tuval(24, 28, 4); t.elips(12, 15, 6.4, 6.2, KIZIL)
        a = -i*math.pi/2
        t.elips(12+math.cos(a)*3, 15+math.sin(a)*3, 2.2, 2.2, [CIZGI]*4)
        t.cizgi(12-math.cos(a)*5, 15-math.sin(a)*5, 12+math.cos(a+1.6)*5, 15+math.sin(a+1.6)*5, LAPIS[2], 1)
        t.cizgile(); y.append(t)
    y.append(k[0].dondur(14))
    t = Tuval(24, 28, 4); t.elips(12, 19, 8, 3, KIZIL); t.elips(18, 18, 3.2, 3, KIZIL); t.elips(19, 18.5, 1.6, 1.6, [CIZGI]*4)
    t.dik(8, 18, 5, 1, LAPIS[2]); t.cizgile(); y.append(t)
    return y

KAFATASI = ['.332233.', '33333322', '33333322', '3kk33kk2', '3kr33kr1', '23333321', '.232321.', '.1k1k1k.']
def iskelet(basr=None, goz='d9541e'):
    def c(t, b, f, kos):
        bacak(t, 11.5, 17, 21, f, kos, KEMIK, 2, 1)
        t.dik(9, 16+b, 6, 2, KEMIK[1]); t.px(11, 17+b, CIZGI)
        t.dik(11, 10+b, 2, 7, KEMIK[1])
        for j in range(3): t.dik(8, 10+b+j*2, 8, 1, KEMIK[3 if j == 0 else 2]); t.px(15, 10+b+j*2, KEMIK[1])
        s = math.sin(f)*2 if kos else 0
        t.cizgi(8, 11+b, 6-s*.5, 15+b, KEMIK[2]); t.cizgi(15, 11+b, 17+s*.5, 14+b, KEMIK[1])
        p = {'1': KEMIK[1], '2': KEMIK[2], '3': KEMIK[3], 'k': CIZGI, 'r': h(goz)}
        t.harita(8, 1+b, KAFATASI, p)
        if basr == 'okcu':
            t.dik(7, 0+b, 9, 2, ZEHIR[2]); t.dik(8, -1+b, 6, 1, ZEHIR[3]); t.dik(6, 2+b, 2, 6, ZEHIR[1]); t.dik(8, 9+b, 8, 2, ZEHIR[1])
            t.cizgi(5, 8+b, 8, 16+b, KIL[2], 2); t.px(4, 7+b, KEMIK[3]); t.px(5, 6+b, KEMIK[3])
        elif basr == 'asker':
            t.dik(8, 0+b, 8, 2, BRONZ[2]); t.dik(9, -1+b, 5, 1, BRONZ[3]); t.dik(8, 2+b, 8, 1, BRONZ[1]); t.dik(9, 16+b, 6, 3, KIL[1]); t.dik(9, 16+b, 6, 1, KIL[2])
        elif basr == 'rahip':
            t.cokgen([(8, 9+b), (16, 9+b), (18, 21), (6, 21)], GECE); t.dik(11, 10+b, 2, 11, BRONZ[1]); t.px(11, 13+b, BRONZ[3])
            t.dik(8, -1+b, 8, 3, GECE[2]); t.dik(9, -1+b, 6, 1, BRONZ[2]); t.dik(8, 2+b, 8, 1, BRONZ[2])
    return c

def etimmu(t, b, f, kos):
    y = math.sin(f)*1.2
    for i in range(11):
        g = 6-i*.45; k = math.sin(f+i*.7)*i*.22
        for x in range(int(12-g+k), int(12+g+k)):
            if i < 8 or (x+i) % 3: t.px(x, 9+i+y, HAYAL[3 if x < 9+k else 2 if x < 13+k else 1])
    t.elips(12, 7+y, 5.6, 5.4, HAYAL)
    t.dik(9, 6+round(y), 2, 3, CIZGI); t.dik(13, 6+round(y), 2, 3, CIZGI); t.dik(11, 10+round(y), 3, 2, CIZGI)
    t.cizgi(6, 11+y, 3, 14+y+math.sin(f), HAYAL[2], 2); t.cizgi(17, 11+y, 21, 13+y-math.sin(f), HAYAL[1], 2)

def akrep(t, b, f, kos):
    b = b//2
    for i in range(3):
        a = math.sin(f+i*2)*1.5 if kos else 0
        t.cizgi(8+i*3, 17+b, 6+i*3+a, 21, DERI[1]); t.cizgi(9+i*3, 17+b, 9+i*3-a, 22, DERI[0])
    ps = [(5, 15), (3, 12), (3, 8), (6, 5), (10, 5)]
    for i, (x, y) in enumerate(ps): t.elips(x+.5, y+b+math.sin(f)*.6, 2.2, 2.1, DERI)
    t.cizgi(12, 5+b, 14, 8+b, ZEHIR[3], 1); t.px(13, 5+b, ZEHIR[3])
    t.elips(11, 16+b, 6, 3.6, DERI)
    for x in (8, 11, 14): t.cizgi(x, 13+b, x+1, 18+b, DERI[0])
    t.px(15, 15+b, ATES[3]); t.px(17, 16+b, ATES[3])
    t.cizgi(16, 17+b, 19, 16+b, DERI[1], 2); t.elips(20, 15+b, 2.4, 2.2, DERI); t.px(22, 15+b, CIZGI); t.px(21, 15+b, CIZGI)

def galla(t, b, f, kos):
    bacak(t, 16, 23, 29, f, kos, DERI, 4, 4)
    t.elips(15.5, 17+b, 9, 8.2, DERI)
    t.elips(16.5, 20+b, 5.5, 4.4, [DERI[1], DERI[2], DERI[2], DERI[3]])
    t.dik(9, 23+b, 14, 2, BRONZ[1]); t.dik(9, 23+b, 14, 1, BRONZ[2]); t.cokgen([(12, 25+b), (20, 25+b), (18, 29+b), (14, 29+b)], KIZIL)
    s = math.sin(f)*2 if kos else 0
    t.cizgi(7, 14+b, 5-s, 22+b, DERI[1], 5); t.elips(5-s, 23+b, 2.8, 2.6, DERI)
    t.cizgi(24, 14+b, 27+s, 21+b, DERI[0], 5); t.elips(27+s, 22+b, 2.8, 2.6, DERI)
    t.elips(16.5, 8.5+b, 6, 5.4, DERI)
    for m, r in ((-1, KEMIK), (1, KEMIK)):
        t.cizgi(16.5+m*5, 5+b, 16.5+m*9, 3+b, r[1], 2); t.cizgi(16.5+m*9, 3+b, 16.5+m*9, 0+b, r[3], 1)
    t.dik(14, 7+b, 2, 2, ATES[2]); t.dik(19, 7+b, 2, 2, ATES[2]); t.px(15, 7+b, ATES[3]); t.px(20, 7+b, ATES[3])
    t.dik(13, 6+b, 3, 1, DERI[0]); t.dik(19, 6+b, 3, 1, DERI[0])
    t.dik(13, 11+b, 8, 2, CIZGI); t.px(14, 11+b, KEMIK[3]); t.px(19, 11+b, KEMIK[3]); t.px(16, 12+b, KEMIK[2])

# --- bölge yaratıkları ---
YES = ramp('16281f', '2a5238', '4f8a4a', 'a9cf6a')
KURK = ramp('17161c', '2c2a2b', '4b4438', '7a6c4c')
SOLGUN = ramp('4a3038', '7d5a5c', 'b08f86', 'dcc3b2')
MOR = ramp('231a45', '41308a', '6f55c8', 'b9a2ff')

def yilan(t, b, f, kos):
    for i in range(9): t.elips(3+i*1.5, 19+math.sin(f+i*.9)*1.6, 2, 1.8, YES)
    t.cizgi(15, 18, 17, 11+b, YES[2], 3); t.elips(18, 9+b, 3.6, 2.8, YES); t.px(19, 8+b, ATES[3]); t.px(20, 8+b, CIZGI)
    t.cizgi(21, 10+b, 23, 10+b, KIZIL[2]); t.px(16, 13+b, YES[3]); t.px(16, 15+b, YES[3])

def sarmasik(t, b, f, kos):
    for x, u in ((5, 9), (9, 5), (15, 6), (19, 10)): t.cizgi(12, 20, x+math.sin(f+x), 22-u, YES[1], 2); t.px(x+math.sin(f+x), 21-u, KEMIK[3])
    t.elips(12, 19, 7, 3, YES); t.cizgi(12, 18, 12+math.sin(f), 10+b, YES[2], 3)
    for k in range(6): a = k*math.pi/3+.3; t.elips(12+math.cos(a)*4.4, 7+b+math.sin(a)*3.8, 2.4, 2.2, KIZIL)
    t.elips(12, 7+b, 2.8, 2.6, [CIZGI]*4); t.px(11, 7+b, ATES[3]); t.px(13, 7+b, ATES[3])

def korkuluk(t, b, f, kos):
    s = math.sin(f)*2 if kos else 0
    t.cizgi(12, 12+b, 12+s, 22, KIL[1], 2); t.dik(3, 10+b, 18, 2, KIL[1]); t.cokgen([(6, 9+b), (18, 9+b), (17, 18+b), (7, 18+b)], KIL)
    for x in (6, 9, 13, 17): t.cizgi(x, 17+b, x-1+s*.5, 20+b, BRONZ[2])
    for x in (2, 21): t.px(x, 9+b, BRONZ[3]); t.px(x, 11+b, BRONZ[3]); t.px(x, 10+b, BRONZ[2])
    t.elips(12, 5.5+b, 4.6, 4.4, BRONZ); t.px(13, 5+b, CIZGI); t.px(16, 5+b, CIZGI); t.dik(12, 8+b, 4, 1, KIZIL[1]); t.px(13, 6+b, ATES[2]); t.px(16, 6+b, ATES[2])
    t.dik(6, 1+b, 12, 2, KIL[0]); t.dik(9, -2+b, 6, 3, KIL[1])

def karga(t, b, f, kos):
    k = math.sin(f*2)*5; y = 9+b
    t.cokgen([(10, y), (3, y-k-2), (1, y-k+2), (9, y+5)], SAC); t.elips(12, y+2, 5, 3.4, SAC); t.cokgen([(13, y), (19, y-k-3), (21, y-k+1), (15, y+4)], SAC)
    t.cizgi(6, y+3, 3, y+6, SAC[1], 2); t.elips(17, y, 2.8, 2.6, SAC); t.dik(19, y, 4, 1, BRONZ[2]); t.px(18, y-1, KIZIL[3]); t.dik(8, 21, 7, 1, (18, 12, 20, 90))

def kurt(t, b, f, kos):
    for x, o in ((7, 0), (10, 2), (16, 3), (19, 5)): a = math.sin(f+o)*2.6 if kos else 0; t.cizgi(x, 17+b, x+a, 22, KURK[1 if o in (2, 5) else 2], 2)
    t.cizgi(6, 13+b, 2, 9+b+math.sin(f), KURK[2], 3); t.elips(12.5, 14.5+b, 7.5, 4, KURK)
    for x in range(8, 17, 2): t.cizgi(x, 11+b, x-1, 8+b, KURK[1+x//2 % 2], 1)
    t.elips(20, 11+b, 4, 3.4, KURK); t.cizgi(18, 8+b, 17, 4+b, KURK[2], 2); t.dik(22, 11+b, 5, 2, KURK[1]); t.px(26, 11+b, CIZGI); t.px(21, 10+b, ZEHIR[3]); t.px(24, 13+b, KEMIK[3]); t.px(22, 13+b, KEMIK[3])

def mantar(t, b, f, kos):
    s = math.sin(f)*1.5 if kos else 0
    t.cizgi(9, 18+b, 8+s, 22, KEMIK[1], 2); t.cizgi(14, 18+b, 15-s, 22, KEMIK[1], 2); t.elips(12, 16+b, 4, 4.5, KEMIK)
    t.elips(12, 9+b, 9, 5.5, KIZIL); t.dik(3, 11+b, 18, 2, KIZIL[0])
    for x, y in ((7, 8), (12, 6), (16, 9), (10, 10)): t.elips(x, y+b, 1.5, 1.2, [KEMIK[3]]*4)
    t.px(12, 15+b, CIZGI); t.px(15, 15+b, CIZGI); t.dik(12, 18+b, 3, 1, CIZGI)

def melez(t, b, f, kos):                                                 # küçük nephilim
    bacak(t, 11.5, 17, 21, f, kos, SOLGUN, 2, 2)
    t.cokgen([(7, 9+b), (17, 9+b), (15, 18+b), (9, 18+b)], SOLGUN); t.dik(8, 16+b, 8, 3, KIZIL[1])
    s = math.sin(f)*2 if kos else 0; t.cizgi(7, 11+b, 5-s, 17+b, SOLGUN[1], 3); t.cizgi(17, 11+b, 19+s, 16+b, SOLGUN[1], 3)
    t.elips(12.5, 5.5+b, 4.4, 4.4, SOLGUN); t.dik(8, 1+b, 8, 3, SAC[1]); t.dik(7, 3+b, 2, 6, SAC[2]); t.px(14, 6+b, KIZIL[3]); t.px(16, 6+b, KIZIL[3])
    t.dik(13, 8+b, 4, 2, KIZIL[2]); t.px(14, 10+b, KIZIL[2]); t.px(13, 8+b, KEMIK[3]); t.px(16, 8+b, KEMIK[3]); t.cizgi(9, 1+b, 8, -2+b, KEMIK[2]); t.cizgi(14, 1+b, 15, -2+b, KEMIK[3])

def ceset(t, b, f, kos):
    s = math.sin(f)*2
    t.elips(9, 18, 7.5, 3.6, SOLGUN); t.cizgi(4, 18, 1, 21+s*.3, SOLGUN[0], 2)
    for x in (6, 9, 12): t.cizgi(x, 15, x+1, 20, KIZIL[1])
    t.cizgi(13, 16, 18, 19-s*.4, SOLGUN[2], 2); t.cizgi(18, 19-s*.4, 22, 20, SOLGUN[1], 2); t.cizgi(12, 19, 17+s, 22, SOLGUN[1], 2)
    t.elips(16, 12+b, 4.2, 4, SOLGUN); t.dik(16, 11+b, 2, 2, CIZGI); t.dik(19, 11+b, 1, 2, CIZGI); t.dik(16, 14+b, 4, 2, KIZIL[0]); t.dik(12, 8+b, 5, 2, SAC[2])

def cirak(t, b, f, kos):
    t.cokgen([(8, 8+b), (16, 8+b), (19, 22), (5, 22)], MOR); t.dik(11, 9+b, 2, 13, HAYAL[1]); [t.px(11, y+b, HAYAL[3]) for y in (11, 14, 17)]
    t.elips(12, 5.5+b, 4.8, 4.8, MOR); t.elips(13.5, 6.5+b, 2.8, 3, [CIZGI]*4); t.px(13, 6+b, HAYAL[3]); t.px(15, 6+b, HAYAL[3]); t.cizgi(9, 2+b, 7, -2+b, BRONZ[2], 2)
    a = f; t.px(20+math.cos(a)*2, 12+b+math.sin(a)*2, HAYAL[3]); t.px(20-math.cos(a)*2, 12+b-math.sin(a)*2, HAYAL[2]); t.px(20, 12+b, KEMIK[3])

def kor(t, b, f, kos):
    for k in range(7): x = 5+k*2.2; u = 5+3*math.sin(f+k*1.9)+(3-abs(3-k))*1.6; t.cizgi(x, 17, x+math.sin(f+k), 16-u, ATES[[1, 2, 1, 3, 2, 1, 2][k]], 2)
    t.elips(12, 16, 7.5, 5.8, ATES, isik=(0, .9)); t.elips(12, 19, 6.5, 3, TAS); t.cizgi(8, 18, 11, 20, ATES[2]); t.cizgi(14, 18, 16, 20, ATES[2])
    t.dik(10, 13, 2, 3, CIZGI); t.dik(15, 13, 2, 3, CIZGI)

def kurbanci(t, b, f, kos):
    bacak(t, 11.5, 18, 21, f, kos, KIL, 2)
    t.cokgen([(7, 9+b), (17, 9+b), (17, 20+b), (6, 20+b)], KIZIL); t.dik(11, 9+b, 3, 11, KIZIL[0]); t.dik(7, 14+b, 10, 1, BRONZ[2])
    t.elips(12.5, 5.5+b, 4.6, 4.6, BRONZ); t.dik(13, 5+b, 2, 2, CIZGI); t.dik(16, 5+b, 1, 2, CIZGI); t.dik(13, 8+b, 4, 1, BRONZ[0])
    t.cizgi(9, 2+b, 5, 0+b, KEMIK[2], 2); t.px(4, -1+b, KEMIK[3]); t.cizgi(16, 2+b, 19, 0+b, KEMIK[3], 2); t.px(20, -1+b, KEMIK[3])

def dusmus(t, b, f, kos):
    k = math.sin(f)*2
    for j in range(4): t.cizgi(9, 10+b, 1+j, 4+j*4+b+k, SAC[2+j % 2], 2); t.cizgi(15, 10+b, 23-j, 4+j*4+b+k, SAC[2+j % 2], 2)
    t.cokgen([(8, 9+b), (16, 9+b), (17, 21), (7, 21)], ramp('474556', '6d6a7a', '9a97a3', 'd0ccd8')); t.dik(9, 14+b, 7, 1, BRONZ[2]); t.cizgi(12, 10+b, 11, 20, TAS[0])
    t.elips(12.5, 5.5+b, 4, 4.4, KEMIK); t.dik(8, 2+b, 8, 2, SAC[2]); t.dik(8, 3+b, 2, 6, SAC[1]); t.px(13, 6+b, ATES[2]); t.px(15, 6+b, ATES[2]); t.px(13, 7+b, KIZIL[2])
    t.cizgi(8, -2+b, 12, -3+b, BRONZ[2]); t.cizgi(14, -2+b, 16, -1+b, BRONZ[1])

GOLG = ramp('221c38', '3f3466', '6a55a0', '9a84d8')
def golge(t, b, f, kos):
    for i in range(14):
        g = 5.5-abs(i-5)*.35; k = math.sin(f+i*.6)*1.2
        for x in range(int(12-g+k), int(13+g+k)):
            if i < 10 or (x*3+i) % 4: t.px(x, 7+i+b, GOLG[2 if x < 11+k else 1])
    t.elips(12, 6+b, 4.6, 4.8, GOLG); t.dik(12, 5+b, 2, 1, ATES[3]); t.dik(15, 5+b, 2, 1, ATES[3]); t.cizgi(6, 12+b, 3, 17+b+math.sin(f), GOLG[2], 2); t.cizgi(17, 12+b, 21, 15+b-math.sin(f), GOLG[3], 2)

# --- v1.0 yaratıkları ---
def kok(t, b, f, kos):                                                    # topraktan çıkmış kök yumruğu
    for x, u, e in ((4, 7, -2), (20, 8, 2), (8, 4, -1), (17, 4, 1)): t.cizgi(12, 21, x, 22-u, KIL[0], 3); t.cizgi(x, 22-u, x+e+math.sin(f+x), 17-u, KIL[1], 2)
    t.elips(12, 21, 9, 2.6, KIL); t.cizgi(12, 20, 11+math.sin(f), 8+b, KIL[2], 6); t.cizgi(10, 19, 9+math.sin(f), 9+b, KIL[3], 1)
    for k in range(5): a = -math.pi*(.08+k*.21); x = 11.5+math.sin(f); t.cizgi(x, 8+b, x+math.cos(a)*7, 7+b+math.sin(a)*7, KIL[1 if k % 2 else 2], 2); t.px(x+math.cos(a)*8, 7+b+math.sin(a)*8, YES[3])
    t.dik(9, 10+b, 2, 2, CIZGI); t.dik(13, 10+b, 2, 2, CIZGI); t.px(10, 10+b, ATES[2]); t.px(14, 10+b, ATES[2]); t.dik(10, 14+b, 4, 1, CIZGI); t.px(6, 13+b, YES[2]); t.px(17, 16+b, YES[2])

def tasci(t, b, f, kos):                                                  # önünde koca bir taş taşıyan
    bacak(t, 10, 18, 22, f, kos, DERI, 3, 3)
    t.cokgen([(4, 8+b), (15, 8+b), (15, 19+b), (5, 19+b)], DERI); t.dik(5, 17+b, 10, 3, KIL[1]); t.dik(5, 17+b, 10, 1, KIL[3])
    t.elips(10, 5+b, 4.2, 4.2, DERI); t.dik(6, 1+b, 8, 2, SAC[1]); t.dik(6, 2+b, 2, 5, SAC[2]); t.px(12, 5+b, ATES[3]); t.px(14, 5+b, CIZGI)
    t.elips(20, 13+b, 6.4, 8.6, TAS); t.cizgi(18, 6+b, 21, 12+b, TAS[0]); t.cizgi(21, 12+b, 19, 17+b, TAS[0]); t.dik(22, 8+b, 2, 2, KIZIL[1]); t.px(17, 8+b, KEMIK[3])
    t.cizgi(8, 11+b, 16, 15+b, DERI[3], 3); t.dik(15, 14+b, 3, 3, DERI[2])

def agci(t, b, f, kos):                                                   # orman örümceği
    for i, (x, y) in enumerate(((2, 10), (1, 15), (4, 21), (26, 10), (27, 15), (24, 21))):
        s = 1 if x > 14 else -1; a = math.sin(f+i*1.3)*(1.6 if kos else .5)
        t.cizgi(14+s*4, 15+b, 14+s*8, y-5+a, KURK[2], 2); t.cizgi(14+s*8, y-5+a, x, y+1, KURK[1], 1)
    t.elips(12, 11+b, 6.4, 5.8, KURK); t.cizgi(12, 7+b, 12, 14+b, KEMIK[2]); t.cizgi(9, 9+b, 15, 12+b, KEMIK[1]); t.cizgi(15, 9+b, 9, 12+b, KEMIK[1])
    t.elips(19, 15+b, 4.4, 3.8, KURK)
    for x, y in ((19, 13), (22, 13), (20, 15), (22, 15)): t.px(x, y+b, KIZIL[3])
    t.cizgi(21, 18+b, 21, 20+b, KEMIK[3]); t.cizgi(23, 17+b, 24, 19+b, KEMIK[3]); t.cizgi(6, 11+b, 2, 8+b+math.sin(f), KEMIK[3])

def emici(t, b, f, kos):                                                  # uzun pelerinli, elinde kan küresi
    t.cokgen([(8, 8+b), (16, 8+b), (20, 22), (4, 22)], KIZIL); t.cokgen([(10, 9+b), (14, 9+b), (15, 22), (9, 22)], SAC)
    t.cokgen([(6, 10+b), (9, 7+b), (6, 1+b), (3, 5+b)], KIZIL); t.cokgen([(18, 10+b), (15, 7+b), (18, 1+b), (21, 5+b)], KIZIL)
    t.elips(12, 5.5+b, 4.2, 4.8, SOLGUN); t.dik(8, 1+b, 8, 2, SAC[2]); t.dik(11, 3+b, 2, 1, SAC[1]); t.dik(10, 5+b, 2, 1, KIZIL[3]); t.dik(14, 5+b, 2, 1, KIZIL[3])
    t.px(11, 9+b, KEMIK[3]); t.px(14, 9+b, KEMIK[3]); t.dik(11, 8+b, 4, 1, KIZIL[2])
    r = 2.6+math.sin(f)*.5; t.cizgi(16, 12+b, 20, 14+b, SOLGUN[1], 2); t.elips(21, 11+b, r, r, ramp('6e1b2a', 'a32c33', 'd1503f', 'ff9a80'))

def yigin(t, b, f, kos):                                                  # birbirine yapışmış bedenler
    s = math.sin(f)*1.4
    t.elips(16, 22, 13, 5.5, SOLGUN); t.elips(15, 15+b, 10, 7, SOLGUN); t.elips(18, 9+b, 6, 5, SOLGUN)
    for x, y, k in ((9, 14, 0), (19, 8, 1), (22, 17, 2), (12, 21, 1)):
        t.elips(x, y+b, 3.4, 3.3, SOLGUN); t.dik(x-1, y-1+b, 1, 2, CIZGI); t.dik(x+1, y-1+b, 1, 2, CIZGI); t.dik(x-1, y+2+b, 3, 1, KIZIL[0]); t.dik(x-2, y-3+b, 5, 1, SAC[1+k % 2])
    t.cizgi(6, 16+b, 1, 11+b+s, SOLGUN[1], 2); t.cizgi(26, 14+b, 30, 8+b-s, SOLGUN[2], 2); t.cizgi(24, 22, 30, 25+s*.4, SOLGUN[1], 2); t.cizgi(7, 23, 2, 26, SOLGUN[0], 2)
    for x, y in ((14, 11), (17, 14), (15, 18), (25, 20)): t.cizgi(x, y+b, x+1, y+3+b, KIZIL[2])

CAM = ramp('2a3a5c', '5a7aa8', '9cc4dc', 'eefaff')
def yansi(t, b, f, kos):                                                  # yüzü ayna olan büyücü
    t.cokgen([(8, 9+b), (16, 9+b), (18+math.sin(f), 22), (6+math.sin(f), 22)], GECE); t.cizgi(12, 10+b, 12, 21, CAM[1]); t.dik(8, 14+b, 8, 1, CAM[2])
    t.elips(12.5, 5.5+b, 5.4, 6, BRONZ); t.elips(12.5, 5.5+b, 4, 4.6, CAM); t.cizgi(10, 7+b, 14, 2+b, CAM[3]); t.cizgi(12, 8+b, 15, 5+b, CAM[3]); t.dik(11, 5+b, 1, 2, CIZGI); t.dik(14, 5+b, 1, 2, CIZGI)
    t.cizgi(7, 11+b, 3, 15+b+math.sin(f), GECE[2], 2); t.cizgi(17, 11+b, 21, 14+b-math.sin(f), GECE[3], 2)
    for x, y in ((3, 16), (21, 15)): t.cokgen([(x-1, y+1+b), (x+1, y-2+b), (x+2, y+2+b)], CAM)

def davulcu(t, b, f, kos):                                                # Baal'in davulu
    bacak(t, 10, 18, 21, f, kos, KIL, 2)
    t.cokgen([(5, 9+b), (14, 9+b), (14, 19+b), (5, 19+b)], KIZIL); t.dik(5, 15+b, 9, 1, BRONZ[2])
    t.elips(10, 5+b, 4.3, 4.4, BRONZ); t.dik(11, 4+b, 1, 2, CIZGI); t.dik(13, 4+b, 1, 2, CIZGI); t.cizgi(7, 2+b, 4, -1+b, KEMIK[3], 2); t.cizgi(13, 1+b, 15, -2+b, KEMIK[3], 2)
    t.cokgen([(12, 13+b), (22, 13+b), (20, 21+b), (14, 21+b)], KIL); t.elips(17, 13+b, 5.6, 2.2, [KEMIK[1], KEMIK[2], KEMIK[3], KEMIK[3]]); t.cizgi(13, 15+b, 16, 20+b, BRONZ[2]); t.cizgi(21, 15+b, 18, 20+b, BRONZ[2])
    v = math.sin(f*2)*3; t.cizgi(8, 11+b, 13, 8+b+v, DERI[2], 2); t.cizgi(13, 8+b+v, 17, 10+b+v*.6, KEMIK[3]); t.cizgi(14, 11+b, 19, 7+b-v, DERI[1], 2); t.cizgi(19, 7+b-v, 20, 11+b-v*.6, KEMIK[3])

def kanat(t, b, f, kos):                                                  # bir kanadı kırık düşmüş melek
    k = math.sin(f)*2
    for j in range(6): t.cizgi(13, 10+b, 2+j*.8, 0+j*4+b+k, [KEMIK[3], KEMIK[2]][j % 2], 2)
    t.cizgi(17, 10+b, 23, 6+b, KEMIK[2], 2); t.cizgi(23, 6+b, 26, 13+b, KEMIK[1], 2); t.cizgi(22, 8+b, 23, 15+b, KEMIK[2]); t.px(24, 6+b, KIZIL[3]); t.px(23, 5+b, KIZIL[2])
    t.cokgen([(11, 9+b), (19, 9+b), (20+k*.4, 22), (10+k*.4, 22)], GECE); t.dik(12, 14+b, 7, 1, BRONZ[3]); t.cizgi(15, 10+b, 14, 21, GECE[3])
    t.elips(15.5, 5.5+b, 4, 4.4, SOLGUN); t.dik(11, 1+b, 9, 3, KEMIK[2]); t.dik(11, 3+b, 2, 7, KEMIK[1]); t.dik(15, 5+b, 4, 2, CIZGI); t.px(16, 6+b, MOR[3]); t.px(18, 6+b, MOR[3])

BRONZ_IS = ramp('17191a', '2e302c', '54503e', '8f7d4a')                     # yanmış tunç
KEFEN = ramp('4b4037', '7c6c58', 'ad9c7e', 'd8c9a6')
def taslayan(t, b, f, kos):                                               # yüzünü örtmüş köylü, elinde kaldırılmış taş
    bacak(t, 11, 18, 21, f, kos, KIL, 2)
    t.cokgen([(7, 9+b), (15, 9+b), (17, 20+b), (5, 20+b)], KEFEN); t.dik(7, 14+b, 9, 1, KIL[1]); t.cizgi(9, 15+b, 8, 20+b, KEFEN[0]); t.cizgi(13, 15+b, 14, 20+b, KEFEN[0])
    t.elips(11.5, 5.5+b, 4.6, 4.6, KEFEN); t.dik(10, 5+b, 6, 2, CIZGI); t.px(12, 5+b, ATES[2]); t.px(14, 5+b, ATES[2]); t.dik(7, 7+b, 3, 5, KEFEN[1])
    s = math.sin(f)*1.4
    t.cizgi(15, 11+b, 19, 7+b+s, KIL[2], 2); t.elips(20, 3.5+b+s, 3.4, 3, TAS); t.px(19, 3+b+s, TAS[0]); t.px(20, 4+b+s, TAS[0])
    t.cizgi(7, 11+b, 5, 16+b-s*.5, KIL[1], 2); t.elips(4.6, 17+b-s*.5, 2.2, 2, TAS)

def tasbebek(t, b, f, kos):                                               # taştan kundak; kımıldayınca çatlakları ışır
    s = math.sin(f)*(1.4 if kos else .4)
    t.cokgen([(5, 15+s), (13, 12+s), (19, 15), (18, 21), (8, 22)], TAS)
    for x in (8, 12): t.cizgi(x, 14+s, x+3, 21, KEFEN[2], 2)
    t.elips(17.5, 13+b*.5, 4.6, 4.4, TAS); t.elips(18, 13.5+b*.5, 3, 3, [TAS[1], TAS[2], TAS[3], TAS[3]])
    t.dik(17, 12+round(b*.5), 1, 2, CIZGI); t.dik(20, 12+round(b*.5), 1, 2, CIZGI); t.dik(18, 15+round(b*.5), 2, 1, CIZGI)
    t.cizgi(13, 9+b*.5, 15, 12+b*.5, CIZGI); t.px(10, 17, ATES[2]); t.px(11, 18, ATES[1]); t.px(14, 9+b*.5, ATES[1])
    if kos: t.cizgi(6, 20, 3-s, 21, TAS[2], 2); t.cizgi(16, 20, 20+s, 22, TAS[1], 2)

def putparca(t, b, f, kos):                                               # Baal'in yanmış başının yarısı; ağzı hâlâ kor
    t.elips(14, 21, 12, 5, TAS)
    for x, y in ((4, 22), (22, 23), (10, 24)): t.elips(x, y, 2.4, 2, BRONZ_IS)
    t.cokgen([(6, 8), (19, 6), (23, 13), (22, 22), (7, 23), (4, 15)], BRONZ_IS)
    t.cizgi(18, 7, 23, 3, KEMIK[1], 3); t.cizgi(23.4, 3, 23.4, -2, KEMIK[2], 2); t.cizgi(6, 9, 3, 6, KEMIK[0], 3)          # biri kırık boynuz
    t.dik(15, 10, 5, 3, CIZGI); t.dik(16, 11, 3, 1, ATES[2]); t.px(17, 11, ATES[3]); t.dik(7, 11, 4, 2, CIZGI)
    a = 1.4+abs(math.sin(f))*1.5
    t.elips(15, 18, 5.6, 2+a*.6, [CIZGI]*4); t.elips(15, 18.4, 4.2, a, ATES, isik=(0, .9))
    t.cizgi(9, 8, 12, 14, CIZGI); t.cizgi(12, 14, 9, 19, CIZGI); t.px(11, 13, ATES[1]); t.px(10, 17, ATES[1])

def engel():                                                              # pusu odasının kapısını tutan dikenler
    k = []
    for i in range(3):
        t = Tuval(16, 28, 4)
        for x, u, e in ((3, 17, 1), (8, 23, -1), (13, 18, 1)):
            u += i*2-2; t.cizgi(x, 26, x+e*2, 26-u*.5, GECE[2], 3); t.cizgi(x+e*2, 26-u*.5, x, 26-u, GECE[3], 2); t.px(x, 25-u, MOR[3]); t.px(x+e*2, 26-u*.5, MOR[2])
        t.dik(0, 25, 16, 3, GECE[1]); t.cizgile(); k.append(t)
    serit('engel', k)

# ---------- bosslar 72x72: 0-3 salınım, 4 hazırlık, 5 vuruş ----------
def bosslar():
    def kare(ciz):
        k = []
        for i in range(6):
            t = Tuval(72, 80, 8); b = [0, 1, 2, 1, -1, 3][i]; kol = 0 if i < 4 else (1 if i == 4 else -1)
            ciz(t, b, kol, i); k.append(t)
        return k
    SOLUK = ramp('4a3038', '7d5a5c', 'b08f86', 'dcc3b2')
    def nephilim(t, b, kol, i):                                        # dev, soluk, ağzı kanlı; göğsünde annesinin ahı
        t.cokgen([(24, 50), (36, 50), (35, 66), (23, 66)], SOLUK); t.dik(20, 66, 14, 3, SOLUK[1]); t.dik(20, 66, 14, 1, SOLUK[2])
        t.cokgen([(18, 28+b), (36, 25+b), (36, 54+b), (23, 54+b)], SOLUK)
        for j in range(4): t.cizgi(25, 37+j*4+b, 33, 39+j*4+b, SOLUK[0])                    # kaburgalar
        t.cokgen([(21, 50+b), (36, 50+b), (36, 63+b), (31, 58+b), (27, 64+b), (23, 58+b)], KIZIL)
        t.dik(21, 48+b, 15, 3, KIL[1]); [t.elips(x, 50+b, 2, 2.2, KEMIK) for x in (24, 30, 35)]   # kafatası kuşağı
        t.elips(18, 30+b, 8, 7.5, SOLUK)
        for x in (12, 16, 20): t.cizgi(x, 26+b, x-2, 20+b, KEMIK[3], 2)                       # omuz kemikleri
        ey = 50+b if kol == 0 else (14+b if kol == 1 else 56+b)
        t.cizgi(14, 34+b, 9, (34+ey)/2, SOLUK[2], 8); t.cizgi(9, (34+ey)/2, 12, ey, SOLUK[1], 7)
        t.elips(12, ey, 5.5, 5, KIZIL); [t.cizgi(9+k*2, ey, 8+k*2.4, ey+(8 if kol != 1 else -8), KEMIK[3], 1) for k in range(4)]
        t.elips(35.5, 19+b, 10, 10.5, SOLUK)
        for j in range(6): t.cizgi(27+j*1.6, 11+b+abs(j-3), 22+j*1.3, 26+b+j % 3*4, SAC[1+j % 2], 2)
        t.dik(27, 9+b, 9, 4, SAC[1]); t.dik(28, 17+b, 6, 4, CIZGI); t.dik(30, 18+b, 3, 2, ATES[1]); t.px(31, 18+b, ATES[3])
        t.dik(34, 20+b, 2, 3, SOLUK[0]); a = 6 if kol else 4
        t.dik(29, 25+b, 7, a, KIZIL[0]); [t.dik(x, 25+b, 1, 3, KEMIK[3]) for x in (30, 33)]
        t.dik(31, 25+b+a, 2, 5, KIZIL[2]); t.dik(34, 25+b+a, 2, 9, KIZIL[2]); t.dik(32, 38+b, 1, 6, KIZIL[1])
        t.cizgi(30, 10+b, 25, 3+b, KEMIK[2], 3); t.cizgi(25, 3+b, 26, -3+b, KEMIK[3], 2)
    def baal(t, b, kol, i):                                            # tunç boğa put; karnı yanan ocak
        t.cokgen([(16, 60), (36, 60), (36, 69), (13, 69)], TAS); [t.dik(x, 63, 3, 2, TAS[0]) for x in (18, 24, 30)]
        t.cokgen([(19, 30+b), (36, 28+b), (36, 61), (18, 61)], BRONZ)
        for j in range(5): t.dik(19, 34+j*6+b, 17, 1, BRONZ[0])
        t.elips(35.5, 47+b, 9.5, 10, [CIZGI]*4); g = [5, 6.5, 7.5, 6][i % 4]+(1.5 if kol else 0)
        t.elips(35.5, 49+b, g, g, ATES, isik=(0, .9)); [t.dik(x, 38+b, 1, 19, BRONZ[1]) for x in (29, 33)]
        t.elips(17, 33+b, 7.5, 7, BRONZ); t.dik(12, 31+b, 9, 2, LAPIS[2])
        ey = 47+b if kol == 0 else (12+b if kol == 1 else 42+b); ex = 17 if kol == 0 else (13 if kol == 1 else 8)
        t.cizgi(15, 36+b, 10, (36+ey)/2+2, BRONZ[1], 7); t.cizgi(10, (36+ey)/2+2, ex, ey, BRONZ[2], 6); t.elips(ex, ey, 4.5, 4, BRONZ)
        if kol: t.elips(ex, ey-6, 3.5, 4.5, ATES, isik=(0, .9))
        t.elips(35.5, 19+b, 10.5, 10, BRONZ); t.elips(35.5, 27+b, 7, 5.5, BRONZ)
        t.dik(27, 17+b, 6, 3, CIZGI); t.dik(29, 17+b, 3, 2, ATES[3]); t.px(31, 18+b, ATES[1])
        t.dik(31, 27+b, 2, 2, CIZGI); t.cizgi(32, 31+b, 35, 32+b, BRONZ[3]); t.elips(35.5, 33+b, 2.5, 3, KIZIL)
        t.elips(24, 18+b, 3.5, 2.4, BRONZ)
        t.cizgi(28, 12+b, 19, 9+b, KEMIK[1], 5); t.cizgi(19, 9+b, 15, 2+b, KEMIK[2], 4); t.cizgi(15, 2+b, 18, -5+b, KEMIK[3], 2)
        t.dik(33, 9+b, 3, 7, LAPIS[2]); t.dik(34, 11+b, 2, 3, LAPIS[3])
    def lucifer(t, b, kol, i):                                         # sürgün: kararan altı kanat, kırık hale, alaycı gülüş
        ka = {0: 0, 1: -8, -1: 7}[kol]
        for kat, (y0, n, uz) in enumerate(((50, 5, 14), (40, 6, 26), (30, 8, 31))):
            for j in range(n):
                x2 = 33-uz+j*uz/n*.8; y2 = y0-18+j*7+ka*(kat+1)/3+math.sin(i+j)
                t.cizgi(31, y0+b, x2, y2+b, [SAC, GECE, GECE][kat][1+j % 2+(1 if kat == 2 else 0)], 4); t.px(x2, y2+b, [KIZIL[2], KIZIL[3], KEMIK[3]][kat]); t.px(x2+1, y2+b, KIZIL[2])
        t.cokgen([(28, 32+b), (36, 31+b), (36, 69), (22, 69), (27, 50+b)], ramp('2a1a30', '4a2438', '7a2f3c', 'b5493f'))
        t.cokgen([(29, 31+b), (36, 31+b), (36, 48+b), (30, 48+b)], ramp('2b2936', '55505e', '8f8a98', 'd8d2d8'))
        t.dik(28, 47+b, 8, 2, BRONZ[2]); t.dik(34, 46+b, 2, 4, BRONZ[3]); [t.cizgi(24+k*4, 54+b, 23+k*4, 68, BRONZ[1]) for k in range(3)]
        t.elips(28, 34+b, 4.2, 3.8, BRONZ)
        ey = 46+b if kol == 0 else (13+b if kol == 1 else 40+b); ex = 21 if kol == 0 else (17 if kol == 1 else 11)
        t.cizgi(27, 36+b, 21, 40+b if kol != 1 else 30+b, KEMIK[1], 3); t.cizgi(21, 40+b if kol != 1 else 30+b, ex, ey, KEMIK[2], 3)
        if kol: t.elips(ex, ey-3, 3.4, 3.4, ATES)
        t.elips(35.5, 20+b, 7, 8.5, KEMIK); t.dik(33, 27+b, 3, 4, KEMIK[1])
        t.dik(27, 12+b, 9, 4, BRONZ[2]); t.dik(29, 11+b, 7, 2, BRONZ[3]); t.cizgi(28, 13+b, 26, 29+b, BRONZ[1], 3); t.cizgi(28, 14+b, 27, 27+b, BRONZ[2], 1)
        t.dik(30, 18+b, 4, 1, CIZGI); t.dik(30, 19+b, 3, 2, ATES[2]); t.px(31, 19+b, ATES[3]); t.cizgi(32, 25+b, 35, 26+b, KIZIL[1]); t.px(31, 24+b, KIZIL[1])
        for j in range(9):                                              # kırık hale
            if j < 3: a = math.pi*.5+j*math.pi/8; t.cizgi(35.5+math.cos(a)*13, 13+b-math.sin(a)*13, 35.5+math.cos(a+.3)*13, 13+b-math.sin(a+.3)*13, BRONZ[3], 2)
    YILAN = ramp('16281f', '2a5238', '4f8a4a', 'a9cf6a')
    def fisilti(t, b, kol, i):                                         # yılan gövdeli, insan maskeli ayartıcı; göğsünde yasak meyve
        s = math.sin(i*1.6)
        t.cizgi(16, 62, 8+s, 54, YILAN[1], 5); t.cizgi(8+s, 54, 6+s*2, 45, YILAN[2], 3); t.px(6+s*2, 43, KEMIK[3])
        for y, rx, ry in ((62, 25, 7.5), (54, 20, 7.5), (46, 14, 7)):
            t.elips(35.5, y+b*.4, rx, ry, YILAN)
            for x in range(int(36-rx)+3, 36, 5): t.cizgi(x, y-2+b*.4, x+2, y+3+b*.4, YILAN[0]); t.px(x+2, y-1+b*.4, YILAN[3])
        t.cokgen([(29, 20+b), (36, 20+b), (36, 48+b), (28, 48+b)], YILAN)
        a = {0: 0, 1: 7, -1: -3}[kol]
        for j in range(5): t.cizgi(28, 26+b+j*2, 14-a+j*2, 10+b+j*8-a*.6, GECE[1+j % 2], 3); t.px(14-a+j*2, 10+b+j*8-a*.6, KEMIK[2])   # kararan tüyler
        t.cokgen([(36, 5+b), (27, 8+b), (20-a*.6, 21+b), (25, 35+b), (36, 41+b)], YILAN)
        for j in range(5): t.cizgi(24-a*.3+j, 17+j*4+b, 29, 19+j*4+b, YILAN[0])
        t.elips(35.5, 20+b, 6.5, 8.5, KEMIK); t.dik(30, 17+b, 4, 1, CIZGI); t.dik(30, 18+b, 4, 2, ATES[2]); t.px(32, 18+b, ATES[3])
        t.cizgi(31, 24+b, 36, 26+b, KIZIL[1]); t.dik(35, 27+b, 1, 5 if kol else 3, KIZIL[2]); t.dik(34, 8+b, 2, 5, BRONZ[3])
        t.elips(35.5, 37+b, 4, 4, KIZIL); t.px(35, 32+b, YILAN[3])
    def kayin(t, b, kol, i):                                           # ilk katil: post giymiş çiftçi, elinde kanlı taş, alnında iz
        T = ramp('5a3326', '8a5238', 'b87a52', 'dca878')
        t.cokgen([(26, 50), (35, 50), (34, 66), (25, 66)], T); t.dik(22, 66, 12, 3, KIL[1]); t.dik(22, 66, 12, 1, KIL[2])
        t.cokgen([(22, 29+b), (36, 27+b), (36, 54+b), (25, 54+b)], T)
        t.cokgen([(20, 28+b), (30, 26+b), (36, 40+b), (36, 60+b), (31, 56+b), (27, 61+b), (22, 55+b)], KIL)
        for j in range(7): t.cizgi(22+j*2, 30+j*3+b, 21+j*2, 35+j*3+b, KIL[0])
        t.dik(23, 48+b, 13, 2, KEMIK[1]); t.elips(20, 31+b, 6.5, 6, KIL)
        ty = {0: 53, 1: 0, -1: 58}[kol]+b
        t.cizgi(19, 32+b, 14 if kol != 1 else 17, 42+b if kol != 1 else 20+b, T[2], 6); t.cizgi(14 if kol != 1 else 17, 42+b if kol != 1 else 20+b, 24, ty, T[1], 5)
        t.elips(35.5, 21+b, 7.5, 8.5, T); t.cokgen([(28, 24+b), (36, 26+b), (36, 36+b), (32, 33+b)], SAC)
        for j in range(5): t.cizgi(28+j*2, 12+b, 26+j*1.6, 20+b+j % 2*4, SAC[1+j % 2], 2)
        t.dik(29, 11+b, 7, 3, SAC[1]); t.dik(30, 20+b, 4, 1, CIZGI); t.dik(31, 21+b, 2, 2, ATES[2]); t.cizgi(35, 14+b, 33, 18+b, ATES[2]); t.px(35, 16+b, ATES[3])
        t.elips(35.5, ty, 14, 9.5, TAS); t.cizgi(26, ty-3, 31, ty+3, TAS[0]); t.cizgi(31, ty+3, 30, ty+7, TAS[0])
        for x, u in ((28, 4), (31, 7), (34, 5)): t.dik(x, ty+2, 2, u, KIZIL[2])
        t.elips(24, ty, 3, 3, T)
    def canavar(t, b, kol, i):                                         # ormandaki av: üç çift göz, geyik boynuzu, dört pençe
        K = ramp('17161c', '2c2a2b', '4b4438', '7a6c4c'); b2 = b if kol != 1 else 5
        t.elips(35.5, 38+b2, 25, 17, K)
        for j in range(9): t.cizgi(12+j*2.8, 34+b2-abs(4-j)*-.8-10, 9+j*2.9, 22+b2+abs(3-j)*1.5, K[1+j % 3], 3)
        for j in range(14): t.cizgi(13+j*1.7, 34+j*5 % 17+b2, 11+j*1.7, 40+j*5 % 17+b2, K[j % 2*2])
        px = {0: 14, 1: 10, -1: 20}[kol]; py = {0: 65, 1: 62, -1: 67}[kol]
        t.cizgi(17, 44+b2, px, 55, K[2], 9); t.cizgi(px, 55, px+1, py, K[1], 8); t.elips(px+1, py, 6, 3.6, K)
        for k in range(4): t.cizgi(px-4+k*3, py+1, px-5+k*3, py+5, KEMIK[3])
        t.cizgi(28, 50+b2, 27, 64, K[0], 6)
        hy = 41+b2
        t.elips(35.5, hy, 13, 12, K); t.cokgen([(24, hy-6), (19, hy-14), (29, hy-10)], K)
        for y, x in ((-6, 28), (-1, 26), (-3, 32)): t.dik(x, hy+y, 3, 2, CIZGI); t.dik(x+1, hy+y, 2, 2, ZEHIR[3]); t.px(x+2, hy+y, ATES[3])
        a = 9 if kol else 5
        t.cokgen([(26, hy+4), (36, hy+2), (36, hy+4+a), (29, hy+3+a)], KIZIL[0])
        for x in (27, 30, 33): t.cizgi(x, hy+4, x+.5, hy+7, KEMIK[3], 1); t.cizgi(x+1, hy+3+a, x+1, hy+1+a, KEMIK[2], 1)
        t.cizgi(30, hy-10, 24, hy-22, KEMIK[1], 3); t.cizgi(24, hy-22, 25, hy-33, KEMIK[2], 2); t.cizgi(24, hy-22, 16, hy-29, KEMIK[2], 2); t.cizgi(27, hy-16, 18, hy-19, KEMIK[1], 2); t.px(25, hy-34, KEMIK[3]); t.px(16, hy-30, KEMIK[3])
    def kule(t, b, kol, i):                                            # insan cesetlerinden dikilmiş, feryat eden kule
        r = random.Random(3); s = b*.5
        t.cokgen([(24, 8+s), (36, 5+s), (36, 69), (11, 69)], SOLUK)
        for j in range(46):                                             # iç içe geçmiş kollar, bacaklar
            y = r.uniform(12, 67); x = r.uniform(24-(y-8)*.2, 35); a = r.uniform(-.6, .6)+(0 if r.random() < .7 else 1.5); u = r.uniform(5, 10)
            t.cizgi(x, y+s, min(36, x+math.cos(a)*u), y+s+math.sin(a)*u, SOLUK[r.choice([0, 1, 2, 3])], 2)
        for x, y in ((16, 62), (26, 64), (20, 51), (31, 56), (24, 41), (23, 27), (30, 17), (34, 66)):
            t.elips(x, y+s, 3.6, 3.8, KEMIK); t.dik(x-2, y+s, 1, 2, CIZGI); t.dik(x+1, y+s, 1, 2, CIZGI); t.dik(x-1, y+3+s, 2, 1, CIZGI)
        g = 3 if kol else 0                                             # ortadaki büyük ağız
        t.elips(35.5, 37+s, 9+g*.4, 9+g, [CIZGI]*4); t.elips(35.5, 40+s, 6, 5+g, KIZIL, isik=(0, .9))
        for k in range(3): t.cizgi(28+k*3, 30-k+s-g*.6, 29+k*3, 34-k+s-g*.6, KEMIK[3], 2)
        t.dik(28, 22+s, 5, 3, CIZGI); t.dik(29, 22+s, 3, 2, ATES[2]); t.px(30, 22+s, ATES[3])
        for y0, uz in ((24, 13), (40, 15), (54, 13)):                   # uzanan kollar
            x0 = 24-(y0-8)*.2; dy = {0: math.sin(i+y0)*2+3, 1: -13, -1: 10}[kol]
            t.cizgi(x0+2, y0+s, x0-uz*.5, y0+dy*.4+s, SOLUK[2], 4); t.cizgi(x0-uz*.5, y0+dy*.4+s, x0-uz, y0+dy+s, SOLUK[1], 3)
            for k in range(3): t.cizgi(x0-uz, y0+dy+s, x0-uz-3, y0+dy+s-2+k*2, SOLUK[3])
        for x, u in ((25, 9), (29, 5), (33, 11)): t.cizgi(x, 9+s, x-1, 9-u+s, TAS[2], 2); t.px(x-1, 8-u+s, TAS[3])
        t.elips(33, 0+s, 2.8, 3, KEMIK); t.dik(19, 69, 17, 1, KIZIL[1])
    def azazel(t, b, kol, i):                                          # büyüyü öğreten gözcü: koç boynuzları, zincirli kanat, dönen rünler
        M = ramp('231a45', '41308a', '6f55c8', 'b9a2ff'); s = math.sin(i*1.5)
        for j in range(7):
            x2, y2 = 7+j*2.4+(-3 if kol == 1 else 0), 14+j*8+b-(5 if kol == 1 else 0); t.cizgi(29, 32+b, x2, y2, GECE[1+j % 2], 4); t.px(x2, y2, M[3])
        for j in range(6): t.dik(11+j*3, 40+b+j % 2, 2, 1, TAS[3])
        t.cokgen([(27, 30+b), (36, 28+b), (36, 69), (19, 69), (25, 48+b)], ramp('1a1836', '2a2a5c', '43459a', '6d78cc'))
        t.cokgen([(32, 30+b), (36, 30+b), (36, 69), (30, 69)], M)
        for y in (40, 47, 54, 61): t.dik(34, y+b, 2, 3, HAYAL[3]); t.dik(33, y+1+b, 1, 1, HAYAL[2])
        t.cizgi(21, 68, 35, 68, BRONZ[2]); t.elips(27, 33+b, 5, 4.4, BRONZ)
        ey = {0: 46, 1: 16, -1: 38}[kol]+b; ex = {0: 20, 1: 15, -1: 11}[kol]
        t.cizgi(26, 35+b, 20, 40+b if kol != 1 else 28+b, M[1], 5); t.cizgi(20, 40+b if kol != 1 else 28+b, ex, ey, KEMIK[1], 3)
        for k in range(8): a = k*math.pi/4+i*.4; t.px(ex+math.cos(a)*6, ey-1+math.sin(a)*6, HAYAL[3] if k % 2 else HAYAL[2])          # rün halkası
        t.elips(ex, ey-1, 2.6+(1.4 if kol else 0), 2.6+(1.4 if kol else 0), HAYAL)
        t.elips(35.5, 20+b, 7, 8, KEMIK); t.cokgen([(31, 23+b), (36, 23+b), (36, 34+b), (34, 32+b)], KEMIK)
        t.dik(29, 18+b, 5, 1, CIZGI); t.dik(30, 19+b, 3, 2, HAYAL[3]); t.dik(28, 10+b, 8, 4, M[1]); t.dik(28, 13+b, 8, 1, BRONZ[3]); t.px(34, 27+b, CIZGI)
        for k in range(11): a = 1.9+k*.42; q = 9.5-k*.55; t.elips(23+math.cos(a)*q*.8, 15+b-math.sin(a)*q, 2.4-k*.1, 2.4-k*.1, BRONZ if k % 3 else KEMIK)   # kıvrık boynuz
    def baba(t, b, kol, i):                                            # oğluna ilk taşı atan: is içinde cübbe, kucağında kundaklı taş
        T = ramp('4a2a22', '7a4a36', 'a86e4e', 'd09a70'); C = ramp('1c1a1b', '35302e', '544a43', '786a5c')
        t.cokgen([(24, 46), (36, 44), (36, 69), (17, 69)], C)
        for k in range(4): t.cizgi(22+k*4, 50, 19+k*5, 68, C[0])
        for x in range(18, 36, 4): t.px(x, 67, ATES[1]); t.px(x+1, 68, KIZIL[1])                                    # eteği hâlâ için için yanar
        t.cokgen([(20, 28+b), (36, 26+b), (36, 54+b), (22, 54+b)], C); t.cokgen([(30, 28+b), (36, 28+b), (36, 48+b), (33, 48+b)], KIZIL)
        t.dik(21, 50+b, 15, 3, KIL[1]); t.dik(21, 50+b, 15, 1, KIL[3]); t.dik(33, 49+b, 3, 5, BRONZ[2])
        t.elips(19, 31+b, 7, 6.5, C); t.cokgen([(12, 29+b), (24, 25+b), (25, 30+b), (13, 35+b)], KEFEN)              # omzunda kefen bezi
        ey = {0: 52, 1: 3, -1: 57}[kol]+b; ex = {0: 13, 1: 16, -1: 9}[kol]; dy = {0: 42, 1: 18, -1: 44}[kol]+b
        t.cizgi(17, 34+b, 11, dy, T[1], 7); t.cizgi(11, dy, ex, ey, T[2], 6)
        t.elips(ex, ey+(2 if kol != 1 else -4), 8, 7, TAS); t.cizgi(ex-3, ey, ex+1, ey+5, TAS[0]); t.dik(ex+2, ey+1, 3, 2, KIZIL[2]); t.elips(ex, ey+(-1 if kol != 1 else 2), 3, 2.4, T)
        t.elips(35.5, 17+b, 8, 9.5, T); t.cokgen([(27, 20+b), (36, 23+b), (36, 41+b), (32, 36+b), (28, 30+b)], ramp('57525a', '85808a', 'b3aeb4', 'dcd8da'))   # ak sakal
        for j in range(4): t.cizgi(29+j*2, 24+b, 30+j*1.6, 33+j*2+b, h('85808a'))
        t.cokgen([(26, 6+b), (36, 3+b), (36, 13+b), (26, 15+b)], KEFEN); t.dik(26, 12+b, 10, 3, KIZIL[1]); t.dik(25, 14+b, 3, 14, KEFEN[1])
        t.dik(30, 17+b, 4, 1, CIZGI); t.dik(30, 18+b, 4, 2, CIZGI); t.dik(31, 18+b, 2, 2, ATES[1] if kol else BRONZ[3]); t.cizgi(29, 15+b, 34, 17+b, C[0], 2)
        t.dik(33, 27+b, 3, 3 if kol else 1, CIZGI)
    def baba_kucak(t, b):                                              # simetrik kollar arasında kundaktaki taş bebek
        t.cokgen([(25, 46+b), (30, 38+b), (42, 38+b), (47, 46+b), (42, 54+b), (30, 54+b)], KEFEN)
        t.elips(36, 45+b, 5, 5.4, TAS); t.dik(33, 44+b, 2, 2, CIZGI); t.dik(37, 44+b, 2, 2, CIZGI); t.dik(35, 48+b, 2, 1, CIZGI); t.cizgi(27, 50+b, 45, 41+b, KIZIL[1]); t.cizgi(29, 53+b, 46, 48+b, KIZIL[1])
    for ad, c in (('baba', baba), ('nephilim', nephilim), ('baal', baal), ('lucifer', lucifer), ('fisilti', fisilti), ('kayin', kayin), ('canavar', canavar), ('kule', kule), ('azazel', azazel)):
        k = kare(c)
        for i, t in enumerate(k):
            t.ayna()
            if ad == 'baba' and i < 4: baba_kucak(t, [0, 1, 2, 1][i])
            t.cizgile()
        serit('boss_'+ad, k)

# ---------- silahlar: sağa bakar, kabza solda; 40x16 ----------
def silahlar():
    k = []
    t = Tuval(40, 16)                                                 # orak kılıç (sappara)
    t.dik(3, 8, 6, 2, KIL[1]); t.dik(9, 7, 1, 4, BRONZ[1]); t.cizgi(10, 8, 14, 8, BRONZ[2], 2)
    for i in range(26):
        a = math.pi+i/25*math.pi*.98; x, y = 21+math.cos(a)*7, 8.5+math.sin(a)*6
        t.px(x, y, BRONZ[3]); t.px(x, y+1, BRONZ[2]); t.px(x, y+2, BRONZ[1])
    k.append(t)
    t = Tuval(40, 16); t.dik(1, 8, 28, 1, KIL[2]); t.dik(1, 9, 28, 1, KIL[0]); t.dik(26, 7, 3, 4, KIZIL[2])   # mızrak
    t.cokgen([(29, 6), (33, 6), (39, 8.6), (33, 11), (29, 11)], BRONZ); t.dik(30, 8, 8, 1, BRONZ[3]); k.append(t)
    t = Tuval(40, 16); t.dik(2, 8, 16, 1, KIL[2]); t.dik(2, 9, 16, 1, KIL[0]); t.elips(21, 8.5, 5.5, 5.5, TAS)   # gürz
    t.dik(15, 6, 2, 6, BRONZ[2]); t.dik(26, 6, 2, 6, BRONZ[2]); t.dik(20, 1, 3, 2, BRONZ[3]); t.dik(20, 14, 3, 2, BRONZ[1]); k.append(t)
    t = Tuval(40, 16); t.dik(3, 8, 5, 2, KIL[1]); t.dik(8, 6, 1, 6, KEMIK[1]); t.cokgen([(9, 7), (20, 7), (24, 9), (20, 10), (9, 10)], TAS); t.dik(9, 7, 11, 1, KEMIK[3]); k.append(t)  # paslı kılıç
    t = Tuval(40, 16)                                                 # yay
    for i in range(30):
        a = -1.2+i/29*2.4; t.px(2+math.cos(a)*9, 8+math.sin(a)*7.5, KIL[2]); t.px(3+math.cos(a)*9, 8+math.sin(a)*7.5, KIL[1])
    t.cizgi(5, 1, 5, 15, KEMIK[2]); k.append(t)
    t = Tuval(40, 16); t.dik(3, 8, 18, 2, SAC[2]); t.elips(23, 8.5, 3.2, 3.2, LAPIS); t.dik(18, 5, 2, 7, BRONZ[2]); k.append(t)   # asa
    t = Tuval(40, 16); t.dik(2, 7, 16, 3, KIL[1]); t.dik(2, 7, 16, 1, KIL[2]); t.cokgen([(16, 1), (24, 1), (26, 8), (24, 15), (16, 15), (18, 8)], TAS); t.dik(24, 2, 1, 12, KEMIK[3]); k.append(t)  # balta
    DEMIR = ramp('35343f', '6a6875', 'a5a2ad', 'e4e2e6')
    def kilic(uz, gen, r, kabza=BRONZ, kan=None):
        t = Tuval(40, 16); t.dik(2, 7, 6, 2, KIL[1]); t.px(1, 7, kabza[3]); t.px(1, 8, kabza[2]); t.dik(8, 8-gen, 2, gen*2, kabza[2]); t.dik(8, 8-gen, 1, gen*2, kabza[3])
        u = gen//2+1; t.cokgen([(10, 8-u), (10+uz-4, 8-u), (10+uz, 8), (10+uz-4, 8+u), (10, 8+u)], [r[1]]*4); t.dik(10, 8-u, uz-4, 1, r[3]); t.dik(10, 8, uz-3, max(1, u-1), r[2])
        if kan: t.dik(10+uz//2, 8-u, uz//3, 1, kan[3]); t.dik(10+uz//2+2, 8, uz//4, 1, kan[2])
        return t
    k.append(kilic(20, 4, DEMIR)); k.append(kilic(11, 3, DEMIR, KEMIK))                    # 7 kılıç, 8 hançer
    t = Tuval(40, 16); t.dik(1, 7, 27, 2, KIL[1]); t.dik(1, 7, 27, 1, KIL[2])                # 9 çifte balta
    t.cokgen([(20, 7), (18, 1), (24, 0), (30, 1), (28, 7)], DEMIR); t.cokgen([(20, 9), (28, 9), (30, 15), (24, 16), (18, 15)], DEMIR); t.dik(19, 0, 10, 1, DEMIR[3]); t.dik(22, 6, 4, 4, BRONZ[2]); k.append(t)
    k.append(kilic(28, 6, DEMIR))                                                           # 10 büyük kılıç
    t = Tuval(40, 16); t.dik(1, 11, 30, 2, SAC[2]); t.dik(1, 11, 30, 1, SAC[3])               # 11 tırpan
    for i in range(30): a = -.15+i/29*1.75; [t.px(27+math.cos(a)*9, 11-math.sin(a)*(9+d)+d*.4, DEMIR[3-d]) for d in range(3)]
    t.dik(28, 9, 3, 5, BRONZ[2]); k.append(t)
    t = Tuval(40, 16); t.cizgi(3, 8, 30, 8, KEMIK[2], 3); t.dik(4, 7, 26, 1, KEMIK[3]); t.elips(4, 6, 2.5, 2.5, KEMIK); t.elips(4, 10, 2.5, 2.5, KEMIK); t.elips(31, 8, 5, 5.5, KEMIK); t.elips(33, 5, 2, 2, KIZIL); t.dik(28, 10, 6, 2, KIZIL[2]); k.append(t)  # 12 Ana Kemiği
    k.append(kilic(16, 5, BRONZ, LAPIS, KIZIL))                                             # 13 Kurban Bıçağı
    k.append(kilic(25, 5, ramp('1a0f1e', '3d1220', '6e1b2a', 'd1503f'), BRONZ, ATES))       # 14 Sürgünün Kılıcı
    k.append(kilic(23, 5, ramp('7a6a40', 'c5b27a', 'f3e6b0', 'ffffff'), BRONZ))             # 15 Michael'in Kılıcı
    t = Tuval(40, 16)                                                 # 16 avcı yayı
    for i in range(40):
        a = -1.35+i/39*2.7; x, y = 5+math.cos(a)*8, 8+math.sin(a)*7; t.px(x, y, KIL[3] if i < 20 else KIL[2]); t.px(x+1, y, BRONZ[2] if abs(i-20) < 5 else KIL[1])
    t.cizgi(6, 1, 6, 15, KEMIK[3]); t.dik(6, 8, 14, 1, KIL[2]); t.dik(20, 7, 2, 3, KEMIK[3]); t.px(22, 8, KEMIK[3]); k.append(t)
    t = Tuval(40, 16); t.dik(1, 7, 6, 3, KIL[1]); t.dik(1, 7, 6, 1, KIL[2]); t.dik(7, 6, 2, 5, BRONZ[2])   # 17 Semyaza'nın zinciri
    for i in range(6):
        x, y = 10+i*4, 7+round(math.sin(i*1.3)*2)
        if i % 2: t.dik(x, y+1, 4, 1, TAS[3])
        else: t.dik(x, y, 4, 3, TAS[2]); t.dik(x, y, 4, 1, KEMIK[3]); t.dik(x+1, y+1, 2, 1, CIZGI)
    t.cokgen([(33, 5), (36, 5), (39, 8), (36, 12), (33, 11)], BRONZ); k.append(t)
    t = Tuval(40, 16)                                                 # 18 taş yumruklar
    for x, y in ((13, 5), (7, 11)):
        t.elips(x, y, 5, 4, TAS); t.dik(x-6, y-2, 3, 5, BRONZ[2])
        for j in (-2, 0, 2): t.px(x+4, y+j, TAS[3]); t.px(x+3, y+j, CIZGI)
        t.px(x-1, y-1, LAPIS[3]); t.px(x, y, LAPIS[3])
    k.append(t)
    t = Tuval(40, 16); t.dik(1, 8, 25, 2, KIL[1]); t.dik(1, 8, 25, 1, KIL[3])                   # 19 kâhin asası
    for i in range(24): a = .5+i/23*5.2; t.px(30+math.cos(a)*5, 8+math.sin(a)*5, BRONZ[3]); t.px(30+math.cos(a)*4, 8+math.sin(a)*4, BRONZ[1])
    t.elips(30, 8, 2.6, 2.6, HAYAL); t.dik(22, 7, 2, 4, BRONZ[2]); k.append(t)
    t = Tuval(40, 16); t.dik(3, 7, 17, 2, KIL[1]); t.dik(3, 7, 17, 1, KIL[3]); t.dik(5, 7, 3, 2, KIZIL[2])       # 20 fırlatma baltası
    t.cokgen([(14, 7), (12, 1), (17, 0), (22, 2), (23, 7), (20, 12), (15, 9)], DEMIR); t.dik(13, 0, 6, 1, DEMIR[3]); t.dik(15, 6, 4, 3, BRONZ[2]); k.append(t)
    for t in k: t.cizgile()
    serit('silahlar', k)
    ik = []
    for t in k:
        im = Image.new('RGBA', (56, 56)); im.paste(Image.fromarray(t.a), (8, 20)); im = im.rotate(45, Image.NEAREST); bb = im.getbbox()
        im = im.crop(bb); q = Tuval(32, 32); c = Image.new('RGBA', (32, 32)); im.thumbnail((32, 32), Image.NEAREST); c.paste(im, ((32-im.width)//2, (32-im.height)//2)); q.a = np.array(c); ik.append(q)
    serit('silah_ikon', ik)

# ---------- tılsımlar: 16x16, sıra esya.gd'deki TILSIM.kare ile aynı ----------
MOTIF = {
 'elma': '..k..,.rrr.,rrrrr,rrrrr,.rrr.', 'kan': '..r..,..r..,.rrr.,rrrrr,.rrr.', 'ates': '..y..,.yy..,.yoy.,yooy.,.oo..', 'kabuk': 'bbbbb,bwbbb,bbbbb,.bbb.,..b..',
 'tuy': '...ww,..ww.,.www.,.ww..,w....', 'goz': '.....,.www.,wkykw,.www.,.....', 'ah': '.www.,wkwkw,wwwww,.wkw.,.www.', 'kok': '..g..,ggggg,..n..,.nnn.,n.n.n',
 'nehir': 'bb...,..bbb,bb...,..bbb,bb...', 'zincir': '.ww..,w..w.,.wwww,..w.w,...ww', 'ay': '..rr.,.rr..,.rr..,.rr..,..rr.', 'nephilim': 'w...w,ww.ww,rrrrr,r.r.r,..r..',
 'ilktas': '.www.,wbbbw,wbybw,wbbbw,.www.', 'gozcu': 'w...w,ww.ww,wwyww,.www.,..w..', 'bereket': 'y.y.y,.yyy.,yyyyy,.yyy.,..n..', 'ahit': 'y...y,.y.y.,..y..,.r.r.,r...r',
 'a_ay': '.rrr.,rrrrr,rrorr,rrrrr,.rrr.', 'a_yagmur': 'b.b.b,.b.b.,b.b.b,.b.b.,b.b.b', 'a_kanat': 'w....,ww..w,www.w,.wwww,...w.', 'a_bebek': '.www.,.wkw.,wwwww,.www.,.w.w.', 'a_sifa': '..g..,..g..,ggggg,..g..,..g..', 'a_korkma': 'y.y.y,.yyy.,yywyy,.yyy.,y.y.y'}
def tilsimlar():
    p = {'r': KIZIL[3], 'k': CIZGI, 'y': BRONZ[3], 'o': ATES[1], 'b': LAPIS[3], 'w': KEMIK[3], 'g': ZEHIR[3], 'n': KIL[2]}; k = []
    for i, (ad, m) in enumerate(MOTIF.items()):
        t = Tuval(16, 16); r = LAPIS if ad.startswith('a_') else KIZIL if i >= 11 else KIL
        t.elips(7.5, 9, 5.6, 5.6, [BRONZ[1], BRONZ[2], BRONZ[2], BRONZ[3]]); t.elips(7.5, 9, 4.4, 4.4, [r[0]]*4); t.dik(6, 1, 4, 3, BRONZ[2]); t.dik(7, 2, 2, 1, CIZGI)
        t.harita(5, 7, m.split(','), p); t.cizgile(); k.append(t)
    serit('tilsimlar', k)

# ---------- eşik ve ana menü ----------
def esik():
    r = random.Random(3); k = []
    for i in range(4):                                                  # Yabancı: insan kılığında Michael, bastığı yerde çiçekler
        t = Tuval(28, 34); b = 1 if i in (1, 2) else 0; KUM = ramp('5a4a3a', '8a7354', 'b89f74', 'e2cfa0')
        t.cokgen([(9, 13+b), (18, 13+b), (22, 30), (5, 30)], KUM); t.dik(12, 15+b, 3, 15-b, KEMIK[3]); t.dik(8, 21+b, 12, 1, KIZIL[2])
        t.elips(13.5, 8+b, 5.8, 6.2, KUM); t.elips(14.8, 9+b, 3.6, 4.2, TEN); t.px(14, 8+b, CIZGI); t.px(17, 8+b, CIZGI); t.dik(14, 11+b, 3, 2, SACR[2])
        t.cizgi(23, 8, 23, 31, KIL[1], 2); t.cizgile()
        for x, c in ((2, KIZIL[3]), (7, BRONZ[3]), (12, LAPIS[3]), (18, KIZIL[3]), (25, KEMIK[3])): t.px(x, 32, ZEHIR[2]); t.px(x, 31, ZEHIR[3]); t.px(x, 30, c); t.px(x-1, 31, c); t.px(x+1, 31, c)
        k.append(t)
    serit('yabanci', k); k = []
    for i in range(4):                                                  # zincirli Semyaza + örs
        t = Tuval(48, 40); b = 1 if i in (1, 2) else 0
        for m in (-1, 1):
            for j in range(5): t.cizgi(24+m*3, 18+b, 24+m*(9+j*2.4), 6+j*5+b, TAS[1+j % 2], 3)
        t.cokgen([(19, 17+b), (29, 17+b), (32, 36), (16, 36)], TAS); t.elips(24, 11+b, 4.6, 5, TEN); t.elips(24, 8+b, 5, 3.4, KEMIK); t.dik(19, 8+b, 2, 9, KEMIK[2]); t.dik(28, 8+b, 2, 9, KEMIK[1])
        t.px(22, 12+b, LAPIS[3]); t.px(26, 12+b, LAPIS[3]); t.dik(22, 15+b, 5, 2, KEMIK[2])
        for m in (-1, 1):
            for j in range(9): t.px(24+m*(5+j*1.8), 24+b*(1-j/9)+j*1.4+(j % 2), BRONZ[1+j % 2+(j % 3 == 0)])
        t.dik(18, 24+b, 13, 2, BRONZ[1]); t.dik(17, 29, 15, 3, TAS[3]); t.dik(15, 29, 3, 2, TAS[3]); t.dik(21, 32, 7, 3, TAS[1]); t.dik(18, 35, 13, 3, TAS[2]); t.cizgile(); k.append(t)
    serit('semyaza', k)
    t = Tuval(64, 72)                                                   # yasak ağaç
    t.cokgen([(28, 34), (37, 34), (38, 58), (44, 66), (20, 66), (27, 58)], KIL)
    for x2, y2 in ((12, 24), (20, 14), (44, 14), (53, 25)): t.cizgi(32, 40, x2, y2, KIL[1], 4); t.cizgi(32, 39, x2, y2-1, KIL[2], 1)
    for x, y, a in ((16, 22, 11), (47, 22, 12), (31, 13, 13), (24, 27, 9), (40, 28, 9)): t.elips(x, y, a, a*.78, ZEHIR)
    for _ in range(90): x, y = r.randrange(5, 59), r.randrange(3, 34); (t.a[y, x, 3] and tuple(t.a[y, x]) in ZEHIR) and t.dik(x, y, 2, 1, ZEHIR[r.choice([0, 1, 3])])
    for x, y in ((15, 27), (27, 20), (40, 17), (50, 26), (34, 30)): t.elips(x, y, 2.4, 2.4, KIZIL); t.px(x, y-3, KIL[0])
    t.cizgile(); serit('agac', [t])
    t = Tuval(24, 40); t.cokgen([(3, 6), (21, 6), (21, 38), (3, 38)], BRONZ); t.elips(12, 7, 9, 6, BRONZ); t.elips(12, 18, 6.6, 13, LAPIS); t.cizgi(8, 14, 13, 9, KEMIK[3]); t.cizgi(9, 18, 15, 12, LAPIS[3]); t.cizgile(); serit('ayna', [t])
    k = []
    for i in range(2):
        t = Tuval(24, 22); t.dik(3, 10, 18, 10, KIL[1]); t.dik(3, 13, 18, 1, KIL[0]); t.dik(3, 17, 18, 1, KIL[0])
        if i: t.dik(3, 2, 18, 5, KIL[2]); t.dik(4, 8, 16, 3, CIZGI)
        else: t.dik(3, 5, 18, 6, KIL[2]); t.dik(3, 5, 18, 1, KIL[3])
        for x in (3, 11, 19): t.dik(x, 5 if not i else 2, 2, 15 if not i else 5, BRONZ[2])
        t.dik(10, 10, 4, 4, BRONZ[3]); t.cizgile(); k.append(t)
    serit('sandik', k); k = []
    for i in range(2):                                                  # eşikteki sandık: büyük, lapis kakmalı
        t = Tuval(32, 30); t.dik(3, 15, 26, 12, KIL[1]); t.dik(3, 20, 26, 1, KIL[0]); t.dik(3, 26, 26, 1, KIL[0])
        if i: t.dik(3, 3, 26, 8, KIL[2]); t.dik(5, 5, 22, 5, LAPIS[1]); t.dik(4, 11, 24, 4, CIZGI); t.dik(8, 12, 5, 2, BRONZ[3]); t.dik(17, 12, 7, 2, LAPIS[3])
        else: t.dik(3, 7, 26, 8, KIL[2]); t.dik(4, 6, 24, 1, KIL[3]); t.dik(3, 14, 26, 1, KIL[0])
        for x in (3, 26): t.dik(x, 3 if i else 7, 3, 8, BRONZ[2]); t.dik(x, 15, 3, 12, BRONZ[1])
        for x in (9, 21): t.dik(x, 17, 2, 2, LAPIS[3]); t.dik(x, 23, 2, 2, LAPIS[2])
        t.dik(14, 14, 4, 6, BRONZ[3]); t.dik(15, 16, 2, 2, CIZGI); t.cizgile(); k.append(t)
    serit('depo', k)

def menu_arka():
    W, H = 480, 270; r = random.Random(12)
    y, x = np.mgrid[0:H, 0:W]; bayer = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])/16
    gok = np.array([h(c)[:3] for c in ('0d0a16', '170d1e', '271022', '3d1525', '5c1c28', '7d2a2a', '9c3f2e')])
    d = np.hypot(x-338, (y-92)*1.05); v = y/H*4.2+np.clip(1-d/230, 0, 1)*3.0; i = np.clip(np.floor(v+bayer[y % 4, x % 4]*.9), 0, 6).astype(int)
    a = np.dstack([gok[i], np.full((H, W), 255)]).astype(np.uint8); t = Tuval(W, H); t.a = a
    for _ in range(120): t.px(r.randrange(W), r.randrange(120), r.choice([GECE[3], KEMIK[1], KIZIL[2]]))
    t.elips(338, 92, 62, 62, ramp('8a2426', 'b5352c', 'd4503a', 'e87a50'), isik=(-.5, -.6))
    for cx, cy, q in ((318, 70, 9), (360, 104, 13), (344, 60, 5), (312, 112, 7), (372, 76, 6), (336, 130, 8)): t.elips(cx, cy, q, q*.8, ramp('a32c28', '9c2a28', 'b5352c', 'c8432f'))
    Image.fromarray(t.a).save(os.path.join(CIKIS, 'menu_gok.png'))
    for ad, c, ken, n, taban, buyuk in (('menu_uzak', h('2c1020'), h('6a2230'), 9, 215, 1), ('menu_orta', h('190b18'), h('4a1a28'), 6, 240, 1.7)):
        t = Tuval(W+40, H); x = -10
        while x < W+40:                                                    # ceset kuleleri: eğri, dikenli, pencereli
            g = int(r.randint(16, 30)*buyuk); yuk = int(r.randint(50, 115)*(1 if buyuk == 1 else 1.05)); e = r.randint(-6, 6)
            for j in range(yuk+60):
                w2 = g*(.55+.45*j/yuk)+math.sin(j*.7)*1.6; ox = x+g+e*(1-j/yuk); yy = taban-yuk+j
                t.dik(ox-w2/2, yy, int(w2), 1, c); t.px(ox+w2/2-1, yy, ken)
                if j % 9 == 0 and j < yuk: t.cizgi(ox+w2/2, yy, ox+w2/2+r.randint(2, 6), yy-r.randint(1, 5), c, 1)
            for _ in range(int(yuk/14)): t.dik(x+g+r.randint(-4, 3), taban-r.randint(4, yuk-12), 2, 3, h('c8432f'))
            t.cizgi(x+g+e, taban-yuk, x+g+e, taban-yuk-r.randint(8, 18), c, 2); x += g+r.randint(14, 60)
        t.dik(0, taban, W+40, H-taban, c); Image.fromarray(t.a).save(os.path.join(CIKIS, ad+'.png'))
    t = Tuval(W, H); K = h('0b0710'); u = [214+math.sin(x*.05)*3+math.sin(x*.21)*1.5+max(0, (300-x)*.05) for x in range(W)]   # ön uçurum
    for x in range(W):
        if x > 236:
            yy = int(u[x]+max(0, 276-x)**1.5*.19); t.dik(x, yy, 1, H-yy, K); t.px(x, yy, h('8a3030')); t.px(x, yy+1, h('3d1525'))
        else: yy = int(262+math.sin(x*.09)*3); t.dik(x, yy, 1, H-yy, K)
    for _ in range(26): x = r.randrange(275, 476); t.cizgi(x, u[x], x+r.randint(-2, 2), u[x]-r.randint(2, 7), K)
    for x in (292, 446): t.cizgi(x, 216, x+3, 184, K, 2); t.cizgi(x+7, 216, x+4, 194, K, 1)                                     # saplı mızraklar
    Image.fromarray(t.a).save(os.path.join(CIKIS, 'menu_on.png'))

# ---------- nesneler ----------
def nesneler():
    r = random.Random(4)
    def alev(t, cx, y, i, b=1.0):
        for j in range(int(13*b)):
            g = (4.2*b)*(1-j/(13*b))**.7; k = math.sin(i*1.57+j*.55)*j*.16
            for x in np.arange(-g, g+.1, .5):
                u = abs(x)/max(.5, g)+j/(18*b); t.px(cx+x+k, y-j, ATES[3 if u < .35 else 2 if u < .7 else 1 if u < 1.05 else 0])
    k = []
    for i in range(4):                                                # ocak: kül yığını + saplı kılıç
        t = Tuval(32, 40); t.elips(16, 34, 12, 4.4, TAS); t.elips(16, 33, 9, 3, [SAC[0], SAC[1], KIZIL[1], ATES[1]])
        for a in range(8): t.elips(16+math.cos(a*.8)*11, 34.5+math.sin(a*.8)*3.6, 2.3, 1.9, KIL)
        alev(t, 16, 33, i, 1.15); t.cizgi(16, 12, 16, 31, TAS[3], 2); t.dik(12, 12, 9, 2, BRONZ[2]); t.dik(15, 7, 3, 5, KIL[1]); t.dik(15, 6, 3, 1, BRONZ[3])
        t.cizgile(); k.append(t)
    serit('ocak', k)
    k = []
    for i in range(4):
        t = Tuval(16, 32); alev(t, 8, 15, i, .85); t.cokgen([(3, 15), (13, 15), (10, 20), (6, 20)], BRONZ); t.dik(7, 20, 2, 7, BRONZ[1]); t.dik(5, 27, 6, 2, BRONZ[0]); t.cizgile(); k.append(t)
    serit('mesale', k)
    t = Tuval(20, 44)                                                 # sütun
    t.cokgen([(4, 8), (16, 8), (16, 38), (4, 38)], KIL); t.dik(2, 3, 16, 6, KIL[2]); t.dik(2, 3, 16, 1, KIL[3]); t.dik(2, 36, 16, 6, KIL[1]); t.dik(2, 36, 16, 1, KIL[3])
    for y in range(10, 36, 4):                                         # Uruk çivi mozaiği
        for x in range(5, 16, 3): t.px(x+(y//4 % 2), y, LAPIS[2]); t.px(x+1+(y//4 % 2), y+1, KEMIK[2])
    t.cizgile(); serit('sutun', [t])
    k = []
    t = Tuval(16, 18); t.elips(8, 11, 5.4, 5.6, KIL); t.dik(5, 3, 6, 3, KIL[2]); t.dik(4, 2, 8, 1, KIL[3]); t.dik(3, 9, 10, 1, LAPIS[1])
    for x in range(3, 13, 2): t.px(x, 11, KIZIL[0])
    t.cizgile(); k.append(t)
    t = Tuval(16, 18)
    for a, b in ((4, 14), (8, 15), (12, 13), (6, 16), (10, 16)): t.elips(a, b, 2, 1.5, KIL)
    t.cizgile(); k.append(t); serit('testi', k)
    k = []
    for i in range(2):                                                 # ME sunağı (dolu / boş)
        t = Tuval(32, 36); t.cokgen([(4, 22), (28, 22), (30, 34), (2, 34)], TAS); t.dik(3, 19, 26, 4, TAS[2]); t.dik(3, 19, 26, 1, TAS[3])
        for x in range(6, 27, 4): t.cizgi(x, 26, x+2, 28, TAS[0]); t.px(x, 29, BRONZ[2])
        if i == 0:
            t.cokgen([(10, 4), (22, 4), (22, 18), (10, 18)], LAPIS); t.dik(10, 3, 12, 1, LAPIS[3])
            for y in range(6, 17, 3):
                for x in range(12, 21, 3): t.px(x, y, BRONZ[3]); t.px(x+1, y, BRONZ[2]); t.px(x, y+1, BRONZ[2])
        t.cizgile(); k.append(t)
    serit('sunak', k)
    t = Tuval(48, 56)                                                  # kapı
    t.cokgen([(2, 8), (46, 8), (46, 55), (2, 55)], KIL); t.dik(0, 4, 48, 6, KIL[2]); t.dik(0, 4, 48, 1, KIL[3])
    for x in range(1, 48, 6): t.dik(x, 0, 3, 4, KIL[2])
    for y in range(12, 54, 4):
        for x in (4, 7, 40, 43): t.px(x, y, LAPIS[3]); t.px(x+1, y, LAPIS[2]); t.px(x, y+1, LAPIS[1])
    t.elips(24, 28, 13, 13, [CIZGI]*4); t.dik(11, 28, 27, 28, CIZGI)
    for i in range(5): t.dik(12+i, 54-i*4, 24-i*2, 2, GECE[max(0, 3-i)])
    t.cizgi(20, 11, 28, 11, BRONZ[3], 2); t.cizgile(); serit('kapi', [t])
    t = Tuval(32, 32)                                                   # merdiven
    t.dik(1, 2, 30, 28, CIZGI)
    for i in range(6): t.dik(3+i, 4+i*4, 26-i*2, 3, TAS[max(0, 3-i//2)]); t.dik(3+i, 6+i*4, 26-i*2, 1, TAS[0])
    t.dik(0, 1, 32, 2, BRONZ[1]); t.dik(0, 1, 2, 30, BRONZ[1]); t.dik(30, 1, 2, 30, BRONZ[1]); serit('merdiven', [t])
    t = Tuval(32, 32); ISIK = ramp('5a4a3a', 'a8884a', 'e8cc80', 'fffbe0')            # çıkış: yukarı, ışığa çıkan basamaklar
    t.dik(1, 2, 30, 28, ISIK[3])
    for i in range(6): t.dik(3+i//2, 25-i*4, 26-i//2*2, 3, ISIK[min(3, 1+i//2)]); t.dik(3+i//2, 27-i*4, 26-i//2*2, 1, ISIK[min(2, i//2)])
    t.dik(0, 1, 32, 2, TAS[3]); t.dik(0, 1, 2, 30, TAS[2]); t.dik(30, 1, 2, 30, TAS[2]); serit('cikis', [t])
    k = []
    for ad in range(4):                                                 # kemik, kafatası, kırık tuğla, kil tablet
        t = Tuval(16, 16)
        if ad == 0:
            t.cizgi(4, 12, 11, 8, KEMIK[2], 1); t.px(3, 12, KEMIK[3]); t.px(4, 13, KEMIK[3]); t.px(12, 7, KEMIK[3]); t.px(12, 9, KEMIK[2]); t.cizgi(6, 7, 9, 13, KEMIK[1])
        if ad == 1: t.harita(4, 6, KAFATASI, {'1': KEMIK[0], '2': KEMIK[1], '3': KEMIK[2], 'k': CIZGI, 'r': CIZGI})
        if ad == 2: t.dik(3, 10, 6, 3, KIL[1]); t.dik(3, 10, 6, 1, KIL[2]); t.dik(9, 12, 4, 2, KIL[1]); t.px(11, 8, KIL[1])
        if ad == 3: t.dik(5, 7, 6, 7, KIL[2]); [t.px(6+x*2, 8+y*2, KIL[0]) for x in range(2) for y in range(3)]
        t.cizgile(); k.append(t)
    serit('dokuntu', k)
    k = []
    for i in range(4):                                                   # ruh kalıntısı
        t = Tuval(16, 20)
        for j in range(12):
            g = 4*(1-j/12)**.8; q = math.sin(i*1.57+j*.6)*j*.14
            for x in np.arange(-g, g+.1, .5): t.px(8+x+q, 17-j, HAYAL[3 if abs(x) < g*.4 else 2 if abs(x) < g*.8 else 1])
        t.cizgile(HAYAL[0]); k.append(t)
    serit('kalinti', k)
    k = []                                                               # kâhin (NPC)
    for i in range(4):
        t = Tuval(28, 32); b = 1 if i in (1, 2) else 0
        t.cokgen([(9, 12+b), (18, 12+b), (23, 30), (4, 30)], GECE); t.dik(12, 14+b, 3, 16-b, BRONZ[1]); [t.px(13, y, BRONZ[3]) for y in range(15, 30, 3)]
        t.elips(13.5, 8+b, 5.5, 6, GECE); t.elips(14.5, 9+b, 3.4, 4, KEMIK); t.dik(11, 7+b, 8, 2, LAPIS[2])
        t.dik(12, 12+b, 5, 3, KEMIK[3]); t.cizgi(22, 6, 22, 30, KIL[1], 2); t.elips(22, 4+b*.5, 3, 3, HAYAL); t.cizgile(); k.append(t)
    serit('kahin', k)
    t = Tuval(16, 16); t.elips(8, 9, 5, 5, KIL); t.dik(6, 1, 4, 4, KIL[2]); t.dik(4, 9, 9, 3, ATES[2]); t.dik(5, 12, 7, 1, ATES[1]); t.cizgile()
    t2 = Tuval(16, 16); t2.elips(8, 9, 5, 5, TAS); t2.dik(6, 1, 4, 4, TAS[1]); t2.cizgile(); serit('testi_ikon', [t, t2])

# ---------- karolar: her tema bir satır ----------
def karolar():
    TEMA = [  # zemin, duvar yüzü, süs, tepe
        (ramp('301c1e', '422829', '50322f', '613f37'), ramp('3a1a1e', '66302c', '9c4f3a', 'c98a62'), KIZIL, h('190c11')),
        (ramp('1d2422', '29332d', '334037', '405043'), ramp('1d2620', '35452f', '566a43', '7f925a'), BRONZ, h('0d1210')),
        (ramp('191a33', '23264a', '2d325c', '3a4170'), ramp('1b1a42', '2c2f70', '4350a0', '7088d0'), BRONZ, h('0b0a18')),
        (ramp('2c2830', '3a3440', '46404d', '554d5a'), KIL, BRONZ, h('141017')),
        (ramp('1b2a1c', '263a24', '31492c', '435f38'), ramp('24301f', '44502f', '75783f', 'b0a45c'), KIZIL, h('0c140d')),          # 4 yasak bahçe
        (ramp('33261a', '453422', '56422b', '6c5537'), ramp('33241a', '5c4028', '8c6a3c', 'c4a160'), KIZIL, h('17100b')),          # 5 ilk tarla
        (ramp('14201f', '1c2d2b', '263b37', '345048'), ramp('1a1c1a', '2f332a', '4b4c38', '74704e'), ZEHIR, h('080e0d')),          # 6 av ormanı
        (ramp('2a1420', '3b1b2a', '4c2434', '643143'), ramp('2b1a24', '4c3340', '7d5a5c', 'b08f86'), KIZIL, h('14080f')),          # 7 kan deresi
        (ramp('1f1733', '2b2148', '382c5c', '4b3c78'), ramp('1d1838', '35296a', '5a46a8', '9a84e0'), HAYAL, h('0d0918')),          # 8 bozan söz
        (ramp('26231f', '35312b', '464038', '595146'), ramp('241f1c', '453c34', '75685a', 'aa9a82'), KIZIL, h('110e0c')),          # 9 taşlananlar vadisi
    ]
    S = 16; satirlar = []
    for ti, (z, d, sus, tepe) in enumerate(TEMA):
        r = random.Random(ti*7+1); k = []
        def zemin(v):
            t = Tuval(S, S); t.dik(0, 0, S, S, z[1])
            taslar = [[(0, 0, 8, 8), (8, 0, 8, 8), (0, 8, 8, 8), (8, 8, 8, 8)], [(0, 0, 16, 8), (0, 8, 8, 8), (8, 8, 8, 8)], [(0, 0, 8, 16), (8, 0, 8, 8), (8, 8, 8, 8)], [(0, 0, 16, 16)]][v % 4]
            for x, y, w, hh in taslar:
                c = z[r.choice([1, 2, 2, 2])]; t.dik(x, y, w, hh, c); t.dik(x, y, w, 1, z[3] if c == z[2] else z[2])
                t.dik(x, y+hh-1, w, 1, z[0]); t.dik(x+w-1, y, 1, hh, z[0])
                for _ in range(w*hh//26): t.px(x+r.randrange(1, w-1), y+r.randrange(2, hh-1), z[r.choice([1, 3])])
            return t
        for v in range(4): k.append(zemin(v))
        t = zemin(3); x, y = 4, 2                                         # 4: çatlak
        for _ in range(12): t.px(x, y, z[0]); t.px(x+1, y, z[3]); x += r.choice([0, 1, 1]); y += 1
        k.append(t)
        t = zemin(0)                                                       # 5: duvar dibi gölgesi
        for y in range(6): t.a[y, :, :3] = (t.a[y, :, :3]*(.5+y*.08)).astype(np.uint8)
        k.append(t)
        def yuz(ust, v):
            t = Tuval(S, S); t.dik(0, 0, S, S, d[1])
            for j in range(4):
                for i in range(-1, 3):
                    x = i*8+(j % 2)*4; c = r.choice([1, 1, 2, 2]) if ust else r.choice([0, 1, 1, 2])
                    t.dik(x, j*4, 7, 3, d[c]); t.dik(x, j*4, 7, 1, d[min(3, c+1)])
                    t.dik(x, j*4+3, 8, 1, d[0]); t.dik(x+7, j*4, 1, 3, d[0])
            if ust:
                t.dik(0, 0, S, 2, d[3]); t.dik(0, 2, S, 1, d[0])
                if v == 1:                                                  # çivi mozaik şeridi
                    t.dik(0, 5, S, 7, d[0])
                    for x in range(S):
                        u = abs(x % 8-4); t.px(x, 6+u, sus[2]); t.px(x, 7+u, sus[3] if x % 2 else sus[1])
            else:
                for y in range(5): t.a[11+y, :, :3] = (t.a[11+y, :, :3]*(.92-y*.1)).astype(np.uint8)
                if v == 1: t.dik(5, 3, 6, 8, CIZGI); t.dik(4, 11, 8, 1, d[3]); t.dik(7, 7, 2, 4, KEMIK[2]); t.dik(6, 5, 4, 3, KEMIK[2]); t.px(6, 6, CIZGI); t.px(9, 6, CIZGI)
                if v == 2: t.dik(4, 0, 2, 9, sus[1]); t.dik(5, 0, 1, 7, sus[2])
            return t
        for v in range(3): k.append(yuz(False, v))                          # 6-8 alt yüz
        for v in range(3): k.append(yuz(True, v))                           # 9-11 üst yüz
        for i in range(2):                                                  # 12-13 diken
            t = zemin(3)
            for x in (3, 8, 13):
                for y in (4, 9, 14):
                    t.dik(x-1, y-1, 3, 2, CIZGI)
                    if i: t.cizgi(x, y, x, y-4, TAS[3]); t.px(x, y-4, KEMIK[3]); t.px(x+1, y-1, TAS[1]); t.px(x, y, KIZIL[1])
            k.append(t)
        t = zemin(0); t.a[:, :, :3] = 0; k.append(t); k.append(t)            # 14-15 boş
        for m in range(16):                                                 # 16-31 duvar tepesi (K=1 D=2 G=4 B=8)
            t = Tuval(S, S); t.dik(0, 0, S, S, tepe)
            if m & 1: t.dik(0, 0, S, 2, d[1]); t.dik(0, 0, S, 1, d[2])
            if m & 2: t.dik(14, 0, 2, S, d[1]); t.dik(15, 0, 1, S, d[2])
            if m & 8: t.dik(0, 0, 2, S, d[1]); t.dik(0, 0, 1, S, d[2])
            if m & 4: t.dik(0, 14, S, 2, d[1]); t.dik(0, 14, S, 1, d[2])
            k.append(t)
        satirlar.append(np.concatenate([x.a for x in k], axis=1))
    Image.fromarray(np.concatenate(satirlar)).save(os.path.join(CIKIS, 'karolar.png'))

def isik():
    n = 256; y, x = np.mgrid[0:n, 0:n]; d = np.hypot(x-127.5, y-127.5)/127.5
    v = np.clip(1-d, 0, 1)**1.6; v = np.floor(v*14)/14
    a = np.zeros((n, n, 4), np.uint8); a[..., :3] = (v*255).astype(np.uint8)[..., None]; a[..., 3] = 255
    Image.fromarray(a).save(os.path.join(CIKIS, 'isik.png'))

def kahve():                                                              # menüdeki destek düğmesi
    t = Tuval(20, 20)
    for x in (7, 11): t.cizgi(x, 5, x+1, 3, KIL[1]); t.px(x, 2, KIL[1])
    t.cizgi(15, 9, 18, 10, KIZIL[2], 2); t.cizgi(18, 10, 15, 14, KIZIL[2], 2)
    t.dik(4, 8, 11, 8, KIZIL[2]); t.dik(4, 8, 2, 8, KIZIL[3]); t.dik(5, 16, 9, 1, KIZIL[1]); t.dik(5, 8, 9, 1, KIL[0]); t.dik(2, 18, 15, 1, KEMIK[1])
    t.cizgile(); serit('kahve', [t])

def ot():                                                                 # uzun ot (Yasak Bahçe)
    r = np.random.default_rng(4); k = []
    for i in range(4):
        t = Tuval(20, 22)
        for n in range(15):
            x = 2+n*16/14+r.uniform(-.6, .6); u = r.integers(9, 18); e = r.uniform(-2.5, 2.5)
            c = h(['2f5a34', '3f7a3c', '5c9a48', '86bc58'][n % 4])
            t.cizgi(x, 20, x+e*.4, 20-u*.6, c); t.cizgi(x+e*.4, 20-u*.6, x+e, 20-u, c)
            if n % 7 == 3: t.px(x+e, 20-u, h('d8a0b8'))
        k.append(t)
    serit('ot', k)

# ---------- zindan eşyası: 32x40 kareler, taban y=37; sıra scripts/doseme.gd AD ile aynı ----------
ESYA = ['heykel_devrik', 'dev_kok', 'saksi',  'saban', 'balya', 'cit',  'kutuk_yatik', 'kutuk', 'kaya_yosun',  'kemik_dag', 'kafes', 'direk',
        'araba', 'kan_kupu', 'dikili',  'raf', 'kursu', 'kristal',  'orak_masa', 'kazan', 'boga',  'sutun_devrik', 'melek', 'taht',
        'mezar', 'mezar_kirik', 'masa', 'cadir', 'ates', 'varil', 'istif', 'samdan',
        'cicek', 'yaprak',  'tirmik', 'basak',  'kapan', 'mantarcik',  'zincir', 'kaburga',  'kan_izi', 'el',  'parsomen', 'run',  'koz', 'kul',  'tuy', 'cam',
        'mum', 'post', 'kase', 'hali',
        'tas_yigini', 'sunak_kirik', 'heykel_kol', 'moloz', 'kundak']
YESIL = ramp('1f3a24', '2f5a34', '4c8040', '86bc58'); AHSAP = ramp('2e1c18', '55352a', '80543a', 'b07c50'); SAMAN = ramp('5a3c1c', '96692c', 'cc9c44', 'f0d078')

def esya_ciz(ad, t, r):
    d, e, c, l, p, H = t.dik, t.elips, t.cokgen, t.cizgi, t.px, HAYAL
    def kafes(x, w, y, hh):
        for i in range(x, x+w, 3): d(i, y, 1, hh, TAS[2])
        d(x-1, y-1, w+1, 2, TAS[3]); d(x-1, y+hh-1, w+1, 3, TAS[1])
    def tas(x, y, w, hh, m=TAS): c([(x, y+2), (x+2, y), (x+w-2, y), (x+w, y+2), (x+w, y+hh), (x, y+hh)], m)
    if ad == 'heykel_devrik':                                              # yatan gövde, kopmuş baş, sarmaşık
        c([(3, 28), (20, 25), (22, 36), (3, 37)], TAS); d(3, 28, 4, 9, TAS[1]); e(26, 32, 4, 4.4, TAS); p(25, 31, TAS[0]); p(28, 31, TAS[0]); d(25, 34, 3, 1, TAS[0])
        l(8, 27, 11, 36, TAS[0]); l(14, 26, 16, 36, TAS[0])
        for i in range(12): e(4+i*1.6, 28-i*.2+math.sin(i)*2, 1.2, 1.2, YESIL)
    elif ad == 'dev_kok':
        for k in range(3):
            x0 = 3+k*5
            for i in range(26): u = i/25; e(x0+u*(26-k*6), 36-math.sin(u*math.pi)*(17-k*5), 2.8-k*.4, 2.6-k*.4, AHSAP)
        for i in range(6): e(6+i*4, 25+(i%3)*4, 1.6, 1.3, YESIL)
    elif ad == 'saksi':
        for i in range(9): e(16+math.cos(i*2.4)*5, 17+math.sin(i*2.4)*5, 3.4, 3.2, YESIL)
        for i in range(4): p(12+i*3, 13+(i*5) % 8, h('e08aa8')); p(13+i*3, 13+(i*5) % 8, h('f4c0d0'))
        c([(9, 25), (23, 25), (20, 37), (12, 37)], KIL); d(8, 24, 16, 3, KIL[3])
    elif ad == 'saban':
        l(3, 22, 18, 33, AHSAP[2], 3); l(18, 33, 29, 28, AHSAP[1], 3); l(8, 20, 5, 30, AHSAP[3], 2); c([(14, 30), (22, 32), (18, 38), (12, 35)], TAS)
    elif ad == 'balya':
        c([(7, 24), (25, 24), (25, 37), (7, 37)], SAMAN); e(16, 24, 9, 3.4, SAMAN)
        for i in range(22): x, y = r.randrange(8, 24), r.randrange(26, 36); d(x, y, 2, 1, SAMAN[r.choice([0, 1, 3])])
        d(7, 29, 18, 1, KIZIL[1]); d(12, 22, 1, 15, KIZIL[1])
    elif ad == 'cit':
        for x in (8, 15, 22): c([(x-2, 21), (x, 18), (x+2, 21), (x+2, 37), (x-2, 37)], AHSAP)
        d(5, 24, 22, 2, AHSAP[2]); d(5, 31, 22, 2, AHSAP[1])
    elif ad == 'kutuk_yatik':
        c([(3, 27), (26, 25), (26, 36), (3, 37)], AHSAP); e(26, 30.5, 3.6, 5.4, SAMAN); e(26, 30.5, 1.8, 3, AHSAP)
        for i in range(3): l(5, 29+i*3, 21, 28+i*3, AHSAP[0])
        for i in range(8): e(5+i*2.4, 26.5-i*.1, 1.6, 1.3, ZEHIR)
    elif ad == 'kutuk':
        c([(9, 27), (23, 27), (25, 37), (7, 37)], AHSAP); e(16, 27, 7, 3.2, SAMAN); e(16, 27, 3.6, 1.5, AHSAP); l(12, 30, 11, 36, AHSAP[0]); l(19, 30, 20, 36, AHSAP[0])
        l(18, 26, 23, 14, AHSAP[1], 2); c([(20, 12), (27, 14), (25, 20), (20, 17)], TAS)
    elif ad == 'kaya_yosun':
        e(16, 30, 9, 7.6, TAS); e(21, 33, 4.6, 4.2, TAS)
        for i in range(9): e(10+i*1.3, 24.5-math.sin(i*.4)*1.5, 1.8, 1.4, ZEHIR)
    elif ad == 'kemik_dag':
        for i in range(16): x = 4+r.random()*24; y = 36-r.random()*max(1, 12-abs(x-16)*.8); l(x-3, y, x+3, y-r.choice([-2, 1, 2]), KEMIK[r.choice([1, 2, 2, 3])], 2)
        for x, y in ((10, 31), (20, 33), (16, 25)): e(x, y, 3.6, 3.4, KEMIK); p(x-1, y, CIZGI); p(x+1, y, CIZGI); d(x-1, y+3, 3, 1, KEMIK[0])
    elif ad == 'kafes':
        d(8, 16, 16, 20, SAC[0]); e(16, 32, 3.4, 3, KEMIK); p(15, 32, CIZGI); p(17, 32, CIZGI); l(12, 35, 20, 34, KEMIK[2]); kafes(8, 17, 15, 21); l(16, 13, 16, 8, TAS[2], 2)
    elif ad == 'direk':
        d(14, 8, 4, 29, AHSAP[1]); d(14, 8, 1, 29, AHSAP[3]); d(8, 12, 16, 3, AHSAP[2])
        for x in (9, 22): [p(x, y, TAS[3 if y % 2 else 1]) for y in range(15, 25)]
        d(8, 25, 3, 2, TAS[2]); d(21, 25, 3, 2, TAS[2]); d(12, 35, 8, 3, TAS[1]); d(14, 26, 4, 5, KIZIL[1])
    elif ad == 'araba':
        c([(2, 24), (27, 24), (25, 32), (4, 32)], AHSAP); l(26, 26, 31, 21, AHSAP[2], 2)
        for x in (9, 21): e(x, 33, 4, 4, AHSAP); e(x, 33, 1.6, 1.6, SAC)
        e(9, 22, 4, 3, DERI); e(17, 21, 5, 3.2, KIZIL); l(21, 22, 25, 27, DERI[2], 2); e(13, 20, 2.4, 2.4, KEMIK)
    elif ad == 'kan_kupu':
        c([(12, 28), (20, 28), (23, 37), (9, 37)], TAS); e(16, 24, 10, 5, TAS); e(16, 22, 8.4, 3, KIZIL); d(9, 24, 2, 8, KIZIL[2]); d(20, 25, 1, 6, KIZIL[2])
    elif ad == 'dikili':
        c([(11, 10), (16, 4), (21, 10), (22, 37), (10, 37)], TAS)
        for y in range(13, 34, 4): d(14, y, 4, 1, KIZIL[2]); p(13+(y//4 % 2)*5, y+1, KIZIL[3])
    elif ad == 'raf':
        d(2, 9, 28, 28, AHSAP[1]); d(2, 9, 28, 2, AHSAP[3])
        for y in (13, 21, 29):
            d(4, y, 24, 6, SAC[0]); x = 4
            while x < 27:
                w = r.choice([1, 2, 2]); k = r.choice([KIZIL, LAPIS, BRONZ, KIL, GECE]); u = r.choice([4, 5, 6])
                if r.random() < .85: d(x, y+6-u, w, u, k[2]); d(x, y+6-u, 1, u, k[3])
                x += w
            d(3, y+6, 26, 1, AHSAP[2])
    elif ad == 'kursu':
        c([(13, 26), (19, 26), (21, 37), (11, 37)], AHSAP); c([(7, 19), (25, 16), (25, 22), (7, 26)], AHSAP); c([(9, 18), (23, 15), (23, 20), (9, 23)], KEMIK); l(16, 17, 16, 21, KEMIK[0])
    elif ad == 'kristal':
        for x, y, w, u in ((16, 8, 4, 28), (10, 18, 3, 18), (22, 20, 3, 16)): c([(x, y), (x+w, y+7), (x+w-1, y+u), (x-w+1, y+u), (x-w, y+7)], [GECE[1], GECE[3], h('9a84e0'), h('dcd0ff')])
        e(16, 36, 9, 2.4, TAS)
    elif ad == 'orak_masa':
        c([(3, 25), (29, 25), (27, 37), (5, 37)], TAS); d(1, 22, 30, 4, TAS[2]); d(1, 22, 30, 1, TAS[3]); e(12, 23, 6, 1.6, KIZIL); d(9, 26, 2, 7, KIZIL[2]); l(18, 23, 27, 20, TAS[3], 2); d(26, 19, 3, 2, BRONZ[2])
    elif ad == 'kazan':
        e(16, 28, 9, 8, SAC); d(7, 21, 18, 2, SAC[3]); e(16, 21, 8, 2.4, ATES); e(14, 20, 2, 1, [ATES[3]]*4); [d(x, 34, 2, 4, SAC[2]) for x in (9, 21)]; d(13, 36, 6, 2, ATES[1])
    elif ad == 'boga':
        c([(10, 26), (22, 26), (24, 37), (8, 37)], TAS); e(16, 19, 6, 7, BRONZ); e(16, 24, 4, 3, BRONZ); l(10, 15, 6, 9, KEMIK[3], 2); l(22, 15, 26, 9, KEMIK[3], 2); d(13, 18, 2, 2, ATES[2]); d(18, 18, 2, 2, ATES[2]); p(15, 25, CIZGI); p(17, 25, CIZGI)
    elif ad == 'sutun_devrik':
        c([(2, 27), (12, 26), (12, 36), (2, 37)], KIL); c([(15, 28), (28, 27), (29, 36), (16, 37)], KIL)
        for x in list(range(3, 12, 3))+list(range(17, 28, 3)): [p(x, y, LAPIS[2]) for y in range(28, 36, 3)]; [p(x+1, y, KEMIK[2]) for y in range(29, 36, 3)]
        d(28, 25, 3, 12, KIL[3])
    elif ad == 'melek':
        d(9, 32, 14, 6, TAS[1]); d(9, 32, 14, 1, TAS[3]); c([(13, 17), (19, 17), (21, 32), (11, 32)], TAS); e(16, 13, 3, 3.4, TAS)
        for k in (-1, 1): c([(16+k*3, 17), (16+k*10, 8), (16+k*11, 18), (16+k*5, 28)] if k > 0 else [(16-11, 18), (16-10, 8), (13, 17), (11, 28)], TAS)
        d(21, 8, 6, 5, (0, 0, 0, 0)); l(14, 13, 14, 16, HAYAL[2]); p(14, 20, HAYAL[2])                    # bir kanadı kırık, ağlıyor
    elif ad == 'taht':
        c([(9, 8), (13, 5), (19, 9), (23, 6), (23, 30), (9, 30)], GECE); d(12, 13, 8, 12, KIZIL[1]); d(7, 26, 18, 4, GECE[3]); d(7, 30, 18, 7, GECE[1]); d(7, 22, 3, 8, BRONZ[2]); d(22, 22, 3, 8, BRONZ[2]); d(15, 9, 2, 2, BRONZ[3])
    elif ad in ('mezar', 'mezar_kirik'):
        tas(9, 17, 14, 20)
        if ad == 'mezar': e(16, 18, 7, 5, TAS); d(15, 20, 2, 9, TAS[0]); d(13, 22, 6, 2, TAS[0])
        else: c([(8, 14), (24, 14), (24, 24), (18, 20), (14, 25), (8, 21)], (0, 0, 0, 0)); d(24, 34, 4, 3, TAS[2]); d(12, 28, 8, 1, TAS[0]); d(12, 31, 6, 1, TAS[0])
        for i in range(8): e(8+i*2.2, 36.5, 1.3, 1.1, ZEHIR)
    elif ad == 'masa':
        d(0, 24, 32, 6, AHSAP[2]); d(0, 24, 32, 1, AHSAP[3]); d(0, 30, 32, 1, AHSAP[0]); [d(x, 31, 3, 6, AHSAP[1]) for x in (3, 26)]
        d(8, 33, 16, 2, AHSAP[2]); d(9, 35, 2, 3, AHSAP[1]); d(21, 35, 2, 3, AHSAP[1]); e(8, 25, 3, 1.4, KIL); d(15, 20, 3, 6, BRONZ[2]); e(23, 25, 3.4, 1.4, KEMIK); d(27, 21, 2, 5, KEMIK[3]); p(27, 20, ATES[2])
    elif ad == 'cadir':
        c([(16, 9), (31, 36), (1, 36)], DERI); c([(16, 16), (22, 37), (10, 37)], SAC); l(16, 5, 16, 11, AHSAP[2], 2); l(7, 27, 12, 30, DERI[0]); d(23, 28, 4, 4, KIL[3])
    elif ad == 'ates':
        for a in range(8): e(16+math.cos(a*.8)*8, 34+math.sin(a*.8)*3, 2.2, 1.8, TAS)
        l(10, 34, 22, 31, AHSAP[1], 2); l(10, 31, 22, 34, AHSAP[2], 2)
        for j in range(16):
            g = 4.6*(1-j/16)**.7
            for x in np.arange(-g, g+.1, .5): u = abs(x)/max(.5, g)+j/22; p(16+x+math.sin(j*.6)*j*.1, 32-j, ATES[3 if u < .35 else 2 if u < .7 else 1 if u < 1.05 else 0])
    elif ad == 'varil':
        c([(9, 20), (23, 20), (24, 28), (23, 37), (9, 37), (8, 28)], AHSAP); e(16, 20, 7, 2.6, AHSAP); d(8, 24, 16, 1, TAS[2]); d(8, 32, 16, 1, TAS[2])
    elif ad == 'istif':
        for x, y, w in ((6, 25, 12), (18, 27, 9), (10, 14, 11)): d(x, y, w, min(12, 37-y), AHSAP[2]); d(x, y, w, 1, AHSAP[3]); l(x+1, y+2, x+w-2, min(y+10, 35), AHSAP[0]); d(x, y+min(11, 36-y), w, 1, AHSAP[0]); d(x+w-1, y, 1, min(12, 37-y), AHSAP[1])
    elif ad == 'samdan':
        d(15, 16, 2, 19, BRONZ[1]); d(12, 35, 8, 3, BRONZ[1]); d(9, 17, 14, 2, BRONZ[2])
        for x in (9, 15, 21): d(x, 12, 2, 5, KEMIK[3]); p(x, 10, ATES[2]); p(x+1, 11, ATES[3]); p(x, 11, ATES[3])
    # --- yassılar: y 24-38 arası, üstünden yürünür ---
    elif ad == 'cicek':
        for i in range(7): x, y = 9+(i*5) % 15, 26+(i*7) % 10; p(x, y+1, YESIL[2]); p(x, y+2, YESIL[1]); k = [h('e08aa8'), h('f3cf72'), h('c5b0ff')][i % 3]; p(x-1, y, k); p(x+1, y, k); p(x, y-1, k); p(x, y, BRONZ[3])
        return
    elif ad == 'yaprak':
        for i in range(12): x, y = r.randrange(7, 24), r.randrange(25, 37); d(x, y, 2, 1, YESIL[1+i % 3]); p(x+1, y+1, YESIL[1])
        return
    elif ad == 'tirmik': l(8, 27, 22, 34, AHSAP[2]); [l(22+i, 31+i*2, 25+i, 30+i*2, TAS[2]) for i in range(3)]; l(21, 30, 24, 36, TAS[2])
    elif ad == 'basak':
        for i in range(8): x = 9+i*2; l(x, 36, x+(i % 3)-1, 27+(i*3) % 5, SAMAN[1+i % 2]); d(x+(i % 3)-2, 26+(i*3) % 5, 2, 2, SAMAN[3])
        return
    elif ad == 'kapan':
        e(16, 32, 7, 4, TAS); e(16, 32, 5, 2.6, SAC); [p(x, 30, KEMIK[3]) for x in range(11, 22, 2)]; [p(x, 34, KEMIK[3]) for x in range(12, 21, 2)]; d(15, 31, 3, 2, KIZIL[1])
    elif ad == 'mantarcik':
        for x, y in ((11, 32), (16, 29), (20, 33)): d(x, y, 2, 4, KEMIK[2]); e(x+.5, y, 3, 2, KIZIL); p(x, y-1, KEMIK[3])
    elif ad == 'zincir':
        for i in range(9): x, y = 8+i*2, 30+math.sin(i*.9)*3; d(x, y, 2, 2, TAS[2+i % 2])
    elif ad == 'kaburga':
        l(8, 32, 24, 31, KEMIK[1], 2); [l(10+i*3, 32, 9+i*3, 26, KEMIK[2]) for i in range(5)]; [l(10+i*3, 32, 9+i*3, 37, KEMIK[3]) for i in range(5)]
    elif ad == 'kan_izi':
        for x, y, a, b in ((12, 31, 5, 3), (18, 33, 4, 2.4), (23, 30, 2, 1.2), (8, 35, 1.6, 1)): e(x, y, a, b, [KIZIL[0], KIZIL[0], KIZIL[1], KIZIL[1]])
        return
    elif ad == 'el': l(16, 37, 16, 31, DERI[1], 3); [l(13+i*2, 31, 12+i*2.4, 26+abs(i-2), DERI[2]) for i in range(4)]; e(16, 37, 4.6, 1.4, SAC)
    elif ad == 'parsomen': c([(8, 28), (19, 26), (21, 33), (10, 35)], KEMIK); [l(10, 29+i*2, 18, 28+i*2, KEMIK[0]) for i in range(3)]; e(22, 34, 2, 2, KEMIK)
    elif ad == 'run':
        for a in range(40): p(16+math.cos(a/40*math.tau)*8, 31+math.sin(a/40*math.tau)*5, h('7a62c8'))
        l(11, 33, 16, 27, h('9a84e0')); l(16, 27, 21, 33, h('9a84e0')); l(11, 33, 21, 33, h('9a84e0'))
        return
    elif ad == 'koz':
        for i in range(11): x, y = r.randrange(8, 24), r.randrange(26, 36); d(x, y, 2, 1, ATES[1+i % 2]); p(x, y+1, ATES[0])
        return
    elif ad == 'kul': e(16, 32, 8, 3.6, TAS[:2]+TAS[:2]); [p(10+i*2, 31+i % 3, TAS[2]) for i in range(6)]; return
    elif ad == 'tuy': l(9, 35, 23, 27, KEMIK[1]); [l(11+i*2, 34-i*1.1, 10+i*2, 30-i, KEMIK[3]) for i in range(6)]
    elif ad == 'cam':
        for x, y in ((10, 30), (15, 34), (20, 29), (23, 34)): c([(x, y-3), (x+3, y), (x, y+2)], [LAPIS[2], LAPIS[3], HAYAL[2], HAYAL[3]])
    elif ad == 'mum':
        for x, y in ((11, 32), (16, 29), (21, 33)): d(x, y, 2, 4, KEMIK[3]); p(x, y-1, ATES[3]); p(x, y-2, ATES[2]); d(x-1, y+4, 4, 1, KEMIK[1])
    elif ad == 'post': c([(6, 27), (26, 26), (27, 36), (5, 37)], DERI); d(7, 28, 5, 7, KEMIK[2]); l(15, 27, 15, 36, DERI[0])
    elif ad == 'kase': e(16, 33, 4.5, 2.6, KIL); e(16, 32, 3.2, 1.3, SAC); d(22, 32, 5, 1, KEMIK[2])
    elif ad == 'tas_yigini':                                               # biri için toplanmış taşlar
        for x, y, a, b in ((8, 33, 5, 4), (17, 34, 6, 4), (25, 33, 5, 4), (12, 28, 5, 4), (21, 28, 5, 4), (16, 23, 4.5, 3.6)): e(x, y, a, b, TAS); l(x-2, y, x, y+2, TAS[0])
        d(19, 26, 3, 1, KIZIL[1]); p(21, 27, KIZIL[1])
    elif ad == 'sunak_kirik':
        tas(5, 26, 22, 11, KIL); d(4, 24, 13, 4, KIL[3]); c([(18, 24), (28, 27), (27, 30), (18, 28)], KIL); l(17, 24, 15, 37, CIZGI); d(8, 30, 5, 1, KIZIL[1]); e(10, 23, 3.4, 1.8, SAC); p(9, 22, KIZIL[2])
    elif ad == 'heykel_kol':                                               # yanmış heykelden kopmuş kol
        BR = ramp('17191a', '2e302c', '54503e', '8f7d4a')
        l(3, 32, 20, 31, BR[1], 8); l(3, 30, 20, 29, BR[2], 3); d(17, 26, 3, 11, BR[3]); e(24, 31, 5, 5, BR)
        for y in (27, 30, 33): l(26, y, 30, y-1, BR[2], 2)
        for x, y in ((7, 34), (12, 31), (22, 33)): p(x, y, ATES[1]); p(x+1, y, ATES[2])
    elif ad == 'moloz':
        for x, y, a in ((9, 31, 2.6), (16, 34, 3), (23, 30, 2.4), (20, 26, 1.8), (12, 26, 1.6)): e(x, y, a, a*.8, TAS)
    elif ad == 'kundak':                                                   # içi boş kundak
        c([(9, 27), (20, 25), (24, 31), (14, 35), (8, 32)], KEMIK); e(20, 29, 3, 3, [CIZGI]*4); l(11, 28, 14, 34, KIZIL[1]); l(15, 27, 18, 33, KIZIL[1])
    elif ad == 'hali':
        d(0, 25, 32, 14, KIZIL[1]); d(1, 26, 30, 12, KIZIL[0]); d(2, 27, 28, 10, KIZIL[1])
        for x in range(4, 29, 6): d(x, 31, 3, 3, BRONZ[1]); p(x+1, 32, BRONZ[3])
        for y in range(25, 39, 2): p(0, y, BRONZ[2]); p(31, y, BRONZ[2])
        return
    t.cizgile()

def esyalar():
    k = []
    for i, ad in enumerate(ESYA): t = Tuval(32, 40); esya_ciz(ad, t, random.Random(i+3)); assert t.a[..., 3].any(), ad; k.append(t.a)
    while len(k) % 8: k.append(np.zeros_like(k[0]))
    Image.fromarray(np.concatenate([np.concatenate(k[i:i+8], axis=1) for i in range(0, len(k), 8)])).save(os.path.join(CIKIS, 'esya.png'))
    k = []                                                                # alçak duvar: karolar.png satırlarının renginde
    for d in [ramp('3a1a1e', '66302c', '9c4f3a', 'c98a62'), ramp('1d2620', '35452f', '566a43', '7f925a'), ramp('1b1a42', '2c2f70', '4350a0', '7088d0'), KIL, ramp('24301f', '44502f', '75783f', 'b0a45c'),
              ramp('33241a', '5c4028', '8c6a3c', 'c4a160'), ramp('1a1c1a', '2f332a', '4b4c38', '74704e'), ramp('2b1a24', '4c3340', '7d5a5c', 'b08f86'), ramp('1d1838', '35296a', '5a46a8', '9a84e0'), ramp('241f1c', '453c34', '75685a', 'aa9a82')]:
        t = Tuval(16, 28); t.dik(0, 4, 16, 24, d[1]); t.dik(0, 4, 16, 10, d[3]); t.dik(0, 3, 16, 1, CIZGI); t.dik(0, 13, 16, 1, d[2])
        for x, y in ((3, 7), (10, 9), (6, 11)): t.dik(x, y, 3, 1, d[2])
        for y in range(15, 28, 4): t.dik(0, y+3, 16, 1, d[0]); t.dik((y % 8)+1, y, 1, 3, d[0]); t.dik((y % 8)+9 if y % 8 < 7 else 0, y, 1, 3, d[0])
        k.append(t)
    serit('bolme', k)
    k = []                                                                # yağ küpü: sağlam / kırık
    t = Tuval(20, 24); t.elips(10, 15, 7, 7.4, KIL); t.dik(6, 5, 8, 3, KIL[3]); t.dik(3, 13, 15, 4, KIZIL[2]); t.dik(7, 14, 2, 2, ATES[3]); t.dik(11, 14, 2, 2, ATES[3]); t.dik(9, 1, 2, 5, KEMIK[2]); t.px(9, 0, ATES[2]); t.px(10, 1, ATES[3]); t.cizgile(); k.append(t)
    t = Tuval(20, 24)
    for a, b in ((5, 20), (10, 21), (15, 19)): t.elips(a, b, 2.4, 1.6, SAC)
    t.cizgile(); k.append(t); serit('kup', k)
    k = []                                                                # yere düşmüş, vurulabilen taş (Vadi)
    for i in range(2):
        t = Tuval(20, 20)
        if i == 0: t.elips(10, 13, 6, 5, ramp('33313e', '55526a', '7c788c', 'a8a4b4')); t.cizgi(8, 10, 11, 15, h('33313e')); t.px(7, 10, h('dcd8e2')); t.px(8, 9, h('dcd8e2'))
        else: [t.elips(a, b, 1.8, 1.4, TAS) for a, b in ((5, 16), (10, 17), (14, 15))]
        t.cizgile(); k.append(t)
    serit('atiltas', k)
    k = []                                                                # barikat
    t = Tuval(20, 28); [t.cizgi(3, 10+i*6, 17, 8+i*6, AHSAP[2+i % 2], 3) for i in range(3)]; t.cizgi(4, 5, 15, 26, AHSAP[1], 3); t.cizgi(15, 5, 5, 26, AHSAP[2], 3); [t.px(x, y, TAS[3]) for x, y in ((5, 10), (15, 9), (5, 22), (15, 21))]; t.cizgile(); k.append(t)
    t = Tuval(20, 28); t.cizgi(3, 25, 9, 21, AHSAP[1], 2); t.cizgi(8, 25, 17, 24, AHSAP[2], 2); t.cizgi(13, 21, 17, 19, AHSAP[1]); t.cizgile(); k.append(t); serit('barikat', k)
    s = np.array(Image.open(os.path.join(CIKIS, 'sutun.png'))); k = []     # çatlak sütun / kaidesi
    t = Tuval(20, 44); t.a = s.copy()
    for a in (((6, 12), (10, 18), (8, 23), (13, 28)), ((13, 28), (9, 33)), ((10, 18), (14, 16)), ((8, 23), (5, 26))): [t.cizgi(*u, *v, CIZGI, 2) for u, v in zip(a, a[1:])]
    k.append(t); t = Tuval(20, 44); t.a[34:] = s[34:]; t.dik(2, 33, 16, 2, KIL[0]); t.px(5, 33, KIL[2]); t.px(12, 33, KIL[2]); k.append(t); serit('devrik', k)
    k = []                                                                # avizenin halat kazığı
    for i in range(2):
        t = Tuval(20, 28); t.dik(8, 10, 4, 16, AHSAP[1]); t.dik(8, 10, 1, 16, AHSAP[3]); t.dik(5, 24, 10, 3, AHSAP[0])
        if i == 0: [t.dik(6, y, 8, 1, SAMAN[2 if y % 2 else 3]) for y in range(13, 19)]
        else: t.cizgi(6, 25, 16, 26, SAMAN[2])
        t.cizgile(); k.append(t)
    serit('halat', k)
    t = Tuval(44, 26); t.elips(22, 15, 19, 6, BRONZ); t.elips(22, 14, 15, 3.6, [(0, 0, 0, 0)]*4); t.cizgi(22, 0, 5, 13, TAS[2]); t.cizgi(22, 0, 39, 13, TAS[2]); t.cizgi(22, 0, 22, 10, TAS[3])
    for x, y in ((4, 14), (12, 18), (22, 20), (32, 18), (40, 14)): t.dik(x-1, y-5, 3, 5, KEMIK[3]); t.px(x, y-7, ATES[3]); t.px(x, y-6, ATES[2])
    t.cizgile(); serit('avize', [t])
    t = Tuval(32, 32)                                                     # çatlak duvar (iki karo eni, iki karo boyu)
    for a in (((17, 1), (14, 7), (19, 13), (15, 20), (18, 31)), ((19, 13), (26, 17), (29, 25)), ((14, 7), (7, 11), (5, 19), (8, 27)), ((15, 20), (11, 25)), ((26, 17), (28, 10))):
        for (x1, y1), (x2, y2) in zip(a, a[1:]): t.cizgi(x1+1, y1+1, x2+1, y2+1, TAS[2]); t.cizgi(x1, y1, x2, y2, CIZGI, 2)
    for x, y in ((6, 30), (12, 31), (21, 30), (26, 31)): t.dik(x, y-1, 3, 2, TAS[1]); t.px(x, y-1, TAS[3])
    serit('catlak', [t])

def karsilasma():
    """Zindandaki rastlantılar: dört tutsak, kafes, zincirli sandık, okunan iz (scripts/karsilasma.gd)."""
    def kisi(ad, giysi, sac, ek, sakal=False, orme=False):
        k = []
        for i in range(4):
            t = Tuval(28, 34); b = 1 if i in (1, 2) else 0
            t.dik(10, 29, 3, 3, KIL[0]); t.dik(15, 29, 3, 3, KIL[0])
            t.cokgen([(10, 14+b), (18, 14+b), (20, 29), (8, 29)], giysi); t.dik(9, 21+b, 10, 1, KIL[0])
            t.cizgi(9, 16+b, 7, 22+b, giysi[1], 2); t.cizgi(18, 16+b, 20, 22+b, giysi[0], 2); t.dik(6, 22+b, 2, 2, TEN[2]); t.dik(20, 22+b, 2, 2, TEN[2])
            t.elips(14, 8+b, 5, 5.4, sac); t.elips(14.4, 9.5+b, 3.6, 4, TEN); t.dik(10, 5+b, 9, 2, sac[2]); t.px(13, 9+b, CIZGI); t.px(16, 9+b, CIZGI)
            if sakal: t.dik(12, 12+b, 6, 3, sac[2]); t.dik(13, 15+b, 4, 1, sac[1])
            if orme: t.cizgi(9, 8+b, 9, 17+b, sac[1], 2); t.px(9, 18+b, KIZIL[3])
            ek(t, b); t.cizgile(); k.append(t)
        serit('tutsak_'+ad, k)
    AK = ramp('4a4650', '77727e', 'a5a0aa', 'd0ccd2')
    def tomar(t, b): t.dik(3, 17+b, 5, 9, KEMIK[2]); t.dik(2, 16+b, 7, 2, KEMIK[3]); t.dik(2, 26+b, 7, 2, KEMIK[1]); t.cizgi(4, 20+b, 6, 22+b, KIZIL[1]); t.px(5, 24+b, LAPIS[1])
    def sepet(t, b): t.dik(20, 22+b, 7, 5, BRONZ[1]); t.dik(20, 22+b, 7, 1, BRONZ[2]); [t.px(x, y+b, c) for x, y, c in ((21, 20, ZEHIR[3]), (22, 21, ZEHIR[2]), (23, 19, ZEHIR[3]), (24, 21, KIZIL[3]), (25, 20, ZEHIR[2]))]; t.dik(9, 4+b, 11, 2, KEMIK[2])
    def cekic(t, b): t.dik(11, 18+b, 7, 10, KIL[1]); t.dik(11, 18+b, 7, 1, KIL[2]); t.dik(22, 14+b, 2, 14, KIL[2]); t.dik(20, 11+b, 6, 4, TAS[2]); t.dik(20, 11+b, 6, 1, TAS[3])
    def saz(t, b): t.elips(11, 23+b, 4, 3.4, KIL); t.cizgi(14, 21+b, 23, 14+b, KIL[2], 2); t.px(11, 23+b, CIZGI); t.cizgi(11, 23+b, 22, 14+b, KEMIK[3]); t.dik(18, 3+b, 2, 3, KIZIL[3])
    kisi('haritaci', LAPIS, AK, tomar, sakal=True); kisi('otaci', ZEHIR, SACR, sepet)
    kisi('demirci', TAS, KIL, cekic, orme=True); kisi('ozan', KIZIL, SAC, saz)
    t = Tuval(34, 44)                                                     # kafes: ön parmaklık, arası boş
    for x in (3, 28): t.dik(x, 8, 2, 31, TAS[1]); t.dik(x, 8, 1, 31, TAS[3])
    ince = Tuval(34, 44); [ince.dik(x, 9, 1, 29, TAS[3]) for x in (9, 23)]      # yüz görünsün: ince ve çizgisiz
    t.dik(2, 6, 29, 3, TAS[2]); t.dik(2, 6, 29, 1, TAS[3]); t.dik(2, 38, 29, 3, TAS[1]); t.dik(2, 38, 29, 1, TAS[2]); t.dik(15, 1, 3, 5, TAS[2])
    t.dik(26, 22, 6, 6, BRONZ[1]); t.dik(26, 22, 6, 1, BRONZ[3]); t.dik(28, 24, 1, 3, CIZGI); t.cizgile()
    m = (ince.a[:, :, 3] > 0) & (t.a[:, :, 3] == 0); t.a[m] = ince.a[m]; serit('kafes', [t])
    k = []
    for i in range(2):                                                    # zincirli sandık: kara tahta, kızıl kakma, göz gibi kilit
        t = Tuval(28, 26); t.dik(3, 13, 22, 11, GECE[1]); t.dik(3, 17, 22, 1, GECE[0]); t.dik(3, 21, 22, 1, GECE[0])
        if i: t.dik(3, 3, 22, 6, GECE[2]); t.dik(5, 5, 18, 3, KIZIL[0]); t.dik(4, 9, 20, 4, CIZGI); t.dik(8, 11, 4, 2, KIZIL[2]); t.dik(16, 11, 4, 2, KIZIL[1])
        else: t.dik(3, 7, 22, 7, GECE[2]); t.dik(4, 6, 20, 1, GECE[3])
        for x in (3, 23): t.dik(x, 3 if i else 7, 2, 6 if i else 17, KIZIL[1]); t.dik(x, 13, 2, 11, KIZIL[1])
        if i: t.cizgi(4, 23, 10, 24, TAS[2]); t.cizgi(18, 24, 24, 23, TAS[2])
        else:
            for j in range(11):
                for y in (8+j*1.3, 21-j*1.3): t.px(4+j*2, y, TAS[3 if j % 2 else 1]); t.px(5+j*2, y, TAS[2])
            t.elips(14, 14.5, 3.6, 3.2, KIZIL); t.dik(14, 13, 1, 4, CIZGI); t.px(13, 13, h('ffd0c0'))
        t.cizgile(); k.append(t)
    serit('lanetli', k); k = []
    for i in range(2):                                                    # iz: kazınmış taş, dibinde söndürülmüş mum
        t = Tuval(24, 30); t.cokgen([(5, 26), (4, 10), (7, 5), (13, 3), (18, 6), (20, 12), (19, 26)], TAS)
        for y, a, b in ((9, 8, 15), (12, 7, 17), (15, 7, 13), (18, 8, 17), (21, 7, 14)):
            for x in range(a, b): (x*7+y) % 5 and t.px(x, y, HAYAL[3] if not i else TAS[0])
        t.dik(3, 25, 18, 3, TAS[1]); t.dik(3, 25, 18, 1, TAS[2]); t.dik(19, 21, 3, 5, KEMIK[3]); t.dik(19, 24, 3, 2, KEMIK[2]); t.px(20, 20, CIZGI); t.cizgile(); k.append(t)
    serit('iz', k)

if __name__ == '__main__':
    os.makedirs(CIKIS, exist_ok=True)
    for i, b in enumerate(BASLAR): karakter('oyuncu_%d' % i, oyuncu(b), ek=oyuncu_ek)
    karakter('asker', iskelet('asker')); karakter('okcu', iskelet('okcu', 'a3b956')); karakter('rahip', iskelet('rahip', '6a8fe0'))
    karakter('etimmu', etimmu); karakter('akrep', akrep); karakter('galla', galla, 32, 32)
    for y in (yilan, sarmasik, korkuluk, karga, mantar, melez, ceset, cirak, kor, kurbanci, dusmus, golge): karakter(y.__name__, y)
    karakter('kurt', kurt, 28)
    for y in (kok, tasci, emici, yansi, davulcu): karakter(y.__name__, y)
    karakter('taslayan', taslayan); karakter('tasbebek', tasbebek); karakter('putparca', putparca, 28)
    karakter('agci', agci, 28); karakter('kanat', kanat, 28); karakter('yigin', yigin, 32, 28); engel()
    bosslar(); silahlar(); tilsimlar(); esik(); menu_arka(); nesneler(); karolar(); isik(); kahve(); ot(); esyalar(); karsilasma()
    im = Image.open(os.path.join(CIKIS, 'oyuncu_0.png')).crop((0, 0, 24, 24)); t = Image.new('RGBA', (32, 32), h('1a1013')); t.alpha_composite(im, (4, 4))
    # simge.png artık tools/marka_uret.py'den gelir

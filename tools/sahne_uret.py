#!/usr/bin/env python3
"""Ara sahnelerin mekânlarını ve köylülerini üretir -> assets/sprites/sahne/*.png
Mekânlar 320x135'tir (sahne 240 geniş; kalanı geniş telefon ekranı ve kaydırma payı). Ayak çizgisi y = 96, altı yazı bandıdır.
Kullanım: python3 tools/sahne_uret.py   (Pillow + numpy)"""
import math, os, random
import numpy as np
from PIL import Image
import sprite_uret as S
from sprite_uret import Tuval, h, ramp, KEMIK, KIZIL, LAPIS, BRONZ, KIL, TAS, GECE, SAC, ZEHIR, ATES, CIZGI, HAYAL

W, H, Z = 320, 135, 96
CIKIS = os.path.join(S.CIKIS, 'sahne')
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]])/16
YX = np.mgrid[0:H, 0:W]

def kaydet(ad, t): Image.fromarray(t.a).save(os.path.join(CIKIS, ad+'.png'))

def gok(renkler, isik=None, alt=Z, w=W, hh=H):
    """Noktalı renk geçişi; isik = (x, y, yarıçap, güç) çevresini paletin sonuna doğru açar."""
    y, x = np.mgrid[0:hh, 0:w]; n = len(renkler)
    v = np.clip(y/alt, 0, 1)*(n-1)
    if isik: v = v*.75+np.clip(1-np.hypot(x-isik[0], (y-isik[1])*1.1)/isik[2], 0, 1)*isik[3]
    i = np.clip(np.floor(v+BAYER[y % 4, x % 4]), 0, n-1).astype(int)
    t = Tuval(w, hh); t.a = np.dstack([np.array([h(c)[:3] for c in renkler])[i], np.full((hh, w), 255)]).astype(np.uint8); return t

def tepe(t, f, renk, kenar=None, kenar2=None):
    for x in range(t.w):
        y = int(f(x)); t.dik(x, y, 1, t.h-y, renk)
        if kenar: t.px(x, y, kenar)
        if kenar2 and (x*7+y*3) % 5 < 3: t.px(x, y+1, kenar2)

def yer(t, r, y=Z-4, tohum=1, ot=None):
    """Ön zemin: kenarı aydınlık, benekli, aşağı doğru koyulaşan toprak."""
    q = random.Random(tohum)
    for x in range(t.w):
        yy = y+round(math.sin(x*.07+tohum)*1.2+math.sin(x*.19)*.6)
        for j in range(yy, t.h):
            k = (j-yy)/14+BAYER[j % 4, x % 4]*.8
            t.px(x, j, r[max(0, 2-int(k))])
        t.px(x, yy, r[3])
        if ot and q.random() < .3: t.cizgi(x, yy, x+q.randint(-1, 1), yy-q.randint(1, 4), ot[q.randrange(len(ot))])
    for _ in range(70):
        x, j = q.randrange(t.w), q.randrange(y+3, t.h); t.dik(x, j, q.randint(1, 3), 1, r[q.randint(0, 2)])

def yildiz(t, n, alt, tohum=1, renk=(GECE[3], KEMIK[1], KEMIK[3])):
    q = random.Random(tohum)
    for _ in range(n): t.px(q.randrange(t.w), q.randrange(alt), q.choice(renk))

def bulut(t, x, y, g, r, tohum=0):
    q = random.Random(tohum+x)
    for i in range(int(g/5)):
        a = i/(g/5); k = 2+math.sin(a*math.pi)*g*.13*q.uniform(.6, 1.1)
        t.elips(x+a*g, y-k*.4, k*1.5, k, r, isik=(-.2, -.95))
    t.dik(x-2, y+1, g, 1, r[0])

def yapistir(t, yol, x, alt, kare=1, i=0, ton=None):
    """Oyunun kendi resmini sahneye koyar; ton (r, g, b çarpanı) uzaklığı ve ışığı verir."""
    im = Image.open(os.path.join(S.CIKIS, yol+'.png')).convert('RGBA'); g = im.width//kare
    a = np.array(im.crop((i*g, 0, i*g+g, im.height))).astype(float)
    if ton: a[:, :, :3] = np.clip(a[:, :, :3]*np.array(ton), 0, 255)
    for j in range(a.shape[0]):
        for k in range(a.shape[1]):
            if a[j, k, 3] > 127: t.px(x-g//2+k, alt-a.shape[0]+j, tuple(int(v) for v in a[j, k, :3])+(255,))

def agac(t, x, alt, boy, r, tohum, yaprak=None):
    q = random.Random(tohum)
    def dal(x, y, a, u, k):
        x2, y2 = x+math.cos(a)*u, y+math.sin(a)*u
        t.cizgi(x, y, x2, y2, r[0] if k < 2 else r[1], max(1, int(k)))
        if k >= 3: t.cizgi(x-k/2+1, y, x2-k/2+1, y2, r[2])
        if k > 1:
            for s in (-1, 1): dal(x2, y2, a+s*q.uniform(.25, .7), u*q.uniform(.6, .8), k*.6)
        elif yaprak: t.elips(x2, y2, q.randint(4, 7), q.randint(3, 5), yaprak)
    dal(x, alt, -math.pi/2+q.uniform(-.1, .1), boy*.42, max(3, boy/11))
    for s in (-1, 1): t.cizgi(x, alt-3, x+s*boy*.12, alt+1, r[1], 2)

def kule(t, x, alt, yuk, g, c, ken, tohum):
    q = random.Random(tohum); e = q.randint(-4, 4)
    for j in range(yuk):
        w = g*(.5+.5*j/yuk)+math.sin(j*.8)*1.4; ox = x+e*(1-j/yuk); y = alt-yuk+j
        t.dik(ox-w/2, y, int(w), 1, c); t.px(ox+w/2-1, y, ken)
        if j % 7 == 3: t.cizgi(ox+w/2, y, ox+w/2+q.randint(2, 4), y-q.randint(1, 4), c); t.cizgi(ox-w/2, y, ox-w/2-q.randint(1, 4), y-q.randint(1, 3), c)
    for _ in range(yuk//12): t.dik(x+q.randint(-g//4, g//4), alt-q.randint(4, yuk-8), 1, 2, KIZIL[3])
    t.cizgi(x+e, alt-yuk, x+e, alt-yuk-q.randint(4, 9), c)

def ev(t, x, alt, g, r, dam, isik=None):
    y = alt-int(g*.45)
    t.dik(x, y, g, alt-y, r[1]); t.dik(x, y, 2, alt-y, r[2]); t.dik(x+g-4, y, 4, alt-y, r[0])
    for i in range(6): t.dik(x+4+(i*11) % (g-9), y+4+(i*5) % max(1, alt-y-6), 3, 1, r[2 if i % 2 else 0])
    n = int(g*.36)
    for j in range(n):
        k = (n-1-j)*g*.5/n; t.dik(x-3+k, y-n+j, int(g+6-2*k), 1, dam[2 if j % 3 == 0 else 1]); t.px(x-3+k, y-n+j, dam[3])
    t.dik(x-3, y, g+6, 1, dam[0])
    t.dik(x+g//2-4, alt-11, 8, 11, r[0]); t.dik(x+g//2-3, alt-10, 6, 10, CIZGI)
    if isik: t.dik(x+5, y+5, 5, 4, isik[1]); t.dik(x+5, y+5, 4, 3, isik[2]); t.dik(x+7, y+5, 1, 4, r[0])

# ---------- önsöz ve son ----------
def savas():
    t = gok(('0f1230', '1c2150', '38356e', '6a4a7a', 'b06a70', 'e8a070', 'ffe0a0'), (160, 44, 105, 5.2)); yildiz(t, 60, 40, 2)
    B = ramp('3a2f5c', '6a4a7a', 'b87a80', 'ffd8a8')
    for i, (x, y, g) in enumerate(((-8, 74, 70), (56, 80, 60), (204, 78, 64), (262, 70, 66), (22, 30, 36), (250, 26, 44))): bulut(t, x, y, g, B, i)
    t.dik(0, 90, W, H-90, h('2a2148'))
    for i, (x, g) in enumerate(((-20, 80), (40, 90), (120, 84), (190, 90), (260, 80))): bulut(t, x, 96, g, ramp('221c38', '3a2f5c', '5e4d8a', '9a78a0'), 9+i)
    kaydet('savas', t)

def dokuma():                                                              # Lucifer'in dokuduğu beden: karanlık bir oyuk
    t = gok(('07060d', '0d0a18', '171028', '271a44', '43286a'), (160, 50, 78, 3.6))
    for x in range(W):
        a = 12+int(abs(math.sin(x*.11))*7+abs(math.sin(x*.043+1))*12+max(0, abs(x-160)-70)*.35); t.dik(x, 0, 1, a, h('07060d')); t.px(x, a, GECE[1])
        if x % 13 == 0: t.cokgen([(x-3, a-1), (x+3, a-1), (x, a+7)], GECE[0])
    yer(t, ramp('0a0814', '141024', '221838', '4a3470'), 92, 3)
    for x in (62, 88, 232, 258): t.cokgen([(x-5, 98), (x-2, 50+x % 17), (x+1, 48+x % 17), (x+6, 98)], ramp('0d0a18', '1a1430', '2a1e4a', '46307a'))
    kaydet('dokuma', t)

def ic(ad, gunduz):                                                        # oyuncunun evi: akan çatı
    D = ramp('4a3428', '6e4e38', '94704c', 'bc9668') if gunduz else ramp('1e1722', '30232c', '4a3334', '6a4a3c')
    A = ramp('2e1f18', '50341f', '7c5230', 'a87440') if gunduz else ramp('120d14', '241820', '3c2622', '5a3826')
    t = Tuval(W, H); t.dik(0, 0, W, H, D[0])
    for y in range(0, Z, 7):
        for x in range(-6, W, 14):
            q = random.Random(x*31+y); t.dik(x+(y//7 % 2)*7, y, 13, 6, D[q.choice((0, 1, 1, 1))]); t.dik(x+(y//7 % 2)*7, y, 12, 1, D[2 if q.random() < .4 else 1])
    for x in range(W):                                                     # eğik çatı, kirişler
        a = 14+int(abs(x-160)*.2); t.dik(x, 0, 1, a, A[0]); t.dik(x, a, 1, 3, A[2]); t.px(x, a, A[3])
        if x % 9 == 0: t.dik(x, 0, 1, a, A[1])
    for x in (70, 250): t.dik(x, 20, 6, 74, A[1]); t.dik(x, 20, 2, 74, A[3]); t.dik(x+5, 20, 1, 74, A[0])
    t.dik(0, 48, W, 1, D[0])
    c = ramp('6aa0c8', '98c8e0', 'c8e8f0', 'f0fcff') if gunduz else ramp('151a45', '22307a', '3452b4', '6a8fe0')
    t.dik(186, 40, 30, 26, A[2]); t.dik(188, 42, 26, 22, c[1])                                     # pencere
    for j in range(22): t.dik(188, 42+j, 26, 1, c[min(3, j//7+(1 if gunduz else 0))])
    t.dik(200, 42, 2, 22, A[2]); t.dik(188, 52, 26, 1, A[2]); t.dik(184, 66, 34, 2, A[3])
    for x, y in ((150, 13), (153, 13), (156, 14), (159, 14)): t.dik(x, y, 3, 6, c[2]); t.px(x, y+6, A[0])      # delik
    t.dik(92, 60, 26, 2, A[3]); t.dik(92, 62, 26, 1, A[0])                                         # raf
    for x, r in ((94, KIL), (101, LAPIS), (109, KIL)): t.elips(x+3, 57, 3, 3, r); t.dik(x+2, 53, 3, 1, r[3])
    yer(t, A, 92, 5)
    for x in range(0, W, 22): t.dik(x, 94, 1, H-94, A[0])
    for x in range(222, 248):                                                                      # ocak nişi
        a = 66+int(((x-235)/13)**2*8); t.dik(x, a, 1, 93-a, CIZGI)
        t.px(x, a-1, TAS[2]); t.px(x, a-2, TAS[1]); t.px(x, a-3, TAS[1])
    t.dik(218, 92, 34, 3, TAS[1]); t.dik(218, 92, 34, 1, TAS[2])
    kaydet(ad, t)

def koy(ad, g, uzak, orta, toprak, ot, duvar, dam, isik=None, gunes=None, yildizli=False, ayri=False):
    t = gok(*g)
    if yildizli: yildiz(t, 90, 60, 5)
    if gunes: t.elips(*gunes[0], gunes[1])
    if ayri: kaydet(ad+'_gok', t); t = Tuval(W, H)                                              # gökte bir şey doğacaksa gök ayrı
    tepe(t, lambda x: 70+math.sin(x*.026+1)*8+math.sin(x*.07)*3, uzak[0], uzak[1])
    tepe(t, lambda x: 80+math.sin(x*.035+4)*5+math.sin(x*.11)*1.5, orta[0], orta[1])
    for i, x in enumerate((6, 28, 292, 312)): agac(t, x, 90, 34+i*3, [orta[0]]*3, i+3, [orta[0], orta[0], orta[0], orta[1]])
    ev(t, 44, 92, 34, duvar, dam, isik); ev(t, 236, 93, 42, duvar, dam, isik); ev(t, 86, 90, 24, duvar, dam)
    yer(t, toprak, 92, 7, ot); kaydet(ad, t)

def kuyu():                                                                # kuyu iki parça: arka (makara, iç) ve ön (taş bilezik)
    a = Tuval(48, 52); T = TAS
    for x in (6, 39): a.dik(x, 8, 3, 32, KIL[1]); a.dik(x, 8, 1, 32, KIL[2])
    a.cokgen([(24, 0), (47, 10), (1, 10)], [KIL[0], KIL[1], KIL[1], KIL[2]]); a.dik(8, 14, 32, 2, KIL[2]); a.dik(20, 13, 8, 4, KIL[1])
    a.elips(24, 38, 19, 6, [T[0], T[1], T[1], T[2]]); a.elips(24, 38, 15, 4, [CIZGI]*4); a.cizgile(); kaydet('kuyu_arka', a)
    o = Tuval(48, 52)
    for x in range(5, 44):
        k = math.sqrt(max(0, 1-((x-24)/19.5)**2)); u = 38+int(4*k)
        for y in range(u, 45+int(5*k)):
            s = (y-u)//4; bit = (x+s*4) % 8 == 0 or (y-u) % 4 == 3
            o.px(x, y, T[0] if bit else T[3 if y == u else 2 if x < 22 else 1])
        o.px(x, u, T[3])
    o.cizgile(); kaydet('kuyu_on', o)

def saft():                                                                # kuyunun içi: dikey döşenir (320x64)
    t = Tuval(W, 64); q = random.Random(4)
    for y in range(0, 64, 8):
        for x in range(-8, W, 16):
            u = abs(x+4-160)/160; r = ramp('07060c', '100d18', '1b1724', '2b2536') if u > .52 else ramp('1a1522', '2b2433', '433a4c', '665a6c')
            xx = x+(y//8 % 2)*8; t.dik(xx, y, 15, 7, r[q.choice((1, 1, 2))]); t.dik(xx, y, 15, 1, r[2 if u > .52 else 3]); t.dik(xx, y+7, 16, 1, r[0]); t.dik(xx+15, y, 1, 8, r[0])
            if q.random() < .18: t.elips(xx+7, y+5, 4, 2, ZEHIR)
    kaydet('saft', t)

def ay():
    t = Tuval(76, 76); t.elips(38, 38, 34, 34, ramp('8a2426', 'b5352c', 'd4503a', 'e87a50'), isik=(-.5, -.6))
    for x, y, q in ((26, 26, 5), (50, 45, 7), (41, 20, 3), (24, 49, 4), (57, 29, 3), (38, 59, 4)): t.elips(x, y, q, q*.8, ramp('a32c28', '9c2a28', 'b5352c', 'c8432f'))
    kaydet('ay', t)

def koylu(ad, kiyafet, sac, boy=0, atki=None):
    def c(t, b, f, kos):
        u = boy
        S.bacak(t, 11, 17, 21, f, kos, SAC, 2)
        t.cokgen([(8, 10+b+u), (15, 10+b+u), (16, 19+b), (6, 19+b)], kiyafet); t.dik(8, 15+b+u//2, 8, 1, KIL[0])
        t.elips(12, 6.5+b+u, 4.2, 4.3, ramp('6b3f2e', '96603f', 'c48a5c', 'e6b98a')); t.px(13, 7+b+u, CIZGI); t.px(15, 7+b+u, CIZGI)
        t.elips(11, 3.8+b+u, 4.6, 2.8, sac); t.dik(7, 4+b+u, 2, 4, sac[1])
        if atki: t.dik(8, 10+b+u, 8, 2, atki[2])
    S.CIKIS, eski = CIKIS, S.CIKIS
    S.karakter(ad, c); S.CIKIS = eski

# ---------- boss mekânları ----------
def bahce():
    t = gok(('0a1420', '0f2028', '163430', '245040', '4a7a50'), (232, 40, 110, 3.8)); yildiz(t, 50, 40, 3)
    G = ramp('0c1c18', '16302a', '1f4634', '2f6440')
    tepe(t, lambda x: 66+math.sin(x*.05)*7+math.sin(x*.21)*3, G[0], G[1]); tepe(t, lambda x: 80+math.sin(x*.08+2)*4+math.sin(x*.3)*2, G[1], G[2])
    for x, i in ((20, 1), (296, 2), (262, 4)): agac(t, x, 94, 60, ramp('140f14', '261c1c', '3a2a24', '000000'), i, G)
    yer(t, ramp('14241c', '1f3a26', '2f5a30', '5e8a44'), 91, 2, [h('2f5a30'), h('5e8a44'), h('1f3a26')])
    yapistir(t, 'arena/agac', 122, 98, ton=(.72, .85, .9)); kaydet('bahce', t)

def tarla():
    t = gok(('1a0c14', '34121c', '5c1c22', '9c3f2e', 'd87a40'), (90, 74, 120, 3.4))
    tepe(t, lambda x: 76+math.sin(x*.03)*6, h('3a1420'), h('7a2a2a')); tepe(t, lambda x: 85+math.sin(x*.05+2)*3, h('240e18'), h('5c1c22'))
    yer(t, ramp('1c0c10', '34161a', '54241e', '8a4a2c'), 91, 6)
    q = random.Random(5)
    for _ in range(90): x = q.randrange(W); y = 93-q.randint(0, 2); t.cizgi(x, y, x+q.randint(-2, 2), y-q.randint(4, 11), q.choice((h('8a5a2c'), h('5c3420'), h('b88040'))))
    for x, k in ((226, 1.0), (268, .7)):                                                          # iki sunak: biri tütüyor
        for i in range(3): t.elips(x+(i-1)*9*k, 90, 7*k, 5*k, TAS)
        t.dik(x-13*k, 80, int(26*k), 5, TAS[2]); t.dik(x-13*k, 80, int(26*k), 1, TAS[3])
    kaydet('tarla', t)

def orman():
    t = gok(('060a10', '0a1218', '101e22', '1a3030', '2c4a40'), (160, 60, 90, 3.6))
    for k, (r, n, b) in enumerate(((ramp('12201f', '162826', '1b302c', '000000'), 15, 80), (ramp('0a1414', '0e1b1a', '142422', '000000'), 9, 104))):
        q = random.Random(11+k)
        for i in range(n):
            x = i*W/n+q.randint(-6, 6)
            if k and 110 < x < 210: continue
            agac(t, x, 94, b, r, i*7+k, [r[0], r[0], r[1], r[2]] if k == 0 else None)
    yer(t, ramp('080d0e', '101a18', '1a2a22', '34503a'), 91, 8, [h('1a2a22'), h('34503a')]); kaydet('orman', t)

def kuleler(ad, irmak):
    t = gok(('0d0a16', '1d0f1e', '3d1525', '6a2030', '9c3f2e'), (210, 40, 130, 3.9)); yildiz(t, 50, 50, 8, (GECE[3], KIZIL[2], KEMIK[1]))
    for i, x in enumerate((14, 50, 96, 226, 268, 304)): kule(t, x, 88, 34+(i*17) % 26, 11, h('4a1a28'), h('8a3030'), i)
    tepe(t, lambda x: 86, h('2c1020'), h('6a2230'))
    for i, x in enumerate((30, 78, 248, 294)): kule(t, x, 94, 58+(i*13) % 22, 19, h('1c0c18'), h('5c1c28'), i+20)
    if irmak:
        t.dik(0, 88, W, 8, KIZIL[1])
        for i in range(60): t.dik((i*53) % W, 88+(i*5) % 8, 3+i % 6, 1, KIZIL[2 if i % 3 else 3])
    yer(t, ramp('12080e', '241018', '3a1a20', '6a3430'), 95 if irmak else 91, 4); kaydet(ad, t)

def kitaplik():
    t = Tuval(W, H); D = ramp('0e0c1c', '181530', '241f48', '3c3470'); t.dik(0, 0, W, H, D[0]); q = random.Random(6)
    for x0 in range(4, W, 52):                                                                     # raflar
        t.dik(x0, 4, 44, 88, D[1]); t.dik(x0, 4, 2, 88, D[3]); t.dik(x0+42, 4, 2, 88, D[2])
        for y0 in range(8, 88, 14):
            t.dik(x0+2, y0+12, 40, 2, D[3]); x = x0+3
            while x < x0+39:
                g, b = q.randint(2, 4), q.randint(6, 11); r = q.choice((KIZIL, LAPIS, GECE, KIL, HAYAL))
                if q.random() < .86: t.dik(x, y0+12-b, g, b, r[1]); t.dik(x, y0+12-b, 1, b, r[2]); t.dik(x, y0+14-b, g, 1, r[0])
                x += g+(1 if q.random() < .2 else 0)
    t.a[:, :, :3] = (t.a[:, :, :3]*np.clip(1.05-np.abs(YX[1]-160)/240-np.clip(30-YX[0], 0, 30)/60, .2, 1)[:, :, None]).astype(np.uint8)
    yer(t, ramp('0c0a18', '1a1630', '2a2450', '5e4d8a'), 92, 3); kaydet('kitaplik', t)

def tapinak():
    t = gok(('0c080c', '180e10', '2c1814', '4a2818', '7a4420'), (160, 74, 100, 3.6))
    for x in (18, 62, 100, 220, 258, 302):
        r = ramp('1c1210', '36221a', '583824', '8a5c34') if x in (100, 220) else ramp('140d0e', '261814', '3a241a', '583824')
        t.cokgen([(x-7, 8), (x+7, 8), (x+7, 92), (x-7, 92)], r); t.dik(x-10, 14, 20, 4, r[2]); t.dik(x-10, 14, 20, 1, r[3]); t.dik(x-10, 87, 20, 5, r[1]); t.dik(x-10, 87, 20, 1, r[3])
        for y in range(26, 86, 12): t.dik(x-7, y, 14, 1, r[0])
    t.dik(0, 0, W, 12, h('0c080c')); t.dik(0, 12, W, 1, h('583824'))
    yer(t, ramp('140d0e', '2a1a14', '46291a', '8a5c34'), 92, 9)
    for i in range(3): t.dik(112-i*6, 90+i*3, 96+i*12, 3, KIL[1-min(i, 1)]); t.dik(112-i*6, 90+i*3, 96+i*12, 1, KIL[2])
    kaydet('tapinak', t)

def vadi():
    t = gok(('241c2c', '4a3240', '86584c', 'c8905c', 'f0c888'), (160, 60, 120, 3.6))
    tepe(t, lambda x: 44+abs(x-160)*-.16+math.sin(x*.09)*4+18, h('6a4a4c'), h('a87a60')); tepe(t, lambda x: 88-max(0, abs(x-160)-54)*.62+math.sin(x*.16)*3, h('3a2a34'), h('7a5650'), h('54404a'))
    yer(t, ramp('2a2028', '4a3a40', '6e5a56', 'a89078'), 91, 5); q = random.Random(3)
    for _ in range(26): x = q.randrange(W); g = q.randint(2, 5); t.elips(x, 95+q.randint(0, 8), g, g*.7, TAS)
    kaydet('vadi', t)

def tahtodasi():
    t = gok(('05040b', '0a0818', '151034', '271c5a', '46359a'), (160, 40, 100, 3.6)); yildiz(t, 110, 88, 13, (GECE[3], LAPIS[3], KEMIK[3]))
    for i, x in enumerate((26, 60, 92, 228, 260, 294)):
        b = 50+(i*19) % 24; r = ramp('0a0818', '151034', '221a52', '4a3aa0'); t.cokgen([(x-8, 94), (x-3, 94-b), (x, 88-b), (x+3, 94-b), (x+8, 94)], r)
    yer(t, ramp('07060f', '100d24', '1c1640', '46359a'), 92, 2); yapistir(t, 'arena/taht', 160, 96, ton=(.75, .75, .85)); kaydet('tahtodasi', t)

def zindan():
    t = Tuval(W, H); q = random.Random(9)
    for y in range(0, H, 10):
        for x in range(-10, W, 20): xx = x+(y//10 % 2)*10; r = ramp('0d1018', '161c28', '222c3c', '36465a'); t.dik(xx, y, 19, 9, r[q.choice((0, 1, 1))]); t.dik(xx, y, 19, 1, r[2])
    m = np.clip(1.25-np.hypot(YX[1]-160, (YX[0]-40)*1.3)/130, .25, 1.15); t.a[:, :, :3] = np.clip(t.a[:, :, :3]*m[:, :, None], 0, 255).astype(np.uint8); t.a[:, :, 3] = 255
    yer(t, ramp('0a0d14', '161c28', '26303f', '4c6078'), 92, 3); kaydet('zindan', t)

def deniz():
    t = gok(('08121a', '0e1e2a', '16303c', '224850', '3a6a68'), (160, 70, 130, 3.2))
    for i in range(7): bulut(t, i*50-20, 22+i % 3*5, 60, ramp('08121a', '0e1a24', '162834', '22404a'), i)
    for k, (y, r) in enumerate(((78, '16383f'), (86, '104048'), (93, '0a2a34'))):
        tepe(t, lambda x: y+math.sin(x*.09+k*2)*2+math.sin(x*.03+k)*2, h(r), HAYAL[1 if k < 2 else 0])
        for i in range(40): t.dik((i*67+k*23) % W, y+5+(i*7) % 14, 3+i % 5, 1, HAYAL[0])
    kaydet('deniz', t)

def bosluk():
    t = gok(('040309', '040309', '08060f', '0e0a1a', '1a1230'), (160, 62, 100, 3.2)); yildiz(t, 40, 90, 21, (GECE[1], GECE[2]))
    q = random.Random(2)
    for x in range(W):
        if BAYER[0, x % 4] < .7: t.px(x, 96, GECE[2])
    for _ in range(80): t.dik(q.randrange(W), 97+q.randint(0, 12), q.randint(1, 6), 1, GECE[q.randint(0, 1)])
    kaydet('bosluk', t)

if __name__ == '__main__':
    os.makedirs(CIKIS, exist_ok=True)
    savas(); dokuma(); ic('ev', False); ic('ev_gunduz', True); kuyu(); saft(); ay()
    koy('koy_gece', (('0d0a16', '1d0f1e', '3d1525', '6a2030', '9c3f2e'), (196, 60, 130, 3.4)), (h('2c1020'), h('6a2230')), (h('1c0c18'), h('5c1c28')),
        ramp('140a12', '2a1420', '44202a', '7a3a34'), [h('44202a'), h('5c1c28')], ramp('1a0f1a', '2c1a28', '44283a', '000000'), ramp('140c14', '28141e', '3c1c26', '7a3a34'), ATES, yildizli=True, ayri=True)
    koy('koy_safak', (('2a2450', '5a3a6e', 'a05a78', 'e08a70', 'ffc880'), (220, 72, 130, 3.4)), (h('6a4a78'), h('b07888')), (h('46406a'), h('7a5a80')),
        ramp('2a2a38', '3e4448', '5a6a50', '9aa060'), [h('5a6a50'), h('9aa060')], ramp('4a3448', '7a5660', 'a87a70', 'd8a888'), ramp('3a2438', '5c3440', '8a4c44', 'd08860'))
    koy('koy_sabah', (('5aa0d0', '80bcdc', 'a8d4e4', 'd0e8e4', 'f8f0d0'), None), (h('7ab0a8'), h('a8d0b8')), (h('5a946c'), h('8abc78')),
        ramp('4a5a30', '6a7a3a', '8aa048', 'c0cc68'), [h('8aa048'), h('c0cc68'), h('6a7a3a')], ramp('8a6a50', 'b89470', 'd8bc90', 'f4e0b8'), ramp('5a3428', '8a4c34', 'b46c40', 'e09c58'), gunes=((250, 24, 9, 9), ramp('ffe8a0', 'fff4c8', 'fffce8', 'ffffff')))
    koylu('cocuk', LAPIS, ramp('33241b', '4d3828', '6b5038', '94704c'), 4); koylu('komsu', KIL, ramp('55525e', '85828f', 'b5b2bc', 'e4e2e8'), 0, BRONZ); koylu('koylu', ZEHIR, ramp('1c1410', '33241b', '4d3828', '6b5038'))
    bahce(); tarla(); orman(); kuleler('kuleler', False); kuleler('irmak', True); kitaplik(); tapinak(); vadi(); tahtodasi(); zindan(); deniz(); bosluk()

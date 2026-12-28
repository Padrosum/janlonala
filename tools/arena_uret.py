#!/usr/bin/env python3
"""Boss arenalarının zemin resimleri (320x240) ve dekorları -> assets/sprites/arena/*.png
Kullanım: python3 tools/arena_uret.py   (Pillow + numpy). Hücre haritaları: scripts/arena_harita.gd"""
import math, random, os
import numpy as np
from PIL import Image
import sprite_uret as S
from sprite_uret import Tuval, ramp, h, KEMIK, KIZIL, BRONZ, TAS, HAYAL, ZEHIR, GECE, ATES, CIZGI

CIKIS = os.path.join(S.CIKIS, 'arena')
W, H = 320, 240

def kaydet(ad, t): Image.fromarray(t.a).save(os.path.join(CIKIS, ad+'.png'))

def gurultu(r, olcek):
    """Yumuşak değer gürültüsü, 0..1."""
    g = np.array([[r.random() for _ in range(W//olcek+2)] for _ in range(H//olcek+2)])
    y, x = np.mgrid[0:H, 0:W]/olcek
    i, j = y.astype(int), x.astype(int); fy, fx = y-i, x-j
    fy, fx = fy*fy*(3-2*fy), fx*fx*(3-2*fx)
    return (g[i, j]*(1-fx)+g[i, j+1]*fx)*(1-fy)+(g[i+1, j]*(1-fx)+g[i+1, j+1]*fx)*fy

def toprak(r, pal, ekstra=None):
    """Gürültüyle basamaklı renk geçişi + tek tük benek."""
    v = gurultu(r, 28)*.5+gurultu(r, 9)*.3+np.array([[r.random() for _ in range(W)] for _ in range(H)])*.2
    if ekstra is not None: v = v+ekstra
    t = Tuval(W, H); p = np.array(pal, np.uint8)
    t.a[:] = p[np.clip((v*len(pal)), 0, len(pal)-1).astype(int)]
    return t

def uzak(cx, cy, oran=1.0):
    y, x = np.mgrid[0:H, 0:W]; return np.hypot(x-cx, (y-cy)*oran)

def leke(t, r, cx, cy, n, yay, renkler):
    for _ in range(n):
        a, d = r.random()*math.tau, abs(r.gauss(0, 1))*yay
        b = r.choice([1, 1, 2, 3]) if d < yay else 1
        t.dik(cx+math.cos(a)*d, cy+math.sin(a)*d*.7, b, max(1, b-1), r.choice(renkler))

def levha(t, r, pal, boy=20, kay=True):
    """Kesme taş döşeme."""
    for j in range(H//boy+1):
        for i in range(-1, W//boy+1):
            x = i*boy+(boy//2 if j % 2 and kay else 0); y = j*boy; c = r.choice([1, 1, 2])
            t.dik(x, y, boy, boy, pal[c]); t.dik(x, y, boy, 1, pal[min(3, c+1)]); t.dik(x, y+boy-1, boy, 1, pal[0]); t.dik(x+boy-1, y, 1, boy, pal[0])
            for _ in range(boy*boy//40): t.px(x+r.randrange(1, boy-1), y+r.randrange(2, boy-1), pal[r.choice([0, 3, c])])

def catlak(t, r, x, y, n, k, a):
    yon = r.random()*math.tau
    for _ in range(n):
        t.px(x, y, k); t.px(x, y+1, a); yon += r.uniform(-.5, .5); x += math.cos(yon); y += math.sin(yon)

def cember(t, cx, cy, rad, c, kalin=1, atla=0):
    n = int(rad*7)
    for i in range(n):
        if atla and (i*atla//n) % 2: continue
        a = i/n*math.tau
        for k in range(kalin): t.px(cx+math.cos(a)*(rad-k), cy+math.sin(a)*(rad-k), c)

def kemik(t, x, y, r):
    a = r.random()*math.pi; dx, dy = math.cos(a)*4, math.sin(a)*3
    t.cizgi(x-dx, y-dy, x+dx, y+dy, KEMIK[1]); t.cizgi(x-dx, y-dy-1, x+dx, y+dy-1, KEMIK[2])
    for s in (-1, 1): t.dik(x+dx*s-1, y+dy*s-1, 2, 2, KEMIK[3])

def kafatasi(t, x, y):
    t.dik(x-3, y-3, 6, 4, KEMIK[2]); t.dik(x-2, y-4, 4, 1, KEMIK[3]); t.dik(x-2, y+1, 4, 1, KEMIK[1]); t.px(x-2, y-1, CIZGI); t.px(x+1, y-1, CIZGI)

# ---------- zeminler ----------
def fisilti():
    r = random.Random(1); d = uzak(160, 130, 1.3)
    t = toprak(r, ramp('16241a', '1c2f1f', '254028', '315232', '40683b'), np.clip(.16-d/900, -.2, .16))
    for _ in range(900):                                                   # ot
        x, y = r.randrange(W), r.randrange(H); c = r.choice(ramp('3a5e36', '4f7a42', '6a9450'))
        t.px(x, y, c); t.px(x+r.choice([-1, 1]), y-1, c); t.px(x, y-1, c)
    kok, isik = h('3a2a20'), h('6b4d34')
    for k in range(11):                                                    # ağacın kökleri çimeni yarar
        a = .15+k*.285; x, y = 160+math.cos(a)*10, 58+math.sin(a)*4; uz = r.randint(45, 105)
        for i in range(uz):
            kal = max(1, int(5*(1-i/uz)))
            t.dik(x, y+1, kal, kal, h('142016')); t.dik(x, y, kal, max(1, kal-1), kok); t.px(x, y, isik)
            a += r.uniform(-.17, .17); x += math.cos(a); y += math.sin(a)*.75
    for _ in range(46):                                                    # çiçekler
        x, y = r.randrange(8, W-8), r.randrange(8, H-8); c = r.choice(['e8e0d0', 'd8a0b8', 'f3cf72'])
        for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)): t.px(x+dx, y+dy, h(c))
        t.px(x, y, h('b06a30'))
    for _ in range(12):                                                    # ısırılmış, çürümüş meyveler
        x, y = r.randrange(80, 240), r.randrange(70, 150); t.dik(x, y, 3, 3, KIZIL[1]); t.px(x, y, KIZIL[3]); t.px(x+2, y+1, KEMIK[2])
    kaydet('zemin_fisilti', t)

def kayin():
    r = random.Random(2); t = toprak(r, ramp('2c1f16', '3a2a1c', '483422', '58412a'))
    for j in range(0, H, 12):                                              # saban izleri
        for x in range(W):
            y = j+round(math.sin(x*.03+j)*1.5)
            t.dik(x, y, 1, 3, h('21170f')); t.px(x, y+3, h('6d5234')); t.px(x, y+4, h('5e462c'))
            if r.random() < .10 and math.hypot(x-160, (y-115)*1.3) > 62:   # biçilmiş ekin sapları
                b = r.randint(3, 7) if min(x, W-x) > 44 else r.randint(6, 12); c = r.choice(ramp('8c6a3c', 'a8854a', 'c4a160'))
                t.cizgi(x, y+3, x+r.choice([-1, 0, 1]), y+3-b, c); t.px(x, y+2-b, h('e0c47c'))
    leke(t, r, 160, 112, 900, 24, [KIZIL[0], KIZIL[0], KIZIL[1], h('2a0d16')])  # Habil'in kanı
    for k in range(7):                                                     # kan karıklara sızar
        y = 66+k*14; uz = r.randint(25, 75); s = r.choice([-1, 1])
        for i in range(uz): t.dik(160+s*i, y+math.sin(i*.2), 1, 2, KIZIL[1 if i % 5 else 2])
    for x, y in ((146, 108), (178, 124), (158, 96)): kemik(t, x, y, r)
    kaydet('zemin_kayin', t)

DIKEN = {(2, 6), (1, 7), (8, 1), (9, 1), (12, 1), (13, 1), (17, 8), (18, 8), (17, 9), (3, 11), (4, 11), (4, 12), (14, 12), (15, 12), (7, 13)}
def canavar():
    r = random.Random(3); d = uzak(160, 118, 1.25)
    t = toprak(r, ramp('0f1817', '15211d', '1d2c24', '28392b', '3a4230', '4a4a34'), np.clip(.24-d/520, -.22, .24))
    for _ in range(650):                                                   # yapraklar
        x, y = r.randrange(W), r.randrange(H); c = r.choice(ramp('5a3a22', '6e4a28', '3f5230', '7a5a2c')); t.px(x, y, c); t.px(x+1, y, c)
    for cx, cy in ((112, 84), (206, 96), (140, 168), (216, 170)):          # pençe izleri
        for k in range(4): t.cizgi(cx+k*6, cy, cx+k*6-9, cy+22-k*2, h('0c1312'), 2); t.cizgi(cx+k*6+2, cy, cx+k*6-7, cy+22-k*2, h('565238'))
    leke(t, r, 168, 122, 260, 15, [KIZIL[0], KIZIL[1]])
    for _ in range(16): kemik(t, r.gauss(165, 42), r.gauss(118, 30), r)
    for x, y in ((138, 112), (190, 136), (176, 92)): kafatasi(t, x, y)
    for i, j in DIKEN:                                                     # dikenli çalı
        for _ in range(7):
            x, y = i*16+r.randrange(16), j*16+r.randrange(16); a = r.random()*3.14; px, py = x, y
            for k in range(13):
                t.px(x, y, h('1c1218')); t.px(x, y-1, h('6e3040') if k % 4 else h('d08a7a')); a += .22; x += math.cos(a); y += math.sin(a)*.8
    kaydet('zemin_canavar', t)

def nephilim():
    r = random.Random(4); p = ramp('2a1a1f', '3a262b', '4a3237', '5e4246'); t = Tuval(W, H); levha(t, r, p, 20)
    for k, c in ((104, p[0]), (102, h('7c5450')), (70, p[0]), (68, h('7c5450'))): cember(t, 168, 120, k, c, 2)
    for i in range(24):                                                    # halka içi dişler
        a = i/24*math.tau; t.cizgi(168+math.cos(a)*74, 120+math.sin(a)*74, 168+math.cos(a)*97, 120+math.sin(a)*97, p[0], 2)
    for _ in range(13): catlak(t, r, r.randrange(30, 290), r.randrange(20, 220), r.randint(18, 50), CIZGI, p[3])
    leke(t, r, 168, 48, 420, 17, [KIZIL[0], KIZIL[1]]); leke(t, r, 120, 160, 200, 13, [KIZIL[0], KIZIL[1]])
    t.elips(160, 38, 27, 12, ramp('24161a', '33211f', '463027', '5a4030'))  # annenin mezarı
    for i in range(12): a = i/12*math.tau; t.elips(160+math.cos(a)*28, 38+math.sin(a)*13, 3, 2.4, TAS)
    for x, y in ((150, 38), (168, 36), (160, 42)): kemik(t, x, y, r)
    for _ in range(15): kemik(t, r.randrange(24, 296), r.randrange(24, 216), r)
    kaydet('zemin_nephilim', t)

def kule():
    r = random.Random(5); t = toprak(r, ramp('23121c', '301a26', '3e2431', '50303d'))
    for _ in range(18): kemik(t, r.randrange(W), r.randrange(H), r)
    for x, y in ((40, 60), (28, 170), (290, 80), (276, 190), (130, 50), (206, 200), (190, 60)): kafatasi(t, x, y)
    for i0 in (4, 14):                                                     # iki kan yatağı: 4-5 ve 14-15. sütun
        for y in range(H):
            a = i0*16+round(math.sin(y*.07+i0)*2); b = i0*16+32+round(math.sin(y*.06+i0*2)*2)
            t.dik(a-3, y, 3, 1, h('180a12')); t.dik(b, y, 3, 1, h('6b4048'))
            for x in range(a, b): t.px(x, y, [KIZIL[0], h('561624'), KIZIL[1], h('86222d')][min(3, int(2.0+1.3*math.sin(y*.11+x*.23)+r.random()*.9)) if a+2 < x < b-2 else 0])
        for k in range(16):                                                # köprü: üst üste kaburga ve tahta
            y = 94+k*3; c = KEMIK if k % 5 == 0 else ramp('2c1a14', '4a2e20', '6a4630', '8a6242')
            t.dik(i0*16-5, y, 42, 3, c[1]); t.dik(i0*16-5, y, 42, 1, c[2])
        for y in (92, 143): t.dik(i0*16-6, y, 44, 2, CIZGI)
    leke(t, r, 168, 118, 500, 26, [KIZIL[0], KIZIL[1], h('2a0d16')])
    kaydet('zemin_kule', t)

MUHUR = [(10, 3), (5, 7), (15, 7), (10, 11)]
def azazel():
    r = random.Random(6); p = ramp('1a1330', '241b42', '2f2555', '40326e'); t = Tuval(W, H); levha(t, r, p, 16, False)
    m, a_, k_ = h('6a52b8'), h('9a84e0'), h('120c24'); cx, cy = 168, 120
    for rad, kal in ((108, 2), (92, 1), (50, 2), (44, 1)): cember(t, cx, cy, rad+1, k_, kal+2); cember(t, cx, cy, rad, m, kal)
    for i in range(36):                                                    # yazı halkası
        a = i/36*math.tau; x, y = cx+math.cos(a)*100, cy+math.sin(a)*100; r2 = random.Random(i % 7)
        for _ in range(7): t.px(x+r2.randint(-2, 2), y+r2.randint(-3, 3), a_)
    for k in range(7):                                                     # yedi köşeli yıldız
        a, b = k/7*math.tau-math.pi/2, (k+3)/7*math.tau-math.pi/2
        t.cizgi(cx+math.cos(a)*91, cy+math.sin(a)*91, cx+math.cos(b)*91, cy+math.sin(b)*91, h('4c3b8a'))
    for i, j in MUHUR:
        x, y = i*16+8, j*16+8; t.elips(x, y, 21, 21, [k_]*4); cember(t, x, y, 21, m, 2); cember(t, x, y, 14, h('4c3b8a'), 1, 24)
        for q in range(4): a = q*math.pi/2+i; t.cizgi(x, y, x+math.cos(a)*11, y+math.sin(a)*11, m)
        t.dik(x-1, y-1, 3, 3, a_)
    for _ in range(6): catlak(t, r, r.randrange(20, 300), r.randrange(20, 220), 22, k_, p[3])
    kaydet('zemin_azazel', t)

IZGARA = [(x, y) for y in (3, 11) for x in (3, 4, 5, 6, 13, 14, 15, 16)] + [(x, y) for x in (6, 13) for y in (4, 5, 9, 10)]
def baal():
    r = random.Random(7); p = ramp('171a18', '232825', '2f3631', '3f4840'); t = Tuval(W, H); levha(t, r, p, 20)
    for _ in range(20):                                                    # közlü çatlaklar
        x, y, a = r.randrange(W), r.randrange(H), r.random()*6.28
        for _ in range(r.randint(14, 40)):
            t.dik(x, y-1, 2, 3, h('140c0a')); t.px(x, y, ATES[r.choice([0, 1, 1])]); a += r.uniform(-.6, .6); x += math.cos(a); y += math.sin(a)
    for rad in (52, 48): cember(t, 168, 120, rad, BRONZ[1], 1)
    for i in range(16):                                                    # bereket güneşi: bronz başaklar
        a = i/16*math.tau; x1, y1 = 168+math.cos(a)*18, 120+math.sin(a)*18; x2, y2 = 168+math.cos(a)*44, 120+math.sin(a)*44
        t.cizgi(x1, y1, x2, y2, BRONZ[2] if i % 2 else BRONZ[0])
        for q in (.55, .75, .95): t.dik(x1+(x2-x1)*q-1, y1+(y2-y1)*q-1, 3, 2, BRONZ[2] if i % 2 else BRONZ[1])
    t.elips(168, 120, 13, 13, BRONZ)
    leke(t, r, 160, 46, 500, 22, [h('0d0b0b'), h('1a1413'), KIZIL[0]])      # ocağın önündeki kül
    for i, j in IZGARA:
        x, y = i*16, j*16; t.dik(x, y, 16, 16, h('0d0a0a')); t.dik(x, y, 16, 1, BRONZ[1]); t.dik(x, y+15, 16, 1, BRONZ[0])
        for q in range(0, 16, 4): t.dik(x+q, y, 2, 16, TAS[1]); t.dik(x+q, y, 1, 16, TAS[2])
        for q in range(3): t.px(x+3+q*4, y+4+q*3, ATES[1])
    kaydet('zemin_baal', t)

def lucifer():
    r = random.Random(8); p = ramp('10101f', '191a30', '232543', '32365c'); t = Tuval(W, H); levha(t, r, p, 32, False)
    for _ in range(420): t.px(r.randrange(W), r.randrange(H), r.choice([h('4a5088'), h('7088d0'), h('32365c')]))   # taşta kalan yıldızlar
    kizil = ramp('2a0d1a', '431425', '5c1c30', '7c2a3c')
    t.dik(144, 24, 48, 216, kizil[1])                                      # tahta giden halı
    for y in range(24, H):
        for x, c in ((144, BRONZ[1]), (146, BRONZ[2]), (189, BRONZ[2]), (191, BRONZ[1])): t.px(x, y, c)
        for x in range(150, 186):
            if (x+y) % 12 == 0 or (x-y) % 12 == 0: t.px(x, y, kizil[2])
    cx, cy = 168, 120; t.elips(cx, cy, 50, 50, [p[0]]*4); cember(t, cx, cy, 51, BRONZ[2], 2); cember(t, cx, cy, 46, BRONZ[0], 1)
    for k in range(8):                                                     # kırık sabah yıldızı
        a = k/8*math.tau-math.pi/2; u = 43 if k % 2 == 0 else 24
        q = [(cx+math.cos(a)*u, cy+math.sin(a)*u), (cx+math.cos(a+.39)*11, cy+math.sin(a+.39)*11), (cx, cy), (cx+math.cos(a-.39)*11, cy+math.sin(a-.39)*11)]
        t.cokgen(q, h('6a78b8') if k % 2 else h('a9b6e6'))
        t.cizgi(cx, cy, q[0][0], q[0][1], h('3c4480'))
    for k in range(5): catlak(t, r, cx-6+k*3, cy-4, 58, CIZGI, h('4a5088'))
    for s in (-1, 1):                                                      # yolunmuş tüyler
        for _ in range(20):
            x, y = cx+s*r.randint(58, 130), r.randrange(24, 220); a = r.random()*3; t.cizgi(x, y, x+math.cos(a)*6, y+math.sin(a)*4, h('5a5470')); t.px(x, y, h('c8c4d8'))
    kaydet('zemin_lucifer', t)

def baba():
    """Yakılmış tapınağın avlusu: çatlak levhalar, kül ve ortada boş kalmış bir çember; çevresi taş dolu."""
    r = random.Random(9); p = ramp('27221e', '37312b', '4a423a', '615749'); t = Tuval(W, H); levha(t, r, p, 24)
    d = uzak(168, 128, 1.15)
    for _ in range(26): catlak(t, r, r.randrange(W), r.randrange(H), r.randint(18, 60), h('171310'), p[3])
    leke(t, r, 168, 44, 1500, 40, [h('15110f'), h('1d1714'), h('28201b')])     # heykelin külü
    for _ in range(90):
        a = r.random()*math.pi; u = r.uniform(18, 62); t.px(168+math.cos(a)*u*1.4, 36+math.sin(a)*u, ATES[r.choice([0, 0, 1])])
    leke(t, r, 168, 132, 260, 12, [KIZIL[0], KIZIL[0], KIZIL[1]])
    for _ in range(420):                                                   # atılmış taşlar: çocuğun durduğu yer boş
        x, y = r.randrange(6, W-6), r.randrange(30, H-6); u = d[y, x]
        if u < 46 or r.random() > (1.15-abs(u-72)/70): continue
        b = r.choice([1, 1, 2, 2, 3]); t.dik(x-1, y+b, b*2+1, 1, h('14110f')); t.elips(x, y, b+.6, b*.8+.4, p); t.px(x-1, y-1, h('7a6f60'))
    for i in range(70):                                                    # kaçanların ayak izleri
        a = r.random()*math.tau; u = r.uniform(85, 150); x, y = 168+math.cos(a)*u, 128+math.sin(a)*u*.8; t.dik(x, y, 2, 3, p[0]); t.dik(x+4, y+2, 2, 3, p[0])
    kaydet('zemin_baba', t)

# ---------- dekor: alt kenar yere oturur ----------
def yanmis_heykel():
    """Baal'in yakılmış heykeli: gövde ayakta, baş ve bir kol kopmuş, içi kor."""
    IS = ramp('121413', '272a27', '474636', '7d7048'); t = Tuval(84, 84)
    t.cokgen([(8, 80), (12, 70), (72, 70), (76, 80)], TAS); t.dik(8, 78, 68, 4, TAS[1]); t.dik(12, 69, 60, 2, TAS[3])
    t.cokgen([(22, 70), (24, 40), (30, 26), (54, 24), (60, 38), (62, 70)], IS)
    t.elips(42, 56, 13, 12, [h('0d0808')]*4); t.elips(42, 59, 10, 8, [ATES[0]]*4); t.elips(42, 62, 7, 5, [ATES[1]]*4); t.elips(42, 64, 4, 3, [ATES[2]]*4)
    for x in (34, 40, 46): t.dik(x, 44, 2, 24, IS[1])
    t.cizgi(26, 36, 14, 46, IS[2], 8); t.cizgi(14, 46, 12, 58, IS[1], 7); t.cokgen([(54, 26), (66, 30), (64, 40), (57, 38)], IS)            # sağ kolun yalnız omzu
    for x, y in ((66, 33), (65, 37), (62, 40)): t.px(x, y, ATES[2])
    t.cokgen([(32, 26), (34, 12), (39, 17), (44, 9), (48, 18), (52, 14), (53, 25)], IS)                                                    # kırık boyun
    t.cizgi(33, 24, 40, 42, CIZGI, 2); t.cizgi(40, 42, 32, 60, CIZGI); t.cizgi(52, 28, 48, 42, CIZGI)
    for x, y in ((36, 32), (39, 40), (36, 50), (51, 32), (49, 40)): t.px(x, y, ATES[1]); t.px(x+1, y, ATES[2])
    t.cizgi(66, 72, 80, 66, KEMIK[1], 4); t.cizgi(80, 66, 82, 58, KEMIK[2], 2)                                                              # yere düşmüş boynuz
    t.cizgile(); kaydet('yanmis_heykel', t)
def dekor():
    r = random.Random(11); KB = ramp('2a1a16', '452c20', '66452e', '8a6442')
    t = Tuval(128, 120)                                                    # Yasak Ağaç
    t.cokgen([(52, 116), (56, 90), (52, 66), (60, 56), (70, 56), (76, 68), (72, 92), (78, 116)], KB)
    for x1, y1, x2, y2, k in ((60, 70, 30, 44, 5), (68, 68, 98, 42, 5), (64, 60, 62, 28, 6), (42, 54, 20, 52, 3), (88, 50, 110, 54, 3), (56, 112, 38, 118, 5), (74, 112, 92, 118, 5)): t.cizgi(x1, y1, x2, y2, KB[1], k); t.cizgi(x1-1, y1-1, x2-1, y2-1, KB[2], max(1, k-3))
    for _ in range(3): t.cizgi(60+_*4, 72, 59+_*4, 108, KB[0])
    Y = ramp('17301f', '24482a', '376636', '568a45')
    for x, y, a, b in ((26, 46, 23, 17), (102, 46, 23, 17), (44, 28, 26, 19), (84, 28, 26, 19), (64, 20, 30, 18), (64, 40, 26, 14)): t.elips(x, y, a, b, Y)
    for _ in range(420):
        x, y = r.randrange(128), r.randrange(64)
        if t.a[y, x, 3] and t.a[y, x, 1] > t.a[y, x, 0]: t.px(x, y, r.choice(Y)); t.px(x+1, y, r.choice(Y[1:]))
    for x, y in ((22, 54), (40, 42), (60, 48), (80, 44), (100, 52), (112, 48), (52, 24), (88, 26), (70, 32)): t.elips(x, y, 3, 3, KIZIL); t.px(x-1, y-1, h('ffb0a0'))
    t.cizgile(); kaydet('agac', t)
    t = Tuval(30, 28); t.elips(15, 16, 12, 10, TAS); t.elips(11, 13, 7, 6, TAS); t.cizgi(17, 9, 14, 18, TAS[0]); t.cizgi(14, 18, 18, 24, TAS[0]); t.dik(18, 20, 5, 2, KIZIL[1]); t.dik(20, 18, 2, 3, KIZIL[1]); t.cizgile(); kaydet('kaya', t)
    t = Tuval(52, 78)                                                      # kara ağaç
    t.cokgen([(20, 75), (22, 40), (24, 14), (28, 14), (30, 40), (33, 75)], ramp('100f12', '1d1b1c', '2e2a26', '443d32'))
    for a in ((25, 46, 8, 30, 3), (27, 40, 44, 22, 3), (25, 26, 13, 10, 2), (27, 24, 38, 6, 2), (12, 33, 4, 36, 1), (40, 26, 48, 30, 1), (22, 72, 12, 76, 3), (30, 72, 42, 76, 3)): t.cizgi(*a[:4], h('1d1b1c'), a[4])
    for x, y, a, b in ((9, 27, 9, 6), (42, 19, 10, 7), (25, 9, 13, 7)): t.elips(x, y, a, b, ramp('0c1614', '142420', '1e342b', '2c4a38'))
    t.px(24, 38, ATES[2]); t.px(28, 38, ATES[2]); t.cizgile(); kaydet('kara_agac', t)
    t = Tuval(22, 40); B = ramp('2a1a1f', '4a3034', '74504e', 'a87c70')        # kırık kule sütunu
    t.cokgen([(4, 36), (4, 12), (7, 8), (10, 13), (14, 5), (18, 11), (18, 36)], B); t.dik(2, 33, 18, 5, B[2]); t.dik(2, 33, 18, 1, B[3]); kafatasi(t, 11, 22); t.cizgile(); kaydet('kirik_sutun', t)
    t = Tuval(34, 28)                                                      # ceset yığını
    for x, y, a, b in ((9, 20, 8, 5), (24, 20, 8, 5), (16, 14, 9, 6), (17, 22, 12, 4)): t.elips(x, y, a, b, r.choice([ramp('3a2228', '5c3a3e', '8a5e58', 'b08878'), ramp('2c1820', '4c2a34', '74444a', '9c6a64')]))
    for x, y in ((9, 15), (24, 16), (16, 8)): kafatasi(t, x, y)
    for x1, y1, x2, y2 in ((6, 22, 1, 14), (28, 21, 32, 12), (20, 12, 27, 5)): t.cizgi(x1, y1, x2, y2, h('8a5e58'), 2)
    t.dik(10, 24, 12, 1, KIZIL[1]); t.cizgile(); kaydet('yigin', t)
    t = Tuval(22, 48); M = ramp('1a1333', '2c2152', '46367e', '6a56b0')        # yazılı dikilitaş
    t.cokgen([(4, 44), (6, 10), (11, 3), (16, 10), (18, 44)], M); t.dik(2, 41, 18, 5, M[2]); t.dik(2, 41, 18, 1, M[3])
    for j in range(6):
        for i in range(3):
            if r.random() < .75: t.dik(8+i*2, 13+j*4, 1, r.choice([1, 2, 3]), HAYAL[3])
    t.cizgile(); kaydet('dikilitas', t)
    t = Tuval(80, 76)                                                      # Baal'in ocağı: boynuzlu ağız
    t.cokgen([(8, 72), (12, 34), (22, 20), (58, 20), (68, 34), (72, 72)], ramp('1c211e', '313a34', '4b574c', '6d7c68'))
    for s in (-1, 1):
        for i in range(24): a = i/24*1.7; t.dik(40+s*(18+math.sin(a)*17)-2, 22-(1-math.cos(a))*17, max(2, 6-i//5), max(2, 6-i//5), BRONZ[2 if i % 3 else 1])
        t.dik(40+s*13-3, 29, 7, 4, CIZGI); t.dik(40+s*13-2, 30, 5, 2, ATES[2])
    t.elips(40, 58, 19, 16, [h('140707')]*4); t.elips(40, 62, 15, 11, [ATES[0]]*4); t.elips(40, 65, 11, 8, [ATES[1]]*4); t.elips(40, 68, 7, 5, [ATES[3]]*4)
    for i in range(7): t.cokgen([(23+i*5, 44), (28+i*5, 44), (25.5+i*5, 51)], KEMIK[2])
    t.dik(14, 38, 52, 2, BRONZ[1]); t.dik(4, 70, 72, 5, ramp('1c211e', '313a34', '4b574c')[2]); t.dik(4, 70, 72, 1, h('6d7c68')); t.cizgile(); kaydet('ocak_agzi', t)
    t = Tuval(76, 88); N = ramp('0d0c1a', '1b1a34', '2f3060', '5560a0')        # gölge taht: kanat gibi açılan sivri arkalık
    for i, (dx, y) in enumerate(((0, 4), (8, 12), (16, 20), (24, 32), (31, 44))):
        for s in (-1, 1): t.cokgen([(38+s*dx-4, 74), (38+s*dx-4, y+12), (38+s*dx, y), (38+s*dx+4, y+12), (38+s*dx+4, 74)], N if i % 2 else ramp('15142a', '25264a', '3c4078', '6a78b8'))
    t.dik(22, 52, 32, 8, N[2]); t.dik(22, 52, 32, 1, BRONZ[2]); t.dik(26, 34, 24, 18, KIZIL[0]); t.dik(28, 36, 20, 14, KIZIL[1]); t.dik(20, 46, 5, 26, N[2]); t.dik(51, 46, 5, 26, N[2]); t.dik(20, 46, 5, 1, BRONZ[3]); t.dik(51, 46, 5, 1, BRONZ[3])
    for i in range(3): t.dik(14-i*5, 72+i*5, 48+i*10, 5, N[2 if i % 2 else 1]); t.dik(14-i*5, 72+i*5, 48+i*10, 1, N[3])
    for k in range(8): a = k/8*math.tau; t.cizgi(38, 22, 38+math.cos(a)*(7 if k % 2 == 0 else 4), 22+math.sin(a)*(7 if k % 2 == 0 else 4), h('cfe0ff'))
    t.cizgile(); kaydet('taht', t)
    t = Tuval(12, 14); t.elips(6, 8, 4, 4, KIZIL); t.px(4, 6, h('ffd0c0')); t.cizgi(6, 4, 7, 2, KB[2]); t.dik(8, 2, 3, 2, ZEHIR[2]); t.cizgile(); kaydet('meyve', t)

if __name__ == '__main__':
    os.makedirs(CIKIS, exist_ok=True)
    for f in (fisilti, kayin, canavar, nephilim, kule, azazel, baal, lucifer, baba, dekor, yanmis_heykel): f()

"""Logo, amblem, banner ve itch.io kapağı: oyunun kendi piksel çizimlerinden.  python3 tools/marka_uret.py"""
import math, os, random
from PIL import Image, ImageDraw, ImageFont, ImageEnhance

KOK = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SP = os.path.join(KOK, 'assets', 'sprites')
CIK = os.path.join(KOK, 'brand')
CIZGI = (18, 10, 20, 255)
ALTIN = [(255, 240, 178), (249, 214, 122), (240, 180, 80), (222, 132, 58), (186, 78, 44), (128, 40, 40)]
AY = [(255, 150, 104), (226, 82, 56), (178, 44, 44), (112, 24, 40)]
CELIK = [(255, 255, 255), (206, 212, 226), (130, 136, 160)]

def sp(ad): return Image.open(os.path.join(SP, ad + '.png')).convert('RGBA')
def boss(ad): return sp('boss_' + ad).crop((0, 0, 72, 80))
def renk(c, a=255): return tuple(c[:3]) + (a,)

# Harfler 17x30 kutuda, elle kurulmuş dik ve dikenli biçimler
G, Y = 17, 30
HARF = {
    'J': [[(9, 0), (17, 0), (15, 3), (15, 23), (11, 30), (4, 30), (0, 25), (0, 19), (5, 21), (6, 25), (9, 25), (10, 22), (10, 3)]],
    'A': [[(6, 0), (11, 0), (17, 30), (11, 30), (10, 23), (6, 23), (5, 30), (0, 30)]],
    'N': [[(0, 0), (5, 0), (12, 16), (12, 3), (10, 0), (17, 0), (17, 30), (13, 30), (5, 13), (5, 30), (0, 30)]],
    'L': [[(0, 0), (7, 0), (5, 3), (5, 25), (12, 25), (17, 20), (16, 30), (0, 30)]],
}
DELIK = {'A': [(8, 8), (9, 8), (10, 18), (7, 18)]}

def disci(im, r=CIZGI, kal=1):
    a = im.getchannel('A'); w, h = im.size; o = im.copy(); p = a.load(); q = o.load()
    for y in range(h):
        for x in range(w):
            if p[x, y] == 0 and any(0 <= x+i < w and 0 <= y+j < h and p[x+i, y+j] > 0 for i in range(-kal, kal+1) for j in range(-kal, kal+1)): q[x, y] = r
    return o

def ay_kilic(im, cx, cy, R, ust, alt):
    """Kızıl Ay tutulması ve içinden aşağı inen kılıç."""
    q = im.load()
    for y in range(-R, R+1):
        for x in range(-R, R+1):
            u = math.hypot(x, y); ic = math.hypot(x*1.0, y-1)
            if u <= R+.3 and ic > R*.58:
                k = (x+y)/(R*1.42)*1.5+1.5+(.45 if (x+y) % 2 else 0)
                q[cx+x, cy+y] = renk(AY[max(0, min(3, int(k)))])
            elif u <= R: q[cx+x, cy+y] = (26, 10, 24, 255)
    for x, y, r in ((-R*.62, -R*.5, 2), (R*.72, R*.35, 2), (-R*.3, R*.78, 1), (R*.5, -R*.62, 1)):
        for i in range(-r, r+1):
            for j in range(-r, r+1):
                if i*i+j*j <= r*r: q[int(cx+x+i), int(cy+y+j)] = renk(AY[2] if x < 0 else AY[3])
    t = Image.new('RGBA', im.size); s = t.load(); g = max(1, R//9)
    kab = cy-ust+max(9, R//2+2)
    for y in range(cy-ust, cy+alt+1):
        if y < kab:
            for x in range(-g, g+1): s[cx+x, y] = renk(ALTIN[4] if (y//2) % 2 else ALTIN[5])
        else:
            kalan = cy+alt-y; w = min(g+1, kalan//2)
            for x in range(-w, w+1): s[cx+x, y] = renk(CELIK[0] if x == 0 else CELIK[1] if x < 0 else CELIK[2])
    for x in range(-g-6, g+7):
        for j in range(g+1): s[cx+x, kab-1+j+(1 if abs(x) > g+4 else 0)] = renk(ALTIN[1] if j == 0 else ALTIN[3])
    for x in range(-g-1, g+2):
        for j in range(-g-1, g+2):
            if abs(x)+abs(j) <= g+1: s[cx+x, cy-ust+j] = renk(AY[0] if x+j < 0 else AY[1])
    im.alpha_composite(disci(t))

def yazi(d_im, xy, s, z, c, golge=CIZGI):
    f = ImageFont.truetype(os.path.join(KOK, 'assets', 'font', 'Jersey10.ttf'), z)
    d = ImageDraw.Draw(d_im); d.fontmode = '1'; gen = [int(d.textlength(k, font=f))+1 for k in s]
    for gol in (True, False):                                       # harf harf: aralarda hep bir piksel kalsın
        x, y = int(xy[0]-sum(gen)/2), xy[1]
        for k, g in zip(s, gen):
            if gol: [d.text((x+i, y+j), k, font=f, fill=golge) for i, j in ((-1, 0), (1, 0), (0, -1), (0, 1), (1, 1))]
            else: d.text((x, y), k, font=f, fill=c)
            x += g

def logo(alt_yazi=True):
    rnd = random.Random(7); W, H = 236, 92; im = Image.new('RGBA', (W, H)); R = 21; ust = 20
    gen = [G]*4+[2*R+1]+[G]*4; x = (W-sum(gen)-8*4)//2
    for c, w in zip('JANLONALA', gen):
        if c == 'O': orta = x+R
        else:
            m = Image.new('L', (G+1, Y+1)); d = ImageDraw.Draw(m)
            for p in HARF[c]: d.polygon(p, fill=255)
            if c in DELIK: d.polygon(DELIK[c], fill=0)
            q = m.load(); hed = im.load()
            for j in range(Y+1):
                for i in range(G+1):
                    if not q[i, j]: continue
                    k = j/Y*5+(.5 if (i+j) % 2 else 0)
                    ren = ALTIN[min(5, int(k))]
                    if i == 0 or not q[i-1, j]: ren = ALTIN[max(0, min(5, int(k))-1)]
                    if j > Y-8 and rnd.random() < (j-(Y-8))/13: continue            # altı yokluğa dağılır
                    hed[x+i, ust+j] = renk(ren)
        x += w+4
    im = disci(im); q = im.load()
    for _ in range(150):
        i = rnd.randrange(8, W-8); j = ust+Y+1+int(abs(rnd.gauss(0, 6)))
        if abs(i-orta) > R+4 and j < H-22 and q[i, j][3] == 0: q[i, j] = renk(ALTIN[5] if rnd.random() < .6 else ALTIN[4])
    ay = Image.new('RGBA', (W, H)); ay_kilic(ay, orta, ust+Y//2, R, 31, 37); im.alpha_composite(disci(ay))
    if alt_yazi: yazi(im, (W//2, H-17), 'DESCENT INTO NOTHINGNESS', 20, (240, 176, 140, 255))
    return im

def amblem(n=64, zemin=True):
    im = Image.new('RGBA', (n, n))
    if zemin: ImageDraw.Draw(im).rounded_rectangle((0, 0, n-1, n-1), 9, fill=(24, 12, 26, 255), outline=(94, 36, 44, 255))
    t = Image.new('RGBA', (n, n)); ay_kilic(t, n//2, n//2-1, 21, 26, 28); im.alpha_composite(disci(t)); return im

def sahne(w, h):
    gok = sp('menu_gok').crop((0, 0, 245, 270)); im = Image.new('RGBA', (w, h))
    ust = 270-h if h < 270 else 0
    for x in range(0, w, 245):
        im.alpha_composite(gok if (x//245) % 2 == 0 else gok.transpose(Image.FLIP_LEFT_RIGHT), (x, 0))
    for ad in ('menu_uzak', 'menu_orta'):
        k = sp(ad); im.alpha_composite(k.crop((0, ust, min(w, 520), 270)), (0, 0))
    return im

def koy(im, s, cx, taban, kat=1, isik=1.0):
    s = s.resize((s.width*kat, s.height*kat), 0); bb = s.getbbox()
    if isik < 1: a = s.getchannel('A'); s = ImageEnhance.Brightness(s.convert('RGB')).enhance(isik).convert('RGBA'); s.putalpha(a)
    im.alpha_composite(s.crop(bb), (max(0, int(cx-(bb[2]-bb[0])/2)), taban-(bb[3]-bb[1])))

def zemin(im, y):
    d = ImageDraw.Draw(im); r = random.Random(3)
    for x in range(im.width):
        t = y+int(2*math.sin(x*.05)+1.5*math.sin(x*.13)); d.line((x, t, x, im.height), fill=(14, 8, 16, 255)); im.putpixel((x, t), (132, 44, 44, 255))
        if r.random() < .05: im.putpixel((x, min(im.height-1, t+r.randrange(3, 14))), (64, 28, 38, 255))

def oyuncu(): return sp('oyuncu_0').crop((0, 0, 24, 28))

def banner(h):
    im = sahne(480, h); zemin(im, h-20)
    for ad, x in (('kule', 36), ('canavar', 134), ('azazel', 356)): koy(im, boss(ad), x, h-18, 1, .55)
    for ad, x in (('kayin', 88), ('nephilim', 182), ('baal', 298), ('fisilti', 424)): koy(im, boss(ad), x, h-13, 1, .8)
    koy(im, boss('lucifer'), 240, h-16)
    koy(im, oyuncu(), 240, h-3)
    L = logo(); im.alpha_composite(L, (122, max(0, (h-88-92)//2))); return im

def kapak():
    im = sahne(315, 250); zemin(im, 226)
    koy(im, boss('nephilim'), 48, 234, 2, .45); koy(im, boss('baal'), 268, 234, 2, .45)
    koy(im, boss('lucifer'), 157, 236, 2); koy(im, oyuncu(), 157, 249, 2)
    im.alpha_composite(logo(False).crop((0, 0, 236, 78)), (39, 4)); return im

def yaz(im, ad, k): im.resize((im.width*k, im.height*k), 0).save(os.path.join(CIK, ad+'.png'), optimize=True)

if __name__ == '__main__':
    os.makedirs(CIK, exist_ok=True)
    yaz(logo(), 'logo', 5); yaz(amblem(), 'icon', 8); yaz(banner(190), 'banner', 3); yaz(banner(240), 'social', 3); yaz(kapak(), 'itch-cover', 2)
    amblem().resize((256, 256), 0).save(os.path.join(KOK, 'assets', 'simge.png'))
    # Android: eski tip simge + uyarlanır simge (108 birim; ortadaki 66 birim her maskede görünür)
    A = os.path.join(KOK, 'assets', 'android'); os.makedirs(A, exist_ok=True)
    amblem().resize((192, 192), 0).save(os.path.join(A, 'simge_192.png'))
    on = Image.new('RGBA', (108, 108)); on.alpha_composite(amblem(zemin=False), (22, 22)); on.resize((432, 432), 0).save(os.path.join(A, 'simge_on.png'))
    Image.new('RGBA', (432, 432), (24, 12, 26, 255)).save(os.path.join(A, 'simge_arka.png'))

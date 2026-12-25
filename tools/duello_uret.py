#!/usr/bin/env python3
"""Düello arenalarının zeminleri (368x240) ve dekorları -> assets/sprites/arena/*.png
Kullanım: python3 tools/duello_uret.py   (Pillow + numpy). Haritalar: scripts/duello_harita.gd"""
import math, random, os, re
import numpy as np
from PIL import Image
import sprite_uret as S
import arena_uret as A
from sprite_uret import Tuval, ramp, h, KEMIK, KIZIL, LAPIS, BRONZ, KIL, TAS, GECE, ATES, CIZGI

W, H = 368, 240
CX, CY = 183.5, 119.5                                                     # tam orta: (11,7) hücresinin merkezi
A.W, A.H = W, H

def harita(tur):
    """Satırlar oyunun kendi dosyasından okunur: resimle engeller ayrılmasın."""
    m = open(os.path.join(os.path.dirname(__file__), '..', 'scripts', 'duello_harita.gd')).read()
    return re.findall(r'"([^"]+)"', m[m.index('tur = "%s"' % tur):].split('harita = [')[1].split(']')[0])
AVLU_H, HAVUZ_H, KOPRU_H = harita('avlu'), harita('havuz'), harita('kopru')

def yaz(ad, t, opak=False):
    if opak:
        assert t.a.shape == (H, W, 4) and (t.a[:, :, 3] == 255).all(), ad
    yol = os.path.join(A.CIKIS, ad + '.png')
    Image.fromarray(t.a).save(yol)
    print(os.path.relpath(yol))

def maske(harita, ch):
    """Haritadaki karakterlerin piksel maskesi (HxW)."""
    m = np.zeros((H, W), bool)
    for j, sat in enumerate(harita):
        for i, c in enumerate(sat):
            if c == ch: m[j*16:(j+1)*16, i*16:(i+1)*16] = True
    return m

def kenar_mesafe(m):
    """True bölgesi içinden False dışına (ve ekran sınırına) Manhattan uzaklığı."""
    d = np.where(m, 999, 0).astype(np.int32)
    d[0, :] = np.minimum(d[0, :], 1); d[-1, :] = np.minimum(d[-1, :], 1)
    d[:, 0] = np.minimum(d[:, 0], 1); d[:, -1] = np.minimum(d[:, -1], 1)
    for _ in range(28):
        d[1:, :] = np.minimum(d[1:, :], d[:-1, :] + 1)
        d[:-1, :] = np.minimum(d[:-1, :], d[1:, :] + 1)
        d[:, 1:] = np.minimum(d[:, 1:], d[:, :-1] + 1)
        d[:, :-1] = np.minimum(d[:, :-1], d[:, 1:] + 1)
    return d

def ayna4(a):
    """Sol-üst çeyreği dört yöne tam bakışımlı yansıt."""
    w2, h2 = W // 2, H // 2
    a[:h2, w2:] = a[:h2, w2-1::-1]
    a[h2:, :] = a[h2-1::-1, :]

# ---------- zeminler (368x240, tam opak) ----------
def avlu():
    """Şafak Avlusu: solgun sıcak gri mermer, bronz güneş rozeti, geometrik kenar şeridi."""
    r = random.Random(101)
    M = ramp('342f31', '453f40', '534c4c', '605857', '6e6663')              # solgun sıcak gri mermer
    B = ramp('4a2d1e', '7a4e2c', 'ab763c', 'd4a85a')                      # sıcak bronz kakma
    t = Tuval(W, H); A.levha(t, r, M[:4], 16, False)
    yy, xx = np.mgrid[0:H, 0:W]
    # merkeze oturan düzenli 16x16 mermer levhalar (yumuşak derz, düşük karşıtlık)
    for j in range(15):
        for i in range(23):
            x0, y0 = i * 16, j * 16
            c = M[2 if (i + j) % 2 == 0 else 1]
            t.dik(x0, y0, 16, 16, c)
            t.dik(x0, y0, 16, 1, M[3 if (i + j) % 2 == 0 else 2])
            t.dik(x0, y0, 1, 16, M[3 if (i + j) % 2 == 0 else 2])
            t.dik(x0, y0 + 15, 16, 1, M[0]); t.dik(x0 + 15, y0, 1, 16, M[0])
    # arena kenarını izleyen sekizgen geometrik bordür
    acik = ~maske(AVLU_H, '#')
    dm = kenar_mesafe(acik)
    t.a[(dm >= 5) & (dm <= 14)] = M[0]
    t.a[(dm == 5) | (dm == 14)] = B[1]
    t.a[(dm == 6) | (dm == 13)] = B[2]
    serit = (dm >= 8) & (dm <= 11)
    desen = (((xx + yy) % 8 == 0) | ((xx - yy) % 8 == 0)) & serit
    t.a[serit] = M[1]; t.a[desen] = B[1]
    t.a[serit & (((xx % 8 == 4) & (dm == 9)) | ((yy % 8 == 4) & (dm == 9)))] = B[2]
    # dört sütunu bağlayan ince avlu kakma çerçevesi
    for x in range(104, 264):
        for y in (69, 74, 165, 170): t.px(x, y, M[0])
        for y in (70, 73, 166, 169): t.px(x, y, M[3])
        for y in (71, 72, 167, 168): t.px(x, y, B[1])
    for y in range(72, 168):
        for x in (101, 106, 261, 266): t.px(x, y, M[0])
        for x in (102, 105, 262, 265): t.px(x, y, M[3])
        for x in (103, 104, 263, 264): t.px(x, y, B[1])
    # merkez bronz güneş rozeti (yarıçap 54, tam bakışımlı)
    d = np.hypot(xx - CX, yy - CY)
    aci = np.arctan2(yy - CY, xx - CX)
    t.a[d <= 55.0] = M[0]; t.a[d <= 52.0] = M[1]
    t.a[(d >= 50.0) & (d <= 53.0)] = B[1]; t.a[(d >= 51.0) & (d <= 52.0)] = B[2]
    t.a[(d >= 44.0) & (d <= 45.4)] = B[1]
    # 16 keskin güneş ışını (8 uzun ana/ara yönlerde, 8 kısa arada: tam bakışımlı)
    dilim = ((aci + math.pi + math.pi / 16.0) / math.tau * 16.0) % 1.0
    sapma = np.abs(dilim - .5)                                            # 0..0.5
    uzun = (np.floor((aci + math.pi + math.pi / 16.0) / math.tau * 16.0).astype(int) % 2) == 0
    u_rad = np.where(uzun, 43.2, 32.5)
    isin_g = np.where(uzun, .26, .20) * np.clip((u_rad - d) / (u_rad - 16.5), 0, 1)
    isin_m = (d >= 16.5) & (d <= u_rad) & (sapma <= isin_g)
    isin_ic = (d >= 18.0) & (d <= u_rad - 2.0) & (sapma <= isin_g * .38)
    t.a[isin_m] = B[1]
    t.a[isin_m & uzun] = B[2]
    t.a[isin_ic & uzun] = B[3]
    t.a[isin_ic & (~uzun)] = B[2]
    # iç güneş halkası ve göbek
    t.a[(d >= 15.5) & (d <= 18.0)] = B[0]; t.a[(d >= 16.3) & (d <= 17.3)] = B[2]
    t.a[d <= 15.5] = M[0]; t.a[d <= 13.5] = B[0]; t.a[d <= 10.5] = B[1]; t.a[d <= 6.8] = B[2]; t.a[d <= 3.0] = B[3]
    for k in range(32):                                                   # dış halka boncukları
        a = k / 32 * math.tau
        t.px(CX + math.cos(a) * 47.6, CY + math.sin(a) * 47.6, B[2] if k % 2 == 0 else B[1])
    # dört sütun altı yuvarlak kakma kaideler: (6,4), (16,4), (6,10), (16,10)
    for ci, cj in ((6, 4), (16, 4), (6, 10), (16, 10)):
        sx, sy = ci * 16 + 7.5, cj * 16 + 7.5
        ds = np.hypot(xx - sx, yy - sy)
        as_ = np.arctan2(yy - sy, xx - sx)
        t.a[ds <= 14.5] = M[0]; t.a[ds <= 12.6] = M[2]
        t.a[(ds >= 12.0) & (ds <= 13.6)] = B[2]; t.a[(ds >= 8.2) & (ds <= 9.2)] = B[1]
        t.a[ds <= 8.2] = M[1]
        t.a[(ds >= 9.0) & (ds <= 12.0) & (np.abs(np.sin(as_ * 4)) < .08)] = B[1]
    ayna4(t.a)                                                            # ana mimari ve süslemede kusursuz 4 yönlü bakışım
    # kısıtlı küçük rastgele ayrıntılar: mermerde ince eğik damarlar ve birkaç kılcal çatlak
    for _ in range(14):
        x, y = r.uniform(20, W - 20), r.uniform(18, H - 18)
        yon = r.choice([.45, -.45, .6, -.6])
        for _ in range(r.randint(14, 28)):
            ix, iy = int(round(x)), int(round(y))
            if 16 < ix < W - 16 and 16 < iy < H - 16 and np.hypot(ix - CX, iy - CY) > 57:
                if tuple(t.a[iy, ix]) in (M[1], M[2]): t.a[iy, ix] = M[3]
            yon += r.uniform(-.15, .15); x += math.cos(yon); y += math.sin(yon)
    for cx, cy in ((52, 44), (314, 196), (76, 184), (290, 58)):
        A.catlak(t, r, cx, cy, r.randint(10, 16), M[0], M[4])
    for _ in range(60):
        x, y = r.randrange(18, W - 18), r.randrange(18, H - 18)
        if np.hypot(x - CX, y - CY) > 58 and tuple(t.a[y, x]) in (M[1], M[2]): t.px(x, y, r.choice([M[0], M[3]]))
    yaz('zemin_avlu', t, True)

def havuz():
    """Durgun Su: ay ışıklı bahçe, biçilmiş çim, havuz çevresi taş yol, tam ~ hücrelerinde su."""
    r = random.Random(202)
    OT = ramp('15241b', '1b2e22', '223829', '2a4531', '34543b')           # sakin ay ışıklı çim
    YOL = ramp('252c31', '333c42', '424d54', '546168')
    SU = ramp('08171e', '0d232c', '13313b', '1b424c', '295965', '3f7682')
    t = Tuval(W, H)
    yy, xx = np.mgrid[0:H, 0:W]
    # düzenli biçilmiş bahçe çimi (yumuşak düşey biçim şeritleri, lekesiz)
    serit = (np.abs(xx - CX) // 16).astype(int) % 2
    t.a[:] = np.where(serit[..., None] == 0, np.array(OT[1], np.uint8), np.array(OT[2], np.uint8))
    # havuz (~) ve taş yürüyüş yolları
    acik = ~maske(HAVUZ_H, '#')
    dm = kenar_mesafe(acik)
    su_m = maske(HAVUZ_H, '~')
    sd_dis = kenar_mesafe(~su_m)
    dis_yol = (dm >= 1) & (dm <= 11)
    h_yol = (~su_m) & (sd_dis >= 1) & (sd_dis <= 18)
    yan_yol = (~su_m) & (np.abs(yy - CY) <= 15.5)
    yol_m = h_yol | yan_yol | dis_yol
    # bütün taş yolları uyumlu kesme taş döşemeyle doldur
    for j in range(0, H, 8):
        for i in range(0, W, 16):
            kay = 8 if (j // 8) % 2 else 0
            x0 = (i + kay) % W
            for y in range(j, min(H, j + 8)):
                for x in range(x0, min(W, x0 + 16)):
                    if not yol_m[y, x]: continue
                    c = YOL[1 if (i // 16 + j // 8) % 2 == 0 else 2]
                    if y == j: c = YOL[3]
                    elif y == j + 7 or x == x0 + 15: c = YOL[0]
                    t.a[y, x] = c
    # yol dış bordürleri
    t.a[dis_yol & (dm <= 3)] = YOL[0]                                     # duvar dibi koyu taş
    t.a[dis_yol & (dm == 4)] = YOL[2]
    t.a[dis_yol & (dm == 11)] = YOL[0]; t.a[dis_yol & (dm == 10)] = YOL[3]
    yd = kenar_mesafe(h_yol | yan_yol | su_m)
    t.a[(h_yol | yan_yol) & (yd == 1)] = YOL[0]
    t.a[(h_yol | yan_yol) & (yd == 2)] = YOL[3]
    # çitlerin ('b') altında düzenli koyu toprak yatak ve ince taş bordür
    cit_m = maske(HAVUZ_H, 'b')
    cd = kenar_mesafe(~cit_m)
    t.a[cit_m] = h('151e16')
    t.a[(~cit_m) & (cd == 1)] = YOL[1]
    t.a[(~cit_m) & (cd == 2)] = OT[0]
    # havuz: TAM ~ hücreleri, iç kenarda 5px taş küpeşte
    sd_ic = kenar_mesafe(su_m)
    t.a[su_m & (sd_ic == 1)] = YOL[0]
    t.a[su_m & (sd_ic >= 2) & (sd_ic <= 4)] = YOL[2]
    t.a[su_m & (sd_ic == 2)] = YOL[3]
    t.a[su_m & (sd_ic == 5)] = YOL[0]
    t.a[su_m & (sd_ic >= 2) & (sd_ic <= 4) & ((xx % 8 == 0) | (yy % 8 == 0))] = YOL[1]
    # su derinliği: kenardan içeri yumuşak basamaklar + sakin merkez ay ışığı
    su_ic = su_m & (sd_ic >= 6)
    t.a[su_ic] = SU[1]
    t.a[su_ic & (sd_ic == 6)] = h('050e14')                               # küpeşte dibi gölgesi
    t.a[su_ic & (sd_ic >= 10)] = SU[2]
    d_su = np.hypot((xx - CX) / 1.45, yy - CY)
    t.a[su_ic & (sd_ic >= 14) & (d_su < 21)] = SU[3]
    t.a[su_ic & (sd_ic >= 18) & (d_su < 11)] = SU[4]
    # küpeşte biçimini izleyen ince su halkası (kenarlara çarpmadan)
    t.a[su_ic & (sd_ic == 12)] = SU[3]
    t.a[su_ic & (sd_ic == 13) & ((xx + yy) % 2 == 0)] = SU[2]
    ayna4(t.a)                                                            # ana bahçe, yollar ve havuz tam bakışımlı
    # kısıtlı rastgele ayrıntılar: narin çim uçları, 4 nilüfer ve yumuşak ay parıltıları
    for _ in range(340):
        x, y = r.randrange(12, W - 12), r.randrange(12, H - 12)
        if not yol_m[y, x] and not su_m[y, x] and not cit_m[y, x] and cd[y, x] > 2:
            c = r.choice([OT[0], OT[3], OT[3], OT[4]])
            t.px(x, y, c)
            if r.random() < .6: t.px(x, y - 1, c)
    NY = ramp('143020', '1f492e', '2f663e', '4a8450')
    for nx, ny, nr in ((155, 106, 4.2), (213, 134, 4.0), (165, 135, 3.2), (204, 103, 3.0)):
        t.elips(nx, ny, nr, nr * .8, NY)
        t.px(nx + 2, ny, SU[2]); t.px(nx + 3, ny, SU[2])
    for fx, fy in ((154, 105), (212, 133)):                               # iki minik ay çiçeği
        for dx, dy in ((0, -1), (0, 1), (-1, 0), (1, 0)): t.px(fx + dx, fy + dy, h('cad8d2'))
        t.px(fx, fy, h('e8d898'))
    for rx, ry, rw in ((175, 116, 15), (179, 120, 10), (173, 124, 12), (184, 112, 7), (168, 121, 5)):
        t.dik(rx, ry, rw, 1, SU[5] if rw >= 10 else SU[4])
    yaz('zemin_havuz', t, True)

def kopru():
    """Kırık Köprü: mavi-mor yassı taş kıyılar, ortada uçurum, 2-4 ve 10-12. satırlarda iki köprü."""
    r = random.Random(303)
    T = ramp('15172c', '1e2240', '272c52', '343a6a', '475087')            # kıyı yassı taşları
    K = ramp('24263d', '353959', '495075', '616991', '828ab3')            # köprü taşları (belirgin)
    U = ramp('05050d', '090a18', '101228', '181c3a', '252b54')            # uçurum ve sis
    B = ramp('462c22', '704a34', '9c6c46', 'c29460')                      # sönük tunç vurgu
    t = Tuval(W, H)
    yy, xx = np.mgrid[0:H, 0:W]
    # iki kıyıda düzenli mavi-mor kesme taşlar
    for j in range(0, H, 16):
        for i in range(0, W, 16):
            c = T[2 if (i // 16 + j // 16) % 2 == 0 else 1]
            t.dik(i, j, 16, 16, c)
            t.dik(i, j, 16, 1, T[3]); t.dik(i, j, 1, 16, T[3])
            t.dik(i, j + 15, 16, 1, T[0]); t.dik(i + 15, j, 1, 16, T[0])
    # arena dış kenar şeridi
    acik = ~maske(KOPRU_H, '#')
    dm = kenar_mesafe(acik)
    t.a[(dm >= 4) & (dm <= 10)] = T[0]
    t.a[(dm == 4) | (dm == 10)] = T[4]
    t.a[(dm >= 6) & (dm <= 8)] = T[1]
    t.a[(dm == 7) & ((xx % 8 == 0) | (yy % 8 == 0))] = B[1]
    # köprü yaklaşım yolları (satır 2-4 ve 10-12): düzenli kademeli taş döşeme
    for y0 in (32, 160):
        for x_bas, x_bit in ((16, 160), (208, 352)):
            t.dik(x_bas, y0 + 1, x_bit - x_bas, 46, T[1])
            for y in (y0 + 1, y0 + 46): t.dik(x_bas, y, x_bit - x_bas, 1, T[0])
            for y in (y0 + 2, y0 + 45): t.dik(x_bas, y, x_bit - x_bas, 1, T[4])
            for y in (y0 + 4, y0 + 43): t.dik(x_bas, y, x_bit - x_bas, 1, B[1])
            for row in range(3):
                ry = y0 + 6 + row * 12; kay = 8 if row == 1 else 0
                for rx in range(x_bas - kay, x_bit, 16):
                    x1, x2 = max(x_bas, rx), min(x_bit, rx + 16)
                    if x2 <= x1: continue
                    c = T[2 if (row + rx // 16) % 2 == 0 else 1]
                    t.dik(x1, ry, x2 - x1, 12, c)
                    t.dik(x1, ry, x2 - x1, 1, T[3]); t.dik(x1, ry + 11, x2 - x1, 1, T[0])
                    t.dik(x2 - 1, ry, 1, 12, T[0])
    # iki heykelin ('h') kaidesi ve kırık orta terasa uzanan kısa taş eşik: (7,7) ve (15,7)
    for hx, x1, x2 in ((7 * 16 + 7.5, 124, 158), (15 * 16 + 7.5, 210, 244)):
        t.dik(x1, 111, x2 - x1, 18, T[1]); t.dik(x1, 111, x2 - x1, 1, T[4]); t.dik(x1, 128, x2 - x1, 1, T[4])
        t.dik(x1, 113, x2 - x1, 14, T[2]); t.dik(x1, 119, x2 - x1, 2, T[3])
        dh = np.hypot(xx - hx, yy - CY)
        t.a[dh <= 14.5] = T[0]; t.a[dh <= 12.8] = K[1]
        t.a[(dh >= 11.8) & (dh <= 13.0)] = T[4]; t.a[(dh >= 9.5) & (dh <= 10.4)] = B[1]
        t.a[dh <= 9.5] = T[1]
    # uçurum (~ hücreleri: sütun 10-12, satır 0-1, 5-9, 13-14)
    uc_m = maske(KOPRU_H, '~')
    t.a[uc_m] = U[0]
    for y in range(H):
        if not uc_m[y, 184]: continue
        # kıyıdaki açık kırık taş kenar ve karanlık duvar düşüşü
        t.dik(157, y, 3, 1, K[3]); t.dik(208, y, 3, 1, K[3])
        t.dik(157, y, 1, 1, T[0]); t.dik(210, y, 1, 1, T[0])
        t.dik(160, y, 2, 1, K[2]); t.dik(206, y, 2, 1, K[2])
        t.dik(162, y, 2, 1, T[1]); t.dik(204, y, 2, 1, T[1])
        t.dik(164, y, 3, 1, U[2]); t.dik(201, y, 3, 1, U[2])
        t.dik(167, y, 4, 1, U[1]); t.dik(197, y, 4, 1, U[1])
        if y % 8 == 0:                                                    # uçurum duvarı taş derzleri
            t.dik(158, y, 4, 1, T[0]); t.dik(206, y, 4, 1, T[0])
    # yıkık orta köprünün uçurum kenarındaki kırık taş dişleri (satır 7 hizası, kesinlikle yürünmez)
    for dy, uz in ((-9, 2), (-6, 4), (-2, 5), (2, 5), (6, 4), (9, 2)):
        y = int(round(CY + dy))
        t.dik(160, y, uz, 2, K[2]); t.dik(160, y, uz, 1, K[3])
        t.dik(208 - uz, y, uz, 2, K[2]); t.dik(208 - uz, y, uz, 1, K[3])
    # iki sağlam köprü (sütun 10-12: x=160..207; satır 2-4: y=32..79, satır 10-12: y=160..207)
    for y0 in (32, 160):
        t.dik(160, y0, 48, 48, K[1])
        # yürünür yatay taş köprü döşemesi (8px aralıklarla enine kemer taşları)
        for ry in range(y0 + 6, y0 + 42, 6):
            for col in range(4):
                rx = 160 + col * 12
                c = K[2 if ((ry // 6) + col) % 2 == 0 else 1]
                t.dik(rx, ry, 12, 6, c)
                t.dik(rx, ry, 12, 1, K[3]); t.dik(rx, ry + 5, 12, 1, K[0]); t.dik(rx + 11, ry, 1, 6, K[0])
        # orta yürüyüş şeridi
        t.dik(160, y0 + 21, 48, 6, K[2]); t.dik(160, y0 + 21, 48, 1, K[4]); t.dik(160, y0 + 26, 48, 1, K[0])
        # üst ve alt korkuluk duvarları (parapet)
        for py in (y0, y0 + 42):
            t.dik(158, py, 52, 6, K[0])
            t.dik(159, py + 1, 50, 4, K[3]); t.dik(159, py + 1, 50, 1, K[4]); t.dik(159, py + 4, 50, 1, K[1])
            for bx in (159, 171, 183, 195, 205):
                t.dik(bx, py, 4, 6, K[4] if bx in (159, 205) else K[2])
                t.dik(bx, py, 4, 1, K[4]); t.dik(bx, py + 5, 4, 1, K[0])
                if bx in (159, 205): t.dik(bx + 1, py + 2, 2, 2, B[2])
    ayna4(t.a)                                                            # ana köprüler, kıyılar ve uçurum tam bakışımlı
    # uçurumda yumuşak sürüklenen sis bulutları
    for cx, cy, rx, ry in ((182, 14, 15, 5), (186, 24, 12, 4), (179, 98, 14, 6), (188, 114, 16, 7),
                           (181, 127, 15, 6), (187, 145, 13, 5), (183, 220, 15, 5), (179, 231, 11, 4)):
        dm_s = np.hypot((xx - cx) / rx, (yy - cy) / ry)
        ic_s = uc_m & (xx > 165) & (xx < 203)
        t.a[ic_s & (dm_s < 1.0) & (((xx + yy) % 2) == 0)] = U[2]
        t.a[ic_s & (dm_s < .68)] = U[3]
        t.a[ic_s & (dm_s < .36)] = U[4]
    # kıyılarda birkaç ufak çatlak ve taş parçası
    for cx, cy in ((56, 112), (308, 128), (94, 48), (270, 194)):
        A.catlak(t, r, cx, cy, r.randint(10, 16), T[0], T[4])
    for _ in range(90):
        x, y = r.randrange(12, W - 12), r.randrange(12, H - 12)
        if not uc_m[y, x] and (x < 156 or x > 212): t.px(x, y, r.choice([T[0], T[3]]))
    yaz('zemin_kopru', t, True)

def kitaplik():
    """Sessiz Kütüphane: koyu cilalı parke, ortada koyu yeşil-altın halı, raf sıralarında kakma."""
    r = random.Random(404)
    AH = ramp('1e1413', '291b18', '33221d', '3e2a23', '4a332a')           # yumuşak koyu cilalı parke
    HL = ramp('0d1f19', '142e25', '1c3f31', '26523f')                     # derin zümrüt halı
    AL = ramp('52391d', '7d5b2d', 'a8803f', 'cfa85a')                     # eski altın
    t = Tuval(W, H)
    yy, xx = np.mgrid[0:H, 0:W]
    # düzenli sepet örgü koyu parke (sakin düşük karşıtlık)
    for j in range(15):
        for i in range(23):
            x0, y0 = i * 16, j * 16
            if (i + j) % 2 == 0:
                for k in range(4):
                    c = AH[1 + (k + i) % 2]
                    t.dik(x0, y0 + k * 4, 16, 4, c)
                    t.dik(x0, y0 + k * 4, 16, 1, AH[3 if c == AH[2] else 2])
                    t.dik(x0, y0 + k * 4 + 3, 16, 1, AH[0])
                t.dik(x0 + 15, y0, 1, 16, AH[0])
            else:
                for k in range(4):
                    c = AH[1 + (k + j) % 2]
                    t.dik(x0 + k * 4, y0, 4, 16, c)
                    t.dik(x0 + k * 4, y0, 1, 16, AH[3 if c == AH[2] else 2])
                    t.dik(x0 + k * 4 + 3, y0, 1, 16, AH[0])
                t.dik(x0, y0 + 15, 16, 1, AH[0])
    # salon çevresi ahşap + pirinç kenar şeridi
    for b in range(6, 15):
        t.dik(b, b, W - b * 2, 1, AH[0]); t.dik(b, H - 1 - b, W - b * 2, 1, AH[0])
        t.dik(b, b, 1, H - b * 2, AH[0]); t.dik(W - 1 - b, b, 1, H - b * 2, AH[0])
    for b, c in ((7, AL[0]), (8, AL[1]), (12, AL[1]), (13, AL[0])):
        t.dik(b, b, W - b * 2, 1, c); t.dik(b, H - 1 - b, W - b * 2, 1, c)
        t.dik(b, b, 1, H - b * 2, c); t.dik(W - 1 - b, b, 1, H - b * 2, c)
    for x in range(16, W - 16, 8):
        for y in (10, H - 11): t.dik(x, y, 4, 1, AL[1])
    for y in range(16, H - 16, 8):
        for x in (10, W - 11): t.dik(x, y, 1, 4, AL[1])
    # raf sıraları boyunca yer kakması (satır 3: y=48..63, satır 11: y=176..191)
    for ry in (48, 176):
        t.dik(20, ry - 4, W - 40, 2, AH[0]); t.dik(20, ry - 3, W - 40, 1, AL[0])
        t.dik(20, ry + 18, W - 40, 2, AH[0]); t.dik(20, ry + 18, W - 40, 1, AL[0])
        for rx in (64, 240):
            t.dik(rx - 3, ry - 3, 70, 22, AH[0])
            t.dik(rx - 2, ry - 2, 68, 20, AL[1])
            t.dik(rx - 1, ry - 1, 66, 18, AH[0])
            for k in range(0, 64, 8):                                     # raf altı koyu ahşap plakalar
                t.dik(rx + k, ry, 8, 16, AH[1]); t.dik(rx + k + 7, ry, 1, 16, AH[0])
    # şamdan ('m') altlarında tam hücre içi yuvarlak pirinç kakma: (11,4) ve (11,10)
    for my in (4 * 16 + 7.5, 10 * 16 + 7.5):
        dm = np.hypot(xx - CX, yy - my)
        t.a[dm <= 8.2] = AH[0]; t.a[(dm >= 6.4) & (dm <= 7.6)] = AL[2]
        t.a[dm <= 6.4] = AH[2]; t.a[(dm >= 3.6) & (dm <= 4.4)] = AL[1]
    # merkezdeki büyük koyu yeşil ve altın halı (x=80..287, y=82..157 -> 208x76, şamdanla çakışmaz)
    hx1, hx2, hy1, hy2 = 80, 287, 82, 157
    t.dik(hx1 - 2, hy1 - 1, hx2 - hx1 + 5, hy2 - hy1 + 3, AH[0])
    for y in range(hy1 + 1, hy2, 2):                                      # saçaklar
        t.dik(hx1 - 4, y, 4, 1, AL[1]); t.px(hx1 - 4, y, AL[2])
        t.dik(hx2 + 1, y, 4, 1, AL[1]); t.px(hx2 + 4, y, AL[2])
    t.dik(hx1, hy1, hx2 - hx1 + 1, hy2 - hy1 + 1, HL[1])
    for pad, c in ((0, AL[0]), (1, AL[2]), (2, HL[0]), (3, HL[2]), (7, HL[0]), (8, AL[2]), (9, AL[0]), (10, HL[0])):
        w, hh = hx2 - hx1 + 1 - pad * 2, hy2 - hy1 + 1 - pad * 2
        t.dik(hx1 + pad, hy1 + pad, w, 1, c); t.dik(hx1 + pad, hy2 - pad, w, 1, c)
        t.dik(hx1 + pad, hy1 + pad, 1, hh, c); t.dik(hx2 - pad, hy1 + pad, 1, hh, c)
    for x in range(hx1 + 4, hx2 - 3):                                     # bordür içi ince altın kıvrım
        p = (x - hx1) % 8
        for y0 in (hy1 + 5, hy2 - 5):
            t.px(x, y0, AL[2] if p in (0, 4) else AL[1] if p in (1, 3, 5, 7) else HL[1])
            if p in (2, 6): t.px(x, y0 - 1, AL[1]); t.px(x, y0 + 1, AL[1])
    for y in range(hy1 + 4, hy2 - 3):
        p = (y - hy1) % 8
        for x0 in (hx1 + 5, hx2 - 5):
            t.px(x0, y, AL[2] if p in (0, 4) else AL[1] if p in (1, 3, 5, 7) else HL[1])
            if p in (2, 6): t.px(x0 - 1, y, AL[1]); t.px(x0 + 1, y, AL[1])
    ic = (xx >= hx1 + 11) & (xx <= hx2 - 11) & (yy >= hy1 + 11) & (yy <= hy2 - 11)
    kafes = (((xx - int(CX)) + (yy - int(CY))) % 12 == 0) | (((xx - int(CX)) - (yy - int(CY))) % 12 == 0)
    t.a[ic & kafes] = HL[2]
    t.a[ic & (((xx - int(CX)) % 12 == 0) & ((yy - int(CY)) % 12 == 0))] = AL[0]
    for sx, sy in ((hx1 + 12, hy1 + 12), (hx2 - 12, hy1 + 12), (hx1 + 12, hy2 - 12), (hx2 - 12, hy2 - 12)):
        dx = 1 if sx < CX else -1; dy = 1 if sy < CY else -1
        for u in range(10):
            for v in range(10 - u):
                c = AL[2] if u + v == 9 else AL[1] if (u + v) % 3 == 0 else HL[0]
                t.px(sx + dx * u, sy + dy * v, c)
    # merkez madalyonu (keskin pikselli geometrik elmas + iki uçlu süs)
    dm = np.abs(xx - CX) / 1.8 + np.abs(yy - CY)
    t.a[dm <= 22.0] = HL[0]; t.a[(dm >= 20.5) & (dm <= 22.0)] = AL[2]
    t.a[dm <= 19.5] = HL[2]; t.a[(dm >= 15.8) & (dm <= 17.2)] = AL[1]
    t.a[dm <= 14.8] = HL[0]; t.a[dm <= 11.8] = HL[1]
    t.a[(dm >= 8.5) & (dm <= 9.8)] = AL[2]; t.a[dm <= 7.2] = AL[0]; t.a[dm <= 4.2] = AL[1]; t.a[dm <= 1.8] = AL[3]
    # iki yanda ve üst-altta pikselli uç çiçeği (çapraz kırık çizgisiz)
    for fx in (134, 233):
        df = np.abs(xx - fx) / 1.4 + np.abs(yy - CY)
        t.a[df <= 5.5] = HL[0]; t.a[(df >= 3.8) & (df <= 5.0)] = AL[2]; t.a[df <= 2.4] = AL[1]
    for x in range(141, 149): t.px(x, 119, AL[1]); t.px(x, 120, AL[1])
    for x in range(219, 227): t.px(x, 119, AL[1]); t.px(x, 120, AL[1])
    ayna4(t.a)                                                            # tüm parke, kakma ve halı kusursuz bakışımlı
    for _ in range(70):
        x, y = r.randrange(16, W - 16), r.randrange(16, H - 16)
        if not (hx1 - 4 <= x <= hx2 + 4 and hy1 - 2 <= y <= hy2 + 2):
            t.px(x, y, r.choice([AH[0], AH[4]]))
    for px, py in ((132, 68), (234, 170)):
        t.dik(px, py, 5, 4, AH[0]); t.dik(px, py, 4, 3, KEMIK[1]); t.dik(px, py, 4, 1, KEMIK[2])
    yaz('zemin_kitaplik', t, True)

def kum():
    """Kum Çemberi: eş merkezli tırmıklanmış kum, taş kenar halkası, oyma merkez disk, ayak izleri."""
    r = random.Random(505)
    KM = ramp('423324', '4b3a29', '55422f', '5f4b35', '6a543c')           # sakin, düşük karşıtlıklı sıcak kum
    TS = ramp('2a211b', '3d3128', '524336', '695746', '806c57')           # oyma kumtaşı
    t = Tuval(W, H)
    yy, xx = np.mgrid[0:H, 0:W]
    oran = 1.533
    e = np.hypot((xx - CX) / oran, yy - CY)
    # yumuşak eş merkezli tırmıklanmış kum olukları (eksen dikişsiz, sakin karşıtlık)
    oluk = np.sin(e * .88) * .5 + .5
    vi = np.clip((oluk * 4.99).astype(int), 0, 4)
    t.a[:] = np.array(KM, np.uint8)[vi]
    # dış duvar dibi sıkışmış kum
    dis_m = e > 107.0
    t.a[dis_m] = KM[0]
    t.a[dis_m & (np.abs(np.sin(e * .9)) > .7)] = KM[1]
    # kenardaki elips taş halka (duvarların hemen içinde, e = 95..107)
    halka = (e >= 95.0) & (e <= 107.0)
    t.a[halka] = TS[2]
    t.a[(e >= 95.0) & (e < 96.4)] = TS[0]
    t.a[(e >= 96.4) & (e < 98.0)] = TS[3]
    t.a[(e > 105.4) & (e <= 107.0)] = TS[0]
    t.a[(e > 104.0) & (e <= 105.4)] = TS[1]
    aci = np.arctan2(yy - CY, (xx - CX) / oran)
    t.a[halka & (np.abs(np.sin(aci * 18)) < .032)] = TS[0]
    for bx, by in ((CX, 19), (CX, H - 20), (29, CY), (W - 30, CY)):       # dört yön taşı
        db = np.hypot(xx - bx, yy - by)
        t.a[db <= 8.5] = TS[0]; t.a[db <= 7.0] = TS[3]; t.a[db <= 4.0] = TS[1]; t.a[db <= 2.0] = TS[4]
    # merkezdeki oyma taş disk (tam daire, rad=36)
    dc = np.hypot(xx - CX, yy - CY)
    t.a[(dc > 36.0) & (dc <= 38.5)] = KM[0]
    t.a[dc <= 36.0] = TS[2]
    t.a[(dc >= 34.2) & (dc <= 36.0)] = TS[0]
    t.a[(dc >= 32.5) & (dc < 34.2)] = TS[4]
    t.a[(dc >= 25.0) & (dc <= 26.8)] = TS[0]
    t.a[(dc >= 23.8) & (dc < 25.0)] = TS[3]
    t.a[dc <= 13.5] = TS[1]
    t.a[(dc >= 12.2) & (dc <= 13.5)] = TS[0]
    t.a[(dc >= 11.0) & (dc < 12.2)] = TS[4]
    t.a[dc <= 5.5] = TS[3]; t.a[dc <= 2.5] = TS[0]
    aci_d = np.arctan2(yy - CY, xx - CX)
    t.a[(dc >= 13.5) & (dc <= 32.5) & (np.abs(np.sin(aci_d * 6)) < .055)] = TS[0]
    t.a[(dc >= 14.5) & (dc <= 31.5) & (np.abs(np.sin(aci_d * 6 - .08)) < .035)] = TS[3]
    for k in range(12):
        a = (k + .5) / 12 * math.tau
        t.dik(CX + math.cos(a) * 29 - 1, CY + math.sin(a) * 29 - 1, 2, 2, TS[0])
        t.px(CX + math.cos(a) * 29, CY + math.sin(a) * 29, TS[4])
    ayna4(t.a)                                                            # kum olukları, taş halka ve disk tam bakışımlı
    # kısıtlı rastgele ayrıntılar: ince kum taneleri, kıvrık ayak izleri, ufak aşınma
    for _ in range(360):
        x, y = r.randrange(8, W - 8), r.randrange(8, H - 8)
        if 39 < np.hypot(x - CX, y - CY) and np.hypot((x - CX) / oran, y - CY) < 93:
            t.px(x, y, r.choice([KM[0], KM[4]]))
    # soldan ve sağdan merkeze eğik yaklaşan sağ-sol adım izleri
    adimlar = [(76, 134, 1), (86, 128, -1), (97, 131, 1), (108, 125, -1), (119, 127, 1), (130, 121, -1),
               (290, 105, -1), (280, 111, 1), (269, 108, -1), (258, 114, 1), (247, 112, -1), (236, 118, 1)]
    for fx, fy, yon in adimlar:
        t.dik(fx, fy, 4, 2, h('33261b')); t.dik(fx + 2, fy + yon, 2, 1, h('33261b'))
        t.dik(fx - 1, fy - 1, 4, 1, KM[4]); t.px(fx + 4, fy, KM[4])
    for cx, cy in ((170, 102), (199, 136)):
        A.catlak(t, r, cx, cy, 8, TS[0], TS[4])
    yaz('zemin_kum', t, True)

# ---------- dekorlar (saydam arka plan, alt kenar yere oturur, cizgile) ----------
def cit():
    """Budanmış çit bloğu: 16x24, yan yana ve üst üste dikişsiz döşenir."""
    Y = ramp('112117', '193221', '25482e', '36623c', '4c7d4b')
    t = Tuval(16, 24)
    # üst yüz (y=1..15) ve ön yüz (y=16..22); 16px ritimle dikey istifleme temiz
    t.dik(0, 1, 16, 15, Y[2]); t.dik(0, 16, 16, 7, Y[1]); t.dik(0, 21, 16, 2, Y[0])
    # yatayda mod 16 sarılan yaprak öbekleri (dikişsiz, organik doku)
    ust_tuft = [(1, 2), (5, 3), (9, 2), (13, 3), (3, 6), (7, 5), (11, 6), (15, 5),
                (0, 9), (4, 10), (8, 9), (12, 10), (2, 13), (6, 12), (10, 13), (14, 12)]
    for x, y in ust_tuft:
        t.px(x % 16, y, Y[4]); t.px((x + 1) % 16, y, Y[3]); t.px((x + 2) % 16, y, Y[3])
        t.px((x + 1) % 16, y + 1, Y[1]); t.px((x + 2) % 16, y + 1, Y[1])
        t.px(x % 16, y - 1 if y > 1 else 1, Y[3])
    # budanmış üst kenar dudağı (doğal yaprak vurgulu)
    for x in range(16):
        t.px(x, 14, Y[3] if x % 3 else Y[4])
        t.px(x, 15, Y[4] if (x + 1) % 4 else Y[3])
        t.px(x, 16, Y[0] if x % 5 else Y[1])
    # ön yüz gölgeli yaprak dokusu
    for x, y in ((1, 17), (5, 18), (9, 17), (13, 18), (3, 20), (7, 19), (11, 20), (15, 19)):
        t.px(x % 16, y, Y[2]); t.px((x + 1) % 16, y, Y[3]); t.px((x + 1) % 16, y + 1, Y[0])
        t.px((x + 2) % 16, y + 1, Y[0])
    t.cizgile()                                                           # yalnız üst (y=0) ve alt (y=23) çizgilenir
    yaz('cit', t)

def raf():
    """Önden görünen kitaplık: 16x34, yan yana dikişsiz, renkli kitap sırtları."""
    AH = ramp('221412', '39221c', '563427', '784d37')
    YS = ramp('153328', '214d3a', '326e52', '4e916e')
    t = Tuval(16, 34)
    t.dik(0, 1, 16, 32, AH[1])                                            # gövde (sol-sağ kenar çizgisiz)
    # oymalı üst taç pervaz (y=1..6)
    t.dik(0, 1, 16, 5, AH[2]); t.dik(0, 1, 16, 1, AH[3]); t.dik(0, 2, 16, 1, AH[1])
    for x in range(1, 16, 4): t.dik(x, 3, 2, 1, AH[3])                    # pervaz diş süsü
    t.dik(0, 5, 16, 1, AH[3]); t.dik(0, 6, 16, 1, AH[0])
    # yan direk yarımşar piksel (yan yana gelince 2px bölme oluşturur)
    t.dik(0, 7, 1, 24, AH[2]); t.dik(15, 7, 1, 24, AH[0])
    # alt kaide (y=30..32)
    t.dik(0, 30, 16, 3, AH[2]); t.dik(0, 30, 16, 1, AH[3]); t.dik(0, 32, 16, 1, AH[0])
    # özenle dizilmiş 3 raf dolusu renkli kitap sırtı (her kitap net okunur)
    raflar = [
        [(2, 6, KIZIL, 1), (1, 5, KEMIK, 0), (2, 5, LAPIS, 2), (1, 4, KIL, 0), (0, 0, None, 0),
         (2, 6, YS, 1), (1, 5, BRONZ, 0), (2, 5, GECE, 2), (2, 6, KIZIL, 0)],
        [(1, 5, LAPIS, 0), (2, 6, YS, 2), (2, 5, KIL, 0), (1, 6, KEMIK, 1), (2, 4, KIZIL, 0),
         (2, 6, GECE, 1), (1, 5, BRONZ, 0), (0, 0, None, 0), (2, 5, LAPIS, 2)],
        [(2, 5, KIL, 1), (2, 6, KIZIL, 0), (1, 4, YS, 0), (2, 6, KEMIK, 2), (1, 5, GECE, 0),
         (2, 5, LAPIS, 1), (2, 6, BRONZ, 0), (2, 5, YS, 2)]]
    for ry, kitaplar in zip((7, 15, 23), raflar):
        t.dik(1, ry, 14, 6, h('120b0d'))
        x = 1
        for bw, bh, pal, bant in kitaplar:
            if bw == 0: x += 1; continue
            if x + bw > 15: break
            t.dik(x, ry + 6 - bh, bw, bh, pal[1])
            t.dik(x, ry + 6 - bh, 1, bh, pal[2])
            if bant == 1: t.dik(x, ry + 7 - bh, bw, 1, BRONZ[2])
            elif bant == 2: t.dik(x, ry + 9 - bh, bw, 1, KEMIK[2])
            x += bw
        t.dik(0, ry + 6, 16, 2, AH[1]); t.dik(0, ry + 6, 16, 1, AH[3]); t.dik(0, ry + 7, 16, 1, AH[0])
    t.cizgile()
    yaz('raf', t)

def heykel():
    """Kaide üzerinde aşınmış kanatlı savaşçı heykeli: 18x44."""
    T = ramp('242636', '3b3f56', '5b607a', '848aa4', 'b2b8ce')
    t = Tuval(18, 44)
    # basamaklı taş kaide (y=33..42, 16px genişlik + 2px dış çizgi = 18px)
    t.dik(1, 39, 16, 4, T[1]); t.dik(1, 39, 16, 1, T[3]); t.dik(1, 42, 16, 1, T[0])
    t.dik(2, 35, 14, 4, T[2]); t.dik(4, 36, 10, 2, T[1]); t.dik(4, 36, 10, 1, T[0])
    t.dik(1, 33, 16, 2, T[3]); t.dik(1, 33, 16, 1, T[4]); t.dik(1, 34, 16, 1, T[1])
    # arka katman: yukarı açılan oyma taş kanatlar (gövdeden bir ton koyu, net ayrım)
    t.cokgen([(1, 14), (2, 4), (5, 7), (6, 24), (2, 26)], [T[0], T[1], T[2], T[2]])
    t.cokgen([(17, 14), (16, 4), (13, 7), (12, 24), (16, 26)], [T[0], T[1], T[1], T[2]])
    for y in (8, 12, 16, 20):
        t.cizgi(2, y, 5, y + 2, T[0]); t.cizgi(15, y, 12, y + 2, T[0])
        t.px(2, y - 1, T[3]); t.px(15, y - 1, T[2])
    t.px(2, 5, T[3]); t.px(3, 6, T[3])
    # kanat ile gövde arasında koyu gölge yarığı (baş ve omuzlar net okunsun)
    t.dik(5, 10, 1, 16, T[0]); t.dik(12, 10, 1, 16, T[0])
    # cübbeli zırhlı savaşçı gövdesi
    t.cokgen([(5, 17), (13, 17), (14, 33), (4, 33)], T[1:5])
    t.dik(4, 16, 10, 3, T[3]); t.dik(4, 16, 10, 1, T[4])                  # omuzluklar
    t.dik(6, 19, 6, 14, T[2]); t.dik(6, 19, 2, 14, T[3]); t.dik(11, 19, 1, 14, T[1])
    t.cizgi(5, 22, 4, 32, T[0]); t.cizgi(12, 22, 13, 32, T[0])
    # başlık / eğik miğfer (net siluet)
    t.dik(7, 9, 4, 6, T[3]); t.dik(8, 8, 2, 1, T[4]); t.dik(7, 9, 2, 3, T[4])
    t.dik(10, 10, 1, 5, T[1]); t.dik(7, 12, 4, 2, T[0]); t.dik(8, 14, 2, 2, T[2])
    # önde dik tutulan büyük kılıç ve kavrayan eller
    t.dik(8, 18, 2, 15, T[3]); t.dik(8, 18, 1, 15, T[4]); t.dik(9, 22, 1, 11, T[1])
    t.dik(6, 20, 6, 2, T[3]); t.dik(6, 20, 6, 1, T[4])                    # balçak
    t.dik(7, 18, 4, 2, T[2]); t.px(7, 18, T[4])                           # eldivenler
    t.dik(8, 16, 2, 2, T[4])                                              # kabza topuzu
    # hafif aşınma: kırık sağ kanat ucu, kaide çatlağı ve soluk liken
    t.dik(14, 4, 3, 2, (0, 0, 0, 0)); t.px(15, 6, T[0])
    t.cizgi(11, 28, 13, 32, T[0]); t.px(3, 34, h('2f4238')); t.px(13, 40, h('2f4238'))
    t.cizgile()
    yaz('heykel', t)

def samdan():
    """Ayaklı demir şamdan ve yanan mumlar: 16x36."""
    D = ramp('191a24', '2e3142', '4c5066', '787e99')                      # dövme demir
    t = Tuval(16, 36)
    # kemerli üç ayaklı dövme demir kaide (altında şeffaf boşlukla zarif siluet)
    t.dik(7, 29, 2, 6, D[2]); t.px(7, 29, D[3])
    t.dik(6, 30, 4, 2, D[2]); t.px(6, 30, D[3])
    for x, y in ((5, 31), (4, 32), (3, 33), (2, 34), (3, 34)): t.px(x, y, D[2])
    t.px(4, 31, D[3]); t.px(3, 32, D[3])
    for x, y in ((10, 31), (11, 32), (12, 33), (13, 34), (12, 34)): t.px(x, y, D[1])
    t.px(11, 31, D[2]); t.px(12, 32, D[2])
    # ince tornalı orta gövde ve demir boğumlar
    t.dik(7, 11, 2, 19, D[1]); t.dik(7, 11, 1, 19, D[2])
    for ky in (17, 23, 28):
        t.dik(6, ky, 4, 2, D[2]); t.dik(6, ky, 2, 1, D[3])
    # ince S-kıvrımlı iki yan kol (gövdeyle arada şeffaf açıklık)
    for x, y in ((6, 17), (5, 17), (4, 16), (3, 15), (3, 14), (3, 13)): t.px(x, y, D[2])
    t.px(4, 15, D[3]); t.px(3, 13, D[3])
    for x, y in ((9, 17), (10, 17), (11, 16), (12, 15), (12, 14), (12, 13)): t.px(x, y, D[2])
    t.px(11, 15, D[1]); t.px(12, 13, D[3])
    # üç mum çanağı (ortadaki biraz yüksek)
    for cx, cy, w in ((2, 11, 3), (6, 9, 4), (11, 11, 3)):
        t.dik(cx, cy, w, 2, D[2]); t.dik(cx, cy, w, 1, D[3]); t.dik(cx, cy + 1, w, 1, D[1])
    # üç mum gövdesi ve parlak alevler
    for mx, my, mh in ((2, 6, 5), (7, 4, 5), (12, 6, 5)):
        t.dik(mx, my, 2, mh, KEMIK[2]); t.dik(mx, my, 1, mh, KEMIK[3])
        t.px(mx + 1, my + 1, KEMIK[1])
        t.px(mx, my - 1, ATES[3]); t.px(mx + 1, my - 1, ATES[2])
        t.px(mx, my - 2, ATES[2]); t.px(mx + 1, my - 2, ATES[1])
        t.px(mx, my - 3, ATES[1])
    t.cizgile()
    yaz('samdan', t)

if __name__ == '__main__':
    os.makedirs(A.CIKIS, exist_ok=True)
    for f in (avlu, havuz, kopru, kitaplik, kum, cit, raf, heykel, samdan): f()

#!/usr/bin/env python3
"""Zemin ve duvar karolarının normal haritaları: parlak piksel yüksek, derz çukur -> karolar_n.png, arena/zemin_*_n.png
Kullanım: python3 tools/normal_uret.py   (sprite_uret, arena_uret ve duello_uret'ten sonra; Pillow + numpy)
Yeşil kanal yukarıyı gösterir (Godot'un beklediği yön)."""
import glob, os
import numpy as np
from PIL import Image

KOK = os.path.join(os.path.dirname(__file__), '..', 'assets', 'sprites')

def egim(y, g):
    """Karo dışına bakmadan eğim: kenar pikseli kendini tekrarlar."""
    p = np.pad(y, 1, mode='edge')
    return (p[1:-1, 2:]-p[1:-1, :-2])*g, (p[2:, 1:-1]-p[:-2, 1:-1])*g

def yumusat(y):
    p = np.pad(y, 1, mode='edge')
    return y*.6+(p[1:-1, 2:]+p[1:-1, :-2]+p[2:, 1:-1]+p[:-2, 1:-1])*.1

def normal(yol, karo=0, guc=1.0):
    a = np.asarray(Image.open(yol).convert('RGBA'), float); H, W = a.shape[:2]
    y = a[..., :3]@np.array([.3, .59, .11])/255; c = np.zeros((H, W, 4), np.uint8)
    k = karo or max(H, W)
    for j in range(0, H, k):
        for i in range(0, W, k):
            d = y[j:j+k, i:i+k]; ac = max(.06, np.percentile(d, 97)-np.percentile(d, 3))      # koyu tema da açık tema kadar kabarsın
            gx, gy = egim(yumusat(d/ac), 1.5*guc)
            n = np.dstack([-gx, gy, np.ones_like(gx)]); n /= np.linalg.norm(n, axis=2, keepdims=True)
            c[j:j+k, i:i+k, :3] = np.round((n*.5+.5)*255)
    c[..., 3] = 255
    Image.fromarray(c).save(yol[:-4]+'_n.png')

if __name__ == '__main__':
    normal(os.path.join(KOK, 'karolar.png'), 16)
    for f in sorted(glob.glob(os.path.join(KOK, 'arena', 'zemin_*.png'))):
        if not f.endswith('_n.png'): normal(f, 0, .8)

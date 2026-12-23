#!/usr/bin/env python3
"""Irkalla'nın bütün seslerini ve müziğini sentezler -> assets/ses/*.ogg|wav
Müzik: Hicaz dizisinde Karplus-Strong tel (ud benzeri) + dron + çerçeve davul."""
import os, subprocess, wave
import numpy as np
SR = 44100; D = os.path.join(os.path.dirname(__file__), '..', 'assets', 'ses'); os.makedirs(D, exist_ok=True)
rng = np.random.default_rng(7)
def t(s): return np.arange(int(SR*s))/SR
def gur(s): return rng.uniform(-1, 1, int(SR*s))
def son(x, k): return x*np.exp(-t(len(x)/SR+.01)[:len(x)]*k)
def alcak(x, fc):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1/SR); return np.fft.irfft(X/(1+(f/fc)**4), len(x))
def yuksek(x, fc): return x-alcak(x, fc)
def kay(f1, f2, s, k=1): f = np.linspace(0, 1, int(SR*s))**k*(f2-f1)+f1; return np.sin(2*np.pi*np.cumsum(f)/SR)
def bas(x, a=.004):
    n = int(a*SR); x = x.copy(); x[:n] *= np.linspace(0, 1, n); m = min(len(x), int(.01*SR)); x[-m:] *= np.linspace(1, 0, m); return x
def kat(*xs):
    n = max(len(x) for x in xs); o = np.zeros(n)
    for x in xs: o[:len(x)] += x
    return o
def gec(x, s): return np.concatenate([np.zeros(int(s*SR)), x])
def yaz(ad, x, tepe=.8, ogg=False):
    x = x/np.max(np.abs(x))*tepe; w = os.path.join(D, ad+'.wav')
    with wave.open(w, 'wb') as f: f.setnchannels(1); f.setsampwidth(2); f.setframerate(SR); f.writeframes((x*32767).astype('<i2').tobytes())
    if ogg:
        subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '4', w[:-3]+'ogg'], check=True); os.remove(w)
def yanki(x, s=1.4, m=.35):
    ir = son(gur(s), 4.5/s); ir = alcak(ir, 3000); n = len(x)+len(ir)
    y = np.fft.irfft(np.fft.rfft(x, n)*np.fft.rfft(ir, n), n); y /= np.max(np.abs(y))+1e-9
    o = np.zeros(n); o[:len(x)] = x; return o*(1-m)+y*m*np.max(np.abs(x))

def savur(s, f): e = np.sin(np.linspace(0, np.pi, int(SR*s)))**2; return yuksek(alcak(gur(s), f), f*.3)*e
yaz('savur', savur(.18, 2600), .5); yaz('agir', savur(.32, 1300), .7)
yaz('isabet', kat(son(kay(190, 60, .16, .5), 22), son(alcak(gur(.12), 2500), 35)*.9), .8)
yaz('kritik', kat(son(kay(240, 45, .35, .4), 10), son(gur(.1), 40), son(np.sin(2*np.pi*1870*t(.4))+np.sin(2*np.pi*2630*t(.4)), 12)*.35), .9)
yaz('yara', kat(son(kay(150, 50, .25, .5), 13), son(alcak(gur(.2), 900), 18)), .9)
yaz('yuvarlan', kat(savur(.24, 900), gec(son(kay(90, 50, .1), 30)*.5, .15)), .45)
yaz('ic', np.concatenate([bas(son(kay(260+i*50, 420+i*60, .11), 14)) for i in range(4)]), .5)
yaz('testi', kat(*[gec(son(np.sin(2*np.pi*f*t(.14))+gur(.14)*.5, 38), d) for f, d in ((1400, 0), (2100, .03), (1750, .07), (900, .02))]), .55)
yaz('ruh', kat(*[gec(son(np.sin(2*np.pi*f*t(.4)), 9), i*.05) for i, f in enumerate((660, 880, 1109))]), .3)
yaz('ok', kat(savur(.12, 4000), son(kay(420, 180, .15), 25)*.7), .5)
yaz('buyu', kat(son(kay(300, 900, .35)*np.sin(2*np.pi*31*t(.35)), 7), savur(.35, 3000)*.3), .45)
yaz('uyari', son(np.sin(2*np.pi*880*t(.18))+.5*np.sin(2*np.pi*1320*t(.18)), 20), .3)
yaz('sec', son(np.sin(2*np.pi*520*t(.09)), 45), .35)
yaz('red', son(np.sign(np.sin(2*np.pi*120*t(.16))), 14), .25)
yaz('ocak', yanki(kat(savur(.9, 1600), *[gec(bas(son(np.sin(2*np.pi*f*t(1.4)), 3)), .1+i*.12)*.5 for i, f in enumerate((220, 277, 330, 440))])), .7)
yaz('me', yanki(kat(*[gec(bas(son(np.sin(2*np.pi*f*t(1.6))+.4*np.sin(2*np.pi*f*2.76*t(1.6)), 3.5)), i*.09) for i, f in enumerate((293.7, 370, 440, 587.3, 740))])), .6)
def gong(f, s=4): return kat(*[son(np.sin(2*np.pi*f*r*t(s)+i), 1+i*.5)/(1+i*.4) for i, r in enumerate((1, 1.48, 2.09, 2.76, 3.41, 4.2))])
yaz('oldun', yanki(kat(gong(65, 5), son(alcak(gur(2), 200), 2))), .9, True)
yaz('zafer', yanki(kat(gong(98, 4), *[gec(bas(son(np.sin(2*np.pi*f*t(3)), 1.3), .05)*.7, .2+i*.15) for i, f in enumerate((196, 247, 293.7, 392))])), .85, True)
kuk = np.tanh(3*(kay(130, 48, 1.5, .6)+.6*kay(197, 70, 1.5, .6)+gur(1.5)*.35)*(1+.5*np.sin(2*np.pi*27*t(1.5))))
yaz('kukre', yanki(alcak(kuk, 1500)*np.sin(np.linspace(0, np.pi, len(kuk)))**.6), .9)
yaz('sarsinti', kat(son(kay(95, 28, .7, .4), 6), son(alcak(gur(.6), 500), 8)), .95)
yaz('dusman_ol', kat(son(kay(300, 60, .4, .5)*np.sin(2*np.pi*43*t(.4)), 8), son(alcak(gur(.4), 1800), 12)*.6), .55)
yaz('kapi', yanki(kat(alcak(gur(1.1), 260)*np.linspace(.3, 1, int(1.1*SR)), gec(son(kay(80, 35, .5), 9)*1.5, 1.05))), .8)

# --- müzik ---
def tel(f, s, sert=.5):
    n = int(SR/f); b = alcak(rng.uniform(-1, 1, n*8), 1500+4000*sert)[:n]; o = np.zeros(int(SR*s)); buf = b-b.mean()
    for i in range(0, len(o), n):
        m = min(n, len(o)-i); o[i:i+m] = buf[:m]; buf = .4985*(buf+np.roll(buf, 1))
    return bas(o/(np.max(np.abs(o))+1e-9), .002)
HICAZ = [0, 1, 4, 5, 7, 8, 10, 12, 13, 16, 17, 19]
def nota(k, d): return k*2**(HICAZ[d]/12)
def ekle(o, x, s, g):
    i = int(s*SR) % len(o); idx = (i+np.arange(len(x))) % len(o); np.add.at(o, idx, x*g)     # kusursuz döngü
def dron(L, k, g):
    x = t(L); o = np.zeros(len(x))
    for r, a in ((1, 1), (1.5, .45), (2, .5), (.5, .7), (3, .15)):
        f = round(k*r*L)/L; o += a*np.sin(2*np.pi*f*x+.8*np.sin(2*np.pi*round(.1*L)/L*x+r))
    ru = alcak(gur(L), 300); ru *= .5+.5*np.sin(2*np.pi*3/L*x); return (o/3+ru*1.6)*g
DUM = son(kay(105, 52, .5, .4), 8); TEK = son(yuksek(gur(.09), 1800), 45)
def bitir(ad, o):
    n = len(o); y = yanki(o, 2.2, .3); c = y[:n].copy(); c[:len(y)-n] += y[n:]; yaz(ad, np.tanh(c/np.max(np.abs(c))*1.3), .6, True)
def yavas(ad, k, L, tohum, siklik):
    r = np.random.default_rng(tohum); o = dron(L, k/2, .28); p = 4; s = 1.
    while s < L-1:
        p = int(np.clip(p+r.choice([-2, -1, -1, 1, 1, 2]), 0, 9)); g = r.uniform(.25, .5)
        ekle(o, tel(nota(k, p), 2.6, .3), s, g)
        if r.random() < .3: ekle(o, tel(nota(k, max(0, p-1)), 2, .3), s+.14, g*.6); ekle(o, tel(nota(k, p), 2, .3), s+.28, g*.5)
        s += r.choice([.5, 1, 1, 1.5, 2, 3])*siklik
    for i in range(int(L/8)): ekle(o, DUM, i*8, .5); ekle(o, DUM, i*8+.75, .28)
    bitir(ad, o)
yavas('muzik_esik', 146.8, 48, 3, 1.1); yavas('muzik_kat1', 130.8, 56, 11, .9); yavas('muzik_kat2', 116.5, 56, 21, 1.); yavas('muzik_kat3', 110, 56, 35, .8)
def savas(ad, k, vuru, tohum):
    r = np.random.default_rng(tohum); b = 60/vuru/2; N = 16*8; L = N*b*1.0; o = dron(L, k/2, .3); mot = [r.choice([0, 2, 3, 4, 1, 5], 8) for _ in range(3)]
    for i in range(N):
        bar = i//16; m = mot[[0, 0, 1, 0, 0, 2, 1, 2][bar]]; d = int(m[i % 8])
        if i % 16 in (0, 3, 6, 10, 12): ekle(o, DUM, i*b, .95 if i % 16 == 0 else .7)
        if i % 2 or i % 16 in (4, 14): ekle(o, TEK, i*b, .22)
        if i % 2 == 0 or r.random() < .55: ekle(o, tel(nota(k, d), .7, .8), i*b, .55)
        if i % 8 == 0: ekle(o, tel(k/2, 1.6, .6), i*b, .7)
        if bar >= 4 and i % 4 == 0: ekle(o, tel(nota(k*2, int(m[(i//4) % 8])), 1.2, .7), i*b, .4)
    bitir(ad, o)
savas('muzik_boss', 130.8, 132, 5); savas('muzik_son', 110, 150, 9)
# açılış: kare belirir (pes tel), iki nokta düşer (tık, tık), yazıyla akor açılır
A = np.zeros(int(3*SR)); ekle(A, DUM, 0, .7); ekle(A, tel(nota(146.8, 0)/2, 2.4, .4), 0, .8)
for i, s in enumerate((.56, .72)): ekle(A, TEK, s, .35); ekle(A, tel(nota(146.8, 4+i*3), 1.6, .7), s, .5)
for i in (0, 2, 4, 7): ekle(A, tel(nota(146.8, i), 2, .4), .78+i*.02, .4)
yaz('acilis', yanki(A, 1.6, .3)[:int(3*SR)]*np.linspace(1, 0, int(3*SR))**.6, .7, True)

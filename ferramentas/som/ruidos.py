"""Ruídos do Marco Zero, todos calculados: lugares (laços sem emenda), bichos, veículos, sinos e menus. Uso: python3 ruidos.py <pasta> [nomes]"""
import sys, os, zlib
from multiprocessing import Pool
import base; from base import *; from base import _b
from musicas import acorde
U = lambda a, b: base.rng.uniform(a, b)
def I(a, b): return int(base.rng.integers(a, b))
def curva(f, seg): # frequência por pontos (tempo 0..1) -> fase
    n = int(seg * SR); x = np.linspace(0, 1, n); F = np.interp(x, [p[0] for p in f], [p[1] for p in f]); return 2 * np.pi * np.cumsum(F) / SR
def lento(n, hz_, a=0.0, b=1.0): # ondulação lenta ao acaso
    k = max(4, int(n / SR * hz_) + 3); p = base.rng.uniform(a, b, k); x = np.linspace(0, k - 1, n); i = np.minimum(x.astype(int), k - 2); u = x - i; u = u * u * (3 - 2 * u); return p[i] * (1 - u) + p[i + 1] * u
def laco(f, seg, cola=2.0): # f(segundos) -> (2, n); a ponta final se mistura com o começo
    x = np.atleast_2d(f(seg + cola)); n = int(seg * SR); c = int(cola * SR); u = np.linspace(0, np.pi / 2, c); y = x[:, :n].copy(); y[:, :c] = x[:, :c] * np.sin(u) + x[:, n:n + c] * np.cos(u); return y
def roda(f, seg): # laço em que cada som que passa do fim volta ao começo
    n = int(seg * SR); o = np.zeros((2, n))
    def poe(x, t, g=1.0, pan=0.0):
        i = (int(t * SR) + np.arange(len(x))) % n; a = (pan + 1) * np.pi / 4
        for c, q in enumerate((np.cos(a), np.sin(a))): np.add.at(o[c], i, x * g * q * 1.2)
    f(poe, seg); return o
def eco(o, T=1.4, g=0.5, claro=4200): # sala em círculo, para não quebrar o laço
    ir = sala(T, claro); n = o.shape[1]; k = np.array([np.bincount(np.arange(len(q)) % n, q, n) for q in ir]); return o + g * np.array([np.fft.irfft(np.fft.rfft(o[c]) * np.fft.rfft(k[c]), n) for c in range(2)])
def _circ(o, tipo, f, ordem=2): # filtro em círculo
    F = np.fft.rfftfreq(o.shape[-1], 1 / SR); f = np.atleast_1d(f); g = np.ones(len(F))
    if tipo in ('high', 'bandpass'): g *= 1 / np.sqrt(1 + (f[0] / np.maximum(F, 1)) ** (2 * ordem))
    if tipo in ('low', 'bandpass'): g *= 1 / np.sqrt(1 + (F / f[-1]) ** (2 * ordem))
    return np.fft.irfft(np.fft.rfft(o) * g, o.shape[-1])
# ------------------------------------------------------------ aves e bichos
def pio(P, seg, h=(1, 0.12, 0.04), v=0.5, trem=0.0): ph = curva(P, seg); n = len(ph); x = sum(a * np.sin(ph * (k + 1)) for k, a in enumerate(h)); e = np.sin(np.linspace(0, np.pi, n)) ** 0.7; t = np.arange(n) / SR; return x * e * v * (1 + trem * np.sin(2 * np.pi * 38 * t))
def junta(l): # [(onda, espera)]
    n = sum(len(x) + int(g * SR) for x, g in l); o = np.zeros(n); i = 0
    for x, g in l: o[i:i + len(x)] += x; i += len(x) + int(g * SR)
    return o
def sabia():
    l = []
    for k in range(I(5, 9)): a = U(1500, 2500); l.append((pio([(0, a), (0.4, a * U(0.85, 1.25)), (1, a * U(0.8, 1.15))], U(0.12, 0.26), v=U(0.35, 0.5)), U(0.03, 0.12)))
    return junta(l)
def bemtevi(): f = U(0.94, 1.06); return junta([(pio([(0, 2500 * f), (0.3, 3300 * f), (1, 2700 * f)], 0.13, (1, 0.6, 0.35, 0.2), 0.32), 0.03), (pio([(0, 2700 * f), (1, 3000 * f)], 0.07, (1, 0.6, 0.35), 0.24), 0.03), (pio([(0, 3000 * f), (0.25, 3900 * f), (1, 2300 * f)], 0.32, (1, 0.6, 0.4, 0.2), 0.34), 0.0)])
def trinado(): a = U(3800, 5600); return junta([(pio([(0, a), (1, a * U(0.8, 0.9))], 0.045, (1, 0.05), 0.24), 0.028) for _ in range(I(8, 18))])
def juriti(): a = U(480, 560); return pio([(0, a * 0.95), (0.2, a), (0.8, a), (1, a * 0.93)], 0.75, (1, 0.08), 0.42)
def araponga(): t = t_(0.5); a = 2650; return (np.sin(2 * np.pi * a * t) + 0.6 * np.sin(2 * np.pi * a * 1.51 * t) + 0.4 * np.sin(2 * np.pi * a * 2.02 * t)) * np.exp(-t * 11) * 0.28
def arara():
    l = []
    for k in range(I(2, 4)): f = U(520, 640); n = 0.42; ph = curva([(0, f), (0.3, f * 1.35), (1, f * 0.8)], n); x = np.tanh(3 * sum(np.sin(ph * q + 1.8 * np.sin(ph * 0.12)) / q ** 0.5 for q in range(1, 9))) * np.sin(np.linspace(0, np.pi, len(ph))) ** 0.5; l.append((filtro(x, 'bandpass', (900, 4200)) * 0.3, U(0.1, 0.25)))
    return junta(l)
def grilo(f, n=3): t = t_(0.018); u = np.sin(2 * np.pi * f * t) * np.sin(np.pi * t / 0.018); return junta([(u * 0.2, 0.013)] * n)
def sapo(): a = U(330, 620); t = t_(0.17); return np.sin(2 * np.pi * a * t + 1.2 * np.sin(2 * np.pi * a * 2 * t)) * (0.5 + 0.5 * np.sign(np.sin(2 * np.pi * 55 * t))) * np.sin(np.pi * t / 0.17) * 0.3
def vogal(P, seg, F, v=0.5, sopro_=0.02, B=(90, 110, 160, 220)): # voz: harmônicos pesados por formantes
    ph = curva(P, seg); n = len(ph); f0 = np.gradient(ph) * SR / 2 / np.pi; x = np.zeros(n); u = np.linspace(0, 1, n); FF = [np.interp(u, [0, 1], q) for q in F]
    for k in range(1, 40):
        fk = f0 * k
        if fk.min() > 5200: break
        g = sum(a / (1 + ((fk - q) / b) ** 2) for q, b, a in zip(FF, B, (1, 0.7, 0.35, 0.2))); x += g * np.sin(ph * k) / k ** 0.35
    x += sopro_ * filtro(ruido(n), 'bandpass', (600, 4000)); return x * v
def galo():
    e = lambda x: rampa(x, 0.02, 0.05); f = U(0.95, 1.06); a = lambda P, s: e(vogal([(p, q * f) for p, q in P], s, [(750, 850), (1500, 1650), (2900, 3000)], 0.4, 0.03, (160, 220, 300)))
    return junta([(a([(0, 480), (0.5, 620), (1, 560)], 0.17), 0.05), (a([(0, 600), (1, 660)], 0.12), 0.04), (a([(0, 640), (0.3, 850), (1, 780)], 0.32), 0.03), (a([(0, 800), (0.25, 900), (0.7, 760), (1, 430)], 0.95), 0)])
def galinha(): return junta([(rampa(vogal([(0, U(420, 520)), (1, U(300, 380))], U(0.07, 0.12), [(800, 700), (1700, 1500), (2900, 2800)], 0.26, 0.06, (180, 240, 300)), 0.006, 0.03), U(0.08, 0.35)) for _ in range(I(3, 7))])
def cao(): k = U(0.8, 1.25); return junta([(rampa(np.tanh(2.4 * vogal([(0, 330 * k), (0.25, 520 * k), (1, 260 * k)], U(0.14, 0.2), [(600 * k, 850 * k), (1300 * k, 1200 * k), (2500, 2400)], 0.6, 0.16, (180, 240, 320))), 0.006, 0.05) * 0.5, U(0.14, 0.4)) for _ in range(I(2, 5))])
def boi(): k = U(0.9, 1.1); s = U(1.3, 1.9); return rampa(vogal([(0, 105 * k), (0.25, 150 * k), (0.7, 160 * k), (1, 110 * k)], s, [(280, 520), (750, 1050), (2300, 2300)], 0.42, 0.02, (90, 140, 260)), 0.12, 0.25)
def cabra(): s = U(0.6, 0.95); x = vogal([(0, 380), (0.2, 430), (1, 360)], s, [(700, 720), (1750, 1700), (2700, 2600)], 0.36, 0.03, (150, 220, 300)); t = np.arange(len(x)) / SR; return rampa(x * (0.6 + 0.4 * np.sin(2 * np.pi * 9.5 * t)), 0.03, 0.1)
def cavalo(): # relincho
    s = 1.5; ph = curva([(0, 700), (0.12, 1150), (0.5, 900), (1, 420)], s); t = np.arange(len(ph)) / SR; ph = ph + 5.0 * np.sin(2 * np.pi * 11 * t); return rampa(filtro(np.tanh(1.6 * sum(np.sin(ph * k) / k for k in range(1, 7))), 'bandpass', (500, 4500)) * (0.65 + 0.35 * np.sin(2 * np.pi * 11 * t)) * 0.4, 0.03, 0.4)
def casco(v=0.5, pedra=1.0): t = t_(0.09); return (np.sin(2 * np.pi * U(720, 980) * t) * np.exp(-t * 80) * 0.5 * pedra + _b2(U(170, 230), 38, 0.09) + filtro(ruido(len(t)), 'bandpass', (500, 3000)) * np.exp(-t * 95) * 0.35) * v
def _b2(f, d, T): t = t_(T); return np.sin(2 * np.pi * f * t) * np.exp(-t * d)
def gaivota(): return junta([(rampa(vogal([(0, 900), (0.2, 1500), (1, 950)], U(0.22, 0.4), [(1400, 1500), (2700, 2600), (3900, 3800)], 0.3, 0.02, (300, 350, 400)), 0.02, 0.08), U(0.06, 0.16)) for _ in range(I(3, 6))])
# ------------------------------------------------------------ lugares
def dois(n): return np.array([ruido(n), ruido(n)])
def folhas(s, f=(500, 5200), g=0.12): n = int(s * SR); return np.array([filtro(c, 'bandpass', f, 1) for c in dois(n)]) * lento(n, 0.35, 0.35, 1.0) * g
def mata_dia():
    def f(p, s):
        for t in np.arange(0, s, 1.55): b = (sabia, trinado, juriti, trinado, sabia, bemtevi)[I(0, 6)]; p(b(), t + U(0, 1.4), U(0.25, 0.9), U(-0.85, 0.85))
        for t in (U(4, 9), U(17, 24)): 
            for k in range(3): p(araponga(), t + k * 0.95, 0.35, 0.6)
    n = int(32 * SR); c = _circ(dois(n), 'bandpass', (5200, 7400), 4) * (0.6 + 0.4 * np.sin(2 * np.pi * 26 * np.arange(n) / SR)) * (0.5 + 0.5 * np.sin(2 * np.pi * np.arange(n) / n * 3)) * 0.05
    return eco(roda(f, 32), 1.9, 0.55) + laco(folhas, 32) + c
def mata_noite():
    def f(p, s):
        for f0, per, pan in ((4300, 0.62, -0.7), (4750, 0.51, 0.6), (3900, 0.84, 0.1), (5100, 0.37, -0.2)):
            m = round(s / per); 
            for k in range(m): p(grilo(f0, 3 if per > 0.45 else 2), k * s / m + U(0, 0.01), 0.42, pan)
        for k in range(26): p(sapo(), U(0, s), U(0.15, 0.6), U(-0.9, 0.9))
        for t in (6, 7.1, 21): p(pio([(0, 520), (0.5, 640), (1, 430)], 0.55, (1, 0.1), 0.3), t, 0.4, 0.5) # coruja
    return eco(roda(f, 30), 1.6, 0.4) + laco(lambda s: folhas(s, (300, 2600), 0.07), 30)
def onda_mar(s):
    n = int(s * SR); o = np.array([filtro(c, 'low', 380, 1) for c in dois(n)]) * 0.10
    for t0 in np.arange(-6, s, 5.1):
        L = U(6.5, 8.5); k = int(L * SR); u = np.linspace(0, 1, k); e = np.where(u < 0.34, (u / 0.34) ** 2.2, np.exp(-(u - 0.34) * 5.0)) * np.minimum(1, (1 - u) * 8); a = U(0.6, 1.0); pan = U(-0.5, 0.5); i = int((t0 + U(-0.8, 0.8)) * SR)
        x = dois(k); x = np.array([filtro(c, 'low', 1100, 1) * e + 1.1 * filtro(filtro(c, 'bandpass', (1300, 4200), 1), 'low', 5500, 1) * e ** 2.2 * np.minimum(1, u * 3) for c in x]) * a * 0.26
        for c in range(2): j0 = max(0, i); j1 = min(n, i + k); o[c, j0:j1] += x[c, j0 - i:j1 - i] * (1 + pan * (1 if c else -1)) if j1 > j0 else 0
    return o
def rio():
    def f(p, s):
        for k in range(1500): a = U(350, 1500); d = U(0.02, 0.07); p(pio([(0, a), (1, a * U(1.1, 1.7))], d, (1,), 1), U(0, s), U(0.01, 0.055), U(-0.9, 0.9))
    return roda(f, 20) + laco(lambda s: np.array([filtro(c, 'bandpass', (260, 2400), 1) for c in dois(int(s * SR))]) * lento(int(s * SR), 1.2, 0.7, 1.0) * 0.09, 20)
def vento(s):
    n = int(s * SR); g = lento(n, 0.22, 0.15, 1.0); o = dois(n); a = np.array([filtro(c, 'bandpass', (140, 480), 1) for c in o]); b = np.array([filtro(c, 'bandpass', (480, 1500), 1) for c in o]); return (a * g + 0.5 * b * g ** 2.5) * 0.4
def chuva():
    def f(p, s):
        for k in range(2600): t = t_(0.012); p(np.sin(2 * np.pi * U(1800, 6500) * t) * np.exp(-t * U(250, 600)), U(0, s), U(0.02, 0.12), U(-1, 1))
    return roda(f, 18) + laco(lambda s: np.array([filtro(c, 'bandpass', (700, 9000), 1) for c in dois(int(s * SR))]) * 0.11 + np.array([filtro(c, 'low', 420, 1) for c in dois(int(s * SR))]) * 0.05, 18)
VOG = [((750, 700), (1250, 1300), (2600, 2600)), ((480, 450), (1900, 2000), (2700, 2700)), ((320, 300), (2200, 2250), (3000, 3000)), ((520, 480), (900, 850), (2500, 2500)), ((350, 330), (750, 700), (2400, 2400)), ((600, 420), (1500, 1900), (2600, 2700))]
def fala(m): # frase sem palavras
    l = []; n = I(4, 12); f = (U(100, 145) if m else U(185, 260))
    for k in range(n): d = U(0.09, 0.2); q = f * (1.15 - 0.3 * k / n) * U(0.92, 1.1); l.append((rampa(vogal([(0, q), (0.5, q * U(1, 1.08)), (1, q * 0.96)], d, VOG[I(0, 6)], 0.3 * U(0.6, 1), 0.05), 0.015, 0.03), 0.0)); 
    # chiado de consoante entre as sílabas
    o = []
    for x, g in l:
        o.append((x, 0.0))
        if base.rng.random() < 0.55: t = t_(U(0.03, 0.08)); o.append((rampa(filtro(ruido(len(t)), 'bandpass', (2200, 6500)), 0.008, 0.02) * 0.05, U(0, 0.03)))
    return junta(o)
def gente():
    def f(p, s):
        for k in range(120): p(fala(k % 2), U(0, s), U(0.12, 0.62) ** 1.4, U(-0.95, 0.95))
        for k in range(5): p(pio([(0, 900), (0.3, 1500), (1, 1100)], 0.3, (1, 0.1), 0.2), U(0, s), 0.2, U(-0.8, 0.8)) # assobio
    return _circ(eco(roda(f, 26), 1.1, 0.8, 3200), 'low', 3400, 1)
def motor(P, seg, v=0.5): # passagem de um carro
    n = int(seg * SR); u = np.linspace(-1, 1, n); e = 1 / (1 + (u * 4.5) ** 2); dop = 1 - 0.05 * np.tanh(u * 5); ph = 2 * np.pi * np.cumsum(U(55, 85) * dop) / SR; m = np.tanh(1.8 * sum(np.sin(ph * k + k) / k ** 0.9 for k in (1, 2, 3, 4, 6, 8))); r = filtro(ruido(n), 'bandpass', (420, 2600), 1); return (filtro(m, 'low', 700) * 0.20 + r * 0.42) * e * v, u
def transito():
    n = int(28 * SR); o = _circ(dois(n), 'bandpass', (60, 420), 1) * 0.16 + _circ(dois(n), 'bandpass', (500, 1800), 1) * 0.045
    for k in range(17):
        s = U(3.5, 7); x, u = motor(None, s, U(0.3, 1.0)); i = (int(U(0, 28) * SR) + np.arange(len(x))) % n; d = 1 if k % 2 else -1; a = (u * d * 0.8 + 1) * np.pi / 4
        np.add.at(o[0], i, x * np.cos(a)); np.add.at(o[1], i, x * np.sin(a))
    return o
def cidade_longe(): n = int(20 * SR); return _circ(dois(n), 'bandpass', (45, 260), 1) * 0.5 + _circ(dois(n), 'bandpass', (260, 900), 1) * 0.10 * (0.8 + 0.2 * np.sin(2 * np.pi * np.arange(n) / n * 2))
def fabrica_vapor():
    def f(p, s):
        m = 32
        for k in range(m):
            t0 = k * s / m; t = t_(0.42); p(filtro(ruido(len(t)), 'bandpass', (500, 4500)) * np.minimum(1, t / 0.03) * np.exp(-t * 9), t0, 0.26 if k % 2 == 0 else 0.15, -0.2); p(_b2(74, 9, 0.4), t0, 0.5)
            for q in (0.0, 0.25, 0.5, 0.75): p(marreta(0.35, 900), t0 + q * s / m + 0.03, 0.12, 0.45)
    n = int(16 * SR); return eco(roda(f, 16), 1.2, 0.5) + _circ(dois(n), 'bandpass', (80, 300), 1) * 0.08
def fabrica_motor():
    n = int(16 * SR); t = np.arange(n) / SR; h = sum(np.sin(2 * np.pi * 60 * k * t + k) / k ** 1.1 for k in range(1, 9)) * 0.05
    def f(p, s):
        for k in range(8): q = t_(0.5); p(filtro(ruido(len(q)), 'bandpass', (900, 6000)) * np.exp(-q * 7) * np.minimum(1, q / 0.02), k * s / 8 + 0.4, 0.14, 0.5); p(_b2(95, 14, 0.3), k * s / 8, 0.5, -0.3)
    return eco(roda(f, 16), 1.3, 0.4) + np.array([h, h * 0.9]) + _circ(dois(n), 'bandpass', (150, 900), 1) * 0.06
def marreta(v=0.5, f=1400): t = t_(0.22); return (sum(np.sin(2 * np.pi * f * U(0.97, 1.03) * r * t) * a * np.exp(-t * d) for r, a, d in ((1, 0.5, 30), (2.7, 0.35, 42), (5.1, 0.2, 60))) + _b2(180, 45, 0.22) * 0.7 + filtro(ruido(len(t)), 'high', 1500) * np.exp(-t * 140) * 0.4) * v
def martelo(v=0.5): t = t_(0.14); return (_b2(U(240, 300), 42, 0.14) + 0.6 * _b2(U(620, 760), 55, 0.14) + filtro(ruido(len(t)), 'bandpass', (900, 5000)) * np.exp(-t * 120) * 0.5) * v
def serra(n=4):
    l = []
    for k in range(n): t = t_(0.32); x = filtro(ruido(len(t)), 'bandpass', ((1500, 3800) if k % 2 else (1100, 3000))) * (0.6 + 0.4 * np.sign(np.sin(2 * np.pi * 85 * t))) * np.sin(np.pi * t / 0.32) ** 0.6 * 0.26; l.append((x, 0.05))
    return junta(l)
def obra():
    def f(p, s):
        for t0, pan in ((0.5, -0.5), (6.2, 0.4), (10.4, -0.3), (15.5, 0.6)):
            for k in range(I(4, 8)): p(martelo(), t0 + k * 0.46 + U(0, 0.03), U(0.5, 0.9), pan)
        p(serra(8), 3.4, 0.6, 0.3); p(serra(6), 13.0, 0.5, -0.5)
        for k in range(5): p(marreta(0.4, 1900), 8.6 + k * 0.62, 0.35, 0.7)
    return eco(roda(f, 20), 0.9, 0.45)
def trem_vapor():
    def f(p, s):
        for k in range(16): t = t_(0.24); p(filtro(ruido(len(t)), 'bandpass', (240, 2600), 1) * np.minimum(1, t / 0.012) * np.exp(-t * 15), k * s / 16, 0.9 if k % 4 == 0 else 0.6); p(_b2(62, 16, 0.2), k * s / 16, 0.5)
        for k in range(4):
            for q in (0, 0.11): p(marreta(0.3, 620), k * s / 4 + 0.35 + q, 0.4)
    return roda(f, 4.0).mean(0)[None]
def trem_diesel():
    n = int(4 * SR); t = np.arange(n) / SR; m = np.tanh(2 * sum(np.sin(2 * np.pi * 42 * k * t + k * k) / k ** 0.8 for k in range(1, 10))) * 0.16
    def f(p, s):
        for k in range(4):
            for q in (0, 0.13): p(marreta(0.4, 520), k * s / 4 + q, 0.5)
    return (roda(f, 4.0).mean(0) + m + _circ(dois(n), 'bandpass', (120, 1300), 1)[0] * 0.10)[None]
# ------------------------------------------------------------ avulsos
def apito_vapor():
    x = np.zeros(int(2.6 * SR)); t = t_(2.6); e = np.minimum(1, t / 0.12) * np.where(t > 2.0, np.exp(-(t - 2.0) * 7), 1); g = 1 + 0.02 * np.minimum(0, (t - 0.25) * 4)
    for f in (370, 466, 554): ph = 2 * np.pi * np.cumsum(f * g) / SR; x += np.sin(ph) + 0.35 * np.sin(2 * ph) + 0.15 * np.sin(3 * ph)
    return (x * 0.14 + filtro(ruido(len(t)), 'bandpass', (900, 5000)) * 0.09) * e
def buzina_de(F, d, v=0.4, claro=1800): t = t_(d + 0.12); x = sum(np.tanh(1.6 * sum(np.sin(2 * np.pi * f * k * t) / k for k in range(1, 9))) for f in F) / len(F); return rampa(filtro(x, 'low', claro) * np.where(t > d, np.exp(-(t - d) * 40), 1), 0.02, 0.05) * v
def carroca(): # rodas de madeira rangendo e cascos
    o = np.zeros(int(4.2 * SR)); 
    for k in range(15): x = casco(0.55, 0.8); i = int((k * 0.27 + (0.05 if k % 2 else 0)) * SR); o[i:i + len(x)] += x
    for k in range(5): x = rampa(np.tanh(2 * np.sin(curva([(0, U(420, 520)), (0.5, U(600, 760)), (1, U(400, 480))], 0.42))) * lento(int(0.42 * SR), 60, 0.2, 1), 0.06, 0.12) * 0.07; i = int((0.2 + k * 0.78) * SR); o[i:i + len(x)] += x
    n = len(o); return rampa(o + filtro(ruido(n), 'bandpass', (150, 900), 1) * 0.05 * lento(n, 6, 0.4, 1), 0.4, 0.8)
def trote(): return junta([(casco(0.6 if k % 2 == 0 else 0.42), 0.07 if k % 2 == 0 else 0.13) for k in range(14)])
def fordinho(): # motor antigo que passa
    t = t_(4.5); u = np.linspace(-1, 1, len(t)); p = np.zeros(len(t)); s = 1 / 21.0
    for k in range(int(4.4 / s)): i = int((k * s + U(0, 0.003)) * SR); q = _b2(U(95, 120), 60, 0.05); p[i:i + len(q)] += q[:len(p) - i] * (0.7 if k % 4 else 1.1)
    return rampa((p * 0.6 + filtro(ruido(len(t)), 'bandpass', (600, 3000), 1) * 0.05) / (1 + (u * 3) ** 2), 0.3, 0.6)
def onibus(): x, u = motor(None, 4.5, 1.0); t = t_(0.5); q = filtro(ruido(len(t)), 'high', 2500) * np.exp(-t * 8) * 0.10; x[-len(q):] += q; return rampa(x, 0.3, 0.3)
def carro(): return rampa(motor(None, 3.6, 0.9)[0], 0.3, 0.4)
def bonde(): return _soma([(sino(88, 0.4, 0.7), 0), (sino(88, 0.4, 0.75), 0.2), (sino(88, 0.4, 0.6), 0.62)], 2.0) * np.exp(-t_(2.0) * 2)
def _soma(l, seg):
    o = np.zeros(int(seg * SR))
    for x, t in l: i = int(t * SR); x = x[:len(o) - i]; o[i:i + len(x)] += x
    return o
def badalada(f=1.0): # sino de igreja
    t = t_(5.0); x = sum(a * np.sin(2 * np.pi * 262 * f * r * (1 + q) * t + U(0, 6)) * np.exp(-t * d) for r, a, d in ((0.5, 0.5, 0.45), (1, 0.75, 0.7), (1.2, 0.55, 0.9), (1.5, 0.3, 1.2), (2.0, 0.6, 1.5), (2.52, 0.2, 2.2), (3.0, 0.22, 2.6), (4.1, 0.14, 3.8), (5.4, 0.08, 5.5)) for q in (0, 0.0012)); return rampa(x * 0.22 + 0.2 * filtro(ruido(len(t)) * np.exp(-t * 70), 'bandpass', (800, 5000)), 0.001, 0.8)
def igreja_sino(): return _soma([(badalada(1.0), 0), (badalada(0.84), 1.05), (badalada(1.0), 2.1), (badalada(0.84), 3.15), (badalada(1.0), 4.2)], 9.0)
def trovao(): n = int(6 * SR); t = t_(6); return rampa(np.tanh(2.2 * filtro(ruido(n), 'low', 170) * (np.exp(-t * 0.8) * np.minimum(1, t / 0.05)) * lento(n, 5, 0.25, 1) * 3) * 0.6 + filtro(ruido(n), 'bandpass', (300, 2200), 1) * np.exp(-t * 5) * 0.25, 0.01, 1.5)
def sirene_antiga(): t = t_(4.5); return rampa(filtro(np.tanh(2 * np.sin(curva([(0, 260), (0.35, 620), (0.6, 640), (1, 280)], 4.5))), 'low', 2200) * 0.3, 0.2, 0.8)
def canhao(): t = t_(2.8); return rampa(np.tanh(3 * _b(U(95, 125), U(34, 42), 3.2, 2.8, 14)) * 0.7 + filtro(ruido(len(t)), 'low', 900) * np.exp(-t * 6) * 0.7, 0.002, 0.8)
def tiro(): # estalo seco, corpo grave curto e a cauda que volta do campo
    t = t_(1.5); n = len(t); return rampa(np.tanh(2.5 * filtro(ruido(n), 'bandpass', (500, 7000)) * np.exp(-t * U(45, 70))) * 0.6 + _b(190, 60, 15, 1.5, 30) * 0.5 + filtro(ruido(n), 'low', U(700, 1200)) * np.exp(-t * U(5, 8)) * 0.28, 0.0008, 0.5)
def grito(): # brado de várias vozes, sem palavras
    o = np.zeros(int(1.5 * SR))
    for k in range(I(3, 7)): q = U(150, 330); d = U(0.35, 0.8); x = rampa(vogal([(0, q * 0.85), (0.3, q * U(1.15, 1.4)), (1, q * 0.8)], d, VOG[I(0, 3)], 0.5 * U(0.4, 1), 0.12), 0.03, 0.14); i = int(U(0, 0.5) * SR); o[i:i + len(x)] += x[:len(o) - i]
    return o
def ferro(): t = t_(0.7); f = U(1700, 2600); return rampa(sum(np.sin(2 * np.pi * f * r * t + U(0, 6)) * np.exp(-t * d) for r, d in ((1, 11), (1.52, 15), (2.31, 20), (3.17, 30))) * 0.14 + filtro(ruido(len(t)), 'high', 2500) * np.exp(-t * 90) * 0.4, 0.0008, 0.1)
def golpe(): return _soma([(_b2(U(300, 380), 38, 0.2) * 0.6 + martelo(0.5)[:1] * 0, 0), (martelo(0.45), 0.004)], 0.35)
def flecha(): t = t_(0.5); n = len(t); return rampa(_b2(U(150, 190), 22, 0.5) * 0.4 + filtro(ruido(n), 'bandpass', (1800, 5200)) * np.sin(np.pi * np.minimum(t / 0.42, 1)) ** 2 * 0.2, 0.002, 0.1)
def agua_bala(): t = t_(1.3); n = len(t); return rampa(filtro(ruido(n), 'bandpass', (350, 3800), 1) * np.minimum(t / 0.05, 1) * np.exp(-t * U(3.5, 4.8)) * 0.6 + _b(150, 60, 9, 1.3, 20) * 0.35, 0.004, 0.4)
def estilhaco(): # madeira e pedra que se partem
    o = np.zeros(int(1.2 * SR)); t = t_(1.2); o += np.tanh(2 * filtro(ruido(len(o)), 'low', 700) * np.exp(-t * 7)) * 0.5
    for k in range(18): x = martelo(U(0.1, 0.45)); i = int(U(0.0, 0.9) ** 1.6 * SR); o[i:i + len(x)] += x[:len(o) - i]
    return rampa(o, 0.001, 0.3)
# menus: madeira, metal e papel
def clique(): t = t_(0.06); return (np.sin(2 * np.pi * 950 * t) * np.exp(-t * 120) * 0.5 + np.sin(2 * np.pi * 2300 * t) * np.exp(-t * 190) * 0.2) * 0.7
def abre(): t = t_(0.2); return rampa(filtro(ruido(len(t)), 'bandpass', (1200, 5200)) * np.sin(np.pi * t / 0.2) ** 1.5 * 0.14, 0.01, 0.05) + _soma([(clique() * 0.5, 0.02)], 0.2)
def constroi(): return _soma([(martelo(0.75), 0), (martelo(0.6), 0.19), (martelo(0.85), 0.36), (_b(140, 70, 14, 0.4) * 0.5, 0.36)], 0.9)
def rua(): return _soma([(filtro(ruido(int(0.28 * SR)), 'bandpass', (700, 4200)) * np.sin(np.linspace(0, np.pi, int(0.28 * SR))) * 0.22, 0), (_b(120, 75, 18, 0.3) * 0.6, 0.24), (filtro(ruido(int(0.28 * SR)), 'bandpass', (900, 4600)) * np.sin(np.linspace(0, np.pi, int(0.28 * SR))) * 0.18, 0.34), (_b(120, 75, 18, 0.3) * 0.5, 0.56)], 0.95)
def destroi():
    n = int(1.3 * SR); t = t_(1.3); o = np.tanh(2 * filtro(ruido(n), 'low', 500) * np.exp(-t * 4.5)) * 0.55
    for k in range(26): x = martelo(U(0.1, 0.4)); i = int(U(0.02, 1.0) ** 1.5 * SR); o[i:i + len(x)] += x[:n - i]
    return rampa(o, 0.004, 0.3)
def planta(): return _soma([(filtro(ruido(int(0.22 * SR)), 'bandpass', (1500, 7000)) * np.sin(np.linspace(0, np.pi, int(0.22 * SR))) ** 2 * 0.2, 0.0), (_b(180, 110, 25, 0.2) * 0.4, 0.12), (filtro(ruido(int(0.22 * SR)), 'bandpass', (1700, 7600)) * np.sin(np.linspace(0, np.pi, int(0.22 * SR))) ** 2 * 0.16, 0.22)], 0.55)
def erro(): return _soma([(marimba(52, 0.2, 0.8), 0), (marimba(51, 0.2, 0.7), 0.13)], 0.7)
def aviso(): return _soma([(marimba(74, 0.3, 0.5), 0), (marimba(79, 0.3, 0.5), 0.11)], 0.9)
def bom(): return _soma([(marimba(m, 0.3, 0.55), i * 0.09) for i, m in enumerate((69, 74, 76, 78))], 1.2)
def ruim(): return _soma([(piano(m, 0.9, 0.5), i * 0.16) for i, m in enumerate((62, 58, 55))], 2.0)
def janela(): return _soma([(corda(m, 1.0, 0.6), i * 0.035) for i, m in enumerate((50, 57, 62, 66))], 1.9)
def grave_(): return _soma([(perc('timpano', 0.5, 0.9), 0), (cordas(50, 1.3, 0.6), 0.0), (cordas(51, 1.3, 0.4), 0.0), (perc('timpano', 0.5, 0.6), 0.5)], 2.4)
def moeda(): return _soma([(sum(np.sin(2 * np.pi * f * t_(0.5)) * np.exp(-t_(0.5) * d) for f, d in ((3150, 14), (5230, 20), (7900, 30))) * 0.12 * v, t) for v, t in ((1, 0), (0.8, 0.075), (0.6, 0.13))], 0.8)
def epoca(): # o motivo do jogo em fanfarra: quinta, tônica, segunda, terça
    f = Fita(6.5)
    for m, t, d in ((57, 0, 0.5), (62, 0.5, 0.75), (64, 1.25, 0.25), (66, 1.5, 0.5), (69, 2.0, 2.4)):
        for i, o, g in ((metal, 0, 0.7), (metal, -12, 0.5), (cordas, 12, 0.5)): f.poe(i(m + o, d, 0.8), t + 0.1, g, 0.2 if o else -0.1, 0.4)
    for m in (50, 57, 62, 66, 69, 74): f.poe(cordas(m, 2.4, 0.6), 2.1, 0.5, (m - 62) / 30, 0.5)
    for t, v in ((0.1, 0.5), (0.6, 0.6), (2.1, 1.0)): f.poe(perc('timpano', 0.5, v), t, 0.6, 0, 0.4)
    f.poe(badalada(1.12), 2.1, 0.35, 0, 0.4); return f.fecha(sala(2.4))
def mono(f): return lambda: np.atleast_2d(f())
VARIAS = {'tiro': (tiro, 4), 'grito': (grito, 4), 'ferro': (ferro, 3), 'golpe': (golpe, 2), 'flecha': (flecha, 2), 'canhao': (canhao, 3), 'agua_bala': (agua_bala, 2), 'estilhaco': (estilhaco, 2), 'sabia': (sabia, 3), 'bemtevi': (bemtevi, 2), 'arara': (arara, 2), 'galo': (galo, 2), 'galinha': (galinha, 3), 'cao': (cao, 4), 'boi': (boi, 3), 'cabra': (cabra, 2), 'gaivota': (gaivota, 3), 'carroca': (carroca, 2), 'trote': (trote, 2), 'fala': (lambda: fala(I(0, 2)), 6), 'fordinho': (fordinho, 2), 'carro': (carro, 3), 'martelo': (lambda: junta([(martelo(U(0.5, 0.8)), 0.33) for _ in range(I(3, 6))]), 3)}
LACOS = {'mata_dia': mata_dia, 'mata_noite': mata_noite, 'mar': lambda: laco(onda_mar, 30, 3), 'rio': rio, 'vento': lambda: laco(vento, 24, 3), 'chuva': chuva, 'gente': gente, 'transito': transito, 'cidade_longe': cidade_longe, 'fabrica_vapor': fabrica_vapor, 'fabrica_motor': fabrica_motor, 'obra': obra, 'trem_vapor': trem_vapor, 'trem_diesel': trem_diesel}
UM = {'cavalo': cavalo, 'apito': apito_vapor, 'trem_buzina': lambda: buzina_de((277, 349, 415), 1.6, 0.42), 'buzina_velha': lambda: rampa(filtro(np.tanh(3 * np.sin(curva([(0, 260), (0.3, 480), (0.7, 470), (1, 250)], 0.7))), 'bandpass', (350, 2600)) * 0.35, 0.03, 0.1), 'buzina': lambda: junta([(buzina_de((415, 494), 0.12, 0.36, 2600), 0.02), (buzina_de((415, 494), 0.3, 0.36, 2600), 0)]), 'onibus': onibus, 'bonde': bonde, 'sino': igreja_sino, 'navio': lambda: buzina_de((87, 131), 2.6, 0.55, 700), 'trovao': trovao, 'sirene': sirene_antiga}
MENU = {'clique': clique, 'abre': abre, 'constroi': constroi, 'rua': rua, 'destroi': destroi, 'planta': planta, 'erro': erro, 'aviso': aviso, 'bom': bom, 'ruim': ruim, 'janela': janela, 'grave': grave_, 'moeda': moeda, 'epoca': epoca}
ALVO = {'clique': 0.35, 'abre': 0.3, 'aviso': 0.45, 'moeda': 0.4}
def _um(a):
    pasta, n = a; base.rng = np.random.default_rng(zlib.crc32(n.encode())); o = []
    if n in LACOS: x = LACOS[n](); x = nivela(x, -22.0, 0.89); o = [(n, x)]
    elif n in VARIAS: f, k = VARIAS[n]; o = [('%s%d' % (n, i + 1), np.atleast_2d(f())) for i in range(k)]
    else: o = [(n, np.atleast_2d({**UM, **MENU}[n]()))]
    for m, x in o:
        if n not in LACOS: x = x * ALVO.get(n, 0.75) / (np.abs(x).max() + 1e-9)
        grava(x, os.path.join(pasta, m + '.ogg'), 4 if n in LACOS else 5)
        if n in LACOS: j = np.abs(x[:, 0] - x[:, -1]).max(); d = np.sort(np.abs(np.diff(x[0])))[int(x.shape[1] * 0.999)]; print('%-14s %5.1fs emenda %.3f (comum até %.3f)' % (m, x.shape[1] / SR, j, d), flush=True)
    return n
if __name__ == '__main__':
    os.makedirs(sys.argv[1], exist_ok=True)
    with Pool(2) as k:
        for n in k.imap_unordered(_um, [(sys.argv[1], n) for n in (sys.argv[2:] or [*LACOS, *VARIAS, *UM, *MENU])], chunksize=1): pass

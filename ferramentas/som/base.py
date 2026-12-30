"""Peças comuns do som do Marco Zero: instrumentos, sala e gravação. Tudo é calculado; nenhuma gravação ou amostra de terceiros."""
import numpy as np, subprocess, re
from scipy.signal import fftconvolve, butter, sosfilt, sosfiltfilt
SR = 44100
rng = np.random.default_rng(1822)
def hz(m): return 440.0 * 2 ** ((m - 69) / 12)
NOTAS = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
def midi(n):
    m = re.match(r'([A-G])([#b]?)(-?\d)', n); return NOTAS[m[1]] + {'#': 1, 'b': -1, '': 0}[m[2]] + 12 * (int(m[3]) + 1)
def t_(d): return np.arange(int(d * SR)) / SR
def ruido(n): return rng.standard_normal(n)
def filtro(x, tipo, f, o=2):
    f = np.clip(np.array(f, float) / (SR / 2), 1e-4, 0.98); return sosfilt(butter(o, f, tipo, output='sos'), x)
def rampa(x, a=0.004, r=0.02):
    n = len(x); a = min(int(a * SR), n // 2); r = min(int(r * SR), n // 2); x = x.copy()
    if a: x[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2
    if r: x[-r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** 2
    return x
def parciais(f, t, amps, decai, inarm=0.0, fase=None, desv=0.0):
    o = np.zeros(len(t))
    for k, (a, d) in enumerate(zip(amps, decai), 1):
        fk = f * k * np.sqrt(1 + inarm * k * k) * (1 + desv)
        if fk > 15000 or abs(a) < 1e-4: continue
        o += a * np.sin(2 * np.pi * fk * t + (rng.uniform(0, 6.28) if fase is None else fase)) * (np.exp(-t * d) if d else 1.0)
    return o

# ------------------------------------------------------------ instrumentos: (nota, duração em segundos, força 0..1) -> onda
def corda(m, d, v, p=0.18, brilho=1.0, cauda=1.0, corpo=(110, 220, 400), dupla=0.0, oit=False):
    f = hz(m); T = max(d + 0.25, 0.5) if cauda < 0.5 else min(d + 1.6 * cauda, 5.0); t = t_(T); k = np.arange(1, 34); a = np.sin(np.pi * k * p) / k ** (1.55 - 0.45 * brilho * (0.55 + 0.45 * v)); base = 0.55 + (f / 330) ** 0.8 * 0.75; dc = (base + 0.10 * (k - 1) * (0.7 + f / 700)) / cauda
    x = parciais(f, t, a, dc, 0.00006, 0.0)
    if dupla: x += 0.85 * parciais(f * (2 if oit else 1), t, a, dc, 0.00006, 0.0, dupla)
    e = ruido(len(t)) * np.exp(-t * 190); x += 0.10 * v * filtro(e, 'bandpass', (900, 4200)); y = x.copy()
    for fc in corpo: y += 0.35 * filtro(x, 'bandpass', (fc * 0.86, fc * 1.16))
    solta = np.where(t > d + 0.12, np.exp(-(t - d - 0.12) * (6.0 if cauda < 1.2 else 2.6)), 1.0); return rampa(y * solta, 0.0012, 0.05) * v * 0.55
def viola(m, d, v): return corda(m, d, v, 0.12, 1.35, 1.25, (180, 330, 520), 0.0016, m < 64)
def violao(m, d, v): return corda(m, d, v, 0.22, 0.75, 1.1)
def cavaco(m, d, v): return corda(m, d, v, 0.14, 1.3, 0.42, (420, 760), 0.0006)
def cravo(m, d, v): return corda(m, d, v * 0.8, 0.09, 1.7, 0.9, (300, 700), 0.0008) * 0.7
def baixo(m, d, v): return corda(m, d, v, 0.3, 0.35, 1.5, (70, 120)) * 1.25
def baixo_el(m, d, v):
    x = corda(m, d, v, 0.25, 0.55, 1.6, (90,)); return np.tanh(filtro(x, 'low', 900) * 2.2) * 0.62
def piano(m, d, v):
    f = hz(m); T = min(d + 1.2, 6.0); t = t_(T); k = np.arange(1, 26); a = np.sin(np.pi * k * 0.125) / k ** (1.0 + 0.9 * (1 - v)) * np.exp(-k * (0.035 + f / 9000)); dc = (0.28 + (f / 440) * 0.42) * (1 + 0.16 * (k - 1)); I = 0.00018 * (f / 260) ** 0.6
    x = sum(parciais(f, t, a, dc * q, I, None, s) for s, q in ((-0.0004, 1.0), (0.0, 1.9), (0.0005, 0.8))) / 2.2
    x += 0.05 * v * filtro(ruido(len(t)) * np.exp(-t * 90), 'bandpass', (250, 2400)); return rampa(x * np.where(t > d, np.exp(-(t - d) * 7.5), 1.0), 0.0018, 0.06) * v * 0.95
def epiano(m, d, v):
    f = hz(m); T = min(d + 0.5, 5); t = t_(T); mod = np.sin(2 * np.pi * f * t) * (0.9 + 1.3 * v) * np.exp(-t * 2.2) + 0.32 * v * np.sin(2 * np.pi * f * 14 * t) * np.exp(-t * 16)
    x = np.sin(2 * np.pi * f * t + mod * 0.8) * np.exp(-t * (0.7 + f / 900)); return rampa(x * np.where(t > d, np.exp(-(t - d) * 9), 1), 0.002, 0.05) * v * 0.62 * (1 + 0.12 * np.sin(2 * np.pi * 4.6 * t))
def vibra(f, t, prof, taxa, atraso=0.25): # frequência com vibrato que entra depois
    e = np.clip((t - atraso) / 0.35, 0, 1); j = np.cumsum(ruido(len(t))) ; j = filtro(j - j.mean(), 'low', 3, 1); j = j / (np.abs(j).max() + 1e-9)
    return 2 * np.pi * np.cumsum(f * (1 + prof * e * np.sin(2 * np.pi * taxa * t + rng.uniform(0, 6)) + 0.0012 * j)) / SR
def sopro(m, d, v, harm, ar=0.03, vib=0.005, taxa=5.0, atq=0.05, faixa=(1.0, 5.0)):
    f = hz(m); T = d + 0.09; t = t_(T); ph = vibra(f, t, vib, taxa); e = np.minimum(1, (t / atq)) ** 0.8 * (1 - 0.12 * np.exp(-((t - atq * 2) / 0.08) ** 2)) * np.where(t > d, np.exp(-(t - d) * 38), 1); x = np.zeros(len(t))
    for k, a in enumerate(harm, 1):
        if f * k < 15000: x += a * np.sin(ph * k + k * 0.7) * e ** (1 + 0.35 * (k - 1))
    n = filtro(ruido(len(t)), 'bandpass', (f * faixa[0], min(f * faixa[1], 15000))) * e; ch = np.exp(-t * 40) * filtro(ruido(len(t)), 'bandpass', (f * 1.5, min(f * 6, 15000)))
    return rampa(x + ar * n + 0.05 * v * ch, 0.004, 0.03) * v * 0.5
def flauta(m, d, v): return sopro(m, d, v, [1, 0.34 + 0.2 * v, 0.13, 0.05, 0.02], 0.05, 0.006, 5.1, 0.06)
def pifano(m, d, v): return sopro(m, d, v, [1, 0.18, 0.22, 0.05, 0.05], 0.11, 0.004, 5.6, 0.035)
def clarinete(m, d, v): return sopro(m, d, v, [1, 0.05, 0.55, 0.06, 0.28 * (0.5 + v / 2), 0.05, 0.14, 0.03, 0.07], 0.012, 0.0025, 4.8, 0.04) * 0.85
def oboe(m, d, v): return sopro(m, d, v, [0.55, 0.85, 1.0, 0.55, 0.28, 0.2, 0.12, 0.08, 0.04], 0.012, 0.005, 5.3, 0.035) * 0.5
def metal(m, d, v): return sopro(m, d, v, [1, 0.8, 0.62, 0.44, 0.3 * v, 0.22 * v, 0.14 * v, 0.09 * v, 0.05 * v], 0.01, 0.003, 4.8, 0.045) * 0.55
def tuba(m, d, v): return sopro(m, d, v, [1, 0.62, 0.36, 0.17, 0.09, 0.04], 0.01, 0.0, 4.0, 0.03) * 1.05
def cordas(m, d, v, n=5): # naipe de arcos
    f = hz(m); T = d + 0.45; t = t_(T); o = np.zeros(len(t))
    for q in range(n):
        ph = vibra(f * (1 + rng.uniform(-0.0032, 0.0032)), t, 0.0042, rng.uniform(4.7, 5.9), 0.1) + rng.uniform(0, 6.28)
        for k in range(1, 15):
            if f * k > 9000: break
            o += np.sin(ph * k) / k ** 1.28 * (0.55 if k == 2 else 1) * np.exp(-f * k / 5200)
    e = np.minimum(1, t / 0.16) ** 1.3 * np.where(t > d, np.exp(-(t - d) * 7.5), 1); return rampa(o * e, 0.01, 0.08) / n ** 0.6 * v * 0.42
def colchao(m, d, v): # teclado de fundo, sem ataque
    f = hz(m); T = d + 1.4; t = t_(T); o = np.zeros(len(t))
    for q in (-0.004, 0.0015, 0.0045):
        for k in range(1, 9): o += np.sin(2 * np.pi * f * (1 + q) * k * t + rng.uniform(0, 6.28)) / k ** 1.7 * (0.35 + 0.65 * np.sin(2 * np.pi * 0.11 * t + k) ** 2 if k > 2 else 1)
    e = np.minimum(1, t / 0.8) ** 1.5 * np.where(t > d, np.exp(-(t - d) * 2.6), 1); return rampa(o * e, 0.02, 0.2) * v * 0.2
def lamina(m, d, v, R=((1, 1, 1.0), (3.98, 0.34, 3.2), (9.9, 0.10, 9.0)), base=3.2, trem=0.0):
    f = hz(m); t = t_(min(3.8 / base + 0.35, 4.5)); x = sum(a * np.sin(2 * np.pi * f * r * t) * np.exp(-t * base * q) for r, a, q in R if f * r < 15000); x += 0.05 * filtro(ruido(len(t)) * np.exp(-t * 160), 'bandpass', (500, 3000))
    if trem: x *= 1 + trem * np.sin(2 * np.pi * 5.2 * t)
    return rampa(x, 0.0015, 0.08) * v * 0.6
def marimba(m, d, v): return lamina(m, d, v, base=5.5 + hz(m) / 260)
def vibrafone(m, d, v): x = lamina(m, d, v, ((1, 1, 1.0), (4.0, 0.22, 2.6), (10, 0.05, 6)), 1.1, 0.22); n = min(len(x), int((d + 0.7) * SR)); return rampa(x[:n], 0.0015, 0.35)
def sino(m, d, v): return lamina(m, d, v, ((0.5, 0.35, 0.6), (1, 1, 1.0), (1.19, 0.5, 1.2), (1.5, 0.3, 1.4), (2.0, 0.5, 1.7), (2.74, 0.24, 2.4), (4.1, 0.14, 3.6)), 1.0)
def sanfona(m, d, v): return sopro(m, d, v, [0.9, 1, 0.8, 0.62, 0.5, 0.34, 0.26, 0.18, 0.12, 0.08], 0.006, 0.0, 5, 0.06) * 0.3 + sopro(m + 0.09, d, v, [0.9, 1, 0.8, 0.62, 0.5, 0.34, 0.26, 0.18, 0.12], 0.0, 0.0, 5, 0.07) * 0.3
def fio(m, d, v): # voz sintética macia
    f = hz(m); T = d + 0.35; t = t_(T); ph = vibra(f, t, 0.004, 4.6, 0.3); x = sum(np.sin(ph * k) / k ** 2 * a for k, a in ((1, 1), (2, 0.6), (3, 0.9), (4, 0.4), (5, 0.6))); e = np.minimum(1, t / 0.09) * np.where(t > d, np.exp(-(t - d) * 9), 1); return rampa(x * e, 0.006, 0.05) * v * 0.42
# percussão (a nota escolhe o som)
def _b(f0, f1, dec, T, q=22): t = t_(T); return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * q)) / SR) * np.exp(-t * dec)
def perc(nome, d, v):
    if nome == 'bumbo': x = _b(120, 48, 8, 0.45) + 0.05 * filtro(ruido(int(0.45 * SR)) * np.exp(-t_(0.45) * 120), 'low', 3000)
    elif nome == 'surdo': x = _b(105, 66, 5.5, 0.8, 30) * 0.95
    elif nome == 'abafado': x = _b(110, 70, 15, 0.35, 30) * 0.7
    elif nome == 'tambor': x = _b(190, 92, 6.5, 0.7, 26) + 0.12 * filtro(ruido(int(0.7 * SR)) * np.exp(-t_(0.7) * 45), 'bandpass', (200, 1400))
    elif nome == 'conga': x = _b(330, 215, 12, 0.4, 60) * 0.7 + 0.14 * filtro(ruido(int(0.4 * SR)) * np.exp(-t_(0.4) * 80), 'bandpass', (400, 2600))
    elif nome == 'pandeiro': t = t_(0.16); x = filtro(ruido(len(t)), 'high', 5200) * np.exp(-t * 34) * 0.42 + 0.3 * _b(300, 210, 30, 0.16)
    elif nome == 'platinela': t = t_(0.2); x = filtro(ruido(len(t)), 'bandpass', (6200, 13000)) * np.exp(-t * 26) * 0.42
    elif nome == 'chocalho': t = t_(0.11); x = filtro(ruido(len(t)), 'bandpass', (4200, 10500)) * np.sin(np.pi * np.minimum(1, t / 0.11)) ** 1.6 * 0.42
    elif nome == 'escova': t = t_(0.22); x = filtro(ruido(len(t)), 'bandpass', (2200, 9000)) * np.minimum(1, t / 0.03) * np.exp(-t * 17) * 0.30
    elif nome == 'aro': t = t_(0.12); x = (np.sin(2 * np.pi * 1720 * t) + 0.6 * np.sin(2 * np.pi * 2650 * t)) * np.exp(-t * 75) * 0.42
    elif nome == 'caixa': t = t_(0.24); x = filtro(ruido(len(t)), 'bandpass', (1100, 8500)) * np.exp(-t * 21) * 0.40 + 0.35 * _b(240, 180, 24, 0.24)
    elif nome == 'triangulo': t = t_(0.9 if d > 0.3 else 0.12); x = sum(np.sin(2 * np.pi * f * t) * a for f, a in ((4180, 1), (6870, 0.6), (9310, 0.5))) * np.exp(-t * (5 if d > 0.3 else 40)) * 0.10
    elif nome == 'prato': t = t_(0.5); x = filtro(ruido(len(t)), 'high', 7000) * np.exp(-t * 9) * 0.2
    elif nome == 'chimbal': t = t_(0.07); x = filtro(ruido(len(t)), 'high', 7500) * np.exp(-t * 70) * 0.34
    elif nome == 'palma': t = t_(0.2); x = filtro(ruido(len(t)), 'bandpass', (900, 3800)) * (np.exp(-t * 32) + 0.7 * np.exp(-np.abs(t - 0.012) * 300)) * 0.34
    elif nome == 'timpano': x = _b(104, 98, 2.4, 1.8, 40) + 0.4 * _b(152, 147, 3.6, 1.8, 40)
    else: raise KeyError(nome)
    return rampa(x, 0.0008, 0.02) * v

# ------------------------------------------------------------ sala, mistura e gravação
def sala(T=1.8, claro=5200, pre=0.018):
    n = int((T + 0.2) * SR); t = np.arange(n) / SR; o = []
    for c in range(2):
        x = np.zeros(n)
        for a, b, q in ((120, 700, 1.0), (700, 2400, 1.25), (2400, claro, 2.0)): x += filtro(ruido(n), 'bandpass', (a, b)) * np.exp(-t * 6.9 / T * q)
        x *= np.minimum(1, t / 0.012); x = np.concatenate([np.zeros(int(pre * SR)), x]); o.append(x / np.sqrt((x ** 2).sum()))
    return np.array(o)
class Fita:
    def __init__(s, seg): s.n = int(seg * SR); s.seco = np.zeros((2, s.n)); s.molh = np.zeros((2, s.n))
    def poe(s, x, t0, g=1.0, pan=0.0, env=0.25):
        i = max(0, int(t0 * SR)); x = x[:max(0, s.n - i)]; a = (pan + 1) * np.pi / 4
        for c, q in enumerate((np.cos(a), np.sin(a))): s.seco[c, i:i + len(x)] += x * g * q * 1.2; s.molh[c, i:i + len(x)] += x * g * (0.6 + 0.4 * q) * env
    def fecha(s, ir, molhado=1.0): return s.seco + molhado * np.array([fftconvolve(s.molh[c], ir[c])[:s.n] for c in range(2)])
def nivela(x, alvo=-20.0, teto=0.89): # volume percebido parecido em tudo; limite macio
    y = filtro(filtro(x, 'high', 90, 1), 'low', 9000, 1); q = int(0.4 * SR); p = np.sqrt(np.mean(y[:, :y.shape[1] // q * q].reshape(2, -1, q) ** 2, axis=(0, 2))); p = p[p > p.max() * 0.1]; x = x * 10 ** (alvo / 20) / np.sqrt(np.mean(p ** 2))
    return np.where(np.abs(x) > teto * 0.7, np.sign(x) * teto * (0.7 + 0.3 * np.tanh((np.abs(x) / teto - 0.7) / 0.3)), x)
def grava(x, arq, q=4, sr=SR):
    if x.ndim == 1: x = x[None]
    b = (np.clip(x, -1, 1).T * 32767).astype('<i2').tobytes(); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-f', 's16le', '-ar', str(SR), '-ac', str(x.shape[0]), '-i', '-', '-ar', str(sr), '-c:a', 'libvorbis', '-q:a', str(q), arq], input=b, check=True)
def aproxima(x, quanto=0.45, jan=2.5): # encurta a distância entre trechos fracos e fortes, devagar, sem mexer nos ataques
    n = int(jan * SR); e = np.sqrt(np.maximum(fftconvolve((x ** 2).mean(0), np.hanning(n) / np.hanning(n).sum(), 'same'), 1e-10)); r = np.sqrt(np.mean(e ** 2)); return x * (np.maximum(e, r * 0.12) / r) ** -quanto

"""Músicas originais do Marco Zero. Cada peça: melodia escrita nota a nota (A e B, oito compassos cada), acordes e um acompanhamento por estilo.
Um motivo comum abre várias delas: quinta grave, tônica, segunda, terça. Uso: python3 musicas.py <pasta> [nomes]"""
import sys, zlib, os
from multiprocessing import Pool
import base; from base import *
QUAL = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 7, 10), 'm7': (0, 3, 7, 10), 'maj7': (0, 4, 7, 11), '6': (0, 4, 7, 9), 'm6': (0, 3, 7, 9), '7b9': (4, 7, 10, 13), 'sus': (0, 5, 7), 'maj9': (4, 7, 11, 14), 'm9': (3, 7, 10, 14)}
def acorde(c): m = re.match(r'([A-G][#b]?)(.*)', c); r = NOTAS[m[1][0]] + (1 if '#' in m[1] else -1 if 'b' in m[1][1:] else 0); return r % 12, QUAL[m[2]]
def voz(c, centro=57, n=4): # notas do acorde perto do centro
    r, q = acorde(c); l = sorted({m for m in range(centro - 9, centro + 10) if (m - r) % 12 in [x % 12 for x in q]}, key=lambda m: abs(m - centro))[:n]; return sorted(l)
def grave(c, lo=40): r, _ = acorde(c); return lo + (r - lo) % 12
def quinta(c, lo=36): g = grave(c, lo); return g + 7 if g + 7 < lo + 15 else g - 5
def le(s): # "D5:1 E5:.5 | ..." em lista de compassos
    o = []
    for c in s.strip().split('|'):
        t = 0.0; b = []
        for q in c.split(): n, d = q.split(':'); d = float(d); b.append((t, n, d)); t += d
        o.append(b)
    return o
class Peca:
    def __init__(s, nome, bpm, tempos, ac, mel, est, solos, T=1.9, molh=0.9, forma='iAAbABAf', nivel=-20.0, comp=0.35):
        s.comp = comp; s.nome = nome; s.q = 60 / bpm; s.b = tempos; s.ac = {k: [c.split() for c in v.split('|')] for k, v in ac.items()}; s.mel = {k: le(v) for k, v in mel.items()}; s.est = est; s.solos = solos; s.T = T; s.molh = molh; s.forma = forma; s.nivel = nivel
        for k in s.mel:
            assert len(s.mel[k]) == len(s.ac[k]) == 8, (nome, k, len(s.mel[k]), len(s.ac[k]))
            for i, c in enumerate(s.mel[k]): assert abs(sum(x[2] for x in c) - tempos) < 1e-6, (nome, k, i + 1, sum(x[2] for x in c))
    def toca(s, ins, n, t, d, v, g=1.0, pan=0.0, env=0.25):
        t = t * s.q + s.t0 + base.rng.normal(0, 0.006); v = float(np.clip(v * base.rng.uniform(0.9, 1.08), 0.05, 1))
        if ins == 'perc': x = perc(n, d * s.q, v)
        else:
            k = (ins.__name__, n, round(d, 3), round(v * 6)); x = s.guarda.get(k)
            if x is None or base.rng.random() < 0.35: x = s.guarda[k] = ins(n, d * s.q, round(v * 6) / 6 or 0.12)
        q = x if ins == 'perc' else filtro(x, 'high', 250, 1); s.peso[s.quem] += float((q * q).sum()) * g * g; s.fita.poe(x, t, g, pan, env)
    def faz(s):
        base.rng = np.random.default_rng(zlib.crc32(s.nome.encode())); s.guarda = {}; s.peso = {'solo': 0.0, 'ac': 0.0}; s.quem = 'ac'; s.t0 = 0.25; F = []
        for q in s.forma: F += {'i': [('i', i) for i in range(4)], 'f': [('f', i) for i in range(2)], 'A': [('A', i) for i in range(8)], 'B': [('B', i) for i in range(8)], 'b': [('b', i) for i in range(8)]}[q]
        s.fita = Fita(len(F) * s.b * s.q + 6.0); vez = {}; bl = -1; n = len(F)
        for c, (p, i) in enumerate(F):
            k = 'B' if p in 'Bb' else 'A'; ac = s.ac[k][i] if p != 'f' else [s.ac['A'][7][-1]]; t = c * s.b
            if i == 0: bl += 1
            forca = {'i': 0.62, 'f': 0.55}.get(p, 0.78 + 0.05 * min(bl, 5)); so_ac = p in 'if'; fim = p == 'f' and i == 1
            if fim:
                for j, m in enumerate([grave(ac[0], 36)] + voz(ac[0], 60, 4)): s.toca(s.est.ultima, m, t + 0.06 * j, s.b * 1.4, 0.55, 0.8, 0.1 * (j - 2))
                continue
            s.quem = 'ac'
            for j, a in enumerate(ac): s.est.toca(s, a, t + j * s.b / len(ac), s.b / len(ac), forca, c, bl, i, so_ac)
            if so_ac: continue
            sol = s.solos[(bl - 1) % len(s.solos)]
            s.quem = 'solo'
            for (u, nt, d) in s.mel[k][i]:
                if nt == '-': continue
                fr = 0.62 + 0.13 * (u == 0) + 0.10 * np.sin(np.pi * (i + u / s.b) / 8)
                for (ins, oit, g, pan, modo) in sol:
                    m = midi(nt) + oit
                    if modo == 'terca': # segunda voz: nota do acorde logo abaixo
                        a = ac[min(len(ac) - 1, int(u / s.b * len(ac)))]; r, q = acorde(a); m = next(z for z in range(m - 3, m - 13, -1) if (z - r) % 12 in [x % 12 for x in q])
                    if modo == 'longa' and d < 1: continue
                    s.toca(ins, m, t + u, d * (0.96 if modo != 'solta' else 0.8), fr, g, pan, 0.34)
        x = s.fita.fecha(sala(s.T), s.molh); x = np.array([filtro(c, 'high', 32) for c in x]); x = aproxima(x, s.comp); fi = int(3.0 * SR); x[:, -fi:] *= np.linspace(1, 0, fi) ** 1.5; return nivela(x, s.nivel)

# ------------------------------------------------------------ acompanhamentos
class Est:
    ultima = staticmethod(violao)
    def __init__(s, ultima=None, **k): s.__dict__.update(k); s.ultima = ultima or violao
class Dedilhado(Est): # cordas dedilhadas, com baixo no polegar
    def toca(s, p, a, t, d, f, c, bl, i, so):
        ins = s.ins; V = voz(a, s.centro, 4); ord = s.ordem; e = s.passo; p.toca(ins, grave(a, 40), t, d * 0.95, f * 0.82, 0.8, -0.18)
        if d >= 4: p.toca(ins, quinta(a, 40), t + 2, d * 0.45, f * 0.6, 0.7, -0.18)
        for k in range(1, int(d / e)):
            p.toca(ins, V[ord[k % len(ord)] % len(V)], t + k * e, e * 2.5, f * (0.5 if k % 2 else 0.6), 0.62, 0.15)
        if getattr(s, 'fundo', None) and bl >= 2:
            for k, m in enumerate(voz(a, 55, 3)): p.toca(s.fundo, m, t, d, 0.42, s.gf, 0.3 * (k - 1), 0.45)
        for q, tt, v in getattr(s, 'perc', []):
            if bl >= 1 and tt < d: p.toca('perc', q, t + tt, 0.25, v * f, 0.5, 0.35 if q != 'tambor' else -0.1, 0.35)
class Arcos(Est): # barroco mineiro: arcos, cravo e baixo contínuo
    def toca(s, p, a, t, d, f, c, bl, i, so):
        V = voz(a, 60, 4)
        for k in range(int(d)): p.toca(cordas, (grave(a, 40), grave(a, 40) + 12, quinta(a, 40), grave(a, 40) + 12)[k % 4], t + k, 0.8, f * 0.55, 0.62, -0.35, 0.4)
        for k in range(int(d * 2)): p.toca(cravo, V[(0, 2, 1, 3, 2, 1, 3, 2)[k % 8]], t + k / 2, 0.5, f * 0.5, 0.42, 0.3, 0.3)
        if bl >= 2:
            for k, m in enumerate(V[:3]): p.toca(cordas, m, t, d, 0.5, 0.42, 0.25 * (k - 1), 0.5)
class Choro(Est): # violão de baixaria, cavaquinho e pandeiro (compasso de 4 = dois de 2/4)
    def toca(s, p, a, t, d, f, c, bl, i, so):
        g = grave(a, 40); V = voz(a, 67, 4); prox = i in (3, 7) and d >= 4
        for k in range(int(d)):
            if prox and k == 3:
                for j, x in enumerate((0, 2, 4, 5)): p.toca(violao, g + 7 - x, t + 3 + j / 4, 0.25, f * 0.7, 0.8, -0.25)
            else: p.toca(violao, g if k % 2 == 0 else quinta(a, 40), t + k, 0.8, f * 0.8, 0.85, -0.25)
            for u, v in ((0.25, 0.42), (0.5, 0.62), (0.75, 0.42)) if s.leve else ((0.5, 0.62), (0.75, 0.5)):
                for m in V[:4]: p.toca(cavaco, m, t + k + u + 0.006 * (m - V[0]) / 4, 0.18, f * v, 0.20, 0.35)
            if bl >= 1:
                for u, q, v in ((0, 'abafado', 0.5), (0.25, 'platinela', 0.32), (0.5, 'pandeiro', 0.62), (0.75, 'platinela', 0.36)): p.toca('perc', q, t + k + u, 0.2, v * f, 0.55, 0.1, 0.25)
class Valsa(Est):
    def toca(s, p, a, t, d, f, c, bl, i, so):
        g = grave(a, 36) if c % 2 == 0 else quinta(a, 38); p.toca(piano, g, t, 1.4, f * 0.62, 0.6, -0.25)
        for k in (1, 2):
            for m in voz(a, 57, 3): p.toca(piano, m, t + k, 0.55, f * 0.42, 0.42, -0.05)
        if bl >= 2:
            for k, m in enumerate(voz(a, 60, 3)): p.toca(cordas, m, t, 2.9, 0.42, 0.34, 0.35 * (k - 1), 0.5)
class Maxixe(Est): # banda de coreto: tuba, metais no contratempo, caixa
    def toca(s, p, a, t, d, f, c, bl, i, so):
        for k in range(int(d)):
            p.toca(tuba, grave(a, 34) if k % 2 == 0 else quinta(a, 34), t + k, 0.55, f * 0.75, 0.62, -0.15, 0.2)
            for u, v in ((0.25, 0.4), (0.5, 0.6), (0.75, 0.35)) if k % 2 == 0 else ((0.5, 0.6),):
                for j, m in enumerate(voz(a, 60, 3)): p.toca(metal, m, t + k + u, 0.16, f * v, 0.24, 0.2 + 0.12 * j, 0.3)
            if bl >= 1:
                p.toca('perc', 'bumbo', t + k, 0.3, 0.42 * f if k % 2 == 0 else 0.3 * f, 0.6)
                for u, v in ((0, 0.3), (0.25, 0.2), (0.5, 0.42), (0.75, 0.24)): p.toca('perc', 'caixa', t + k + u, 0.2, v * f, 0.30, 0.15, 0.3)
class Cancao(Est): # samba-canção do rádio: piano, arcos, escovinha, contrabaixo
    def toca(s, p, a, t, d, f, c, bl, i, so):
        V = voz(a, 58, 4)
        for k, u in enumerate((0, 1.5, 2.5) if d >= 4 else (0, 1.5)):
            for j, m in enumerate(V): p.toca(piano, m, t + u + 0.012 * j, 1.1, f * (0.48 if k else 0.56), 0.36, -0.2)
        p.toca(baixo, grave(a, 33), t, 1.7, f * 0.7, 0.72); 
        if d >= 4: p.toca(baixo, quinta(a, 33), t + 2, 1.7, f * 0.6, 0.66)
        if bl >= 1:
            for k in range(int(d * 2)): p.toca('perc', 'escova', t + k / 2, 0.3, f * (0.42 if k % 2 else 0.26), 0.42, 0.3, 0.3)
        if bl >= 2:
            for k, m in enumerate(voz(a, 62, 3)): p.toca(cordas, m, t, d, 0.44, 0.42, 0.35 * (k - 1), 0.55)
class Bossa(Est):
    def toca(s, p, a, t, d, f, c, bl, i, so):
        P = ((0, 0.9), (1, 0.4), (1.5, 0.9), (2.5, 0.9), (3.5, 0.45)) if c % 2 == 0 else ((0.5, 0.9), (1.5, 0.4), (2, 0.9), (3, 0.9))
        for u, l in P:
            if u < d:
                for j, m in enumerate(voz(a, 60, 4)): p.toca(violao, m, t + u + 0.004 * j, l, f * 0.55, 0.40, -0.28)
        for u, m, l in ((0, grave(a, 33), 1.4), (1.5, quinta(a, 33), 0.45), (2, quinta(a, 33), 1.4), (3.5, grave(a, 33), 0.45)):
            if u < d: p.toca(baixo, m, t + u, l, f * 0.66, 0.70)
        if bl >= 1 and d >= 4:
            for k in range(8): p.toca('perc', 'chocalho', t + k / 2, 0.1, f * (0.4 if k % 2 else 0.55), 0.42, 0.4, 0.25)
            for u in ((0, 1.5, 3) if c % 2 == 0 else (1, 2.5)): p.toca('perc', 'aro', t + u, 0.1, f * 0.55, 0.36, -0.1, 0.35)
            for u in (0, 1.5, 2, 3.5): p.toca('perc', 'bumbo', t + u, 0.2, f * 0.24, 0.42)
class Avenida(Est): # piano elétrico, baixo e bateria
    def toca(s, p, a, t, d, f, c, bl, i, so):
        V = voz(a, 60, 4)
        for u, l in ((0, 0.7), (0.75, 0.3), (2.5, 0.9)) if c % 2 == 0 else ((0.5, 0.4), (1.5, 0.8), (3.25, 0.5)):
            for j, m in enumerate(V): p.toca(epiano, m, t + u, l, f * 0.55, 0.32, 0.3 * (1 if j % 2 else -1))
        g = grave(a, 33)
        for u, m, l in ((0, g, 0.6), (0.75, g, 0.2), (1.5, g + 12, 0.35), (2, quinta(a, 33), 0.6), (2.75, g + 10 if '7' in a and 'maj' not in a else g + 12, 0.25), (3.5, g, 0.4)): p.toca(baixo_el, m, t + u, l, f * 0.7, 0.55)
        if bl >= 1:
            for k in range(16 if bl >= 2 else 8): q = 4 if bl >= 2 else 2; p.toca('perc', 'chimbal', t + k / q, 0.1, f * (0.5 if k % 2 == 0 else 0.26), 0.36, 0.3, 0.12)
            for u in (0, 1.75, 2.5): p.toca('perc', 'bumbo', t + u, 0.2, f * 0.55, 0.62, 0, 0.08)
            for u in (1, 3): p.toca('perc', 'caixa', t + u, 0.2, f * 0.45, 0.46, 0, 0.3)
class Rede(Est): # colchão, marimba em anéis, batida leve
    def toca(s, p, a, t, d, f, c, bl, i, so):
        V = voz(a, 60, 4); W = V + [V[0] + 12, V[1] + 12]
        for k, m in enumerate(V): p.toca(colchao, m, t, d, 0.62, 0.32, 0.45 * (k / 1.5 - 1), 0.5)
        p.toca(colchao, grave(a, 36), t, d, 0.6, 0.42)
        if s.anel:
            for k in range(int(d * 2)): p.toca(marimba, W[(0, 2, 4, 1, 3, 5, 2, 4, 1, 3, 0, 4)[(k + c * 8) % 12] % len(W)] + 12, t + k / 2, 0.4, f * (0.42 if k % 4 else 0.55), 0.40, 0.5 * np.sin(k * 1.3 + c), 0.4)
        else:
            for k, u in enumerate((0, 1, 1.5, 2.5, 3)): p.toca(piano, W[(0, 2, 3, 1, 4)[k]], t + u, 1.8, f * 0.36, 0.42, -0.25 + 0.12 * k, 0.45)
        if bl >= 1 and s.anel:
            for u, q, v in ((0, 'bumbo', 0.55), (2.5, 'bumbo', 0.42), (2, 'palma', 0.36)): p.toca('perc', q, t + u, 0.2, v * f, 0.55, 0, 0.25)
            for k in range(8): p.toca('perc', 'chimbal', t + k / 2 + (0.03 if k % 2 else 0), 0.1, f * (0.2 if k % 2 == 0 else 0.34), 0.28, 0.35, 0.15)
class Alerta(Est): # apreensão: pulso grave e arcos
    def toca(s, p, a, t, d, f, c, bl, i, so):
        g = grave(a, 36); V = voz(a, 55, 3)
        for k in range(int(d * 2)):
            if s.novo: p.toca(baixo_el, g, t + k / 2, 0.3, f * (0.62 if k % 4 == 0 else 0.42), 0.5)
            else: p.toca(cordas, (g, g + 7, g + 12, g + 7)[k % 4], t + k / 2, 0.32, f * 0.55, 0.42, -0.3, 0.3)
        for k, m in enumerate(V): p.toca(colchao if s.novo else cordas, m, t, d, 0.5, 0.5, 0.35 * (k - 1), 0.5)
        for u, v in ((0, 0.75), (1.5, 0.45), (2, 0.6), (3.5, 0.4)):
            if u < d: p.toca('perc', 'timpano' if u == 0 and c % 2 == 0 else 'tambor', t + u, 0.4, v * f, 0.55, 0.1, 0.4)
class Hino(Est): # tema da abertura: viola, arcos que crescem
    def toca(s, p, a, t, d, f, c, bl, i, so):
        V = voz(a, 57, 4); p.toca(viola, grave(a, 38), t, d, f * 0.7, 0.62, -0.25, 0.35)
        for k in range(1, int(d * 2)): p.toca(viola, V[(0, 1, 2, 3, 2, 1, 3, 2)[k % 8] % len(V)], t + k / 2, 1.2, f * 0.48, 0.46, -0.2 + 0.08 * (k % 4), 0.35)
        if bl >= 2:
            for k, m in enumerate(voz(a, 60, 4)): p.toca(cordas, m, t, d, 0.36 + 0.05 * bl, 0.42, 0.3 * (k - 1.5), 0.55)
            p.toca(cordas, grave(a, 36), t, d, 0.5, 0.5, 0.0, 0.4)
        if bl >= 3: p.toca('perc', 'timpano', t, 0.5, 0.5 if i % 2 == 0 else 0.3, 0.42, 0, 0.5)

# ------------------------------------------------------------ as peças: (instrumento, oitava, volume, lado, modo)
P = [
Peca('abertura', 84, 4, {'A': 'D|G|Bm|A|G|Em|Em A7|D', 'B': 'D|G|Em|A|Bm|G|A7|D'}, {
 'A': 'A4:1 D5:1.5 E5:.5 F#5:1|E5:2 D5:1 B4:1|A4:1 D5:1.5 E5:.5 F#5:1|A5:3 E5:1|B5:1.5 A5:.5 F#5:1 D5:1|E5:1.5 F#5:.5 E5:1 D5:1|B4:1 D5:1 E5:1 C#5:1|D5:4',
 'B': 'F#5:1 G5:1 A5:1.5 F#5:.5|B5:2 A5:2|G5:1 F#5:1 E5:1.5 D5:.5|F#5:2 E5:2|D5:1 E5:1 F#5:1.5 A5:.5|G5:2 F#5:1 D5:1|E5:1 F#5:.5 E5:.5 D5:1 C#5:1|D5:4'},
 Hino(viola), [[(flauta, 0, 0.62, 0.15, '')], [(cordas, 0, 0.75, 0.0, ''), (flauta, 0, 0.35, 0.2, '')], [(clarinete, 0, 0.5, 0.2, ''), (cordas, 0, 0.35, -0.2, 'terca')], [(cordas, 0, 0.8, 0.0, ''), (metal, -12, 0.45, 0.25, ''), (flauta, 12, 0.22, 0.2, 'longa')]], 2.4, 1.0, 'iABAf', comp=0.62),
Peca('povoado1', 84, 4, {'A': 'D|C|G|D|D|C|D Am|D', 'B': 'G|G D|C|D|G|C|D Am|D'}, {
 'A': 'D5:1 F#5:.5 A5:.5 G5:1 F#5:1|E5:1 G5:.5 E5:.5 C5:2|D5:1 E5:.5 F#5:.5 G5:1 B5:1|A5:3 -:1|A5:1 G5:.5 F#5:.5 E5:1 D5:1|C5:1 E5:1 G5:1.5 E5:.5|F#5:1 E5:.5 D5:.5 E5:1 C5:1|D5:4',
 'B': 'B4:1 D5:1 G5:1.5 A5:.5|B5:1 G5:1 A5:2|G5:1 E5:1 C5:1 E5:1|F#5:1 D5:1 A4:2|B4:1 D5:1 G5:1 B5:1|C6:1 B5:.5 A5:.5 G5:2|F#5:1 E5:.5 D5:.5 E5:1 C5:1|D5:4'},
 Dedilhado(viola, ins=viola, centro=60, ordem=(0, 1, 2, 3, 2, 1, 3, 1), passo=0.5, perc=[('chocalho', 0.5, 0.4), ('chocalho', 1.5, 0.4), ('chocalho', 2.5, 0.4), ('chocalho', 3.5, 0.4)]), [[(viola, 0, 0.8, 0.1, '')], [(viola, 0, 0.7, 0.1, ''), (viola, 0, 0.5, 0.25, 'terca')], [(pifano, 0, 0.6, 0.1, '')], [(pifano, 0, 0.55, 0.1, ''), (viola, 0, 0.5, -0.1, 'terca')]], 1.5, 0.75),
Peca('povoado2', 92, 3, {'A': 'Am|Am|G|Am|Am|Am|Dm|Am', 'B': 'Dm|G|C|C|Dm|G|Am|Am'}, {
 'A': 'A4:1 C5:1 E5:1|G5:2 E5:1|D5:1 E5:.5 D5:.5 B4:1|C5:2 A4:1|A4:1 C5:1 E5:1|A5:2 G5:1|F5:1 E5:.5 D5:.5 F5:1|E5:3',
 'B': 'D5:1 F5:1 A5:1|G5:1.5 F5:.5 D5:1|C5:1 E5:1 G5:1|E5:2 C5:1|D5:1 F5:1 E5:.5 D5:.5|B4:1 D5:1 G4:1|C5:1 A4:1 B4:1|A4:3'},
 Dedilhado(viola, ins=violao, centro=57, ordem=(0, 1, 2, 3, 2, 1), passo=0.5, fundo=cordas, gf=0.28, perc=[('tambor', 0, 0.34), ('tambor', 2, 0.2), ('chocalho', 1, 0.36), ('chocalho', 2, 0.3)]), [[(pifano, 0, 0.6, 0.15, '')], [(pifano, 0, 0.6, 0.15, '')], [(viola, 0, 0.7, -0.1, '')], [(pifano, 0, 0.55, 0.15, ''), (viola, 0, 0.45, -0.15, 'terca')]], 2.2, 1.0),
Peca('vila1', 84, 3, {'A': 'Dm|Dm|A7|Dm|Gm|Dm|A7|Dm', 'B': 'F|C|Bb|F|Gm|Dm|A7|Dm'}, {
 'A': 'F5:1.5 E5:.5 D5:1|A5:2 F5:1|G5:1 E5:1 C#5:1|D5:3|Bb5:1.5 A5:.5 G5:1|A5:2 F5:1|E5:1 F5:.5 E5:.5 C#5:1|D5:3',
 'B': 'C5:1 F5:1 A5:1|G5:1.5 F5:.5 E5:1|D5:1 F5:1 Bb5:1|A5:3|G5:1 Bb5:1 A5:.5 G5:.5|F5:1 A5:1 D5:1|E5:1.5 D5:.5 C#5:1|D5:3'},
 Dedilhado(ins=violao, centro=58, ordem=(0, 1, 2, 3, 2, 1), passo=0.5, fundo=cordas, gf=0.34), [[(flauta, 0, 0.62, 0.15, '')], [(violao, 0, 0.8, 0.1, '')], [(flauta, 0, 0.6, 0.15, '')], [(cordas, 0, 0.6, -0.1, ''), (flauta, 0, 0.45, 0.2, 'terca')]], 2.0, 0.9),
Peca('vila2', 76, 4, {'A': 'G|D|C|G|G|Am|D7|G', 'B': 'Em|B7|C|D|Em|Am|D7|G'}, {
 'A': 'D5:1 G5:1.5 A5:.5 B5:1|A5:1.5 B5:.5 A5:1 F#5:1|G5:1 E5:1 C5:1 E5:1|D5:3 B4:1|B4:1 D5:1 G5:1 B5:1|A5:1 G5:.5 F#5:.5 E5:2|D5:1 F#5:1 A5:1 C6:1|B5:4',
 'B': 'E5:1 G5:1 B5:1.5 A5:.5|F#5:1 D#5:1 B4:2|G5:1 E5:1 C6:1.5 B5:.5|A5:2 D5:2|B5:1 G5:1 E5:1 D5:1|C5:1 E5:1 A5:1 G5:1|F#5:1 G5:.5 A5:.5 F#5:1 D5:1|G5:4'},
 Arcos(cravo), [[(oboe, 0, 0.6, 0.1, '')], [(cordas, 0, 0.62, -0.1, ''), (cordas, 0, 0.42, 0.25, 'terca')], [(flauta, 0, 0.55, 0.15, '')], [(oboe, 0, 0.5, 0.1, ''), (cordas, 0, 0.5, -0.2, 'terca')]], 2.8, 1.1),
Peca('cidade1', 92, 4, {'A': 'F|C7|C7|F|F|Bb|C7|F', 'B': 'Dm|Gm|A7|Dm|Gm|C7|F C7|F'}, {
 'A': 'C5:.5 F5:.5 A5:.5 C6:.5 A5:1 F5:1|G5:.5 A5:.5 Bb5:.5 G5:.5 E5:1 C5:1|C5:.5 E5:.5 G5:.5 Bb5:.5 G5:1 E5:1|A5:1 F5:.5 G5:.5 A5:1 -:1|C5:.5 F5:.5 A5:.5 C6:.5 D6:1 C6:1|Bb5:.5 A5:.5 G5:.5 F5:.5 D5:1 Bb4:1|C5:.5 D5:.5 E5:.5 G5:.5 Bb5:.5 A5:.5 G5:.5 E5:.5|F5:2 F5:1 -:1',
 'B': 'D5:.5 F5:.5 A5:.5 F5:.5 D6:1 A5:1|Bb5:.5 A5:.5 G5:.5 Bb5:.5 D6:1 Bb5:1|C#5:.5 E5:.5 A5:.5 G5:.5 E5:1 C#5:1|D5:.5 E5:.5 F5:.5 G5:.5 A5:2|G5:.5 Bb5:.5 D6:.5 Bb5:.5 G5:1 F5:1|E5:.5 G5:.5 C6:.5 Bb5:.5 G5:1 E5:1|A5:.5 G5:.5 F5:.5 A5:.5 G5:.5 E5:.5 Bb5:.5 G5:.5|F5:3 -:1'},
 Choro(leve=True), [[(flauta, 0, 0.62, 0.1, 'solta')], [(flauta, 0, 0.58, 0.1, 'solta'), (clarinete, 0, 0.32, -0.15, 'terca')], [(clarinete, 0, 0.6, -0.1, 'solta')], [(cavaco, 0, 0.9, 0.2, ''), (flauta, 0, 0.4, 0.0, 'terca')]], 1.2, 0.6),
Peca('cidade2', 126, 3, {'A': 'Am|Am|Dm|Dm|E7|E7|Am|Am', 'B': 'C|C|F|C|Dm|Am|E7|Am'}, {
 'A': 'E5:2 D5:1|C5:1 B4:1 A4:1|D5:2 F5:1|A5:3|G#5:2 F5:1|E5:1 D5:1 B4:1|C5:2 B4:1|A4:3',
 'B': 'G5:2 E5:1|C6:2 B5:1|A5:1 F5:1 A5:1|G5:3|F5:2 D5:1|E5:2 C5:1|D5:1 B4:1 G#4:1|A4:3'},
 Valsa(piano), [[(piano, 0, 0.72, 0.2, '')], [(piano, 0, 0.66, 0.2, ''), (piano, 12, 0.3, 0.3, 'longa')], [(cordas, 0, 0.6, 0.0, '')], [(clarinete, 0, 0.55, 0.1, '')], [(piano, 0, 0.62, 0.2, ''), (cordas, 0, 0.42, -0.1, '')]], 2.0, 0.85, 'iAABABAABAf'),
Peca('industria1', 98, 4, {'A': 'Gm|D7|Cm|D7|Gm|Cm|D7|Gm', 'B': 'Bb|F7|Eb|F7 Bb|Cm|Gm|D7|Gm'}, {
 'A': 'D5:.75 G5:.75 A5:.5 Bb5:1 G5:1|F#5:.75 G5:.75 F#5:.5 A5:1 D5:1|C5:.75 Eb5:.75 G5:.5 C6:1 G5:1|A5:.75 F#5:.75 G5:.5 D5:2|D5:.75 G5:.75 A5:.5 Bb5:1 D6:1|C6:.75 Bb5:.75 G5:.5 Eb5:2|D5:.75 F#5:.75 A5:.5 C6:.5 A5:.5 F#5:1|G5:3 -:1',
 'B': 'F5:.75 Bb5:.75 D6:.5 C6:1 Bb5:1|A5:.75 C6:.75 A5:.5 F5:2|Eb5:.75 G5:.75 Bb5:.5 C6:1 G5:1|F5:.75 A5:.75 C6:.5 Bb5:2|G5:.75 C6:.75 Bb5:.5 G5:1 Eb5:1|D5:.75 G5:.75 Bb5:.5 D6:2|C6:.75 A5:.75 F#5:.5 A5:1 D5:1|G5:3 -:1'},
 Maxixe(metal), [[(clarinete, 0, 0.62, -0.1, 'solta')], [(metal, 0, 0.55, 0.15, 'solta'), (clarinete, 0, 0.35, -0.2, 'terca')], [(clarinete, 0, 0.6, -0.1, 'solta'), (flauta, 12, 0.2, 0.2, 'solta')], [(metal, 0, 0.55, 0.1, 'solta'), (metal, 0, 0.35, 0.3, 'terca')]], 1.5, 0.7),
Peca('industria2', 78, 4, {'A': 'Cmaj7|Am7|Dm7|G7|Cmaj7|Am7 E7|Dm7 G7|C6', 'B': 'Fmaj7|Fm6|Em7|A7|Dm7|G7|Dm7 G7|C6'}, {
 'A': 'G4:1 C5:1.5 D5:.5 E5:1|G5:2 E5:1 C5:1|F5:1 A5:1.5 G5:.5 F5:1|D5:1 F5:1 B4:2|C5:1 E5:1.5 G5:.5 B5:1|A5:2 G#5:1 E5:1|F5:1 E5:.5 D5:.5 F5:1 B4:1|C5:4',
 'B': 'C6:1.5 A5:.5 F5:2|Ab5:1.5 F5:.5 D5:2|G5:1.5 E5:.5 B4:2|C#5:1 E5:1 G5:2|F5:1.5 E5:.5 D5:1 A5:1|G5:1 F5:1 D5:1 B4:1|A4:1 D5:1 F5:1 B4:1|C5:4'},
 Cancao(piano), [[(clarinete, 0, 0.6, 0.1, '')], [(cordas, 0, 0.62, 0.0, '')], [(piano, 0, 0.7, 0.2, '')], [(clarinete, 0, 0.5, 0.1, ''), (cordas, 0, 0.45, -0.15, 'terca')]], 2.0, 0.85, 'iABAf'),
Peca('metropole1', 122, 4, {'A': 'Gmaj7|Gmaj7|A7|A7|Am7|D7|Gmaj7|Am7 D7', 'B': 'Cm7|F7|Bbmaj7|Ebmaj7|Am7|D7b9|G6|G6'}, {
 'A': 'D5:1.5 B4:1 D5:1 E5:.5|F#5:1.5 E5:1 D5:1.5|E5:1.5 C#5:1 E5:1 G5:.5|F#5:2.5 E5:1.5|E5:1.5 C5:1 E5:1 G5:.5|F#5:1.5 E5:1 C5:1.5|B4:1.5 D5:1 F#5:1.5|E5:2 D5:2',
 'B': 'G5:1.5 Eb5:1 G5:1.5|F5:1.5 D5:1 C5:1.5|D5:1.5 F5:1 A5:1.5|G5:4|E5:1.5 G5:1 C6:1.5|A5:1.5 F#5:1 Eb5:1.5|D5:1.5 E5:1 B4:1.5|D5:4'},
 Bossa(), [[(flauta, 0, 0.55, 0.15, '')], [(vibrafone, 0, 0.6, 0.2, '')], [(flauta, 0, 0.5, 0.15, ''), (vibrafone, 0, 0.35, 0.3, 'longa')], [(vibrafone, 0, 0.6, 0.2, ''), (vibrafone, 0, 0.35, 0.3, 'terca')], [(flauta, 0, 0.55, 0.1, '')]], 1.5, 0.65, 'iAABAABAf'),
Peca('metropole2', 100, 4, {'A': 'Dm7|G7|Dm7|G7|Fmaj7|Em7|Dm7|Dm7', 'B': 'Bbmaj7|Am7|Gm7|A7|Bbmaj7|C7|Dm7|Dm7'}, {
 'A': 'A5:.5 G5:.5 F5:1 D5:1 -:1|D5:.5 G5:.5 B5:1 G5:2|A5:.5 G5:.5 F5:1 C5:1 D5:1|F5:1.5 D5:.5 B4:2|F5:.5 A5:.5 C6:1 A5:1 F5:1|E5:.5 G5:.5 B5:1 G5:2|F5:.5 E5:.5 D5:1 A4:1 C5:1|D5:3 -:1',
 'B': 'D5:1.5 F5:.5 Bb5:2|A5:1.5 G5:.5 E5:2|D5:1.5 F5:.5 G5:1 Bb5:1|A5:3 -:1|Bb5:1.5 A5:.5 F5:2|G5:1.5 E5:.5 C5:2|F5:1 E5:1 D5:1 C5:1|D5:3 -:1'},
 Avenida(epiano), [[(vibrafone, 0, 0.62, 0.1, '')], [(flauta, 0, 0.55, 0.1, '')], [(metal, 0, 0.45, 0.15, 'solta'), (metal, 0, 0.32, -0.15, 'terca')], [(flauta, 0, 0.45, 0.1, ''), (metal, -12, 0.36, -0.1, '')]], 1.3, 0.6),
Peca('rede1', 92, 4, {'A': 'Fmaj7|Dm7|Bbmaj7|C|Fmaj7|Am7|Gm7|C', 'B': 'Dm7|Bbmaj7|C|Fmaj7|Bbmaj7|C7|Dm7|Bbmaj7'}, {
 'A': 'C5:2 F5:1 G5:1|A5:3 F5:1|F5:2 D5:2|C5:4|C5:2 F5:1 G5:1|C6:2 A5:2|Bb5:2 F5:1 D5:1|G5:4',
 'B': 'A5:2 C6:2|Bb5:1 A5:1 F5:2|E5:2 G5:2|F5:1 A5:1 C5:2|D5:2 F5:2|E5:1 C5:1 G5:2|A5:1 F5:1 D5:2|F5:4'},
 Rede(colchao, anel=True), [[(fio, 0, 0.5, 0.0, '')], [(fio, 0, 0.42, 0.0, ''), (vibrafone, 12, 0.25, 0.3, '')], [(piano, 0, 0.6, 0.1, '')], [(fio, 0, 0.45, 0.0, ''), (cordas, 0, 0.4, 0.0, 'terca')]], 2.6, 1.0),
Peca('rede2', 70, 4, {'A': 'Amaj7|E|F#m7|Dmaj7|C#m7|Dmaj7|Bm7|Amaj7', 'B': 'F#m7|Bm7|E|Amaj7|Dmaj7|C#m7|Bm7|Amaj7'}, {
 'A': 'E5:1 A5:1.5 B5:.5 C#6:1|B5:2 G#5:2|A5:1 F#5:1 C#5:2|D5:1 F#5:1 A5:2|E5:1 G#5:1 B5:2|A5:2 F#5:2|D5:1 F#5:1 D5:1 B4:1|C#5:4',
 'B': 'F#5:1 A5:1 C#6:2|B5:1 A5:1 F#5:2|E5:1 G#5:1 B5:1.5 G#5:.5|A5:3 E5:1|F#5:1 A5:1 D6:2|C#6:1 B5:1 G#5:2|F#5:1 E5:1 D5:1 B4:1|A5:4'},
 Rede(piano, anel=False), [[(piano, 0, 0.72, 0.1, '')], [(fio, 0, 0.42, 0.0, ''), (piano, 12, 0.25, 0.25, 'longa')], [(cordas, 0, 0.55, 0.0, ''), (piano, 0, 0.4, 0.1, '')]], 3.0, 1.1, 'iABAf'),
] + [Peca(n, b, 4, {'A': 'Cm|Cm|Ab|G|Cm|Fm|Cm G|Cm', 'B': 'Cm|Bb|Ab|G|Cm|Fm|G7|Cm'}, {
 'A': 'C5:3 Eb5:1|C5:2 G4:2|Ab4:3 C5:1|B4:4|C5:2 Eb5:2|F5:2 C5:2|Eb5:1 C5:1 D5:1 B4:1|C5:4',
 'B': 'G5:3 Eb5:1|F5:2 D5:2|Eb5:2 C5:2|D5:2 B4:2|C5:1 Eb5:1 G5:2|Ab5:2 F5:2|G5:1 F5:1 D5:1 B4:1|C5:4'}, Alerta(u, novo=v), s, 2.4, 1.0, 'iABAf') for n, b, u, v, s in (
 ('alerta_antigo', 88, cordas, False, [[(cordas, -12, 0.7, 0.1, '')], [(metal, 0, 0.42, 0.2, ''), (cordas, -12, 0.55, 0.0, '')], [(cordas, 0, 0.6, 0.0, ''), (metal, -12, 0.45, 0.2, '')]]),
 ('alerta_novo', 92, colchao, True, [[(fio, -12, 0.6, 0.0, '')], [(cordas, 0, 0.6, 0.0, '')], [(cordas, 0, 0.5, 0.0, ''), (fio, -12, 0.5, 0.1, '')]]))]
def _f(a): p = next(q for q in P if q.nome == a[1]); x = p.faz(); grava(x, os.path.join(a[0], p.nome + '.ogg'), 4); return p.nome, x.shape[1] / SR, 10 * np.log10(p.peso['solo'] / p.peso['ac'])
if __name__ == '__main__':
    os.makedirs(sys.argv[1], exist_ok=True); N = sys.argv[2:] or [p.nome for p in P]
    with Pool(2) as k:
        for n, d, r in k.imap_unordered(_f, [(sys.argv[1], n) for n in N], chunksize=1): print(n, '%.0f s, melodia %+.1f dB sobre o acompanhamento' % (d, r), flush=True)

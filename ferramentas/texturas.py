"""Gera as texturas do Marco Zero. Tudo é calculado aqui: nenhuma imagem de terceiros.
Uso: python3 ferramentas/texturas.py [nome ...]
Cada material sai em três arquivos: _cor, _normal e _orm (R = sombra dos vãos, G = aspereza, B = altura)."""
import sys, os, zlib
import numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates
from PIL import Image, ImageDraw, ImageFilter

SAIDA = os.path.join(os.path.dirname(__file__), '..', 'texturas')
N = 1024
rg = np.random.default_rng(1)

def grade(n):
    v = (np.arange(n) + .5) / n
    return np.meshgrid(v, v)            # u para a direita, v para baixo

def ruido(n, beta=2., lo=1, hi=1e9, ax=1., ay=1.):
    """Ruído que se repete sem emenda; ax e ay esticam."""
    f = np.fft.fft2(rg.standard_normal((n, n)))
    fx, fy = np.meshgrid(np.fft.fftfreq(n, 1 / n) * ax, np.fft.fftfreq(n, 1 / n) * ay)
    k = np.hypot(fx, fy); m = np.where((k >= lo) & (k <= hi), np.maximum(k, 1e-6) ** (-beta / 2), 0)
    r = np.fft.ifft2(f * m).real
    return (r - r.mean()) / (r.std() + 1e-9)

def n01(a, s=2.2): return np.clip(a / (2 * s) + .5, 0, 1)
def lisa(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a + (b - a) * (t[..., None] if np.ndim(a) == 1 or np.ndim(t) == 2 and np.ndim(a) == 3 else t)
def cor(h): h = h.lstrip('#'); return np.array([int(h[i:i + 2], 16) / 255 for i in (0, 2, 4)])
def borra(a, s): return gaussian_filter(a, s, mode='wrap')

def voronoi(n, pts, dist=None, ani=(1, 1)):
    """Devolve id da célula, distância ao centro e distância à borda. pts em [0,1)."""
    u, v = grade(n)
    if dist is not None: u = (u + dist[0]) % 1; v = (v + dist[1]) % 1
    a = np.array(ani, float)
    t = cKDTree((pts % 1) * a, boxsize=a)
    d, i = t.query(np.stack([u, v], -1).reshape(-1, 2) % 1 * a, k=2)
    return i[:, 0].reshape(n, n), d[:, 0].reshape(n, n), ((d[:, 1] - d[:, 0]) * .5).reshape(n, n)

def jitter(nx, ny, j, desloca=0.):
    x, y = np.meshgrid(np.arange(nx), np.arange(ny))
    x = x + (y % 2) * desloca
    return np.stack([(x.ravel() + .5 + rg.uniform(-j, j, nx * ny)) / nx, (y.ravel() + .5 + rg.uniform(-j, j, nx * ny)) / ny], -1) % 1

def salva(nome, c, h, rough, metros, prof, ao=1.):
    """h em 0..1; prof é a altura real, em metros, de h = 1; metros é a largura coberta."""
    n = h.shape[0]; px = metros / n
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * prof / (2 * px); dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * prof / (2 * px)
    nn = np.stack([-dx, dy, np.ones_like(h)], -1); nn /= np.linalg.norm(nn, axis=-1, keepdims=True)
    oc = np.ones_like(h)
    for s in (n / 256, n / 64): oc -= np.clip(borra(h, s) - h, 0, 1) * 1.3 * ao
    rough = np.broadcast_to(rough, h.shape)
    im = lambda a: Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))
    im(c).save(f'{SAIDA}/{nome}_cor.jpg', quality=92, subsampling=0)
    im(nn * .5 + .5).save(f'{SAIDA}/{nome}_normal.jpg', quality=95, subsampling=0)
    o = im(np.stack([np.clip(oc, .15, 1), rough, h], -1))
    o.resize((n // 2, n // 2), Image.LANCZOS).save(f'{SAIDA}/{nome}_orm.jpg', quality=92, subsampling=0)

def rachas(n, qtd, larg, warp=.02):
    w = [ruido(n, 2.6, 2) * warp, ruido(n, 2.6, 2) * warp]
    _, _, b = voronoi(n, rg.random((qtd, 2)), w)
    return (1 - lisa(0, larg, b)) * lisa(.35, .9, ruido(n, 2.4, 1, 12))

# ---------------------------------------------------------------- materiais


def calcada():
    n = 2048; k = 60; p = jitter(k, k, .2); w = [ruido(n, 2., 20) * .0006, ruido(n, 2., 20) * .0006]
    i, d, b = voronoi(n, p, w); q = len(p); m = lisa(.0006, .0022, b); dome = lisa(0, .006, b); f = ruido(n, 1., 80)
    onda = np.abs(((p[:, 1] * 2 + .16 * np.sin(p[:, 0] * 2 * np.pi * 1)) % 1) - .5) < .25
    pr = np.where(onda[:, None], cor('#38383a'), cor('#cfc8ba')) * rg.normal(1, .08, q)[:, None]
    c1 = pr[i] * (1 + f * .05)[..., None]; c0 = cor('#7d7362') * (1 + ruido(n, 1., 60) * .1)[..., None]
    c = c0 * (1 - m[..., None]) + c1 * m[..., None]; c = mix(c, c * .78, n01(ruido(n, 2.6, 1, 20)))
    h = np.clip(m * (.5 + dome * .2 + rg.uniform(-.09, .09, q)[i]) + (1 - m) * .25, 0, 1)
    salva('calcada', c, h, .85 - dome * .3, 3, .010)


def bloco():     # bloco cerâmico sem reboco, com massa escorrida
    n = N; u, v = grade(n); nx, ny = 5, 10; y = v * ny; lin = np.floor(y).astype(int); x = u * nx + (lin % 2) * .5; col = np.floor(x).astype(int) % nx; idd = lin * nx + col; q = nx * ny
    ex = np.minimum(x % 1, 1 - x % 1) * .4; ey = np.minimum(y % 1, 1 - y % 1) * .2; b = np.minimum(ex, ey) + ruido(n, 1.8, 14) * .0028; m = lisa(.006, .011, b)
    sul = lisa(.25, .45, np.abs(((y % 1) * 6 % 1) - .5)); f = ruido(n, 1., 50); g = ruido(n, 2.2, 3)
    c1 = mix(cor('#b5663f'), cor('#cf8a5e'), rg.random(q)[idd]) * (rg.normal(1, .05, q)[idd] * (1 + f * .05 + g * .05) * (1 - sul * .16))[..., None]
    c0 = cor('#a39d92') * (1 + ruido(n, .9, 40) * .1)[..., None]; bor = lisa(1.0, 1.5, ruido(n, 1.7, 5, 200)) * .8; m2 = m * (1 - bor)
    c = c0 * (1 - m2[..., None]) + c1 * m2[..., None]; h = np.clip(m2 * (.55 - sul * .12) + (1 - m2) * (.55 + ruido(n, 1.2, 30) * .1) * (.6 + bor * .5), 0, 1)
    salva('bloco', c, h, .92, 2, .02)

def azulejo():
    n = 2048; u, v = grade(n); k = 8; x = (u * k) % 1 - .5; y = (v * k) % 1 - .5; e = .5 - np.maximum(abs(x), abs(y))
    q = k * k; idd = (np.floor(u * k) + k * np.floor(v * k)).astype(int); r = np.hypot(x, y); a = np.arctan2(y, x)
    pet = r < .30 * np.abs(np.cos(2 * a)) ** .6 + .04; mio = r < .06; ax, ay = .5 - abs(x), .5 - abs(y); rc = np.hypot(ax, ay)
    canto = (rc < .24) & (rc > .17) | (rc < .09); fil = (r < .30 * np.abs(np.cos(2 * a)) ** .6 + .065) & ~pet
    az = borra((pet & ~mio | canto).astype(float), 1.2) * .9 + borra(fil.astype(float), 1) * .0
    ag = ruido(n, 1.6, 20); c = cor('#ebe8dc') * (rg.normal(1, .02, q)[idd])[..., None]
    c = mix(c, c * 0 + cor('#27508f'), np.clip(az * (.82 + ag * .1), 0, 1)); j = 1 - lisa(.006, .014, e); c = mix(c, c * 0 + cor('#8d8677'), j)
    qb = rg.random(q)[idd] < .05; c = np.where((qb & (ag > .4))[..., None], cor('#c9bfa9'), c)
    h = np.clip(.75 + rg.uniform(-.06, .06, q)[idd] + (x * rg.normal(0, .1, q)[idd]) + (y * rg.normal(0, .1, q)[idd]) - j * .5, 0, 1)
    salva('azulejo', c, h, .16 + j * .7, 1.2, .006)


# ---------------------------------------------------------------- folhas, com transparência
def folha(L, W, c0, c1, ponta=1.):
    """Desenha uma folha com nervuras, apontando para cima; devolve imagem e relevo."""
    y, x = np.mgrid[0:L, 0:W]; t = 1 - (y + .5) / L; s = (x + .5) / W * 2 - 1
    larg = np.sin(np.pi * t ** (.75)) ** (.85 * ponta); a = lisa(0, .12, larg - np.abs(s)) * (larg > .02)
    ne = np.exp(-(s / .05) ** 2); lat = np.abs(((t * 9 - np.abs(s) * 2.2) % 1) - .5); la = lisa(.38, .5, lat) * .5
    luz = .82 + .18 * np.sign(s) * np.minimum(1, np.abs(s) * 6) * .5 + .18 * (1 - np.abs(s))
    c = mix(np.array(c0), np.array(c1), np.clip(t * .6 + .2 + rg.normal(0, .15), 0, 1) * np.ones_like(s)) * luz[..., None]
    c = mix(c, c * 0 + np.array(c1) * 1.35, np.clip(ne * .7 + la * .35, 0, 1))
    return Image.fromarray((np.clip(np.dstack([c, a]), 0, 1) * 255).astype(np.uint8), 'RGBA')

def galho(T, lados, qtd, L, W, c0, c1, ponta, flor=None):
    """Um ramo: haste, galhinhos dos lados e folhas miúdas em cada um. Desenhado em dobro e reduzido."""
    G = T * 2; im = Image.new('RGBA', (G, G), (0, 0, 0, 0)); dr = ImageDraw.Draw(im); hastes = [((G / 2, G * .99), (G / 2 + rg.normal(0, .02) * G, G * .16))]
    for k in range(lados):
        t = (k + .6) / lados; x = G / 2; y = G * (.93 - .66 * t); a = (1 if k % 2 else -1) * np.radians(66 - 26 * t + rg.normal(0, 6)); c = G * (.40 - .22 * t) * rg.uniform(.85, 1.08); hastes.append(((x, y), (x + np.sin(a) * c, y - np.cos(a) * c)))
    for a, b in hastes: dr.line([a, b], fill=(92, 74, 50, 255), width=max(3, G // 220))
    it = []
    for h, (a, b) in enumerate(hastes):
        ang = np.degrees(np.arctan2(b[0] - a[0], a[1] - b[1])); q = qtd if h else qtd + 3
        for k in range(q): t = .18 + .82 * k / (q - 1); it.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, ang + ((1 if k % 2 else -1) * (58 - 46 * t ** 2) if k < q - 1 else 0) + rg.normal(0, 10), rg.uniform(.75, 1.08)))
    for k in rg.permutation(len(it)):
        x, y, an, e = it[k]; l = int(L * 2 * e); w = int(W * 2 * e)
        if flor and rg.random() < flor[1]:
            z = int(w * 1.25); f = Image.new('RGBA', (z * 2, z * 2), (0, 0, 0, 0)); d = ImageDraw.Draw(f); cc = np.array(flor[0]) * rg.uniform(.82, 1.06)
            for p in range(5):
                a = p * 1.2566 + rg.random() * .5; px, py = z + np.cos(a) * z * .5, z + np.sin(a) * z * .5; g = cc * rg.uniform(.84, 1.05); d.ellipse([px - z * .42, py - z * .42, px + z * .42, py + z * .42], fill=tuple(int(np.clip(q, 0, 1) * 255) for q in g) + (255,))
            d.ellipse([z * .82, z * .82, z * 1.18, z * 1.18], fill=(205, 140, 24, 255)); X = int(x + np.sin(np.radians(an)) * l * .4 - z); Y = int(y - np.cos(np.radians(an)) * l * .4 - z); im.alpha_composite(f, (max(0, min(G - 2 * z, X)), max(0, min(G - 2 * z, Y)))); continue
        so = rg.uniform(.7, 1.12); f = folha(l, w, np.array(c0) * so, np.array(c1) * so, ponta); tela = Image.new('RGBA', (2 * l, 2 * l), (0, 0, 0, 0)); tela.paste(f, (l - w // 2, 0)); tela = tela.rotate(-an, Image.BICUBIC)
        px, py = int(x - l), int(y - l); a0, b0 = max(0, -px), max(0, -py); a1, b1 = min(2 * l, G - px), min(2 * l, G - py)
        if a1 > a0 and b1 > b0: im.alpha_composite(tela.crop((a0, b0, a1, b1)), (max(0, px), max(0, py)))
    return im.resize((T, T), Image.LANCZOS)

def folhas():
    T = 1024
    tipos = {'folha_mangueira': (7, 9, 210, 46, cor('#27421d'), cor('#567831'), 1.1, None), 'folha_miuda': (9, 10, 112, 46, cor('#33501f'), cor('#6f8c3a'), .8, None),
             'folha_ipe': (9, 9, 90, 46, cor('#55632a'), cor('#8a9440'), .8, (cor('#f6cf2a'), .93))}
    for nome, (n, q, L, W, a, b, p, fl) in tipos.items():
        im = galho(T, n, q, L, W, a, b, p, fl); ar = np.asarray(im).astype(float); al = ar[..., 3:] / 255
        # a cor escorre para fora da folha, para não aparecer contorno escuro de longe
        c = ar[..., :3]; s = c * al; w = al.copy()
        for g in (2, 8, 32, 128): s = np.where(w > .02, s, gaussian_filter(c * al, (g, g, 0))); w = np.where(w > .02, w, gaussian_filter(al, (g, g, 0)))
        out = np.dstack([np.clip(s / np.maximum(w, 1e-5), 0, 255), ar[..., 3]]).astype(np.uint8); Image.fromarray(out, 'RGBA').save(f'{SAIDA}/{nome}.png')

def ondas():     # relevo da água, sem emenda
    n = 512; h = n01(ruido(n, 3.0, 2, 60) * .8 + ruido(n, 2.6, 10, 120) * .35); px = 4 / n
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .16 / (2 * px); dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .16 / (2 * px)
    nn = np.stack([-dx, dy, np.ones_like(h)], -1); nn /= np.linalg.norm(nn, axis=-1, keepdims=True)
    Image.fromarray(((nn * .5 + .5) * 255).astype(np.uint8)).save(f'{SAIDA}/ondas_normal.png')
    w = [ruido(n, 2.6, 2, 12) * .02, ruido(n, 2.6, 2, 12) * .02]; _, _, b1 = voronoi(n, rg.random((70, 2)), w); _, _, b2 = voronoi(n, rg.random((90, 2)), w[::-1])
    ca = np.clip((1 - lisa(0, .022, b1)) ** 2 + .7 * (1 - lisa(0, .02, b2)) ** 2, 0, 1); es = np.clip(n01(ruido(n, 1.6, 6)) , 0, 1)
    Image.fromarray((np.dstack([ca, es, n01(ruido(n, 2.4, 1, 40)), n01(ruido(n, 2., 2))]) * 255).astype(np.uint8), 'RGBA').save(f'{SAIDA}/ruidos.png')

TUDO = [calcada, azulejo, bloco, folhas, ondas]
if __name__ == '__main__':
    os.makedirs(SAIDA, exist_ok=True)
    for f in TUDO:
        if len(sys.argv) < 2 or f.__name__ in sys.argv[1:]:
            rg = np.random.default_rng(zlib.crc32(f.__name__.encode())); f(); print(f.__name__, flush=True)

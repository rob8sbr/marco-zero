# Emblemas das velas, desenhados aqui (nenhuma imagem de terceiros). Uso: python3 ferramentas/brasoes/faz.py
from PIL import Image, ImageDraw, ImageFont
import math
S = 1024; F = '/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf'
def novo(): im = Image.new('RGBA', (S, S), (0, 0, 0, 0)); return im, ImageDraw.Draw(im)
def salva(im, n): # tinta gasta de leve e borda sem halo
    im = im.resize((512, 512), Image.LANCZOS); im.save(f'texturas/brasao_{n}.png')
def rot(p, a): return [(512 + (x - 512) * math.cos(a) - (y - 512) * math.sin(a), 512 + (x - 512) * math.sin(a) + (y - 512) * math.cos(a)) for x, y in p]
def escudo(d, cor, borda='#2a2018', x0=212, x1=812, y0=120, y1=904, e=22):
    def f(m):
        a, b, c, g = x0 + m, x1 - m, y0 + m, y1 - m; cx = (a + b) / 2; P = [(a, c), (b, c)]
        for k in range(21): t = k / 20; P.append((b - (b - cx) * (1 - math.cos(t * math.pi / 2)), c + (g - c) * (.5 + .5 * math.sin(t * math.pi / 2))))
        for k in range(20, -1, -1): t = k / 20; P.append((a + (cx - a) * (1 - math.cos(t * math.pi / 2)), c + (g - c) * (.5 + .5 * math.sin(t * math.pi / 2))))
        return P
    d.polygon(f(0), fill=borda); d.polygon(f(e), fill=cor); return f(e)
def mascara(P): m = Image.new('L', (S, S), 0); ImageDraw.Draw(m).polygon(P, fill=255); return m
# reino: cruz de oito pontas (cruz de malta), vermelha com filete claro
im, d = novo()
for esc, cor in ((1, '#a81c18'), (.80, '#f2e8d4'), (.66, '#a81c18')):
    for k in range(4):
        R = 470; b = 235; P = [(512, 512 - 18), (512 - b, 512 - R), (512, 512 - R + 118), (512 + b, 512 - R)]
        if esc < 1: cy = 512 - 300; P = [(512 + (x - 512) * esc, cy + (y - cy) * esc) for x, y in P]
        d.polygon(rot(P, k * math.pi / 2), fill=cor)
salva(im, 'reino')
# corsários: caveira com ossos cruzados
im, d = novo(); T = '#17140f'; V = '#efe6d0'
for a in (.62, -.62):
    d.line(rot([(90, 690), (934, 690)], 0) if False else [(512 - 400 * math.cos(a), 700 - 400 * math.sin(a)), (512 + 400 * math.cos(a), 700 + 400 * math.sin(a))], fill=T, width=74)
    for s in (-1, 1):
        for o in (-.13, .13): x = 512 + s * 418 * math.cos(a + o); y = 700 + s * 418 * math.sin(a + o); d.ellipse((x - 58, y - 58, x + 58, y + 58), fill=T)
d.ellipse((232, 70, 792, 600), fill=T); d.rounded_rectangle((352, 480, 672, 730), 60, fill=T)
for x in (398, 626): d.ellipse((x - 82, 300, x + 82, 452), fill=V)
d.polygon([(512, 440), (468, 532), (556, 532)], fill=V)
for x in (412, 462, 512, 562, 612): d.line([(x, 600), (x, 716)], fill=V, width=15)
im = im.transform((S, S), Image.AFFINE, (1.06, 0, -30, 0, 1.06, -4)); salva(im, 'corsario')
# mercadores do norte: escudo laranja, branco e azul com o monograma das companhias de comércio
im, d = novo(); P = escudo(d, '#f3ecd9'); m = mascara(P); f = Image.new('RGBA', (S, S)); e = ImageDraw.Draw(f); e.rectangle((0, 0, S, 330), fill='#d9691f'); e.rectangle((0, 330, S, 640), fill='#f3ecd9'); e.rectangle((0, 640, S, S), fill='#23478f'); im.paste(f, (0, 0), m)
d.line([(330, 300), (512, 720), (694, 300)], fill='#17140f', width=62, joint='curve'); d.arc((232, 360, 482, 620), 0, 360, fill='#17140f', width=42); d.arc((548, 360, 798, 620), 50, 310, fill='#17140f', width=42); salva(im, 'norte')
# vizinhos do sul: cruz de Borgonha, dois troncos vermelhos com nós
im, d = novo()
for a in (math.pi / 4, -math.pi / 4):
    ux, uy = math.cos(a), math.sin(a); vx, vy = -uy, ux; d.line([(512 - 560 * ux, 512 - 560 * uy), (512 + 560 * ux, 512 + 560 * uy)], fill='#a81c18', width=84)
    for k in range(-3, 4):
        if not k: continue
        for s in (-1, 1): x, y = 512 + ux * (k * 150 + s * 26), 512 + uy * (k * 150 + s * 26); q = 1 if k > 0 else -1; d.polygon([(x - ux * 34 * q, y - uy * 34 * q), (x + ux * 34 * q, y + uy * 34 * q), (x + ux * 58 * q + vx * s * 112, y + uy * 58 * q + vy * s * 112), (x + ux * 8 * q + vx * s * 112, y + uy * 8 * q + vy * s * 112)], fill='#a81c18')
salva(im, 'sul')
# reino das ilhas: escudo branco com cruz vermelha e coroa
im, d = novo(); P = escudo(d, '#f3ecd9', y0=250, y1=970); m = mascara(P); f = Image.new('RGBA', (S, S)); e = ImageDraw.Draw(f); e.rectangle((0, 0, S, S), fill='#f3ecd9'); e.rectangle((446, 0, 578, S), fill='#b01f1c'); e.rectangle((0, 470, S, 600), fill='#b01f1c'); im.paste(f, (0, 0), m)
d.polygon([(290, 225), (250, 70), (380, 150), (512, 40), (644, 150), (774, 70), (734, 225)], fill='#c99a2e', outline='#2a2018', width=8)
for x, y in ((250, 62), (512, 34), (774, 62)): d.ellipse((x - 26, y - 26, x + 26, y + 26), fill='#c99a2e', outline='#2a2018', width=6)
salva(im, 'ilhas')
# república das planícies: escudo com chefe azul estrelado e listras
im, d = novo(); P = escudo(d, '#f3ecd9'); m = mascara(P); f = Image.new('RGBA', (S, S)); e = ImageDraw.Draw(f); e.rectangle((0, 0, S, S), fill='#f3ecd9')
for k in range(0, 13, 2): e.rectangle((212 + k * 46.2, 0, 212 + (k + 1) * 46.2, S), fill='#b01f1c')
e.rectangle((0, 0, S, 400), fill='#24407c')
def estrela(e, x, y, r):
    e.polygon([(x + (r if k % 2 == 0 else r * .4) * math.sin(k * math.pi / 5), y - (r if k % 2 == 0 else r * .4) * math.cos(k * math.pi / 5)) for k in range(10)], fill='#f3ecd9')
for j in range(2):
    for i in range(4 - j): estrela(e, 302 + i * 140 + j * 70, 212 + j * 112, 48)
im.paste(f, (0, 0), m); salva(im, 'planicie')
# portos do oriente: crisântemo de dezesseis pétalas
im, d = novo()
for k in range(16):
    a = k * math.pi / 8; q = []
    for t in range(25): u = t / 24 * math.pi; q.append((512 + (330 + 120 * math.sin(u)) * math.cos(a) - 82 * math.cos(u) * math.sin(a), 512 + (330 + 120 * math.sin(u)) * math.sin(a) + 82 * math.cos(u) * math.cos(a)))
    q.append((512, 512)); d.polygon(q, fill='#c9921f', outline='#6a3f12', width=9)
d.ellipse((430, 430, 594, 594), fill='#c9921f', outline='#6a3f12', width=10); salva(im, 'oriente')

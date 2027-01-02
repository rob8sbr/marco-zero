"""Desenhos pequenos dos cartões da bandeja: recorta o fundo liso das fotos de interface/obras e guarda em interface/pequenas.
Uso: python3 ferramentas/pequenas.py (rode depois de refazer as fotos com a cena miniaturas)"""
import os, glob
from PIL import Image, ImageDraw
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'interface'); os.makedirs(R + '/pequenas', exist_ok=True); K = (255, 0, 255)
for f in sorted(glob.glob(R + '/obras/*.webp')):
    im = Image.open(f).convert('RGB'); w, h = im.size; t = im.copy()
    for q in [(0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)]:
        if t.getpixel(q) != K: ImageDraw.floodfill(t, q, K, thresh=26)
    a = Image.new('L', (w, h), 255); a.putdata([0 if p == K else 255 for p in t.getdata()])
    if a.getpixel((w // 2, 3)) and a.getpixel((3, h // 2)): print('fundo não recortado:', os.path.basename(f))
    o = im.convert('RGBA'); o.putalpha(a); o = o.crop(a.getbbox() or (0, 0, w, h)); e = min(120 / o.width, 84 / o.height); o = o.resize((max(1, round(o.width * e)), max(1, round(o.height * e))), Image.LANCZOS)
    c = Image.new('RGBA', (120, 84), (0, 0, 0, 0)); c.paste(o, ((120 - o.width) // 2, (84 - o.height) // 2)); c.save(R + '/pequenas/' + os.path.basename(f), quality=86, method=6)

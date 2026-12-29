"""Baixa as fotos de material da ambientCG (licença CC0, uso livre) e prepara os três arquivos de cada uma.
Uso: python3 ferramentas/fotos.py [nome ...]"""
import os, sys, io, subprocess, zipfile
import numpy as np
from PIL import Image
SAIDA = os.path.join(os.path.dirname(__file__), '..', 'texturas'); CACHE = os.environ.get('FOTOS', '/tmp/fotos-marco-zero')
FOTOS = dict(
    reboco='Plaster001', reboco_rustico='Plaster003', descascado='PaintedPlaster016', tijolo_velho='Bricks097', pedra='Bricks102', telha='RoofingTiles014A', paralelo='PavingStones070', cais='PavingStones142', tabua='Planks037A',
    concreto='Concrete034', tijolo='Bricks101', revestimento='PavingStones128', madeira='Wood051', asfalto='Asphalt031', grama='Grass004', areia='Ground080', casca='Bark012', terra='Ground103', rocha='Rock030', casca_clara='Bark007',
    palha='ThatchedRoof001A', taipa='Ground087', zinco='CorrugatedSteel005', ferrugem='Rust009', pastilha='Tiles133A', tabua_pintada='WoodSiding009', cantaria='Tiles139', travertino='Travertine009', marmore='Marble012', granito='Granite002A',
    ardosia='RoofingTiles003', granilite='Terrazzo005', metal='Metal063', pedra_cinza='Bricks075A', musgo='Moss002', porcelanato='Tiles107', barro='Ground054')
def faz(nome, a):
    os.makedirs(CACHE, exist_ok=True); z = f'{CACHE}/{a}.zip'
    if not os.path.exists(z): subprocess.run(['curl', '-sLf', '-o', z, f'https://ambientcg.com/get?file={a}_1K-JPG.zip'], check=True)
    f = zipfile.ZipFile(z); ab = lambda m: next((Image.open(io.BytesIO(f.read(n))) for n in f.namelist() if f'_{m}.' in n), None)
    c = ab('Color').convert('RGB'); c.save(f'{SAIDA}/{nome}_cor.jpg', quality=90); ab('NormalGL').convert('RGB').save(f'{SAIDA}/{nome}_normal.jpg', quality=92, subsampling=0)
    ca = [ab('AmbientOcclusion'), ab('Roughness'), ab('Displacement')]; t = (c.width // 2, c.height // 2)
    def g(i, v):
        if i is None: return np.full(t[::-1], v, np.uint8)
        a = np.asarray(i).astype(float); a = a[..., 0] if a.ndim > 2 else a; a = a / 257 if a.max() > 255 else a
        return np.asarray(Image.fromarray(a.astype(np.uint8)).resize(t, Image.LANCZOS))
    Image.fromarray(np.dstack([g(i, v) for i, v in zip(ca, (255, 200, 128))])).save(f'{SAIDA}/{nome}_orm.jpg', quality=88, subsampling=0)
if __name__ == '__main__':
    for n, a in FOTOS.items():
        if len(sys.argv) < 2 or n in sys.argv[1:]: faz(n, a); print(n, flush=True)

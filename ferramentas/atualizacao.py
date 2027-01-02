#!/usr/bin/env python3
"""Atualização pequena (.mzu): só os arquivos que mudaram desde a instalação completa.
  atualizacao.py base <MarcoZero.exe> <Marco Zero.pck do Mac> <versão> <base.json>     anota o que a instalação completa contém
  atualizacao.py faz  <MarcoZero.exe> <Marco Zero.pck do Mac> <regras.js> <versão> <base.json> <saida.mzu>
O .mzu é um zip com info.json, windows.pck, macos.pck e regras.js. Quem abre é jogo/atualiza.gd."""
import hashlib, json, struct, sys, zipfile
def le(c): # arquivos de um pacote do Godot (formato 4), solto ou no fim do programa
    f = open(c, 'rb'); ini = 0
    if f.read(4) != b'GDPC': f.seek(-12, 2); fim = f.tell(); tam, = struct.unpack('<Q', f.read(8)); assert f.read(4) == b'GDPC', c; ini = fim - tam
    f.seek(ini + 4); v, a, b, p, fl, base, d = struct.unpack('<IIIIIQQ', f.read(36)); assert v == 4 and fl == 2, 'formato do pacote mudou'; f.seek(ini + d); q, = struct.unpack('<I', f.read(4)); L = {}
    for _ in range(q):
        k, = struct.unpack('<I', f.read(4)); n = f.read(k).rstrip(b'\0').decode(); o, t = struct.unpack('<QQ', f.read(16)); m = f.read(16).hex(); g, = struct.unpack('<I', f.read(4)); L[n] = (ini + base + o, t, m, g)
    return f, L, (a, b, p)
def pacote(c, tem): # monta um pacote só com o que é novo ou mudou
    f, L, ver = le(c); nov = {n: x for n, x in L.items() if tem.get(n) != x[2]}; corpo = bytearray(); ent = bytearray()
    for n, (o, t, m, g) in nov.items():
        f.seek(o); b = f.read(t); assert hashlib.md5(b).hexdigest() == m, n; corpo += bytes(-len(corpo) % 16); nb = n.encode(); nb += bytes(-len(nb) % 4); ent += struct.pack('<I', len(nb)) + nb + struct.pack('<QQ', len(corpo), t) + bytes.fromhex(m) + struct.pack('<I', g); corpo += b
    corpo += bytes(-len(corpo) % 16); return b'GDPC' + struct.pack('<IIIIIQQ', 4, *ver, 2, 112, 112 + len(corpo)) + bytes(72) + bytes(corpo) + struct.pack('<I', len(nov)) + bytes(ent), nov
if sys.argv[1] == 'base':
    _, w, m, v, sai = sys.argv[1:]; json.dump({'versao': v, 'windows': {n: x[2] for n, x in le(w)[1].items()}, 'macos': {n: x[2] for n, x in le(m)[1].items()}}, open(sai, 'w'), indent=0); print('base', v, 'anotada')
else:
    _, w, m, r, v, bj, sai = sys.argv[1:]; B = json.load(open(bj)); P = {'windows': pacote(w, B['windows']), 'macos': pacote(m, B['macos'])}; R = open(r, 'rb').read(); so = lambda b: hashlib.sha256(b).hexdigest()
    with zipfile.ZipFile(sai, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        z.writestr('info.json', json.dumps({'versao': v, 'base': B['versao'], 'soma': {**{k: so(p[0]) for k, p in P.items()}, 'regras': so(R)}}))
        for k, p in P.items(): z.writestr(k + '.pck', p[0])
        z.writestr('regras.js', R)
    import os; print('%s: %.1f MB, %d arquivos mudaram' % (sai, os.path.getsize(sai) / 1e6, len(P['macos'][1])))

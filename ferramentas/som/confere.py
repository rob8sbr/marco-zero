"""Confere o que dá para medir sem ouvir. Uso: python3 confere.py <pasta>"""
import sys, glob, os, subprocess, re, numpy as np
from musicas import P, acorde, midi, SR
print('-- melodia fora do acorde em tempo forte (tempo, nota, acorde)')
for p in P:
    r = []; tot = 0
    for k in 'AB':
        for i, c in enumerate(p.mel[k]):
            for u, n, d in c:
                if n == '-' or u % 1 or d < 1: continue
                a = p.ac[k][i]; a = a[min(len(a) - 1, int(u / p.b * len(a)))]; ra, q = acorde(a); iv = (midi(n) - ra) % 12; tot += 1
                if iv not in [x % 12 for x in q] + ([0] if '9' in a else []): r.append((('%s%d.%d' % (k, i + 1, u + 1)), n, a, 'CHOQUE' if any(((iv - x) % 12) in (1,) for x in q) else ''))
    print(p.nome, '%d de %d' % (len(r), tot), [x for x in r if x[3] or x[0].endswith('.1')])
print('-- medidas')
for f in sorted(glob.glob(sys.argv[1] + '/*.ogg')):
    e = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', 'ebur128=peak=true', '-f', 'null', '-'], capture_output=True, text=True).stderr[-900:]; L = re.search(r'I:\s+(-?[\d.]+)', e)[1]; R = re.search(r'LRA:\s+(-?[\d.]+)', e)[1]; K = re.search(r'Peak:\s+(-?[\d.]+|-inf)', e)[1]
    x = np.frombuffer(subprocess.run(['ffmpeg', '-loglevel', 'error', '-i', f, '-f', 's16le', '-ac', '1', '-ar', str(SR), '-'], capture_output=True).stdout, '<i2') / 32768; q = len(x) // 4096; S = np.mean(np.abs(np.fft.rfft(x[:q * 4096].reshape(-1, 4096) * np.hanning(4096))) ** 2, 0); F = np.fft.rfftfreq(4096, 1 / SR); B = [S[(F >= a) & (F < b)].sum() for a, b in ((30, 120), (120, 500), (500, 2000), (2000, 6000), (6000, 16000))]; B = 10 * np.log10(np.array(B) / sum(B) + 1e-9); d = np.abs(np.diff(x)).max()
    print('%-16s %4ds LUFS %s faixa %s pico %s  bandas %s salto %.2f' % (os.path.basename(f), len(x) / SR, L, R, K, ' '.join('%4.0f' % b for b in B), d))

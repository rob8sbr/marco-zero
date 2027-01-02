#!/usr/bin/env python3
"""Faz o .dmg do Mac sem precisar de um Mac: python3 dmg.py <Marco Zero.app> <saida.dmg>
Monta um disco com o aplicativo e um atalho para Aplicativos (xorriso) e o guarda no formato UDZO, comprimido com zlib."""
import base64, os, struct, subprocess, sys, tempfile, zlib
app, sai = os.path.abspath(sys.argv[1]), os.path.abspath(sys.argv[2])
with tempfile.TemporaryDirectory() as t:
    d = t + '/d'; os.mkdir(d); subprocess.run(['cp', '-a', app, d], check=True); os.symlink('/Applications', d + '/Applications'); iso = t + '/x.iso'
    subprocess.run(['xorrisofs', '-quiet', '-D', '-l', '-V', 'Marco Zero', '-no-pad', '-r', '-dir-mode', '0755', '-o', iso, d], check=True)
    tam = os.path.getsize(iso); assert tam % 512 == 0; SET = 512; n = tam // 512; partes = []; pos = 0; crc = 0; cdado = 0
    with open(iso, 'rb') as f, open(sai, 'wb') as o:
        for s in range(0, n, SET):
            b = f.read(SET * 512); q = len(b) // 512; crc = zlib.crc32(b, crc)
            if not any(b): partes.append((2, s, q, pos, 0)); continue
            z = zlib.compress(b, 9); tipo = 0x80000005
            if len(z) >= len(b): z, tipo = b, 1
            o.write(z); cdado = zlib.crc32(z, cdado); partes.append((tipo, s, q, pos, len(z))); pos += len(z)
        partes.append((0xffffffff, n, 0, pos, 0)); soma = lambda c: struct.pack('>II', 2, 32) + struct.pack('>I', c) + bytes(124)
        mish = b'mish' + struct.pack('>IQQQII', 1, 0, n, 0, SET + 8, 0) + bytes(24) + soma(crc) + struct.pack('>I', len(partes)) + b''.join(struct.pack('>IIQQQQ', k, 0, s, q, p, l) for k, s, q, p, l in partes)
        xml = ('<?xml version="1.0" encoding="UTF-8"?>\n<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">\n<plist version="1.0">\n<dict>\n<key>resource-fork</key>\n<dict>\n<key>blkx</key>\n<array>\n<dict>\n<key>Attributes</key>\n<string>0x0050</string>\n<key>CFName</key>\n<string>whole disk (Apple_ISO : 0)</string>\n<key>Data</key>\n<data>\n' + base64.encodebytes(mish).decode() + '</data>\n<key>ID</key>\n<string>0</string>\n<key>Name</key>\n<string>whole disk (Apple_ISO : 0)</string>\n</dict>\n</array>\n</dict>\n</dict>\n</plist>\n').encode(); o.write(xml)
        koly = b'koly' + struct.pack('>IIIQQQQQII', 4, 512, 1, 0, 0, pos, 0, 0, 1, 1) + os.urandom(16) + soma(cdado) + struct.pack('>QQ', pos, len(xml)) + bytes(120) + soma(zlib.crc32(struct.pack('>I', crc))) + struct.pack('>IQ', 1, n) + bytes(12); assert len(koly) == 512; o.write(koly)
print('%s: %.0f MB de %.0f MB' % (os.path.basename(sai), os.path.getsize(sai) / 1e6, tam / 1e6))

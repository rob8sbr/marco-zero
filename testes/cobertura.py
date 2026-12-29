"""Confere se toda construção tem família e materiais, e se todos os materiais citados existem.
Uso: python3 testes/cobertura.py [pasta do cidade-viva-3d, para conferir com a lista original]"""
import os, re, sys
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); sys.path.insert(0, R + '/dados')
import cobertura as C
mat = open(R + '/cena/materiais.gd').read(); tem = set(re.findall(r'"(\w+)": \{', mat)) | {'vidro_alto', 'vidro_loja', 'vidro_antigo', 'vidro'}
arq = set(re.findall(r'(\w+)_cor\.jpg', ' '.join(os.listdir(R + '/texturas')))); erros = []
for k, corpo in re.findall(r'"(\w+)": \{([^}]*)\}', mat):
    t = re.search(r't = "(\w+)"', corpo); t = t[1] if t else k
    if t not in arq: erros.append(f'material {k}: falta a imagem {t}')
tudo = [(n, f, p.split(), c.split()) for n, f, p, c in C.linhas(C.CASAS) + C.linhas(C.LOJAS)] + [(k, *v) for k, v in C.PUBLICOS.items()]
for n, f, p, c in tudo:
    if not p or not c: erros.append(f'{n}: sem parede ou cobertura')
    erros += [f'{n}: material desconhecido {x}' for x in p + c if x not in tem]
if len(sys.argv) > 1:
    J = sys.argv[1] + '/jogo/'; bib = re.findall(r"bib\('([^']+)', '\w+', '", open(J + 'casas.js').read()); sim = open(J + 'sim.js').read().split('\n')[11:122]
    pub = [m[1] for l in sim if (m := re.match(r"  (\w+): \{.*\bcat: '", l))]; nossos = {n for n, *_ in tudo}
    erros += [f'falta: {n}' for n in bib + pub if n not in nossos]; print(f'lista original: {len(bib)} casas, lojas e oficinas; {len(pub)} prédios da cidade')
fam = {}
for _, f, *_ in tudo: fam[f] = fam.get(f, 0) + 1
usados = {x for _, _, p, c in tudo for x in p + c}
print(f'{len(tudo)} construções, {len(fam)} famílias, {len(usados)} materiais de parede e cobertura'); print({k: v for k, v in sorted(fam.items(), key=lambda x: -x[1])}); print('receita pronta:', sum(v for k, v in fam.items() if k in C.PRONTAS))
print('\n'.join(erros) or 'tudo coberto'); sys.exit(bool(erros))

"""Grava dados/modelos.json, que o jogo lê, a partir de cobertura.py. Uso: python3 dados/exporta.py"""
import json, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.dont_write_bytecode = True
import cobertura as C
o = {'modelos': {n: {'f': f, 'p': p.split(), 'c': c.split()} for n, f, p, c in C.linhas(C.CASAS) + C.linhas(C.LOJAS)}, 'pub': {k: {'f': f, 'p': p, 'c': c} for k, (f, p, c) in C.PUBLICOS.items()}}
json.dump(o, open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'modelos.json'), 'w'), ensure_ascii=False, indent=0)

# Marco Zero

Jogo de construção de cidade em Godot 4.8, para Windows e Mac. Projeto independente do Cidade viva 3D.

**Etapa atual:** 1, o bairro de teste. Programas gerados; falta a aprovação do João no PC e no Mac. Veja `docs/etapa-1.md`.

- `cena/casario.gd`, `cena/predio.gd`, `cena/arvore.gd`: receitas que sorteiam e erguem casas, prédios e árvores.
- `cena/materiais.gd`: tabela única de materiais.
- `dados/cobertura.py`: família e materiais de cada construção. Confira com `python3 testes/cobertura.py`.
- `cena/estudio.tscn`: tira fotos de uma peça. `godot --path . res://cena/estudio.tscn -- sobrado foto.png`
- `ferramentas/fotos.py` e `ferramentas/texturas.py`: refazem as texturas.

Fotos de material: [ambientCG](https://ambientcg.com), licença CC0. Azulejo, calçada, bloco e folhas são desenhos próprios.

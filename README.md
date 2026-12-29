# Marco Zero

Jogo de construção de cidade em Godot 4.8, para Windows e Mac. Projeto independente do Cidade viva 3D.

**Versão 0.2:** primeira partida jogável, de 1500 ou 1750 a 2030. Veja `docs/partida.md`. O bairro de teste continua no menu (`docs/etapa-1.md`).

- `jogo/`: a partida (mundo, prédios por distância, painel). `regras/`: as regras, que rodam em um programa ao lado.
- `cena/casario.gd`, `cena/predio.gd`, `cena/arvore.gd`: receitas que sorteiam e erguem casas, prédios e árvores.
- `cena/materiais.gd`: tabela única de materiais.
- `dados/cobertura.py`: família e materiais de cada construção. Confira com `python3 testes/cobertura.py`.
- `cena/estudio.tscn`: tira fotos de uma peça. `godot --path . res://cena/estudio.tscn -- sobrado foto.png`
- `ferramentas/gera.sh`: gera os programas de Windows e Mac. Precisa do Godot, do rcodesign e do Bun 1.5 com os motores de Windows e Mac.
- `ferramentas/fotos.py` e `ferramentas/texturas.py`: refazem as texturas.

Fotos de material: [ambientCG](https://ambientcg.com), licença CC0. Azulejo, calçada, bloco e folhas são desenhos próprios.

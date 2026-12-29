# A partida jogável (versão 0.2)

O jogo tem duas partes que conversam por linhas de texto (JSON):

- **Regras** (`regras/`): cópia do motor e dos textos do Cidade viva 3D (ver `ORIGEM.txt`), sem a parte gráfica. `servidor.js` simula a página; `servidor2.js` traduz pedidos e respostas; `monta.js` junta tudo. O Bun transforma o resultado em um programa que fica ao lado do jogo.
- **Mundo e painel** (`jogo/`): `regras.gd` (conversa), `mapa.gd` (chão, água, cores por quadra), `cidade.gd` (ruas, prédios, mata, capim, quem anda), `familias.gd` (da ficha à receita), `comum.gd` (receita provisória), `painel.gd` (interface) e `jogo.gd` (a partida).

Mudanças feitas na cópia das regras: só o que é preciso para o prédio histórico (`b.hs`).

## Desenho por distância
Prédios em blocos de 4 x 4 quadras: perto (até uns 100 m), longe (até uns 260 m) e caixa com janelas desenhadas (`fachada.gdshader`). Mata em três distâncias. Capim só em volta da câmera.

## O que é provisório
Têm receita própria: casario, prédios altos e templos. As outras 18 famílias usam `comum.gd`, com proporção, material, cobertura e peças próprias, mas sem o acabamento final.

## Conferência
- `node regras/monta.js /tmp/regras.js && node testes/regras.js /tmp/regras.js 60`
- `node testes/cidade.js /tmp/regras.js /tmp/s rio 1750 1780,1850,1950,2015` joga sozinho e guarda cidades de várias épocas.
- `godot --headless --path . -s testes/familias.gd` ergue as 223 construções nas três distâncias.
- `REGRAS=<programa> godot --path . res://jogo.tscn -- jogo <pasta> <comandos>`: roteiro com imagens (ver `roteiro()` em `jogo.gd`).

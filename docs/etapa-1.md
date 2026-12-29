# Etapa 1: o bairro de teste

- `principal.tscn` monta tudo ao abrir. `cena/bairro.gd` guarda a planta; `cena/relevo.gd` é a única fonte da altura do chão.
- Cada prédio tem duas versões, de perto e de longe (`longe = true`), trocadas pela distância.
- Durante a montagem o desenho 3D fica desligado (`disable_3d`): sem isso a abertura demora dez vezes mais.
- Reflexo da água: segunda câmera, espelhada (`cena/ambiente.gd`). O capim fica fora dela (camada 2).
- Qualidade: `qualidade()` em `cena/principal.gd`. A Média é o padrão no Mac; a Alta, nas demais placas.
- Gerar os programas: `ferramentas/gera.sh`.
- Mac: não use a assinatura do Godot 4.8 (`codesign/codesign=1`): ela saiu malformada e o Mac do João acusou "danificado". Exporte sem assinatura, assine com `rcodesign sign "Marco Zero.app"` (apple-codesign 0.29) e compacte com `zip -ry`.
- Falta: medir a velocidade no PC e no Mac; conferir a qualidade Máxima, que não coube na memória da máquina de montagem.

## Medições
- 29/12/2026, Mac M2, janela 2940 x 1846, Média, escala 0,66: 18 quadros por segundo em média (bairro 14, largo 20, praça 19, prédios 19, rio 18, margem 18), 11 nos piores momentos.
- Depois dessa medição, os triângulos por quadro caíram de cerca de 23 milhões para menos de 4 milhões: árvores com três níveis de detalhe, sombras projetadas por versões simples, reflexo só com o rio na tela e ruído lido de textura. Falta medir de novo.
- 29/12/2026, Mac M2, janela 3840 x 2160, Média, escala 0,50, versão mais leve: 34 em média (bairro 26, largo 42, praça 38, prédios 39, rio 30, margem 29), 25 nos piores momentos. Na vista do bairro: tudo 25, sem reflexo 37, sem sombras 32, sem capim 25, sem oclusão 27, metade dos pontos 32, sem construções 27. Próximo corte: reflexo (cerca de 13 ms de 40), depois sombras (cerca de 9 ms).

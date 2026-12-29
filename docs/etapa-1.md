# Etapa 1: o bairro de teste

- `principal.tscn` monta tudo ao abrir. `cena/bairro.gd` guarda a planta; `cena/relevo.gd` é a única fonte da altura do chão.
- Cada prédio tem duas versões, de perto e de longe (`longe = true`), trocadas pela distância.
- Durante a montagem o desenho 3D fica desligado (`disable_3d`): sem isso a abertura demora dez vezes mais.
- Reflexo da água: segunda câmera, espelhada (`cena/ambiente.gd`). O capim fica fora dela (camada 2).
- Qualidade: `qualidade()` em `cena/principal.gd`. A Média é o padrão no Mac; a Alta, nas demais placas.
- Gerar os programas: copie o projeto, troque `compress/mode` para 2 em `project.godot`, importe (cerca de 15 minutos) e exporte com os modelos `Windows` e `Mac`.
- Mac: não use a assinatura do Godot 4.8 (`codesign/codesign=1`): ela saiu malformada e o Mac do João acusou "danificado". Exporte sem assinatura, assine com `rcodesign sign "Marco Zero.app"` (apple-codesign 0.29) e compacte com `zip -ry`.
- Falta: medir a velocidade no PC e no Mac; conferir a qualidade Máxima, que não coube na memória da máquina de montagem.

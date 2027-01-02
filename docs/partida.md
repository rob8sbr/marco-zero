# A partida jogável (versão 0.25)

O jogo tem duas partes que conversam por linhas de texto (JSON):

- **Regras** (`regras/`): cópia do motor e dos textos do Cidade viva 3D (ver `ORIGEM.txt`), sem a parte gráfica. `servidor.js` simula a página; `servidor2.js` traduz pedidos e respostas; `monta.js` junta tudo. O Bun transforma o resultado em um programa que fica ao lado do jogo.
- **Mundo e painel** (`jogo/`): `regras.gd` (conversa), `mapa.gd` (chão, água, cores por quadra), `cidade.gd` (ruas, prédios, mata, capim, quem anda), `familias.gd` (da ficha à receita), `comum.gd` (receita provisória), `painel.gd` (interface) e `jogo.gd` (a partida).

Mudanças feitas na cópia das regras: só o que é preciso para o prédio histórico (`b.hs`).

## Desenho por distância
Prédios em blocos de 4 x 4 quadras: perto (até uns 100 m), longe (até uns 260 m) e caixa com janelas desenhadas (`fachada.gdshader`). Mata em três distâncias. Capim só em volta da câmera.

## Modelos
Receita própria: casario (`cena/casario.gd`), prédios altos (`cena/predio.gd`), templos (`cena/igreja.gd`) e os 61 modelos de casas rurais, populares, de bairro, modernas e lojas (`jogo/casas.gd`; a fachada é escrita em letras, uma por vão).

Prédios públicos, palacetes e prédios antigos em `jogo/publicos.gd`; obras, portos, fortes, minas e fábricas em `jogo/obras.gd`.

## Vida
`jogo/vida.gd` põe gente, veículos (`jogo/veiculos.gd`, conforme a época), trem, baleias, cardumes, jazidas e marcos. Só enfeita: nunca muda regra. Gente e veículos só existem em volta da câmera.

## Conferência
- `node regras/monta.js /tmp/regras.js && node testes/regras.js /tmp/regras.js 60`
- `node testes/cidade.js /tmp/regras.js /tmp/s rio 1750 1780,1850,1950,2015` joga sozinho e guarda cidades de várias épocas.
- `godot --headless --path . -s testes/familias.gd` ergue as 223 construções nas três distâncias.
- `REGRAS=<programa> godot --path . res://jogo.tscn -- jogo <pasta> <comandos>`: roteiro com imagens (ver `roteiro()` em `jogo.gd`).

## Som
`jogo/som.gd`: música (duas pistas que se cruzam), laços de lugar (`_olha()` mede as quadras em volta) e acasos (`_acasos()`: bichos, veículos, sinos, navios). `cl` no estado das regras vem de `clima()`: 2 é perigo.
- Refazer: `python3 ferramentas/som/musicas.py som/musica [nomes]` e `python3 ferramentas/som/ruidos.py som/ruidos [nomes]`; medir: `python3 ferramentas/som/confere.py som/musica`.
- No roteiro, `grava:nome:segundos` guarda o que sairia nas caixas de som e diz o que está tocando.

## Colocação, lentes e moradia (0.8)
- `servidor2.js`: `onde` devolve as quadras em que uma obra, zona ou marco cabe (máscara, raio e motivo); `lente` devolve as cores de uma lente; `obrasVia` manda as vias em obra; `moradias()` cuida das etapas `b.et` (0 barraca, 1 cabana, 2 casebre, 3 casa).
- `colocar.gd`: fantasma, áreas verdes, círculos, prévia e estacas das vias, losangos das lentes. `ranchos.gd`: barracas, cabanas e casebres. `fundo.gd`: o que há debaixo da água, só em volta da câmera.
- `mapa.gd`: altura a cada 3 m (`F`), em blocos com três distâncias. `pinta()` refaz tudo; `so_previa()` só a prévia.
- No roteiro, `passa:fx:fy` move o mouse.

## Vias, muros e giro (0.9)
- `comPlano()` em `servidor2.js` calcula a malha como se a fila de obras (e o traçado em estudo) já existisse; `planoVias()` manda `vias` e `obv`, e `risca` manda a prévia em `p`. A forma nunca é calculada na tela.
- `cidade.gd`: `curva()` e `liga()` fazem a linha, `tira()` a pista, `shaders/estrada.gdshader` a terra. `_graus()` esconde trilha colada em rua. `_muro()`, `_toras()` e `_portao()` fazem os muros.
- Giro: `gi` (quartos de volta, troca o lote) e `ga` (ângulo final) vão em `risca`, `onde` e `solta`; `gira` muda um prédio pronto.
- No roteiro, `tecla:R` aperta uma tecla.

## Ondas e correnteza (0.10)
- `jogo/mare.gd`, chamado por `Mapa.cria()`: `corrente()` acha o rumo de cada quadra de rio até a foz; `abrigo()` lança 24 raios e mede quanto mar aberto se vê; `distancias()` mede os metros até a areia. Tudo vira duas texturas lidas por `shaders/agua_simples.gdshader`.
- Perto da costa a água é uma malha de 3 m com ondas (`_malha()`); no resto, a chapa lisa, que se recorta onde há malha.
- Conferir: `testes/mare.gd` segue a corrente de cada quadra até o mar.

## Rios e comunidades (0.11)
- Baixios: `vaus()` em `regras/sim.js` calcula sempre os mesmos a partir do terreno; a tela recebe a lista em `mundo` (`vau`). `aPe()` diz aonde se chega a pé.
- Comunidades rurais: `comunidade()` em `servidor2.js`, guardadas em `S.rurais` (`S.com` já é do comércio).
- Pedras, espuma e coisas boiando: `jogo/pedras.gd` e `quedas` em `jogo/mare.gd`. Capela de madeira: `jogo/capelinha.gd` (`md` na ficha).
- Conferir: `node testes/margem.js /tmp/regras.js` (roças, casas e passagens em seis tipos de mapa).

## Manutenção, muros e praça (0.12)
- `regras/cuidado.js`: idade sem reparo (`b.nv`), ruína (`k: 'ruina'`, `rk` = o que havia), modernização (`b.cn`), valor do terreno (`valorLote`). Lente "Conservação dos prédios".
- `regras/muros.js`: `S.gat` (1 portão, 2 com torres), `S.fos` e `S.fosq` (fosso). Portão é sempre via oficial em cima do muro.
- Traçado: reto (padrão, 90 graus), diagonal ou em curva (`arco()`). A praça e o anel ficam na grade; só a esquina é arredondada (`curva()`, `_filete()`).
- Ruína: `jogo/ruina.gd`. Achados: `jogo/achados.gd`. Trapiche dos pescadores: `_trapiche()` e `Obras._trap()`.
- Conferir: `testes/cuidado.js`, `testes/muros.js`, `testes/renova.js`, `testes/largo.js`.

## Campo, visitas e navios (0.13)
- `regras/campo.js`: `CRIA` (curral, `b.cri`), `COMIDA` (quanto cada cultura alimenta), soja. Culturas em `CULTIVO`.
- Visitas: `barra()` só para quem encontra muro ou paliçada (`e.pede`); em vila aberta a conversa é na praça. `S.visL` dispensa as janelas das comuns. Rótulo e emblema de quem anda: `rotulo()`.
- Emblemas: `ferramentas/brasoes/faz.py` desenha; `Navios.emblema()` pinta na vela.
- Pernas: material `pata` (UV.x = altura do quadril). Cardumes: `Vida._cardumes()`; barcos: `Bichos._pesqueiro()`.
- Zona na tela: `Mapa.dono()` diz de que quadra é cada pedaço de 3 m, conforme o lado da rua. Esquinas: `Cidade._esquinas()`. Quinas: `Malha.quina()`.
- Conferir: `testes/visitas.js`.

## Avenidas, tempo e névoa (0.14)
- `regras/avenidas.js`: `S.ave[i] = [sentido, par, canteiro]` (canteiro 0 árvores, 1 bonde, 2 ônibus). Desde 1890 e praça de nível 3; bonde desde 1895 com garagem, ônibus desde 1974. Desenho em `jogo/avenida.gd`; mão única e coletivos em `jogo/vida.gd`.
- Chuva: `jogo/tempo.gd` decide sol, vento e chuva pelo mês; na seca não chove, na cheia chove forte. Quem escolhe à mão na Vista manda; "Tempo natural" devolve.
- Névoa: `jogo/nevoa.gd` e `shaders/nevoa.gdshader`, folhas empilhadas; o número de folhas segue o nível de "prédios" dos gráficos. O chão usa o mesmo `campo`, para as bordas baterem.
- Cardumes: sem nome no mundo; `vida.ponto_card` marca no mapa pequeno.
- Conferir: `testes/nomes.js` (função repetida entre arquivos das regras, que se anulam em silêncio), `testes/avenida.js`, `testes/tempo.gd`.

## Quem anda, cemitério e porto de rio (0.15)
- `jogo/bandos.gd`: todo grupo em terra (tropa, milícia, invasores, guerreiros, queixadas, onça, visitantes, expedições, protestos, ocupação). Trajes por época em `_traje()`. Navios seguem em `cidade.gd`.
- `andam()` em `servidor2.js`: tropa não guarda trajeto, só a quadra (`x.i`); marcha conta passos em `x.f`.
- `regras/santo.js`: `S.cov` guarda o ano de cada cova; `jogo/campo_santo.gd` desenha cemitério e depósito de lixo.
- Porto fluvial: `_deque()` em `cidade.gd` acha o lado do rio; `Obras._palafita()` desenha a plataforma.
- Conferir: `testes/santo.js`.

## Terra, água, aldeias e missões (0.16)
- `regras/terra.js`: `solo()` tira da semente e do relevo, sem guardar na partida, a terra boa para cada cultura e o lençol freático. `COTA_T` é a parte do mapa que serve para cada um; `TERRA_B`, quanto a fazenda rende em terra boa e fraca. Roça de colono não depende disso. Fazenda de antes da 0.16 leva `b.tv` e não perde.
- Lentes `poco`, `terra` e `terra:<cultura>`. `lenteAuto()` liga sozinha com poço, lavoura e sede de fazenda; as copas somem (`cid.copas()`). Bit 64 da máscara: pontos azuis no chão.
- `poco`: raio 5, só sobre o lençol, sem exigências.
- `regras/missao.js`: aldeias de 50 a 300 moradores; `guerreiros(a)` de 10 a 20%, conforme `agressiva(a)`; `a.bx` são as baixas que se recompõem. `tregua()` oferece presentes a quem vem atacar.
- Missões em `S.mis`: `ida`, `fica` (`con` de 0 a 100), `volta`. `recep(a)` é a chance de aceitar. `converte()` troca a aldeia por ermida, casas rurais e roças, e entra em `S.rurais` com `mi`.
- Cerca do pasto: `_cerca()` em `cidade.gd`, madeira até 1890 e arame depois; a vaca não sai (`_livre_t`).
- Conferir: `testes/terra.js`.

## Tropa e combate (0.17)
- `regras/tropa.js`: `b.tx` são os treinados além da guarnição; `extras()`, `foraT()` (braços fora do trabalho), `soldoDe()`, `racaoDe()`, `treinar()`, `dispensar()`, `semanaTropa()` (sem dinheiro, 20% desertam por trimestre). Teto: `ALOJ` por posto e 15% do povo.
- `enviarTropa()` manda todos os postos contra gente armada; contra bicho, até 12 do posto mais próximo. `reune()` é o ponto de encontro, por no máximo 6 semanas.
- `andam()` manda na posição 9 o adversário (`tropa23`, `fera7`, ou `@quadra` no cerco) e na 10 o forte que atira no grupo.
- `jogo/bandos.gd` forma as linhas (`_linhas()`), procura chão livre (`_campo()`) e derruba as baixas (`_perde()`); `jogo/luta.gd` faz fumaça, clarão, flechas, poeira e caídos. No desenho, alfa 0,56 é arma e 0,44 é o braço.
- Ruídos novos: `tiro`, `grito`, `ferro`, `golpe`, `flecha`.

## Mar e torre (0.18)
- `fortesEm(n)` em `regras/tropa.js` diz que fortes trocam tiros com o navio (mesmo alcance de `vidaMar()`); `n.bt` são as semanas de fogo depois que a cidade resiste. Em `andam()`, o navio traz na posição 10 os fortes, na 11 quantos navios desenhar e na 12 o dano de 0 a 1.
- `jogo/naval.gd` desenha todos os navios das regras: fundeado, mostra o costado e dispara em bordada; `Obras.bocas()` dá as peças dos fortes; `Navios.CANHAO` as dos navios. Depois de 1880 a esquadra usa `encouracado`, com torres que giram.
- Bala, coluna de água, incêndio e estilhaço ficam em `jogo/luta.gd`. A fumaça tem `render_priority` 2: sem isso a água a cobre.
- Torre: `MOD` a `MOD5`; `saltoM(b)` pula para a arma mais nova já liberada. Teste: `testes/mar.js`.

## Forte avariado (0.19)
- `bombardeia()` em `regras/tropa.js`, uma vez por semana: `b.av` vai de 0 a 100 e a guarnição perde gente. `podeF(b)` é a força de tiro que resta (avaria e gente) e entra em `vidaMar()` e `defMar()`. Com 100, `arruina()`.
- `consertar(b)`: paga até metade do preço do forte, conforme a avaria, e a muralha se refaz aos poucos (`b.cv`); não funciona sob fogo.
- A ficha leva `av` de 1 a 3 para o desenho (`Obras.avaria()`), e `andam()` traz na posição 13 os fortes sem gente, que não atiram.

## Viaduto, passeio público e lampiões (0.20)
- `regras/viaduto.js`: `S.vd`; `planoVd(i)` acha o cruzamento a até 8 quadras e exige 5 quadras de avenida de cada lado; cruzamentos próximos entram no mesmo viaduto. `vagaVd()` entra em `transito()`. `listaVd()` vai na chave `vdt`.
- `jogo/elevado.gd` desenha e dá a altura (`alto()`); `cidade.gd` guarda `elev` e `elev_c` (quadra → viaduto); em `vida.gd`, `a.cima` diz se o carro sobe. Teste: `testes/viaduto.js`.
- `jogo/passeio.gd`: jardim com `m` 1, portão virado para a via mais perto. `Ruas.poste_oleo()` e `poste_gas()` para `luz` 1 e 2; o material `luz_gas` acende esverdeado.

## Ruas arborizadas, galeria, abertura e instalador (0.21)
- `regras/arborizar.js`: `S.arb` guarda as quadras; `ruaReta(i)` pega a rua inteira, a prumo, e atravessa os cruzamentos. A chave `arb` leva a lista. O desenho está em `_grama_rua()` (canteiro corrido e calçada mais larga) e em `_mata()` (árvores) de `jogo/cidade.gd`. Teste: `testes/arborizar.js`.
- Árvores de avenida e de calçada: `Arvore.podada()`, copas `poda_bola`, `poda_sol` e `poda_cubo` (índices 8 a 13 de `cid.arv`), mais a palmeira. Um formato por rua. Os índices 0 a 7 são as árvores da mata.
- Galeria: comando `galeria` das regras e `jogo/galeria.gd`. As fotos dos 108 modelos saem da cena `fotos_modelos` do estúdio, na ordem de `BIB`, para `interface/modelos/`. Modelo novo em `casas.js` pede foto nova, porque o número é a posição na lista.
- Abertura: `jogo/abertura.gd` toca `interface/abertura.ogv` e escreve o ano e o nome por cima. O filme é gravado pelo próprio jogo com `ferramentas/filme/faz.sh`: `vitrine.js` diz o que nasce em cada ano e `grava.gd` move a câmera. As marcas de tempo (`ANOS`) existem nos dois arquivos e têm de ser iguais. A opção fica em `opcoes.json` (`abre`).
- Instalador: `ferramentas/instalador/windows.nsi` (NSIS, só para o usuário, sem senha de administrador) e `dmg.py` (xorriso mais compressão UDZO). `gera.sh` faz os dois. Nenhum é assinado por certificado: o Windows mostra o aviso do SmartScreen e o Mac pede o `xattr`.
- Atualização pequena (`.mzu`): `jogo/inicio.gd` é a primeira cena; `jogo/atualiza.gd` confere, guarda em `user://atualizacao` e abre o pacote por cima da instalação, que nunca é alterada. As regras novas vão por `REGRAS_JS`: o programa das regras lê esse arquivo no lugar do que traz dentro (`monta.js`). Se a atualização abrir duas vezes sem chegar ao menu, o jogo volta à versão instalada.
- `ferramentas/base.json` lista o que a última instalação completa contém. `gera.sh` com versão mais nova faz `MarcoZero-Atualizacao-X.mzu` só com o que mudou desde ela (sempre acumulado: basta a última). `config/version` da instalação é a base. Mudança em `inicio.gd`, `atualiza.gd`, `project.godot` ou no Godot exige instalação completa.
- Roça e rua: `_campo(i)` em `jogo/cidade.gd` recua a roça e a cerca do pasto quando a via, com a calçada, entra na quadra. Antes, cerca de 1 em cada 10 roças pisava em rua.

## Primeiros tempos, barcos e luz (0.22)
- Marca `rs` (`rustico()` em `servidor2.js`): com a praça no largo de terra e antes de 1600, casa, venda e oficina nascem de pau, barro e palha (`jogo/colonia.gd`) e assim ficam até serem reformadas. Cobre também os anos em que `casas.js` não tem modelo. O cais de pescadores segue o nível da praça (`nc`): palha, tábua crua, pintado, entreposto.
- `jogo/oficio.gd`: objetos de cada ofício. `tp` diz a oficina; `pe` a casinha de pescador; `ru` a casa de lavrador. Pescador e lavrador mostram isso em qualquer época.
- Barcos (`bichos.gd`): só existem com dono. Cais de pescadores vai ao cardume; casinha de colono tem uma canoa na margem; porto e porto fluvial têm os seus. Nas regras, a casinha não gasta cardume (`pescaCab`).
- Luz do jogo em `ambiente.gd` (`simples`): sol mais quente e mais baixo, ambiente menor, contraste maior. Telhado tem uma cor por prédio (`TELHAS`), igual de perto e de longe.

## Versão 0.23: escolas por vagas, logística, lojas com cara própria e lotes em prévia

- **Escolas** (`regras/escola.js`): não têm raio. Um quinto da cidade está em idade escolar (`IDADE_ESC`); cada escola oferece vagas (`VAGAS_ESC`, que crescem com turmas e turnos em `TURMAS`) e a cobertura é vagas ÷ alunos. Quem fica sem vaga é sorteado por casa (`temVaga`). O colégio dos padres mantém o alcance de 10 quadras só para a fé. Teste: `testes/escola.js`.
- **Logística** (`regras/logistica.js`, grupo `log`): casa de mulas, rancho de tropeiros, casa de carros de boi, pátio de cargas, garagem de caminhões e galpão logístico. Cada um leva uma quantidade de carga (`LEVA_LOG`); a parte da carga da cidade que é atendida (`frotaCob()`) alonga o alcance do transporte em até 60% e diminui a perda de quem está longe. Sem nenhum, vale o alcance de sempre. Pátio e galpão também enchem mais navios e trens (`docas()`). Teste: `testes/logistica.js`.
- **Ramo das lojas** (`regras/ramo.js` e `jogo/ramo.gd`): a ficha traz `rm`. São 22 ramos, por época; o modelo do prédio decide quando já diz (padaria, botica), senão é sorteio fixo. O desenho põe um objeto pendurado na fachada, letreiro e toldo na cor do ramo e mercadoria na calçada. Cena `lojas` do estúdio fotografa uma fila. Teste: `testes/ramo.js`.
- **Lotes completos** (`jogo/quintal.gd`): só construções de 1780 em diante. O lote é o maior retângulo que cabe no chão da casa, com no máximo um anexo (`_lote()`). Aprovado pelo João e ligado desde a 0.24; dá para desligar em Gráficos.
- **Moradia e trabalho** (`regras/trabalho.js`, campo `mt` do estado): lugares nas casas e gente; vagas por setor, trabalhadores e tropa (com a guarnição fixa). Até a 0.23 só informava; ver a 0.24. Teste: `testes/trabalho.js`.
- **Cartões da bandeja**: desenhos de `interface/pequenas`, feitos por `ferramentas/pequenas.py` a partir das fotos. O comando `bandejas:largura:altura` do roteiro abre todos os menus e confere se algo passa da moldura (`Painel.vaza()`); roda sem tela (`--headless`).

## Versão 0.24: trabalho e escolaridade

Tudo em `regras/trabalho.js`, rodado uma vez por trimestre (`trabalho()`), com o estado em `S.tb`.

- **Trabalhadores**: 50% da população (44% desde 1890) menos todos os fardados, com a guarnição fixa.
- **Escolaridade**: `t.b` e `t.a` são as partes com básico e avançado. Escola, colégio e convento formam o básico; liceu, faculdade e universidade, o avançado. A formação leva anos (`t.fb`, `t.fa`). Quem chega de navio segue `NAVIO_B`, pelo ano, e nunca é avançado. A cidade nasce com ao menos 2 letrados.
- **Vagas**: `postoB(b)` diz setor, quantidade e quantas pedem estudo. Governo, ensino e saúde pedem básico (nível 4) ou avançado (nível 5); engenheiros de fábrica e escritórios também pedem avançado, mais a cada década.
- **Quem trabalha onde**: avançados enchem o nível 5 e descem se sobrarem; `reparte()` divide os outros conforme o salário (`PAGA`, `PUXA`). Na fome a roça passa a pagar mais. Isso evita a bola de neve.
- **Prioridade** (`b.pr`, botão na ficha): enche antes dos outros. Limite: 3 mais 1 a cada 1.500 moradores.
- **Falta de gente**: `lot(b)` é a parte preenchida. Escola perde vagas na mesma proporção; alcance e serviço caem até 45% (`fatorLot`); o setor produz menos (`rendeS`); roça nova só abre com gente.
- **Sobra de gente**: parte abre negócio, até o limite da freguesia; o resto fica parado, a renda cai e o crime sobe. Vaga atrai morador de fora, e desemprego afasta (`atraiVaga`).
- **Renda**: as classes vêm do ofício (`t.med`, `t.alta`), não mais de uma tabela por época.
- **Letrados pela alfândega**: `trazer()`, `condLet()` e `letrados()`. Cinco exigências com mínimo; cada uma não atendida baixa o ânimo, e abaixo de 35% eles vão embora.
- Teste: `testes/trabalho.js`. Simulei de 25 a 30 anos sem jogador a partir de 1525, 1781, 1852, 1902, 1954 e 2017: nenhuma cidade entrou em colapso.

## Versão 0.25: revisão geral

Defeitos achados e corrigidos em 02/01/2027, pedidos pelo João ("garantir que não tenham erros rodando"):

- Segunda cidade aberta na mesma sessão ficava sem tropa nem navios, e a terceira derrubava o jogo: `Cidade.limpa()` apagava `bandos` e `naval`.
- Lista "Mapa normal" não fazia nada ao escolher um mapa (desde a 0.16), e "Edifício de esquina" perdia o remate quando não era o de cúpula: `else` preso ao `if` errado.
- Começar em 1500 com Rio, Lagos ou Vale não dava lugar para fundar: esses terrenos ficam fechados na tela (`SEM_MAR`).
- Botão "Traçado" nas vias quebrava o menu no segundo toque, e a rua em curva não era alcançável.
- Fechar o jogo com prédios em montagem podia deixar o programa preso: `_exit_tree()` em `cidade.gd` e `mapa.gd`.
- Ficha de ruína de prédio particular abria vazia.
- Partida salva agora é gravada ao lado e só então troca a antiga.
- Queda no Mac em 02/01/2027 (registro decifrado comparando os endereços com o modelo oficial do Godot): a fila de mensagens do motor encheu dentro da arrumação dos painéis ("Message queue out of memory"). Um painel mudava de tamanho sem parar no mesmo quadro. O painel exato não foi reproduzido. Correção em camadas: lugar da barra de rolagem sempre guardado (`SCROLL_MODE_RESERVE`), limite de ajustes por quadro nos botões e `Painel.vigia()`, que trava a peça em vaivém e escreve "PAINEL EM VAIVÉM" no registro.
- Gente dos navios (`regras/chegada.js`): a frota somava só uma fração de família escondida. Agora desembarca um grupo visível (`S.cheg`), que anda até a praça e ergue casa, mesmo sem madeira no armazém. Com má fama, ninguém quer ficar. Depois de 1808, os navios mercantes também trazem gente. Teste: `testes/chegada.js`.

Ferramentas da revisão: `testes/vale_tudo.js` (jogador automático) e os comandos de roteiro `lentes`, `nova`, `ciclo`, `bandejas`, `elastico`, `galerias` e `macaco:<vezes>:<semente>` (clica em tudo ao acaso). `testes/paineis.gd` sorteia painéis, confere a beira da rolagem (`beira`) e provoca o vaivém (`ciclo vigia`).


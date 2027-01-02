# Decisões do João

- 29/12/2026: materiais da quadra antiga (A1 a A10) e da quadra moderna (M1 a M10) aprovados.
- 29/12/2026: água, capim e planta do bairro aprovados.
- 29/12/2026: sobrado, prédio e árvore precisam de aprovação antes do bairro.
- 29/12/2026: os materiais devem cobrir todos os prédios do jogo, com grande variação entre eles.
- 29/12/2026: materiais complementares (C1 a C20), sobrado, prédio e árvores aprovados. Seguir com a igreja e o bairro inteiro.
- 29/12/2026: o jogador marca prédios como históricos. Prédio marcado **nunca é substituído com o avançar dos anos**. Quem trocar construções (etapa 3 em diante) tem de perguntar antes a `Historico.pode_substituir(id)`.

## 29/12/2026: do bairro ao jogo todo
- João mandou avançar para a construção do jogo todo, sem parar a cada etapa do plano.
- Reflexo na água simplificado: só as cores do céu, sem segunda câmera.
- Sombras leves e aproximadas, em vez de precisas.
- As regras são uma cópia do código do Cidade viva 3D rodando em um programa ao lado do Godot, em vez de serem reescritas em C#, como dizia o plano. Assim elas se comportam igual às originais.
- Construções ainda sem modelo próprio usavam uma versão provisória (`jogo/comum.gd`); desde a 0.5 há desenho próprio.

## 30/12/2026
- João mandou avançar com o que for preciso; ele mede à noite. Feitos: 61 modelos de casas e lojas, gente e veículos por época, trem, vida no mar, jazidas e marcos.

## 30/12/2026, depois de jogar a 0.3 no Mac
João aprovou a velocidade e as pessoas, e pediu:
- **Navios** com casco de verdade: `jogo/navios.gd` (nau, caravela, escuna, vapor, cargueiro, saveiro, canoa, pesqueiro e lancha, por época).
- **Lavouras** com plantas de verdade, não folhas de papel: `jogo/lavouras.gd` (milho, mandioca, feijão, café e cana).
- **Casas tocando o chão**, com borda de terra em volta: `borda()` em `jogo/cidade.gd`. Nos prédios a partir de 1900, a borda vira passeio de pedra.
- **Praça que evolui**: começa como largo de terra com um marco simples; cada melhoria muda a época da cidade e libera construções. Seis níveis em `PRACA` (`regras/sim.js`) e em `jogo/praca.gd`: largo de terra (Povoado), praça de pedra (Vila), ajardinada (Cidade), iluminada (Cidade industrial), moderna (Metrópole) e contemporânea (Cidade conectada). Condições: ano, moradores, construções, contos e materiais. João confirmou em 30/12/2026 que o ano é importante e continua como condição de cada nível.
- **Bichos e peixes à vista**: `jogo/bichos.gd`. São enfeite e não mudam regra nenhuma.
- **Menus novos**: `jogo/painel.gd`, com desenhos, fotos das construções e tela de abertura com vistas do jogo.

## 30/12/2026, versão 0.5
- João mandou seguir na construção dos prédios que faltavam. Feitos: serviços públicos, cultura, saúde, ensino, governo, fortes, portos, minas, fábricas, oficinas, energia, água, transporte, fazendas, esporte, palacetes e prédios antigos. Os serviços públicos construídos a partir de 1948 têm desenho moderno; os antigos continuam como nasceram.

## 30/12/2026, versão 0.6: som
- João mandou seguir com o som. Quinze músicas originais: abertura, duas por nível da praça e duas de perigo; 82 ruídos. Tudo é calculado por `ferramentas/som`, sem gravação de terceiros.
- A música segue o nível da praça, com silêncio de 18 a 45 segundos entre as peças. A música de perigo só toca com ataque à vista, não durante apreensões longas.
- Os ruídos dependem do lugar para onde a câmera olha, da distância, da hora, do tempo e do ano.

## 30/12/2026, versão 0.7: gráficos
- João aceitou deixar os ajustes de som para depois ("qualquer coisa depois corrigimos").
- João pediu no menu a opção de reduzir os gráficos. Tela Gráficos na abertura e na partida: cinco níveis prontos (Mínima é nova, sem sombras), seis itens ajustáveis, limite de quadros e "Achar a melhor para mim".

## 30/12/2026, versão 0.8: depois de jogar a 0.7
João gostou dos gráficos e apontou problemas de interface e de terreno. Feito:
- **Interface refeita** na linguagem do original: azulejo, ouro, pergaminho e mercadorias desenhadas (`jogo/placa.gd`, `jogo/painel.gd`). Entraram minimapa, lentes com legenda e tela "Como jogar".
- **Fundo da água** com ondulações, pedras, algas, corais, troncos e aguapés (`jogo/fundo.gd`).
- **Margem natural**: relevo a cada 3 m, e nenhuma quadra de terra fica molhada. Casas e árvores não entram na água. As quadras da regra continuam com 12 m; só deixaram de aparecer.
- **Ruas**: a obra já existia, mas nada aparecia, e com o tempo parado ela não andava. Agora há prévia, estacas e aviso.
- **Moradia por etapas** (`b.et`): barraca; cabana e casebre quando há madeira; casa com rua e chafariz por perto. Da Cidade (praça ajardinada) em diante, só casas.
- **Colocar com o mouse** (`jogo/colocar.gd`): marco zero e prédios seguem o cursor, as áreas permitidas ficam verdes e aparecem os raios do prédio novo (ouro) e dos semelhantes (azul).

## 30/12/2026, versão 0.9: depois de jogar a 0.8
- **Paliçada invisível**: muro, paliçada e dique só eram desenhados em pedaços do mapa que já tinham rua. Corrigido; a paliçada agora é de toras com ponta, e onde uma via oficial atravessa há portão. Rua ainda em obra não abre mais buraco no muro.
- **Pássaros não projetam sombra** (`SEM_SOMBRA` em `jogo/bichos.gd`).
- **R gira** o que está sendo colocado, um quarto de volta por vez, e também um prédio público já escolhido no mapa. O ângulo fica em `b.ga`.
- **Estradas refeitas**: prévia, obra e via pronta têm a mesma forma; curvas de verdade; terra com marcas de roda; a ponta gruda na rua vizinha; um trecho emenda no outro; custo, comprimento e prazo ao lado do mouse. As obras de terra andam três vezes mais rápido que no original, e as outras, duas.
- **Botão Zonas** (tecla Z) liga e desliga as cores das zonas; a escolha fica guardada.

## 30/12/2026, versão 0.10: água em movimento
- **Ondas na costa** com relevo de verdade: crescem ao chegar no raso, quebram em espuma e sobem na areia.
- **Rios correm para o mar**; sem mar no mapa, para a borda por onde deságuam. Rio estreito corre mais, e a corrente entra um pouco no mar.
- **Baías e lagos têm água tranquila**, a pedido do João: onda só onde a costa enxerga mar aberto.

## 31/12/2026, versão 0.11: rios, menus, ermida e praça
- **Bandejas**: a construção aparece inteira dentro da ficha, e só fichas inteiras são mostradas.
- **Rios se atravessam por ponte ou baixio.** Baixio é raso, com cascalho no fundo; gente a pé passa por ele, carro e carroça não. Ninguém planta do outro lado sem passagem.
- **Comunidades rurais** podem nascer na outra margem ou em terra fértil conhecida, com casas e roças próprias (correção do João no mesmo dia: só roça solta é proibida).
- **Pedras** em rios e na costa; nos rios formam corredeiras com espuma.
- **Correnteza**: o desenho embaralhava o movimento e parecia ir ao contrário. Medido na tela: desce para o mar. Troncos e aguapés boiam junto.
- **Ermida** é uma capelinha de madeira até a praça ajardinada.
- **Sem beirada de grama** entre praça, rua e construções modernas. O anel da praça é calçado junto com ela (`anel()`).

## 31/12/2026, versão 0.12: cuidar da cidade
- **Manutenção**: público pede aos 50 anos sem reparo; particular, só tombado. Entre 75 e 100 pode desabar; passou de 100, vira ruína. Ruína pode ser reerguida (volta histórica), preservada ou limpa. Público pode ser modernizado: alcance 20% maior e perde o caráter histórico.
- **Renovação aos poucos**: mudar o marco temporal não atualiza nada de uma vez. Cada morador renova conforme o valor do terreno (água, rua, igreja, prédios públicos) e a renda.
- **Praça quadrada na grade**, com esquinas de 90 graus só arredondadas. Rua reta é o padrão; curva é opção, ou resultado de urbanizar um caminho.
- **Portões** escolhidos no segmento do muro, com torres como melhoria; **fosso** por fora do muro inteiro.
- **Achados** do mapa com desenho próprio e bandeirola; **cais de madeira** no cais de pescadores.

## 31/12/2026, versão 0.13: gente, bichos e navios
- **Pernas em movimento** em cavalos montados, bois de carro, cavalos de carroça e mulas de carga.
- **Curral desde o início**: galinhas, porcos ou cabras, escolhidos ao tocar nele. Vaca só com pasto, escolhido na sede da fazenda.
- **Milho** como cultura própria e **soja** a partir de 1965.
- **Visitantes** param na entrada da vila, com nome no mapa, e pedem licença; na praça, a conversa sempre abre. Dá para receber sempre as visitas comuns.
- **Velas com emblema**: cruz de malta no reino, caveira nos corsários, símbolos históricos nas outras nações (monograma de companhia, cruz de Borgonha, cruz vermelha com coroa, escudo listrado, crisântemo).
- **Cardumes de pesca** grandes, com nome e gaivotas; os barcos vão até eles e voltam. Peixe miúdo é enfeite e só aparece de perto.
- **Zona até a beirada da rua**, mesmo em curva. **Esquinas** com raio de esquina de verdade em todos os cruzamentos; **quinas** dos prédios grossas e arredondadas.

### 31/12/2026, versão 0.14
- **Avenidas** com duas pistas de mão única e canteiro: árvores, bonde ou ônibus.
- **Chuva de vez em quando**, mais no verão; seca e cheia das regras aparecem no tempo.
- **Terra desconhecida** sob névoa espessa, que se abre quando é descoberta.
- **Cardumes** sem nome na tela; só um ponto branco no mapa pequeno.
- Corrigido: enchente, seca, geada, praga e vendaval das regras nunca aconteciam (duas funções com o mesmo nome). Corrigido o alinhamento dos prédios grandes, torto na 0.13.

- **Licença para entrar** só existe com muro ou paliçada fechados em volta da praça (0.14.1). Vila aberta recebe a visita direto na praça.

### 31/12/2026, versão 0.15
- **Tropas, milícia, invasores e protestos** aparecem e andam; queixadas têm desenho próprio.
- **Cemitério** murado, com covas que surgem aos poucos; o depósito de lixo também é desenhado.
- **Porto fluvial** com plataforma de madeira sobre palafitas ao longo do prédio.
- **Igrejas** com o corpo encostado na fachada, sem vão no lado sem torre.

### 01/01/2027, versão 0.16
- **Poço** desde o início, só onde há lençol freático.
- **Solo**: cada cultura tem a sua região; cores no mapa ao escolher poço ou lavoura. Roça de colono não depende de terra fértil.
- **Aldeias** de 50 a 300 moradores, com 10 a 20% de guerreiros conforme a índole.
- **Missionários** saem da capela; a tribo aceita ou reage. Catequizada, vira comunidade não urbanizada em volta de uma ermida.
- **Pasto** cercado, com porteira.

### Tropa e batalhas (João, 01/01/2027)
- Contra um ataque sai toda a tropa pronta, de todos os postos, sem limite de 12 homens. Os grupos se juntam no posto mais perto do inimigo.
- Cada posto treina soldados além da guarnição fixa. Eles custam contos no treino, soldo e comida a cada trimestre, e deixam de trabalhar.
- As batalhas são animadas: linhas de tiro com fumaça, flechas, investida corpo a corpo, baixas no chão. Sem sangue.

### Batalha no mar e torre (João, 01/01/2027)
- Navios inimigos e fortes da costa trocam tiros de canhão à vista do jogador. Os navios danificam o forte e matam parte da guarnição (João, 01/01/2027, 0.19). Forte com 100% de avaria vira ruína e pode ser reerguido.
- A torre de vigia evolui com o tempo: arqueiros, mosqueteiros, atiradores, metralhadoras, posto de vigilância. Ela não perde mais a função com a idade.

### 01/01/2027, versão 0.20
- **Viaduto de avenida**, a partir de 1940: a avenida passa por cima do cruzamento, e a rua e as faixas de acesso ficam embaixo. Escolhe-se na ficha da avenida. Não convive com corredor de bonde ou ônibus.
- **Passeio público** tem desenho próprio: gradil, portão, coreto, lago com ponte, palmeiras.
- **Lampião a óleo** de madeira e **poste a gás** de ferro são diferentes.

### Ruas arborizadas, galeria, abertura e instalador (1º de janeiro de 2027, 0.21)
João: "Segue com tudo". Faixa de grama entre a pista e a calçada nas ruas arborizadas; galeria com todas as construções em 3D; animação de abertura de 1500 a 2030; instalador para Windows e Mac.
Árvores de avenida e de calçada nunca são amarelas: "Variar na mata ok, mas nas avenidas queria que fossem verdes". E "o ideal é que seja uma árvore ornamental, podada", com sorteio do formato por rua.

Atualizações: João pediu que venham como atualização, sem apagar pastas. Cada versão sai também em um arquivo pequeno (`.mzu`), aberto dentro do jogo.

### Comparação com Cities: Skylines II (proposta, ainda sem aprovação)
João mandou duas capturas e pediu onde o nosso é pior, sem refazer nada. Ordem proposta: luz e cores; lotes completos; ruas (faixas, setas, desgaste, carros parados); arbustos; telhados e vidros. Só começa com a aprovação dele e com prévia.

### Pedidos de 2 de janeiro de 2027
- Luz e lotes completos: aprovado começar. Lote completo só em construção de 1780 em diante.
- Barco de pesca só vai a cardume depois do cais de pescadores; casinha de colono só tem canoa pequena, na margem.
- Construção do começo da colônia tem de parecer do começo; o cais de pescadores melhora junto com a cidade.
- Grupo novo de construções, Logística: do rancho de mulas ao galpão logístico.
- Construções espontâneas e vendas com identidade: pescador, lavrador, artesão; bar, armarinho, loja de comida.
- Depois de escolher o tipo de via, o menu some.
- Escola não tem raio de ação: tem vagas. Cerca de 20% da população está sempre em idade escolar.

## 02/01/2027: pedidos da versão 0.23

- Escola não tem raio de ação: vale a quantidade de vagas. Cerca de 20% da cidade está sempre em idade escolar.
- Grupo de construções Logística, com o que ajuda a transportar carga, da casa de mulas ao galpão logístico.
- Cada venda tem de parecer o que vende: bar, armarinho, comida e os outros ramos.
- Lotes completos só em construções a partir de 1780. Saem como opção desligada até o João ver a prévia e aprovar.

## 02/01/2027: empregos e população (em conversa, ainda não ligado)

- Vagas de um lado, trabalhadores do outro. Faltando gente, prédio público fica vazio e fazenda não cresce. Faltando vaga, há desemprego: renda menor e mais crime.
- Havendo procura, quem não acha emprego abre negócio próprio. Empreender não exige estudo.
- O ofício decide a renda: mina e madeira pagam menos que o governo.
- A tropa tira gente do trabalho, sempre: é obrigatório. Recebe soldo.
- População dividida em analfabetos, básico e avançado. Vagas de governo (níveis 4 e 5 de salário) exigem estudo.
- Partidas salvas antigas podem deixar de servir, se for preciso.
- Já feito na 0.23: só os indicadores de moradia e de trabalho, sem efeito na partida (`regras/trabalho.js`).
- Cartões da bandeja simplificados: desenho pequeno, nome e preço; o resto fica na dica.

## 02/01/2027, 11:29: aprovações para a 0.24

- Lotes completos aprovados: passam a vir ligados.
- Falta de gente: o salário decide onde cada um trabalha, e o jogador marca prédios com prioridade.
- No começo, alguns letrados chegam de navio.
- Quem tem mais estudo aceita trabalho inferior quando não há vaga adequada.
- Letrados podem ser trazidos pela alfândega, a custo alto, e ficam insatisfeitos com facilidade se as condições mínimas não são atendidas.
- Quem chega de navio tem nível baixo ou médio, na proporção do ano do jogo.

## O que falta em relação ao plano
- Etapa 6: cidades na nuvem e certificado da Apple (só se for distribuir).
- Provas nos computadores: RTX 3080 (nunca aberto no Windows), M5, e uma partida longa jogada por João.

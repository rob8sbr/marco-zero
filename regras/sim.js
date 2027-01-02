// Cópia de cidade-viva-3d, versão 25b030a. Mudança do Marco Zero: b.hs marca prédio histórico, que os anos não trocam.
// Motor da cidade. Um trimestre (tick) tem 12 semanas (passos); a tela avança uma semana por vez. Todo o estado fica em S (JSON puro).
// O tamanho do mapa é da partida: cidades novas usam 256 por 176; as antigas continuam com o tamanho em que nasceram.
let W = 256, H = 176, N = W * H; const START = 1750, aoMudar = []; // START vale para partidas sem ano próprio (S.ini)
function tamanho(w, h) { if (w === W && h === H) return; W = w; H = h; N = w * h; G = new Float64Array(N); FROM = new Int32Array(N); SEEN = new Int32Array(N); stamp = 0; aoMudar.forEach(f => f()); }
const T = { MAR: 0, RIO: 1, CHAO: 2, MORRO: 3, SERRA: 4 };
const R = { NADA: 0, TRILHA: 1, INFORMAL: 2, TERRA: 3, CALCADA: 4, ASFALTO: 5 }, ASFALTO = 1925; // antes disso, rua boa é de pedra
const Z = { NADA: 0, MORADIA: 1, COMERCIO: 2, LAVOURA: 3, MATA: 4, OFICIO: 6, CEMITERIO: 7, LIXO: 8 }; // 5 é reservado ao replantio na tela

// Construções públicas: custo, manutenção por trimestre, raio de alcance, era em que surgem
// 'de' é o ano em que surge; 'ate' é o ano em que fica obsoleta e começa a virar patrimônio; 'suc' é no que pode ser convertida
const PUB = {
  madeireira: { req: [], pop: 0, m: 2, n: 'Madeireira', cat: 'ini', c: 60, up: .6, r: 5, era: 1, d: 'Corta e serra a madeira da mata em volta. Sem madeira, as obras quase param' },
  poco: { req: [], pop: 0, m: 2, n: 'Poço', cat: 'base', c: 24, up: .2, r: 5, era: 1, d: 'Água do lençol freático para as casas em volta. Só dá para abrir onde há água no subsolo' },
  chafariz: { req: [], pop: 0, m: 4, n: 'Chafariz', cat: 'base', c: 80, up: 1, r: 8, era: 1, de: 1532, d: 'Água limpa para as casas em volta' },
  capela: { req: [], pop: 0, m: 12, n: 'Capela', cat: 'tem', c: 150, up: 1, r: 13, era: 1, de: 1532, d: 'Atende a fé dos moradores' },
  feira: { req: ['chafariz'], pop: 60, m: 5, n: 'Feira', cat: 'base', c: 160, up: 1, r: 0, era: 1, de: 1532, d: 'Melhora o alimento e rende taxas' },
  jardim: { req: ['feira'], pop: 0, m: 4, n: 'Jardim público', cat: 'par', c: 90, up: 1, r: 7, era: 1, de: 1749, d: 'Área verde no meio da cidade' },
  camara: { req: ['capela'], pop: 110, m: 14, n: 'Câmara', cat: 'gov', c: 260, up: 4, r: 0, era: 1, de: 1532, max: 2, d: 'Regularizar ocupações custa 15% menos, e as leis saem mais rápido' },
  porto: { req: ['feira', 'camara'], pop: 0, m: 18, n: 'Porto', cat: 'base', c: 480, up: 5, r: 0, era: 1, de: 1532, max: 1, d: 'Comércio de fora. Só à beira-mar' },
  fluvial: { req: ['feira'], pop: 0, m: 9, n: 'Porto fluvial', cat: 'base', c: 210, up: 2, r: 0, era: 1, de: 1532, max: 3, d: 'Comércio pelo rio. Rio fundo recebe barcos médios, com mais carga; no mais raso, só pequenos' },
  lampiao: { via: 1, req: ['camara'], pop: 0, m: 6, n: 'Lampiões', cat: 'base', c: 190, up: 3, r: 9, era: 2, d: 'Iluminação pública a óleo e gás' },
  rede: { via: 1, req: ['chafariz', 'camara'], pop: 0, m: 6, n: 'Rede de esgoto', cat: 'base', c: 190, up: 3, r: 3, era: 2, d: 'Canos sob as ruas levam o esgoto a um destino' },
  encan: { via: 1, req: ['chafariz', 'camara'], pop: 0, m: 6, n: 'Rede de água', cat: 'base', c: 190, up: 3, r: 3, era: 2, de: 1861, d: 'Canos sob as ruas levam água até dentro de casa' },
  captacao: { req: ['encan'], pop: 0, m: 7, n: 'Casa de bombas', cat: 'base', c: 230, up: 3, r: 0, era: 2, de: 1861, ag: 2500, d: 'Tira do rio água para 2.500 pessoas. Fica a até 5 quadras de um rio ou lagoa e a até 4 de um cano. Com o rio sujo, rende menos' },
  fossa: { req: ['chafariz'], pop: 0, m: 3, n: 'Fossa', cat: 'base', c: 45, up: .5, r: 0, era: 1, de: 1700, cx: 150, d: 'Recebe o esgoto de 150 pessoas. Atende as casas a até 4 quadras mesmo sem canos' },
  sumidouro: { req: ['rede'], pop: 0, m: 8, n: 'Sumidouro', cat: 'base', c: 210, up: 2, r: 0, era: 2, de: 1700, cx: 1500, d: 'Filtra no solo o esgoto de 1.500 pessoas. Fica a até 4 quadras de um cano da rede' },
  esgoto: { req: ['rede'], pop: 0, m: 16, n: 'Estação de tratamento de esgoto', cat: 'base', c: 620, up: 7, r: 0, era: 2, de: 1890, cx: 12000, d: 'Trata o esgoto de 12 mil pessoas. Fica a até 4 quadras de um cano da rede' },
  estacao: { req: ['feira', 'camara'], pop: 0, m: 24, n: 'Estação de trem', cat: 'base', c: 1500, up: 14, r: 0, era: 2, de: 1852, max: 1, d: 'Traz a ferrovia, gente e fábricas' },
  caca: { req: [], pop: 0, m: 2, n: 'Cabana de caça', cat: 'ini', c: 45, up: .5, r: 7, era: 1, ate: 1934, d: 'Caçadores trazem carne da mata e espantam onças e queixadas. Rende mais com mata grande e poucas cabanas por perto' },
  pesca: { req: [], pop: 0, m: 5, n: 'Cais de pescadores', cat: 'base', c: 70, up: 1, r: 0, era: 1, d: 'Traz peixe do mar ou de rio navegável para a mesa da cidade. O mar rende mais. Muitos cais juntos esgotam o pesqueiro' },
  torre: { req: [], pop: 0, m: 8, n: 'Torre de vigia', cat: 'seg', c: 85, up: 1, r: 9, era: 1, de: 1532, d: 'Avisa de ataques e protege o entorno. Evolui com o tempo: arqueiros, mosqueteiros, atiradores, metralhadoras e posto de vigilância' },
  guarda: { req: ['torre'], pop: 0, m: 8, n: 'Casa da guarda', cat: 'seg', c: 140, up: 3, r: 14, era: 1, de: 1549, ate: 1845, suc: ['delegacia'], d: 'Ronda a pé; inibe ocupar área preservada' },
  fortaleza: { req: ['guarda', 'camara'], pop: 0, m: 30, n: 'Castelo-fortaleza', cat: 'def', c: 360, up: 5, r: 17, era: 1, de: 1549, ate: 1840, max: 2, suc: ['quartel', 'prisao'], d: 'A maior defesa contra corsários' },
  quartel: { req: ['guarda'], pop: 0, m: 16, n: 'Quartel', cat: 'seg', c: 460, up: 7, r: 20, era: 1, de: 1765, max: 3, d: 'Tropa permanente: espanta feras, corsários e ataques numa área grande' },
  delegacia: { req: ['guarda', 'camara'], pop: 0, m: 8, n: 'Delegacia', cat: 'seg', c: 230, up: 4, r: 14, era: 1, de: 1841, d: 'Polícia de bairro contra roubos' },
  prisao: { req: ['delegacia'], pop: 0, m: 24, n: 'Prisão', cat: 'seg', c: 420, up: 7, r: 0, era: 1, de: 1850, max: 2, d: 'Completa a segurança acima de 2.500 moradores' },
  bombeiros: { req: ['chafariz'], pop: 0, m: 5, n: 'Brigada de baldes', cat: 'seg', c: 90, up: 1.5, r: 10, era: 1, de: 1700, d: 'Apaga incêndios antes que se espalhem' },
  alquimista: { req: [], pop: 0, m: 4, n: 'Casa do alquimista', cat: 'sau', c: 40, up: .5, r: 6, era: 1, de: 1700, ate: 1800, suc: ['botica'], d: 'Remédio barato e duvidoso. Às vezes, explode' },
  botica: { req: ['feira'], pop: 0, m: 5, n: 'Botica', cat: 'sau', c: 75, up: 1, r: 9, era: 1, de: 1549, ate: 1855, suc: ['clinica'], d: 'O boticário prepara remédios de ervas' },
  hospital: { req: ['botica', 'capela'], pop: 0, m: 18, n: 'Santa Casa', cat: 'sau', c: 420, up: 6, r: 16, era: 1, de: 1790, d: 'Hospital de caridade; epidemias matam menos' },
  faculdade: { req: ['hospital', 'camara'], pop: 0, m: 24, n: 'Faculdade de medicina', cat: 'sau', c: 700, up: 9, r: 0, era: 1, de: 1832, max: 1, d: 'Centro médico: amplia o alcance de toda a saúde' },
  clinica: { req: ['hospital'], pop: 0, m: 10, n: 'Policlínica', cat: 'sau', c: 260, up: 4, r: 13, era: 1, de: 1850, d: 'Médicos perto de casa' },
  pesquisa: { req: ['faculdade', 'clinica'], pop: 0, m: 24, n: 'Instituto de pesquisa', cat: 'sau', c: 900, up: 12, r: 0, era: 1, de: 1885, max: 1, d: 'Soros e vacinas: epidemias caem a um terço' },
  ermida: { req: [], pop: 0, m: 4, n: 'Ermida', cat: 'tem', c: 45, up: .4, r: 7, era: 1, d: 'Templo pequeno, para um arraial ou beira de estrada' },
  igreja: { req: ['capela', 'camara'], pop: 250, m: 22, n: 'Igreja paroquial', cat: 'tem', c: 380, up: 2.5, r: 19, era: 1, de: 1549, d: 'Duas torres e nave larga: atende vários bairros' },
  convento: { req: ['capela', 'camara'], pop: 300, m: 28, n: 'Convento', cat: 'tem', c: 520, up: 3, r: 14, era: 1, de: 1549, max: 3, d: 'Claustro e capela. Atende a fé e também ensina a ler' },
  catedral: { req: ['igreja'], pop: 1200, m: 48, n: 'Catedral', cat: 'tem', c: 1600, up: 8, r: 30, era: 1, de: 1780, max: 1, d: 'O maior templo da região. Alcança quase a cidade toda e aumenta o apoio' },
  pracinha: { req: [], pop: 60, m: 2, n: 'Pracinha', cat: 'par', c: 35, up: .3, r: 4, era: 1, de: 1600, d: 'Bancos e sombra na esquina' },
  horto: { req: ['jardim', 'camara'], pop: 0, m: 14, n: 'Horto botânico', cat: 'par', c: 320, up: 3, r: 12, era: 1, de: 1808, max: 2, d: 'Palmeiras, estufa e ervas: área verde que também melhora a saúde' },
  parque: { req: ['jardim'], pop: 700, m: 14, n: 'Parque municipal', cat: 'par', c: 480, up: 4, r: 17, era: 2, de: 1850, d: 'Lago, alamedas e gramado para bairros inteiros' },
  campo: { req: ['jardim'], pop: 0, m: 6, n: 'Campo de esportes', cat: 'par', c: 210, up: 2, r: 11, era: 2, de: 1895, d: 'Futebol e arquibancada: conta como área verde e lazer' },
  bosque: { req: ['parque'], pop: 2000, m: 18, n: 'Bosque da cidade', cat: 'par', c: 760, up: 5, r: 23, era: 2, de: 1880, max: 3, d: 'Mata, trilhas e mirante. O maior parque da cidade' },
  cartorio: { req: ['camara'], pop: 0, m: 6, n: 'Cartório', cat: 'gov', c: 130, up: 1.5, r: 0, era: 1, de: 1600, max: 1, d: 'Registra terrenos: regularizar ocupações custa mais 12% a menos' },
  tesouro: { req: ['camara'], pop: 200, m: 12, n: 'Casa dos contos', cat: 'gov', c: 280, up: 3, r: 0, era: 1, de: 1700, max: 1, d: 'Cobra melhor: impostos de moradia e comércio rendem 8% mais' },
  correio: { req: ['camara'], pop: 0, m: 8, n: 'Correio', cat: 'gov', c: 150, up: 2, r: 0, era: 1, de: 1798, max: 2, d: 'Cartas e encomendas: o comércio rende 5% mais' },
  alfandega: { req: ['porto'], pop: 0, m: 14, n: 'Alfândega', cat: 'gov', c: 420, up: 4, r: 0, era: 1, de: 1549, max: 1, d: 'Cabe 25% mais comércio nos portos, e abre políticas para atrair moradores de fora' },
  forum: { req: ['cartorio'], pop: 800, m: 18, n: 'Fórum', cat: 'gov', c: 480, up: 5, r: 0, era: 1, de: 1828, max: 1, d: 'Justiça mais perto: melhora a segurança e o apoio' },
  secretaria: { req: ['camara'], pop: 600, m: 12, n: 'Secretaria de obras', cat: 'gov', c: 340, up: 4, r: 0, era: 1, de: 1830, max: 1, d: 'Engenheiros da cidade: todas as obras andam 20% mais rápido' },
  palacio: { req: ['tesouro', 'forum'], pop: 1500, m: 36, n: 'Palácio do governo', cat: 'gov', c: 1500, up: 10, r: 0, era: 1, de: 1835, max: 1, d: 'Sede do poder: aumenta o apoio e encurta o prazo das leis' },
  centro: { req: ['secretaria', 'palacio'], pop: 0, m: 24, n: 'Centro administrativo', cat: 'gov', c: 1400, up: 8, r: 0, era: 2, de: 1930, max: 1, d: 'Repartições num só prédio: gasto com funcionários cai 15%' },
  escola: { req: ['camara'], pop: 0, m: 8, n: 'Escola', cat: 'edu', c: 120, up: 2, r: 0, era: 1, de: 1772, d: 'Primeiras letras. Vale pelas vagas: atende alunos de toda a cidade' },
  liceu: { req: ['escola'], pop: 700, m: 16, n: 'Liceu', cat: 'edu', c: 430, up: 5, r: 0, era: 1, de: 1838, d: 'Ensino secundário, com quase três vezes as vagas de uma escola' },
  universidade: { req: ['liceu', 'faculdade'], pop: 0, m: 36, n: 'Universidade', cat: 'edu', c: 1600, up: 14, r: 0, era: 2, de: 1912, max: 2, d: 'Campus inteiro: educa a cidade e rende mais indústria' },
  teatro: { req: ['feira', 'camara'], pop: 400, m: 16, n: 'Teatro', cat: 'edu', c: 450, up: 4, r: 18, era: 1, de: 1795, d: 'Óperas e comédias. Atende a cultura de vários bairros' },
  biblioteca: { req: ['escola'], pop: 0, m: 10, n: 'Biblioteca', cat: 'edu', c: 260, up: 3, r: 14, era: 1, de: 1810, d: 'Leitura pública: atende a cultura' },
  museu: { req: ['biblioteca'], pop: 900, m: 18, n: 'Museu', cat: 'edu', c: 520, up: 4, r: 18, era: 1, de: 1818, max: 3, d: 'Guarda a memória da cidade e atende a cultura' },
  cinema: { req: ['teatro'], pop: 0, m: 8, n: 'Cinema', cat: 'edu', c: 250, up: 2, r: 13, era: 2, de: 1908, d: 'Diversão barata de bairro' },
  fazenda: { req: [], pop: 0, m: 5, n: 'Sede da fazenda', cat: 'rur', c: 90, up: 1, r: 0, era: 1, de: 1532, d: 'Fica colada a uma área de lavoura e organiza a terra: mantimentos, milho, cana, café ou pasto para vacas. Sem sede, a lavoura só dá alimento, e menos' },
  engenho: { req: ['feira'], pop: 0, m: 10, n: 'Engenho', cat: 'rur', c: 210, up: 2.5, r: 9, era: 1, de: 1532, d: 'Moenda, casa de farinha e carros de boi: as lavouras em volta rendem 20% mais, e a cana das fazendas vira açúcar' },
  acude: { req: ['chafariz'], pop: 0, m: 9, n: 'Açude', cat: 'rur', c: 170, up: 1, r: 10, era: 1, de: 1600, d: 'Guarda a água da chuva: na seca, as lavouras em volta perdem bem menos. Também segura parte das enchentes' },
  armazem: { req: ['feira'], pop: 0, m: 6, n: 'Armazém', cat: 'est', c: 160, up: 1.6, r: 0, era: 1, de: 1532, d: 'Guarda de tudo um pouco: madeira, pedra, tijolo, metais, tecidos e comida. Perto do porto ou da estação, faz a carga sair mais cheia' },
  silo: { req: ['celeiro'], pop: 0, m: 8, n: 'Silos', cat: 'est', c: 280, up: 2, r: 0, era: 2, de: 1890, max: 4, d: 'Guardam comida para mais 900 pessoas por um trimestre inteiro' },
  defesac: { req: ['secretaria'], pop: 3000, m: 10, n: 'Defesa civil', cat: 'agu', c: 520, up: 6, r: 0, era: 2, de: 1943, max: 1, d: 'Alertas e resgate: desastres matam 60% menos e o prejuízo cai pela metade' },
  lavadouro: { req: ['chafariz'], pop: 0, m: 4, n: 'Lavadouro público', cat: 'urb', c: 55, up: .5, r: 5, era: 1, de: 1600, d: 'Tanques com água corrente para as casas em volta' },
  celeiro: { req: ['feira'], pop: 0, m: 6, n: 'Celeiro público', cat: 'est', c: 110, up: 1, r: 0, era: 1, de: 1532, max: 4, d: 'Guarda comida de sobra para a seca: mais 250 de estoque' },
  matadouro: { req: ['feira', 'camara'], pop: 300, m: 10, n: 'Matadouro municipal', cat: 'urb', c: 240, up: 3, r: 0, era: 1, de: 1800, max: 2, d: 'Carne inspecionada: as roças alimentam 8% mais gente' },
  reservat: { req: ['encan'], pop: 0, m: 14, n: 'Reservatório de água', cat: 'base', c: 540, up: 5, r: 0, era: 2, de: 1861, ag: 7000, d: 'Junta água das nascentes para 7 mil pessoas. Fica a até 4 quadras de um cano da rede de água' },
  eta: { req: ['encan'], pop: 0, m: 16, n: 'Estação de tratamento de água', cat: 'base', c: 900, up: 9, r: 0, era: 2, de: 1905, ag: 20000, d: 'Filtra água para 20 mil pessoas, mesmo que o rio esteja sujo. Fica a até 4 quadras de um cano da rede de água' },
  aeroporto: { req: ['estacao', 'usina'], pop: 3000, m: 18, n: 'Campo de aviação', cat: 'base', c: 1100, up: 9, r: 0, era: 2, de: 1927, max: 2, d: 'Pista e hangar: traz gente de longe e leva carga leve' },
  prefeitura: { req: ['camara'], pop: 500, m: 16, n: 'Prefeitura', cat: 'gov', c: 420, up: 4, r: 0, era: 1, de: 1835, max: 1, d: 'Sede do governo da cidade. Mostra o resumo de tudo e abre políticas de urbanismo, limpeza e saúde' },
  minind: { req: ['secretaria'], pop: 1200, m: 18, n: 'Ministério da Indústria', cat: 'gov', c: 620, up: 5, r: 0, era: 2, de: 1860, max: 1, d: 'Abre políticas para fábricas, oficinas e minas' },
  mincom: { req: ['tesouro'], pop: 1200, m: 18, n: 'Ministério do Comércio', cat: 'gov', c: 620, up: 5, r: 0, era: 2, de: 1860, max: 1, d: 'Abre políticas para lojas, preços e exportação' },
  bondes: { req: ['estacao'], pop: 1500, m: 18, n: 'Garagem de bondes', cat: 'urb', c: 600, up: 7, r: 0, era: 2, de: 1872, max: 3, d: 'Bondes nas ruas: a circulação melhora em toda a cidade' },
  coleta: { req: ['camara'], pop: 0, m: 5, n: 'Posto de limpeza', cat: 'urb', c: 160, up: 2.5, r: 15, era: 2, de: 1876, d: 'Garis e carroças: melhora a limpeza do entorno' },
  usina: { req: ['lampiao', 'estacao'], pop: 0, m: 20, n: 'Usina elétrica', cat: 'urb', c: 900, up: 9, r: 30, era: 2, de: 1895, max: 3, d: 'Luz elétrica para bairros inteiros' },
  telefone: { req: ['correio'], pop: 2000, m: 10, n: 'Central telefônica', cat: 'urb', c: 280, up: 3, r: 0, era: 2, de: 1895, max: 2, d: 'Negócios mais rápidos: o comércio rende 6% mais' },
  // Da metrópole (1950) à cidade conectada (2030)
  // Fortes e fortalezas: em terra e na costa
  forte: { req: [], pop: 40, m: 12, n: 'Forte', cat: 'def', c: 230, up: 3, r: 13, era: 1, de: 1550, ate: 1900, max: 4, suc: ['museu', 'quartel'], d: 'Quatro pontas de pedra com canhões e dez soldados. Atira em quem chega por terra' },
  fortemar: { req: [], pop: 40, m: 12, n: 'Forte costeiro', cat: 'def', c: 250, up: 3, r: 13, era: 1, de: 1550, ate: 1905, max: 4, suc: ['museu'], d: 'Canhões virados para a água: enfraquece navios inimigos antes do desembarque' },
  fronteira: { req: ['guarda'], pop: 300, m: 30, n: 'Fortaleza de fronteira', cat: 'def', c: 760, up: 8, r: 21, era: 1, de: 1640, ate: 1915, max: 2, suc: ['museu', 'quartel'], d: 'Cinco baluartes, fosso e duas tropas de dezoito homens: a maior defesa em terra' },
  barra: { req: ['fortemar'], pop: 300, m: 32, n: 'Fortaleza da barra', cat: 'def', c: 820, up: 8, r: 21, era: 1, de: 1650, ate: 1955, max: 2, suc: ['museu'], d: 'Guarda a entrada do porto com duas linhas de canhões e um farol. Uma esquadra perde boa parte da força ao passar por ela' },
  // Os primeiros séculos: só em partidas que começam em 1500 (col)
  feitoria: { req: [], pop: 0, m: 3, n: 'Feitoria', cat: 'ini', c: 60, up: .6, r: 9, era: 1, col: 1, ate: 1590, max: 3, d: 'Junta pau-brasil para a frota do reino. Rende muito mais com aldeias que troquem com a cidade' },
  casaforte: { req: [], pop: 0, m: 4, n: 'Casa-forte', cat: 'ini', c: 75, up: .8, r: 9, era: 1, col: 1, ate: 1700, suc: ['guarda'], d: 'Pedra, paliçada e dois canhões pequenos: protege as casas em volta e ajuda contra corsários' },
  farinha: { req: [], pop: 0, m: 3, n: 'Casa de farinha', cat: 'ini', c: 45, up: .4, r: 0, era: 1, col: 1, ate: 1850, d: 'Mandioca ralada, prensada e torrada: cada casa faz doze roças renderem 20% mais' },
  donatario: { req: ['camara'], pop: 0, m: 14, n: 'Casa do donatário', cat: 'gov', c: 240, up: 2, r: 0, era: 1, col: 1, de: 1534, ate: 1759, max: 1, d: 'O dono da capitania mora aqui: tributo 20% menor e mais apoio' },
  colegio: { req: ['capela'], pop: 60, m: 16, n: 'Colégio dos padres', cat: 'edu', c: 260, up: 2.4, r: 0, era: 1, col: 1, de: 1554, ate: 1759, max: 2, d: 'Ensina a ler, com 90 vagas, atende a fé e melhora aos poucos a relação com as aldeias' },
  estaleiro: { req: ['camara'], pop: 0, m: 10, n: 'Estaleiro', cat: 'base', c: 220, up: 2, r: 0, era: 1, col: 1, de: 1560, ate: 1845, max: 2, d: 'Constrói e conserta navios: a frota leva mais carga, e canoas saem pela metade do preço' },
  bateria: { req: ['camara'], pop: 0, m: 6, n: 'Bateria costeira', cat: 'def', c: 170, up: 2, r: 9, era: 1, col: 1, de: 1560, ate: 1840, max: 5, d: 'Canhões virados para o mar: a melhor defesa barata contra corsários' },
  mulas: { req: [], pop: 0, m: 3, n: 'Casa de mulas', cat: 'log', c: 45, up: .4, r: 0, era: 1, de: 1535, ate: 1880, max: 4, d: 'Estrebaria com mulas de carga: busca a colheita e a madeira mais longe, e menos se perde no caminho' },
  rancho: { req: ['feira'], pop: 0, m: 4, n: 'Rancho de tropeiros', cat: 'log', c: 90, up: .8, r: 0, era: 1, col: 1, de: 1650, ate: 1870, max: 3, d: 'Pouso e pasto para as mulas: tropeiros trazem o dobro e cobram 20% menos. As mulas também levam a carga da cidade' },
  cocheira: { req: ['feira'], pop: 0, m: 5, n: 'Casa de carros de boi', cat: 'log', c: 130, up: 1.1, r: 0, era: 1, de: 1600, ate: 1930, max: 5, d: 'Carros de boi levam muito mais do que as mulas e trazem carga de mais longe' },
  patiocg: { req: ['estacao'], pop: 0, m: 8, n: 'Pátio de cargas', cat: 'log', c: 620, up: 4, r: 0, era: 2, de: 1872, max: 3, d: 'Desvios, plataforma e guindaste: vagões recolhem a produção, e os trens partem com 20% mais carga' },
  garagem: { req: [], pop: 1500, m: 6, n: 'Garagem de caminhões', cat: 'log', c: 480, up: 3.4, r: 0, era: 2, de: 1925, max: 6, d: 'Frota de caminhões com oficina e bomba de gasolina. Alcança as roças mais distantes' },
  galpaolog: { req: [], pop: 8000, m: 8, n: 'Galpão logístico', cat: 'log', c: 1900, up: 9, r: 0, era: 2, de: 1986, max: 5, d: 'Recebe, separa e despacha por docas de caminhão. Também guarda de tudo, e navios e trens partem mais cheios' },
  curral: { req: [], pop: 0, m: 2, n: 'Curral', cat: 'rur', c: 40, up: .4, r: 0, era: 1, max: 12, d: 'Galinhas, porcos ou cabras: toque nele para escolher a criação' } /* b.hs: existe desde o começo */,
  fundicao: { req: ['tesouro'], pop: 0, m: 12, n: 'Casa de fundição', cat: 'gov', c: 320, up: 3, r: 0, era: 1, col: 1, de: 1720, ate: 1833, max: 1, d: 'Todo ouro vira barra marcada: as lavras pagam 40% mais imposto' },
  conjunto: { req: ['secretaria'], pop: 2500, m: 16, n: 'Conjunto habitacional', cat: 'cid', c: 1200, up: 6, r: 0, era: 2, de: 1964, max: 12, d: 'Casa própria para 600 pessoas. Recebe primeiro quem vive sem licença, e o terreno ocupado volta a ficar livre' },
  terminal: { req: [], pop: 3000, m: 8, n: 'Terminal de ônibus', cat: 'cid', c: 700, up: 9, r: 0, era: 2, de: 1954, max: 6, d: 'Leva 6 mil pessoas que iriam de carro. Quanto mais terminais, menos engarrafamento' },
  viaduto: { req: [], pop: 5000, m: 14, n: 'Viaduto', cat: 'cid', c: 1100, up: 3, r: 0, era: 2, de: 1950, max: 8, d: 'Tira cruzamentos do caminho: abre espaço para mais 700 carros. Não resolve sozinho' },
  metro: { req: ['usina'], pop: 7000, m: 30, n: 'Estação de metrô', cat: 'cid', c: 1500, up: 14, r: 0, era: 2, de: 1974, max: 12, d: 'Cada estação leva 7 mil pessoas, mas só a partir da segunda: uma estação sozinha quase não ajuda' },
  shopping: { req: [], pop: 4000, m: 14, n: 'Shopping', cat: 'cid', c: 1000, up: 2, r: 13, era: 2, de: 1966, max: 4, d: 'Muito imposto e lazer para o bairro. As lojas de rua vendem 4% menos por shopping' },
  edificio: { req: ['usina'], pop: 4000, m: 18, n: 'Torre de escritórios', cat: 'cid', c: 900, up: 1, r: 0, era: 2, de: 1956, max: 10, d: 'Empresas de serviço pagam bom imposto, e trazem mais carros para a rua' },
  estadio: { req: ['campo'], pop: 4000, m: 24, n: 'Estádio', cat: 'cid', c: 1700, up: 8, r: 40, era: 2, de: 1950, max: 2, d: 'Domingo de futebol: lazer para meia cidade e mais apoio' },
  tvtorre: { req: ['telefone'], pop: 2500, m: 12, n: 'Torre de TV', cat: 'cid', c: 800, up: 4, r: 60, era: 2, de: 1950, max: 1, d: 'Notícia e novela em casa: atende o lazer de longe e aproxima governo e povo' },
  subest: { req: ['usina'], pop: 0, m: 10, n: 'Subestação elétrica', cat: 'cid', c: 850, up: 5, r: 0, era: 2, de: 1963, max: 6, d: 'Liga a cidade à rede nacional: energia para mais 18 mil pessoas. Vem de hidrelétricas e sofre em anos de seca' },
  recicla: { req: ['coleta'], pop: 3000, m: 10, n: 'Central de reciclagem', cat: 'cid', c: 650, up: 6, r: 0, era: 2, de: 1989, max: 3, d: 'Um quarto do lixo deixa de ir para o aterro' },
  regional: { req: ['hospital'], pop: 5000, m: 28, n: 'Hospital regional', cat: 'cid', c: 1900, up: 20, r: 34, era: 2, de: 1990, max: 3, d: 'Atendimento público para bairros inteiros. Cuida bem de uma cidade que envelhece' },
  parquelin: { req: ['parque'], pop: 0, m: 12, n: 'Parque linear', cat: 'cid', c: 700, up: 3, r: 14, era: 2, de: 1992, max: 6, d: 'Verde ao longo de um córrego: refresca os bairros e segura parte da enchente' },
  polotec: { req: ['universidade'], pop: 5000, m: 20, n: 'Polo de tecnologia', cat: 'cid', c: 1700, up: 8, r: 0, era: 2, de: 2000, max: 3, d: 'Empresas de programação ao lado da universidade: a maior renda da cidade moderna' },
  eolico: { req: ['subest'], pop: 0, m: 12, n: 'Parque eólico', cat: 'cid', c: 1700, up: 3, r: 0, era: 2, de: 2006, max: 4, d: 'Vento vira energia para 12 mil pessoas, com ou sem chuva' },
  bici: { req: [], pop: 0, m: 2, n: 'Estação de bicicletas', cat: 'cid', c: 90, up: .8, r: 0, era: 2, de: 2011, max: 16, d: 'Bicicletas e ciclofaixa: 800 viagens curtas sem carro' },
  solar: { req: ['subest'], pop: 0, m: 8, n: 'Usina solar', cat: 'cid', c: 1300, up: 2, r: 0, era: 2, de: 2011, max: 4, d: 'Painéis ao sol: energia para 9 mil pessoas, com ou sem chuva' },
  vlt: { req: ['usina'], pop: 7000, m: 20, n: 'Garagem do VLT', cat: 'cid', c: 1500, up: 11, r: 0, era: 2, de: 2016, max: 3, d: 'O bonde volta, silencioso e com piso baixo: leva 6 mil pessoas' },
  posto: { req: ['delegacia'], pop: 0, m: 4, n: 'Posto policial', cat: 'seg', c: 95, up: 1.5, r: 8, era: 2, de: 1870, d: 'Guarda de esquina, barata e de alcance curto' },
  asilo: { req: ['hospital'], pop: 0, m: 12, n: 'Asilo e orfanato', cat: 'sau', c: 220, up: 3, r: 0, era: 1, de: 1795, max: 2, d: 'Abriga velhos e crianças sem família: aumenta o apoio' },
  maternidade: { req: ['hospital', 'clinica'], pop: 0, m: 14, n: 'Maternidade', cat: 'sau', c: 440, up: 6, r: 17, era: 2, de: 1904, d: 'Partos seguros: atende a saúde e a cidade cresce mais' }
};
const CAT = { ini: 'Primeiros passos', base: 'Cidade', tem: 'Templos', par: 'Parques', gov: 'Governo', edu: 'Ensino e cultura', urb: 'Serviços', rur: 'Campo', est: 'Estoques', log: 'Logística', agu: 'Cheias e secas', seg: 'Segurança', sau: 'Saúde', cid: 'Metrópole', def: 'Fortes' };
const INI = ['feitoria', 'casaforte', 'farinha', 'madeireira', 'torre', 'poco', 'chafariz', 'pesca', 'ermida']; // o mínimo para um povoado, à mão desde a fundação
// Famílias: construções que atendem à mesma necessidade
const FE = ['ermida', 'capela', 'igreja', 'convento', 'catedral', 'colegio'], SEG = ['forte', 'fronteira', 'fortemar', 'barra', 'casaforte', 'bateria', 'torre', 'guarda', 'fortaleza', 'quartel', 'delegacia', 'posto'], SAU = ['alquimista', 'botica', 'hospital', 'clinica', 'maternidade', 'regional'], VERDE = ['pracinha', 'jardim', 'horto', 'parque', 'campo', 'bosque', 'parquelin'], AGUA = ['poco', 'chafariz', 'lavadouro'], LUZ = ['lampiao', 'usina'], EDU = ['escola', 'liceu', 'universidade', 'convento', 'colegio'], CULT = ['teatro', 'biblioteca', 'museu', 'cinema', 'campo', 'estadio', 'shopping', 'tvtorre'];
const ENSINO = 1827, CULTURA = 1850; // anos em que o povo passa a cobrar escola e cultura
// Evoluções: a mesma construção sobe de nível no lugar. 'vel' = o serviço antigo perde alcance se não for modernizado
const MOD = {
  cocheira: { de: 1835, mais: 20, req: [], pop: 800, m: 5, up: 1.6, n: 'Cocheira de carroças', c: 260, d: 'Parelhas de cavalos e carroças de rodas altas: o dobro da carga' },
  garagem: { de: 1972, req: [], pop: 9000, m: 6, up: 1.9, n: 'Transportadora', c: 1100, d: 'Carretas, docas e pátio de manobra: quase três vezes a carga' },
  galpaolog: { de: 2014, req: [], pop: 20000, m: 8, up: 1.6, n: 'Centro logístico automatizado', c: 3400, d: 'Esteiras, robôs e energia do próprio telhado: o dobro da carga e do espaço' },
  barra: { de: 1905, req: [], m: 20, r: 1.25, up: 1.6, n: 'Fortaleza de concreto', c: 1500, d: 'Cúpulas de aço e canhões de longo alcance: a esquadra perde o dobro de força' },
  torre: { de: 1532, req: [], pop: 30, m: 5, r: 1.2, n: 'Torre de arqueiros', c: 75, d: 'Arqueiros no alto: ferem quem se aproxima, de mais longe' },
  madeireira: { de: 1845, req: ['camara'], m: 8, r: 1.2, n: 'Serraria a vapor', c: 180, d: 'Máquinas a vapor: 70% mais madeira, de uma área maior' },
  chafariz:  { de: 1800, req: ['camara'], m: 6, r: 1.45, n: 'Caixa-d’água', c: 110, d: 'Água encanada por gravidade, com alcance maior' },
  capela:    { de: 1770, req: ['camara'], pop: 350, m: 18, r: 1.45, n: 'Igreja matriz', c: 220, d: 'Reúne fiéis de uma área bem maior' },
  fluvial:   { de: 1845, req: [], m: 10, n: 'Porto fluvial a vapor', c: 260, d: 'Vapores e guindaste: quase o dobro de carga' },
  pesca:     { de: 1845, req: ['porto'], m: 10, n: 'Entreposto de pesca', c: 190, d: 'Barcos maiores e sal: quase o dobro de peixe' },
  feira:     { de: 1810, req: ['porto'], m: 12, n: 'Mercado municipal', c: 260, d: 'Mais alimento e mais taxas' },
  jardim:    { de: 1800, req: ['lampiao'], m: 8, r: 1.5, n: 'Passeio público', c: 130, d: 'Área verde para bairros inteiros' },
  camara:    { de: 1808, req: ['porto'], m: 18, n: 'Paço municipal', c: 420, d: 'Regularizar ocupações custa 28% menos' },
  esgoto:    { de: 1965, req: [], m: 12, n: 'Estação de tratamento moderna', c: 1400, d: 'Tratamento biológico: triplica a capacidade' },
  engenho:   { de: 1884, req: ['estacao'], m: 14, r: 1.25, n: 'Usina de beneficiamento', c: 520, d: 'Máquinas a vapor: as lavouras em volta rendem 35% mais, numa área maior' },
  armazem:   { de: 1875, req: ['estacao'], m: 10, up: 1.7, n: 'Armazém geral', c: 460, d: 'Galpões de tijolo com guincho: quase o triplo do espaço' },
  eta:       { de: 1960, req: [], m: 12, n: 'Estação de água moderna', c: 1600, d: 'Filtros rápidos: triplica a capacidade' },
  aeroporto: { de: 1947, req: [], pop: 6000, m: 18, up: 2, n: 'Aeroporto', c: 2600, d: 'Pista asfaltada, torre e terminal: quatro vezes mais carga e bem mais gente chegando' },
  porto:     { de: 1840, req: ['lampiao'], m: 18, n: 'Porto a vapor', c: 700, d: 'Guindastes e armazéns: comércio 60% maior' },
  lampiao:   { de: 1854, ind: 5, m: 8, r: 1.45, n: 'Iluminação a gás', c: 230, d: 'O gás de carvão ilumina ruas mais distantes' },
  bombeiros: { de: 1856, req: ['camara'], vel: 1, m: 8, n: 'Corpo de bombeiros', c: 170, d: 'Bombas a vapor e carros-pipa' },
  hospital:  { de: 1870, req: ['faculdade'], vel: 1, m: 14, r: 1.2, n: 'Hospital geral', c: 380, d: 'Cirurgia, anestesia e enfermarias separadas' }
};
// Segundo nível de evolução
const MOD2 = {
  porto: { de: 1908, req: ['usina'], m: 18, up: 2, n: 'Porto moderno', c: 1900, d: 'Guindastes elétricos e cais fundo: mais que o dobro da carga do porto a vapor' },
  armazem: { de: 1962, req: [], pop: 8000, m: 14, up: 3, n: 'Centro de distribuição', c: 2300, d: 'Docas para caminhões e prateleiras altas: sete vezes o espaço de um armazém simples' },
  fluvial: { de: 1922, req: ['usina'], m: 12, up: 2, n: 'Terminal fluvial', c: 760, d: 'Barcaças e esteiras: quase o dobro da carga do porto a vapor' },
  aeroporto: { de: 1972, req: [], pop: 15000, m: 24, up: 4, n: 'Aeroporto internacional', c: 6200, d: 'Jatos de longa distância: quase o triplo da carga e muita gente de fora' },
  torre: { de: 1780, req: ['guarda'], pop: 200, m: 7, r: 1.5, n: 'Torre de mosqueteiros', c: 170, d: 'Mosquetes e um pequeno canhão: o maior alcance e o dobro do estrago' } };
const MOD3 = { porto: { de: 1968, req: [], pop: 12000, m: 24, up: 3.5, n: 'Terminal de contêineres', c: 5200, d: 'Pórticos e pátio de contêineres: mais que o dobro da carga do porto moderno' },
  torre: { de: 1850, req: [], pop: 400, m: 7, r: 1.7, n: 'Torre de atiradores', c: 320, d: 'Fuzis de tiro longo e certeiro, atrás de seteiras de tijolo' } };
const MOD4 = { torre: { de: 1905, req: [], pop: 900, m: 8, up: 1.5, r: 1.85, n: 'Torre de metralhadoras', c: 620, d: 'Concreto, sacos de areia, metralhadoras e um holofote' } };
const MOD5 = { torre: { de: 1958, req: [], pop: 2500, m: 9, up: 2, r: 2.1, n: 'Posto de vigilância', c: 1100, d: 'Cabine de vidro, câmeras e antenas: a guarda vê longe e chega antes' } };
const NIVM = [null, MOD, MOD2, MOD3, MOD4, MOD5], velhice = b => W <= 64 ? 1 : 1 + Math.min(.5, Math.max(0, (S.tick - (b.nv ?? b.born)) / 4 - 25) / 100), upB = b => PUB[b.k].up * velhice(b) * ((b.m && NIVM[b.m][b.k] || {}).up || 1);
function saltoM(b) { let q = (b.m || 0) + 1; if (b.mA) return b.mA; if (b.k === 'torre') for (let n = q + 1; n < NIVM.length; n++) if (!faltaEvo('torre', n - 1)) q = n; return q; } // b.hs: a torre pula direto para a arma da época
const modB = b => b.m ? NIVM[b.m][b.k] : null, evoDe = b => (NIVM[saltoM(b)] || {})[b.k] || null, ateB = b => PUB[b.k].ate && PUB[b.k].ate + (b.m && (NIVM[b.m][b.k] || {}).mais || 0);
const PRAZO_OBRA = { roca: 6, venda: 4, oficina: 4, fabrica: 12, ind: 6 }; // em meses; casa: 3 a 5
const MURO = { c: 6, ate: 1830 }, PALI = { c: 1, mad: .4 }, RUINA = 90;
const ruina = b => RUINA + Math.floor(hash(b.i, 12) * 60); // cada prédio resiste um tempo diferente
const NEED = {
  agua: 'Água', alimento: 'Alimento', fe: 'Fé', seguranca: 'Segurança',
  saneamento: 'Saneamento', luz: 'Iluminação', saude: 'Saúde', sepult: 'Cemitério', lixo: 'Limpeza', fogo: 'Bombeiros', circulacao: 'Circulação', verde: 'Áreas verdes', educacao: 'Educação', cultura: 'Cultura e lazer'
};
const NIV = ['Baixo', 'Normal', 'Alto'];
// Impostos: multiplicador da receita e efeito no apoio, por nível
const TAX = {
  casa: { n: 'Moradia', m: [.55, 1, 1.5], s: [4, 0, -9], d: 'Décima urbana sobre casas regulares' },
  com: { n: 'Comércio e indústria', m: [.55, 1, 1.5], s: [1, 0, -3], d: 'Alto demais, abre menos negócio' },
  min: { n: 'Extração', m: [.5, 1, 1.6], s: [0, 0, -1], d: 'O quinto. Alto demais, estimula contrabando' }
};
const GAS = {
  serv: { n: 'Serviços públicos', m: [.6, 1, 1.45], d: 'Muda o alcance de chafarizes, guardas, hospitais' },
  func: { n: 'Funcionários', m: [.6, 1, 1.45], d: 'Muda a velocidade de todas as obras' },
  cons: { n: 'Conservação das vias', m: [.4, 1, 1.4], d: 'Sem verba, o calçamento se perde' }
};
// Recursos naturais: ano em que passam a ser conhecidos e a indústria que atraem
const REC = {
  1: { n: 'Ouro', de: 1693, ind: 'Lavra de ouro', c: '#f2c230', tax: 7, q: 90 },
  2: { n: 'Pedra', de: 1500, ind: 'Pedreira', c: '#dcdcd6', tax: 3, q: 0 },
  3: { n: 'Argila', de: 1500, ind: 'Olaria', c: '#d9764a', tax: 3, q: 0 },
  4: { n: 'Ferro', de: 1590, ind: 'Ferraria', c: '#9a4f45', tax: 5, q: 0 },
  5: { n: 'Carvão', de: 1815, ind: 'Mina de carvão', c: '#23262e', tax: 6, q: 0 },
  6: { n: 'Petróleo', de: 1865, ind: 'Destilaria de querosene', c: '#6a3d8f', tax: 12, q: 0 },
  7: { n: 'Madeira', de: 1500, ind: 'Serraria', c: '#7a5631', tax: 2.5, q: 0 }
};
// Políticas de cada prédio de governo, com dois graus (1 moderada, 2 forte). c = custo por trimestre, s = apoio, por grau
const POLT = {
  propaganda: { b: 'alfandega', n: 'Propaganda no exterior', c: 3, d: 'Cartazes e agentes contam que aqui há terra e trabalho.', e: 'mais gente chegando' },
  passagens: { b: 'alfandega', n: 'Passagem paga', c: 7, d: 'O governo paga a viagem de famílias inteiras.', e: 'muito mais gente chegando' },
  hospedaria: { b: 'alfandega', n: 'Hospedaria de imigrantes', c: 4, d: 'Quem chega tem cama e ajuda para achar lote.', e: 'menos ocupações sem licença' },
  oficios: { b: 'alfandega', n: 'Atração de ofícios', c: 4, d: 'Vantagens para artesãos e técnicos que venham morar aqui.', e: 'mais oficinas e fábricas' },
  bagagem: { b: 'alfandega', n: 'Bagagem sem taxa', c: 0, d: 'Ferramentas e pertences entram livres.', e: 'mais gente chegando, menos renda do porto' },
  maquinas: { b: 'minind', n: 'Crédito para máquinas', c: 5, d: 'Empréstimo barato para fábricas e oficinas.', e: 'fábricas e oficinas rendem 10% mais por grau' },
  tarifa: { b: 'minind', n: 'Proteção à indústria', c: 0, s: -1, d: 'Produto de fora paga mais para entrar.', e: 'mais fábricas, importação mais cara' },
  tecnico: { b: 'minind', n: 'Ensino técnico', c: 4, d: 'Oficinas-escola para operários.', e: 'fábricas rendem mais e operários reclamam menos' },
  limpa: { b: 'minind', n: 'Controle da fumaça', c: 2, d: 'Chaminés altas e fiscalização.', e: 'menos doença em volta, fábricas pagam um pouco menos' },
  mineracao: { b: 'minind', n: 'Apoio às minas', c: 4, d: 'Trilhos, bombas e engenheiros nas minas e pedreiras.', e: 'minas rendem 12% mais por grau' },
  credito: { b: 'mincom', n: 'Crédito ao pequeno comércio', c: 4, d: 'Ajuda para abrir a primeira loja.', e: 'mais lojas' },
  feiras: { b: 'mincom', n: 'Feiras e horário maior', c: 2, d: 'Comércio aberto até mais tarde.', e: 'lojas rendem 7% mais por grau' },
  exporta: { b: 'mincom', n: 'Missões de exportação', c: 4, d: 'Vendedores levam os produtos da cidade para longe.', e: 'preço melhor no que sobra' },
  livre: { b: 'mincom', n: 'Livre comércio', c: 0, d: 'Taxa de importação reduzida.', e: 'importação mais barata, menos fábricas' },
  precos: { b: 'mincom', n: 'Fiscalização de preços', c: 1, s: 1.5, d: 'Balança conferida e preço na placa.', e: 'mais apoio, lojas rendem um pouco menos' },
  plano: { b: 'prefeitura', n: 'Plano diretor', c: 2, d: 'Engenheiros desenham onde a cidade cresce para cima.', e: 'adensar zonas custa 15% menos por grau' },
  zelo: { b: 'prefeitura', n: 'Zeladoria das ruas', c: 3, d: 'Turmas de limpeza e conserto em cada bairro.', e: 'mais limpeza e circulação' },
  agentes: { b: 'prefeitura', n: 'Agentes de saúde', c: 3, d: 'Visitas de casa em casa.', e: 'mais saúde' },
  passe: { b: 'prefeitura', de: 1960, n: 'Passagem subsidiada', c: 6, s: 1, d: 'A prefeitura paga parte do bilhete do ônibus e do trem.', e: 'transporte coletivo leva 12% mais gente por grau' },
  encosta: { b: 'prefeitura', de: 1966, n: 'Obras nas encostas', c: 4, d: 'Muros, escadas de água e vistorias antes do verão.', e: 'deslizamentos bem mais raros' },
  digital: { b: 'prefeitura', de: 2000, n: 'Governo digital', c: 3, s: 1, d: 'Serviços pelo telefone e contas abertas na internet.', e: 'gasto com funcionários cai 5% por grau' },
  ouvir: { b: 'prefeitura', n: 'Audiências com moradores', c: 2, s: 2, d: 'O povo reclama de frente, e alguém anota.', e: 'mais apoio' }
};
let PTC = null; const plt = k => { if (!S.plt || !S.plt[k]) return 0; if (!PTC || PTC.S !== S || PTC.q !== S.tick * 12 + S.q) PTC = { S, q: S.tick * 12 + S.q, m: {} }; const b = POLT[k].b; return (PTC.m[b] ??= tem(b)) ? S.plt[k] : 0; };
const pltCusto = (k, n = 1) => POLT[k].c * n * price();
function ajustar(k, n) { const p = POLT[k]; if (p && p.de && year() < p.de) return `Só a partir de ${p.de}.`; if (!p || !tem(p.b)) return `Exige ${PUB[p.b].n.toLowerCase()} em funcionamento.`; PTC = null; S.plt = S.plt || {}; if (n) S.plt[k] = n; else delete S.plt[k]; log(n ? `${p.n}: política ${n > 1 ? 'forte' : 'moderada'} em vigor.` : `${p.n}: política encerrada.`, n ? 'bom' : ''); economy(); return ''; }
const LEIS = {
  posturas: { n: 'Posturas municipais', era: 1, d: 'Fiscais inibem construir sem licença. Menos ocupações novas.', up: 5, s: -4 },
  aforamento: { n: 'Aforamento de lotes', era: 1, d: 'Lote regular barato: famílias pobres passam a usar as zonas de moradia. Imposto de moradia cai 30%.', up: 0, s: 3 },
  matas: { n: 'Proteção das matas', era: 1, d: 'Ninguém derruba mata para morar ou serrar. Sobra menos chão para crescer.', up: 3, s: -1 },
  posse: { n: 'Direito de posse', era: 1, d: 'Construção com 20 anos vira regular sozinha, mas fica proibido remover ocupações.', up: 2, s: 5 },
  sanitario: { n: 'Código sanitário', era: 2, d: 'Epidemias mais raras e nenhum cortiço novo. A cidade se espalha mais.', up: 10, s: -2 },
  vacina: { n: 'Vacinação obrigatória', era: 2, d: 'Epidemias matam metade. Muita gente resiste à lei.', up: 8, s: -6 },
  fomento: { n: 'Incentivo à indústria', era: 2, d: 'Surgem mais fábricas, que pagam metade do imposto.', up: 6, s: 1 },
  rodizio: { n: 'Rodízio de carros', era: 2, de: 1997, d: 'Um dia por semana sem carro, pelo final da placa: 18% menos carros na rua.', up: 4, s: -3 },
  estatuto: { n: 'Estatuto da Cidade', era: 2, de: 2001, d: 'Moradia antiga em ocupação ganha título aos poucos, sem remoção.', up: 14, s: 3 },
  imigracao: { n: 'Imigração subsidiada', era: 2, d: 'A cidade cresce bem mais rápido, com ou sem lotes prontos.', up: 22, s: 0 }
};
const NOMES = []; { // combinações fictícias, embaralhadas de forma fixa
  const a = ['Arraial', 'Beco', 'Alto', 'Baixada', 'Ladeira', 'Canto', 'Vargem', 'Beira', 'Morro', 'Caminho', 'Ponta', 'Volta'], b = ['das Canoas', 'da Cruz', 'do Barro', 'do Vento', 'da Figueira', 'do Pilão', 'do Sino', 'do Gado', 'da Onça', 'das Pedras', 'do Mangue', 'da Tapera', 'dos Cajueiros'];
  for (let k = 0; k < a.length * b.length; k++) NOMES.push(a[k % 12] + ' ' + b[k % 13]);
}

let S = null;
const X = i => i % W, Y = i => (i / W) | 0, I = (x, y) => y * W + x;
const inside = (x, y) => x >= 0 && y >= 0 && x < W && y < H;
const cheb = (a, b) => Math.max(Math.abs(X(a) - X(b)), Math.abs(Y(a) - Y(b)));
const dist = (a, b) => { const p = a % W - b % W, q = ((a / W) | 0) - ((b / W) | 0); return Math.sqrt(p * p + q * q); };
// Alcance em máscara: marca de uma vez as células a até r de cada ponto [célula, raio]
function mascara(ps) { const m = new Uint8Array(N); for (const [i, r] of ps) { if (!(r > 0)) continue; const x = i % W, y = (i / W) | 0, R = Math.floor(r), r2 = r * r; for (let b = Math.max(0, y - R); b <= Math.min(H - 1, y + R); b++) { const d = Math.floor(Math.sqrt(r2 - (b - y) ** 2)); m.fill(1, b * W + Math.max(0, x - d), b * W + Math.min(W - 1, x + d) + 1); } } return m; }
function rnd() { S.r = (S.r + 0x6D2B79F5) | 0; let t = Math.imul(S.r ^ S.r >>> 15, 1 | S.r); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }
const ri = n => Math.floor(rnd() * n);
const hash = (i, k = 0) => { let h = Math.imul(i + 1, 374761393) + Math.imul(k + 7, 668265263) | 0; h = Math.imul(h ^ h >>> 13, 1274126177); return ((h ^ h >>> 16) >>> 0) / 4294967296; };
function around(i, r, f) { const x = X(i), y = Y(i); for (let b = Math.max(0, y - r); b <= Math.min(H - 1, y + r); b++) for (let a = Math.max(0, x - r); a <= Math.min(W - 1, x + r); a++) f(I(a, b)); }
function nearRoad(i, min, r) { let best = 9; around(i, r, j => { if (S.road[j] >= min) best = Math.min(best, cheb(i, j)); }); return best; }
const materiais = () => ['ped', 'arg', 'mad'].filter(k => (S.est[k] || 0) > 6); // estoque local de material
const DIF = [
  { n: 'Tranquila', d: 'Mais dinheiro no começo, obras mais baratas, poucos desastres', din: 2300, p: .86, trib: .04, cof: .02, des: .5, ap: 4 },
  { n: 'Normal', d: 'Contas apertadas e desastres no ritmo da história', din: 1500, p: 1, trib: .1, cof: .05, des: 1, ap: 0 },
  { n: 'Difícil', d: 'Pouco dinheiro, tributo alto, povo exigente e mais desastres', din: 900, p: 1.13, trib: .15, cof: .08, des: 1.6, ap: -5 }
], dif = () => DIF[S.dif ?? 1];
const price = () => dif().p * (fx('petroleo') ? 1.12 : 1) * (fx('inflacao') ? 1.2 : 1) * (S.pop < 7000 ? 1 + Math.max(0, S.pop - 300) / 1600 : 5.19 + (S.pop - 7000) / 6500) * (1 - materiais().length * .07); // encarece com a cidade, barateia com material local
let IDX = null; // construções separadas por tipo, na ordem em que nasceram; put() e kill() mantêm em dia
const indice = () => { if (!IDX || IDX.B !== S.B) { const m = new Map(); for (const b of Object.values(S.B)) { const l = m.get(b.k); l ? l.push(b) : m.set(b.k, [b]); } IDX = { B: S.B, m }; } return IDX.m; };
const todos = k => (indice().get(k) || []).slice(), list = k => (indice().get(k) || []).filter(b => !b.ob);
const priv = b => b.k === 'casa' || b.k === 'venda' || b.k === 'fabrica' || b.k === 'ind' || b.k === 'oficina';
const ativos = k => (indice().get(k) || []).filter(b => !b.ob && !b.h);
const tem = k => (indice().get(k) || []).some(b => !b.ob && !b.h); // existe e funciona
const prestigio = () => (tem('catedral') ? 3 : 0) + (tem('palacio') ? 3 : 0) + (tem('forum') ? 1.5 : 0) + Math.min(2, ativos('asilo').length) + (tem('museu') ? 1 : 0);
const nomeB = b => (modB(b) || PUB[b.k]).n;
const rad = k => PUB[k].r * [.8, 1, 1.18][S.gas.serv] * (PUB[k].cat === 'sau' && ativos('faculdade').length ? 1.25 : 1);
const some = ate => Math.max(0, Math.min(1, 1 - (year() - ate) / 15)); // o serviço antigo se apaga ao longo de 15 anos
const alc = b => b.h ? 0 : zelo(b) /* b.hs: desgaste */ * (b.k === 'colegio' ? 10 : rad(b.k)) /* b.hs: o colégio ensina por vagas; o alcance é só o da fé */ * (PUB[b.k].ate ? some(ateB(b)) : 1) * (MOD[b.k] ? b.m ? modB(b).r || 1 : MOD[b.k].vel && year() >= MOD[b.k].de ? .65 : 1 : 1);
let ENC = null; // terreno dentro das muralhas (mar, rio e serra também fecham)
// Muro só se atravessa por portão, e portão é onde uma via oficial passa por ele
const muroFecha = i => S.muro[i] && !(S.road[i] > 2), temPortao = () => S.muro.some((m, i) => m && S.road[i] > 2);
let LAB = null, LABS = null; function rotula() { // regiões que se alcançam a pé; false quando não há muro nenhum
  LABS = S; if (!S.muro.some(Boolean)) return LAB = false; LAB = new Int32Array(N); let n = 0; const pode = i => S.ter[i] !== T.MAR && !muroFecha(i);
  for (let a = 0; a < N; a++) { if (LAB[a] || !pode(a)) continue; const q = [a]; LAB[a] = ++n; for (let k = 0; k < q.length; k++) { const x = X(q[k]), y = Y(q[k]); for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) { if (!dx && !dy || !inside(x + dx, y + dy)) continue; const i = I(x + dx, y + dy); if (LAB[i] || !pode(i) || (dx && dy && muroFecha(I(x + dx, y)) && muroFecha(I(x, y + dy)))) continue; LAB[i] = n; q.push(i); } } } return LAB;
}
function avisaPortao() { if (ENC && dentro(S.center) && !temPortao()) { if (!S.semP) log('O cerco se fechou sem portão. Toque num trecho do muro e escolha abrir portão, ou passe uma rua por ele.', 'mau', S.center); S.semP = 1; } else S.semP = 0; }
function cercado() {
  LAB = null; ENC = null; if (!S.muro.some(Boolean)) return; const out = new Uint8Array(N), q = [], ok = i => (S.ter[i] === 2 || S.ter[i] === 3) && !S.muro[i];
  for (let i = 0; i < N; i++) { const x = X(i), y = Y(i); if ((!x || !y || x === W - 1 || y === H - 1) && ok(i)) { out[i] = 1; q.push(i); } }
  for (let k = 0; k < q.length; k++) { const x = X(q[k]), y = Y(q[k]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) if (inside(x + a, y + b)) { const j = I(x + a, y + b); if (!out[j] && ok(j)) { out[j] = 1; q.push(j); } } }
  ENC = out;
}
const dentro = i => ENC && !ENC[i] && !S.muro[i] && S.ter[i] > 1;
const known = q => q && year() >= REC[q].de;
const dry = i => S.ter[i] === T.CHAO || S.ter[i] === T.MORRO;
const MESES = ['janeiro', 'fevereiro', 'março', 'abril', 'maio', 'junho', 'julho', 'agosto', 'setembro', 'outubro', 'novembro', 'dezembro'];
const mes = () => MESES[(S.tick % 4) * 3 + Math.min(2, Math.floor(S.q / 4))];
const ini = () => (S && S.ini) || START, anoDe = t => ini() + Math.floor(t / 4), year = () => anoDe(S.tick);
// Ritmo: quantos segundos dura um ano em 1×, por época. Partidas antigas seguem no ritmo em que nasceram (o ágil)
const RITMO = [
  { n: 'Ágil', d: 'Até 90 segundos por ano. De 1750 a 2030 em umas 7 horas.', s: y => y < 1750 ? 50 : 90 },
  { n: 'Longo', d: 'De 90 segundos a 3 minutos por ano. Umas 17 horas desde 1500.', s: y => y < 1750 ? 90 : y < 1889 ? 120 : y < 1950 ? 150 : 180 },
  { n: 'Sem pressa', d: 'De 4 a 7 minutos por ano. Mais de 40 horas desde 1500.', s: y => y < 1750 ? 240 : y < 1889 ? 290 : y < 1950 ? 360 : 430 }
], semanaMs = () => RITMO[S.rit] ? RITMO[S.rit].s(year()) * 1000 / 48 : 1875;
// O modo de jogo muda o calendário, não o passo de quem anda: num ano curto, anda-se menos por semana. 1 = um ano de 90 segundos
const passoAg = () => Math.max(.45, Math.min(6, semanaMs() / 1875)), folgaT = n => Math.round(n * Math.max(1, 1 / passoAg())); // folga: intervalo em trimestres, maior nos modos rápidos
const log = (txt, k = '', i = -1) => { if (k === 'marco' && S.anais) { S.anais.push([year(), txt]); if (S.anais.length > 520) S.anais.shift(); } S.log.unshift({ y: year(), txt, k, i }); if (S.log.length > 60) S.log.pop(); };

function noise(x, y, s, k) {
  x /= s; y /= s; const a = Math.floor(x), b = Math.floor(y), f = x - a, g = y - b, h = (p, q) => hash(p * 97 + q * 1013, k + S.seed % 9973);
  const u = f * f * (3 - 2 * f), v = g * g * (3 - 2 * g);
  return (h(a, b) * (1 - u) + h(a + 1, b) * u) * (1 - v) + (h(a, b + 1) * (1 - u) + h(a + 1, b + 1) * u) * v;
}

// ---------- Rios: profundidade e navegação ----------
// Calado vem da largura: 1 = riacho, só canoa; 2 = barco pequeno; 3 = barco médio. Não é guardado na partida, sai do terreno.
let CALA = null, NAV = null;
const temMar = () => { const c = calado(); return c.mar; };
function calado() {
  if (CALA && CALA.ter === S.ter) return CALA; const K = new Uint8Array(N), ag = i => S.ter[i] < 2; let mar = false;
  for (let i = 0; i < N; i++) { if (S.ter[i] === T.MAR) mar = true; if (ag(i)) K[i] = 1; }
  for (const q of [2, 3]) for (let y = 0; y + q <= H; y++) for (let x = 0; x + q <= W; x++) { let ok = true; for (let b = 0; b < q && ok; b++) for (let a = 0; a < q; a++) if (!ag(I(x + a, y + b))) { ok = false; break; } if (ok) for (let b = 0; b < q; b++) for (let a = 0; a < q; a++) K[I(x + a, y + b)] = q; }
  K.ter = S.ter; K.mar = mar; NAV = null; return CALA = K;
}
const vao = r => !r ? 3 : r < 3 ? 1 : r === 3 ? 2 : 3; // altura da ponte: pinguela, madeira, arco de pedra
const passaB = (i, cl) => S.ter[i] === T.MAR || (S.ter[i] === T.RIO && calado()[i] >= cl && vao(S.road[i] < 3 && vaus()[i] ? 0 : S.road[i]) >= cl);
// Caminho pela água até sair do mapa, no maior barco que couber. Sem saída, o barco só circula por ali.
function navega(b) {
  const K = calado(); if (!NAV || NAV.t !== S.tick || NAV.S !== S) NAV = { t: S.tick, S, r: {} }; if (NAV.r[b.id] !== undefined) return NAV.r[b.id];
  const alvo = b.k === 'porto' ? T.MAR : T.RIO, cais = new Set(); for (const c of celulas(b)) around(c, 1, j => { if (S.ter[j] === alvo && !S.road[j]) cais.add(j); }); let dentroR = null;
  const busca = (cl, lim = 1e9) => {
    const q = [...cais].filter(j => K[j] >= cl), de = new Map(q.map(j => [j, -1])), n = new Map(q.map(j => [j, 0])); let fim = -1;
    for (let h = 0; h < q.length; h++) { const i = q[h], x = X(i), y = Y(i); if ((!x || !y || x === W - 1 || y === H - 1) && lim > 1e8) { fim = i; break; } if (n.get(i) >= lim) continue;
      for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1], [1, 1], [1, -1], [-1, 1], [-1, -1]]) { if (!inside(x + dx, y + dy)) continue; const j = I(x + dx, y + dy); if (de.has(j) || !passaB(j, cl)) continue; if (dx && dy) { const u = I(x + dx, y), v = I(x, y + dy); if (S.road[u] && S.road[v] && S.ter[u] < 2 && S.ter[v] < 2 && !passaB(u, cl) && !passaB(v, cl)) continue; } de.set(j, i); n.set(j, n.get(i) + 1); q.push(j); } }
    const f = fim >= 0 ? fim : q[q.length - 1]; if (f === undefined) return null; const p = []; for (let i = f; i !== -1; i = de.get(i)) p.push(i); return { cl, sai: fim >= 0, fim: fim < 0 ? 'interior' : S.ter[fim] === T.MAR ? 'mar' : 'borda', p: p.reverse() };
  };
  let r = null; if (b.k === 'casa' || b.k === 'pesca') { around(b.i, 1, j => { if (S.ter[j] < 2 && !S.road[j]) cais.add(j); }); r = busca(1, 13); }
  else for (const cl of [3, 2, 1]) { const c = busca(cl); if (!c) continue; if (c.sai) { r = c; break; } if (!dentroR) dentroR = c; }
  return NAV.r[b.id] = r || dentroR;
}

// ---------- Tipos de mapa ----------
const ESTILOS = {
  baia: ['Baía', 'Mar abrigado que entra pela terra, com ilhotas e um rio ao fundo', .34], peninsula: ['Península', 'Um braço de terra que avança pelo mar, com enseadas, cabos e uma ponta', .22], ilha: ['Ilha', 'Terra cercada de mar por todos os lados. O trem não sai daqui', .24], arquipelago: ['Arquipélago', 'Uma ilha maior e várias menores. O espaço é pouco', .09],
  planicie: ['Planície costeira', 'Litoral aberto, terra baixa e fértil, com lagoas', .38], serra: ['Serra e mar', 'Praia estreita e uma serra logo atrás', .3], delta: ['Delta', 'Um rio largo se divide em braços antes do mar', .2], rio: ['Rio do interior', 'Sem mar. Um rio largo e fundo atravessa o mapa', .22], lagos: ['Lagos', 'Sem mar. Grandes lagos ligados por rios', .3], vale: ['Vale', 'Sem mar. Um rio corre entre duas serras', .16]
};
let MASSA = null; // terra ligada ao lugar sugerido: jazidas e aldeias ficam nela
function terrenoE(e) {
  const k = ri(900), mx = W / 2, my = H / 2, lado = 'LOSN'[ri(4)], vert = lado === 'S' || lado === 'N', len = vert ? W : H, D = vert ? H : W, seco = ['rio', 'lagos', 'vale'].includes(e), lim = (v, a, b) => Math.max(a, Math.min(b, v));
  const co = i => lado === 'L' ? W - 1 - X(i) : lado === 'O' ? X(i) : lado === 'S' ? H - 1 - Y(i) : Y(i), al = i => vert ? X(i) : Y(i), P = (d, a) => lado === 'L' ? [W - 1 - d, a] : lado === 'O' ? [d, a] : lado === 'S' ? [a, H - 1 - d] : [a, d];
  const nz = i => 15 * (noise(X(i), Y(i), 24, k) - .5) + 7 * (noise(X(i), Y(i), 9, k + 9) - .5) + 3 * (noise(X(i), Y(i), 4, k + 13) - .5), meio = len * (.38 + rnd() * .24), fundo = 11 + rnd() * 7, ilhas = []; let d, eixoP = null;
  if (e === 'baia') { const R = 30 + rnd() * 9, c0 = fundo + R * .95, bo = 9 + rnd() * 5; d = i => Math.min(co(i) - fundo, Math.hypot(co(i) - c0, (al(i) - meio) / 1.35) - R, co(i) < c0 ? Math.abs(al(i) - meio) - bo : 99) + nz(i) * .8; for (let n = 0; n < 2 + ri(3); n++) { const a = rnd() * 6.28, q = R * (.25 + rnd() * .4); ilhas.push([...P(c0 + Math.cos(a) * q, meio + Math.sin(a) * q * 1.3), 3 + rnd() * 3]); } }
  else if (e === 'peninsula') { // braço de terra que nasce largo no continente, afina, faz curva e termina em ponta, com enseadas e cabos dos dois lados
    const pt = D * (.84 + rnd() * .07), rz = D * (.2 + rnd() * .05), viro = (meio > len / 2 ? -1 : 1) * (.14 + rnd() * .16), onda = rnd() * 6, w0 = rnd() * 6, cint = .3 + rnd() * .25, ist = .03 + rnd() * .03, incl = (rnd() - .5) * .3;
    const U = q => (q - rz) / (pt - rz), ru = (x, y, t, n) => noise(x, y, t, k + n) - .5; eixoP = q => { const u = lim(U(q), 0, 1.1); return meio + len * (viro * u ** 1.7 + .035 * Math.sin(u * 5 + onda)); };
    d = i => { const x = X(i), y = Y(i), q = co(i) + 16 * ru(x, y, 26, 61) + 7 * ru(x, y, 10, 62), a = al(i) + 18 * ru(x, y, 28, 63) + 9 * ru(x, y, 11, 64), u = U(q), v = a - eixoP(q), lad = v < 0 ? 71 : 72;
      const h = len * (.135 + .3 * Math.exp(-Math.max(0, u) / .1) - ist * Math.exp(-(((u - cint) / .1) ** 2)) + .02 * Math.sin(u * 8 + w0) + .13 * ru(u * 100, lad * 9, 17, 73) - .05 * lim((u - .55) / .4, 0, 1)) * Math.sqrt(lim((1 - u) / .3, 0, 1));
      const c = rz - q + (a - len / 2) * incl, b = Math.max(-60, Math.min(u > 1 ? (1 - u) * 60 : 99, h - Math.abs(v))), m = Math.max(c, b); return m + Math.max(0, 10 - Math.abs(c - b)) ** 2 / 40 + 7 * ru(x, y, 6, 65) + 3 * ru(x, y, 3, 66); }; // a emenda com o continente é suave
    for (let n = 0; n < 4; n++) { const q = D * (.45 + rnd() * .52), lad = rnd() < .5 ? -1 : 1; ilhas.push([...P(q, eixoP(q) + lad * len * (.2 + rnd() * .1)), 1.8 + rnd() * 2.6]); } }
  else if (e === 'ilha') { const rx = W * (.36 + rnd() * .04), ry = H * (.37 + rnd() * .03), g = rnd() * .5 - .25; d = i => { const x = X(i) - mx, y = Y(i) - my, u = x + y * g, v = y - x * g * .4; return ry * (1 - Math.hypot(u / rx, v / ry)) + nz(i) * 1.1; }; }
  else if (e === 'arquipelago') { const l = [[mx + (rnd() - .5) * W * .16, my + (rnd() - .5) * H * .12, W * (.19 + rnd() * .03), H * (.24 + rnd() * .03)]]; for (let n = 0, q = 0; n < 7 && q < 300; q++) { const r = 9 + rnd() * 17, x = 12 + r + rnd() * (W - 24 - 2 * r), y = 10 + r * .8 + rnd() * (H - 20 - 1.6 * r); if (l.some(o => Math.hypot((x - o[0]) / (o[2] + r + 7), (y - o[1]) / (o[3] + r + 5)) < 1)) continue; l.push([x, y, r * 1.15, r * .85]); n++; } d = i => Math.max(...l.map(([x, y, a, b]) => Math.min(a, b) * (1 - Math.hypot((X(i) - x) / a, (Y(i) - y) / b)))) + nz(i) * .7; }
  else if (seco) d = () => 60; else { const f = e === 'planicie' ? .55 : e === 'delta' ? .5 : .8; d = i => co(i) - fundo + nz(i) * f; }
  if (!seco) S.side = ['ilha', 'arquipelago', 'peninsula'].includes(e) ? undefined : lado; const DI = new Float32Array(N); for (let i = 0; i < N; i++) { let v = d(i); if (e === 'ilha' || e === 'arquipelago') v = Math.min(v, Math.min(X(i), Y(i), W - 1 - X(i), H - 1 - Y(i)) - 5); DI[i] = v; }
  if (!seco) for (let n = 0; n < 3; n++) ilhas.push([8 + rnd() * (W - 16), 8 + rnd() * (H - 16), 2 + rnd() * 2.4]); for (const [x, y, r] of ilhas) for (let i = 0; i < N; i++) if (DI[i] < 0 && Math.hypot(X(i) - x, Y(i) - y) + noise(X(i), Y(i), 3, k + 31) * 1.6 < r) DI[i] = 1;
  for (let i = 0; i < N; i++) S.ter[i] = DI[i] < 0 ? T.MAR : T.CHAO;
  // Rio de A até B, com curvas. A largura pode mudar pelo caminho; w = 1 dá duas células
  const leito = [], molha = (x, y, w) => { x = Math.round(x - w / 2); y = Math.round(y - w / 2); for (let b = 0; b <= w; b++) for (let a = 0; a <= w; a++) if (inside(x + a, y + b) && S.ter[I(x + a, y + b)] !== T.MAR) S.ter[I(x + a, y + b)] = T.RIO; };
  const corre = ([x0, y0], [x1, y1], w, curva = .1, tronco) => { const L = Math.hypot(x1 - x0, y1 - y0) || 1, nx = -(y1 - y0) / L, ny = (x1 - x0) / L, f1 = 5 + rnd() * 3, f2 = 11 + rnd() * 6, a = rnd() * 6, b = rnd() * 6, n = Math.ceil(L * 3), l = []; for (let q = 0; q <= n; q++) { const u = q / n, o = Math.sqrt(Math.sin(Math.PI * u)) * curva * Math.min(L, 150) * (Math.sin(u * f1 + a) + .4 * Math.sin(u * f2 + b)), x = x0 + (x1 - x0) * u + nx * o, y = y0 + (y1 - y0) * u + ny * o; molha(x, y, typeof w === 'function' ? w(u) : w); l.push([x, y]); } if (tronco) leito.push(...l); return l; };
  const braco = (l, n, w) => { for (let q = 0; q < n; q++) { const [x, y] = l[Math.floor(l.length * (.12 + .7 * (q + rnd() * .7) / n))], a = rnd() * 6.28, r = 34 + rnd() * 40, fx = lim(x + Math.cos(a) * r, 2, W - 3), fy = lim(y + Math.sin(a) * r, 2, H - 3); if (DI[I(fx | 0, fy | 0)] < 0) continue; corre([fx, fy], [x, y], u => u > .55 ? w : 0, .08); } };
  const lagoa = (x, y, r) => { for (let i = 0; i < N; i++) if (S.ter[i] !== T.MAR && Math.hypot(X(i) - x, (Y(i) - y) * 1.25) + (noise(X(i), Y(i), 7, k + 40) - .5) * r * .9 < r) S.ter[i] = T.RIO; };
  const costa = a => { let x = mx, y = my; while (inside(x | 0, y | 0) && DI[I(x | 0, y | 0)] >= -2) { x += Math.cos(a); y += Math.sin(a); } return [lim(x, 0, W - 1), lim(y, 0, H - 1)]; };
  if (e === 'rio' || e === 'vale') { const dt = W > H ? rnd() < .75 : rnd() < .25, a = .25 + rnd() * .5, b = .25 + rnd() * .5, l = corre(dt ? [0, H * a] : [W * a, 0], dt ? [W - 1, H * b] : [W * b, H - 1], e === 'rio' ? u => 3 + Math.round(u * 1.6) : 2, e === 'rio' ? .13 : .08, 1); braco(l, e === 'rio' ? 4 : 3, 1); if (e === 'rio') lagoa(W * (.15 + rnd() * .7), H * (.15 + rnd() * .7), 4 + rnd() * 3); }
  else if (e === 'lagos') { const l = []; for (let q = 0; q < 400 && l.length < 5; q++) { const r = 9 + rnd() * 9, x = 18 + rnd() * (W - 36), y = 18 + rnd() * (H - 36); if (l.some(o => Math.hypot(o[0] - x, o[1] - y) < o[2] + r + 24)) continue; l.push([x, y, r]); } l.sort((a, b) => a[0] - b[0]); l.forEach(([x, y, r]) => lagoa(x, y, r)); l.forEach((o, q) => { if (q) corre(l[q - 1], o, q % 2 ? 2 : 1, .09, 1); }); const z = l[l.length - 1], sul = z[1] > my; corre(z, [lim(z[0] + 20 - rnd() * 40, 2, W - 3), sul ? H - 1 : 0], 2, .07, 1); braco(leito, 3, 0); }
  else if (e === 'ilha' || e === 'arquipelago') { const n = e === 'ilha' ? 3 : 2, a0 = rnd() * 6.28; for (let q = 0; q < n; q++) { const a = a0 + q * 6.28 / n + rnd() * .6, z = costa(a); corre([mx + Math.cos(a) * 9, my + Math.sin(a) * 9], z, u => q ? u > .5 ? 1 : 0 : u > .55 ? 2 : u > .2 ? 1 : 0, .07, 1); } }
  else if (e === 'peninsula') { const a = meio > len / 2 ? 0 : len - 1, q = D * (.42 + rnd() * .12); corre(P(0, len * (.35 + rnd() * .3)), P(D * .24, a), u => u > .3 ? 2 : 1, .08, 1); corre(P(q, eixoP(q)), P(q + D * .05, len - 1 - a), u => u > .3 ? 1 : 0, .05, 1); }
  else if (e === 'delta') { const ap = [fundo + 36 + rnd() * 12, meio], l = corre(P(D - 1, len * (.25 + rnd() * .5)), P(...ap), 4, .09, 1); [-1.15, -.42, .3, 1.05].forEach((q, n) => corre(P(...ap), P(0, lim(meio + q * (44 + rnd() * 10), 4, len - 5)), n % 2 ? 2 : 1, .07, 1)); braco(l, 3, 1); }
  else { const fim = e === 'baia' ? P(fundo + 32, meio) : P(0, meio), l = corre(P(D - 1, len * (.2 + rnd() * .6)), fim, u => u > .5 ? e === 'planicie' ? 3 : 2 : 1, .09, 1); braco(l, 3, 1); if (e !== 'serra') { const o = meio > len / 2 ? .16 : .84; corre(P(D * (.45 + rnd() * .3), len * o), P(0, len * (o + (rnd() - .5) * .1)), u => u > .5 ? 1 : 0, .08, 1); } if (e === 'planicie') for (let q = 0; q < 5; q++) { const [x, y] = P(fundo + 14 + rnd() * D * .55, len * (.06 + rnd() * .88)); lagoa(x, y, 3 + rnd() * 3.4); } }
  for (let i = 0; i < N; i++) { let w = 9; around(i, 6, j => { if (S.ter[j] === T.RIO) w = Math.min(w, cheb(i, j)); }); S.fresh[i] = w; S.fert[i] = w <= 6 || (e === 'planicie' && noise(X(i), Y(i), 12, k + 50) > .5) ? 1 : 0; }
  const relevo = e === 'planicie' || e === 'delta' ? rnd() * .3 : e === 'vale' || e === 'serra' ? .7 + rnd() * .3 : rnd(), lm = .86 - relevo * .2, am = leito.filter((_, q) => q % 6 === 0), ao = i => { let m = 99; for (const [x, y] of am) m = Math.min(m, Math.abs(x - X(i)) + Math.abs(y - Y(i))); return m; }; S.relevo = relevo;
  for (let i = 0; i < N; i++) if (S.ter[i] === T.CHAO) { const x = X(i), y = Y(i); let h = .8 * noise(x, y, 17, k + 2) + .32 * noise(x, y, 6, k + 3) + (seco ? 0 : (lim(DI[i] / 90, 0, 1) - .5) * .2);
    if (e === 'vale') h += lim((ao(i) - 30) / 80, -.25, .3); else if (e === 'serra') h += .42 * Math.exp(-(((DI[i] - 40) / 15) ** 2)) * lim((ao(i) - 9) / 14, 0, 1) - .06; else if (e === 'planicie' || e === 'delta') h -= .1; else if (e === 'ilha') h += .22 * lim(DI[i] / (H * .3), 0, 1) - .06;
    if (S.fresh[i] > 2 && DI[i] > 1.5) S.ter[i] = h > lm + .13 && S.fresh[i] > 3 ? T.SERRA : h > lm ? T.MORRO : T.CHAO; }
  const verde = .5 + rnd() * .1; for (let i = 0; i < N; i++) if (dry(i)) S.mata[i] = noise(X(i), Y(i), 8, k + 4) * .8 + noise(X(i), Y(i), 22, k + 5) * .24 + (S.ter[i] === T.MORRO ? .2 : 0) > verde ? 1 : 0;
}

// Nomes inventados, no feitio dos lugares coloniais do Brasil. O tipo de mapa puxa alguns
function nomeCidade(estilo, evita, al = Math.random) {
  const u = l => l[Math.floor(al() * l.length)], M = ['São Brás', 'São Tomé', 'São Bento', 'São Gonçalo', 'São Caetano', 'São Damião', 'São Lourenço', 'São Vicente', 'São Miguel', 'Santo Amaro', 'Santo Elias', 'Santa Rita', 'Santa Clara', 'Santa Luzia', 'Santa Inês', 'Santa Quitéria', 'Bom Jesus', 'Santa Teresa'];
  const mar = ['da Barra', 'da Praia', 'do Costão', 'da Restinga', 'do Farol', 'das Marés', 'da Enseada'], rio = ['do Rio Fundo', 'das Corredeiras', 'do Vau', 'da Ribeira', 'das Canoas', 'do Remanso', 'da Várzea'], terra = ['da Serra', 'do Cerro', 'dos Ipês', 'das Palmeiras', 'da Mata', 'do Campo Largo', 'das Pedras', 'do Boqueirão', 'da Figueira'];
  const seco = ['rio', 'lagos', 'vale'].includes(estilo), lug = estilo === 'vale' || estilo === 'serra' ? [...terra, ...(seco ? rio : mar)] : seco ? [...rio, ...rio, ...terra] : [...mar, ...mar, ...rio.slice(3), ...terra.slice(2, 5)];
  const a = ['Ita', 'Pira', 'Ibi', 'Jacu', 'Guara', 'Tapi', 'Mara', 'Ubi', 'Cara', 'Ara', 'Curu', 'Jaca'], b = ['poara', 'nema', 'mirim', 'peva', 'guaçu', 'raí', 'tuba', 'curi', 'jubá', 'ruçu', 'cema', 'pitã'], c = ['Porto', 'Vila', 'Arraial', 'Pouso', 'Campo', 'Barra', 'Monte'], d = ['Alegre do Sul', 'da Esperança', 'dos Navegantes', 'da Boa Vista', 'do Bom Sucesso', 'das Garças', 'do Sabiá', 'da Alvorada', 'dos Tropeiros', 'do Ouro Velho', 'da Concórdia', 'das Andorinhas'];
  const esp = { ilha: ['Ilha das Garças', 'Ilha do Sal', 'Ilha da Boa Morada', 'Ilha dos Ventos', 'Ilha do Mastro'], arquipelago: ['Ilhas do Coral', 'Ilhas da Bruma', 'Sete Ilhas do Norte', 'Ilhas do Alvorecer'], lagos: ['Lagoa da Conceição Velha', 'Lagoa Serena', 'Entre Lagoas', 'Lagoa das Capivaras'], baia: ['Baía dos Reis', 'Baía da Calmaria', 'Porto da Enseada'], peninsula: ['Ponta do Farol', 'Ponta da Areia Branca', 'Cabo das Gaivotas'], vale: ['Vale Formoso', 'Vale da Neblina', 'Vale dos Pinhais'], delta: ['Sete Barras do Delta', 'Foz do Sabiá', 'Foz da Boa Hora'], rio: ['Ribeirão das Garças', 'Beira Rio do Norte', 'Rio das Lontras'], serra: ['Serra Mar', 'Pico do Vigia', 'Encosta da Serra'], planicie: ['Campos da Restinga', 'Várzea Grande do Sul', 'Areia Dourada'] }[estilo];
  for (let k = 0; k < 40; k++) { const r = al(), n = r < .4 ? `${u(M)} ${u(lug)}` : r < .62 ? u(a) + u(b) : r < .84 || !esp ? `${u(c)} ${u(d)}` : u(esp); if (n.length <= 28 && n !== evita) return n; } return 'São Brás da Barra';
}
const LADO = { L: 'a leste', O: 'a oeste', S: 'ao sul', N: 'ao norte' };
function terreno() {
  const lado = 'LOSN'[ri(4)], relevo = rnd(), vert = lado === 'S' || lado === 'N', len = vert ? W : H, deep = 8 + rnd() * 9, k = ri(900);
  S.side = lado;
  const co = i => lado === 'L' ? W - 1 - X(i) : lado === 'O' ? X(i) : lado === 'S' ? H - 1 - Y(i) : Y(i), al = i => vert ? X(i) : Y(i);
  const mouth = len * (.3 + rnd() * .4), bay = 5 + rnd() * 9, b2 = len * (.1 + rnd() * .8), line = a => deep + 11 * (noise(0, a, 15, k) - .5) + 4 * (noise(0, a, 6, k + 9) - .5) + bay * Math.exp(-((a - mouth) ** 2) / 110) + 5 * Math.exp(-((a - b2) ** 2) / 60), cl = []; for (let a = 0; a < len; a++) cl.push(line(a));
  for (let i = 0; i < N; i++) S.ter[i] = co(i) < cl[al(i)] ? T.MAR : T.CHAO;
  // Rio principal até a baía e, às vezes, um afluente
  const D = (vert ? H : W) - 1, pos = (d, a) => { const c = lado === 'L' ? [W - 1 - d, a] : lado === 'O' ? [d, a] : lado === 'S' ? [a, H - 1 - d] : [a, d]; return [Math.round(c[0]), Math.round(c[1])]; };
  const leito = [], carve = (d, a, w) => { const [x, y] = pos(d, a); for (let q = 0; q <= w; q++) for (let z = 0; z <= w; z++) if (inside(x + q, y + z) && S.ter[I(x + q, y + z)] !== T.MAR) S.ter[I(x + q, y + z)] = T.RIO; };
  let a = len * (.2 + rnd() * .6), v = 0; const f = 7 + rnd() * 9, amp = 1.6 + rnd() * 2.6;
  for (let d = D; d > 0; d -= .5) { v = v * .9 + (rnd() - .5) * .25; a += v + (mouth - a) / Math.max(6, d) * .5 + Math.cos(d / f) * amp * .11; a = Math.max(3, Math.min(len - 4, a)); leito.push([d, a]); carve(d, a, d < D * .45 ? 2 : 1); if (d < cl[Math.round(a)]) break; }
  for (let t = 0, nt = N > 20000 ? 3 + ri(3) : 1 + ri(3); t < nt; t++) { const [d0, a0] = leito[Math.floor(leito.length * (.12 + .7 * t / nt + rnd() * .16))], up = t % 2 ? (a0 > len / 2 ? 1 : -1) : a0 > len / 2 ? -1 : 1; let d = d0, q = a0; const w0 = rnd() * 6; for (let n = 0; n < W && q > 1 && q < len - 2 && d < D; n++) { q += up * .5; d += .22 + Math.sin(n / 9 + w0) * .4; carve(d, q, 0); } }
  for (let t = ri(3) + (N > 20000 ? 2 + ri(3) : 0); t > 0; t--) { const x = 8 + ri(W - 16), y = 8 + ri(H - 16), rr = 2.5 + rnd() * 2.5; if (co(I(x, y)) < cl[al(I(x, y))] + 9) continue; for (let i = 0; i < N; i++) if (Math.hypot(X(i) - x, (Y(i) - y) * 1.3) + noise(X(i), Y(i), 3, k + t) * 2 < rr + 1) S.ter[i] = T.RIO; } // lagoas
  for (let t = ri(4) + (N > 20000 ? ri(4) : 0); t > 0; t--) { const [x, y] = pos(2 + rnd() * 5, len * (.08 + rnd() * .84)), rr = 2 + rnd() * 2.6; for (let i = 0; i < N; i++) if (S.ter[i] === T.MAR && Math.hypot(X(i) - x, Y(i) - y) + noise(X(i), Y(i), 3, k + t) * 1.6 < rr) S.ter[i] = T.CHAO; } // ilhas
  for (let i = 0; i < N; i++) { let w = 9; around(i, 6, j => { if (S.ter[j] === T.RIO) w = Math.min(w, cheb(i, j)); }); S.fresh[i] = w; S.fert[i] = w <= 6 ? 1 : 0; }
  const lim = .86 - relevo * .2; S.relevo = relevo;
  for (let i = 0; i < N; i++) if (S.ter[i] === T.CHAO) { const x = X(i), y = Y(i), h = .8 * noise(x, y, 17, k + 2) + .32 * noise(x, y, 6, k + 3) + (co(i) / D - .5) * .22; if (S.fresh[i] > 2 && co(i) > cl[al(i)] + 1.5) S.ter[i] = h > lim + .13 && S.fresh[i] > 3 ? T.SERRA : h > lim ? T.MORRO : T.CHAO; }
  const verde = .5 + rnd() * .1; for (let i = 0; i < N; i++) if (dry(i)) S.mata[i] = noise(X(i), Y(i), 8, k + 4) * .8 + noise(X(i), Y(i), 22, k + 5) * .24 + (S.ter[i] === T.MORRO ? .2 : 0) > verde ? 1 : 0;
}
// Veios: cada cadeia de montanhas guarda minerais variados, com pedra e ferro na frente. A planície também recebe depósitos de pedra e de ferro
const livreMina = i => S.ter[i] === T.SERRA ? !S.b[i] && !S.road[i] && !S.muro[i] && !S.al[i] : free(i), nomeInd = b => b.sr ? { 1: 'Mina de ouro', 2: 'Pedreira da serra', 4: 'Mina de ferro', 5: 'Mina de carvão' }[b.q] || REC[b.q].ind : REC[b.q].ind;
const peSerra = i => { let f = S.ter[i] === T.SERRA; around(i, 2, j => { if (S.ter[j] >= T.MORRO) f = true; }); return f; }; // ao pé da montanha
function peDe(a, ok, r = 15) { let b = -1, d = 99; around(a, r, j => { if (S.ter[j] !== T.CHAO || !ok(j)) return; const q = dist(a, j); if (q < d) { d = q; b = j; } }); return b; }
function desceMinas() { // partidas antigas: jazida em cima da montanha, ainda sem mina, desce para o pé
  S.recB = 1; const ok = j => !S.b[j] && !S.road[j] && !S.al[j] && !S.muro[j] && !S.rec[j] && S.zone[j] < 7 && dist(j, S.center) > 4; for (let i = 0; i < N; i++) if (S.rec[i] && S.ter[i] >= T.MORRO && !S.b[i]) { const q = S.rec[i], b = peDe(i, ok); S.rec[i] = 0; if (b >= 0) S.rec[b] = q; }
}
function veios(longe = 6) {
  S.veios = 1; const mancha = (at, q, n, ok) => { let m = n; S.rec[at] = q; around(at, 2, j => { if (m > 0 && j !== at && ok(j) && !S.rec[j] && dist(j, at) < 2.4 && rnd() < .55) { S.rec[j] = q; m--; } }); }, vaga = j => !S.b[j] && !S.road[j] && !S.al[j] && !S.zone[j] && !S.muro[j];
  const visto = new Uint8Array(N); for (let i = 0; i < N; i++) { if (S.ter[i] !== T.SERRA || visto[i]) continue; const l = [i]; visto[i] = 1; for (let k = 0; k < l.length; k++) around(l[k], 1, j => { if (!visto[j] && S.ter[j] === T.SERRA) { visto[j] = 1; l.push(j); } }); if (l.length < 5 || (MASSA && !l.some(j => { let v = false; around(j, 1, z => { if (MASSA.has(z)) v = true; }); return v; }))) continue;
    const n = Math.max(1, Math.min(16, Math.round(l.length / 34))), tipos = rnd() < .5 ? [2, 4, 2, 5, 4, 1] : [4, 2, 4, 1, 2, 5], pos = []; for (let k = 0, v = 0; k < n && v < 120; v++) { const a = peDe(l[ri(l.length)], j => vaga(j) && !S.rec[j]); if (a < 0 || dist(a, S.center) < longe || pos.some(p => dist(p, a) < 5)) continue; pos.push(a); mancha(a, tipos[k % 6], 3 + ri(4), j => S.ter[j] === T.CHAO && vaga(j) && peSerra(j)); k++; } }
  const n = N > 20000 ? 4 : 1, pos = []; for (const q of [2, 4]) for (let k = 0, v = 0; k < n && v < 400; v++) { const a = ri(N); if (S.ter[a] !== T.CHAO || (MASSA && !MASSA.has(a)) || !vaga(a) || S.rec[a] || S.fresh[a] < 2 || dist(a, S.center) < longe + 3 || pos.some(p => dist(p, a) < 14)) continue; pos.push(a); mancha(a, q, 3 + ri(4), j => S.ter[j] === T.CHAO && vaga(j)); k++; }
}
// ---------- Peixes: cardumes em pontos fixos da água. t = tamanho, v = vigor (cai com pesca demais e se recupera sozinho) ----------
function cardumes() {
  S.card = []; const K = calado(), D = new Uint8Array(N).fill(99), q = []; for (let i = 0; i < N; i++) if (S.ter[i] > 1) { D[i] = 0; q.push(i); } for (let k = 0; k < q.length; k++) if (D[q[k]] < 11) around(q[k], 1, j => { if (D[j] === 99) { D[j] = D[q[k]] + 1; q.push(j); } });
  const mar = [], rio = []; const ponte = i => { let f = false; around(i, 2, j => { if (S.road[j] && S.ter[j] < 2) f = true; }); return f; }; for (let i = 0; i < N; i++) { if (S.ter[i] > 1 || ponte(i)) continue; if (S.ter[i] === T.MAR && D[i] > 2 && D[i] < 10) mar.push(i); else if (S.ter[i] === T.RIO && K[i] === 3 && D[i] > 1) rio.push(i); }
  const cabe = (i, e) => !S.card.some(c => dist(c.i, i) < e), poe = (i, m) => S.card.push({ i, t: m ? 1 + ri(3) : D[i] > 3 ? 2 : 1, v: Math.round((.8 + rnd() * .2) * 100) / 100 });
  const perto = [...mar, ...rio].filter(i => dist(i, S.center) < 20 && dist(i, S.center) > 4); if (perto.length) { const i = perto[ri(perto.length)]; poe(i, S.ter[i] === T.MAR); }
  for (const [l, a, e, m] of [[mar, 230, 11, 1], [rio, 130, 13, 0]]) { const n = Math.min(30, Math.round(l.length / a)); for (let k = 0, v = 0; k < n && v < 600; v++) { const i = l[ri(l.length)]; if (cabe(i, e)) { poe(i, m); k++; } } }
}
function cardumesRio() { // completa os rios, dos largos aos estreitos; também em partidas antigas
  if (S.cardR || !S.card || W <= 64) return; S.cardR = 1; const K = calado(), l = []; for (let i = 0; i < N; i++) if (S.ter[i] === T.RIO && !S.road[i]) l.push(i); l.sort((a, b) => hash(a, 733) - hash(b, 733)); const max = Math.min(40, Math.round(l.length / 70)); let n = 0;
  for (const i of l) { if (n >= max) break; let ag = 0; around(i, 1, q => { if (S.ter[q] < 2) ag++; }); if (ag < 5 || S.card.some(c => dist(c.i, i) < 11)) continue; S.card.push({ i, t: K[i] > 2 && ag > 8 ? 2 : 1, v: Math.round((.8 + hash(i, 734) * .2) * 100) / 100 }); n++; }
}
// Até onde o pescador rema: distância pela água da margem ao cardume. Quanto mais perto, menos viagem e mais peixe
let PQ = null;
function pesqueiro(b) {
  if (!S.card || !S.card.length) return null; if (!PQ || PQ.c !== S.card || PQ.ter !== S.ter) PQ = { c: S.card, ter: S.ter, m: new Map() }; let r = PQ.m.get(b.id);
  if (!r || r.i !== b.i) { r = { i: b.i, l: [] }; const q = [], de = new Map(), n = new Map(), al = new Map(S.card.map((c, k) => [c.i, k])); around(b.i, 1, j => { if (S.ter[j] < 2) { q.push(j); de.set(j, -1); n.set(j, 1); } }); for (let k = 0; k < q.length; k++) { const i = q[k], d = n.get(i); if (al.has(i)) { const p = []; for (let z = i; z !== -1; z = de.get(z)) p.push(z); r.l.push({ k: al.get(i), d, p: p.reverse() }); } if (d >= 26) continue; around(i, 1, j => { if (S.ter[j] < 2 && !de.has(j)) { de.set(j, i); n.set(j, d + 1); q.push(j); } }); } if (PQ.m.size > 400) PQ.m.clear(); PQ.m.set(b.id, r); }
  let o = null; for (const z of r.l) { const c = S.card[z.k], val = Math.exp(-Math.max(0, z.d - 2) / 9) * (1 - .75 * sujoEm(c.i)) * c.v * (.76 + c.t * .12); if (!o || val > o.val) o = { c, d: z.d, p: z.p, val }; } return o;
}
const fartura = b => { if (!S.card) return 1; const o = pesqueiro(b); return .4 + (o ? 1.1 * o.val : 0); }; // 0,4 longe de tudo; 1,5 em cima de um cardume cheio
const pescaCab = b => (aguaPerto(b.i) === 2 ? 11 : 7) * .8; // b.hs: a casinha do colono pesca de canoa na margem e não chega aos cardumes; estes são dos cais de pescadores
function pescaria() {
  if (!S.card) return; for (const c of S.card) c.e = 0; for (const b of ativos('pesca')) { const o = pesqueiro(b); if (o) o.c.e += peixe(b); }
  for (const c of S.card) { c.v = Math.round(Math.max(.05, Math.min(1, c.v + .06 * (1 + .5 * nLoc('ninhal')) * (1 - c.v) * (c.v + .15) - c.e * .00022 / c.t - .035 * sujoEm(c.i))) * 1000) / 1000; c.e = Math.round(c.e); if (c.v < .35 && c.e > 5 && !c.av) { c.av = 1; log('Um cardume está acabando de tanta pesca. Os barcos voltam mais vazios.', 'mau', c.i); } else if (c.v > .7) c.av = 0; }
}
// Jazidas: manchas de 5 a 9 casas, cada mineral no terreno que lhe convém
function jazidas() {
  const near = (i, t, r) => { let f = false; around(i, r, j => { if (S.ter[j] === t) f = true; }); return f; }, seeds = [];
  const fit = { 1: i => (S.fresh[i] <= 2 ? 2 : 0) + (near(i, T.MORRO, 3) ? 2 : 0), 2: i => near(i, T.MORRO, 2) ? 3 : 0, 3: i => S.fresh[i] <= 3 && S.ter[i] === T.CHAO ? 3 : 0, 4: i => near(i, T.MORRO, 2) || near(i, T.SERRA, 2) ? 3 : 0, 5: i => near(i, T.MORRO, 2) ? 3 : 0, 6: i => S.ter[i] === T.CHAO && S.fresh[i] > 4 && !near(i, T.MORRO, 3) ? 3 : 0 };
  for (const [q, n] of [[1, 3 + ri(3)], [2, 5], [3, 5], [4, 4 + ri(2)], [5, 4 + ri(2)], [6, 3 + ri(3)]]) for (let c = 0; c < n * (N > 20000 ? 2.4 : 1); c++) {
    let best = -1, at = -1; for (let t = 0; t < 700; t++) { const i = ri(N); if (S.ter[i] !== T.CHAO || (MASSA && !MASSA.has(i)) || S.rec[i] || dist(i, S.center) < 6 || seeds.some(z => dist(z, i) < 8)) continue; const v = fit[q](i) + rnd() * 1.5 - dist(i, S.center) * (c ? .004 : .02); if (v > best) { best = v; at = i; } }
    if (at < 0) continue; seeds.push(at); let m = 5 + ri(5); around(at, 2, j => { if (m > 0 && S.ter[j] === T.CHAO && !S.rec[j] && dist(j, at) < 2.3 && rnd() < .7) { S.rec[j] = q; m--; } }); S.rec[at] = q;
  }
}
function novo(name, seed, w = 256, h = 176, estilo = '', nivel = 1, ritmo = 1, inicio = START) {
  if (!ESTILOS[estilo]) estilo = ''; MASSA = null;
  tamanho(w, h);
  for (;; seed = (seed + 7919) | 0) {
    const z = () => new Array(N).fill(0);
    S = { v: 2, w: W, h: H, name, seed, r: seed, ini: inicio, fazV: 'nova', terV: 1, naus: [], parc: [], inv: [], sitC: {}, ocup: null, rit: ritmo, fx: {}, mod: {}, anais: [], tick: 0, ter: z(), mata: z(), fert: z(), fresh: z(), rec: z(), ouro: {}, wear: z(), road: z(), esg: z(), agu: z(), den: z(), dq: z(), epi: null, ench: null, plt: {}, bocas: [], tr: z(), zone: z(), b: z(), muro: z(), tomb: 0, q: 0, wk: 0, on: 0, vias: [], feito: {}, lib: null, rail: [], B: {}, next: 1,
      dif: nivel, money: DIF[nivel].din, support: 62, tax: { casa: 1, com: 1, min: 1 }, gas: { serv: 1, func: 1, cons: 1 }, div: 0, leis: {}, leiT: -99, est: { ali: 40, mad: 30, ped: 16, arg: 14, fer: 6 }, pol: {}, px: {}, com: {}, falta: [], ali: 1, seca: 0, br: z(), luz: z(), matO: null, fund: 0, pz: 0, fec: z(), mot: [], peri: 1, tum: 0, lxf: 0, lxb: 0, al: z(), ald: [], feras: [], exp: [], expT: -99, pico: 0, verm: 0, dec: {}, decT: {}, opo: [], rep: { agr: 0, ced: 0, per: 0, fo: 0, mortos: 0 }, era: 1, occ: {}, nome: 0, log: [], hist: [], snaps: [], works: [], marcos: {}, disp: 0, acc: 0, pop: 0,
      cool: 0, need: {}, center: 0, over: '', evt: [], removidas: 0, reconhecidas: 0, urbanizadas: 0, seen: {}, io: { in: {}, out: {}, net: 0 } };
    if (estilo) { S.estilo = estilo; terrenoE(estilo); } else terreno(); const mar = temMar();
    let best = -1e9; // Largo de fundação: chão firme, perto do rio e do mar
    for (let i = 0; i < N; i++) if (S.ter[i] === T.CHAO && X(i) > 5 && X(i) < W - 6 && Y(i) > 5 && Y(i) < H - 6) {
      let ok = 0, sea = 12, n5 = 0; around(i, 3, j => { const c = S.ter[j] === T.CHAO; ok += c; if (c && cheb(i, j) < 3) n5++; }); if (W > 64 && n5 < 25) continue; around(i, 9, j => { if (S.ter[j] === T.MAR) sea = Math.min(sea, cheb(i, j)); });
      let gr = 0; if (estilo) { const K = calado(); around(i, 8, j => { if (K[j] === 3 && S.ter[j] === T.RIO) gr = 1; }); }
      const v = ok * .2 + gr * 4 - (mar ? Math.abs(sea - 5) * 1.5 : 0) - Math.abs(S.fresh[i] - 4) * 1.2; if (v > best) { best = v; S.center = i; }
    }
    // Só vale se der para andar por uma boa área a partir do largo
    const q = [S.center], seen = new Set(q); for (let k = 0; k < q.length; k++) around(q[k], 1, j => { if (!seen.has(j) && S.ter[j] >= 1 && S.ter[j] < 4) { seen.add(j); q.push(j); } });
    if (best > 2 && q.length > N * (estilo ? ESTILOS[estilo][2] : .38)) { if (estilo) MASSA = seen; break; }
  }
  jazidas(); if (W > 64) { veios(); cardumes(); } aldeias(); MASSA = null; S.matO = S.mata.slice(); cardumesRio(); iniciaMundo(); needs(); if (S.ini < 1750) for (const a of S.ald) { a.p = Math.min(ALDMAX, Math.round(a.p * 1.25)); a.rel = Math.min(55, Math.round(a.rel * .6 + 22)); } return S; // a cidade só começa quando o jogador escolhe o lugar
}
// ---------- Fundação: um grupo de colonos acampa em volta do marco zero ----------
const praca = i => S.pz && cheb(i, S.center) <= 1;
function podeFundar(i) {
  if (!sabe(i)) return 'Ninguém conhece esta terra ainda. Escolha um lugar dentro da área descoberta.';
  const x = X(i), y = Y(i); if (x < 4 || y < 4 || x > W - 5 || y > H - 5) return 'Muito perto da borda do mapa.';
  if (S.ini < 1750) { let m = 0; around(i, 13, j => { if (S.ter[j] === T.MAR) m++; }); if (m < 6) return 'Longe demais do mar. Os navios precisam alcançar a vila.'; }
  let ok = 0; around(i, 2, j => { ok += S.ter[j] === T.CHAO && !S.al[j] && !S.rec[j]; }); if (ok < 25) return 'O marco zero precisa de 5 por 5 de chão firme, sem jazida: a praça e a rua em volta.';
  if (S.ald.some(a => dist(a.i, i) < 11)) return 'Aqui já vive uma aldeia. Escolha um lugar mais afastado.';
  const q = [i], v = new Set(q); for (let k = 0; k < q.length && q.length < 420; k++) around(q[k], 1, j => { if (!v.has(j) && S.ter[j] >= 1 && S.ter[j] < 4) { v.add(j); q.push(j); } }); return q.length < 420 ? 'Lugar isolado demais: a cidade não teria para onde crescer.' : '';
}
function avalia(i) { // o que o lugar oferece
  const cont = (r, f) => { let n = 0; around(i, r, j => { if (dist(i, j) <= r && f(j)) n++; }); return n; }, mar = (() => { let d = 99; around(i, 14, j => { if (S.ter[j] === T.MAR) d = Math.min(d, dist(i, j)); }); return d; })();
  const nav = (() => { const K = calado(); let m = 0; around(i, 8, j => { if (S.ter[j] === T.RIO && K[j] > m) m = K[j]; }); return m; })();
  return { agua: S.fresh[i], mar, nav, peixe: S.card ? Math.min(99, ...S.card.map(c => dist(c.i, i))) : 99, fert: cont(7, j => fertil(j) && S.ter[j] === T.CHAO), lenc: cont(7, lencol), mata: cont(7, j => S.mata[j]), morro: cont(7, j => S.ter[j] >= T.MORRO), rec: [...new Set(S.rec.map((q, j) => known(q) && dist(i, j) < 12 ? q : 0).filter(Boolean))], ald: S.ald.slice().sort((a, b) => dist(a.i, i) - dist(b.i, i))[0] };
}
function fundar(c) {
  const e = podeFundar(c); if (e) return e; S.center = c; S.fund = 1; S.pz = 1; S.pn = 1; revela(c, 22); S.est.ali = 95; around(c, 3, j => { S.mata[j] = 0; }); around(c, 2, j => { S.road[j] = R.TERRA; }); S.anel = 1; S.matO = S.mata.slice(); // praça no meio, rua em volta e as tendas espalhadas em volta, com a praça livre
  const lt = []; around(c, 8, i => { const d = cheb(i, c); if (d >= 5 && free(i) && !S.rec[i] && S.ter[i] === T.CHAO) lt.push([i, d + hash(i, 877) * 3]); }); lt.sort((a, b) => a[1] - b[1]); // tendas espalhadas, do mesmo lado do rio que a praça
  for (const [i] of lt) { const l = list('casa'); if (l.length >= 6) break; if (l.some(h => dist(h.i, i) < 4)) continue; const p = route(i, c); if (!p || p.some(j => S.ter[j] < 2)) continue; const h = put('casa', i, { f: 1, p: 5, l: 1 }); h.bar = h.bart = 14 + ri(16); walk(h, 2.2); }
  S.on = 1; needs(); for (let k = 0; k < 4; k++) addField(); log(S.ini < 1750 ? 'Trinta colonos desembarcam e fincam o marco zero.' : 'Trinta colonos fincam o marco zero e acampam em volta dele.', 'marco', c); if (S.ini < 1750) chegaNau('frota', 0, 1); needs(); snap(); desbloqueios(); return '';
}

// ---------- Aldeias: já estavam aqui. A relação depende do que a cidade faz ----------
const ALD = ['Aldeia da Pedra Alta', 'Aldeia do Rio Manso', 'Aldeia das Três Palmeiras', 'Aldeia da Lua Cheia', 'Aldeia do Vento Sul', 'Aldeia da Mata Funda', 'Aldeia das Garças', 'Aldeia do Barro Vermelho', 'Aldeia da Cachoeira', 'Aldeia do Jatobá', 'Aldeia da Serra Azul', 'Aldeia das Araras', 'Aldeia do Campo Aberto', 'Aldeia da Nascente', 'Aldeia do Urucum', 'Aldeia da Pedra Furada'], TERRA_AL = 7;
function aldeias(evita) {
  S.esq = []; S.novas = 1; S.ald = []; S.al = new Array(N).fill(0); const n = Math.max(2, Math.round(N > 20000 ? (MASSA ? Math.min(N, MASSA.size * 1.5) : N) / (S.ini < 1750 ? 3100 : 4100) : N / 2300)) + ri(2), nm = ri(ALD.length);
  for (let k = 0; k < n; k++) { let best = -1, at = -1; for (let t = 0; t < 900; t++) { const i = ri(N), x = X(i), y = Y(i); if (x < 3 || y < 3 || x > W - 4 || y > H - 4 || dist(i, S.center) < 15 || (MASSA && !MASSA.has(i)) || S.ald.some(a => dist(a.i, i) < 17) || (evita && evita.some(b => dist(b.i, i) < 13))) continue; let ok = 0, m = 0; around(i, 1, j => { ok += S.ter[j] === T.CHAO && !S.rec[j] && !S.b[j] && !S.road[j]; }); if (ok < 9) continue; around(i, 4, j => { m += S.mata[j]; }); const v = m / 20 + (S.fresh[i] <= 5 ? 2 : 0) + rnd(); if (v > best) { best = v; at = i; } }
    if (at < 0) continue; const id = S.ald.length + 1; S.ald.push({ id, n: ALD[(nm + k * 3) % ALD.length], i: at, p: ALDMIN + Math.round((ALDMAX - ALDMIN) * Math.pow(ri(1000) / 1000, 1.25)), rel: Math.round(-28 + rnd() * 75), trt: 0, com: 0, t: -9, inv: 0 }); around(at, 1, j => { S.al[j] = id; S.mata[j] = 0; }); }
}
const tratado = i => S.ald.find(a => a.trt && dist(a.i, i) <= TERRA_AL), humor = a => a.rel >= 35 ? 'amiga' : a.rel <= -35 ? 'hostil' : 'cautelosa';
const aldQuote = k => ({ m: Math.round({ pre: 25, com: 15, trt: 70 }[k] * Math.max(1, price() * .8)) });
function aldeia(k, id) {
  const a = S.ald.find(q => q.id === id); if (!a) return 'Esta aldeia já partiu.'; if (S.tick - a.t < 2) return 'Uma visita recente ainda está sendo discutida na aldeia. Espere alguns meses.';
  if (k === 'com' && !a.com && a.rel < 0) return 'A aldeia ainda não confia o bastante para comerciar.'; if (k === 'trt' && a.rel < 20) return 'Para um tratado, a relação precisa melhorar.';
  if (k === 'com' && a.com) { a.com = 0; a.rel -= 6; log(`${a.n}: as trocas são interrompidas.`, '', a.i); return ''; }
  const e = pay(aldQuote(k)); if (e) return e; a.t = S.tick; if (k === 'pre') { a.rel = Math.min(100, a.rel + (a.rel < -35 ? 11 : 16)); log(`${a.n} recebe uma visita com presentes.`, 'bom', a.i); }
  if (k === 'com') { a.com = 1; a.rel = Math.min(100, a.rel + 6); log(`${a.n} passa a trocar alimento e remédios com a cidade.`, 'bom', a.i); }
  if (k === 'trt') { a.trt = S.tick || 1; a.rel = Math.min(100, a.rel + 22); log(`Tratado com ${a.n}: suas terras ficam reconhecidas.`, 'marco', a.i); marcos(); } return '';
}
function terrasAld() { // a cada trimestre: quanto a cidade avançou sobre as terras de cada aldeia, e o que ela acha disso
  for (const a of S.ald) {
    let n = 0; const v = new Set(); around(a.i, TERRA_AL, j => { if (dist(j, a.i) > TERRA_AL) return; const b = S.b[j]; if (b && !v.has(b)) { v.add(b); n += S.B[b].k === 'roca' ? .6 : 1; } if (S.road[j] >= 2) n += .3; if (S.matO[j] && !S.mata[j] && !S.al[j]) n += .12; }); if (!S.terV) a.hab = n; n = Math.max(0, n - (a.hab || 0)); if (a.trt) { if (a.base === undefined) a.base = n; a.base = Math.min(a.base, n); n = Math.max(0, n - a.base - 3); } a.inv = n; // com tratado, só conta o que avançou depois dele
    const h0 = humor(a); a.rel += (a.com ? .5 : 0) + (a.trt ? .35 : 0) - Math.min(3.2, n * (a.trt ? .16 : .1)) + (Math.abs(a.rel) > 20 && n < 2 ? -Math.sign(a.rel) * .12 : 0); a.rel = Math.max(-100, Math.min(100, a.rel)); if (a.com && a.rel < -20) { a.com = 0; log(`${a.n} rompe as trocas com a cidade.`, 'mau', a.i); }
    const h1 = humor(a); if (h1 !== h0) log(h1 === 'hostil' ? `${a.n} se torna hostil: a cidade avança sobre suas terras.` : h1 === 'amiga' ? `${a.n} agora é amiga da cidade.` : `${a.n} volta à cautela.`, h1 === 'hostil' ? 'mau' : 'bom', a.i);
    if (a.rel <= -35 && !(a.medo > S.tick) && !a.ali && S.tick > 10 && !S.feras.some(f => f.al === a.id) && rnd() < .07 + (-a.rel - 35) / 500 && vezGrave()) { fezAld(1); invasor('ataque', a); }
    if (n > 42 && !a.trt) { a.foi = 1; around(a.i, 1, j => { S.al[j] = 0; }); log(`${a.n} parte para longe, empurrada pelo avanço da cidade.`, 'mau', a.i); bump(-3); }
  }
  S.terV = 1; S.ald = S.ald.filter(a => !a.foi); // partida de antes desta regra: o que já estava ocupado fica perdoado (a.hab)
}

// ---------- Ameaças que andam pelo mapa: feras saem da mata, guerreiros saem de aldeias hostis ----------
const FERA = { onca: { n: 'Onça', d: 'Ronda as casas perto da mata.' }, queixada: { n: 'Bando de queixadas', d: 'Procura lavouras para comer.' }, ataque: { n: 'Guerreiros', d: 'Vêm expulsar quem avançou sobre suas terras.' } };
const DEF = { forte: .5, fronteira: .7, fortemar: .25, barra: .3, casaforte: .25, torre: .3, guarda: .3, fortaleza: .5, quartel: .55, delegacia: .3, posto: .15 };
function defesa(i) { let p = 1; for (const k in DEF) for (const b of ativos(k)) if (dist(b.i, i) <= alc(b)) p *= 1 - DEF[k] * (k === 'torre' ? [1, 1.7, 2.5, 2.7, 2.9, 3.1][b.m || 0] : 1); return p < 1 ? 1 - p * (1 - .1 * nLoc('gruta')) : 0; }
function invasor(t, a) {
  const cs = list('casa'), rs = list('roca'); if (!cs.length) return; let de = a ? a.i : -1, alvo;
  if (t === 'queixada' && !rs.length) t = 'onca'; const base = t === 'queixada' ? rs : t === 'ataque' && rs.length && rnd() < .4 ? rs : cs;
  if (de < 0) { const b = base[ri(base.length)]; let best = 99; for (let k = 0; k < 300; k++) { const r0 = 22, i = I(Math.max(0, Math.min(W - 1, X(b.i) + ri(2 * r0 + 1) - r0)), Math.max(0, Math.min(H - 1, Y(b.i) + ri(2 * r0 + 1) - r0))), d = dist(i, b.i); if (S.mata[i] && !S.muro[i] && !dentro(i) && d > 6 && d < best) { let m = 0; around(i, 1, j => { m += S.mata[j]; }); if (m >= 6) { best = d; de = i; } } } if (de < 0) return; alvo = b; }
  else alvo = base.slice().sort((p, q) => dist(p.i, de) + (dentro(p.i) ? 14 : 0) - dist(q.i, de) - (dentro(q.i) ? 14 : 0))[ri(Math.min(5, base.length))];
  const p = route(de, alvo.i, 0, t === 'ataque' ? 9 : 5); if (!p || p.length < 3) return; const id = S.nf = (S.nf || 0) + 1; S.feras.push({ id, t, p, k: 0, g: 0, i: de, al: a ? a.id : 0, n: t === 'ataque' ? Math.max(4, Math.round(guerreiros(a) * (.55 + ri(8) * .05))) : t === 'queixada' ? 6 : 1 }); log(t === 'ataque' ? `Guerreiros de ${a.n} se aproximam.` : t === 'onca' ? 'Uma onça foi vista saindo da mata.' : 'Um bando de queixadas vem da mata.', 'mau', de); if (a) encontra(a); const am = t === 'ataque' && S.ald.filter(q => q.ali && q !== a && dist(q.i, alvo.i) < 70)[0]; if (am) { const f = S.feras[S.feras.length - 1]; f.n = Math.max(3, Math.round(f.n * .6)); log(`${am.n}, aliada, embosca parte dos guerreiros no caminho.`, 'bom', am.i); } if (t === 'ataque') S.evt.push('ataque');
}
// Quem recua volta andando por onde veio. Ninguém some no meio do mapa.
const recua = (f, m, t = 'bom') => { baixasA(f); f.volta = 1; f.luta = 0; log(m, t, f.i); if (f.al) { const a = S.ald.find(q => q.id === f.al); if (a) a.rel += 2; } };
const velF = (f, r = passoAg()) => VEL[f.t] * r, VEL = { forca: .6, ataque: .6, onca: .8, queixada: .8 }, semanas = f => Math.max(1, Math.ceil((f.p.length - 2 - (f.g ?? f.k ?? 0)) / velF(f)) + (f.cer && f.cer < (f.cl || 6) ? (f.cl || 6) - f.cer : 0));
const quem = f => { const a = S.ald.find(q => q.id === f.al); return eForca(f) ? feraN(f) + ({ bando: '', est: '' }[f.q] ?? '') : f.t === 'ataque' ? `Os guerreiros${a ? ' de ' + a.n : ''}` : f.t === 'onca' ? 'A onça' : 'O bando de queixadas'; }, plural = (f, a, b) => f.t === 'ataque' || eForca(f) ? a : b;
function feras() { const n = Math.max(1, Math.ceil(passoAg() - .05)); for (let k = 0; k < n && S.feras.length; k++) ferasP(passoAg() / n, k); } // uma semana de movimento, em trechos curtos para ninguém pular um muro
function ferasP(ra, k0) {
  for (const f of S.feras) {
    if (f.g === undefined) f.g = f.k || 0; f.n0 = f.n0 || f.n; if (!k0) f.g0 = f.g; const L = f.p.length;
    if (f.volta) { f.g -= 1.1 * ra; f.i = f.p[Math.max(0, Math.floor(f.g))]; if (f.g <= 0) f.fim = 1; continue; }
    if (f.luta) continue; // combate com a tropa: ninguém avança
    const at = f.t === 'ataque' || eForca(f), j = f.p[Math.min(Math.floor(f.g + velF(f, ra)), L - 1)], d = defesa(f.i);
    if (at && d) { f.n -= d * (.3 + rnd() * .5) * (1 + (eForca(f) ? f.n0 * .045 : Math.max(0, f.n0 - 10) * .03)) * ra; if (!f.tiro) { f.tiro = 1; log(eForca(f) ? 'Os canhões e as torres abrem fogo sobre a tropa.' : 'Vigias atiram nos guerreiros que se aproximam.', '', f.i); } if (f.n <= f.n0 * .45) { recua(f, `${quem(f)} perdem gente para as torres e guardas e recuam.`); continue; } }
    if (!at && ativos('caca').some(b => dist(b.i, f.i) <= 9) && rnd() < .45) { recua(f, `Caçadores espantam ${f.t === 'onca' ? 'a onça' : 'as queixadas'} de volta para a mata.`); continue; }
    if (!at && d && rnd() < d * .5) { recua(f, `${quem(f)} se assusta com a vigia e volta para a mata.`); continue; }
    const agua = !S.muro[j] && !S.muro[f.i] && dentro(j) && !dentro(f.i); // tenta entrar pela água ou serra que fecha o cerco
    if ((S.muro[j] || agua) && j !== f.i) {
      if (!at) { if (rnd() < (S.road[j] || agua ? .75 : .95)) { recua(f, `${agua ? 'O cerco' : S.muro[j] === 2 ? 'A paliçada' : 'A muralha'} barra o caminho: ${quem(f).toLowerCase()} volta.`); continue; } }
      else { const pa = S.muro[j] === 2 || (agua && !S.muro.includes(1)), nm = pa ? 'paliçada' : 'muralha', fo = (S.fos || {})[j], cl = f.cl = (pa ? 4 : 6) + (fo ? 3 : 0); /* b.hs: fosso e torres */ f.cer = (f.cer || 0) + 1; if (f.cer === 1) log(`${quem(f)} cercam a ${nm}.`, 'mau', f.i); if (f.cer < cl) continue; if (f.cer === cl && rnd() < (S.road[j] ? (S.gat || {})[j] === 2 ? .85 : .5 : .75) - (pa ? .1 : 0) + (fo ? .12 : 0)) { recua(f, `A ${nm} resiste ao cerco. ${quem(f)} vão embora.`); continue; } if (S.muro[j] === 2) { S.muro[j] = 0; log(`${quem(f)}: uma brecha se abre na paliçada.`, 'mau', j); } }
    }
    f.g = Math.min(L - 1, f.g + velF(f, ra)); f.k = Math.floor(f.g); f.i = f.p[f.k]; if (f.k < L - 2) continue;
    f.volta = 1; const pega = h => dist(h.i, f.i) < 5 && (dentro(f.i) || !dentro(h.i)); /* de fora do cerco, só alcança quem está fora */ const casas = list('casa').filter(pega).sort((a, b) => dist(a.i, f.i) - dist(b.i, f.i)), rocas = list('roca').filter(pega); if (eForca(f)) { tomaCidade(f, casas, rocas); continue; }
    if (f.t === 'onca') { const h = casas[0]; if (h) { h.p = Math.max(1, h.p - 1); bump(-1.5); log('Onça ataca perto das casas: uma pessoa morre.', 'mau', h.i); } }
    if (f.t === 'queixada') { const q = rocas.slice(0, 1 + ri(2)); q.forEach(kill); S.est.ali = Math.max(0, (S.est.ali || 0) - 15); if (q.length) log(`Queixadas destroem ${q.length} ${q.length > 1 ? 'roças' : 'roça'}.`, 'mau', f.i); }
    if (at) { baixasA(f); const q = casas.slice(0, 1 + ri(Math.max(1, Math.min(Math.max(3, Math.round(list('casa').length * .2)), Math.ceil(f.n / 5))))); let m = 0; S.qm = q.map(h => h.i); S.qmT = (S.qmT || 0) + 1; q.forEach(h => { m += 1 + ri(2); S.disp += fam(h) * .8; kill(h); }); rocas.slice(0, 2).forEach(kill); bump(-5); const a = S.ald.find(z => z.id === f.al); if (a) a.rel += 7; log(`Ataque à borda da cidade: ${m} ${m === 1 ? 'morto' : 'mortos'} e ${q.length} ${q.length === 1 ? 'casa queimada' : 'casas queimadas'}.`, 'mau', f.i); needs(); }
  }
  if (S.feras.some(f => f.fim)) S.feras = S.feras.filter(f => !f.fim);
}
// ---------- Defesa: tropas saem dos quartéis e guardas ao encontro da ameaça ----------
const BASE = { fronteira: { n: 18, q: 1.35, v: 2 }, forte: { n: 10, q: 1.25, v: 1 }, fortemar: { n: 6, q: 1.15, v: 1 }, barra: { n: 14, q: 1.3, v: 1 }, casaforte: { n: 5, q: 1.05, v: 1 }, quartel: { n: 14, q: 1.3, v: 2 }, fortaleza: { n: 12, q: 1.25, v: 1 }, guarda: { n: 7, q: 1.1, v: 1 }, delegacia: { n: 7, q: 1.1, v: 1 }, posto: { n: 4, q: 1, v: 1 } };
// Homens de cada posto: prontos (sd), recrutas em treino (rc) e os que estão na rua
const efetivo = b => BASE[b.k].n * BASE[b.k].v + (b.tx || 0), homens = b => b.sd === undefined ? efetivo(b) : b.sd, naRua = b => S.esq.reduce((a, x) => a + (x.b === b.id ? x.n : 0), 0) + S.exp.reduce((a, x) => a + (x.b === b.id ? x.tk || 0 : 0), 0), faltamR = b => Math.max(0, Math.round(efetivo(b) - homens(b) - (b.rc || 0) - naRua(b)));
const alistaQuote = b => ({ m: Math.round(1.2 * faltamR(b) * Math.max(1, price() * .7)) });
function alistar(b) { const n = faltamR(b); if (!n) return 'O efetivo já está completo.'; const e = pay(alistaQuote(b)); if (e) return e; b.rc = (b.rc || 0) + n; bump(-.5); log(`${n} ${n > 1 ? 'recrutas se apresentam' : 'recruta se apresenta'} para treinar.`, '', b.i); return ''; }
function treino() { for (const b of Object.keys(BASE).flatMap(ativos)) { if (b.sd === undefined && !b.rc) continue; const g = Math.ceil((b.rc || 0) / 2); b.sd = Math.min(efetivo(b), homens(b) + g); b.rc = (b.rc || 0) - g; const f = faltamR(b); if (f) b.rc += Math.min(f, (b.k === 'quartel' ? 2 : 1) + (S.support > 60 ? 1 : 0)); if (b.sd >= efetivo(b)) { delete b.sd; delete b.rc; } } }
const vagas = () => Object.keys(BASE).flatMap(ativos).filter(b => homens(b) >= 1), aptas = f => vagas().sort((a, b) => dist(a.i, f.i) - BASE[a.k].n - dist(b.i, f.i) + BASE[b.k].n);
const cacaQuote = () => ({ m: Math.round(15 * Math.max(1, price() * .7)) });
const alvoVivo = id => S.feras.find(q => q.id === id && !q.volta && !q.fim);
function semTropa() { return !Object.keys(BASE).some(tem) ? 'Construa um forte, uma casa da guarda ou um quartel para ter tropa.' : !vagas().length ? 'Não há soldados prontos: a tropa está na rua ou em treino. Aliste recrutas ou construa mais quartéis.' : ''; }
function milicia(id) {
  const f = alvoVivo(id); if (!f) return 'A ameaça já passou.'; if (S.esq.some(x => x.mil && x.f === id && !x.volta)) return 'Já há moradores a caminho.'; const h = nearest(f.p[f.p.length - 1], list('casa').filter(q => q.p > 2)); if (!h) return 'Não há moradores para formar uma milícia.';
  const e = pay(cacaQuote()); if (e) return e; const n = 5 + Math.min(eForca(f) ? 32 : 45, Math.floor(S.pop / (eForca(f) ? 60 : 9))); S.esq.push({ id: S.nf = (S.nf || 0) + 1, f: id, mil: 1, i: h.i, bi: h.i, n, n0: n, q: .75 }); log(`${n} moradores se armam e vão ao encontro da ameaça.`, '', h.i); return '';
}
function recolher2(id) { const x = S.esq.filter(q => q.f === id && !q.volta); if (!x.length) return 'Não há tropa em marcha.'; x.forEach(q => { q.volta = 1; }); return ''; }
function volta(x) { x.volta = 1; x.luta = 0; const d = Math.round(x.n0 - x.n), hs = list('casa').slice(0, 30); if (d > 0) hs.forEach(h => { h.p = Math.max(1, h.p - d / hs.length); }); return d; }
const mortosT = d => d > 0 ? ` ${d} ${d > 1 ? 'homens morrem' : 'homem morre'} do nosso lado.` : ' Ninguém morre do nosso lado.';
function combate(x, f, pt = 1) { // pt: parte do inimigo que este grupo enfrenta
  if (!f.lg && gentA(f)) { f.lg = 1; log(`Começa o combate: ${Math.round(S.esq.reduce((a, q) => a + (q.f === f.id && !q.volta ? q.n : 0), 0))} do nosso lado contra ${Math.round(f.n)}.`, 'mau', f.i); }
  x.luta = 1; f.luta = 1;
  if (f.t !== 'ataque' && !eForca(f)) { if (rnd() < .4 + x.n * x.q * .04) { recua(f, `${quem(f)} foge da ${x.mil ? 'milícia' : 'tropa'} e volta para a mata.`); x.volta = 1; x.luta = 0; } else x.n = Math.max(1, x.n - 1); }
  else {
    const nos = x.n * x.q * (1 + .12 * nLoc('gruta')), eles = f.n; const rt = Math.min(2.5, passoAg()); f.n -= nos * (.033 + rnd() * .036) * rt; x.n -= eles * (.018 + rnd() * .0235) * pt * rt;
    if (f.n <= f.n0 * .45) { f.n = Math.max(1, f.n); recua(f, `A ${x.mil ? 'milícia' : 'tropa'} vence o combate, e o inimigo recua.${mortosT(volta(x))}`); bump(1.5); return; }
  }
  if (x.n <= x.n0 * .4) { x.n = Math.max(1, x.n); log(`A ${x.mil ? 'milícia' : 'tropa'} é derrotada e recua.${mortosT(volta(x))}`, 'mau', x.i); bump(-1); }
}
const VISTAT = 5; // tropa e milícia abrem o mapa por onde passam
function esquadras() {
  for (const f of S.feras) f.luta = 0;
  for (const x of S.esq) {
    x.s = null; x.luta = 0; const f = x.volta ? null : alvoVivo(x.f); if (!f && !x.volta) x.volta = 1; if (f && dist(x.i, f.i) <= 1.5) { const j = S.esq.filter(q => q.f === f.id && !q.volta && dist(q.i, f.i) <= 1.5); combate(x, f, x.n / Math.max(1, j.reduce((a, q) => a + q.n, 0))); continue; }
    if (x.volta && dist(x.i, x.bi) <= 1.5) { x.fim = 1; continue; } const al = f ? reune(x, f) : x.bi; if (f && al !== f.i && dist(x.i, al) <= 1.5) continue; const p = route(x.i, al, 0, 8) || route(x.i, al, 0, 9) || route(x.i, al, 0, 1); if (!p || p.length < 2) { x.fim = 1; continue; }
    const k = Math.min(Math.max(1, Math.round(2 * passoAg())), p.length - 1); x.s = p.slice(0, k + 1); x.r = f ? p.length - 1 : 0; x.i = p[k]; for (const q of x.s) revela(q, VISTAT);
  }
  for (const x of S.esq) if (x.fim && x.b && S.B[x.b]) { const b = S.B[x.b]; b.sd = Math.min(efetivo(b), homens(b) + Math.round(x.n)); }
  if (S.esq.some(x => x.fim)) S.esq = S.esq.filter(x => !x.fim);
}
// ---------- Expedição armada: possível, cara e lembrada por todos ----------
const expQuote = () => ({ m: Math.round(180 * Math.max(1, price() * .8)) });
const expForca = a => Math.max(.12, Math.min(.8, .25 + tropa() * .085 - guerreiros(a) / 95));
function expFalta(a) { return a.trt ? 'Há um tratado com esta aldeia.' : a.rel > -35 ? 'Só contra uma aldeia hostil.' : tropa() < 2 ? 'Exige quartel, castelo-fortaleza ou duas casas da guarda.' : S.exp.length ? 'Já há uma expedição a caminho.' : S.tick - (S.expT || -99) < 8 ? 'A tropa ainda se recompõe da última expedição.' : ''; }
function expedicao(id) {
  const a = S.ald.find(q => q.id === id); if (!a) return 'Esta aldeia já partiu.'; const f = expFalta(a); if (f) return f;
  const base = [...ativos('quartel'), ...ativos('fortaleza'), ...ativos('guarda')].sort((p, q) => dist(p.i, a.i) - dist(q.i, a.i))[0]; if (!base) return 'Não há de onde a tropa partir.'; const p = route(base.i, a.i, 0, 8) || route(base.i, a.i, 0, 9) || route(base.i, a.i, 0, 1); if (!p || p.length < 3) return 'Não há caminho até a aldeia.';
  const e = pay(expQuote()); if (e) return e; const nx = 8 + Math.min(14, tropa() * 2), tk = Math.min(nx, Math.round(homens(base))); base.sd = homens(base) - tk; S.exp.push({ al: id, p, k: 0, i: base.i, n: nx, b: base.id, tk }); S.expT = S.tick; bump(-3); log(`Uma expedição armada parte contra ${a.n}.`, 'mau', base.i); return '';
}
function chamarExp() { if (!S.exp.length) return 'Não há expedição em marcha.'; const x = S.exp.pop(); if (S.B[x.b]) S.B[x.b].sd = Math.min(efetivo(S.B[x.b]), homens(S.B[x.b]) + x.tk); log('A expedição é chamada de volta antes do confronto.', 'bom', x.i); return ''; }
function marcha() {
  for (const x of S.exp) {
    const a = S.ald.find(q => q.id === x.al); if (!a) { x.fim = 1; continue; } x.f0 = x.f ?? x.k; x.f = Math.min(x.p.length - 1, x.f0 + passoAg()); x.k = Math.floor(x.f); x.i = x.p[Math.min(x.k, x.p.length - 1)]; for (let q = Math.floor(x.f0); q <= x.k; q++) revela(x.p[q], VISTAT); if (x.k < x.p.length - 2) continue;
    x.fim = 1; const ok = rnd() < expForca(a), nosso = Math.max(2, Math.round(x.n * (ok ? .2 : .55))), deles = Math.max(2, Math.round(a.p * (ok ? .22 : .07))), bq = S.B[x.b]; if (bq) { bq.sd = Math.min(efetivo(bq), homens(bq) + Math.max(0, x.tk - nosso)); x.tk = 0; } const hs = list('casa').slice(0, 40);
    hs.forEach(h => { h.p = Math.max(1, h.p - nosso / Math.max(1, hs.length)); }); S.rep.exp = (S.rep.exp || 0) + 1; S.rep.mA = (S.rep.mA || 0) + deles; S.rep.mC = (S.rep.mC || 0) + nosso;
    for (const b of S.ald) if (b !== a) { b.rel = Math.max(-100, b.rel - 42); b.com = 0; if (b.trt && b.rel < 0) { b.trt = 0; b.base = undefined; } } const lb = opo('liberais'); if (lb) lb.m += .15;
    if (ok) { bump(-9); a.foi = 1; around(a.i, 1, j => { S.al[j] = 0; }); log(`${a.n} é destruída pela expedição. ${deles} indígenas e ${nosso} homens da tropa morrem; os sobreviventes fogem.`, 'mau', a.i); S.expR = `${a.n} deixa de existir. ${deles} indígenas foram mortos, e os sobreviventes fugiram. ${nosso} homens da tropa morreram.`; }
    else { bump(-13); a.p = Math.max(10, a.p - deles); a.rel = -100; log(`A expedição contra ${a.n} é derrotada: ${nosso} homens da tropa e ${deles} indígenas morrem.`, 'mau', a.i); S.expR = `A tropa foi derrotada. ${nosso} homens e ${deles} indígenas morreram. ${a.n} deve revidar.`; invasor('ataque', a); }
    S.evt.push('exped');
  }
  if (S.exp.some(x => x.fim)) { S.exp = S.exp.filter(x => !x.fim); S.ald = S.ald.filter(a => !a.foi); needs(); }
}
function selva() {
  if (S.tick < 5 || S.feras.length > 2) return; const hs = list('casa'); if (!hs.length) return; let m = 0; const am = hs.slice(0, 60); am.forEach(h => { let q = 0; around(h.i, 4, j => { q += S.mata[j]; }); if (q > 12) m++; });
  const amiga = S.ald.some(a => a.rel >= 35); if (rnd() < (.03 + .15 * m / am.length) * (amiga ? .6 : 1) * (year() > 1870 ? .3 : 1) * Math.min(1, passoAg())) invasor(rnd() < .5 ? 'onca' : 'queixada');
}

const free = i => dry(i) && !S.muro[i] && S.dq[i] !== 1 && !S.b[i] && !S.road[i] && i !== S.center && !S.al[i];
// Terreno ocupado por construção, em células (largura, fundo). O que não está aqui ocupa uma só.
const TAM = { mulas: [2, 2], cocheira: [2, 2], patiocg: [4, 2], garagem: [3, 2], galpaolog: [5, 3], fazenda: [3, 2], forte: [3, 3], fortemar: [2, 2], fronteira: [5, 5], barra: [3, 3], feitoria: [3, 2], casaforte: [2, 2], farinha: [2, 2], donatario: [3, 2], colegio: [3, 3], estaleiro: [2, 2], rancho: [3, 2], curral: [2, 2], fundicao: [2, 2], conjunto: [4, 3], terminal: [4, 2], viaduto: [6, 2], metro: [2, 1], shopping: [5, 3], edificio: [2, 2], estadio: [5, 5], tvtorre: [2, 2], subest: [2, 2], recicla: [3, 2], regional: [4, 3], parquelin: [6, 2], polotec: [4, 3], eolico: [5, 2], solar: [5, 3], vlt: [4, 2], madeireira: [3, 2], fluvial: [2, 2], capela: [2, 2], feira: [2, 2], jardim: [2, 2], camara: [2, 2], porto: [3, 3], esgoto: [2, 2], sumidouro: [2, 2], estacao: [3, 2], guarda: [2, 1], fortaleza: [3, 3], quartel: [3, 2], delegacia: [2, 1], prisao: [3, 3], bombeiros: [2, 1], hospital: [3, 2], faculdade: [3, 2], clinica: [2, 2], pesquisa: [3, 2], fabrica: [2, 2], igreja: [3, 2], convento: [3, 3], catedral: [4, 4], horto: [3, 3], parque: [4, 3], campo: [3, 2], bosque: [5, 4], cartorio: [2, 1], tesouro: [2, 2], correio: [2, 1], engenho: [3, 2], acude: [3, 3], silo: [2, 1], armazem: [2, 2], defesac: [2, 2], alfandega: [3, 2], prefeitura: [3, 2], minind: [3, 2], mincom: [3, 2], captacao: [2, 1], eta: [3, 2], aeroporto: [7, 3], forum: [3, 2], secretaria: [2, 2], palacio: [4, 3], centro: [3, 3], escola: [2, 1], liceu: [3, 2], universidade: [4, 3], teatro: [3, 2], biblioteca: [2, 2], museu: [3, 2], cinema: [2, 1], lavadouro: [2, 1], celeiro: [2, 1], matadouro: [3, 2], reservat: [3, 2], bondes: [3, 2], coleta: [2, 1], usina: [3, 2], telefone: [2, 1], asilo: [2, 2], maternidade: [2, 2] };
const COSTA = { porto: 1, pesca: 1, fluvial: 1, estaleiro: 1, bateria: 1, fortemar: 1, barra: 1 }, SOMAR = { porto: 1, estaleiro: 1, bateria: 1, fortemar: 1, barra: 1 }, tamN = k => { const t = TAM[k] || [1, 1]; return t[0] * t[1] === 1 ? '' : `${t[0]} por ${t[1]}`; };
const juntoMar = i => { let f = false; around(i, 1, j => { if (S.ter[j] === T.MAR) f = true; }); return f; };
const juntoRio = i => { const K = calado(); let f = false; around(i, 1, j => { if (K[j] > 1 && S.ter[j] === T.RIO) f = true; }); return f; }, naBeira = (k, i) => SOMAR[k] ? juntoMar(i) : k === 'fluvial' ? juntoRio(i) : juntoMar(i) || juntoRio(i);
// Encontra as células do prédio em volta do ponto escolhido, começando pela posição centrada
// ---------- Alinhamento: para que lado corre a via mais próxima ----------
const LIGA = [[1, 0], [0, 1], [-1, 0], [0, -1], [1, 1], [-1, 1], [-1, -1], [1, -1]], centroC = i => [X(i), Y(i)];
// A rua que contorna a praça só entra nela pelos quatro lados
const semLiga = (i, j) => { if (S.ave && separaAve(i, j)) return true; /* b.hs: canteiro da avenida */ if (!S.anel) return false; const a = cheb(i, S.center), b = cheb(j, S.center); return Math.min(a, b) === 1 && Math.max(a, b) === 2 && X(i) !== X(S.center) && Y(i) !== Y(S.center); };
const ligados = (i, min) => { const x = X(i), y = Y(i), o = []; for (const [p, q] of LIGA) { if (!inside(x + p, y + q)) continue; const j = I(x + p, y + q); if (S.road[j] >= min && !semLiga(i, j) && !(p && q && (S.road[I(x + p, y)] >= min || S.road[I(x, y + q)] >= min))) o.push(j); } return o; };
// Para onde vai a via que sai de i por j: anda alguns trechos, sempre em frente, e devolve a direção geral
function segue(i, j, min, passos = 5) {
  let ant = i, at = j; for (let k = 1; k < passos; k++) { const dx = X(at) - X(i), dy = Y(at) - Y(i), l = Math.hypot(dx, dy) || 1; let m = .5, n = -1; for (const c of ligados(at, min)) if (c !== ant && c !== i) { const ex = X(c) - X(at), ey = Y(c) - Y(at), z = (dx * ex + dy * ey) / l / Math.hypot(ex, ey) + ((X(c) - X(i)) * dx + (Y(c) - Y(i)) * dy) / l / Math.hypot(X(c) - X(i), Y(c) - Y(i)); if (z / 2 > m) { m = z / 2; n = c; } } if (n < 0) break; ant = at; at = n; }
  const dx = X(at) - X(i), dy = Y(at) - Y(i), l = Math.hypot(dx, dy) || 1; return [dx / l, dy / l];
}
// x, y em células. Devolve o ângulo da via, a direção até ela e a distância; pos diz onde cada trecho está desenhado
function rumoVia(x, y, R, min = 3, pos = centroC) {
  const L = [], x0 = Math.round(x), y0 = Math.round(y), e = Math.ceil(R); for (let b = Math.max(0, y0 - e); b <= Math.min(H - 1, y0 + e); b++) for (let a = Math.max(0, x0 - e); a <= Math.min(W - 1, x0 + e); a++) { const j = I(a, b); if (S.road[j] < min) continue; const [u, v] = pos(j), d = Math.hypot(u - x, v - y); if (d < R) L.push([d, j]); }
  L.sort((p, q) => p[0] - q[0]); let o = null, best = -1e9; // perto de cruzamento, compara alguns trechos e fica com a via mais contínua
  for (const [d, j] of L.slice(0, 7)) { if (d > L[0][0] + 1.7) break; const r = rumoDe(x, y, j, min, pos); if (!r) continue; const v = r.n - r.e * 6 - d * 2.2; if (v > best) { best = v; o = r; } if (o === r && r.n > 10 && r.e < .55 && !r.x) break; }
  return o;
}
function rumoDe(x, y, r, min, pos) {
  const v0 = ligados(r, min); if (!v0.length) return null; const p0 = pos(r);
  let A = v0[0], B = -1; if (v0.length > 1) { let best = 9; for (let a = 0; a < v0.length; a++) for (let b = a + 1; b < v0.length; b++) { const p = segue(r, v0[a], min), q = segue(r, v0[b], min), c = p[0] * q[0] + p[1] * q[1]; if (c < best) { best = c; A = v0[a]; B = v0[b]; } } if (best > -.35) B = -1; }
  const pts = [p0], lados = [[r, A]]; if (B >= 0) lados.push([r, B]); const desvio = q => { let far = 0; const a = q[0], b = q[q.length - 1], l = Math.hypot(b[0] - a[0], b[1] - a[1]) || 1; for (const p of q) far = Math.max(far, Math.abs((p[0] - a[0]) * (b[1] - a[1]) - (p[1] - a[1]) * (b[0] - a[0])) / l); return far; };
  for (let k = 0; k < 7; k++) lados.forEach((l, n) => { if (!l) return; const [ant, i] = l, q = n ? [pos(i), ...pts] : [...pts, pos(i)]; if (k > 1 && desvio(q) > .72) { lados[n] = null; return; } n ? pts.unshift(pos(i)) : pts.push(pos(i)); let m = .3, j = -1; const e = n ? q.slice(0, 5).reverse() : q.slice(-5), d = [e[e.length - 1][0] - e[0][0], e[e.length - 1][1] - e[0][1]], dl = Math.hypot(d[0], d[1]) || 1; for (const c of ligados(i, min)) if (c !== ant) { const f = segue(i, c, min, 3), z = (d[0] * f[0] + d[1] * f[1]) / dl; if (z > m) { m = z; j = c; } } lados[n] = j < 0 ? null : [i, j]; });
  let mx = 0, my = 0; for (const p of pts) { mx += p[0]; my += p[1]; } mx /= pts.length; my /= pts.length; let xx = 0, yy = 0, xy = 0; for (const p of pts) { const a = p[0] - mx, b = p[1] - my; xx += a * a; yy += b * b; xy += a * b; } const a = .5 * Math.atan2(2 * xy, xx - yy); let nx = -Math.sin(a), ny = Math.cos(a), d = (mx - x) * nx + (my - y) * ny; if (d < 0) { nx = -nx; ny = -ny; d = -d; }
  let er = 0; for (const p of pts) er = Math.max(er, Math.abs((p[0] - mx) * nx + (p[1] - my) * ny)); return { a, nx, ny, d, r, n: pts.length, e: er, x: v0.length > 2 };
}
// Melhor giro para um prédio de w por h: encosta um lado na via, de preferência a fachada, sem virar de costas para quem olha
// Escolhe o lado: a frente (+v) olha para a rua. Com aw e ah, só vale um giro que caiba no terreno já ocupado
function girar(r, w, h, aw = 0, ah = 0) {
  let best = -9, o = 0; for (let k = 0; k < 4; k++) { let a = r.a + k * Math.PI / 2; a = Math.atan2(Math.sin(a), Math.cos(a)); if (aw && w !== h && (Math.abs(Math.sin(a)) > .71) !== (aw !== w)) continue; const f = -Math.sin(a) * r.nx + Math.cos(a) * r.ny, v = (f > .7 ? 1.4 : f > -.3 ? .2 : 0) + (w > h && k % 2 === 0 ? .3 : 0) - Math.abs(a) * .03; if (v > best) { best = v; o = a; } } return o;
}
// Ao lado de via inclinada o terreno também se inclina: ocupa as células que ficam debaixo do prédio girado
function encaixeG(k, i, ok) {
  const [w, h] = TAM[k]; if (w * h < 2 || COSTA[k]) return null; const x = X(i), y = Y(i), r = rumoVia(x, y, Math.max(w, h) / 2 + 3); if (!r) return null; const a = girar(r, w, h); if (Math.abs(Math.sin(2 * a)) < .23) return null; // via reta: o terreno segue a grade
  const ca = Math.cos(a), sa = Math.sin(a), fundo = Math.abs(-sa * r.nx + ca * r.ny) > .7 ? h / 2 : w / 2, tx = -r.ny, ty = r.nx, enc = .5 + fundo, d = r.d <= enc + 1.3 ? [enc, enc + .3, enc + .6, enc + .95] : [r.d, r.d + .4, r.d - .4];
  for (const q of d) for (const s of [0, .3, -.3, .6, -.6, 1, -1, 1.5, -1.5]) { const cx = x + (r.d - q) * r.nx + s * tx, cy = y + (r.d - q) * r.ny + s * ty, c = [], e = Math.ceil(Math.hypot(w, h) / 2); let v = true;
    for (let b = Math.round(cy) - e; b <= Math.round(cy) + e && v; b++) for (let z = Math.round(cx) - e; z <= Math.round(cx) + e; z++) { const u = (z - cx) * ca + (b - cy) * sa, o = -(z - cx) * sa + (b - cy) * ca; if (Math.abs(u) > w / 2 - .06 || Math.abs(o) > h / 2 - .06) continue; if (!ok(z, b)) { v = false; break; } c.push(I(z, b)); }
    if (v && c.length >= w * h * .55) { c.g = [cx, cy, a].map(n => Math.round(n * 1000) / 1000); return c; } }
  return null;
}
function encaixe(k, i, id = 0) {
  const [w, h] = TAM[k] || [1, 1], x = X(i), y = Y(i), ok = (a, b) => { if (!inside(a, b)) return false; const c = I(a, b), o = S.B[S.b[c]]; return dry(c) && !S.road[c] && !S.muro[c] && S.dq[c] !== 1 && !S.al[c] && S.zone[c] < 7 && c !== S.center && (!o || o.k === 'roca' || o.id === id); };
  if (!ok(x, y)) return null; if (TAM[k]) { const c = encaixeG(k, i, ok); if (c) return c; } const vz = TAM[k] && !COSTA[k] && w !== h && rumoVia(x, y, Math.max(w, h) / 2 + 3), pe = vz && Math.abs(Math.sin(girar(vz, w, h))) > .71; const op = []; for (const [p, q] of w === h ? [[w, h]] : [[w, h], [h, w]]) for (let a = 0; a < p; a++) for (let b = 0; b < q; b++) op.push([p, q, a, b, Math.abs(a - (p - 1) / 2) + Math.abs(b - (q - 1) / 2) + ((p === w) !== !!pe ? 0 : .6)]);
  op.sort((a, b) => a[4] - b[4]);
  for (const [p, q, a, b] of op) { const c = []; let v = true; for (let n = 0; n < q && v; n++) for (let m = 0; m < p; m++) { if (!ok(x - a + m, y - b + n)) { v = false; break; } c.push(I(x - a + m, y - b + n)); } if (v && (!COSTA[k] || c.some(j => naBeira(k, j)))) return c; }
  return null;
}
function put(k, i, o = {}) {
  const id = S.next++; if (!('c' in o)) { const c = TAM[k] && encaixe(k, i); if (c) { o.c = c; if (c.g) o.g = c.g; const m = c.reduce((a, j) => [a[0] + X(j), a[1] + Y(j)], [0, 0]); i = c.reduce((a, j) => Math.hypot(X(j) - m[0] / c.length, Y(j) - m[1] / c.length) < Math.hypot(X(a) - m[0] / c.length, Y(a) - m[1] / c.length) - .01 ? j : a, c[0]); } }
  if (!o.c) delete o.c; const cs = o.c || [i]; cs.forEach(j => { const v = S.B[S.b[j]]; if (v) kill(v); });
  S.B[id] = { id, k, i, born: S.tick, ...o }; if (IDX && IDX.B === S.B) { const l = IDX.m.get(k); l ? l.push(S.B[id]) : IDX.m.set(k, [S.B[id]]); } if (S.on) { const m = PUB[k] ? PUB[k].m : PRAZO_OBRA[k] || 3 + ri(3); S.B[id].ob = S.B[id].obt = Math.round(m * 4 * (o.ex ? .5 : 1)); if (k === 'casa') S.B[id].p = 0; }
  cs.forEach(j => { S.b[j] = id; S.mata[j] = 0; }); return S.B[id];
}
const celulas = b => b.c || [b.i];
function kill(b) { if (b.hs) return; celulas(b).forEach(j => { if (S.b[j] === b.id) S.b[j] = 0; }); delete S.B[b.id]; const l = IDX && IDX.B === S.B && IDX.m.get(b.k), n = l ? l.indexOf(b) : -1; if (n >= 0) l.splice(n, 1); else IDX = null; }

// ---------- Caminhos: cada viagem gasta o chão, e o chão gasto vira trilha e depois rua ----------
let G = new Float64Array(N), FROM = new Int32Array(N), SEEN = new Int32Array(N), stamp = 0;
// b.hs: baixios, lugares do rio que se atravessam a pé. Saem só do desenho do rio, então valem também em partida antiga
let VAUS = null; function vaus() {
  if (VAUS && VAUS.S === S && VAUS.t === S.ter) return VAUS.m; const m = new Uint8Array(N), l = [], rio = (x, y) => inside(x, y) && S.ter[I(x, y)] === T.RIO, seco = (x, y) => inside(x, y) && S.ter[I(x, y)] > 1;
  const corda = (x, y, a, b) => { let p = 0, q = 0; while (p < 9 && rio(x - a * (p + 1), y - b * (p + 1))) p++; while (q < 9 && rio(x + a * (q + 1), y + b * (q + 1))) q++; return seco(x - a * (p + 1), y - b * (p + 1)) && seco(x + a * (q + 1), y + b * (q + 1)) ? [p, q] : null; };
  for (let i = 0; i < N; i++) { if (S.ter[i] !== T.RIO) continue; const x = X(i), y = Y(i), h = corda(x, y, 1, 0), v = corda(x, y, 0, 1), n = Math.min(h ? h[0] + h[1] + 1 : 99, v ? v[0] + v[1] + 1 : 99); if (n > 7) continue; l.push([(i * 2654435761 >>> 0) / 4294967296 + n * .03, i, h && h[0] + h[1] + 1 === n ? 1 : 0]); }
  l.sort((a, b) => a[0] - b[0]); const pos = []; for (const [, i, hz] of l) { if (pos.some(j => dist(i, j) < 24)) continue; let mar = false; around(i, 7, j => { if (S.ter[j] === T.MAR) mar = true; }); if (mar) continue; pos.push(i);
    for (let o = -1; o <= 1; o++) { const x = X(i) + (hz ? 0 : o), y = Y(i) + (hz ? o : 0); if (!rio(x, y)) continue; const c = hz ? corda(x, y, 1, 0) : corda(x, y, 0, 1); if (!c || c[0] + c[1] > 8) continue; for (let k = -c[0]; k <= c[1]; k++) m[hz ? I(x + k, y) : I(x, y + k)] = 1; } }
  VAUS = { S, t: S.ter, m, n: pos }; return m;
}
function step(i, rail, m) { // m: 1 passa por cima de muro (ataque), 2 desvia de dentro do cerco, 4 não entra na água (bicho), 8 atravessa rio de canoa e contorna morros (gente em viagem)
  const t = S.ter[i]; if (t === T.MAR) return Infinity;
  if (rail) return t === T.RIO ? 5 : (t === T.SERRA ? 13 : t === T.MORRO ? 6 : 1.5) + (S.b[i] ? 7 : 0) + (S.road[i] ? 1 : 0);
  if (!(m & 1) && muroFecha(i)) return Infinity; if (m & 2 && (dentro(i) || S.muro[i])) return Infinity; if (S.al[i]) return 18; if (S.zone[i] > 6 && !(S.road[i] > 2)) return 12; const r = S.road[i]; if (r) return [0, 1.2, .8, .6, .5, .5][r]; if (S.muro[i]) return 26;
  if (t === T.SERRA || (m & 8 && t === T.MORRO)) return Infinity; if (t === T.RIO && vaus()[i]) return 3.4; if (t === T.RIO && m & 4) return Infinity; if (t === T.RIO && m & 8) return 9; // só expedições sobem a serra (trilha)
  if (S.fec[i] > S.tick) return t === T.RIO ? 140 : 9; if (t === T.RIO) return 90;
  if (S.b[i]) return S.B[S.b[i]].k === 'roca' ? 4 : 30;
  return 2.2 + (S.mata[i] ? 1.4 : 0) + (t === T.MORRO ? 5 : 0);
}
function route(a, b, rail, m = 0) {
  if (!rail && !(m & 1)) { if (LAB === null || LABS !== S) rotula(); if (LAB && LAB[a] && LAB[b] && LAB[a] !== LAB[b]) return null; }
  stamp++; const hp = [], push = (f, i) => { let n = hp.length; hp.push([f, i]); while (n) { const p = (n - 1) >> 1; if (hp[p][0] <= f) break; hp[n] = hp[p]; n = p; hp[n] = [f, i]; } };
  const pop = () => { const top = hp[0], l = hp.pop(); if (hp.length) { let n = 0; for (;;) { let c = 2 * n + 1; if (c >= hp.length) break; if (c + 1 < hp.length && hp[c + 1][0] < hp[c][0]) c++; if (hp[c][0] >= l[0]) break; hp[n] = hp[c]; n = c; } hp[n] = l; } return top; };
  G[a] = 0; SEEN[a] = stamp; FROM[a] = -1; push(0, a);
  while (hp.length) {
    const [f, i] = pop(); if (i === b) break;
    if (f > G[i] + .5 * cheb(i, b) + 1e-9) continue;
    const x = X(i), y = Y(i);
    for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) {
      if (!dx && !dy || !inside(x + dx, y + dy)) continue;
      const j = I(x + dx, y + dy); if (dx && dy && !rail && !(m & 1) && LAB && muroFecha(I(x + dx, y)) && muroFecha(I(x, y + dy))) continue; const c = (j === b ? .5 : step(j, rail, m)) * (dx && dy ? 1.42 : 1), g = G[i] + c;
      if (g < 1e6 && (SEEN[j] !== stamp || g < G[j])) { SEEN[j] = stamp; G[j] = g; FROM[j] = i; push(g + .5 * cheb(j, b), j); }
    }
  }
  if (SEEN[b] !== stamp) return null;
  const p = []; for (let i = b; i !== -1; i = FROM[i]) p.push(i); return p.reverse();
}
const nearest = (i, bs) => bs.reduce((m, b) => !m || dist(i, b.i) < dist(i, m.i) ? b : m, null);
const trips = [];
function walk(h, times = 1) {
  const r = rnd(); let to = S.center, pick = k => nearest(h.i, list(k));
  const alt = r < .22 ? pick('feira') : r < .36 ? pick('porto') || pick('fluvial') : r < .5 ? nearest(h.i, FE.flatMap(list)) : r < .62 ? pick('chafariz') : r < .74 ? pick('venda') : r < .82 ? pick('fabrica') : r < .87 ? pick('ind') : r < .92 ? pick('roca') : null;
  if (alt) to = alt.i; if (to === h.i) return;
  const p = route(h.i, to); if (!p) return;
  for (let k = 1; k < p.length - (to === S.center ? 0 : 1); k++) { const j = p[k]; if (S.b[j]) continue; S.wear[j] += times; S.tr[j] += h.p || 4; }
  trips.push(p); if (trips.length > 40) trips.shift();
}
function wearTick() {
  for (let i = 0; i < N; i++) {
    S.tr[i] *= .93; if (S.wear[i] < .02) { S.wear[i] = 0; if (S.road[i] && S.road[i] < 3) S.road[i] = 0; continue; }
    S.wear[i] *= .986; const w = S.wear[i], r = S.road[i];
    if (r >= 3 || S.b[i] || S.al[i]) continue; if (S.fec[i] > S.tick) { S.road[i] = 0; S.wear[i] = 0; continue; } // caminho muroFecha pelo governo: seis anos sem virar trilha de novo
    if (S.zone[i] > 6) { S.road[i] = 0; continue; } // ninguém abre trilha entre as covas
    if (S.muro[i]) { S.road[i] = 0; S.wear[i] = 0; continue; } // trilha nunca atravessa muro nem paliçada
    if (S.ter[i] === T.RIO && !vaus()[i]) { S.road[i] = 0; S.wear[i] = 0; continue; } // b.hs: ninguém abre passagem no rio fundo; só ponte do governo ou baixio
    S.road[i] = w > 13 ? R.INFORMAL : r === R.INFORMAL && w > 5 ? R.INFORMAL : w > 1.7 || (r && w > .7) ? R.TRILHA : 0;
    if (S.road[i]) S.mata[i] = 0;
  }
}

// ---------- Crescimento ----------
const regular = (i, z) => S.zone[i] === z && nearRoad(i, 3, 2) <= 2;
const covered = (i, k) => ativos(k).some(b => dist(b.i, i) <= alc(b));
// ---------- Perímetro urbano e zona rural ----------
// Urbano: em volta do marco zero, das zonas de moradia, comércio e ofício e dos prédios públicos. O resto é rural.
let PERI = null;
function perimetro() { if (PERI && PERI.length === N) return PERI; const p = [[S.center, 6]]; for (let i = 0; i < N; i++) if (S.zone[i] === 1 || S.zone[i] === 2 || S.zone[i] === 6) p.push([i, 3]); for (const b of Object.values(S.B)) if (PUB[b.k] && b.k !== 'pesca' && b.k !== 'caca' && b.k !== 'torre') p.push([b.i, 5]); return PERI = mascara(p); }
// Casa rural é legítima quando há roça ou exploração por perto e não virou arraial
function rural(i) { if (perimetro()[i]) return false; let perto = false, casas = 0; around(i, 4, j => { const b = S.b[j] && S.B[S.b[j]]; if (!b) return; if ((b.k === 'roca' || b.k === 'ind') && cheb(i, j) <= 3) perto = true; if (b.k === 'casa' && cheb(i, j) <= 2) casas++; }); return perto && casas < 5; }
const cabanas = () => todos('casa').filter(b => b.ru === 2);
const aguaPerto = i => { let f = 0; around(i, 1, j => { if (S.ter[j] === T.MAR) f = 2; else if (S.ter[j] === T.RIO && !f) f = 1; }); return f; };
function porNecessidade() { // antes de procurar lote, parte das famílias vai viver do campo ou da pesca
  const r = rnd(), pr = perimetro(), pe = aPe();
  if (r < .16 && cabanas().length < Math.min(26, 1 + S.pop / 75) * (S.ali < 1 ? 2 : 1)) { let best = -1e9, at = -1; const vs = cabanas(); for (let k = 0; k < 500; k++) { const i = I(Math.max(0, Math.min(W - 1, X(S.center) + ri(61) - 30)), Math.max(0, Math.min(H - 1, Y(S.center) + ri(61) - 30))); if (!free(i) || !pe[i] || S.zone[i] || S.rec[i] || S.wear[i] > 1 || pr[i] || tratado(i)) continue; const a = aguaPerto(i); if (!a) continue; const viz = vs.filter(b => dist(b.i, i) < 5).length, v = a * 3 - dist(i, S.center) * .2 + (viz === 1 || viz === 2 ? 1.6 : viz > 3 ? -5 : 0) - (S.mata[i] ? .6 : 0) + rnd() * 2; if (v > best) { best = v; at = i; } } if (at >= 0) return [at, 2]; }
  const rs = list('roca'); if (r > .16 && r < .42 && todos('casa').filter(b => b.ru === 1).length < rs.length / 6) for (let k = 0; k < 30; k++) { const o = rs[ri(rs.length)], x = X(o.i) + ri(5) - 2, y = Y(o.i) + ri(5) - 2; if (!inside(x, y)) continue; const i = I(x, y); if (free(i) && pe[i] && !S.zone[i] && !S.rec[i] && S.wear[i] <= 1 && !tratado(i) && rural(i)) return [i, 1]; }
  return null;
}
function expansao() { // a cidade alcança o campo: as casas de lá passam a precisar de regularização
  const pr = perimetro(); let n = 0, at = -1; for (const b of Object.values(S.B)) if (b.ru === 1 && pr[b.i]) { const z = b.k === 'casa' ? Z.MORADIA : Z.OFICIO; delete b.ru; if (!regular(b.i, z)) { b.f = 0; b.mt = 'expansao'; n++; at = b.i; } }
  if (n) log(`A cidade alcança o campo: ${n} ${n > 1 ? 'construções rurais precisam' : 'construção rural precisa'} de regularização.`, 'ocup', at);
}

let LOTES = null; // lotes regulares livres nesta semana
function lotes() { if (!LOTES) { LOTES = []; for (let i = 0; i < N; i++) if (S.zone[i] === Z.MORADIA && free(i) && !S.rec[i] && S.wear[i] <= 1 && nearRoad(i, 3, 2) <= 2) LOTES.push(i); } return LOTES = LOTES.filter(free); }
const MOTIVO = { lote: 'não havia lote regular livre', renda: 'não podiam pagar o lote', expansao: 'era uma casa rural, e a cidade cresceu até aqui', removidos: 'vinham desalojados ou atrás do ouro, sem dinheiro para o lote' };
const semRenda = forced => (forced ? .35 : S.era > 1 ? .2 : .08) * [.5, 1, 1.9][S.tax.casa] * (S.leis.aforamento ? .3 : 1) * (1 - .3 * plt('hospedaria')) * (S.soc ? 1 + (year() < 1890 ? .35 : 1.1) * Math.max(0, .92 - S.soc.emp) : 1);
function site(poor) {
  const todosL = lotes(), lt = poor ? [] : todosL; perimetro();
  const bs = Object.values(S.B), guards = [...ativos('guarda'), ...ativos('delegacia'), ...ativos('quartel')], poles = bs.filter(b => b.k === 'ind' || b.k === 'estacao'); let best = -1e9, at = -1;
  const pe = aPe(); for (let k = 0; k < 80; k++) {
    let i;
    if (lt.length && k < 50) i = lt[ri(lt.length)]; else if (rnd() < .72) { const b = bs[ri(bs.length)], r = 1 + ri(4), x = X(b.i) + ri(2 * r + 1) - r, y = Y(b.i) + ri(2 * r + 1) - r; if (!inside(x, y)) continue; i = I(x, y); } else i = ri(N);
    const onField = S.b[i] && S.B[S.b[i]].k === 'roca' && S.era > 1 && S.sobra && S.zone[i] !== Z.LAVOURA; // só se perde lavoura quando há comida de sobra
    if (!(free(i) || onField) || !pe[i] || S.rec[i] || S.wear[i] > 1 || S.rail.includes(i) || S.zone[i] > 6 || tratado(i)) continue;
    const d = nearRoad(i, 1, 2); let nb = 0; around(i, 1, j => { nb += S.b[j] && S.B[S.b[j]].k !== 'roca' ? 1 : 0; });
    let s = (d === 1 ? 3 : d === 2 ? 1.8 : 0) - Math.min(dist(i, S.center), poles.reduce((m, b) => Math.min(m, dist(b.i, i) * 1.15 + 1.5), 99)) * (S.era > 1 ? .11 : .17) + (S.fresh[i] <= 5 ? 1 : 0) + Math.min(nb, 3) * .5 - (nb > 4 && !(poor && year() >= 1890) ? 3 : 0) + (year() < MURO.ate && dentro(i) ? 1.2 : 0) + rnd() * 2.2;
    const z = S.zone[i]; if (S.ter[i] === T.MORRO) s -= poor && year() >= 1890 ? -1.6 : S.era > 1 ? 1 : 2.6; if (S.mata[i]) s -= S.leis.matas ? 9 : .8;  if (onField) s -= .8;
    if (S.pop < 150 && cheb(i, S.center) < 5) s -= 7; // no começo, ninguém se cola à praça
    if (poor && year() >= 1890) { let v = 0; around(i, 1, j => { const o = S.b[j] && S.B[S.b[j]]; if (o && o.k === 'casa' && !o.f) v++; }); s += Math.min(v, 5) * .7; } // quem não pode pagar constrói colado em quem já está lá
    if (z === Z.MATA) s -= 2.5 + (guards.some(g => dist(g.i, i) < 14) ? 6 : 0);
    if (z === Z.COMERCIO || z === Z.LAVOURA || z === Z.OFICIO) s -= 4;
    if (z === Z.MORADIA && nearRoad(i, 3, 2) <= 2) s += poor ? -1 : 14; else if (PERI[i] && LOTES.length) s -= 4; // com lote livre, ocupar dentro do perímetro é malvisto
    if (s > best) { best = s; at = i; }
  }
  return at;
}
// Densidade: cada nível tem andares e lotação. O teto depende da época, do tamanho da cidade e da distância do centro.
const LOTA = [0, 6, 12, 18, 30, 52, 92, 150, 230], ANDARES = [0, 1, 2, 3, 5, 8, 14, 22, 34], fam = b => LOTA[b.l || 1] / 6;
const DENS = { 1: { n: 'Média densidade', de: 1870, c: 4 }, 2: { n: 'Alta densidade', de: 1910, c: 10 } }, tetoD = d => { const y = year(); return d === 1 ? y >= 1912 ? 5 : 4 : d === 2 ? y >= 1955 ? 7 : y >= 1929 ? 6 : 5 : 0; };
// Adensar: só vale em moradia, comércio e indústria já zoneadas, com rua calçada; a alta também pede água e esgoto ligados
function rurQuote(cells, n) { const ok = []; let m = 0, sem = 0; for (const i of new Set(cells)) { if (S.zone[i] !== Z.LAVOURA) { sem++; continue; } if (S.den[i] >= n) continue; ok.push(i); for (let k = S.den[i] + 1; k <= n; k++) m += RURAL[k].c; } return { ok, fora: 0, sem, m: Math.ceil(m * price()) }; }
const faltaRur = n => year() < RURAL[n].de ? 'o ano de ' + RURAL[n].de : '';
function melhoraRural(cells, n) { const f = faltaRur(n); if (f) return `Bloqueado. Falta: ${f}.`; const q = rurQuote(cells, n); if (!q.ok.length) return cells.some(i => S.zone[i] === Z.LAVOURA) ? 'Estas lavouras já têm esse nível.' : 'Marque a área como lavoura primeiro.'; const e = pay(q); if (e) return e; q.ok.forEach(i => { S.den[i] = n; }); SFR = null; log(`${q.ok.length} ${q.ok.length > 1 ? 'terrenos viram' : 'terreno vira'} ${RURAL[n].n.toLowerCase()}.`, 'bom', q.ok[0]); return ''; }
function denQuote(cells, n) { const D = DENS[n], ok = [], Ra = n > 1 && redeAgua(), Re = n > 1 && redeEsg(); let m = 0, fora = 0, sem = 0; for (const i of new Set(cells)) { const z = S.zone[i], d = S.den[i]; if ((z !== 1 && z !== 2 && z !== 6) || d >= n) { if (!z) sem++; continue; } if (nearRoad(i, 4, 3) > 3 || (n > 1 && (Ra.dono[i] < 0 || Re.dono[i] < 0))) { fora++; continue; } ok.push(i); for (let k = d + 1; k <= n; k++) m += DENS[k].c; } return { ok, fora, sem, m: Math.ceil(m * price() * (1 - .15 * plt('plano'))) }; }
// Marca a zona e já define a densidade (ou o nível da lavoura) no mesmo gesto
function zonaDQuote(cells, z, n) {
  const zq = zoneQuote(cells, z), novo = new Set(zq.ok), ok = [], lav = z === Z.LAVOURA, Ra = !lav && n > 1 && redeAgua(), Re = !lav && n > 1 && redeEsg(); let m = 0, fora = 0;
  for (const i of new Set(cells)) { if (S.zone[i] !== z && !novo.has(i)) continue; const d = S.zone[i] === z ? S.den[i] : 0; if (d >= n) continue; if (!lav && (nearRoad(i, 4, 3) > 3 || (n > 1 && (Ra.dono[i] < 0 || Re.dono[i] < 0)))) { fora++; continue; } ok.push(i); for (let k = d + 1; k <= n; k++) m += (lav ? RURAL : DENS)[k].c; }
  return { ok, novo: zq.ok, fora, acesso: zq.ok.length || !zq.fora, m: Math.ceil(m * price() * (lav ? 1 : 1 - .15 * plt('plano'))) };
}
function zonaD(cells, z, n) {
  const lav = z === Z.LAVOURA, f = lav ? faltaRur(n) : faltaDen(n); if (f) return `Bloqueado. Falta: ${f}.`; const q = zonaDQuote(cells, z, n); if (!q.ok.length && !q.novo.length) return q.fora ? n > 1 ? 'Alta densidade pede rua calçada, rede de água e rede de esgoto por perto.' : 'Média densidade pede rua de pedra ou asfalto por perto.' : !q.acesso ? semAcesso(cells, z) : 'Nada a mudar nesta área.';
  const e = pay(q); if (e) return e; if (q.novo.length) setZone(q.novo, z); q.ok.forEach(i => { S.den[i] = n; }); if (lav) SFR = null; if (q.ok.length) log(`${q.ok.length} ${q.ok.length > 1 ? 'lotes passam' : 'lote passa'} a ${(lav ? RURAL : DENS)[n].n.toLowerCase()}.`, 'bom', q.ok[0]); return '';
}
function faltaDen(n) { const pr = pedeN(nivelAno(DENS[n].de)); if (pr) return pr; return year() < DENS[n].de ? 'o ano de ' + DENS[n].de : ''; }
function adensar(cells, n) { const f = faltaDen(n); if (f) return `Bloqueado. Falta: ${f}.`; const q = denQuote(cells, n); if (!q.ok.length) return q.fora ? n > 1 ? 'Alta densidade pede rua calçada, rede de água e rede de esgoto por perto.' : 'Média densidade pede rua de pedra ou asfalto por perto.' : cells.some(i => S.den[i] >= n) ? 'Esta área já tem essa densidade.' : 'Marque primeiro como moradia, comércio ou indústria.'; const e = pay(q); if (e) return e; q.ok.forEach(i => { S.den[i] = n; }); log(`${q.ok.length} ${q.ok.length > 1 ? 'lotes passam' : 'lote passa'} a ${DENS[n].n.toLowerCase()}.`, 'bom', q.ok[0]); return ''; }
// Quarteirão de um lote: os vizinhos com a mesma zona, até a rua
function quadraDe(i) { const z = S.zone[i], q = [i], v = new Set(q); if (!z) return []; for (let k = 0; k < q.length && q.length < 160; k++) { const x = X(q[k]), y = Y(q[k]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (!inside(x + a, y + b)) continue; const j = I(x + a, y + b); if (!v.has(j) && S.zone[j] === z && S.road[j] < 3) { v.add(j); q.push(j); } } } return q; }
function teto(b) {
  const y = year(), p = S.pop, d = dist(b.i, S.center); if (b.ru || b.w) return b.l || 1; if (!b.f) return y < 1845 ? 2 : 3;
  const dn = S.den[b.i], tm = m => dn && p >= 500 * dn && nearRoad(b.i, 4, 3) <= 3 ? Math.max(m, tetoD(dn)) : m;
  let m = y >= 1890 || (S.era > 1 && !S.leis.sanitario) ? 3 : 2; if (y < 1880 || p < 2200 || nearRoad(b.i, 4, 1) > 1) return tm(m); // prédio alto pede rua calçada na porta
  const k = 1 + .7 * Math.max(0, Math.min(1, (y - 1930) / 60)); // cidade moderna sobe cada vez mais longe do centro
  if (d <= (4 + p / 700) * k) m = 4; if (y >= 1912 && p >= 4000 && d <= (3 + p / 1300) * k) m = 5; if (y >= 1929 && p >= 6000 && d <= (2.5 + p / 2200) * k) m = 6; if (y >= 1955 && p >= 10000 && d <= (2 + p / 4500) * k) m = 7; if (y >= 1992 && p >= 18000 && d <= (1 + p / 6000) * k) m = 8; return tm(m);
}
// ---------- Cidade densa: quanto cada lote já é cidade, e quanto verde a época deixa entre as casas ----------
let DU = null; function denUrb(i) { // 0 = campo, 1 = quarteirão cheio
  if (!DU || DU.S !== S || DU.t !== S.tick || DU.N !== N) { const L = W + 1, a = new Float32Array(L * (H + 1)), c = new Float32Array(L * (H + 1)), v = new Float32Array(N), r = 3; for (let y = 0; y < H; y++) { let p = 0, q = 0; for (let x = 0; x < W; x++) { const j = y * W + x, b = S.b[j] && S.B[S.b[j]]; if (b && b.k !== 'roca' && b.ru !== 1 && b.ru !== 2 && !VERDE.includes(b.k)) p += b.l > 3 ? 1.5 : 1; if (S.ter[j] > 1 && !S.road[j]) q++; a[(y + 1) * L + x + 1] = a[y * L + x + 1] + p; c[(y + 1) * L + x + 1] = c[y * L + x + 1] + q; } }
    for (let y = 0; y < H; y++) for (let x = 0; x < W; x++) { const x0 = Math.max(0, x - r), y0 = Math.max(0, y - r) * L, x1 = Math.min(W, x + r + 1), y1 = Math.min(H, y + r + 1) * L, s = m => m[y1 + x1] - m[y0 + x1] - m[y1 + x0] + m[y0 + x0]; v[y * W + x] = Math.min(1, s(a) / Math.max(12, s(c))); } DU = { S, t: S.tick, N, v }; }
  return DU.v[i];
}
const cinza = (y = year()) => Math.max(0, Math.min(1, (y - 1865) / 105)), verdeNovo = (y = year()) => Math.max(0, Math.min(1, (y - 2000) / 28)); // o aperto cresce até 1970; de 2000 em diante o verde volta
const adensado = i => cinza() > 0 && denUrb(i) >= .6 - .38 * cinza();
function urbaniza() { // roças saem de dentro da cidade, as árvores soltas somem e as casas velhas são refeitas no gosto da época
  const z = cinza(), v = verdeNovo(); if (!z) return; let nr = 0;
  for (let i = 0; i < N; i++) { const b = S.b[i] && S.B[S.b[i]]; if (!(S.mata[i] || S.br[i] || b || v) || S.zone[i] === Z.MATA || S.zone[i] > 6 || !adensado(i)) continue;
    if (S.mata[i]) { if (v < .1 && rn2() < (.012 + .05 * z) * (S.leis.matas ? .4 : 1)) S.mata[i] = S.br[i] = 0; }
    else if (S.br[i]) { if (!v) S.br[i] = 0; }
    else if (!b) { if (v && livre(i) && !S.zone[i] && rn2() < .004 * v) S.br[i] = S.tick + 30; }
    else if (b.k === 'roca') { if (S.zone[i] !== Z.LAVOURA && nr < 6 && rn2() < .02 + .09 * z) { kill(b); nr++; } }
    else if (b.f && !b.ru && !b.t && !b.hs && !b.ob && (b.k === 'casa' || b.k === 'venda' || b.k === 'oficina') && hash(b.i, 88) > .12 && S.tick - (b.rf ?? b.born) > (150 + hash(b.i, 89) * 170) * (1.3 - .8 * valorLote(b)) && rn2() < .015 + .09 * valorLote(b)) b.rf = S.tick; /* b.hs: renova antes quem tem renda e terreno valorizado */ }
  while (nr-- > 0) addField(); // quem plantava recomeça na beira da cidade
}
const PRIMEIRO = { 4: 'O primeiro prédio de cinco andares muda a paisagem do centro.', 5: 'Com o elevador, sobe o primeiro edifício de oito andares.', 6: 'A cidade ganha o seu primeiro arranha-céu.', 7: 'Uma torre de vinte e dois andares domina o horizonte.', 8: 'Uma torre de vidro de trinta e quatro andares vira o novo cartão-postal.' };
function sobe(b) { b.l = (b.l || 1) + 1; b.ad = 0; b.rf = S.tick; if (PRIMEIRO[b.l] && (S.alto || 3) < b.l) { S.alto = b.l; log(PRIMEIRO[b.l], 'marco', b.i); } }
function adensa(h) { const n = Math.round((LOTA[h.l + 1] - LOTA[h.l]) / 6); if (h.hs) return; if ((h.ad || 0) + 1 >= n && !gastaCol(matCol('casa', h.l + 1))) return; h.ad = (h.ad || 0) + 1; if (h.ad >= n) sobe(h); } // cada família que chega completa um pouco do andar novo
function renova() { for (const b of list('venda')) if (b.f && !b.hs && (b.l || 1) < teto(b) && rnd() < (S.den[b.i] ? .35 : .1) && gastaCol(matCol('venda', (b.l || 1) + 1))) sobe(b); }
function settle(forced) {
  const houses = list('casa'), pop = S.pop;
  const alto = !forced && houses.length > 30 ? houses.filter(h => S.den[h.i] && h.l < 8) : [];
  if (!forced && houses.length > 30 && rnd() < Math.max(alto.length ? .6 : 0, Math.min(year() >= 1960 ? .9 : year() >= 1912 ? .8 : .62, pop / 4200))) { // adensa em vez de espalhar
    let bom = null, nota = -1e9; for (let k = 0; k < 14; k++) { const h = alto.length && k % 2 ? alto[ri(alto.length)] : houses[ri(houses.length)], dn = S.den[h.i], d = dist(h.i, S.center); if (h.hs || h.l >= 8 || (h.f && h.sv !== undefined && h.sv < .5) || (!dn && d >= 9 + pop / 180)) continue; const t = teto(h); if (h.l >= t) continue; const n = t * 1.4 + (h.ad ? 2 : 0) - (dn ? 0 : d * .1) + dn * 2 + rnd() * 1.5; if (n > nota) { nota = n; bom = h; } }
    if (bom) { adensa(bom); return; }
  }
  if (!forced && houses.length > 5) { const nc = porNecessidade(); if (nc) { if (!gastaCol(matCol('casa'), 1)) return; const h = put('casa', nc[0], { f: 1, ru: nc[1], p: 4, l: 1 }); S.mot.push([S.tick, nc[1] === 2 ? 'pesca' : 'rural']); if (nc[1] === 2 && cabanas().length === 1) log('Uma família ergue a primeira cabana de pesca.', 'marco', nc[0]); walk(h, 2.2); return; } }
  const poor = rnd() < semRenda(forced), havia = lotes().length > 0; let i = site(poor); if (i < 0) return;
  if (S.leis.posturas && !regular(i, Z.MORADIA) && rnd() < .55) { i = site(false); if (i < 0) return; if (!regular(i, Z.MORADIA) && rnd() < .3) return; } // alguns desistem de vir
  if (dec('embargo') && !regular(i, Z.MORADIA) && rnd() < .8) return;
  if (!forced && !gastaCol(matCol('casa'), 1)) return; // quem foi removido reaproveita o que tinha
  if (S.b[i]) kill(S.B[S.b[i]]);
  const reg = regular(i, Z.MORADIA), cam = !reg && rural(i), mt = reg ? '' : cam ? 'rural' : !havia ? 'lote' : forced ? 'removidos' : 'renda', h = put('casa', i, { f: reg || cam ? 1 : 0, p: 4, l: 1 }); if (cam) h.ru = 1; else if (mt) h.mt = mt; S.mot = S.mot || []; S.mot.push([S.tick, mt || 'ok']); if (S.mot.length > 400) S.mot.shift(); walk(h, 2.2);
}
function addField() {
  const pe = aPe(); let best = -1e9, at = -1; const hs = list('casa'), zl = []; for (let i = 0; i < N; i++) if (S.zone[i] === Z.LAVOURA && free(i)) zl.push(i);
  for (let k = 0; k < 60; k++) { let i; if (k % 2 && zl.length) i = zl[ri(zl.length)]; else { const h = hs[ri(hs.length)], x = X(h.i) + ri(13) - 6, y = Y(h.i) + ri(13) - 6; if (!inside(x, y)) continue; i = I(x, y); } if (!free(i) || !pe[i] || S.rec[i] || S.zone[i] > 6 || tratado(i) || S.wear[i] > .5 || S.ter[i] === T.MORRO || S.zone[i] === Z.MATA || S.zone[i] === Z.MORADIA || S.zone[i] === Z.COMERCIO || S.zone[i] >= Z.OFICIO || (S.zone[i] !== Z.LAVOURA && adensado(i))) continue;
    let nf = 0; around(i, 1, j => { nf += S.b[j] && S.B[S.b[j]].k === 'roca' ? 1 : 0; });
    const s = S.fert[i] * 2 + Math.min(nf, 3) + (S.zone[i] === Z.LAVOURA ? 5 : 0) + Math.min(dist(i, S.center), 12) * .25 - (S.mata[i] ? 1 : 0) + rnd(); if (s > best) { best = s; at = i; } }
  if (at >= 0) { put('roca', at, { f: S.zone[at] === Z.LAVOURA ? 1 : 0 }); if (S.zone[at] === Z.LAVOURA && nearRoad(at, 4, 1) > 4) caminhoRoca(at, 9); }
}
function pisaRoca() { const l = list('roca').filter(b => S.zone[b.i] === Z.LAVOURA); if (l.length) { const c = route(l[S.tick * 7 % l.length].i, S.center); if (c) for (const j of c) if (!S.b[j] && S.road[j] < 3) S.wear[j] = Math.max(S.wear[j], Math.min(9, S.wear[j] + 1.5)); } } // quem trabalha na lavoura mantém a trilha aberta
function addShop(k) {
  const zk = k === 'venda' ? Z.COMERCIO : Z.OFICIO;
  const hubs = [...list('porto'), ...list('fluvial'), ...list('estacao'), ...list('ind')]; let best = -1e9, at = -1;
  for (let i = 0; i < N; i++) { if (!free(i) || S.rec[i] || S.zone[i] > 6 || tratado(i) || S.wear[i] > 1 || S.zone[i] === Z.MATA || S.rail.includes(i)) continue; const d = nearRoad(i, 1, 1); if (d > 1) continue;
    let t = 0; around(i, 1, j => { t = Math.max(t, S.tr[j]); });
    const s = S.leis.matas && S.mata[i] ? -20 : k === 'venda' ? Math.log(1 + t) : k === 'oficina' ? 3 + Math.log(1 + t) * .4 - dist(i, S.center) * .08 : 8 - hubs.reduce((m, h) => Math.min(m, dist(h.i, i)), Infinity) * .5 - (S.ter[i] === T.MORRO ? 4 : 0);
    const v = s + (regular(i, zk) ? 8 : S.zone[i] && S.zone[i] !== zk ? -3 : k === 'oficina' && !perimetro()[i] ? 1.5 : 0) + rnd() * 1.2; if (v > best) { best = v; at = i; } }
  if (at >= 0 && !gastaCol(matCol(k))) return -1;
  if (at >= 0) { const reg = regular(at, zk), cam = !reg && k === 'oficina' && !perimetro()[at], b = put(k, at, { f: reg || cam ? 1 : 0, l: 1 }); if (cam) b.ru = 1; return b.i; }
  return -1;
}

// ---------- Indústria extrativa: vai aonde está o recurso ----------
const OFIC = ['Ferreiro', 'Carpintaria', 'Sapataria', 'Selaria', 'Oleiro', 'Tecelão', 'Tanoaria', 'Marcenaria'];
const tipo = b => b.k === 'oficina' ? OFIC[Math.floor(hash(b.i, 21) * OFIC.length)] : b.k === 'fabrica' ? (b.s === 2 ? 'Siderúrgica' : 'Tecelagem') : b.k === 'ind' ? nomeInd(b) : '';
const minas = q => list('ind').filter(b => b.q === q);
function indSite(q, near) {
  let best = -1e9, at = -1; const poles = [S.center, ...list('ind').map(b => b.i)], iguais = todos('ind').filter(b => b.q === q);
  for (let i = 0; i < N; i++) { if ((q === 7 ? !S.mata[i] : S.rec[i] !== q) || !livreMina(i) || S.zone[i] > 6 || tratado(i) || S.zone[i] === Z.MATA || (near >= 0 && dist(i, near) > 3)) continue; if (q === 7) { if (S.leis.matas) return -1; let m = 0; around(i, 2, j => { m += S.mata[j]; }); if (m < 14) continue; }
    let dp = 1e9; for (const p of poles) dp = Math.min(dp, dist(p, i)); const v = -dp - (S.ter[i] === T.SERRA ? 5 : 0) + rnd() * 3 - (iguais.some(b => dist(b.i, i) < 1.5) ? 3 : 0); if (v > best) { best = v; at = i; } }
  return at;
}
function openInd(q, i, f) { const first = !todos('ind').some(b => b.q === q), b = put('ind', i, { q, f, l: 1, ...(peSerra(i) ? { sr: 1 } : {}) }); const c = route(i, S.center); if (c) c.forEach(j => { if (!S.b[j]) S.wear[j] += 5; }); if (first) log(`${nomeInd(b)}: ${f ? 'o governo concede a exploração' : 'gente chega por conta própria e começa a explorar'}.`, 'marco', i); return b; }
function industry() {
  const v = S.pop; if (S.tick % 4 === 0) for (const q of [1, 2, 3, 4, 5, 6, 7]) {
    if (!known(q)) continue; const want = { 1: 2 + v / 220, 2: v / 700, 3: v / 500, 4: v / 900, 5: v / 1300 + (S.rail.length ? 1 : 0), 6: .7 + v / 3500, 7: v / 650 }[q] * [1.15, 1, .75][S.tax.com], have = todos('ind').filter(b => b.q === q).length; if (v < (q === 1 ? 60 : 160) || have >= want || have > (N > 5000 ? 9 : 5) || (q !== 1 && trava(POR_IND[q][0]) > .4) || rnd() > .3) continue;
    const i = indSite(q, -1); if (i >= 0 && gastaCol(matCol('ind', 1, q))) { const legal = rnd() < [.6, .4, .15][S.tax.min] && have > 0 && minas(q).some(b => b.f); openInd(q, i, legal ? 1 : 0); if (q === 1) S.disp += 3; }
  }
  for (const b of list('ind')) {
    if (b.q === 1) { const g = S.ouro[b.i] = (S.ouro[b.i] || 0) + 1; if (g > REC[1].q) { S.rec[b.i] = 0; const i = b.i; kill(b); if (!minas(1).length) { log('O ouro acabou. As lavras fecham e parte do povo vai embora.', 'mau', i); list('casa').forEach(h => { if (dist(h.i, i) < 6 && rnd() < .4) kill(h); }); bump(-4); } } }
    if (b.q === 7 && S.tick % 5 === 0) { let c = -1; around(b.i, 4, j => { if (S.mata[j] && S.zone[j] !== Z.MATA && !tratado(j) && (c < 0 || dist(j, b.i) < dist(c, b.i))) c = j; }); if (c >= 0) S.mata[c] = 0; else kill(b); }
  }
  for (const q of S.ini < 1750 ? [4, 5, 6] : [5, 6]) if (known(q) && !S.seen[q]) { S.seen[q] = 1; const i = S.rec.indexOf(q); if (i >= 0) log(`Descoberta de ${REC[q].n.toLowerCase()} na região.`, 'marco', i); }
}
// Na serra a concessão custa mais, mas o veio é mais rico. Pedra há em qualquer ponto dela
const concQuote = i => ({ m: Math.round(45 * price() * (S.ter[i] === T.SERRA ? 1.6 : 1)), mt: matCol('ind', 1, S.rec[i]) });
function concede(i) { if (S.ter[i] === T.SERRA) return 'Só expedições sobem a serra. Os minérios ficam ao pé da montanha.'; const q = S.rec[i] || (S.ter[i] === T.SERRA ? 2 : 0); if (!known(q)) return 'Nada conhecido neste terreno.'; const at = livreMina(i) ? i : indSite(q, i); if (at < 0) return 'A jazida já está toda ocupada.'; const cq = concQuote(at), e = gasta(cq, cq.mt); if (e) return e; openInd(q, at, 1); needs(); return ''; }

// ---------- Ocupações: grupos de construções sem licença ----------
function occupations() {
  const TETO_O = year() < 1895 ? 36 : 80, inf = Object.values(S.B).filter(b => priv(b) && !b.f), left = new Set(inf.map(b => b.id)), used = new Set(), O = {};
  for (const b of inf) {
    if (!left.has(b.id)) continue; const g = [b]; left.delete(b.id);
    for (let q = 0; q < g.length && g.length < TETO_O; q++) around(g[q].i, 2, j => { const id = S.b[j]; if (id && left.has(id) && g.length < TETO_O) { left.delete(id); g.push(S.B[id]); } });
    if (g.length < 3) { g.forEach(h => { h.o = 0; }); continue; }
    const n = {}; g.forEach(h => { if (h.o) n[h.o] = (n[h.o] || 0) + 1; });
    let id = Object.keys(n).sort((a, c) => n[c] - n[a]).find(k => S.occ[k] && !used.has(k)), old = id && S.occ[id];
    if (!id) { id = String(++S.nome); const base = NOMES[(S.nome - 1) % NOMES.length], v = Math.floor((S.nome - 1) / NOMES.length); old = { name: base + (v ? ' ' + 'I'.repeat(Math.min(3, v + 1)) : ''), born: S.tick, ig: 0 }; if (S.tick > 0) log(`Sem esperar pela Câmara, moradores formam ${old.name}.`, 'ocup', g[0].i); }
    used.add(id); g.forEach(h => { h.o = +id; });
    let x = 0, y = 0, p = 0; g.forEach(h => { x += X(h.i); y += Y(h.i); p += h.p || 0; });
    if (old.ig && g.length > old.ig * 1.6) old.ig = 0; // cresceu demais para seguir ignorada
    O[id] = { ...old, id: +id, x: x / g.length, y: y / g.length, n: g.length, p: Math.round(p), w: g.some(h => h.w) };
  }
  S.occ = O;
}
const members = id => Object.values(S.B).filter(b => priv(b) && !b.f && b.o === id);
function paths(bs) { const s = new Set(); bs.forEach(b => around(b.i, 2, j => { if (S.road[j] === 1 && S.wear[j] > 2 || S.road[j] === 2) s.add(j); })); return [...s]; }
function quote(k, bs) {
  const n = bs.length, r = paths(bs).length, v = price() * (list('camara').length ? list('camara').some(b => b.m) ? .72 : .85 : 1) * (tem('cartorio') ? .88 : 1);
  if (k === 'rec') return { m: Math.ceil((n * 3 + r * 1.5) * v) };
  if (k === 'urb') return { m: Math.ceil((n * 13 + r * 1.5) * v), t: 4 + Math.ceil(n / 4) };
  return { m: Math.ceil(n * 4 * v), s: -Math.min(22, 3 + n * .55) };
}
const pay = q => { if (S.money < q.m) return 'Faltam contos no tesouro.'; S.money -= q.m; return ''; };
const bump = d => { S.support = Math.max(0, Math.min(100, S.support + d)); };
function act(k, bs, name) {
  bs = bs.filter(b => S.B[b.id] && !b.w); if (!bs.length) return 'As obras aqui já começaram.';
  if (bs.some(b => b.o && S.occ[b.o] && S.occ[b.o].dom)) return 'Quem manda aqui são os bandos armados: nenhuma obra entra. Retome a área primeiro.';
  if (k === 'rem' && S.leis.posse && bs.some(b => b.k === 'casa')) return 'O Direito de posse proíbe remover moradores.';
  const e = pay(quote(k, bs)); if (e) return e; const at = bs[0].i, n = bs.length; name = name || 'a construção';
  if (k === 'rec') { paths(bs).forEach(j => { S.road[j] = R.TERRA; }); bs.forEach(b => { b.f = 1; b.o = 0; }); bump(Math.min(6, 1 + n * .25)); S.reconhecidas += n; log(`O governo reconhece ${name}: ${n} construções e seus caminhos viram oficiais.`, 'bom', at); }
  if (k === 'urb') { bs.forEach(b => { b.w = 1; }); const t = quote(k, bs).t; S.works.push({ ids: bs.map(b => b.id), left: t, tot: t, name }); log(`Começam as obras para urbanizar ${name}.`, 'bom', at); }
  if (k === 'rem' && opo('moradores')) opo('moradores').m += .12;
  if (k === 'rem') { const homes = bs.filter(b => b.k === 'casa').length; bs.forEach(b => { S.disp += b.k === 'casa' ? fam(b) * .85 : 0; kill(b); }); bump(quote(k, bs).s); S.removidas += n; log(`Remoção em ${name}. ${homes} famílias procuram outro chão.`, 'mau', at); }
  occupations(); needs(); return '';
}
function works() {
  for (const w of S.works) if (--w.left <= 0) {
    const bs = w.ids.map(id => S.B[id]).filter(Boolean); paths(bs).forEach(j => { S.road[j] = R.TERRA; }); // calçar é escolha do governo, rua por rua
    if (!falta('rede')) { paths(bs).forEach(j => { S.esg[j] = 1; }); S.feito.rede = S.feito.rede || year(); ESG = AGU = null; } if (!falta('encan')) { paths(bs).forEach(j => { S.agu[j] = 1; }); S.feito.encan = S.feito.encan || year(); } bs.forEach(b => { b.f = 1; b.u = 1; b.w = 0; b.o = 0; }); bump(Math.min(9, 2 + bs.length * .35)); S.urbanizadas += bs.length; if (bs[0]) log(`${w.name} está urbanizada: ruas de terra oficiais, água${falta('rede') ? ' e fossas' : ' e canos sob as ruas'}.`, 'bom', bs[0].i);
  }
  S.works = S.works.filter(w => w.left > 0);
}

function trilhos(i) { let p = [], bl = 1e9; const bd = []; for (let j = 0; j < N; j++) { const x = X(j), y = Y(j); if (!x || !y || x === W - 1 || y === H - 1) bd.push(j); } bd.sort((a, b) => dist(a, i) - dist(b, i)); let nt = 0; for (const j of bd) { if (nt > 26) break; const x = X(j), y = Y(j); if ((x && y && x < W - 1 && y < H - 1) || !dry(j) || dist(j, i) < 10 || (x + y) % 5) continue; nt++; const c = route(j, i, true); if (c && G[i] < bl) { bl = G[i]; p = c; } } if (!p.length) { const q = [i], v = new Set(q); for (let n = 0; n < q.length; n++) around(q[n], 1, j => { if (!v.has(j) && dry(j)) { v.add(j); q.push(j); } }); const l = q.filter(j => !S.b[j] && dist(j, i) > 12 && nearRoad(j, 2, 1) > 1).sort((a, b) => dist(b, i) - dist(a, i)); for (let n = 0; n < Math.min(8, l.length); n++) { const c = route(l[n * 9] ?? l[n], i, true); if (c) { p = c; break; } } } // sem saída por terra: um ramal até a outra ponta
  S.rail = p; p.forEach(j => { const b = S.B[S.b[j]]; if (b && b.id !== S.b[i] && !PUB[b.k]) { if (b.k === 'casa') S.disp += fam(b); kill(b); } }); }
// Uma semana de obras: prédios, evoluções e frentes de rua ou muralha
function pronto(b) {
  delete b.ob; delete b.obt; if (b.k === 'casa') b.p = 4; if (!PUB[b.k]) return;
  S.feito[b.k] = S.feito[b.k] || year(); if (b.k === 'quartel') { b.sd = 14; b.rc = 6; } if (b.k === 'estacao') trilhos(b.i);
  log(`Inauguração: ${nomeB(b).toLowerCase()}.`, 'bom', b.i); needs(); desbloqueios(); marcos();
}
function obras() {
  const vel = [.7, 1, 1.35][S.gas.func] * (dec('mutirao') ? 2 : 1) * (greve('moradores') ? .5 : 1) * (tem('secretaria') ? 1.2 : 1) * (S.pop <= 150 && S.falta.some(q => q[0] === 'mad' && q[1] > .15) ? .45 : 1 - .13 * semMat());
  for (const b of Object.values(S.B)) { if (b.bar && --b.bar <= 0) { delete b.bar; delete b.bart; } if (b.ob && (b.ob -= vel) <= 0) pronto(b); if (b.mo && (b.mo -= vel) <= 0) { delete b.mo; b.m = b.mA || (b.m || 0) + 1; delete b.mA; perdeCarater(b); /* b.hs: evoluir apaga o caráter histórico */ log(`Evolução: agora é ${nomeB(b).toLowerCase()}.`, 'bom', b.i); needs(); } }
  for (const v of S.vias.flatMap(v => v.k === 3 || v.k === 'pal' ? [v, v, v] : [v, v])) { /* b.hs: no Marco Zero as obras de via andam mais depressa que no original */ if ((v.t -= vel) > 0) continue; const i = v.c.shift(); if (i === undefined) continue; const nx = v.c[0]; v.t = nx === undefined ? 1 : S.ter[nx] === T.RIO ? 5 : v.k === 3 || v.k === 'pal' || v.k === 'luz' ? 1 : 2;
    if (v.k === 'esg') { if (S.road[i] >= 3) { S.esg[i] = 1; ESG = AGU = null; if (!S.feito.rede) { S.feito.rede = year(); log('Os primeiros canos de esgoto são enterrados sob a rua. Falta garantir para onde eles vão.', 'bom', i); desbloqueios(); } } continue; }
    if (DQ[v.k]) { const b = S.B[S.b[i]]; if (b && v.k === 'dique') { if (b.k !== 'roca') continue; kill(b); } S.dq[i] = DQ[v.k].v; if (v.k === 'dique') S.mata[i] = 0; CHEIA = null; continue; }
    if (v.k === 'agu') { if (S.road[i] >= 3) { S.agu[i] = 1; ESG = AGU = null; if (!S.feito.encan) { S.feito.encan = year(); log('Os primeiros canos de água passam sob a rua. Falta uma fonte que os abasteça.', 'bom', i); desbloqueios(); } } continue; }
    if (v.k === 'luz') { if (S.road[i]) { S.luz[i] = v.l; if (!S.feito.lampiao) { S.feito.lampiao = year(); log('O primeiro lampião se acende. As ruas começam a ter luz à noite.', 'bom', i); desbloqueios(); } } continue; }
    const b = S.B[S.b[i]]; if (b && PUB[b.k]) continue;
    if (v.k === 'muro' || v.k === 'pal') { if (b) continue; S.muro[i] = v.k === 'pal' ? 2 : 1; S.mata[i] = 0; if (S.road[i] === 1 || S.road[i] === 2) S.road[i] = S.wear[i] = S.tr[i] = 0; LAB = null; continue; } // via oficial vira portão; trilha se fecha
    if (b) { if (b.k === 'casa') S.disp += fam(b); if (b.k !== 'roca') bump(b.f ? -1.4 : -.8); kill(b); } S.road[i] = Math.max(S.road[i], v.k); if (v.eq) equipa(i, v.eq); if (S.ter[i] === T.RIO) NAV = null; S.mata[i] = 0; S.fec[i] = 0; }
  const n = S.vias.length; S.vias = S.vias.filter(v => v.c.length); if (n !== S.vias.length) { occupations(); needs(); avisaPortao(); }
}
const planejado = () => new Set(S.vias.flatMap(v => v.c));
// ---------- Desbloqueios ----------
const velho = k => (PUB[k].col && !(S.ini < 1750)) || (PUB[k].ate && year() >= PUB[k].ate); // exigência que já não pode ser construída deixa de valer
const teve = k => S.feito[k] || velho(k) || (k === 'porto' && !!S.feito.fluvial); // porto de rio abre as mesmas portas que o de mar
// ---------- MARCO ZERO: a praça cresce por escolha do jogador, e cada nível abre uma época (não existe no jogo original) ----------
var PRACA = [null,
  { n: 'Largo de terra', ep: 'Povoado', fim: 1759, d: 'Um descampado com um marco de madeira. Tudo começa aqui.' },
  { n: 'Praça de pedra', ep: 'Vila', de: 1560, fim: 1849, pop: 60, req: ['chafariz', 'capela'], c: 140, mt: { ped: 24, mad: 10 }, d: 'Calçada de pedra e o marco em cantaria. O povoado vira vila.' },
  { n: 'Praça ajardinada', ep: 'Cidade', de: 1835, fim: 1909, pop: 250, req: ['camara', 'feira'], c: 480, mt: { ped: 50, arg: 30, mad: 20 }, d: 'Canteiros, árvores, bancos e coreto. A vila vira cidade.' },
  { n: 'Praça iluminada', ep: 'Cidade industrial', de: 1898, fim: 1949, pop: 900, req: ['escola'], c: 1500, mt: { ped: 80, arg: 60, fer: 20 }, d: 'Fonte, postes de luz e passeios em mosaico. Chegam a indústria e o asfalto.' },
  { n: 'Praça moderna', ep: 'Metrópole', de: 1945, fim: 1999, pop: 2500, req: ['prefeitura'], c: 4200, mt: { arg: 120, fer: 50, aco: 20 }, d: 'Espelho-d’água, marquise e linhas retas. A cidade cresce para cima.' },
  { n: 'Praça contemporânea', ep: 'Cidade conectada', de: 1995, fim: 9999, pop: 6000, req: ['universidade'], c: 9000, mt: { arg: 160, aco: 60 }, d: 'Sombra, água que brota do piso, bicicletas e energia do sol.' }];
var NIVP = { camara: 2, porto: 2, igreja: 2, convento: 2, fortaleza: 2, alfandega: 2, cartorio: 2, jardim: 2, acude: 2, sumidouro: 2, rede: 3 };
var nivelAno = y => y >= 1995 ? 6 : y >= 1941 ? 5 : y >= 1900 ? 4 : y >= 1840 ? 3 : y > 1700 ? 2 : 1;
var nivelDe = k => PUB[k].col ? 1 : NIVP[k] || nivelAno(PUB[k].de || 0);
var pedeN = n => n > (S.pn || 1) ? `${PRACA[n].n.toLowerCase()} no marco zero` : '';
function faltaPraca() { const n = (S.pn || 1) + 1, p = PRACA[n]; if (!p) return []; const m = cabe(p.mt), l = [[year() >= p.de, 'Ano de ' + p.de], [S.pop >= p.pop, p.pop + ' moradores'], ...p.req.map(q => [teve(q), PUB[q].n]), [S.money >= p.c * price(), nf(Math.ceil(p.c * price())) + ' contos'], ...Object.entries(m).map(([k, v]) => [(S.est[k] || 0) >= v, `${v} de ${COM[k].n.toLowerCase()}`])]; return l; }
function sobePraca() { const n = (S.pn || 1) + 1, p = PRACA[n]; if (!p) return 'A praça já está no último nível.'; const f = faltaPraca().filter(q => !q[0]); if (f.length) return 'Falta: ' + f.map(q => q[1].toLowerCase()).join(', ') + '.'; const e = gasta({ m: Math.ceil(p.c * price()) }, cabe(p.mt)); if (e) return e; S.pn = n; S.pnA = S.pnA || {}; S.pnA[n] = year(); bump(8); log(`O marco zero agora é uma ${p.n.toLowerCase()}. Começa a época “${p.ep}”.`, 'marco', S.center); return ''; }
var anoCasa = b => { const c = b.rf ?? b.born, a = anoDe(c); if (!S.pn || !b.k || !['casa', 'venda', 'oficina'].includes(b.k)) return a; if (b.ek !== c) { b.ek = c; b.ey = Math.min(a, PRACA[S.pn].fim); } return b.ey; }; // a casa segue o gosto da época que a praça abriu
function falta(k) { const p = PUB[k], f = []; if (nivelDe(k) > (S.pn || 1)) f.push(pedeN(nivelDe(k))); if (p.era > S.era) f.push('a era do porto'); if (p.col && !(S.ini < 1750)) f.push('uma partida iniciada em 1500'); if (SOMAR[k] && !temMar()) f.push('mar neste mapa'); if (p.de && year() < p.de) f.push('o ano de ' + p.de); p.req.filter(q => !teve(q)).forEach(q => f.push(PUB[q].n.toLowerCase())); if (p.pop && S.pop < p.pop && !S.feito[k]) f.push(p.pop + ' moradores'); return f.join(', '); }
function faltaEvo(k, nv) { const m = NIVM[(nv || 0) + 1][k], f = []; if (pedeN(nivelAno(m.de))) f.push(pedeN(nivelAno(m.de))); if (year() < m.de) f.push('o ano de ' + m.de); (m.req || []).filter(q => !teve(q)).forEach(q => f.push(PUB[q].n.toLowerCase())); if (m.pop && S.pop < m.pop) f.push(m.pop + ' moradores'); if (m.ind && !minas(m.ind).length) f.push(REC[m.ind].ind.toLowerCase()); return f.join(', '); }
function desbloqueios() {
  const l = {}; for (const k in PUB) if (!velho(k) && !falta(k)) l[k] = 1; for (const k in MOD) if (!faltaEvo(k)) l['+' + k] = 1; for (const k in MOD2) if (!faltaEvo(k, 1)) l['*' + k] = 1; for (const k in MOD3) if (!faltaEvo(k, 2)) l['^' + k] = 1; for (const q of [4, 5]) for (const k in NIVM[q]) if (!faltaEvo(k, q - 1)) l[q + k] = 1; if (year() >= ASFALTO) l['#asfalto'] = 1;
  if (S.lib) { const n = Object.keys(l).filter(k => !S.lib[k]).map(k => k[0] === '#' ? 'Rua asfaltada' : k[0] === '^' ? MOD3[k.slice(1)].n : k[0] === '4' || k[0] === '5' ? NIVM[+k[0]][k.slice(1)].n : k[0] === '*' ? MOD2[k.slice(1)].n : k[0] === '+' ? MOD[k.slice(1)].n : PUB[k].n); if (n.length) { log(`Desbloqueado: ${n.join(', ').toLowerCase()}.`, 'marco'); S.novo = n; } }
  S.lib = Object.assign(S.lib || {}, l);
}

// ---------- Ações do governante sobre o mapa ----------
// ---------- Traçador: dado o começo e o fim, desenha a via ----------
// Anda reto sempre que dá, usa trechos de 45 graus para chegar a um ponto fora do eixo e contorna água, serra, morro e prédios.
// modo: 'auto' ou 'quadra' (só ângulos retos). tipo: 3, 4, 5, 'luz', 'muro' ou 'pal'
const PASSO = [[1, 0], [1, 1], [0, 1], [-1, 1], [-1, 0], [-1, -1], [0, -1], [1, -1]];
function custoVia(i, tipo) {
  const t = S.ter[i], r = S.road[i], b = S.B[S.b[i]]; if (tipo === 'luz') return r ? .4 : 40; if (tipo === 'esg' || tipo === 'agu') return r >= 3 ? .4 : 40; if (S.al[i]) return Infinity;
  if (tipo === 'dique' || tipo === 'cais') return !dry(i) || t === T.SERRA || (tipo === 'dique' && b && b.k !== 'roca') || S.muro[i] ? Infinity : tipo === 'cais' ? naMargem(i) ? .3 : 9 : 1;
  if (tipo === 'muro' || tipo === 'pal') return !dry(i) || b || praca(i) ? Infinity : 1 + (t === T.MORRO ? .3 : 0);
  if (t === T.MAR || (b && (PUB[b.k] || b.hs))) return Infinity; if (r >= 3) return r < tipo ? .3 : .8;
  let c = t === T.RIO ? 7 : t === T.SERRA ? 10 : t === T.MORRO ? 2.3 : 1; if (b) c += b.k === 'roca' ? 1.5 : 9; if (S.muro[i]) c += 1; if (S.zone[i] > 6) c += 6; if (S.mata[i]) c += .1; if (S.rec[i]) c += .8; if (r) c -= .15;
  if (t > 1) { let ag = 0, viz = 0; const x = X(i), y = Y(i); for (const [p, q] of PASSO) if (inside(x + p, y + q)) { const j = I(x + p, y + q); if (S.ter[j] < 2) ag = 1; if (S.road[j] >= 3) viz = 1; } c += ag * .7 + viz * .45; } // não anda colada na margem nem em outra rua
  return c;
}
// O fim gruda no eixo do começo: quase reto vira reto, quase 45 graus vira 45 graus
function alinhaFim(a, b, modo) {
  const dx = X(b) - X(a), dy = Y(b) - Y(a), g = Math.max(Math.abs(dx), Math.abs(dy)), p = Math.min(Math.abs(dx), Math.abs(dy)), hz = Math.abs(dx) >= Math.abs(dy); if (!p) return b;
  const f = modo === 'auto' ? Math.max(1, Math.min(2, g * .06)) : Math.max(1, Math.min(4, g * .16)); if (S.road[b] >= 3 && p > 1) return b; if (p <= f) return hz ? I(X(b), Y(a)) : I(X(a), Y(b));
  if (modo === 'auto' && g - p <= f) { const x = X(a) + Math.sign(dx) * p, y = Y(a) + Math.sign(dy) * p; return I(x, y); } return b;
}
let PLC = null;
const linhaR = (a, b) => { const o = [a], x = X(a), y = Y(a), dx = X(b) - x, dy = Y(b) - y, n = Math.max(Math.abs(dx), Math.abs(dy)); for (let k = 1; k <= n; k++) o.push(I(Math.round(x + dx * k / n), Math.round(y + dy * k / n))); return o; };
const custoDe = (l, tipo) => { let g = 0; for (let k = 1; k < l.length; k++) { const a = l[k - 1], b = l[k], c = custoVia(b, tipo); if (c === Infinity) return c; if (X(a) !== X(b) && Y(a) !== Y(b)) { const p = custoVia(I(X(b), Y(a)), tipo), q = custoVia(I(X(a), Y(b)), tipo); if (p === Infinity && q === Infinity) return p; g += c * 1.42; } else g += c; } return g; };
function planeja(a, b, modo = 'auto', tipo = 3) {
  const ch = [a, b, modo, tipo, S.tick, S.q, S.vias.length].join(); if (PLC && PLC.ch === ch && PLC.S === S) return PLC.l.slice();
  const sobre = tipo === 'luz' || tipo === 'esg' || tipo === 'agu', fim = sobre ? b : alinhaFim(a, b, modo), x0 = X(a), y0 = Y(a), x1 = X(fim), y1 = Y(fim), D = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)), mg = Math.max(10, Math.min(34, D * .6 | 0)), ax = Math.max(0, Math.min(x0, x1) - mg), ay = Math.max(0, Math.min(y0, y1) - mg), w = Math.min(W - 1, Math.max(x0, x1) + mg) - ax + 1, h = Math.min(H - 1, Math.max(y0, y1) + mg) - ay + 1;
  const n = w * h, custo = new Float32Array(n).fill(-1), G = new Float32Array(n * 9).fill(1e9), de = new Int32Array(n * 9).fill(-1), hp = [], K = D > 70 ? 1.35 : 1.08, menor = sobre ? .4 : typeof tipo === 'number' ? (tipo > 3 ? .3 : .8) : 1;
  const cst = (x, y) => { const k = (y - ay) * w + x - ax; if (custo[k] < 0) custo[k] = custoVia(I(x, y), tipo); return custo[k]; }, est = (x, y) => { const u = Math.abs(x - x1), v = Math.abs(y - y1); return (modo === 'quadra' ? u + v : Math.max(u, v) + .48 * Math.min(u, v)) * menor * K; };
  const poe = (f, e) => { let k = hp.length; hp.push([f, e]); while (k) { const p = (k - 1) >> 1; if (hp[p][0] <= f) break; hp[k] = hp[p]; k = p; } hp[k] = [f, e]; }, tira = () => { const o = hp[0], l = hp.pop(); if (hp.length) { let k = 0; for (;;) { let c = 2 * k + 1; if (c >= hp.length) break; if (c + 1 < hp.length && hp[c + 1][0] < hp[c][0]) c++; if (hp[c][0] >= l[0]) break; hp[k] = hp[c]; k = c; } hp[k] = l; } return o; };
  const s0 = ((y0 - ay) * w + x0 - ax) * 9 + 8; G[s0] = 0; poe(est(x0, y0), s0); let ok = -1;
  for (let v = 0; hp.length && v < 260000; v++) { const [f, e] = tira(), k = Math.floor(e / 9), d = e % 9, x = k % w + ax, y = Math.floor(k / w) + ay; if (x === x1 && y === y1) { ok = e; break; } if (f > G[e] + est(x, y) + 1e-3) continue;
    for (let m = 0; m < 8; m++) { if (m % 2 && modo === 'quadra') continue; let vira = 0; if (d < 8) { vira = Math.abs(m - d); if (vira > 4) vira = 8 - vira; if (vira > 2) continue; } const nx = x + PASSO[m][0], ny = y + PASSO[m][1]; if (nx < ax || ny < ay || nx >= ax + w || ny >= ay + h) continue; let c = cst(nx, ny); if (nx === x1 && ny === y1 && c === Infinity) c = 5; if (c === Infinity) continue;
      if (m % 2) { const p = cst(nx, y), q = cst(x, ny); if (p === Infinity && q === Infinity) continue; c = c * 1.48 + (S.ter[I(nx, ny)] === T.RIO ? 3 : 0) + (!sobre && (S.road[I(x, y)] >= 3) !== (S.road[I(nx, ny)] >= 3) ? 1.4 : 0); } // esquina com rua existente é melhor em ângulo reto
      const g = G[e] + c + (vira === 1 ? 1.5 : vira === 2 ? 2.6 : 0), z = ((ny - ay) * w + nx - ax) * 9 + m; if (g < G[z] - 1e-4) { G[z] = g; de[z] = e; poe(g + est(nx, ny), z); } } }
  let l = []; if (ok >= 0) { for (let e = ok; e >= 0; e = de[e]) { const k = Math.floor(e / 9); l.push(I(k % w + ax, Math.floor(k / w) + ay)); } l.reverse(); } else l = null;
  // A reta que liga os dois pontos, em qualquer ângulo, vale mais do que um desvio em L, a não ser que atropele algo
  if (l && modo === 'auto' && !sobre && fim !== a) { const r = linhaR(a, fim), c = custoDe(r, tipo); if (c <= custoDe(l, tipo) * 1.2 + 3) l = r; }
  PLC = { ch, S, l: l || [] }; return PLC.l.slice();
}
function roadQuote(cells, kind) { return tool === 'via' && sub === 'ave' && PLANO ? aveQuote() : viaQuote(cells, kind); } // b.hs: avenida tem conta própria
function viaQuote(cells, kind) {
  if (kind === 'luz') return luzQuote(cells); if (kind === 'esg') return esgQuote(cells); if (kind === 'agu') return aguQuote(cells); const E = equipo();
  let m = 0, ok = [], hit = 0; const pl = new Set(S.vias.filter(v => v.k !== 'muro' && v.k !== 'pal').flatMap(v => v.c)); // b.hs
  for (const i of new Set(cells)) {
    const t = S.ter[i], r = S.road[i], b = S.B[S.b[i]]; if (t === T.MAR || !sabe(i) || S.al[i] || r >= kind || pl.has(i) || (b && (PUB[b.k] || b.hs))) continue;
    ok.push(i); if (S.muro[i]) m += 4; let k = r >= 3 ? 0 : r ? 2 : t === T.RIO ? 32 : 5 + (S.mata[i] ? 1 : 0) + (t === T.MORRO ? 4 : t === T.SERRA ? 24 : 0);
    if (kind === 4) k += t === T.RIO ? 14 : 8; if (kind === 5) k += t === T.RIO ? 26 : r === 4 ? 10 : 16; if (b && b.k !== 'roca') { k += b.f ? 34 : 12; hit++; }
    m += k + extraVia(i, E);
  }
  return { m: Math.ceil(m * price()), ok, hit, eq: nomeEq(E), mt: matVia(kind, ok) };
}
function buildRoad(cells, kind) {
  if (kind === 'luz') return buildLuz(cells); if (kind === 'esg') return buildEsg(cells); if (kind === 'agu') return buildAgu(cells);
  if (kind === 5 && pedeN(4)) return 'O asfalto pede a praça iluminada no marco zero.';
  if (kind === 5 && year() < ASFALTO) return `O asfalto só chega em ${ASFALTO}. Até lá, use pedra.`;
  const q = roadQuote(cells, kind); if (!q.ok.length) return 'Nada a construir neste trecho.'; const e = gasta(q, q.mt); if (e) return e;
  q.ok.forEach((i, k) => { if (k % 3 === 0) revela(i, 7); }); S.vias.push({ c: q.ok, k: kind, n: q.ok.length, t: 1, eq: equipo() }); return '';
}
function trailFrom(i) { const q = [i], s = new Set(q); for (let k = 0; k < q.length && q.length < 18; k++) around(q[k], 1, j => { if (!s.has(j) && S.road[j] && S.road[j] < 3 && q.length < 18) { s.add(j); q.push(j); } }); return q; }
// Zona não custa nada, mas só vale onde há via oficial por perto (feita ou já em obras). Lavoura também vale sem via perto da fundação ou de qualquer casa; mata não precisa.
const ACESSO = { 1: 2, 2: 2, 3: 5, 6: 2, 7: 3, 8: 3 };
// Lavoura não pede via: basta dar para chegar por terra (vau de rio vale). Os colonos abrem o caminho
let APE = null; function aPe() {
  if (APE && APE.S === S && APE.t === S.tick) return APE.m; const m = new Uint8Array(N), q = [S.center, ...(S.rurais || []).map(c => c.i)]; for (const i of q) m[i] = 1; /* b.hs: comunidade rural também é ponto de partida */
  for (let h = 0; h < q.length; h++) { const x = X(q[h]), y = Y(q[h]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (!inside(x + a, y + b)) continue; const i = I(x + a, y + b); if (m[i] || !(dry(i) || S.road[i] || vaus()[i])) continue; /* b.hs: rio só por ponte ou baixio */ m[i] = 1; q.push(i); } } APE = { S, t: S.tick, m }; return m;
}
function caminhoRoca(i, w) { // trilha do lote até a via ou trilha mais próxima no rumo da cidade
  const c = route(i, S.center); if (!c) return 0; if (dist(c[0], i) > dist(c[c.length - 1], i)) c.reverse(); let n = 0; for (const j of c) { if (S.road[j] && j !== i) break; if (S.b[j] || S.al[j] || j === i) continue; S.wear[j] = Math.max(S.wear[j], w); if ((dry(j) || vaus()[j]) && !S.muro[j] && S.zone[j] < 7) { S.road[j] = R.TRILHA; S.mata[j] = 0; } S.fec[j] = 0; n++; } return n;
}
const semAcesso = (cells, z) => !cells.some(sabe) ? 'Terra desconhecida. Mande uma expedição antes.' : z === Z.LAVOURA ? 'Só se chega ali pela água. Faça uma ponte, use um baixio ou escolha terras deste lado do rio.' : 'Sem acesso. Abra uma via oficial por perto antes de marcar aqui.';
function zoneQuote(cells, z) { const pe = z === Z.LAVOURA ? aPe() : null, pl = planejado(), d = ACESSO[z], ok = []; let fora = 0, toca = !d; for (const i of cells) { if (!dry(i) || !sabe(i) || S.al[i] || (d && tratado(i))) continue; let a = !d || (pe && pe[i]); if (d && !a && !pe) around(i, d, j => { if (S.road[j] >= 3 || pl.has(j)) a = true; }); if (a) toca = true; if (S.zone[i] === z) continue; if (!a) fora++; ok.push(i); } return toca ? { ok, fora, m: 0 } : { ok: [], fora: fora || 1, m: 0 }; }
// Preenchimento: a partir de um ponto, toma toda a área cercada por vias oficiais, água, serra, muros, trilhos, aldeias e prédios públicos.
// Pinta só o que tem a mesma zona do ponto clicado, então um comércio já marcado no meio do quarteirão fica como está
const MAXENCHE = 2000;
function preenche(i, zn) { // com zn (a zona a marcar), terreno aberto demais recebe só um pedaço em volta do clique
  const pl = planejado(), tr = new Set(S.rail), M = new Map(), lim = j => { let r = M.get(j); if (r === undefined) { const b = S.B[S.b[j]]; r = !!(!dry(j) || S.road[j] >= 3 || pl.has(j) || S.muro[j] || S.al[j] || tr.has(j) || praca(j) || tratado(j) || S.zone[j] > 6 || (b && PUB[b.k])); M.set(j, r); } return r; };
  if (i < 0 || lim(i)) return { l: [], fora: 1 }; const z = S.zone[i], fecha = (x, y) => !inside(x, y) || lim(I(x, y));
  // vão: passagem estreita, como a sobra entre o fim da rua e a margem. Só conta como fechada quando a área, sem isso, fica aberta
  const vao = (j, k) => { const x = X(j), y = Y(j); for (const [a, b] of [[1, 0], [0, 1]]) { let n = 1; for (const s of [1, -1]) for (let d = 1; n <= k && !fecha(x + a * d * s, y + b * d * s); d++) n++; if (n <= k) return true; } return false; };
  for (let k = 0; k < 4; k++) { if (k && vao(i, k)) break; const q = [i], v = new Set(q); let abre = false; for (let h = 0; h < q.length; h++) { if (q.length > MAXENCHE) { abre = true; break; } const x = X(q[h]), y = Y(q[h]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (!inside(x + a, y + b)) continue; const j = I(x + a, y + b); if (!v.has(j) && !lim(j) && !(k && vao(j, k))) { v.add(j); q.push(j); } } } if (!abre) return { l: q.filter(j => S.zone[j] === z) }; }
  if (zn === undefined) return { l: [], aberta: 1 };
  const pe = zn === Z.LAVOURA && aPe(), d = zn === Z.LAVOURA ? 0 : ACESSO[zn] || 0, raio = d ? 7 : 4.5, bom = j => { if (!sabe(j) || (pe && !pe[j])) return false; if (!d) return true; let a = false; around(j, d, k => { if (S.road[k] >= 3 || pl.has(k)) a = true; }); return a; };
  if (!bom(i)) return { l: [], aberta: 1, longe: 1 }; const q = [i], v = new Set(q); for (let h = 0; h < q.length; h++) { const x = X(q[h]), y = Y(q[h]); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (!inside(x + a, y + b)) continue; const j = I(x + a, y + b); if (v.has(j) || lim(j) || dist(i, j) > raio || !bom(j)) continue; v.add(j); q.push(j); } } return { l: q.filter(j => S.zone[j] === z), aberta: 1 };
}
function setZone(cells, z) { ZV++; PERI = null; LOTES = null; const q = zoneQuote(cells, z); if (!q.ok.length) return q.fora ? semAcesso(cells, z) : 'Nada a mudar nesta área.'; const cv = q.ok.filter(i => S.zone[i] === Z.CEMITERIO).length; if (cv && S.tum > 40) { bump(-Math.min(9, cv * .6)); log('Um cemitério é desfeito. As famílias não perdoam.', 'mau', q.ok[0]); }
  q.ok.forEach(i => { S.zone[i] = z; S.den[i] = 0; if (z > 6) { S.mata[i] = 0; S.br[i] = 0; } const b = S.B[S.b[i]]; if (b && b.k === 'roca') b.f = z === Z.LAVOURA ? 1 : 0; });
  if (z === Z.LAVOURA && S.fund) { let p = q.ok[0]; for (const i of q.ok) if (dist(i, S.center) < dist(p, S.center)) p = i; if (nearRoad(p, 2, 1) > 2 && caminhoRoca(p, 9) > 2) log('Colonos abrem um caminho até a nova lavoura.', 'bom', p); } return ''; }
const cost = k => Math.round(PUB[k].c * price() / 5) * 5;
const cheio = k => PUB[k].max && todos(k).filter(b => !b.h).length >= PUB[k].max;
function canBuild(k, i) {
  if (!sabe(i)) return 'Terra desconhecida. Mande uma expedição antes de construir aqui.';
  const p = PUB[k]; if (p.via) return 'Isto é uma melhoria da rua: use Vias.'; if (p.ate && year() >= p.ate) return 'Isso já é coisa do passado.'; const fl = falta(k); if (fl) return `Bloqueado. Falta: ${fl}.`; if (p.max && cheio(k)) return 'O limite desta construção já foi atingido.';
  if (k === 'poco' && !lencol(i)) return 'Aqui não há lençol freático. Abra o poço numa área azul.';
  if (k === 'captacao' && !(S.fresh[i] <= 5)) return 'Precisa ficar a até 5 quadras de um rio ou lagoa.';
  if (k === 'caca') { if (S.leis.matas) return 'A lei de Proteção das matas proíbe novas cabanas de caça.'; if (mataCaca(i) < 10) return 'Precisa ficar perto da mata, onde há bichos.'; }
  if (k === 'madeireira') { if (S.leis.matas) return 'A lei de Proteção das matas proíbe novas madeireiras.'; if (matasDe(i) < 8) return 'Precisa ficar perto da mata.'; }
  if (k === 'fazenda') { const c = encaixe(k, i); if (c && !terraJunto(c).length) return 'A sede precisa ficar colada a uma área marcada como lavoura.'; if (c && c.some(j => fazDe(j))) return 'Esta lavoura já tem uma sede.'; }
  if (!encaixe(k, i)) return COSTA[k] ? `Precisa ficar ${SOMAR[k] ? 'à beira-mar' : k === 'fluvial' ? 'à beira de um rio navegável' : 'à beira do mar ou de um rio navegável'}${tamN(k) ? ', em terreno livre de ' + tamN(k) : ''}.` : tamN(k) ? `Precisa de terreno livre de ${tamN(k)}.` : 'Escolha um terreno livre.'; return '';
}
function build(k, i) {
  const e = canBuild(k, i) || gasta({ m: cost(k) }, matDe(k)); if (e) return e; if (S.b[i]) kill(S.B[S.b[i]]); const nb = put(k, i); if (MOD[k] && MOD[k].vel && !faltaEvo(k)) nb.m = 1; i = nb.i;
  const c = route(i, S.center); if (c) c.forEach(j => { if (!S.b[j]) S.wear[j] += 3; });
  log(`Obra iniciada: ${nomeB(nb).toLowerCase()}, ${PUB[k].m} meses.`, '', i); needs(); return '';
}
function demolish(b) { if (PUB[b.k]) { if (b.k === 'conjunto' && b.p) S.disp += b.p / 6; const n = nomeB(b), h = b.h; kill(b); if (b.k === 'estacao') S.rail = []; bump(h ? -6 : -3); log(h ? `${n}: um pedaço da história da cidade vem abaixo.` : `${n}: construção demolida.`, 'mau', b.i); needs(); } }

// ---------- Destruir: o que está dentro da área marcada ----------
function destQuote(cells, modo) {
  const bs = new Set(), vias = [], muros = [], matas = [], cs = new Set(cells), t = modo === 'tudo', viaT = t || modo === 'vias';
  for (const i of cs) { const b = S.B[S.b[i]]; if (b && !b.hs && (t || modo === 'predios')) bs.add(b); if ((t || modo === 'vias') && S.road[i] && i !== S.center && !praca(i)) vias.push(i); if ((t || modo === 'vias') && (S.muro[i] || S.dq[i])) muros.push(i); if (modo === 'mata' && (S.mata[i] || S.br[i])) matas.push(i); }
  const l = [...bs], casas = l.filter(b => b.k === 'casa'); let m = vias.length + muros.length * 2 + matas.length * .5, ap = 0;
  for (const b of l) { m += b.k === 'roca' ? 1 : PUB[b.k] ? 5 * celulas(b).length : b.f ? 14 : 4; ap += PUB[b.k] ? (b.h ? 6 : 3) : b.k === 'roca' ? .2 : b.f ? 1 : .6; }
  return { l, vias, muros, matas, casas: casas.length, gente: Math.round(casas.reduce((a, b) => a + (b.p || 0), 0)), pub: l.filter(b => PUB[b.k]).length, m: Math.ceil(m * price()), ap: Math.round(Math.min(35, ap)), n: l.length + vias.length + muros.length + matas.length + S.vias.reduce((a, v) => a + (t || modo === 'vias' ? v.c.filter(c => cs.has(c)).length : 0), 0) };
}
function destruir(cells, modo) {
  const q = destQuote(cells, modo), cs = new Set(cells); if (!q.n) return 'Nada para destruir nesta área.';
  if (S.leis.posse && q.casas) return 'O Direito de posse proíbe derrubar moradias. Revogue a lei antes.'; if (S.leis.matas && q.matas.length && modo === 'mata') return 'A Proteção das matas proíbe o corte.';
  const e = pay(q); if (e) return e; if (S.leis.matas) q.matas.length = 0;
  for (const b of q.l) { if (b.k === 'casa') S.disp += fam(b) * .85; if (b.k === 'estacao') S.rail = []; if (priv(b)) S.removidas++; kill(b); }
  q.vias.forEach(i => { S.road[i] = 0; S.luz[i] = 0; S.esg[i] = 0; S.agu[i] = 0; ESG = AGU = null; S.wear[i] = 0; S.tr[i] = 0; S.fec[i] = S.tick + 24; }); q.muros.forEach(i => { S.muro[i] = 0; }); q.matas.forEach(i => { if (S.mata[i]) S.est.mad = Math.min(armazem('mad') * 1.5, (S.est.mad || 0) + 1); S.mata[i] = 0; S.br[i] = 0; S.matO[i] = 0; });
  if (modo !== 'mata' && modo !== 'predios') { S.vias.forEach(v => { v.c = v.c.filter(c => !cs.has(c)); }); S.vias = S.vias.filter(v => v.c.length); }
  if (q.ap) bump(-q.ap); if (q.casas > 2 && opo('moradores')) opo('moradores').m += .1;
  if (q.l.some(b => b.k !== 'roca')) log(`O governo derruba ${q.l.filter(b => b.k !== 'roca').length} construções${q.gente ? `. ${q.gente} pessoas procuram outro lugar` : ''}.`, 'mau', cells[0]);
  occupations(); needs(); return '';
}

// ---------- Muralha e patrimônio ----------
// Contra enchentes: dique de terra segura cheias comuns e grandes; cais de pedra, na margem, segura até as maiores
const DQ = { dique: { v: 1, n: 'Dique', c: 5, alt: 2, d: 'Barreira de terra. Segura cheias comuns e grandes' }, cais: { v: 2, n: 'Cais de pedra', c: 13, alt: 3, d: 'Muro na beira do rio ou do mar, que não tira terreno de ninguém. Segura até as maiores cheias e ressacas' } }, altDq = i => S.dq[i] === 2 ? 3 : S.dq[i] === 1 ? 2 : 0;
const naMargem = i => { let v = false; around(i, 1, j => { if (S.ter[j] < 2) v = true; }); return v; };
function dqQuote(cells, k) { const D = DQ[k], ok = []; let m = 0; for (const i of new Set(cells)) { if (!dry(i) || S.ter[i] === T.SERRA || S.al[i] || S.muro[i] || S.dq[i] >= D.v || (k === 'dique' && S.b[i] && S.B[S.b[i]].k !== 'roca') || i === S.center || (k === 'cais' && !naMargem(i)) || S.vias.some(v => v.c.includes(i))) continue; ok.push(i); m += D.c * (S.road[i] >= 3 ? 1.3 : 1); } return { ok, m: Math.ceil(m * price()), w: 0, mt: matVia(k, ok) }; }
function buildDq(cells, k) { if (k === 'cais' && !teve('camara')) return 'Bloqueado. Falta: câmara.'; const q = dqQuote(cells, k); if (!q.ok.length) return k === 'cais' ? 'O cais fica na margem, colado na água.' : 'Nada a construir neste trecho.'; const e = gasta(q, q.mt); if (e) return e; S.vias.push({ c: q.ok, k, n: q.ok.length, t: 1 }); return ''; }
function dqTrecho(i) { const q = [i], s = new Set(q); for (let k = 0; k < q.length && q.length < 14; k++) around(q[k], 1, j => { if (!s.has(j) && S.dq[j] === S.dq[i] && q.length < 14) { s.add(j); q.push(j); } }); return q; }
function tiraDq(i) { const c = dqTrecho(i), e = pay({ m: Math.ceil(c.length * price()) }); if (e) return e; c.forEach(j => { S.dq[j] = 0; }); CHEIA = null; return ''; }
// Terreno que a água alcança: nível 1 (cheia comum), 2 (grande) ou 3 (histórica). A água contorna, mas não passa por cima do que é mais alto que ela
let CHEIA = null; const ALCANCE = { rio: [0, 2, 4, 7], mar: [0, 1, 2, 3] };
function alaga(L, src = 'rio') {
  const ch = [L, src, S.tick, S.seed, W].join(); if (CHEIA && CHEIA.S === S && CHEIA[ch]) return CHEIA[ch]; if (!CHEIA || CHEIA.S !== S || CHEIA.t !== S.tick) CHEIA = { S, t: S.tick };
  const alv = src === 'mar' ? T.MAR : T.RIO, d = new Uint8Array(N).fill(99), q = [], o = [], cx = [...ativos('acude'), ...ativos('parquelin')], R = ALCANCE[src][L]; for (let i = 0; i < N; i++) if (S.ter[i] === alv) { d[i] = 0; q.push(i); }
  for (let k = 0; k < q.length; k++) { const i = q[k]; if (d[i] >= R) continue; const x = X(i), y = Y(i); for (const [a, b] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) { if (!inside(x + a, y + b)) continue; const j = I(x + a, y + b); if (d[j] !== 99 || S.ter[j] !== T.CHAO || altDq(j) >= L || (L < 3 && cx.some(z => dist(z.i, j) < 9))) continue; d[j] = d[i] + 1; q.push(j); o.push(j); } }
  return CHEIA[ch] = o;
}
function muroQuote(cells, k = 'muro') { if (DQ[k]) return dqQuote(cells, k); const pl = new Set(S.vias.filter(v => typeof v.k !== 'number').flatMap(v => v.c)) /* b.hs: rua em obra não abre buraco no muro */, pal = k === 'pal', ok = [...new Set(cells)].filter(i => dry(i) && (pal ? !S.muro[i] : S.muro[i] !== 1) && !S.al[i] && !praca(i) && !S.b[i] && i !== S.center && !pl.has(i)); return { ok, m: Math.ceil(ok.length * (pal ? PALI.c : MURO.c) * price()), w: pal ? Math.ceil(ok.length * PALI.mad) : 0, mt: pal ? {} : matVia('muro', ok) }; }
function buildMuro(cells, k = 'muro') { if (DQ[k]) return buildDq(cells, k);
  const pal = k === 'pal'; if (!pal && !teve('torre')) return 'Bloqueado. Falta: torre de vigia.'; if (year() >= MURO.ate) return 'Muros já não defendem ninguém nesta época.';
  const q = muroQuote(cells, k); if (!q.ok.length) return 'Nada a construir neste trecho.'; if (q.w > (S.est.mad || 0)) return `Falta madeira: precisa de ${q.w}, há ${Math.floor(S.est.mad || 0)}. Uma madeireira resolve.`;
  const e = gasta(q, q.mt || {}); if (e) return e; S.est.mad -= q.w; S.vias.push({ c: q.ok, k, n: q.ok.length, t: 1 }); return '';
}
function muroTrecho(i) { const q = [i], s = new Set(q); for (let k = 0; k < q.length && q.length < 10; k++) around(q[k], 1, j => { if (!s.has(j) && S.muro[j] === S.muro[i] && q.length < 10) { s.add(j); q.push(j); } }); return q; }
const tombaQuote = b => b ? { m: Math.round(PUB[b.k].c * .35 * price()) } : { m: Math.round(S.muro.reduce((a, v) => a + (v === 1), 0) * 2.5 * price()) };
function derrubaMuro(i) { const c = muroTrecho(i), pa = S.muro[i] === 2, e = pay({ m: Math.ceil(c.length * (pa ? .5 : 2) * price()) }); if (e) return e; c.forEach(j => { S.muro[j] = 0; }); if (pa) S.est.mad = Math.min(armazem('mad'), (S.est.mad || 0) + c.length * .2); else if (year() >= MURO.ate) bump(S.tomb ? -5 : -1); needs(); return ''; }
function tombar(b) { const e = pay(tombaQuote(b)); if (e) return e; if (b) { b.t = 1; b.nv = S.tick; } else S.tomb = 1; bump(3); log(`${b ? nomeB(b) : 'A velha muralha'}: patrimônio restaurado e protegido.`, 'bom', b ? b.i : S.muro.indexOf(1)); marcos(); return ''; }
const convQuote = k => ({ m: Math.round(cost(k) * .6), mt: matConv(k) });
function converter(b, k) { const p = PUB[k]; const fl = falta(k); if (fl) return `Bloqueado. Falta: ${fl}.`; if (cheio(k)) return 'O limite desta construção já foi atingido.'; const e = gasta(convQuote(k), matConv(k)); if (e) return e; const old = nomeB(b), i = b.i, c0 = b.c, g0 = b.g; kill(b); const n = put(k, i, { ex: old, t: 1, c: c0, ...(g0 ? { g: g0 } : {}) }); if (MOD[k] && MOD[k].vel && !faltaEvo(k)) n.m = 1; log(`${old} ganha vida nova como ${nomeB(n).toLowerCase()}.`, 'bom', i); needs(); marcos(); return ''; }
const modQuote = b => ({ m: Math.round(evoDe(b).c * price()), mt: matEvo(b) });
const reformaQuote = b => ({ m: Math.round(cost(b.k) * .3) });
function reformar(b) { const e = pay(reformaQuote(b)); if (e) return e; b.nv = S.tick; log(`${nomeB(b)}: reforma concluída.`, 'bom', b.i); economy(); return ''; }
function modernizar(b) { const ev = evoDe(b); if (!ev) return 'Já está no nível mais alto.'; const fl = faltaEvo(b.k, saltoM(b) - 1); if (fl) return `Bloqueado. Falta: ${fl}.`; if (b.mo) return 'A evolução já está em obras.'; const e = gasta(modQuote(b), matEvo(b)); if (e) return e; if (b.k === 'torre') b.mA = saltoM(b); b.mo = b.mot = ev.m * 4; return ''; }
const memoria = () => Object.values(S.B).reduce((a, b) => a + (PUB[b.k] ? b.h ? b.t ? 1.6 : .4 : b.ex ? .8 : b.hs ? .3 : 0 : b.pt ? .8 : 0), S.tomb ? 2.5 : 0);
function historia() { // o tempo passa: o que era defesa vira memória, ou ruína
  if (S.tick % 4) return; const y = year();
  for (const b of Object.values(S.B)) { const p = PUB[b.k]; if (!p) continue;
    if (p.ate && !b.h && some(ateB(b)) === 0) { b.h = 1; b.ht = S.tick; log(`${nomeB(b)}: já não serve à época e vira prédio histórico.`, 'marco', b.i); }
  } /* b.hs: a queda por abandono agora é de cuidado.js */
  for (const k in MOD) if (MOD[k].vel && MOD[k].de === y && ativos(k).some(b => !b.m)) log(`${PUB[k].n}: o serviço ficou antigo. Modernize para manter o alcance.`, 'marco', list(k)[0].i);
  if (y === IGREJA) log('Os enterros saem das igrejas. A cidade precisa de cemitério.', 'marco', S.center); if (y === ENSINO && S.pop > 400) log('Uma lei manda abrir escolas nas vilas e cidades. O povo passa a cobrar educação.', 'marco', S.center); if (y === CULTURA && S.pop > 1500) log('A cidade quer teatro, biblioteca e diversão. Cultura e lazer entram na conta do governo.', 'marco', S.center); if (y === LIMPEZA) log('A cidade passa a recolher o lixo. Zoneie um depósito longe das casas.', 'marco', S.center); if (y === ATERRO) log('Os depósitos de lixo viram aterros sanitários, com menos dano aos vizinhos.', 'marco', S.center);
  if (y === MURO.ate && S.muro.includes(1)) log('A muralha perde a função militar. Preserve, derrube ou deixe o povo abrir brechas.', 'marco', S.muro.indexOf(1));
}

// ---------- O que a população exige ----------
let SERV = {}; // serviços cobrados em cada época: função que diz se chegam a uma casa
const atende = h => { const k = Object.keys(SERV); return k.length ? k.filter(q => SERV[q](h)).length / k.length : 1; };
// Iluminação: lampiões ficam na própria rua ou caminho. 1 = óleo, 2 = gás, 3 = eletricidade
const LUZT = { 1: { n: 'Lampião a óleo', c: 5, r: 3.2, up: .06 }, 2: { n: 'Lampião a gás', c: 8, r: 4.3, up: .1 }, 3: { n: 'Luz elétrica', c: 11, r: 5.2, up: .14 } };
const acesos = () => { const o = []; for (let i = 0; i < N; i++) if (S.luz[i] && S.road[i]) o.push(i); return o; };
const covLuz = () => { const g = [.8, 1, 1.18][S.gas.serv], m = mascara([...ativos('usina').map(b => [b.i, alc(b)]), ...acesos().map(i => [i, LUZT[S.luz[i]].r * g])]); return h => m[h.i] === 1; };
const luzNivel = () => falta('lampiao') ? 0 : tem('usina') ? 3 : !faltaEvo('lampiao') ? 2 : 1;
function luzQuote(cells) { const L = luzNivel(), pl = planejado(), ok = []; let m = 0; for (const i of new Set(cells)) if (S.road[i] && (S.luz[i] || 0) < L && !pl.has(i)) { ok.push(i); m += LUZT[L].c - (S.luz[i] ? LUZT[S.luz[i]].c * .5 : 0); } return { ok, m: Math.ceil(m * price()) }; }
function buildLuz(cells) { const f = falta('lampiao'); if (f) return `Bloqueado. Falta: ${f}.`; const q = luzQuote(cells); if (!q.ok.length) return cells.some(i => S.road[i]) ? 'Este trecho já tem a melhor luz disponível.' : 'Lampiões só em ruas e caminhos.'; const e = gasta(q, matVia('luz', q.ok)); if (e) return e; S.vias.push({ c: q.ok, k: 'luz', l: luzNivel(), n: q.ok.length, t: 1 }); return ''; }
// ---------- Esgoto: canos sob as vias oficiais e um destino ----------
// Destinos, nesta ordem: fossa, sumidouro ou estação ligados à rede. O que passar da capacidade cai na água, se algum cano chegar perto dela. Sem destino, a rede não serve
let ESG = null, AGU = null;
const ESGC = 7, DESTINO = ['fossa', 'sumidouro', 'esgoto'], capEsg = b => (b.cx || PUB[b.k].cx) * (b.m ? 3 : 1);
function esgQuote(cells) { const ok = []; let m = 0; for (const i of new Set(cells)) if (S.road[i] >= 3 && !S.esg[i] && !S.vias.some(v => v.k === 'esg' && v.c.includes(i))) { ok.push(i); m += ESGC + (S.ter[i] === T.RIO ? 6 : 0) + (S.road[i] - 3) * 1.5; } return { ok, m: Math.ceil(m * price()) }; }
function buildEsg(cells) { const f = falta('rede'); if (f) return `Bloqueado. Falta: ${f}.`; const q = esgQuote(cells); if (!q.ok.length) return cells.some(i => S.road[i] >= 3) ? 'Este trecho já tem rede de esgoto.' : 'A rede passa só por baixo de vias oficiais.'; const e = gasta(q, matVia('esg', q.ok)); if (e) return e; S.vias.push({ c: q.ok, k: 'esg', n: q.ok.length, t: 1 }); return ''; }
function redeEsg() {
  if (ESG && ESG.S === S && ESG.t === S.tick && ESG.q === S.q) return ESG; const comp = new Int32Array(N).fill(-1), dono = new Int32Array(N).fill(-1), cs = [], inst = new Map(), cano = i => S.esg[i] && S.road[i] >= 3, nova = o => { cs.push({ id: cs.length, n: 0, carga: 0, cap: 0, boca: -1, agua: -1, ds: [], ...o }); return cs[cs.length - 1]; };
  for (let i = 0; i < N; i++) if (cano(i) && comp[i] < 0) { const c = nova({}), q = [i]; comp[i] = c.id; let best = -1e9; for (let k = 0; k < q.length; k++) { const j = q[k]; let viz = 0, ag = -1, ad = 9; around(j, 1, z => { if (z !== j && cano(z)) { viz++; if (comp[z] < 0) { comp[z] = c.id; q.push(z); } } }); around(j, 2, z => { if (S.ter[z] < 2 && !S.road[z] && dist(z, j) < ad) { ad = dist(z, j); ag = z; } }); if (ag >= 0) { const v = -viz * 30 - ad * 4 + Math.min(60, dist(j, S.center)); if (v > best) { best = v; c.boca = j; c.agua = ag; } } } c.n = q.length; }
  const D = new Uint8Array(N).fill(99), q = []; for (let i = 0; i < N; i++) if (comp[i] >= 0) { D[i] = 1; dono[i] = comp[i]; q.push(i); }
  for (const b of DESTINO.flatMap(ativos)) { let c = null, m = 9; for (const z of celulas(b)) around(z, 4, j => { if (comp[j] >= 0 && dist(j, z) < m) { m = dist(j, z); c = cs[comp[j]]; } }); if (!c && b.k === 'fossa') { c = nova({ so: 1 }); if (D[b.i] > 0) { D[b.i] = 0; dono[b.i] = c.id; q.unshift(b.i); } } inst.set(b.id, c); if (c) { c.cap += capEsg(b); c.ds.push(b); } }
  for (let k = 0; k < q.length; k++) { const i = q[k]; if (D[i] >= 4) continue; around(i, 1, j => { if (D[j] === 99) { D[j] = D[i] + 1; dono[j] = dono[i]; q.push(j); } }); }
  for (const b of Object.values(S.B)) { if (b.ob || dono[b.i] < 0) continue; if (b.k === 'casa' && !b.ru) { cs[dono[b.i]].carga += b.p; (cs[dono[b.i]].hs ||= []).push(b); } else if (b.k === 'fabrica') cs[dono[b.i]].carga += 40; }
  let bruto = 0, tot = 0; const sem = new Set(); for (const c of cs) { c.bruto = c.agua >= 0 ? Math.max(0, c.carga - c.cap) : 0; c.f = c.agua >= 0 || c.carga <= c.cap ? 1 : c.cap / c.carga; if (!c.cap && c.agua < 0) c.f = 0; bruto += c.bruto; tot += c.carga; if (c.f < 1 && c.hs) { let q = 0; c.hs.sort((a, b) => D[a.i] - D[b.i] || a.id - b.id).forEach(h => { if (q >= c.cap || !c.f) sem.add(h.id); q += h.p; }); } delete c.hs; } // quem está mais perto do cano é atendido primeiro
  return ESG = { S, t: S.tick, q: S.q, comp, dono, cs, inst, sem, bruto: tot ? bruto / tot : 0 };
}
// ---------- Água encanada: canos sob as vias oficiais e uma fonte que os abastece ----------
const AGUC = 7, FONTES = ['captacao', 'reservat', 'eta'], capAgu = b => (b.ag || PUB[b.k].ag) * (b.m ? 3 : 1) * (b.k === 'captacao' ? 1 - .8 * sujoPerto(b.i) : 1) * (S.seca && b.k !== 'eta' ? .75 : 1);
function aguQuote(cells) { const ok = []; let m = 0; for (const i of new Set(cells)) if (S.road[i] >= 3 && !S.agu[i] && !S.vias.some(v => v.k === 'agu' && v.c.includes(i))) { ok.push(i); m += AGUC + (S.ter[i] === T.RIO ? 6 : 0) + (S.road[i] - 3) * 1.5; } return { ok, m: Math.ceil(m * price()) }; }
function buildAgu(cells) { const f = falta('encan'); if (f) return `Bloqueado. Falta: ${f}.`; const q = aguQuote(cells); if (!q.ok.length) return cells.some(i => S.road[i] >= 3) ? 'Este trecho já tem rede de água.' : 'A rede passa só por baixo de vias oficiais.'; const e = gasta(q, matVia('agu', q.ok)); if (e) return e; S.vias.push({ c: q.ok, k: 'agu', n: q.ok.length, t: 1 }); return ''; }
function redeAgua() {
  if (AGU && AGU.S === S && AGU.t === S.tick && AGU.q === S.q) return AGU; const comp = new Int32Array(N).fill(-1), dono = new Int32Array(N).fill(-1), cs = [], inst = new Map(), sem = new Set(), cano = i => S.agu[i] && S.road[i] >= 3, D = new Uint8Array(N).fill(99), q = [];
  for (let i = 0; i < N; i++) if (cano(i) && comp[i] < 0) { const c = { id: cs.length, n: 0, carga: 0, cap: 0, ds: [], hs: [] }, l = [i]; cs.push(c); comp[i] = c.id; for (let k = 0; k < l.length; k++) around(l[k], 1, z => { if (cano(z) && comp[z] < 0) { comp[z] = c.id; l.push(z); } }); c.n = l.length; for (const j of l) { D[j] = 1; dono[j] = c.id; q.push(j); } }
  for (const b of FONTES.flatMap(ativos)) { let c = null, m = 9; for (const z of celulas(b)) around(z, 4, j => { if (comp[j] >= 0 && dist(j, z) < m) { m = dist(j, z); c = cs[comp[j]]; } }); inst.set(b.id, c); if (c) { c.cap += capAgu(b); c.ds.push(b); } }
  for (let k = 0; k < q.length; k++) { const i = q[k]; if (D[i] >= 4) continue; around(i, 1, j => { if (D[j] === 99) { D[j] = D[i] + 1; dono[j] = dono[i]; q.push(j); } }); }
  for (const b of Object.values(S.B)) { if (b.ob || dono[b.i] < 0) continue; const c = cs[dono[b.i]]; if (b.k === 'casa' && !b.ru) { c.carga += b.p; c.hs.push(b); } else if (b.k === 'fabrica') c.carga += 30; }
  for (const c of cs) { c.f = c.cap <= 0 ? 0 : Math.min(1, c.cap / Math.max(1, c.carga)); if (c.f < 1) { let g = 0; c.hs.sort((a, b) => D[a.i] - D[b.i] || a.id - b.id).forEach(h => { if (g >= c.cap) sem.add(h.id); g += h.p; }); } delete c.hs; }
  return AGU = { S, t: S.tick, q: S.q, comp, dono, cs, inst, sem };
}
const covAgu = () => { const R = redeAgua(); return h => R.dono[h.i] >= 0 && !R.sem.has(h.id); };
const pesoPoco = () => Math.max(.4, Math.min(1, 1 - (year() - 1920) / 50)); // buscar água no chafariz satisfaz cada vez menos depois de 1920
// Vias novas já nascem com o que a época oferece. Fazer tudo de uma vez sai 20% mais barato que abrir a rua de novo
const equipo = () => ({ l: luzNivel(), e: falta('rede') ? 0 : 1, a: falta('encan') ? 0 : 1 });
function extraVia(i, E) { const u = S.ter[i] === T.RIO ? 6 : 0; let k = 0; if (E.l > (S.luz[i] || 0)) k += LUZT[E.l].c - (S.luz[i] ? LUZT[S.luz[i]].c * .5 : 0); if (E.e && !S.esg[i]) k += ESGC + u; if (E.a && !S.agu[i]) k += AGUC + u; return k * .8; }
const nomeEq = E => [E.l ? 'luz' : '', E.a ? 'água' : '', E.e ? 'esgoto' : ''].filter(Boolean).join(', ').replace(/, ([^,]*)$/, ' e $1');
function equipa(i, E) { let novo = 0; if (E.l > (S.luz[i] || 0)) S.luz[i] = E.l; if (E.e) S.esg[i] = 1; if (E.a) S.agu[i] = 1; for (const [v, k] of [[E.l, 'lampiao'], [E.e, 'rede'], [E.a, 'encan']]) if (v && !S.feito[k]) { S.feito[k] = year(); novo = 1; } ESG = AGU = null; if (novo) desbloqueios(); }
const covEsg = () => { const R = redeEsg(), y = year(); return h => (h.u && y < 1900 && (h.l || 1) < 4) || (R.dono[h.i] >= 0 && !R.sem.has(h.id)); };
// Água suja: cada saída de esgoto tem uma mancha que cresce com o tempo, viaja mais longe no rio e some devagar quando o despejo para
let SUJ = null; const rigor = () => { const y = year(); return y < 1860 ? .35 : y < 1900 ? .5 : y < 1950 ? 1 : 1.6; }; // quanto a cidade se incomoda, conforme a época
function sujeira() {
  if (!S.bocas || !S.bocas.length) return null; if (SUJ && SUJ.S === S && SUJ.t === S.tick && SUJ.n === S.bocas.length) return SUJ.m; const m = new Float32Array(N);
  for (const o of S.bocas) { const R = Math.round((S.ter[o.i] === T.RIO ? 24 : 13) * (.45 + .55 * o.v)), n = new Map([[o.i, 0]]), q = [o.i]; for (let k = 0; k < q.length; k++) { const i = q[k], d = n.get(i); m[i] = Math.max(m[i], o.v * (1 - d / (R + 1))); if (d >= R) continue; around(i, 1, j => { if (S.ter[j] < 2 && !n.has(j)) { n.set(j, d + 1); q.push(j); } }); } }
  SUJ = { S, t: S.tick, n: S.bocas.length, m }; return m;
}
const sujoEm = i => { const m = sujeira(); return m ? m[i] : 0; }, sujoPerto = i => { const m = sujeira(); if (!m) return 0; let v = 0; around(i, 4, j => { if (m[j] > v) v = m[j]; }); return v; };
function poluicao() {
  if (!S.bocas) S.bocas = []; const f = new Map(); for (const c of redeEsg().cs) if (c.bruto > 1) f.set(c.agua, (f.get(c.agua) || 0) + c.bruto);
  for (const [i, x] of f) if (!S.bocas.some(o => o.i === i)) { S.bocas.push({ i, v: 0 }); log(`O esgoto de ${Math.round(x)} pessoas começa a cair ${S.ter[i] === T.MAR ? 'no mar' : 'no rio'}, sem tratamento.`, 'mau', i); }
  for (const o of S.bocas) { const x = f.get(o.i) || 0, alvo = Math.min(1, x / (S.ter[o.i] === T.RIO ? 540 : 700)); o.x = Math.round(x); o.v = Math.round((o.v + (alvo - o.v) * (alvo > o.v ? .09 : .05)) * 1000) / 1000; } S.bocas = S.bocas.filter(o => o.x > 0 || o.v > .02); SUJ = null;
}
// A rua inteira de um ponto: segue para os dois lados até o próximo cruzamento
function ruaDe(i) { const o = [i]; if (S.road[i] < 3) return o; const v = new Set(o), l0 = ligados(i, 3); if (l0.length > 2) return o; for (const a of l0) { let at = a, n = 0; while (at !== undefined && !v.has(at) && n++ < 60) { v.add(at); o.push(at); const l = ligados(at, 3); if (l.length > 2) break; at = l.find(j => !v.has(j)); } } return o; }
const RLARGO = 5, covVerde = () => { const m = mascara([...VERDE.flatMap(ativos).map(b => [b.i, alc(b)]), ...(S.pz ? [[S.center, RLARGO * [.8, 1, 1.18][S.gas.serv]]] : [])]); return h => m[h.i] === 1; }; // o largo do marco zero também é praça
function needs() {
  ESG = AGU = null; cercado();
  const hs = list('casa'); let pop = 0; const c = {}; hs.forEach(h => { pop += h.p; }); for (const b of ativos('conjunto')) pop += b.p || 0; S.pop = pop; transito(); energia();
  const hu = hs.filter(h => !h.ru), pu = hu.reduce((s, h) => s + h.p, 0), share = f => pu ? hu.reduce((s, h) => s + (f(h) ? h.p : 0), 0) / pu : 1, cov = (...ks) => { const m = mascara(ks.flatMap(ativos).map(b => [b.i, alc(b)])); return h => m[h.i] === 1; };
  const ch = cov(...AGUA), en = covAgu(), pz = pesoPoco(), poco = h => h.u || ch(h) || (S.era === 1 && S.fresh[h.i] <= 4), bebe = h => en(h) || (pz > .7 && poco(h)); S.enc = share(en); c.agua = pu ? hu.reduce((s, h) => s + h.p * (en(h) ? 1 : poco(h) ? pz : 0), 0) / pu : 1; // no séc. XIX o rio já não serve
  c.alimento = Math.min(1, S.ali + (dec('viveres') ? .35 : 0));
  if (pop > 80 || S.era > 1) c.fe = share(cov(...FE));
  if (pop > 180 || S.era > 1) { const g = cov(...SEG), m = some(MURO.ate) > 0; c.seguranca = share(h => g(h) || (m && dentro(h.i))) * (year() >= 1855 && pop > 2500 && !ativos('prisao').length ? .8 : 1); }
  if (c.seguranca !== undefined && dec('toque')) c.seguranca = Math.min(1, c.seguranca + .25);
  if (pop > 110 || S.era > 1) c.sepult = enterro(); if (year() >= LIMPEZA) c.lixo = Math.min(1, .1 * plt('zelo') + limpeza() + .35 * share(cov('coleta')));
  if ((pop > 140 || S.era > 1) && year() >= 1700) c.fogo = share(cov('bombeiros'));
  if ((pop > 120 || S.era > 1) && year() >= 1549) c.saude = Math.min(1, share(cov(...SAU)) + (S.ald.some(a => a.com) ? .1 : 0) + .06 * plt('agentes'));
  if (S.era > 1) { c.saneamento = share(covEsg()) * (1 - redeEsg().bruto * (year() < 1900 ? 0 : year() < 1950 ? .2 : .45)); c.luz = share(covLuz()); const ja = covVerde(); c.verde = share(h => { if (ja(h)) return true; let m = 0; around(h.i, 3, j => { m += S.mata[j]; }); return m >= 6; });
    if (minas(6).some(b => b.f)) c.luz = Math.min(1, c.luz + .15);
    const sujo = [...minas(5), ...minas(6), ...list('fabrica')]; { const m = mascara(sujo.map(b => [b.i, 3.49])); c.saude *= 1 - .5 * (1 - .35 * plt('limpa')) * share(h => !h.u && m[h.i]); }
    let a = 0, g = 0; for (let i = 0; i < N; i++) if (S.tr[i] > 60) { a += S.tr[i]; g += S.tr[i] * (S.road[i] === 5 ? 1.25 : S.road[i] === 4 ? 1 : S.road[i] === 3 ? .45 : 0) * (S.gas.cons ? 1 : .75); } c.circulacao = a ? Math.min(1, g / a + .12 * ativos('bondes').length + .05 * plt('zelo')) : 1; c.circulacao *= 1 - .6 * S.jam; if (S.ener < 1) c.luz *= .35 + .65 * S.ener; }
  if (tem('forum') && c.seguranca !== undefined) c.seguranca = Math.min(1, c.seguranca + .08); if (tem('horto') && c.saude !== undefined) c.saude = Math.min(1, c.saude + .06); if (c.saude !== undefined) c.saude *= 1 - peso60(); if (c.lixo !== undefined) c.lixo = Math.min(1, c.lixo + .08 * ativos('recicla').length);
  if (year() >= ENSINO && pop > 400) c.educacao = ensino(); /* b.hs */ if (year() >= CULTURA && pop > 1500) c.cultura = share(cov(...CULT));
  SERV = { agua: bebe }; if (c.fe !== undefined) SERV.fe = cov(...FE); if (c.seguranca !== undefined) { const g = cov(...SEG), m = some(MURO.ate) > 0; SERV.seguranca = h => g(h) || (m && dentro(h.i)); }
  if (c.fogo !== undefined) SERV.fogo = cov('bombeiros'); if (c.saude !== undefined) SERV.saude = cov(...SAU); if (S.era > 1) { SERV.saneamento = covEsg(); SERV.luz = covLuz(); }
  COBRE = { ...SERV }; if (c.verde !== undefined) { const ja = covVerde(); COBRE.verde = h => { if (ja(h)) return true; let m = 0; around(h.i, 3, j => { m += S.mata[j]; }); return m >= 6; }; } if (c.educacao !== undefined) COBRE.educacao = temVaga; /* b.hs */ if (c.cultura !== undefined) COBRE.cultura = cov(...CULT);
  let zp = 0, zs = 0; hs.forEach(h => { if (h.f && !h.ru) { h.sv = atende(h); zp += h.p; zs += h.p * h.sv; } }); S.zsv = zp ? zs / zp : 1;
  { const cm = celZ(Z.CEMITERIO), lx = celZ(Z.LIXO), rl = year() >= ATERRO ? 2.2 : 4.5; if (c.saude !== undefined && cm.length + lx.length) { const m = mascara([...cm.map(i => [i, 1.89]), ...lx.map(i => [i, rl - .01])]); c.saude *= 1 - .5 * share(h => m[h.i]); } }
  S.need = c; { let sm = 0, ps = 0; for (const k in c) { const w = k === 'educacao' || k === 'cultura' ? .5 : 1; sm += c[k] * w; ps += w; } S.sat = sm / ps; } { const p = sujeira() ? share(h => sujoPerto(h.i) > .25) : 0; S.suja = p; const mx = (S.bocas || []).reduce((s, o) => Math.max(s, o.v), 0) * redeEsg().bruto; if (p || mx) { S.sat = Math.max(0, S.sat - rigor() * (.16 * p + .06 * mx)); // quem mora na margem sente mais; a cidade toda, um pouco
    if (c.saude !== undefined) c.saude *= 1 - .4 * Math.min(1, rigor()) * p; } }
  const inf = hs.filter(h => !h.f).reduce((s, h) => s + h.p, 0); S.infShare = pop ? inf / pop : 0; anotaPedidos();
}
// ---------- O que o povo pede, em palavras ----------
const PEDE = {
  agua: ['sem água perto de casa', AGUA], alimento: ['sem comida que chegue'], fe: ['longe de uma capela ou igreja', FE], seguranca: ['sem vigia nem polícia por perto', SEG], saude: ['longe de quem cuide de doente', SAU], sepult: ['sem lugar para enterrar seus mortos'],
  fogo: ['sem socorro contra incêndio', ['bombeiros']], lixo: ['com lixo acumulado na porta', ['coleta']], saneamento: ['sem esgoto levado a um destino', ['fossa', 'sumidouro', 'esgoto']], luz: ['em ruas escuras à noite', ['usina']], verde: ['sem praça ou parque por perto', VERDE], circulacao: ['presos no trânsito ou em ruas ruins'], educacao: ['com filhos sem vaga na escola', EDU], cultura: ['sem teatro, biblioteca ou diversão por perto', CULT]
};
let COBRE = {}; // por exigência: função que diz se uma casa está atendida (usada no mapa)
// O melhor remédio disponível: {k} constrói, {z} zoneia, {via} melhora ruas, {f} diz o que ainda falta liberar
function remedio(q) {
  if (q === 'alimento') return { z: Z.LAVOURA }; if (q === 'sepult') return { z: Z.CEMITERIO }; if (q === 'circulacao' && S.jam > .22) { const k = ['terminal', 'vlt', 'metro', 'bici', 'viaduto'].find(k => !falta(k) && !cheio(k)); if (k) return { k }; } if (q === 'luz' && S.ener < .9 && !falta('subest')) { const k = ['subest', 'eolico', 'solar', 'usina'].find(k => !falta(k) && !cheio(k)); if (k) return { k }; } if (q === 'circulacao') return { via: year() >= ASFALTO ? 'asf' : 'calc' }; if (q === 'lixo' && !celZ(Z.LIXO).length) return { z: Z.LIXO }; if (q === 'luz' && !falta('lampiao')) return { via: 'luz' };
  if (q === 'agua' && !falta('encan')) { const R = redeAgua(), g = list('casa').filter(h => !h.ru), fora = g.reduce((s, h) => s + (R.dono[h.i] < 0 ? h.p : 0), 0), seca = R.cs.reduce((s, c) => s + c.carga * (1 - c.f), 0); if (seca > fora || R.cs.some(c => c.n > 8 && !c.cap)) return { k: !falta('eta') && seca > 7000 ? 'eta' : !falta('reservat') ? 'reservat' : 'captacao' }; if (pesoPoco() < 1 || R.cs.some(c => c.f > 0)) return { via: 'agu' }; }
  if (q === 'saneamento') { if (falta('rede')) return falta('fossa') ? { k: 'rede', f: falta('rede') } : { k: 'fossa' }; const R = redeEsg(), g = list('casa').filter(h => !h.ru), fora = g.reduce((s, h) => s + (R.dono[h.i] < 0 ? h.p : 0), 0), cheia = R.cs.reduce((s, c) => s + (c.so ? 0 : c.carga * (1 - c.f) + c.bruto), 0); if (cheia > fora) return { k: !falta('esgoto') ? 'esgoto' : !falta('sumidouro') ? 'sumidouro' : 'fossa' }; return { via: 'esg' }; }
  const ks = PEDE[q][1] || []; if (q === 'seguranca' && year() >= 1855 && S.pop > 2500 && !todos('prisao').length && !falta('prisao') && !list('casa').some(h => !h.ru && !COBRE.seguranca(h))) return { k: 'prisao' };
  const novos = ks.filter(k => !velho(k) && !cheio(k)), ok = novos.filter(k => !falta(k)), cabe = ok.filter(k => cost(k) <= S.money), nota = k => cost(k) / rad(k) ** 2;
  if (ok.length) return { k: (cabe.length ? cabe : ok).sort((a, b) => nota(a) - nota(b))[0] };
  if (q === 'luz') novos.unshift('lampiao'); const longe = k => (/o ano de|a era/.test(falta(k)) ? 10 : 0) + falta(k).split(', ').length, k = novos.sort((a, b) => longe(a) - longe(b) || cost(a) - cost(b))[0]; return k ? { k, f: falta(k) } : {};
}
// Pedido de serviço se dá por atendido quando a construção fica pronta, mesmo que o raio não alcance todos. Quem ficou de fora segue insatisfeito e pesa no apoio (S.sat). O pedido só volta se a cidade dobrar de tamanho ou se o prédio sumir
const PORRAIO = ['agua', 'fe', 'seguranca', 'saude', 'fogo', 'lixo', 'verde', 'cultura', 'saneamento'];
function anotaPedidos() { S.atd = S.atd || {}; for (const q of PORRAIO) { const n = PEDE[q][1].flatMap(ativos).length, r = S.atd[q]; if (!n) { if (r) delete S.atd[q]; } else if (!r || n > r.n) S.atd[q] = { n, p: Math.round(S.pop) }; else r.n = n; } }
const atendido = (q, r) => { const a = S.atd && S.atd[q]; return !!(a && r.k && PEDE[q][1].includes(r.k) && (q !== 'saneamento' || r.k === 'fossa') && (q !== 'agua' || AGUA.includes(r.k)) && S.pop < a.p * 2 + 60); };
function parciais() { const l = []; for (const q of PORRAIO) { const v = S.need[q]; if (v !== undefined && v < .97 && COBRE[q] && S.atd && S.atd[q]) l.push({ q, v }); } return l.sort((a, b) => a.v - b.v); } // já tem a construção, mas não alcança todos
function pedidos() {
  const g = list('casa').filter(h => !h.ru).reduce((s, h) => s + h.p, 0), L = [];
  for (const [q, v] of Object.entries(S.need)) { if (v >= .8 || !PEDE[q]) continue; const r = remedio(q); if (atendido(q, r)) continue; const ks = PEDE[q][1] || [], ob = ks.flatMap(todos).filter(b => b.ob).length;
    L.push({ q, v, n: Math.round((q === 'alimento' ? S.pop : g) * (1 - v)), t: PEDE[q][0], ob, peso: (1 - v) * (q === 'alimento' ? 2 : q === 'agua' ? 1.25 : q === 'educacao' || q === 'cultura' ? .5 : 1), ...r }); }
  { const m = (S.falta || []).find(k => k[0] === 'mad'); if (m && m[1] > .15) { const k = falta('madeireira') ? 0 : 'madeireira', ob = todos('madeireira').filter(b => b.ob).length; L.push({ q: 'madeira', v: 1 - m[1], n: 0, fr: 'As obras andam devagar por falta de madeira.', ob, peso: m[1] * 1.1, k }); } }
  if (S.need.seguranca === undefined && S.fund && !dentro(S.center) && !SEG.some(k => todos(k).length)) L.push({ q: 'seguranca', v: .3, n: 0, fr: 'O povoado não tem cerca nem vigia contra feras e ataques.', ob: 0, peso: .8, k: 'torre' });
  if (S.pop > 300) { const l = Object.keys(COM).filter(k => trava(k) > .25 && ((S.com[k] || {}).p || 0) > 4), nm = l.map(k => COM[k].n.toLowerCase()).slice(0, 3).join(', ').replace(/, ([^,]*)$/, ' e $1'); if (l.length) { // pouco espaço pede depósito; espaço de sobra e ainda cheio quer dizer que falta para onde mandar
    const so = l.every(k => k === 'ali'), m = Math.max(...l.map(trava)), curto = todos('armazem').length < 1 + S.pop / 1500 && l.some(k => armazem(k) < (k === 'ali' ? 1.2 : 2.6) * S.com[k].p), saida = [temMar() ? 'porto' : 'fluvial', 'fluvial', 'estacao'].find(k => !falta(k) && !todos(k).length), cabeD = todos('armazem').length < 1 + S.pop / 1500 && saidas().length && docas() < .6 && (S.uso || 0) > .9 && !falta('armazem'), ks = curto ? (so ? ['celeiro', 'silo', 'armazem'] : ['armazem']).filter(k => !falta(k) && !cheio(k)) : saida ? [saida] : cabeD ? ['armazem'] : [], ob = ks.flatMap(todos).filter(b => b.ob).length;
    L.push({ q: 'estoque', v: 1 - m, n: 0, fr: curto ? `Não cabe mais ${nm} nos depósitos, e quem produz para.` : `Sobra ${nm}: a cidade produz mais do que usa${portos() || S.rail.length ? ' e do que os navios e trens levam' : ' e não tem como vender para fora'}. ${saida ? '' : cabeD ? 'Um armazém a até 14 quadras do porto ou da estação faz a carga sair mais cheia.' : 'Mais depósitos não resolvem.'}`, ob, peso: (so ? .35 : .85) * m * (curto || saida ? 1 : cabeD ? .8 : .3), k: ks[0] }); } }
  const inf = S.pop * S.infShare; if (S.infShare > .3 && inf > 25) L.push({ q: 'lote', v: 1 - S.infShare, n: Math.round(inf), t: 'morando sem licença, à espera de lote ou reconhecimento', peso: S.infShare * .9, z: Z.MORADIA });
  { const l = velhos(), g = l.filter(b => desgaste(b) > 1).length; if (l.length) L.push({ q: 'cuidado', v: g ? .3 : .6, n: 0, fr: `${l.length} ${l.length > 1 ? 'prédios passaram' : 'prédio passou'} de 50 anos sem manutenção.${g ? ` ${g} ${g > 1 ? 'podem' : 'pode'} desabar.` : ''}`, peso: g ? .8 : .45, cu: 1 }); } // b.hs
  if (S.tax.casa === 2) L.push({ q: 'imposto', v: .4, n: 0, fr: 'O imposto de moradia está no nível alto.', peso: .55, orc: 1 });
  return L.filter(p => p.n > 0 || p.fr).sort((a, b) => b.peso - a.peso);
}
function economy() {
  const a = { Moradia: 0, 'Taxa de serviços': 0, 'Comércio e ofícios': 0, Extração: 0, 'Lavoura, feira e porto': 0, Exportação: S.te || 0, 'Repasse da Coroa': S.era > 1 ? 0 : 3 }, o = { 'Serviços públicos': 0, Funcionários: 0, 'Conservação das vias': 0, Leis: 0, Importação: S.ti || 0, 'Juros da dívida': S.div * .012 };
  const tc = TAX.casa.m[S.tax.casa] * (S.leis.aforamento ? .7 : 1) * (dec('perdao') ? 0 : 1) * (greve('donos') ? .75 : 1) * (tem('tesouro') ? 1.08 : 1), tv = TAX.com.m[S.tax.com] * (greve('comercio') ? .67 : 1) * (1 - .04 * ativos('shopping').length) * (S.net || 1) * (S.soc ? 1.05 - .28 * S.soc.cri - .15 * S.soc.con : 1) * (1 - .25 * (S.jam || 0)) * (dec('toque') ? .7 : 1) * (tem('tesouro') ? 1.08 : 1) * (tem('correio') ? 1.05 : 1) * (tem('telefone') ? 1.06 : 1), tm = TAX.min.m[S.tax.min], gs = GAS.serv.m[S.gas.serv], up = 1 + (price() - 1) * .35, trem = S.rail.length ? 1.25 : 1, nServ = Object.keys(SERV).length;
  for (const b of Object.values(S.B)) {
    if (b.ob) continue; if (PUB[b.k]) o['Serviços públicos'] += upB(b) * up * gs * (b.h ? .35 : 1);
    else if (b.f) { if (b.k === 'casa') { a.Moradia += tc * (.2 + .2 * b.p / 6) * (b.ru ? .4 : [.7, 1.2, 2.6][rendaDe(b)] * (b.rd === undefined ? .83 : 1)); if (!b.ru) a['Taxa de serviços'] += .022 * nServ * (b.sv || 0) * (.4 + b.p / 6); } if (b.k === 'venda') a['Comércio e ofícios'] += tv * 1.6 * (1 + .07 * plt('feiras') - .04 * plt('precos')) * (1 + .4 * ((b.l || 1) - 1)) * peso(b); if (b.k === 'oficina') a['Comércio e ofícios'] += tv * 1.5 * peso(b); if (b.k === 'fabrica') a['Comércio e ofícios'] += tv * (greve('operarios') ? 0 : 1) * (b.s === 2 ? 13 : 7) * peso(b) * (tem('universidade') ? 1.1 : 1) * (S.leis.fomento ? .5 : 1) * (1 - .06 * plt('limpa')); if (b.k === 'ind') a.Extração += tm * REC[b.q].tax * trem * peso(b); if (b.k === 'roca') a['Lavoura, feira e porto'] += .4; }
    if (b.k === 'porto') a['Lavoura, feira e porto'] += (3 + S.pop * .003) * [1, 1.6, 2.5, 3.6][b.m || 0] * (1 - .2 * plt('bagagem')); if (b.k === 'aeroporto') a['Lavoura, feira e porto'] += (4 + S.pop * .001) * [1, 2.2, 4][b.m || 0]; if (b.k === 'fluvial') a['Lavoura, feira e porto'] += (1.6 + S.pop * .0018) * [1, 1.5, 2.2][b.m || 0]; if (b.k === 'alfandega' && !b.h) a['Lavoura, feira e porto'] += 2 + S.pop * .002; if (b.k === 'estacao') a['Lavoura, feira e porto'] += 8 + S.pop * .008; if (b.k === 'feira') a['Lavoura, feira e porto'] += b.m ? 8 : 2; if (RENDE[b.k] && !b.h) a['Comércio e ofícios'] += tv * RENDE[b.k] * (.6 + .4 * S.ener) * (b.k === 'polotec' && !tem('universidade') ? .5 : 1); if (b.k === 'conjunto') a.Moradia += tc * .1 * (b.p || 0) / 6;
  }
  if (year() >= 1967) a['Repasse da União'] = S.pop * .034 * (1 - .5 * S.infShare); // parte dos impostos do país volta à cidade, conforme a gente registrada
  if (tem('fundicao')) a.Extração += minas(1).filter(b => b.f).length * REC[1].tax * .4 * tm; if (S.cafe) a['Comércio e ofícios'] *= S.cafe;
  let v = 0; for (let i = 0; i < N; i++) { const r = S.road[i]; if (r > 2) v += r === 5 ? .13 : r === 4 ? .09 : .05; }
  o['Conservação das vias'] = v * GAS.cons.m[S.gas.cons]; o.Funcionários = (S.pop < 9000 ? S.pop : 9000 + (S.pop - 9000) * .62) * ((1 - S.infShare) * .043 + S.infShare * .004) * GAS.func.m[S.gas.func] * (tem('centro') ? .85 : 1) * (1 - .05 * plt('digital'));
  { let q = 0; for (const i of acesos()) q += LUZT[S.luz[i]].up; for (let i = 0; i < N; i++) if (S.esg[i]) q += .025; for (let i = 0; i < N; i++) { if (S.agu[i]) q += .025; if (S.dq[i]) q += S.dq[i] * .025; } o['Serviços públicos'] += q * up * gs; }
  if (extras()) { o['Soldos da tropa'] = soldoDe(extras()); } a['Comércio e ofícios'] *= rendeS('com'); a['Extração'] *= rendeS('mina'); /* b.hs: trabalho.js */
  if (S.ocup) o['Tributo aos ocupantes'] = Math.max(0, Object.values(a).reduce((x, y) => x + y, 0)) * .28;
  for (const k in S.leis) o.Leis += LEIS[k].up * (.5 + price() * .5);
  o.Políticas = Object.keys(S.plt || {}).reduce((a, k) => a + pltCusto(k, plt(k)), 0);
  const sum = q => Object.values(q).reduce((x, y) => x + y, 0), ren = sum(a) - a.Exportação;
  if (W > 64) { o[year() < 1822 ? 'Tributo à Coroa' : year() < 1889 ? 'Tributo à Província' : 'Tributo à União'] = Math.max(0, ren - a['Repasse da Coroa'] - (a['Repasse da União'] || 0)) * dif().trib * (fx('alivio') ? .5 : 1) * (tem('donatario') ? .8 : 1) * Math.max(0, Math.min(1, (S.pop - 150) / 900)); o['Cofre parado'] = Math.min(ren * .9, Math.max(0, S.money - 6 * ren - 400) * dif().cof); } // dinheiro que ninguém investe perde valor e atrai desvio
  S.io = { in: a, out: o, net: sum(a) - sum(o) };
  if (!S.gas.cons && S.tick % 6 === 0) { const c = []; for (let i = 0; i < N; i++) if (S.road[i] >= 4) c.push(i); if (c.length) S.road[c[ri(c.length)]]--; }
}
const credito = () => Math.round((400 * price() + S.pop * .15) / 50) * 50;
function emprestar() { const v = credito(); if (S.div + v > v * 3.01) return 'Os credores não emprestam mais. Pague parte da dívida.'; S.div += v; S.money += v; log(`O governo toma ${v} contos emprestados.`); return ''; }
function quitar() { const v = Math.min(S.div, Math.max(0, S.money)); if (v < 1) return 'Não há contos para pagar a dívida.'; S.div -= v; S.money -= v; if (S.div < 1) S.div = 0; return ''; }

// ---------- Leis ----------
const leiQuote = () => ({ m: Math.round(30 * price()) }), leiPrazo = () => tem('palacio') ? 3 : list('camara').length ? 4 : 8;
function lei(k) {
  const L = LEIS[k]; if (L.era > S.era || year() < (L.de || 0)) return 'Ainda não é assunto nesta época.'; if (greve('liberais')) return 'Os liberais obstruem as votações. Lide com o protesto primeiro.'; if (S.tick - S.leiT < leiPrazo()) return `Outra lei só pode ser votada em ${Math.ceil((leiPrazo() - S.tick + S.leiT) / 4 * 12)} meses.`;
  const e = pay(leiQuote()); if (e) return e; S.leiT = S.tick; if (S.leis[k]) { delete S.leis[k]; log(`Revogada: ${L.n}.`); } else { S.leis[k] = S.tick || 1; log(`Entra em vigor: ${L.n}.`, 'marco'); } return '';
}
// ---------- Eficiência: quanto cada negócio rende conforme a vizinhança ----------
let VZ = null; // somas por área de moradores, balcões e vagas, refeitas a cada trimestre
const balcao = b => 40 * (1 + .6 * ((b.l || 1) - 1)), empregos = b => b.k === 'fabrica' ? (b.s === 2 ? 110 : 55) : b.k === 'ind' ? 8 : b.k === 'oficina' ? 3 : 0;
function vizinhos() {
  if (VZ && VZ.t === S.tick && VZ.S === S && VZ.n === S.next) return VZ; const w = W + 1, f = v => { const o = new Float64Array(w * (H + 1)); for (const b of Object.values(S.B)) { const x = v(b); if (x) o[(Y(b.i) + 1) * w + X(b.i) + 1] += x; } for (let y = 1; y <= H; y++) { let l = 0; for (let x = 1; x <= W; x++) { l += o[y * w + x]; o[y * w + x] = l + o[(y - 1) * w + x]; } } return o; };
  return VZ = { t: S.tick, S, n: S.next, gente: f(b => b.k === 'casa' && !b.ob ? b.p : 0), loja: f(b => b.k === 'venda' && !b.ob ? balcao(b) : 0), arte: f(b => b.k === 'oficina' && !b.ob ? 60 : 0), vaga: f(b => b.ob ? 0 : empregos(b)) };
}
const somaV = (m, i, r) => { const w = W + 1, x0 = Math.max(0, X(i) - r), y0 = Math.max(0, Y(i) - r), x1 = Math.min(W, X(i) + r + 1), y1 = Math.min(H, Y(i) + r + 1); return m[y1 * w + x1] - m[y0 * w + x1] - m[y1 * w + x0] + m[y0 * w + x0]; };
const faltaC = k => { const f = (S.falta || []).find(q => q[0] === k); return f ? f[1] : 0; };
const MATERIA = { Ferreiro: 'fer', Carpintaria: 'mad', Tanoaria: 'mad', Marcenaria: 'mad', Oleiro: 'arg' };
// Devolve a eficiência (0 a 1) e os motivos: [nome, valor, o que falta, atalho]
function eficiencia(b) {
  const V = vizinhos(), f = [], por = (n, v, t, pd) => f.push([n, Math.max(0, Math.min(1, v)), t, pd]), rua = nearRoad(b.i, 3, 2);
  if (b.k === 'venda' || b.k === 'oficina') { const v = b.k === 'venda', r = v ? 6 : 9, g = somaV(V.gente, b.i, r), c = Math.max(1, somaV(v ? V.loja : V.arte, b.i, r)); por('Clientes', g / c, v ? 'mais moradores por perto, ou menos lojas disputando os mesmos' : 'mais moradores por perto para encomendar', 'z:1'); por('Acesso', rua <= 1 ? 1 : rua <= 2 ? .85 : .65, 'uma via oficial na porta', 'v:terra'); if (v) por('Mercadoria', 1 - .5 * faltaC('tec') - .5 * (1 - S.ali), S.ali < 1 ? 'mais comida para vender' : 'mais tecidos para vender', 'com'); else { const m = MATERIA[tipo(b)]; if (m) por('Matéria-prima', 1 - .7 * faltaC(m), `mais ${COM[m].n.toLowerCase()}`, 'com'); } }
  else if (b.k === 'fabrica' || b.k === 'ind') { const r = b.k === 'ind' ? 9 : 13; por('Trabalhadores', somaV(V.gente, b.i, r) * .6 / Math.max(1, somaV(V.vaga, b.i, r)), 'mais moradores por perto para trabalhar', 'z:1'); por('Acesso', rua <= 2 ? 1 : .75, 'uma via oficial até aqui', 'v:terra');
    if (b.k === 'fabrica') { por('Escoamento', S.rail.length ? 1 : portos() ? .85 : .5, S.rail.length || portos() ? 'uma estação de trem' : 'um porto ou uma estação de trem', portos() ? 'k:estacao:' : 'k:' + (temMar() ? 'porto' : 'fluvial') + ':'); if (b.s === 2) por('Matéria-prima', Math.min(1 - faltaC('fer'), 1 - faltaC('car')), 'mais ferro e carvão', 'com'); if (greve('operarios')) por('Trabalho', 0, 'o fim da greve dos operários', 'opo'); } }
  if (W > 64 && b.k !== 'venda') { const k = b.k === 'ind' ? POR_IND[b.q][0] : b.k === 'fabrica' && b.s === 2 ? 'aco' : 'tec', q = trava(k); if (q > .12) por('Espaço no estoque', 1 - (b.k === 'oficina' ? .25 : .5) * q, `lugar para guardar ${COM[k].n.toLowerCase()}, ou mais saída por porto e trem`, 'k:armazem:'); if (b.k !== 'oficina') { const e = escoa(b.i, 'mat'); if (e < 1) por('Transporte', e, `um armazém a até ${Math.round(alcCarga())} quadras: as ${VEIC()} não vencem a distância`.replace('as caminhões', 'os caminhões'), 'k:armazem:'); } }
  { const x = sujoPerto(b.i); if (x > .25 && b.k !== 'ind') por('Água por perto', 1 - .35 * Math.min(1.3, rigor()) * x, 'água limpa ao lado: o esgoto afasta gente', 'v:esg'); }
  let v = 1; for (const q of f) v *= q[0] === 'Clientes' || q[0] === 'Trabalhadores' ? q[1] ** .7 : q[1]; return { v, f };
}
const reforco = b => 1 + (b.k === 'fabrica' || b.k === 'oficina' ? .1 * plt('maquinas') + (b.k === 'fabrica' ? .06 * plt('tecnico') : 0) + .25 * (S.zone[b.i] === Z.OFICIO ? S.den[b.i] : 0) : b.k === 'ind' ? .12 * plt('mineracao') : 0);
const peso = b => W <= 64 ? 1 : (.5 + .65 * eficiencia(b).v) * reforco(b); // o que a eficiência faz com a renda e a produção
// Satisfação de uma casa: os mesmos itens que a cidade avalia, vistos daquela porta
function humorCasa(h) {
  const tem = [], pede = []; let s = 0, p = 0; for (const k of h.ru ? ['alimento', 'agua', 'seguranca'].filter(k => S.need[k] !== undefined) : Object.keys(S.need)) { const w = k === 'educacao' || k === 'cultura' ? .5 : k === 'alimento' ? 1.5 : 1, v = h.ru && k === 'agua' ? 1 : COBRE[k] && !(h.ru && k === 'seguranca') ? +COBRE[k](h) : h.ru && k === 'seguranca' ? .7 : Math.min(1, S.need[k]); s += v * w; p += w; if (v >= .7) tem.push(k); else pede.push([k, v]); }
  let v = p ? s / p : 1; const ex = []; if (S.tax.casa === 2 && h.f) { v -= .12; ex.push('imposto mais baixo'); } if (!h.f && !h.ru) { v -= .08; ex.push('licença para morar'); } if (S.soc && !h.ru) { const x = crimeEm(h); if (x > .3) { v -= .22 * (x - .2); ex.push('menos crime por perto'); } } if (!h.u && h.i !== undefined && [...minas(5), ...minas(6), ...list('fabrica')].some(b => dist(b.i, h.i) < 3.5)) { v -= .1; ex.push('menos fumaça por perto'); } { const x = sujoPerto(h.i); if (x > .25) { v -= .13 * rigor() * x; ex.push('água limpa: o esgoto suja a margem ao lado'); } }
  return { v: Math.max(.03, Math.min(1, v)), tem, pede: pede.sort((a, b) => a[1] - b[1]).map(q => q[0]), ex };
}
const custoTri = b => upB(b) * (1 + (price() - 1) * .35) * GAS.serv.m[S.gas.serv] * (b.h ? .35 : 1);
// O que este prédio guarda agora: a parte dele no estoque da cidade, das mercadorias que mais ocupam lugar
function guardados(b, M, q1) { const g = guarda(b); if (!g) return; Object.entries(g).filter(([k, c]) => c >= .5 && (S.est[k] || 0) > .05 && !(k === 'que' && year() < 1865)).sort((a, c) => c[1] * cheioE(c[0]) * (c[0] === 'ali' ? .2 : 1) - a[1] * cheioE(a[0]) * (a[0] === 'ali' ? .2 : 1)).slice(0, b.k === 'casa' ? 2 : b.k === 'armazem' ? 9 : 4).forEach(([k, c]) => M(`${COM[k].n} guardad${/^(Madeira|Pedra)$/.test(COM[k].n) ? 'a' : /s$/.test(COM[k].n) ? 'os' : 'o'}`, `${q1(c * cheioE(k))} de ${q1(c)}`, cheioE(k))); }
// Ficha de uma construção: m = medidas [nome, texto, fração], pede = [texto, atalho]
function ficha(b) {
  const m = [], pede = [], q1 = n => n >= 20 ? Math.round(n).toLocaleString('pt-BR') : (Math.round(n * 10) / 10).toLocaleString('pt-BR'), pc = v => Math.round(v * 100) + '%', M = (n, x, v) => m.push([n, x, v === undefined ? null : Math.max(0, Math.min(1, v))]); let nota = '';
  const estq = (k, n) => M(n || `Estoque de ${COM[k].n.toLowerCase()} da cidade`, `${q1(S.est[k] || 0)} de ${q1(armazem(k))}`, (S.est[k] || 0) / armazem(k)), mar = b => { const o = pesqueiro(b); if (o) { M('Cardume mais proveitoso', `a ${o.d} ${o.d > 1 ? 'quadras' : 'quadra'} de barco`, 1 - (o.d - 1) / 25); M('Vigor do cardume', pc(o.c.v), o.c.v); if (sujoEm(o.c.i) > .1) { M('Água suja no cardume', pc(sujoEm(o.c.i)), 1 - sujoEm(o.c.i)); nota = 'O esgoto está afastando os peixes. Trate-o antes de despejar.'; } else if (o.c.v < .5) nota = 'Há pesca demais neste cardume. Com menos barcos, ele se recupera.'; else if (o.d > 9) nota = 'A viagem é longa. Um cais mais perto dos peixes renderia mais.'; } else nota = 'Não há cardume ao alcance dos barcos.'; };
  if (b.ob || b.h) return { m, pede, nota };
  if (b.k === 'casa') { const u = humorCasa(b), cap = LOTA[b.l || 1] + (b.ad || 0) * 6; M('Moradores', `${Math.round(b.p)} de ${cap}`, b.p / cap); M('Felicidade', `${u.v >= .75 ? 'felizes' : u.v >= .55 ? 'satisfeitos' : u.v >= .35 ? 'insatisfeitos' : 'infelizes'}, ${pc(u.v)}`, u.v); for (const k of u.pede) { const r = remedio(k); pede.push([NEED[k].toLowerCase(), r.f ? '' : r.k ? `k:${r.k}:${k}` : r.z ? 'z:' + r.z : r.via ? 'v:' + r.via : '', r.f && r.k ? `${PUB[r.k].n.toLowerCase()}, mas falta ${r.f}` : '']); } for (const x of u.ex) pede.push([x, x[0] === 'i' ? 'orc' : '', '']); if (b.ru === 2) { M('Peixe por trimestre', `alimenta ${q1(pescaCab(b))} pessoas`, pescaCab(b) / 16.5); mar(b); } guardados(b, M, q1); if (u.tem.length) nota = nota || `Tem: ${u.tem.map(k => NEED[k].toLowerCase()).join(', ')}.`; return { m, pede, nota, u }; }
  if (b.k === 'roca') { const n = list('roca').length, br = Math.min(1, S.pop / 5.5 / Math.max(1, n)), a = colhe(b) * br, d = nivelR(b); M('Colheita', `alimenta ${q1(a)} pessoas`, a / safraB() / (d ? RURAL[d].m : 1)); M('Tipo', d ? RURAL[d].n.toLowerCase() : S.zone[b.i] === Z.LAVOURA ? 'lavoura simples' : 'roça de colono, rende pouco'); if (b.mal > S.tick) nota = b.mq || 'A colheita se perdeu nesta estação.'; const engs = ativos('engenho').some(e => dist(e.i, b.i) <= alc(e)); if (!engs && !falta('engenho')) pede.push(['um engenho por perto', 'k:engenho:', '']); M('Braços para a roça', pc(br), br); if (S.seca) { nota = 'A seca corta a colheita.'; if (!ativos('acude').some(e => dist(e.i, b.i) <= alc(e))) pede.push(['um açude por perto', 'k:acude:', '']); } if (br < .95) pede.push(['mais gente para trabalhar a terra', 'z:1', '']); return { m, pede, nota }; }
  if (priv(b)) { const e = eficiencia(b), V = vizinhos(), pe = peso(b); M('Eficiência', pc(e.v), e.v); if (b.k === 'venda') M('Clientes no alcance', `${q1(somaV(V.gente, b.i, 6))} para ${q1(somaV(V.loja, b.i, 6))} de balcão`, e.f[0][1]); if (b.k === 'oficina') M('Produção de tecidos e utilidades', `${q1(.9 * pe)} por trimestre`, pe / 1.15); if (b.k === 'fabrica') { const c = S.com.aco; b.s === 2 ? M('Aço por trimestre', q1(c ? c.p / Math.max(1, list('fabrica').filter(f => f.s === 2).length) : 0) + ' de 6', c ? c.p / 6 / Math.max(1, list('fabrica').filter(f => f.s === 2).length) : 0) : M('Tecidos por trimestre', q1(greve('operarios') ? 0 : 7 * pe), greve('operarios') ? 0 : pe / 1.15); }
    if (b.k === 'ind') { const [k, v] = POR_IND[b.q], x = v * (b.sr ? 1.5 : 1); M(`${COM[k].n} por trimestre`, `${q1(x * pe)} de ${q1(x * 1.15)}`, pe / 1.15); estq(k); if (b.q === 1) { const r = 1 - (S.ouro[b.i] || 0) / REC[1].q; M('Ouro que resta no veio', pc(r), r); } }
    for (const [n, v, x, pd] of e.f) { if (n !== 'Clientes' || b.k === 'oficina') M(n, pc(v), v); if (v < .85) pede.push([x, pd, '']); } guardados(b, M, q1); return { m, pede, nota }; }
  const p = PUB[b.k]; if (!p) return { m, pede, nota };
  if (b.k === 'madeireira') { const c = corte(b), mt = matasDe(b.i, alc(b)); M('Madeira por trimestre', `${q1(c)} de ${q1(9 * (b.m ? 1.7 : 1))}`, c / (9 * (b.m ? 1.7 : 1))); M('Mata no alcance', `${mt} áreas`, mt / 26); estq('mad'); if (mt < 10) pede.push(['mais mata por perto. Mude de lugar ou espere ela voltar', '', '']); }
  else if (b.k === 'caca') { const x = carne(b), mt = mataCaca(b.i), vz = vizCaca(b); M('Carne por trimestre', `alimenta ${q1(x)} pessoas`, x / 36); M('Mata no alcance', `${mt} áreas`, Math.min(1, mt / 60)); M('Fartura de bichos', pc(b.vg ?? 1), b.vg ?? 1); estq('ali'); if (vz) pede.push([`mais espaço: ${vz} ${vz > 1 ? 'cabanas vizinhas caçam' : 'cabana vizinha caça'} na mesma mata`, '', '']); if (mt < 30) pede.push(['mais mata por perto', '', '']); }
  else if (b.k === 'pesca') { const x = peixe(b), mx = 45 * (juntoMar(b.i) ? 1 : .6) * (b.m ? 1.8 : 1) * 1.5; M('Peixe por trimestre', `alimenta ${q1(x)} pessoas`, x / mx); mar(b); estq('ali'); const v = ativos('pesca').filter(o => o !== b && dist(o.i, b.i) < 8).length; if (v) pede.push([`mais espaço: ${v} ${v > 1 ? 'cais vizinhos disputam' : 'cais vizinho disputa'} a mesma água`, '', '']); }
  else if (['porto', 'fluvial', 'estacao', 'aeroporto'].includes(b.k)) { const x = b.k === 'porto' ? CARGAP[b.m || 0] * (1 + S.pop / 9000) * (tem('alfandega') ? 1.25 : 1) : b.k === 'fluvial' ? (r => r ? CARGA[r.cl] * (r.fim === 'interior' ? .4 : 1) * CARGAF[b.m || 0] * (S.seca ? .7 : 1) * (1 + S.pop / 9000) * (tem('alfandega') ? 1.25 : 1) : 0)(navega(b)) : b.k === 'aeroporto' ? CARGAA[b.m || 0] * (1 + S.pop / 20000) : S.rail.length ? 170 * (1 + S.pop / 6000) : 0; M('Carga por trimestre', `${q1(x)} contos`, frete() ? x / frete() : 0); M('Uso do transporte da cidade', pc(S.uso || 0), S.uso || 0); if (b.k === 'aeroporto') M('Gente que chega de avião', `mais ${q1(S.pop * [.0006, .0014, .0024][b.m || 0] / 5)} famílias por trimestre`); else if (b.k !== 'estacao') { const a = ['mad', 'ped', 'arg', 'fer'].map(k => (S.est[k] || 0) / armazem(k)); M('Armazém de materiais', pc(a.reduce((p, c) => p + c) / 4), a.reduce((p, c) => p + c) / 4); } if ((S.uso || 0) > .95) pede.push(['mais transporte: a carga já lota', b.k === 'estacao' || S.rail.length ? '' : 'k:estacao:', '']); }
  else if (FONTES.includes(b.k)) { const c = redeAgua().inst.get(b.id), cp = capAgu(b), x = c && c.cap ? Math.min(cp, c.carga * cp / c.cap) : 0; M('Água entregue', `${q1(x)} de ${q1(cp)} pessoas`, cp ? x / cp : 0); M('Casas com água encanada', pc(S.enc || 0), S.enc || 0); if (c) { M('Trechos de cano ligados', q1(c.n)); if (c.carga > c.cap) { nota = 'A rede pede mais água do que há. As casas mais longe do cano ficam sem.'; pede.push([`mais água: faltam ${q1(Math.ceil(c.carga - c.cap))} pessoas`, `k:${!falta('eta') ? 'eta' : 'reservat'}:agua`, '']); } } else pede.push(['um cano da rede de água a até 4 quadras', 'v:agu', '']); if (b.k === 'captacao' && sujoPerto(b.i) > .1) pede.push(['um rio mais limpo: o esgoto estraga a água captada', 'v:esg', '']); }
  else if (DESTINO.includes(b.k)) { const c = redeEsg().inst.get(b.id), cp = capEsg(b), x = c && c.cap ? Math.min(cp, c.carga * cp / c.cap) : 0; M('Esgoto recebido', `${q1(x)} de ${q1(cp)} pessoas`, x / cp); if (c) { M('Trechos de cano ligados', q1(c.n)); if (c.carga > c.cap) { nota = c.agua >= 0 ? 'A rede recebe mais do que cabe. O resto cai na água.' : 'A rede recebe mais do que cabe. Parte das casas fica sem esgoto.'; pede.push([`mais capacidade: faltam ${q1(Math.ceil(c.carga - c.cap))} pessoas`, `k:${!falta('esgoto') ? 'esgoto' : !falta('sumidouro') ? 'sumidouro' : 'fossa'}:saneamento`, '']); } } else pede.push(['um cano da rede a até 4 quadras', 'v:esg', '']); }
  else if (b.k === 'feira' || b.k === 'celeiro') { estq('ali', 'Comida guardada na cidade'); if (S.ali < 1) pede.push([`comida: falta para ${pc(1 - S.ali)} da cidade`, 'z:3', '']); }
  if (b.k === 'alfandega') M('Famílias que chegam', `${q1(S.chega || 0)} por trimestre`); if (b.k === 'alfandega') M('Uso do transporte da cidade', pc(S.uso || 0), S.uso || 0);
  if (b.k === 'minind' || b.k === 'mincom') { const l = (b.k === 'minind' ? ['fabrica', 'oficina', 'ind'] : ['venda']).flatMap(list), md = q => q.length ? q.reduce((a, o) => a + eficiencia(o).v, 0) / q.length : 0; if (b.k === 'minind') { M('Fábricas', `${list('fabrica').length}`); M('Oficinas', `${list('oficina').length}`); M('Minas e pedreiras', `${list('ind').length}`); } else M('Lojas', `${l.length}`); if (l.length) M('Eficiência média', pc(md(l)), md(l)); M('Imposto pago', `${q1(b.k === 'mincom' ? S.io.in['Comércio e ofícios'] || 0 : S.io.in.Extração || 0)} contos por trimestre${b.k === 'mincom' ? ', com ofícios' : ' das minas'}`); }
  if (b.k === 'prefeitura') { const cs = list('casa'); M('Moradores', q1(S.pop)); M('Apoio', pc(S.support / 100), S.support / 100); M('Satisfação', pc(S.sat || 0), S.sat || 0); M('Gente com licença para morar', pc(1 - S.infShare), 1 - S.infShare); M('Casas com água encanada', pc(S.enc || 0), S.enc || 0); M('Saldo do trimestre', `${(S.io.net || 0) < 0 ? 'menos ' : ''}${q1(Math.abs(S.io.net || 0))} contos`); const pd = pedidos()[0]; if (pd) nota = `Maior pedido do povo: ${(NEED[pd.q] || (pd.q === 'lote' ? 'lotes' : pd.q)).toLowerCase()}.`; }
  if (BASE[b.k]) { const cp = efetivo(b), sd = Math.round(homens(b)), rc = Math.round(b.rc || 0), ru = Math.round(naRua(b)), tds = Object.keys(BASE).flatMap(ativos); M('Soldados prontos', `${sd} de ${cp}`, sd / cp); M('Recrutas em treino', rc ? `${rc}, prontos em até ${rc > 1 ? 9 : 3} meses` : 'nenhum'); if (ru) M('Fora, em missão', `${ru} ${ru > 1 ? 'homens' : 'homem'}`); M('Tropa da cidade toda', `${Math.round(tds.reduce((a, q) => a + homens(q), 0))} prontos em ${tds.length} ${tds.length > 1 ? 'postos' : 'posto'}`); if (faltamR(b)) nota = `Faltam ${faltamR(b)} homens. Recrutas chegam aos poucos, mais depressa quando o apoio passa de 60%.`; }
  if (b.k === 'engenho' || b.k === 'acude') { const r = alc(b), l = list('roca').filter(o => dist(o.i, b.i) <= r); M('Lavouras no alcance', q1(l.length), Math.min(1, l.length / 40)); if (l.length) M('Rendimento médio delas', pc(l.reduce((a, o) => a + (rocas().M.get(o.id) || 1), 0) / l.length)); if (l.length < 6) pede.push(['mais lavoura em volta', 'z:3', '']); }
  if (LEVA[b.k]) { const n = ativos(b.k).length, v = LEVA[b.k] * (b.k === 'metro' && n < 2 ? .25 : 1); M('Leva por dia', `${q1(v)} pessoas`, S.pop ? Math.min(1, v / S.pop * 4) : 0); M('Viagens coletivas na cidade', pc(S.cole || 0), (S.cole || 0) / .75); M('Trânsito livre', pc(1 - (S.jam || 0)), 1 - (S.jam || 0)); if (b.k === 'metro' && n < 2) pede.push(['outra estação, para haver uma linha', 'k:metro:', '']); }
  if (b.k === 'viaduto') { M('Carros na rua', q1(S.carros || 0)); M('Trânsito livre', pc(1 - (S.jam || 0)), 1 - (S.jam || 0)); if (S.cole < .3) pede.push(['transporte coletivo: só viaduto enche de carro outra vez', 'k:terminal:', '']); }
  if (GERA[b.k]) { M('Energia', `para ${q1(GERA[b.k] * (b.k === 'subest' && S.seca ? .85 : 1))} pessoas`); if (S.enP) { M('Energia que a cidade pede', `${q1(S.enT)} de ${q1(S.enP)}`, Math.min(1, S.enT / S.enP)); if (S.ener < .95) pede.push(['mais energia para a cidade toda', falta('subest') ? '' : 'k:subest:', '']); } if (b.k === 'subest' && S.seca) nota = 'A seca baixou as hidrelétricas.'; }
  if (RENDE[b.k]) M('Imposto pago', `${q1(RENDE[b.k] * TAX.com.m[S.tax.com] * (.6 + .4 * S.ener) * (b.k === 'polotec' && !tem('universidade') ? .5 : 1))} contos por trimestre`);
  if (b.k === 'conjunto') { M('Moradores', `${Math.round(b.p || 0)} de ${MORA}`, (b.p || 0) / MORA); M('Gente sem licença na cidade', pc(S.infShare), 1 - S.infShare); }
  if (b.k === 'recicla') M('Lixo que não vai ao aterro', pc(.25 * ativos('recicla').length), .25 * ativos('recicla').length);
  if (b.k === 'feitoria') { const v = pauDe(b), n = escambo(); M('Pau-brasil por trimestre', `${q1(v)} de 10`, v / 10); M('Mata no alcance', `${matasDe(b.i, 9)} áreas`, matasDe(b.i, 9) / 82); M('Aldeias que trocam', `${n}`, n / 2); estq('pau'); M('Preço no reino', `${q1(pxCol('pau'))} contos cada`); if (n < 2) pede.push(['uma aldeia que troque com a cidade', '', '']); nota = 'A frota passa uma vez por ano, no outono, e leva o que couber.'; }
  if (b.k === 'fazenda') { const l = rocasF(b), t = terrasF(b).length, k = b.cul || 'ali', v = rendeFaz(b); M('Roças plantadas', `${l.length} em ${t} quadras`, l.length / Math.max(1, t)); if (k === 'soja') M('Venda por trimestre', `${q1(rendeSoja(b))} contos`, 1); else if (k !== 'caf' && k !== 'acu') M(k === 'pas' ? 'Carne e leite' : 'Colheita', `alimenta ${q1(l.reduce((a, o) => a + colhe(o), 0) * bracos())} pessoas`); else { M(`${k === 'acu' ? 'Açúcar' : 'Café'} por trimestre`, `${q1(v)}, a ${q1(pxCol(k))} contos cada`); estq(k, 'Estoque da cidade'); } M('Braços para a roça', pc(bracos()), bracos()); if (!l.length) nota = 'Os colonos ainda vão abrir as roças desta área.'; else if (k === 'acu' && !ativos('engenho').some(e => dist(e.i, l[0].i) <= alc(e))) nota = 'Um engenho por perto quase quadruplica o açúcar.'; else if ((k === 'caf' || k === 'acu') && !(S.parc || []).some(p => p.on) && !COLONIA()) nota = 'Abra trocas com um povo de fora, em Comércio, para vender a colheita.'; }
  if (b.k === 'engenho') { const v = regraVelha() ? acuDe(b) : list('roca').filter(o => cultDe(o.i) === 'acu' && dist(o.i, b.i) <= alc(b)).length * .45 * bracos(); M('Açúcar por trimestre', q1(v), Math.min(1, v / 14)); estq('acu'); M('Preço no reino', `${q1(pxCol('acu'))} contos cada`); }
  if (['casaforte', 'bateria', 'fortemar', 'barra'].includes(b.k)) M('Defesa contra corsários', q1(defMar()), Math.min(1, defMar() / 16));
  if (b.k === 'farinha') { const n = ativos('farinha').length; M('Roças que ela atende', `${Math.min(list('roca').length, 12 * n)} de ${list('roca').length}`, Math.min(1, 12 * n / Math.max(1, list('roca').length))); estq('ali'); }
  if (b.k === 'curral') { M('Alimento por trimestre', `alimenta ${rendeCria(b)} pessoas`, 1); estq('ali'); }
  if (VAGAS_ESC[b.k]) { const v = vagasEsc(b), t = vagasTot(), a = alunos(); M('Vagas', q1(v)); M('Alunos', q1(Math.round(v * Math.min(1, a / Math.max(1, t)))), Math.min(1, a / Math.max(1, t))); M('Crianças da cidade com vaga', `${q1(Math.min(a, t))} de ${q1(a)}`, ensino()); if (faltaVagas() > 20) pede.push([`mais ${q1(faltaVagas())} vagas nas escolas da cidade`, 'k:' + (falta('escola') ? b.k : 'escola') + ':', '']); }
  if (b.k === 'estaleiro') M('Carga que a frota leva', `${q1(cargaNau())} por ano`, Math.min(1, cargaNau() / 200)); if (b.k === 'colegio') M('Aldeias conhecidas', `${conhece().length}`);
  if (LEVA_LOG[b.k]) cartaoFrota(b, M, q1, pede);
  if (b.k === 'fundicao') { M('Lavras licenciadas', `${minas(1).filter(q => q.f).length}`); estq('our'); } if (b.k === 'rancho') M('Compra por trimestre', `até ${compraQuote('mad', 1).lim} de cada material`); if (b.k === 'donatario') M('Tributo ao reino', '20% menor', .8);
  if (b.k === 'silo') { estq('ali', 'Comida guardada na cidade'); }
  if (p.r && !['madeireira', 'caca', 'engenho', 'acude'].includes(b.k)) { const r = alc(b); let n = 0; for (const h of list('casa')) if (dist(h.i, b.i) <= r) n += h.p; M(p.cat === 'seg' ? 'Moradores protegidos' : 'Moradores atendidos', `${q1(n)}, ${pc(S.pop ? n / S.pop : 0)} da cidade`, S.pop ? n / S.pop : 0); const g = Object.keys(PEDE).find(k => (PEDE[k][1] || []).includes(b.k)); if (g && S.need[g] !== undefined) M(`${NEED[g]} na cidade toda`, pc(S.need[g]), S.need[g]); if (n < 20 && S.pop > 100) pede.push(['mais moradores no alcance', 'z:1', '']); }
  if (b.k !== 'fazenda') guardados(b, M, q1); if (b.k === 'armazem' || b.k === 'celeiro' || b.k === 'silo') { const md = Object.keys(guarda(b)).reduce((a, k) => a + cheioE(k), 0) / Object.keys(guarda(b)).length; if (md < .25) nota = nota || 'Está quase vazio. Construir mais depósitos agora só aumenta o gasto.'; if (b.k === 'armazem') { const q = saidas().filter(o => dist(o.i, b.i) <= 14)[0]; M('Carga dos portos e trens', q ? `${pc(docas())} maior com os armazéns` : 'longe do cais: não ajuda', docas() / .6); } const tr = Object.keys(guarda(b)).filter(k => trava(k) > .15); if (tr.length) nota = `Cheio de ${tr.map(k => COM[k].n.toLowerCase()).join(', ')}. Mais depósitos, portos ou trens destravam a produção.`; }
  M('Custo de manter', `${q1(custoTri(b))} contos por trimestre`); { const v = velhice(b); if (v > 1.12) { M('Idade do prédio', `${Math.round((S.tick - (b.nv ?? b.born)) / 4)} anos, manter custa ${pc(v - 1)} mais`); } } return { m, pede, nota };
}
// ---------- Mercadorias: produzir, estocar, importar o que falta e exportar o que sobra ----------
// px = preço de importação por carga; a cidade recebe 45% disso ao exportar
const COM = {
  ali: { n: 'Alimento', px: .035 }, mad: { n: 'Madeira', px: .5 }, ped: { n: 'Pedra', px: .5 }, arg: { n: 'Tijolo e telha', px: .4 }, fer: { n: 'Ferro', px: .9 }, car: { n: 'Carvão', px: .7 },
  aco: { n: 'Aço', px: 1.6 }, que: { n: 'Querosene', px: 1.4 }, tec: { n: 'Tecidos', px: 1 }, our: { n: 'Ouro', px: 3 }, pau: { n: 'Pau-brasil', px: 2 }, acu: { n: 'Açúcar', px: 3 }, caf: { n: 'Café', px: 2 }
};
const POR_IND = { 1: ['our', 4], 2: ['ped', 9], 3: ['arg', 9], 4: ['fer', 8], 5: ['car', 9], 6: ['que', 6], 7: ['mad', 9] };
const safraB = () => year() >= 1870 ? 22 : year() >= 1830 ? 16 : year() >= 1650 ? 11 : 10; // pessoas alimentadas por uma roça simples em ano bom
const RURAL = { 1: { n: 'Lavoura melhorada', de: 1790, c: 2.5, m: 1.45, d: 'Arado, adubo e valas de água' }, 2: { n: 'Lavoura mecanizada', de: 1930, c: 7, m: 2.4, d: 'Tratores, sementes escolhidas e irrigação' } }, nivelR = b => S.zone[b.i] === Z.LAVOURA ? S.den[b.i] : 0;
// Fazendas: a sede toma conta da área de lavoura ligada a ela, até TERRAF quadras, e escolhe o que se planta ali
const TERRAF = 90, CULTIVO = { ali: { n: 'Mantimentos', d: 'Mandioca, feijão e horta: rende metade a mais que a lavoura sem sede.' }, mil: { n: 'Milho', d: 'Rende um pouco mais que os mantimentos e engorda os porcos dos currais por perto.' }, pas: { n: 'Pasto para vacas', d: 'Carne, leite e couro. Rende menos por quadra, mas não sofre com a seca.' }, soja: { n: 'Soja', de: 1965, d: 'Vendida para fora: rende contos a cada trimestre. Não alimenta a cidade.' }, caf: { n: 'Café', de: 1800, d: 'Vendido aos povos de fora. Não alimenta a cidade.' }, acu: { n: 'Cana-de-açúcar', de: 1532, d: 'Um engenho por perto quase quadruplica o açúcar. Não alimenta a cidade.' } };
const terraJunto = c => { const l = new Set(); for (const i of c) around(i, 1, j => { if (S.zone[j] === Z.LAVOURA && !c.includes(j)) l.add(j); }); return [...l]; };
let FAZ = null, ZV = 0;
function fazendas() {
  if (FAZ && FAZ.S === S && FAZ.t === S.tick && FAZ.n === S.next && FAZ.z === ZV && FAZ.q === ativos('fazenda').length) return FAZ.m; const m = new Map(), fs = ativos('fazenda').map(b => ({ b, q: terraJunto(celulas(b)), n: 0 })); let vivo = true;
  while (vivo) { vivo = false; for (const f of fs) { const prox = []; for (const i of f.q) { if (m.has(i) || f.n >= TERRAF) continue; m.set(i, f.b); f.n++; around(i, 1, j => { if (S.zone[j] === Z.LAVOURA && !m.has(j)) prox.push(j); }); } f.q = prox; if (prox.length && f.n < TERRAF) vivo = true; } }
  FAZ = { S, t: S.tick, n: S.next, z: ZV, q: fs.length, m }; return m;
}
const fazDe = i => fazendas().get(i), cultDe = i => { const f = fazDe(i); return f ? f.cul || 'ali' : null; }, terrasF = b => [...fazendas()].filter(q => q[1] === b).map(q => q[0]), rocasF = b => list('roca').filter(o => fazDe(o.i) === b);
const bracos = () => Math.min(1, S.pop / 5.5 / Math.max(1, list('roca').length)) * rendeS('roca');
function rendeFaz(b) { // por trimestre, em unidades do que se planta; alimento é contado em rocas()
  const k = b.cul || 'ali', l = rocasF(b), br = bracos() * (S.seca > 0 ? .6 : 1); if (k !== 'caf' && k !== 'acu') return 0; if (k === 'caf') return l.reduce((a, o) => a + .32 * fatorT(o.i, k, b) * (nivelR(o) ? RURAL[nivelR(o)].m : 1), 0) * curva(QCAF, year()) * br; const eg = ativos('engenho'); return l.reduce((a, o) => a + (eg.some(e => dist(e.i, o.i) <= alc(e)) ? .45 : .12) * fatorT(o.i, k, b) * (nivelR(o) ? RURAL[nivelR(o)].m : 1), 0) * br;
}
function cultiva(id, k) { const b = S.B[id], c = CULTIVO[k]; if (!b || b.k !== 'fazenda' || !c) return ''; if (c.de && year() < c.de) return `Só a partir de ${c.de}.`; if ((b.cul || 'ali') === k) return ''; b.cul = k; SFR = null; log(`Uma fazenda passa a plantar ${c.n.toLowerCase()}.`, '', b.i); return ''; }
let SFR = null; // rendimento de cada roça, refeito por trimestre
function rocas() {
  if (SFR && SFR.S === S && SFR.t === S.tick && SFR.n === S.next) return SFR; const eng = [0, 1].map(m => mascara(ativos('engenho').filter(b => (b.m || 0) === m).map(b => [b.i, alc(b)]))), acu = mascara(ativos('acude').map(b => [b.i, alc(b)])), M = new Map(); let soma = 0;
  for (const b of list('roca')) { const d = nivelR(b), cu = cultDe(b.i), v = (cu ? (COMIDA[cu] || 0) * fatorT(b.i, cu, fazDe(b.i)) : S.zone[b.i] === Z.LAVOURA ? 1 : .7) * (d ? RURAL[d].m : 1) * (eng[1][b.i] ? 1.35 : eng[0][b.i] ? 1.2 : 1) * (S.seca > 0 ? Math.min(1, .6 + .14 * d + (acu[b.i] ? .22 : 0)) : 1) * (b.mal > S.tick ? b.mf ?? .15 : 1) * Math.max(.8, escoa(b.i, 'ali')); M.set(b.id, v); soma += v; }
  return SFR = { S, t: S.tick, n: S.next, M, med: M.size ? Math.max(.12, soma / M.size) : S.seca > 0 ? .6 : 1, soma };
}
const safra = () => safraB() * rocas().med, colhe = b => safraB() * (rocas().M.get(b.id) ?? 1);
// Caça: depende da mata no alcance e de quantas cabanas dividem os mesmos bichos. b.vg é a fartura, que cai com caça demais e volta sozinha
const mataCaca = i => { let n = 0; around(i, 7, j => { if (S.mata[j] && dist(i, j) <= 7) n++; }); return n; }, vizCaca = b => ativos('caca').filter(o => o !== b && dist(o.i, b.i) < 11).length;
const carne = b => 30 * Math.min(1, mataCaca(b.i) / 60) * (.35 + .85 * (b.vg ?? 1)) * (S.leis.matas ? .5 : 1);
function cacada() { for (const b of ativos('caca')) { const g = b.vg ?? 1; b.vg = Math.round(Math.max(.05, Math.min(1, g + .08 * (1 - g) - .02 * (1 + 1.5 * vizCaca(b)))) * 1000) / 1000; if (b.vg < .3 && !b.av) { b.av = 1; log('Os bichos estão sumindo em volta das cabanas de caça. Menos cabanas juntas deixam a mata se recuperar.', 'mau', b.i); } else if (b.vg > .6) b.av = 0; } }
const peixe = b => { const viz = ativos('pesca').filter(o => o !== b && dist(o.i, b.i) < 8).length; return 45 * (juntoMar(b.i) ? 1 : .6) * (b.m ? 1.8 : 1) * fartura(b) / (1 + viz * .2); };
// Madeireira: rende conforme a mata que resta no alcance. Mata preservada e terra com tratado ficam de fora.
const cortavel = j => S.mata[j] && S.zone[j] !== Z.MATA && !tratado(j);
function matasDe(i, r = 5) { let n = 0; around(i, Math.floor(r), j => { if (dist(i, j) <= r && cortavel(j)) n++; }); return n; }
const corte = b => b.h ? 0 : Math.min(9, .6 + matasDe(b.i, alc(b)) * .32) * (b.m ? 1.7 : 1) * (S.leis.matas ? .4 : 1);
function derrubada() { for (const b of ativos('madeireira')) { if ((S.tick + b.id) % (b.m ? 2 : 3) || S.est.mad >= armazem('mad') * .97) continue; const r = alc(b); let c = -1; around(b.i, Math.floor(r), j => { if (dist(b.i, j) <= r && cortavel(j) && (c < 0 || dist(j, b.i) < dist(c, b.i))) c = j; }); if (c >= 0) S.mata[c] = 0; if (matasDe(b.i, r) < 5 && !b.av) { b.av = 1; log('A mata em volta da madeireira está acabando. Ela rende pouco até as árvores voltarem.', 'mau', b.i); } } }
// ---------- Estoques: cada prédio guarda o que usa, vende ou produz ----------
// Quanto cabe em cada um, por mercadoria. A cidade soma tudo, e o que há se reparte entre eles na mesma proporção
const MATS = ['mad', 'ped', 'arg', 'fer', 'car', 'aco', 'que', 'tec', 'our', 'pau', 'acu', 'caf'], todas = (n, a = n) => ({ ali: a, ...Object.fromEntries(MATS.map(k => [k, n])) });
const GUARDA = {
  casa: b => ({ ali: b.p * .55, mad: b.p * .012, tec: b.p * .008, que: b.p * .001 }), roca: () => ({ ali: safraB() * .4 }),
  venda: b => { const l = b.l || 1; return { ali: 14 * l, tec: 1.6 * l, que: .6 * l, mad: .5 * l }; }, oficina: () => ({ mad: 2.4, fer: 1.4, arg: 1.4, tec: 2.6 }),
  fabrica: b => b.s === 2 ? { fer: 16, car: 16, aco: 14 } : { tec: 12, car: 3, mad: 3 }, ind: b => ({ [POR_IND[b.q][0]]: POR_IND[b.q][1] * 2.4 }), madeireira: b => ({ mad: b.m ? 34 : 20 }), pesca: b => ({ ali: b.m ? 70 : 35 }), caca: () => ({ ali: 18 }),
  feira: b => ({ ali: b.m ? 520 : 170, tec: b.m ? 22 : 8, que: b.m ? 5 : 0, mad: 4 }), celeiro: () => ({ ali: 250 }), silo: () => ({ ali: 900 }), armazem: b => todas([38, 105, 270][b.m || 0], [90, 260, 700][b.m || 0]),
  porto: b => todas([26, 60, 130, 300][b.m || 0], [90, 240, 600, 1500][b.m || 0]), fluvial: b => todas([14, 30, 62][b.m || 0], [50, 120, 260][b.m || 0]), estacao: () => todas(34, 160), alfandega: () => todas(10, 30), aeroporto: b => ({ tec: [4, 12, 30][b.m || 0], ali: 20 }),
  fazenda: b => ({ ali: 40, acu: b.cul === 'acu' ? 60 : 10, caf: b.cul === 'caf' ? 60 : 10 }), feitoria: () => ({ pau: 60, ali: 40, mad: 12, fer: 4, tec: 6 }), engenho: () => ({ acu: 60, ali: 20 }), estaleiro: () => ({ mad: 24, pau: 20 }), rancho: () => ({ ali: 30, tec: 6, fer: 4 }), mulas: () => ({ ali: 12 }), patiocg: () => todas(20, 60), galpaolog: b => todas([160, 320][b.m || 0], [500, 900][b.m || 0]), curral: () => ({ ali: 30 }),
  prefeitura: () => ({ ali: 90, ped: 14, arg: 14, mad: 14 }), camara: () => ({ ali: 30, our: 10 }), tesouro: () => ({ our: 40 }), hospital: () => ({ ali: 24, tec: 3 }), quartel: () => ({ ali: 40, fer: 6 }), convento: () => ({ ali: 40 }), usina: () => ({ car: 24 }), minind: () => ({ aco: 6 }), mincom: () => ({ tec: 6 })
};
const guarda = b => b.ob || b.h || !GUARDA[b.k] ? null : GUARDA[b.k](b);
let CAPS = null; function estoques() {
  if (CAPS && CAPS.S === S && CAPS.t === S.tick && CAPS.n === S.next) return CAPS; const t = {}, por = {}; for (const k in COM) { t[k] = k === 'ali' ? 60 : 24; por[k] = {}; }
  for (const b of Object.values(S.B)) { const g = guarda(b); if (!g) continue; const c = b.k === 'casa' ? 'casas' : b.k === 'venda' ? 'lojas' : b.k === 'oficina' || b.k === 'fabrica' ? 'oficinas e fábricas' : b.k === 'ind' || b.k === 'madeireira' ? 'pátios de quem extrai' : b.k === 'roca' ? 'paióis das roças' : PUB[b.k].n.toLowerCase(); for (const k in g) { t[k] += g[k]; por[k][c] = (por[k][c] || 0) + g[k]; } } return CAPS = { S, t: S.tick, n: S.next, cap: t, por };
}
const armazem = k => estoques().cap[k], cheioE = k => Math.min(1, (S.est[k] || 0) / Math.max(1, armazem(k))), trava = k => S.trava && S.trava[k] && cheioE(k) > .88 ? S.trava[k] : 0;
// Transporte: quem produz precisa de um depósito ao alcance das carroças, do trem ou dos caminhões
const DEPO = { ali: ['galpaolog', 'patiocg', 'feira', 'celeiro', 'silo', 'armazem', 'porto', 'fluvial', 'estacao', 'prefeitura'], mat: ['galpaolog', 'patiocg', 'armazem', 'porto', 'fluvial', 'estacao', 'alfandega', 'feira'] }, alcCarga = () => (year() >= 1930 ? 36 : S.rail.length ? 24 : year() >= 1820 ? 19 : 16) * (1 + .6 * frotaCob()) /* b.hs: logística */, VEIC = () => year() >= 1930 ? 'caminhões' : 'carroças';
let DPC = null; const depositos = t => { if (!DPC || DPC.S !== S || DPC.t !== S.tick || DPC.n !== S.next) DPC = { S, t: S.tick, n: S.next }; return DPC[t] ??= DEPO[t].flatMap(ativos); };
const perto = (i, t) => { let d = 1e9, o = null; for (const b of depositos(t)) { const v = dist(b.i, i); if (v < d) { d = v; o = b; } } return o && { b: o, d }; };
const escoa = (i, t) => { if (S.pop < 250 || W <= 64) return 1; const p = perto(i, t); return !p ? .8 : p.d <= alcCarga() ? 1 : Math.max(.65 + .2 * frotaCob(), 1 - (p.d - alcCarga()) / 70); };
const cargas = []; // carretos à vista no mapa: { p: caminho, k: mercadoria }
function carreto() {
  const B = Object.values(S.B); let o = null, k = '', a = null; for (let n = 0; n < 12 && !o; n++) { const b = B[ri(B.length)]; if (!b || b.ob) continue;
    if (b.k === 'roca' || b.k === 'pesca' || b.k === 'caca') { k = 'ali'; const p = perto(b.i, 'ali'); if (p) { o = b; a = p.b; } } else if (b.k === 'ind' || b.k === 'madeireira') { k = b.k === 'ind' ? POR_IND[b.q][0] : 'mad'; const p = perto(b.i, 'mat'); if (p) { o = b; a = p.b; } } else if (b.k === 'fabrica') { k = b.s === 2 ? 'aco' : 'tec'; const p = perto(b.i, 'mat'); if (p) { o = b; a = p.b; } }
    else if (b.k === 'venda' || b.k === 'oficina') { k = b.k === 'venda' ? 'ali' : 'mad'; const p = perto(b.i, k === 'ali' ? 'ali' : 'mat'); if (p) { o = p.b; a = b; } } }
  if (!o || !a || dist(o.i, a.i) > 60 || dist(o.i, a.i) < 2) return; const p = route(o.i, a.i); if (!p || p.length < 4) return; for (const j of p) if (S.road[j]) S.tr[j] += .8; cargas.push({ p, k }); if (cargas.length > 40) cargas.shift();
}
const portos = () => list('porto').length + list('fluvial').length;
const CARGAP = [70, 220, 480, 1100], CARGAF = [1, 1.9, 3.4], CARGAA = [30, 120, 340], cargaMar = () => list('porto').reduce((a, b) => Math.max(a, CARGAP[b.m || 0]), 0), cargaAr = () => ativos('aeroporto').reduce((a, b) => a + CARGAA[b.m || 0], 0) * (1 + S.pop / 20000);
const CARGA = [0, 12, 34, 62], freteRio = () => ativos('fluvial').reduce((a, b) => { const r = navega(b); return a + (r ? CARGA[r.cl] * (r.fim === 'interior' ? .4 : 1) * CARGAF[b.m || 0] * (S.seca ? .7 : 1) : 0); }, 0);
// Armazém perto do cais ou da estação deixa a carga pronta: navios e trens saem mais cheios. O ganho para em 60%
const saidas = () => ['porto', 'fluvial', 'estacao'].flatMap(ativos), docas = () => { const p = saidas(); return p.length ? Math.min(.9, .2 * Math.min(1, ativos('patiocg').length) + .15 * Math.min(2, ativos('galpaolog').length) + Math.min(.6, ativos('armazem').reduce((a, b) => a + (p.some(q => dist(q.i, b.i) <= 14) ? [.2, .3, .6][b.m || 0] : 0), 0))) : 0; };
const frete = () => cargaAr() + (1 + docas()) * freteB(), freteB = () => cargaMar() * (1 + S.pop / 9000) * (tem('alfandega') ? 1.25 : 1) + freteRio() * (1 + S.pop / 9000) * (tem('alfandega') ? 1.25 : 1) + (S.rail.length ? 170 : 0) * (1 + S.pop / 6000); // valor que cabe em navios e trens por trimestre
const pol = k => S.pol[k] || (S.pol[k] = { i: ['ali', 'mad', 'ped', 'arg'].includes(k) ? 1 : 0, e: 1 });
function comercio() {
  const P = {}, U = {}; for (const k in COM) { P[k] = U[k] = 0; if (COLON[k]) continue; S.px[k] = Math.max(.65, Math.min(1.6, (S.px[k] || 1) + (1 - (S.px[k] || 1)) * .08 + (rnd() - .5) * .16)); }
  poluicao(); pescaria(); cacada(); S.money += Math.round(3 * nLoc('gruta') * price()); P.ali = 16 * nLoc('frut') + cabanas().filter(b => !b.ob).reduce((a, b) => a + pescaCab(b), 0) + S.ald.reduce((a, q) => a + (q.com ? 14 + Math.max(0, q.rel) * .16 : 0), 0) + Math.min(list('roca').length, S.pop / 5.5) * rendeS('roca') * safra() * (1 + .08 * list('matadouro').length) + ativos('pesca').reduce((a, b) => a + peixe(b), 0) + ativos('caca').reduce((a, b) => a + carne(b), 0) + ativos('curral').reduce((a, b) => a + rendeCria(b), 0) + Math.min(list('roca').length, S.pop / 5.5, 12 * ativos('farinha').length) * safra() * .2; for (const b of list('ind')) { const [k, v] = POR_IND[b.q]; P[k] += v * (b.sr ? 1.5 : 1) * peso(b); } CAPS = null; S.trava = S.trava || {};
  const novoP = Math.max(0, 1 - S.pop / 300); // povoado novo: a lenha e os barracos pesam mais, e parte do povo cata madeira sozinha
  for (const b of ativos('madeireira')) P.mad += corte(b); if (novoP && matasDe(S.center, 9) > 10) P.mad += Math.min(1.1, S.pop / 45) * novoP;
  const greveO = greve('operarios') ? 0 : 1, fab = list('fabrica'), obra = Object.values(S.B).filter(b => b.ob).length, v = S.pop;
  for (const f of fab) if (f.s !== 2) P.tec += 7 * greveO * peso(f); const sid = fab.filter(f => f.s === 2).length * greveO, pode = Math.min(sid, ((S.est.fer || 0) + P.fer) / 7, ((S.est.car || 0) + P.car) / 6);
  for (const o of list('oficina')) P.tec += .9 * peso(o);
  U.fer = v / 600 + list('oficina').length * .1 + sid * 7; U.car = sid * 6 + (S.rail.length ? 6 : 0) + acesos().filter(i => S.luz[i] === 2).length * .12; P.aco = pode * 6; U.aco = (S.rail.length ? 3 : 0) + v / 3000;
  for (const k in P) if (k !== 'ali') P[k] *= rendeS(k === 'tec' || k === 'aco' ? (todos('fabrica').length ? 'fab' : 'ofi') : 'mina');
  U.ali = v + racaoDe(extras()); U.mad = v / 130 + obra * .35 + novoP * (.7 + obra * .3); U.ped = v / 260 + S.vias.length * 2; U.arg = v / 190 + obra * .3; U.que = S.era > 1 && year() >= 1865 ? v / 1500 : 0; U.tec = v / (year() >= 1880 ? 75 : year() >= 1830 ? 100 : 140); for (const k of ['mad', 'ped', 'arg', 'fer', 'tec', 'que']) U[k] *= 1 + .5 * Math.max(0, (cheioE(k) - .6) / .4); // estoque cheio barateia, e o povo compra mais
  let cabe = frete(); const cabe0 = cabe; S.com = {}; S.falta = []; let ti = 0, te = 0;
  for (const k in COM) { // alimento tem prioridade no porto
    if (COLON[k]) continue; // vão com a frota do reino
    const px = COM[k].px * S.px[k], pi = px * (1 + .1 * plt('tarifa') - .1 * plt('livre')), cap = armazem(k); let e = (S.est[k] || 0) + P[k] - U[k], i = 0, x = 0;
    if (e < 0) { if (pol(k).i && S.money > 0) { i = Math.min(-e, cabe / px, S.money / pi); cabe -= i * px; ti += i * pi; e += i; } if (e < -.01 && U[k] > 0) S.falta.push([k, Math.min(1, -e / U[k])]); e = Math.max(0, e); }
    else if (e > cap * .45 && pol(k).e && cabe > 0) { x = Math.min(e - cap * .45, cabe / px, cap * .6); cabe -= x * px; te += x * px * (.45 + .05 * plt('exporta')); e -= x; }
    const so = Math.max(0, e - cap); S.est[k] = Math.min(cap, e); S.trava[k] = k !== 'our' && P[k] > .1 ? Math.round(Math.min(1, (S.trava[k] || 0) * .4 + .6 * so / P[k]) * 1000) / 1000 : 0; S.com[k] = { p: P[k], c: U[k], i, x, so };
  }
  colheCol(); S.uso = cabe0 > 0 ? 1 - cabe / cabe0 : 0; const f = S.falta.find(q => q[0] === 'ali'); S.ali = 1 - (f ? f[1] : 0); S.sobra = P.ali > v * 1.1; S.ti = ti; S.te = te;
  if (S.seca > 0 && --S.seca === 0) log('A chuva volta. A seca acabou.', 'bom', S.center);
  derrubada(); { const m = S.falta.find(q => q[0] === 'mad'); if (m && m[1] > .15 && S.tick - (S.avisoM ?? -99) > 16) { S.avisoM = S.tick; log('Falta madeira. As obras andam devagar até haver uma madeireira perto da mata.', 'mau', S.center); } }
  if (S.ali < .7 && !dec('viveres')) { list('casa').forEach(h => { h.p = Math.max(1, h.p * (1 - (.7 - S.ali) * .11)); }); if (S.tick - (S.avisoA || -99) > 12) { S.avisoA = S.tick; log('Falta comida. Zoneie lavouras, abra cais de pescadores ou importe pelo porto.', 'mau', S.center); } }
}
const semMat = () => S.pop > 150 ? S.falta.filter(q => ['mad', 'ped', 'arg'].includes(q[0])).length : 0;
// ---------- Floresta: volta sozinha pelas bordas, e a partir de 1861 pode ser replantada ----------
const REPL = 1861, livre = i => dry(i) && !S.al[i] && !S.mata[i] && !S.b[i] && !S.road[i] && !S.muro[i] && i !== S.center;
function floresta() {
  for (let i = 0; i < N; i++) {
    if (S.br[i]) { if (!livre(i)) S.br[i] = 0; else if (S.tick >= S.br[i]) { S.mata[i] = 1; S.br[i] = 0; } continue; }
    if (!S.matO[i] || !livre(i) || S.wear[i] > .5 || S.zone[i] === Z.LAVOURA || S.zone[i] === Z.MORADIA || S.zone[i] === Z.COMERCIO || S.zone[i] >= Z.OFICIO || (S.zone[i] !== Z.MATA && !verdeNovo() && adensado(i))) continue;
    if (rnd() > (S.zone[i] === Z.MATA ? .05 : .012)) continue; let m = 0; around(i, 1, j => { m += S.mata[j]; }); if (m > 1 || S.zone[i] === Z.MATA) S.br[i] = S.tick + 44;
  }
}
function replQuote(cells) { const ok = cells.filter(i => livre(i) && !S.br[i]); return { ok, m: Math.ceil(ok.length * 1.2 * price()) }; }
const BOSQ = { c: 2.6, t: 14 }; // contos por trecho e trimestres até as árvores crescerem
function bosqueQuote(cells) { const pl = planejado(), ok = [...new Set(cells)].filter(i => livre(i) && !S.br[i] && S.zone[i] < 7 && S.dq[i] !== 1 && !praca(i) && !pl.has(i) && !S.rail.includes(i)); return { ok, fora: 0, m: Math.ceil(ok.length * BOSQ.c * price()) }; }
function plantarBosque(cells) { const q = bosqueQuote(cells); if (!q.ok.length) return 'Nada a plantar aqui. Escolha terreno livre, sem rua, prédio ou lavoura.'; const e = pay(q); if (e) return e; PERI = null; LOTES = null; q.ok.forEach(i => { S.br[i] = S.tick + BOSQ.t; S.matO[i] = 1; S.zone[i] = Z.MATA; S.den[i] = 0; S.wear[i] = 0; }); log(`Mudas plantadas em ${q.ok.length} ${q.ok.length > 1 ? 'trechos' : 'trecho'}. Em uns três anos vira bosque, e ninguém corta nem constrói ali.`, 'bom', q.ok[0]); return ''; }
const casasNoVerde = i => list('casa').filter(h => dist(h.i, i) <= 3 && COBRE.verde && COBRE.verde(h)).length;
function replantar(cells) { if (year() < REPL) return `Replantar florestas só a partir de ${REPL}.`; const q = replQuote(cells); if (!q.ok.length) return 'Nada a plantar nesta área.'; const e = pay(q); if (e) return e; q.ok.forEach(i => { S.br[i] = S.tick + 26; S.matO[i] = 1; }); log(`Replantio de ${q.ok.length} áreas de mata. Leva uns seis anos para crescer.`, 'bom', q.ok[0]); return ''; }

// ---------- Mortos e lixo: duas coisas que toda cidade precisa pôr em algum lugar ----------
const COVAS = 170, IGREJA = 1850, LIMPEZA = 1876, ATERRO = 1930, CHEIO = 380; // covas por célula; até 1850 enterra-se nas capelas; coleta de lixo a partir de 1876
const celZ = z => { const o = []; for (let i = 0; i < N; i++) if (S.zone[i] === z && free(i)) o.push(i); return o; };
const covas = () => celZ(Z.CEMITERIO).length * COVAS + (year() < IGREJA ? FE.reduce((s, k) => s + list(k).reduce((a, b) => a + ({ ermida: 40, igreja: 320, convento: 300, catedral: 600 }[k] || (b.m ? 260 : 140)), 0), 0) : 0);
function mortosELixo() {
  S.tum = S.tum * (1 - 1 / 80) + S.pop * .006; // depois de vinte anos, a cova volta a ser usada
  if (year() >= LIMPEZA) { const rc = 1 - .25 * ativos('recicla').length; let l = S.pop * .004 * rc + Math.min(S.lxb, S.pop * .006); const cs = celZ(Z.LIXO); let cb = Math.max(0, S.lxb - S.pop * .006); if (cs.length) { S.lxf += l; while (S.lxf >= CHEIO && cs.length) { S.lxf -= CHEIO; const i = cs.shift(); S.zone[i] = 0; S.matO[i] = 1; S.br[i] = S.tick + 60; log('Um trecho do aterro encheu. Coberto de terra, vira área verde em quinze anos.', '', i); } S.lxb = cb; } else S.lxb += S.pop * .004 * rc; }
}
function enterro() { return S.tum < 6 ? 1 : Math.min(1, covas() / S.tum); }
const limpeza = () => Math.max(0, 1 - S.lxb / (S.pop * .05 + 8));

// ---------- Decretos: ordens do governante, sem votação, com efeito imediato e prazo ----------
// t = duração em trimestres (0 = na hora); s = efeito no apoio; m = custo base em contos
const DEC = {
  mutirao:    { n: 'Mutirão de obras', t: 4, s: -5, m: 0, d: 'Todas as obras andam duas vezes mais rápido.' },
  perdao:     { n: 'Perdão de impostos', t: 4, s: 9, m: 0, d: 'Ninguém paga imposto de moradia enquanto durar.' },
  extra:      { n: 'Imposto extraordinário', t: 0, s: -11, m: 0, d: 'Recolhe de uma vez o equivalente a um ano de impostos.' },
  viveres:    { n: 'Distribuição de víveres', t: 4, s: 3, m: 55, d: 'O governo compra e distribui alimento.' },
  festa:      { n: 'Festa pública', t: 0, s: 6, m: 70, d: 'Três dias de festa no largo. O ânimo melhora na hora.' },
  embargo:    { n: 'Embargo de construções', t: 6, s: -6, m: 0, d: 'Quase ninguém constrói sem licença, e chega menos gente.' },
  quarentena: { n: 'Quarentena', t: 4, s: -4, m: 25, d: 'Impede epidemias. Quase ninguém entra na cidade.' },
  toque:      { n: 'Toque de recolher', t: 4, s: -7, m: 0, d: 'Mais segurança, com menos comércio. Desagrada comerciantes.' },
  sitio:      { n: 'Estado de sítio', t: 4, s: -14, m: 60, req: 'quartel', d: 'Congela a oposição, mas ninguém esquece. Exige um quartel.' }
};
const dec = k => (S.dec[k] || 0) > S.tick;
const decQuote = k => ({ m: Math.round(DEC[k].m * price()) });
function faltaDec(k) { if (DEC[k].req && !ativos(DEC[k].req).length) return 'Falta: ' + PUB[DEC[k].req].n.toLowerCase(); const w = (S.decT[k] || 0) - S.tick; return !dec(k) && w > 0 ? `De novo em ${Math.ceil(w / 4)} ano${w > 4 ? 's' : ''}` : ''; }
function decretar(k) {
  const D = DEC[k]; if (dec(k)) { S.dec[k] = 0; log(`Decreto suspenso: ${D.n.toLowerCase()}.`); return ''; }
  const f = faltaDec(k); if (f) return f + '.'; const e = pay(decQuote(k)); if (e) return e;
  if (D.t) S.dec[k] = S.tick + D.t; else bump(D.s); S.decT[k] = S.tick + D.t + 12;
  if (k === 'extra') S.money += Math.round(Math.max(30, Object.values(S.io.in).reduce((a, b) => a + b, 0) * 4));
  if (k === 'festa') S.opo.forEach(g => { g.f = Math.max(0, g.f - 6); }); if (k === 'sitio') S.opo.forEach(g => { g.m += .12; });
  log(`Decreto: ${D.n.toLowerCase()}.`, 'marco', S.center); needs(); return '';
}
// ---------- Oposição: cada grupo cresce a partir de um problema real da cidade ----------
const n0 = k => S.need[k] === undefined ? 1 : S.need[k];
const OPO = {
  moradores:  { n: 'Moradores das ocupações', q: 'Querem reconhecimento, água e respeito às suas casas.', g: 'As obras andam na metade da velocidade.', ced: 'Reconhece de graça a maior ocupação.', on: () => S.pop * S.infShare > 90, v: () => S.infShare * (.95 - .4 * S.sat) + (S.leis.posturas ? .08 : 0) + (dec('embargo') ? .12 : 0) },
  comercio:   { n: 'Comerciantes', q: 'Reclamam de imposto, roubo e toque de recolher.', g: 'Portas fechadas: o imposto do comércio cai um terço.', ced: 'Baixa um nível do imposto de comércio.', on: () => list('venda').length > 3, v: () => [0, .16, .62][S.tax.com] + (1 - n0('seguranca')) * .34 + (dec('toque') ? .25 : 0) },
  donos:      { n: 'Proprietários', q: 'Reclamam do imposto de moradia e do Direito de posse.', g: 'Boicote: um quarto do imposto de moradia não é pago.', ced: 'Baixa um nível do imposto de moradia.', on: () => list('casa').filter(h => h.f).length > 16, v: () => [0, .16, .64][S.tax.casa] + (S.leis.posse ? .24 : 0) + S.infShare * .16 },
  fieis:      { n: 'Irmandade religiosa', q: 'Cobra capelas ao alcance de todos e enterro digno.', g: 'Sermões contra o governo derrubam o apoio.', ced: 'Doação pública à irmandade.', on: () => S.pop > 140, v: () => (1 - n0('fe')) * .74 + (1 - n0('sepult')) * .22 },
  operarios:  { n: 'Operários', q: 'Exigem esgoto, saúde e trabalho digno.', g: 'Greve: as fábricas não pagam imposto.', ced: 'Adota o Código sanitário ou melhora os salários.', on: () => list('fabrica').length > 3, v: () => .2 + (1 - (n0('saude') + n0('saneamento')) / 2) * .58 + (S.leis.fomento ? .1 : 0) - .08 * plt('tecnico') },
  liberais:   { n: 'Clube dos liberais', q: 'Querem voz na Câmara e o fim das perseguições.', g: 'Obstrução: nenhuma lei pode ser votada.', ced: 'Abre cadeiras na Câmara e financia um jornal.', on: () => S.era > 1 && S.pop > 500, v: () => Math.max(0, (62 - S.support) / 62) + Math.min(.3, S.rep.per * .04 + S.rep.fo * .08) + (dec('sitio') ? .2 : 0) }
};
const LID = [['Anselmo', 'Benedita', 'Cipriano', 'Damiana', 'Elesbão', 'Felícia', 'Gaspar', 'Honorata', 'Inácio', 'Jacinta', 'Leôncio', 'Mafalda'], ['Peroba', 'do Rosário', 'Trovão', 'das Neves', 'Caldeira', 'Tamanco', 'Figueiró', 'Boaventura', 'Quaresma', 'Laranjal']];
const PROT = 60, REV = 85, ORG = 30;
const opo = t => S.opo.find(g => g.t === t), greve = t => { const g = opo(t); return !!g && g.f >= PROT; };
const tropa = () => ativos('guarda').length + ativos('delegacia').length + 2 * ativos('fortaleza').length + 3 * ativos('quartel').length + ativos('posto').length * .5 + 1.5 * ativos('forte').length + 3 * ativos('fronteira').length + ativos('fortemar').length + 2 * ativos('barra').length + .5 * ativos('casaforte').length + extras() / 12;
function opositores() {
  for (const t in OPO) {
    const O = OPO[t]; let g = opo(t); const q = O.on() ? Math.max(0, Math.min(1, O.v())) : 0;
    if (!g) { if (q * 100 < ORG + 6) continue; g = { t, f: 8, m: 0, a: 0, at: -9, es: 0, i: -1, lid: LID[0][ri(12)] + ' ' + LID[1][ri(10)] }; S.opo.push(g); }
    g.m *= .982; const alvo = Math.min(100, (q + g.m) * 105); if (!dec('sitio') || alvo < g.f) g.f += (alvo - g.f) * (alvo > g.f ? .055 : .08);
    const es = g.f >= REV || (g.es === 3 && g.f >= PROT + 8) ? 3 : g.f >= PROT || (g.es >= 2 && g.f >= PROT - 8) ? 2 : g.f >= ORG || (g.es >= 1 && g.f >= ORG - 10) ? 1 : 0, oc = Object.values(S.occ).sort((a, b) => b.p - a.p)[0]; g.i = t === 'moradores' && oc ? I(Math.round(oc.x), Math.round(oc.y)) : S.center;
    if (es > g.es) { if (es === 1) log(`${O.n} se organizam em torno de ${g.lid}.`, 'ocup', g.i); if (es === 2) { log(`${O.n} saem às ruas em protesto.`, 'mau', g.i); S.evt.push('opo:' + t); } if (es === 3) { log(`Revolta: ${O.n.toLowerCase()} tomam as ruas.`, 'mau', g.i); S.evt.push('opo:' + t); } }
    if (es < g.es && g.es >= 2 && es < 2) log(`${O.n}: as ruas se acalmam.`, 'bom', g.i); g.es = es;
    if (es === 2) bump(t === 'fieis' ? -.6 : -.3);
    if (es === 3) { bump(-.8); S.money -= Math.max(0, S.money) * .02; const v = Object.values(S.B).filter(b => !b.ob && !b.h && (b.k === 'venda' || b.k === 'casa' || b.k === 'guarda' || b.k === 'delegacia') && dist(b.i, g.i) < 7); if (v.length && rnd() < .6) { const b = v[ri(v.length)]; if (b.k === 'casa') S.disp += fam(b); kill(b); log('A revolta incendeia uma construção.', 'mau', b.i); } }
  }
  S.opo = S.opo.filter(g => g.f > 3 || g.m > .05);
}
const opoQuote = (k, g) => k === 'agr' ? { m: Math.round(65 * price() * (1 + g.a * .7)) } : k === 'ced' ? { m: Math.round((g.t === 'fieis' || g.t === 'liberais' || (g.t === 'operarios' && S.leis.sanitario) || (g.t === 'comercio' && !S.tax.com) || (g.t === 'donos' && !S.tax.casa) ? 75 : 0) * price()) } : k === 'per' ? { m: Math.round(20 * price()) } : { m: Math.round(45 * price()) };
function reagir(k, t) {
  const g = opo(t), O = OPO[t]; if (!g) return 'Este grupo já se desfez.'; if (S.tick - g.at < 4) return 'O grupo ainda reage à sua última decisão. Espere um pouco.';
  if ((k === 'per' || k === 'for') && !tropa()) return 'Falta uma força: casa da guarda, delegacia, fortaleza ou quartel.'; if (k === 'for' && g.es < 2) return 'Não há protesto nem revolta para reprimir.';
  const e = pay(opoQuote(k, g)); if (e) return e; g.at = S.tick; const outros = d => S.opo.forEach(h => { if (h !== g) h.f = Math.max(0, Math.min(100, h.f + d)); });
  if (k === 'agr') { const q = 30 / (1 + g.a * .8); g.f = Math.max(0, g.f - q); g.a++; outros(3); S.rep.agr++; S.msg = `${g.lid} recebe um título e um cargo. ${g.a > 1 ? 'O grupo já desconfia de tantas honrarias: o efeito é menor.' : 'O grupo se acalma, mas os problemas continuam lá.'}`; }
  if (k === 'ced') {
    if (t === 'comercio' && S.tax.com) S.tax.com--; if (t === 'donos' && S.tax.casa) S.tax.casa--; if (t === 'operarios') S.leis.sanitario = S.leis.sanitario || S.tick;
    if (t === 'moradores') { const o = Object.values(S.occ).sort((a, b) => b.p - a.p)[0]; if (o) { const bs = members(o.id); paths(bs).forEach(j => { S.road[j] = Math.max(3, S.road[j]); }); bs.forEach(b => { b.f = 1; b.o = 0; }); S.reconhecidas += bs.length; occupations(); } }
    g.f = Math.max(0, g.f - 42); g.m *= .5; bump(4); outros(5); S.rep.ced++; S.msg = 'O governo cede, e o grupo comemora. Os outros percebem que pressionar funciona.'; }
  if (k === 'per') { S.rep.per++; if (rnd() < .3) { g.f = Math.min(100, g.f + 14); g.m += .3; bump(-7); S.msg = `A prisão de ${g.lid} causa indignação. O grupo volta maior.`; } else { g.f = Math.max(0, g.f - 34); g.m += .16; bump(-4); const old = g.lid; g.lid = LID[0][ri(12)] + ' ' + LID[1][ri(10)]; S.msg = `${old} é levado à prisão. O grupo recua por ora, e o rancor fica.`; } }
  if (k === 'for') { S.rep.fo++; const ok = rnd() < Math.min(.92, .4 + tropa() * .09 + (dec('sitio') ? .15 : 0)), d = Math.max(1, Math.round(S.pop * (ok ? .002 : .004) * (g.es === 3 ? 2 : 1))); S.rep.mortos += d; S.disp = Math.max(0, S.disp - 2);
    const hs = list('casa').filter(h => dist(h.i, g.i) < 9).slice(0, 12); hs.forEach(h => { h.p = Math.max(1, h.p - d / hs.length); }); const fg = hs.slice(0, Math.min(4, hs.length >> 1)); fg.forEach(kill);
    if (ok) { g.f = 18; g.es = 0; g.m += .32; bump(-10); outros(4); S.msg = `A tropa dispersa a multidão. ${d} ${d > 1 ? 'pessoas morrem' : 'pessoa morre'} e famílias deixam a cidade. A ordem volta, e ninguém esquece.`; }
    else { g.f = 100; g.es = 3; g.m += .3; bump(-13); S.msg = `A tropa é repelida. ${d} ${d > 1 ? 'pessoas morrem' : 'pessoa morre'}, e a revolta cresce.`; } }
  log(`${O.n}: ${S.msg}`, k === 'per' || k === 'for' ? 'mau' : 'bom', g.i); needs(); return '';
}

// ---------- Só há duas formas de perder: o povo ir embora ou o tesouro quebrar ----------
const QUEBRA = 12, FUGA = 15; // trimestres seguidos no vermelho; apoio abaixo do qual famílias partem
function destino(hs) {
  S.pico = Math.max(S.pico || 0, S.pop); S.saiu = 0;
  if (S.support < FUGA) { // descontentes vão embora aos poucos, a começar por quem vive pior
    S.saiu = Math.ceil(hs.length * .03 * (FUGA - S.support) / FUGA); const f = hs.filter(h => S.B[h.id]).sort((a, b) => (a.u ? 2 : a.f || 0) - (b.u ? 2 : b.f || 0) || hash(a.i, S.tick) - hash(b.i, S.tick)).slice(0, S.saiu); f.forEach(kill);
    if (S.tick - (S.avisoF || -99) > 20) { S.avisoF = S.tick; log('Famílias descontentes começam a deixar a cidade.', 'mau', f[0] ? f[0].i : -1); }
  }
  S.verm = S.money < 0 ? (S.verm || 0) + 1 : 0; if (S.verm === 1) log('O tesouro está no vermelho. Em três anos assim, a cidade quebra.', 'mau');
  if (S.pico >= 60 && S.pop < 20) { S.over = 'vazia'; log('Os últimos moradores partem. A cidade fica vazia.', 'mau', S.center); }
  else if (S.verm >= QUEBRA) { S.over = 'quebra'; log('Sem dinheiro nem crédito, a cidade quebra.', 'mau', S.center); }
  if (S.over) { if (S.tick % 100) snap(); S.evt.push('fim'); }
}
function ameacas() {
  if (S.pop < 150) return; const y = year(), seg = S.need.seguranca || 0;
  if (temMar() && y >= 1758 && y < 1825 && rnd() < .009) { // corsários
    const f = ativos('fortaleza').length, def = Math.min(1, seg * .75 + f * .35);
    if (rnd() < def) { bump(4); log(`Corsários atacam e são repelidos${f ? ' pelos canhões da fortaleza' : ''}.`, 'bom', S.center); return; }
    const v = Math.round(Math.max(0, S.money) * .25 * (1.2 - def)), alvo = list('casa').filter(h => !dentro(h.i)).sort((a, b) => dist(a.i, S.center) - dist(b.i, S.center)).slice(0, 2 + ri(4)); S.money -= v; alvo.forEach(h => { S.disp += fam(h); kill(h); }); bump(-7); log(`Corsários saqueiam a cidade: ${v} contos levados e ${alvo.length} casas queimadas.`, 'mau', S.center);
  } else if (y >= 1845 && rnd() < (1 - seg) * .02 * (S.soc ? .4 + 2.4 * S.soc.cri : 1)) { const v = Math.round(Math.max(0, S.money) * .06), l = list('venda'); S.money -= v; if (l.length > 4) kill(l[ri(l.length)]); bump(-3); log(`Onda de roubos: ${v} contos perdidos e uma venda fechada.`, 'mau', S.center); }
  const a = ativos('alquimista'); if (a.length && rnd() < .004 * a.length) { const b = a[ri(a.length)]; log('O laboratório do alquimista explode.', 'mau', b.i); around(b.i, 1, j => { const h = S.B[S.b[j]]; if (h && h.k === 'casa' && rnd() < .5) { S.disp += fam(h); kill(h); } }); kill(b); }
}
// ---------- Desastres: raros, na estação certa e nas proporções da história do Brasil ----------
// p = chance por ano em condições medianas; mort = parte da população que morre ao todo; t = trimestres; ver = só no verão
const EPI = {
  variola: { n: 'Varíola', a: 1563, z: 1908, p: .04, mort: .016, t: 4, f: () => (S.leis.vacina ? .12 : 1) * (year() > 1850 ? .7 : 1), d: 'Febre e marcas na pele. A vacinação obrigatória quase acaba com ela.' },
  febre: { n: 'Febre amarela', a: 1849, z: 1912, p: .07, mort: .011, t: 3, ver: 1, f: () => (portos() ? 1 : .35) * (1.5 - (S.need.lixo ?? .6)) * (ativos('pesquisa').length ? .35 : 1), d: 'Chega com os navios e se espalha no calor, onde há lixo e água parada.' },
  colera: { n: 'Cólera', a: 1855, z: 1896, p: .09, mort: .022, t: 3, f: () => Math.max(.08, 1.25 - ((S.need.agua ?? 1) + (S.need.saneamento ?? 0)) / 2) * (S.leis.sanitario ? .6 : 1), d: 'Vem na água suja. Rede de água e esgoto quase a eliminam.' },
  tifo: { n: 'Febre tifoide', a: 1790, z: 1948, p: .03, mort: .005, t: 3, f: () => 1.4 - (S.need.agua ?? 1), d: 'Passa pela água e pela comida.' },
  peste: { n: 'Peste bubônica', a: 1899, z: 1914, p: .1, mort: .005, t: 4, f: () => (1.5 - (S.need.lixo ?? .5)) * (ativos('pesquisa').length ? .35 : 1), d: 'Os ratos levam a doença. Limpeza e pesquisa ajudam.' },
  espanhola: { n: 'Grande gripe', em: [1918, 3], mort: .015, t: 2, pan: 1, d: 'Uma pandemia: em poucas semanas, metade da cidade está de cama.' },
  meningite: { n: 'Meningite', a: 1971, z: 1978, p: .22, mort: .0012, t: 4, f: () => S.leis.vacina ? .4 : 1, d: 'Vacinação em massa é a saída.' },
  dengue: { n: 'Dengue', a: 1986, z: 9999, p: .2, mort: .0004, t: 2, ver: 1, f: () => 1.4 - (S.need.lixo ?? .5), d: 'O mosquito se cria em água parada e lixo.' },
  corona: { n: 'Pandemia', em: [2020, 1], mort: .0034, t: 7, pan: 1, d: 'O mundo inteiro adoece. Quarentena e saúde perto de casa salvam vidas.' }
};
const salva = () => ativos('defesac').length ? .4 : 1;
const desastre = (n, x, i, forte) => { log(x, 'mau', i); if (forte) { if (S.anais) S.anais.push([year(), x, 1]); S.dsr = { n, x, i }; S.evt.push('desastre'); } };
function perde(b) { if (b.hs) return; if (b.k === 'casa') S.disp += fam(b); kill(b); }
function matar(h, f) { const k = h.p * f; h.p -= k; S.tum += k; return k; }
function estraga(l, t, mf, q) { l.forEach(b => { b.mal = S.tick + t; b.mf = mf; b.mq = q; }); SFR = null; }
function enchente(L, src) {
  const c = alaga(L, src), dan = [], roc = []; let morte = 0, casas = 0; for (const i of c) { const b = S.B[S.b[i]]; if (!b || b.ob) continue; if (b.k === 'roca') { roc.push(b); continue; } if (!priv(b) || b.k === 'ind' || (b.l || 1) > 3) continue; if (b.k === 'casa') morte += matar(b, [0, 0, .004, .014][L] * salva() * (b.f ? .7 : 1.4)); if (rnd() < [0, .015, .07, .2][L] * (b.f ? .6 : 1.7) * (b.u ? .6 : 1)) dan.push(b); }
  S.ench = { L, src, s: 5 + 2 * L }; estraga(roc, L > 1 ? 2 : 1, L > 1 ? .15 : .45, src === 'mar' ? 'O mar salgou a terra nesta estação.' : 'A cheia cobriu esta lavoura.'); dan.forEach(b => { if (b.k === 'casa') casas++; perde(b); });
  const at = dan[0] ? dan[0].i : roc[0] ? roc[0].i : c.find(i => S.road[i]) ?? -1, custo = Math.round((dan.length * 2.2 + c.filter(i => S.road[i] >= 3).length * .35) * price() * (salva() < 1 ? .5 : 1)); if (!dan.length && roc.length < 3 && !custo) return; S.money -= custo; bump(-Math.min(6, L * 1.2 + dan.length * .06));
  const nm = src === 'mar' ? L > 1 ? 'Grande ressaca' : 'Ressaca' : ['', 'Enchente', 'Grande enchente', 'Enchente histórica'][L]; desastre(nm, `${nm}: ${[casas ? `${casas} ${casas > 1 ? 'casas perdidas' : 'casa perdida'}` : '', roc.length ? `${roc.length} ${roc.length > 1 ? 'lavouras alagadas' : 'lavoura alagada'}` : '', morte >= 1 ? `${Math.round(morte)} ${morte >= 1.5 ? 'mortos' : 'morto'}` : '', custo ? `${custo} contos em reparos` : ''].filter(Boolean).join(', ')}.`, at, L > 1 && dan.length > 5);
}
function clima() { // cada fenômeno tem a sua estação: tick % 4 = 0 verão, 1 outono, 2 inverno, 3 primavera
  const e = S.tick % 4, D = dif().des, y = year(), qt = (y >= 2010 ? 1.9 : y >= 1990 ? 1.55 : y >= 1960 ? 1.25 : 1); if (S.pop < 60) return; if (e === 0 && y >= 1995) calorao(D * qt);
  if (e === 0) { // chuvas de verão
    const r = rnd(); if (S.seca > 0) S.seca = Math.max(0, S.seca - 1); const L = r < .009 * D * qt ? 3 : r < .042 * D * qt ? 2 : r < .125 * D * qt ? 1 : 0; if (L && !S.seca) enchente(L, 'rio');
    const mo = list('casa').filter(h => S.ter[h.i] === T.MORRO && (h.l || 1) < 4); if (mo.length > 10 && rnd() < .025 * D * qt * (1 - .4 * plt('encosta'))) { const nu = h => { let m = 0; around(h.i, 2, j => { m += S.mata[j]; }); return m; }, c = mo.slice().sort((a, b) => nu(a) - nu(b) + (rnd() - .5) * 6)[0], l = mo.filter(h => dist(h.i, c.i) < 3).slice(0, 12); let m = 0; l.forEach(h => { m += matar(h, .16 * salva()); perde(h); }); bump(-2.5); desastre('Deslizamento', `Deslizamento no morro: ${l.length} ${l.length > 1 ? 'casas soterradas' : 'casa soterrada'} e ${Math.max(1, Math.round(m))} ${m >= 1.5 ? 'mortos' : 'morto'}. Morro com mata escorrega menos.`, c.i, l.length > 6); }
  }
  if (e === 1 && !S.seca && rnd() < .04 * D) { S.seca = 3 + ri(5); desastre('Seca', 'Seca: os rios baixam e as roças rendem pouco mais da metade. Açudes e lavouras melhoradas aguentam mais.', S.center, S.pop > 400); }
  if (e === 2) { const roc = list('roca'); if (temMar()) { const r = rnd(), L = r < .012 * D ? 2 : r < .06 * D ? 1 : 0; if (L) enchente(L, 'mar'); } if (roc.length > 6 && rnd() < .035 * D) { const l = roc.filter(() => rnd() < .7); estraga(l, 1, .5, 'A geada queimou parte da plantação.'); desastre('Geada', `Geada: ${l.length} lavouras perdem metade da colheita.`, l[0] && l[0].i); } }
  if (e === 3) { const roc = list('roca'); if (roc.length > 8 && rnd() < .04 * D) { const c = roc[ri(roc.length)], R = y >= 1950 ? 9 : 16, l = roc.filter(b => dist(b.i, c.i) < R && !(nivelR(b) > 1 && rnd() < .6)); if (l.length > 3) { const k = rnd() < .5 ? 'Nuvem de gafanhotos' : 'Praga na lavoura'; estraga(l, 2, .2, k + ': quase nada se salvou aqui.'); desastre('Praga', `${k}: ${l.length} lavouras perdidas por meio ano.`, c.i, l.length > 40); } }
    if (rnd() < .03 * D) { const l = list('casa').filter(h => !h.f && (h.l || 1) < 3 && rnd() < .012).slice(0, 25); if (l.length > 1) { l.forEach(perde); bump(-1); desastre('Vendaval', `Vendaval: ${l.length} casas frágeis perdem o telhado e caem.`, l[0].i); } } }
}
function epidemias() {
  const y = year(), hs = list('casa'); if (S.epi) { // em curso: mata aos poucos, mais onde falta médico, água e esgoto
    const E = EPI[S.epi.k], qr = dec('quarentena'), md = COBRE.saude, ag = COBRE.agua, f = E.mort / E.t * (qr ? .4 : 1) * (dif().des > 1 ? 1.25 : 1); let d = 0; for (const h of hs) d += matar(h, Math.min(.3, f * (md && md(h) ? .65 : 1.35) * (ag && ag(h) ? .85 : 1.25) * (h.ru ? .5 : 1) * (plt('agentes') ? .85 : 1))); S.epi.m += d; if (--S.epi.t <= 0 || (qr && S.epi.t === 1)) { log(`${E.n}: a doença recua. ${Math.max(1, Math.round(S.epi.m))} mortos ao todo.`, 'bom', S.center); S.epi = null; S.cool = 12; } return; }
  if (S.pop < 250) return; const e = S.tick % 4, quar = dec('quarentena'), abre = k => { const E = EPI[k]; S.epi = { k, t: E.t, m: 0 }; bump(E.pan ? -4 : -2.5); desastre(E.n, `${E.n} na cidade. ${E.d}`, S.center, E.pan || S.pop > 1500); };
  for (const k in EPI) { const E = EPI[k]; if (E.em) { if (y === E.em[0] && e === E.em[1]) return abre(k); continue; } if (quar || S.cool > 0 || y < E.a || y > E.z || (E.ver && e > 1)) continue; if (rnd() < E.p / (E.ver ? 2 : 4) * dif().des * Math.min(1, .35 + S.pop / 3000) * Math.max(.05, E.f())) return abre(k); }
}
function disasters() {
  if (W > 64) { clima(); epidemias(); } if (S.cool > 0) { S.cool--; return; } const hs = list('casa'); if (hs.length < 40) return;
  if (rnd() < Math.min(1, S.pop / 2500) * .012) {
    const q = [hs[ri(hs.length)]], s = new Set([q[0].id]), fs = ativos('bombeiros').map(b => [b.i, alc(b)]), fb = b => fs.some(f => dist(f[0], b.i) <= f[1]);
    for (let k = 0; k < q.length && q.length < 16; k++) around(q[k].i, 1, j => { const b = S.B[S.b[j]]; if (b && priv(b) && !s.has(b.id) && rnd() < (b.u || nearRoad(b.i, 4, 1) <= 1 ? .1 : .5) * (fb(b) ? .25 : 1)) { s.add(b.id); q.push(b); } });
    if (q.length < 3) { if (fb(q[0])) { log(`${year() < 1856 ? 'A brigada' : 'O corpo de bombeiros'} apaga um incêndio a tempo.`, 'bom', q[0].i); S.cool = 8; } return; } q.forEach(b => { if (b.k === 'casa') S.disp += .6 * fam(b); kill(b); }); bump(-2); S.cool = 12; log(`Incêndio consome ${q.length} construções coladas umas às outras.`, 'mau', q[0].i);
  }
}
const MARCOS = [
  { id: 'freguesia', n: 'Freguesia', how: '80 moradores e um templo', ok: () => S.pop >= 80 && FE.some(k => list(k).length), fx: () => { S.money += 80; }, t: 'O povoado vira freguesia. A Coroa envia 80 contos e um escrivão.' },
  { id: 'vila', n: 'Vila', how: '200 moradores, feira e alguma defesa', ok: () => S.pop >= 200 && list('feira').length && (['casaforte', 'bateria', 'torre', 'guarda', 'fortaleza'].some(k => list(k).length) || S.muro.some(Boolean)), fx: () => { S.money += 120; }, t: 'Elevação a vila. A administração cresce.' },
  { id: 'porto', n: 'Abertura do porto', how: '450 moradores e um porto, de mar ou de rio, a partir de 1800', ok: () => year() >= 1800 && S.pop >= 450 && portos(), fx: () => era2(false), t: 'O porto se abre ao comércio do mundo.' },
  { id: 'luz', n: 'Noite iluminada', how: 'lampiões para metade da cidade', ok: () => S.era > 1 && S.luz.some(Boolean) && S.need.luz >= .5, fx: () => bump(5), t: 'As ruas passam a ter luz à noite.' },
  { id: 'trem', n: 'Chegada do trem', how: 'uma estação', ok: () => S.rail.length > 0, fx: () => { S.evt.push('trem'); }, t: 'O primeiro trem apita na estação. Vem gente de toda parte.' },
  { id: 'salubre', n: 'Cidade salubre', how: 'água e esgoto para 70% de 2 mil moradores', ok: () => S.era > 1 && S.pop >= 2000 && Math.min(S.need.agua, S.need.saneamento) >= .7, fx: () => bump(8), t: 'As febres recuam. Médicos elogiam a cidade.' },
  { id: 'aco', n: 'Era do ferro', how: 'uma siderúrgica, com ferro e carvão em exploração', ok: () => list('fabrica').some(b => b.s === 2), fx: () => { S.money += 200; }, t: 'Ferro e carvão se encontram: acende o primeiro alto-forno.' },
  { id: 'memoria', n: 'Cidade com memória', how: 'três patrimônios restaurados ou com novo uso', ok: () => Object.values(S.B).filter(b => PUB[b.k] && (b.h && b.t || b.ex)).length + (S.tomb ? 1 : 0) >= 3, fx: () => bump(8), t: 'A cidade aprende a cuidar do próprio passado.' },
  { id: 'paz', n: 'Terras reconhecidas', how: 'um tratado com uma aldeia vizinha', ok: () => S.ald.some(a => a.trt), fx: () => bump(5), t: 'O primeiro tratado reconhece as terras de uma aldeia.' },
  { id: 'alianca', n: 'Aliança de povos', how: 'uma aliança com uma aldeia', ok: () => S.ald.some(a => a.ali), fx: () => bump(4), t: 'Cidade e aldeia passam a se defender juntas.' },
  { id: 'mapa1', n: 'Terras desbravadas', how: 'metade do mapa conhecida', ok: () => W > 64 && S.exN > 0 && conhecido() >= .5, fx: () => { bump(4); S.money += 60; }, t: 'Metade da região já está no mapa. A Coroa premia os exploradores.' },
  { id: 'mapa2', n: 'Mapa completo', how: 'quase todo o mapa conhecido', ok: () => W > 64 && S.exN > 0 && conhecido() >= .97, fx: () => bump(8), t: 'Não há mais canto desconhecido na região.' },
  { id: 'ciencia', n: 'Ciência médica', how: 'um instituto de pesquisa', ok: () => list('pesquisa').length, fx: () => bump(6), t: 'O instituto produz os primeiros soros.' }
];
function era2(late) { if (S.era > 1) return; S.era = 2; S.evt.push(late ? 'era2tarde' : 'era2'); if (late) log('O século XIX chega com ou sem porto. As exigências mudaram.', 'marco', S.center); }
function marcos() { for (const m of MARCOS) if (!S.marcos[m.id] && m.ok()) { S.marcos[m.id] = year(); log(m.t, 'marco', S.center); m.fx(); needs(); } }
function snap() { let s = ''; for (let i = 0; i < N; i++) { const b = S.B[S.b[i]]; s += S.road[i] ? (S.road[i] > 2 ? 'R' : 't') : S.muro[i] ? 'M' : S.zone[i] === 7 ? 'C' : S.zone[i] === 8 ? 'L' : b ? (b.k === 'roca' ? 'c' : PUB[b.k] || b.k === 'ind' || b.k === 'fabrica' || b.k === 'oficina' ? 'P' : b.f ? 'F' : 'i') : S.ter[i] === 0 ? '0' : S.ter[i] === 1 ? '1' : S.mata[i] ? 'm' : S.ter[i] === 4 ? '4' : S.ter[i] === 3 ? '3' : '2'; } S.snaps.push({ y: year(), p: Math.round(S.pop), s }); }

// ---------- Procura por terreno: quanto a cidade vai pedir nos próximos dois anos e quanto há de lote livre ----------
const taxaC = () => [1.15, 1, .72][S.tax.com];
const sobraM = () => 1 + Math.min(.25, S.tb ? (S.tb.des || 0) * 1.5 : 0); // b.hs: quem não acha emprego abre loja ou oficina
const alvo = {
  venda: p => p / 48 * sobraM() * taxaC() * (1 + .12 * plt('credito')), oficina: p => p / (S.era > 1 ? 130 : 70) * sobraM() * taxaC() * (1 + .12 * plt('oficios')),
  fabrica: p => S.era > 1 && p > 600 && (portos() || S.rail.length) ? p / (S.rail.length ? 260 : 450) * taxaC() * (S.leis.fomento ? 1.5 : 1) * (1 + .12 * plt('oficios') + .2 * plt('tarifa') - .1 * plt('livre')) : 0
};
function procura() {
  const fut = S.pop + (S.chega || .3) * 8 * 4.5, livres = { 1: 0, 2: 0, 3: 0, 6: 0 }; for (let i = 0; i < N; i++) { const z = S.zone[i]; if (livres[z] !== undefined && free(i) && (z === 3 || nearRoad(i, 3, 2) <= 2)) livres[z]++; }
  const sem = f => Object.values(S.B).filter(b => f(b) && !b.f).length, up = v => Math.max(0, Math.ceil(v)), fz = (z, precisa, irr) => ({ z, precisa, livres: livres[z], irr, pr: precisa ? Math.max(0, Math.min(1, 1 - livres[z] / precisa)) : 0 });
  return [fz(1, up((S.chega || .3) * 8 + S.disp), sem(b => b.k === 'casa')), fz(2, up(alvo.venda(fut) - todos('venda').length), sem(b => b.k === 'venda')), fz(6, up(alvo.oficina(fut) - todos('oficina').length) + up(alvo.fabrica(fut) - todos('fabrica').length), sem(b => b.k === 'oficina' || b.k === 'fabrica')), fz(3, up(fut / safra() * (portos() ? .85 : 1) - ativos('pesca').length * 3 - ativos('caca').length * 1.5 - todos('roca').length), 0),
    ...(S.pop > 80 ? [(() => { const cb = covas(), al = Math.max(S.tum, S.pop * .3) + 8 * S.pop * .003, f = up((al - cb) / COVAS), l = Math.max(0, Math.floor((cb - S.tum) / COVAS)); return { z: 7, precisa: f, livres: l, irr: 0, pr: f ? Math.min(1, .35 + (1 - enterro()) + f * .08) : 0 }; })()] : []),
    ...(year() >= LIMPEZA - 3 ? [(() => { const l = celZ(8).length, p = up(S.pop * .004 * 8 / CHEIO + S.lxb / CHEIO); return { z: 8, precisa: p, livres: l, irr: 0, pr: Math.max(0, Math.min(1, 1 - l / p)) }; })()] : [])];
}
function tick() { do passo(); while (S.q && !S.over); }
function passo() { // uma semana
  if (S.over) return; S.q++; LAB = null; LOTES = null; PERI = null; const casas = list('casa');
  const g = (S.sobra ? 1.15 : 1) * Math.max(0, (S.ali - .55) / .45) * (.0022 + .0068 * S.sat + (S.era > 1 ? .0015 : 0) + (S.rail.length ? .0025 : 0) + (S.leis.imigracao ? .0028 : 0) - (S.tax.casa > 1 ? .001 : 0) + (tem('maternidade') ? .001 : 0) + .0012 * plt('propaganda') + .0026 * plt('passagens') + .0006 * plt('hospedaria') + .0009 * plt('bagagem') + .0004 * plt('oficios') + ativos('aeroporto').reduce((a, b) => a + [.0006, .0014, .0024][b.m || 0], 0));
  S.chega = (.2 * (S.ini < 1750 && year() < 1750 ? folego() : 1) + S.pop * Math.max(0, g + exodo()) * juventude() * folego() * atrai() * atraiVaga() / 5) * (dec('quarentena') ? .15 : dec('embargo') ? .6 : 1) * (S.epi ? EPI[S.epi.k].pan ? .4 : .7 : 1); S.acc += S.chega / 12; while (S.acc >= 1) { S.acc--; settle(false); } if (S.disp >= 1 && S.q % 4 === 0) { S.disp--; settle(true); }
  S.wk += Math.min(26, 4 + casas.length * .05) / 12; if (W > 64 && S.pop > 60) for (let n = Math.min(3, 1 + S.pop / 5000) / 2 * (1 + frotaCob()); n > rnd(); n--) carreto(); while (S.wk >= 1 && casas.length) { S.wk--; const h = casas[ri(casas.length)]; if (S.B[h.id]) walk(h); }
  if (S.ench && --S.ench.s <= 0) S.ench = null; if (S.esq.length) esquadras(); feras(); naus(); marcha(); desbrava(); chegadas(); emissarios(); bandos(); obras(); S.money += (S.io.net || 0) / 12;
  if (S.q >= 12) { S.q = 0; S.tick++; trimestre(); }
}
function trimestre() {
  const hs = list('casa'); if (!hs.length) { settle(true); return; } hs.forEach(h => { h.p += (LOTA[h.l] + (h.ad || 0) * 6 - h.p) * .05; });
  pisaRoca(); const zl = S.zone.reduce((a, z, k) => a + (z === Z.LAVOURA && free(k) ? 1 : 0), 0), nr = todos('roca').length, wantF = S.pop / safra() * (portos() ? .85 : 1) - ativos('pesca').length * 3 - ativos('caca').length * 1.5; for (let k = 0; k < 1 + S.pop / 1200 + (zl > 1 && S.pop < 250 ? 1 : 0); k++) if (trava('ali') < .3 && (lotS('roca') > .7 || S.ali < .95) && (nr + k < wantF || (zl > k && nr + k < S.pop / 4.5 + 5))) addField(); // zona marcada só vira roça se houver braços
  if (nr > S.pop / 5 + 6) { const o = list('roca').filter(b => S.zone[b.i] !== Z.LAVOURA).sort((a, b) => dist(b.i, S.center) - dist(a.i, S.center))[0]; if (o) { if (S.fert[o.i]) S.matO[o.i] = 1; kill(o); } } // roça sem braços é abandonada
  if (todos('venda').length < alvo.venda(S.pop)) addShop('venda'); if (S.pop > 60 && todos('oficina').length < alvo.oficina(S.pop)) addShop('oficina');
  if (todos('fabrica').length < alvo.fabrica(S.pop) && trava('tec') < .45 && S.tick % 3 === 0) { const first = !todos('fabrica').length, at = addShop('fabrica'); if (at >= 0 && year() >= 1840 && minas(4).length && minas(5).length && list('fabrica').filter(b => b.s === 2).length < 3) { const b = S.B[S.b[at]]; if (b && b.k === 'fabrica') b.s = 2; } if (first && at >= 0) log('A primeira fábrica acende as caldeiras.', 'marco', at); }
  industry(); if (S.leis.posse) for (const b of Object.values(S.B)) if (priv(b) && !b.f && S.tick - b.born > 80) { b.f = 1; b.o = 0; }
  if (S.tick % 4 === 0) { expansao(); renova(); }
  treino(); wearTick(); works(); if (S.tick % 2 === 0) occupations(); historia(); comercio(); mares(); parceiros(); invasoes(); situacoes(); floresta(); urbaniza(); mortosELixo(); terrasAld(); povos(); selva(); needs(); trabalho(); social(); economy(); opositores(); disasters(); ameacas();
  moderna(); const target = 29 + dif().ap + (S.soc ? 3 - 14 * Math.max(0, S.soc.cri - .1) - 6 * Math.max(0, .85 - S.soc.emp) : 0) - 9 * (S.jam || 0) - (S.ocup ? 11 : 0) - 14 * (1 - (S.ener ?? 1)) + 2.5 * ativos('estadio').length + (tem('tvtorre') ? 1.5 : 0) + (tem('donatario') ? 3 : 0) + (tem('colegio') ? 1.5 : 0) + 66 * S.sat + 1.6 * nLoc('cach') + TAX.casa.s[S.tax.casa] + TAX.com.s[S.tax.com] + TAX.min.s[S.tax.min] + Object.keys(S.leis).reduce((a, k) => a + (k === 'vacina' && ativos('pesquisa').length ? 0 : LEIS[k].s), 0) - 12 * (1 - (S.zsv === undefined ? 1 : S.zsv)) * (1 - S.infShare) + Math.min(9, memoria()) + prestigio() + Object.keys(DEC).reduce((a, k) => a + (dec(k) ? DEC[k].s : 0), 0) + Object.keys(S.plt || {}).reduce((a, k) => a + (POLT[k].s || 0) * plt(k), 0) - 24 * S.infShare - 24 * (1 - Math.min(1, S.ali + (dec('viveres') ? .35 : 0))) - (S.money < 0 ? 14 : 0) - Math.min(8, S.div / (400 * price()) * 2); S.support += (target - S.support) * .035;
  marcos(); desbloqueios(); if (S.era === 1 && year() >= 1830) era2(true);
  if (S.tick % 8 === 0) S.hist.push([year(), Math.round(S.pop), Math.round(S.infShare * 100), Math.round(S.support)]);
  if (S.tick % (year() < 1750 ? 200 : 100) === 0) snap();
  fatos();
  destino(list('casa'));
}
function migrar() { // partidas salvas em versões anteriores
  for (const e of S.emi || []) if (e.pede && e.aberta) { e.pede = e.aberta = e.arm = e.sus = 0; e.ok = 1; } // até a 0.14, vila sem muro também pedia licença
  const z = () => new Array(N).fill(0);
  if (!S.pn) { S.ini = S.ini || START; S.pn = nivelAno(year()); if (S.fund && year() < 1760) S.pn = Object.keys(S.feito || {}).includes('camara') ? 2 : 1; } // partidas de antes da praça por níveis
  S.ini = S.ini || START; if (S.rit === undefined) S.rit = 0; S.fx = S.fx || {}; S.mod = S.mod || {}; if (!S.anais) S.anais = MARCOS.filter(m => S.marcos && S.marcos[m.id]).map(m => [S.marcos[m.id], m.t]).sort((a, b) => a[0] - b[0]);
  IDX = null; for (const b of Object.values(S.B)) if (b.k === 'torre' && b.h && !b.t) delete b.h; /* b.hs: torre não perde mais a função, evolui */ S.naus = S.naus || []; S.parc = S.parc || []; S.inv = S.inv || []; S.sitC = S.sitC || {}; S.ocup = S.ocup || null; S.naus = S.naus.filter(n => n.t !== 'holanda'); if (S.dif === undefined) S.dif = 1; S.dq = S.dq || z(); if (S.epi && !EPI[S.epi.k]) S.epi = null; CHEIA = SFR = null; S.trava = S.trava || {}; CAPS = DPC = null; S.plt = S.plt || {}; S.den = S.den || z(); PTC = null; const semAgu = !S.agu; if (semAgu) S.agu = z();
  if (!S.bocas) S.bocas = []; if (!S.esg) { S.feito = S.feito || (Object.values(S.B).reduce((o, b) => { if (PUB[b.k]) o[b.k] = year(); return o; }, {})); // o esgoto era um prédio com raio: vira canos sob as ruas em volta, e o prédio vira o destino
    S.esg = Array(N).fill(0); const antes1890 = year() < 1890; for (const b of Object.values(S.B)) if (b.k === 'esgoto') { S.feito.rede = S.feito.rede || year(); around(b.i, 10, j => { if (S.road[j] >= 3 && dist(j, b.i) <= 10) S.esg[j] = 1; }); if (antes1890) { IDX = null; b.k = 'sumidouro'; b.cx = 2500; S.feito.sumidouro = S.feito.sumidouro || year(); delete S.feito.esgoto; } }
    if (S.feito.rede) for (const h of Object.values(S.B)) if (h.u) around(h.i, 1, j => { if (S.road[j] >= 3) S.esg[j] = 1; }); ESG = AGU = null; }
  if (!S.luz) { // lampiões antigos ocupavam um terreno: viram luz nas ruas em volta
    S.luz = z(); for (const b of Object.values(S.B)) if (b.k === 'lampiao') { if (!b.h) around(b.i, 8, j => { if (S.road[j] && dist(j, b.i) <= 8) S.luz[j] = Math.max(S.luz[j], b.m ? 2 : 1); }); (b.c || [b.i]).forEach(j => { if (S.b[j] === b.id) S.b[j] = 0; }); delete S.B[b.id]; IDX = null; }
  }
  S.al = S.al || z(); S.exp = S.exp || []; S.esq = S.esq || []; if (S.lib && !S.novas) S.lib = null; S.novas = 1; if (S.expT === undefined) S.expT = -99; S.fec = S.fec || z(); S.mot = S.mot || []; S.tum = S.tum || 0; S.lxf = S.lxf || 0; S.lxb = S.lxb || 0;
  if (!['', 'vazia', 'quebra'].includes(S.over)) S.over = ''; delete S.mand; delete S.last; S.evt = (S.evt || []).filter(e => e !== 'mandato' && e !== 'fim'); S.pico = S.pico || 0; delete S.cap; S.est = S.est || { ali: 40, mad: 30, ped: 20, arg: 20 }; S.pol = S.pol || {}; S.px = S.px || {}; S.com = S.com || {}; S.falta = S.falta || []; if (S.ali === undefined) S.ali = 1; S.seca = S.seca || 0; S.br = S.br || z(); S.matO = S.matO || S.mata.slice(); S.verm = S.verm || 0; S.dec = S.dec || {}; S.decT = S.decT || {}; S.opo = S.opo || []; S.rep = S.rep || { agr: 0, ced: 0, per: 0, fo: 0, mortos: 0 };
   S.muro = S.muro || z(); S.tomb = S.tomb || 0; S.q = S.q || 0; S.wk = S.wk || 0; S.on = 1; S.vias = S.vias || [];
  if (!S.feito) { S.feito = {}; for (const b of Object.values(S.B)) if (PUB[b.k]) S.feito[b.k] = year(); S.lib = null; } for (const b of Object.values(S.B)) if (S.B[b.id] && TAM[b.k] && !b.c && b.k !== 'fabrica') { const c = encaixe(b.k, b.i, b.id); if (c) { c.forEach(j => { const o = S.B[S.b[j]]; if (o && o !== b) kill(o); S.b[j] = b.id; S.mata[j] = 0; }); b.c = c; if (c.g) b.g = c.g; } } // prédios antigos ganham o tamanho novo quando cabe
  if (semAgu) for (const b of Object.values(S.B)) if (b.k === 'reservat') { b.ag = 14000; S.feito.encan = S.feito.encan || year(); around(b.i, 24, j => { if (S.road[j] >= 3 && dist(j, b.i) <= 24) S.agu[j] = 1; }); } // o reservatório atendia por alcance: vira fonte, com canos nas ruas em volta
  AGU = null; if (!S.card && W > 64) cardumes(); cardumesRio(); if (!S.murV) { S.murV = 1; let n = 0; if (S.muro) S.muro.forEach((m, i) => { if (!m || !S.road[i]) return; let of = S.road[i] > 3; around(i, 1, q => { if (q !== i && S.road[q] > 2 && !S.muro[q]) of = true; }); if (!of) { S.road[i] = 0; S.wear[i] = 0; n++; } }); if (n) log('As trilhas que furavam o cerco foram fechadas. Só vias oficiais abrem portão.', '', S.center); } if (!S.veios) veios(12); // partidas antigas também ganham os veios da serra
  if (!S.ald) { S.fund = 1; S.pz = 0; S.feras = []; aldeias(Object.values(S.B)); } migraMundo(); PERI = null; LOTES = null; if (!S.peri) { for (const b of Object.values(S.B)) if (!b.f && (b.k === 'casa' || b.k === 'oficina') && (b.k === 'casa' ? rural(b.i) : !perimetro()[b.i])) { b.f = 1; b.ru = 1; b.o = 0; delete b.mt; } S.peri = 1; occupations(); } needs(); economy(); desbloqueios();
}
// ---------- Materiais: obra não se faz só com dinheiro ----------
let OBRA_LIVRE = false; const obraLivre = v => { OBRA_LIVRE = v; }; // só para testes: ergue sem gastar material
const MATOBRA = { // o começo da cidade, em unidades de estoque
  feitoria: { mad: 9 }, casaforte: { mad: 9, ped: 5 }, farinha: { mad: 6 }, curral: { mad: 6 }, mulas: { mad: 6 }, rancho: { mad: 11, arg: 3 }, estaleiro: { mad: 18, fer: 3 }, bateria: { ped: 13, fer: 4, mad: 3 },
  madeireira: { mad: 6 }, ermida: { mad: 5, arg: 2 }, caca: { mad: 5 }, pesca: { mad: 6 }, torre: { mad: 6, ped: 4 }, poco: { ped: 2, mad: 1 }, chafariz: { ped: 6 }, fossa: { ped: 2 }, capela: { mad: 7, ped: 5, arg: 5 }, feira: { mad: 9, arg: 3 }, jardim: { ped: 3, mad: 2 }, pracinha: { ped: 2 }, camara: { mad: 8, ped: 9, arg: 8 }, guarda: { mad: 6, ped: 7 }, celeiro: { mad: 9, arg: 3 }, armazem: { mad: 12, arg: 6 }, lavadouro: { ped: 6, mad: 3 }, fluvial: { mad: 14, ped: 5 }, porto: { mad: 20, ped: 14, fer: 3 }, fortaleza: { ped: 24, mad: 10, fer: 4 }, cemiterio: { ped: 4 }, estacao: { mad: 16, ped: 14, arg: 16, fer: 16 }, bondes: { mad: 8, ped: 8, arg: 10, fer: 14 }, usina: { arg: 24, ped: 14, fer: 16 }
}, PESO_CAT = { tem: { ped: 1.5 }, seg: { ped: 1.5, fer: 1.6 }, est: { mad: 1.6 }, log: { mad: 1.5 }, rur: { mad: 1.6, ped: .5 }, par: { mad: .5, arg: .3, ped: .5, fer: .2, aco: 0 }, agu: { ped: 1.6, mad: .5 }, sau: { arg: 1.3 }, edu: { arg: 1.2 } };
function mistura(c, cat) { // o que se usa em cada época: madeira e pedra, depois tijolo e ferro, por fim aço
  const y = year(), M = y < 1845 ? { mad: .42, ped: .33, arg: .25 } : y < 1925 ? { mad: .26, ped: .24, arg: .38, fer: .12 } : { mad: .1, ped: .32, arg: .3, fer: .1, aco: .18 }, U = Math.max(6, Math.min(90, 7 + c / 15)), W0 = PESO_CAT[cat] || {}, o = {}; for (const k in M) { const v = Math.round(U * M[k] * (W0[k] ?? 1)); if (v > 0) o[k] = v; } return o;
}
const cabe = m => { for (const k in m) m[k] = Math.max(1, Math.min(m[k], Math.floor(armazem(k) * .85))); return m; }; // nunca pede mais do que a cidade consegue guardar
const matDe = k => cabe({ ...(MATOBRA[k] || mistura(PUB[k].c, PUB[k].cat)) }), matEvo = b => { const m = mistura(evoDe(b).c * .8, PUB[b.k].cat); return cabe(m); }, matConv = k => { const m = matDe(k), o = {}; for (const q in m) o[q] = Math.max(1, Math.round(m[q] * .4)); return o; };
const VIAM = { 4: { ped: .3 }, 5: { ped: .35, que: 0 }, muro: { ped: .8 }, cais: { ped: 1 }, dique: { ped: .15 }, esg: { arg: .25 }, agu: { arg: .2, fer: .06 }, luz: { fer: .12 } };
function matVia(kind, cells) { const o = {}, V = VIAM[kind] || {}, som = (k, v) => { o[k] = (o[k] || 0) + v; }; for (const i of cells) { if (kind > 2 && S.ter[i] === T.RIO) som(kind === 3 ? 'mad' : 'ped', kind === 3 ? 1.6 : 2.2); else for (const k in V) if (V[k]) som(k, V[k]); } for (const k in o) o[k] = Math.max(1, Math.ceil(o[k])); return o; }
const tem1 = (k, n) => OBRA_LIVRE || (S.est[k] || 0) + 1e-6 >= n, faltaMat = m => OBRA_LIVRE ? [] : Object.keys(m).filter(k => !tem1(k, m[k])), DEQ = { mad: 'madeira', ped: 'pedra', arg: 'tijolo e telha', fer: 'ferro', aco: 'aço', car: 'carvão', que: 'querosene' };
const textoFalta = m => { const f = faltaMat(m); return f.length ? `Falta material: ${f.map(k => `${DEQ[k]} (tem ${Math.floor(S.est[k] || 0)} de ${m[k]})`).join(', ')}.` : ''; };
function gasta(q, m) { const f = textoFalta(m); if (f) return f; const e = pay(q); if (e) return e; if (!OBRA_LIVRE) for (const k in m) S.est[k] -= m[k]; return ''; }
// O que os colonos erguem por conta própria sai do mesmo estoque. Sem material, a obra deles espera. COLONO_GASTA = false volta ao modo em que só o governo gasta
const COLONO_GASTA = true, FOLGA = .08;
function matCol(k, l = 1, q = 0) { // casa, venda, oficina, fábrica e extração; l > 1 é um andar a mais
  const y = year(), e = y < 1845 ? 0 : y < 1925 ? 1 : 2; if (k === 'ind') return q === 7 ? {} : e ? { mad: 3, fer: 1 } : { mad: 3 }; // o acampamento de corte usa a própria mata
  if (l > 1) return cabe(l < 4 ? (e ? { arg: l, mad: 1 } : { mad: 1, ped: 1 }) : l < 6 ? { arg: l * 2, ped: l, fer: l - 2 } : { ped: l * 2, fer: 3, aco: l - 2 });
  return cabe({ casa: [{ mad: 1 }, { mad: 1, arg: 1 }, { arg: 1, ped: 1 }], venda: [{ mad: 2 }, { mad: 1, arg: 2 }, { arg: 2, ped: 1 }], oficina: [{ mad: 2, ped: 1 }, { mad: 2, arg: 2 }, { arg: 3, ped: 1 }], fabrica: [{ mad: 5, ped: 5, arg: 5 }, { arg: 9, ped: 4, fer: 4 }, { arg: 8, ped: 4, aco: 3 }] }[k][e]);
}
function gastaCol(m, casa) { // casa pode usar até o fim; o resto deixa uma folga para o governo
  if (!COLONO_GASTA || OBRA_LIVRE) return true; const f = Object.keys(m).filter(k => (S.est[k] || 0) + 1e-6 < m[k] + (casa ? 0 : armazem(k) * FOLGA));
  if (casa && f.length === 1 && f[0] === 'mad' && year() < 1900 && !S.leis.matas && rnd() < .4) { // sem madeira no estoque, parte das famílias derruba a própria árvore
    let c = -1, bd = 1e9; for (let i = 0; i < N; i++) if (S.mata[i] && !S.br[i] && S.zone[i] !== Z.MATA && sabe(i)) { const d = dist(i, S.center); if (d < bd) { bd = d; c = i; } } if (c >= 0 && bd < 24) { S.mata[c] = 0; S.est.mad = (S.est.mad || 0) + m.mad; f.length = 0; }
  }
  if (f.length && year() >= 1950 && rnd() < .6 && frete() > 0) f.length = 0; // construtora compra fora o que falta, por conta própria
  if (f.length) { S.colF = { k: f[0], t: S.tick }; if (casa && S.tick - (S.colL ?? -99) >= 8) { S.colL = S.tick; log(`Famílias desistem de ficar: falta ${DEQ[f[0]]} para erguer casas.`, 'mau'); } return false; }
  if (S.colT !== S.tick) { S.colT = S.tick; S.colU = {}; } for (const k in m) { S.est[k] = Math.max(0, (S.est[k] || 0) - m[k]); S.colU[k] = (S.colU[k] || 0) + m[k]; } return true;
}
// Tropeiros trazem o que falta, mais caro e em quantidade limitada por trimestre. Porto e ferrovia baixam o preço
const VENDE = () => year() < 1650 ? 'Os mercadores do litoral' : 'Os tropeiros';
const TROPA = { ali: .16, mad: 1.5, ped: 1.5, arg: 1.4, fer: 2.6, car: 2.2, aco: 4.4, que: 4, tec: 3 }, vendeT = k => !!TROPA[k] && !(k === 'aco' && year() < 1870) && !(k === 'que' && year() < 1865) && !(k === 'car' && year() < 1815);
function compraQuote(k, n = 10) { const t = S.tropT === S.tick ? S.trop || {} : {}, rch = ativos('rancho').length ? 2 : 1, lim = Math.max(year() < 1600 ? 10 : 20, Math.round(S.pop / 25)) * (k === 'ali' ? 5 : 1) * rch, max = Math.floor(Math.max(0, Math.min(lim - (t[k] || 0), armazem(k) - (S.est[k] || 0)))), q = Math.min(n, max); return { n: q, lim, m: Math.max(1, Math.ceil(q * (TROPA[k] || 9) * (S.px[k] || 1) * (saidas().length ? .75 : 1) * (rch > 1 ? .8 : 1) * (year() < 1650 ? 1.35 : 1))) }; }
function comprar(k, n) { if (!vendeT(k)) return 'Ninguém vende isso por aqui ainda.'; const q = compraQuote(k, n); if (q.n < 1) return (S.est[k] || 0) > armazem(k) - 1 ? 'Não há onde guardar mais. Um armazém abre espaço.' : `${VENDE()} já venderam tudo o que traziam. Voltam no próximo trimestre.`; const e = pay(q); if (e) return e; if (S.tropT !== S.tick) { S.tropT = S.tick; S.trop = {}; } S.trop[k] = (S.trop[k] || 0) + q.n; S.est[k] = (S.est[k] || 0) + q.n; return ''; }

// ---------- Mapa a descobrir: a cidade só conhece o que viu. Usa um sorteio à parte (S.r2) para não mudar o resto da história ----------
function rn2() { S.r2 = (S.r2 + 0x6D2B79F5) | 0; let t = Math.imul(S.r2 ^ S.r2 >>> 15, 1 | S.r2); t = t + Math.imul(t ^ t >>> 7, 61 | t) ^ t; return ((t ^ t >>> 14) >>> 0) / 4294967296; }
const r2i = n => Math.floor(rn2() * n), sabe = i => !S.des || S.des[i] === 1, VISTA = 9;
let desN = 0; // muda a cada revelação, para a tela saber que precisa redesenhar
function revela(i, r) { let n = 0; const x = X(i), y = Y(i), R = Math.ceil(r); for (let b = Math.max(0, y - R); b <= Math.min(H - 1, y + R); b++) for (let a = Math.max(0, x - R); a <= Math.min(W - 1, x + R); a++) { const j = b * W + a; if (S.des[j]) continue; const d = Math.hypot(a - x, b - y); if (d <= r - hash(j, 951) * 1.6) { S.des[j] = 1; n++; } } if (n) desN++; return n; }
const conhecido = () => { let n = 0; for (let i = 0; i < N; i++) n += S.des[i]; return n / N; };
const LOCAIS = {
  cach: { n: 'Cachoeira', f: 'Banho da cachoeira', fd: 'O povo passa a ter um passeio: mais apoio, para sempre.', c: 30, d: 'Um banho de rio que vira passeio da cidade.', fx: () => { bump(2); return 'O povo gosta da notícia.'; } },
  gruta: { n: 'Gruta do salitre', f: 'Lavra de salitre', fd: 'Pólvora própria: tropas e fortes lutam melhor, e a sobra rende contos a cada trimestre.', c: 45, d: 'Uma gruta funda, com salitre nas paredes.', fx: () => { const m = Math.round(35 * Math.max(1, price() * .7)); S.money += m; return `A venda do salitre rende ${m} contos.`; } },
  arv: { n: 'Jequitibá gigante', f: 'Mirante no jequitibá', fd: 'Um posto no alto da copa: abre o mapa em volta e todas as expedições enxergam mais longe.', c: 25, d: 'Uma árvore de muitos séculos, a maior da região.', fx: () => { bump(1.5); return 'Vira orgulho de quem mora aqui.'; } },
  frut: { n: 'Pomar nativo', f: 'Pomar cuidado', fd: 'Fruta o ano todo: alimenta 16 pessoas por trimestre.', c: 20, d: 'Jabuticabeiras, pitangueiras e cajueiros carregados.', fx: () => { S.est.ali = (S.est.ali || 0) + 30; return 'A expedição volta com 30 de alimento.'; } },
  pedra: { n: 'Pedra pintada', f: 'Lugar sagrado', fd: 'A cidade protege os desenhos junto com as aldeias: a relação com todas melhora aos poucos.', c: 15, d: 'Desenhos antigos na rocha, deixados por quem viveu aqui há milênios.', fx: () => { bump(1); for (const a of S.ald) if (dist(a.i, S.center) < 60) a.rel = Math.min(100, a.rel + 3); return 'A cidade promete não mexer nela, e as aldeias vizinhas aprovam.'; } },
  ninhal: { n: 'Ninhal das garças', f: 'Refúgio das aves', fd: 'Água limpa e margem protegida: os cardumes se recuperam mais depressa.', c: 20, d: 'Centenas de aves brancas fazem ninho na beira da água.', fx: () => { bump(1.5); return 'O lugar encanta quem ouve falar.'; } }
};
const nLoc = k => Math.min(3, (S.loc || []).filter(o => o.k === k && o.c).length), locQuote = o => ({ m: Math.round(LOCAIS[o.k].c * Math.max(1, price() * .8)) });
function cuidaLocal(i) { const o = S.loc.find(q => q.i === i && q.a); if (!o) return 'Não há nada aqui.'; if (o.c) return 'A cidade já cuida deste lugar.'; const e = pay(locQuote(o)); if (e) return e; o.c = year(); const L = LOCAIS[o.k]; if (o.k === 'arv') { revela(i, 26); achaPerto(null); } if (o.k === 'pedra') for (const a of S.ald) rel(a, 5); bump(1); log(`${L.n}: ${L.f.toLowerCase()}. ${L.fd}`, 'marco', i); needs(); return ''; }
function iniciaMundo() {
  const z = () => new Array(N).fill(0); S.r2 = (S.seed ^ 0x5bd1e995) | 0; S.des = z(); S.exr = []; S.loc = []; S.emi = []; S.ban = []; S.gue = []; S.rix = {}; S.exN = 0; if (W <= 64) S.des.fill(1); else revela(S.center, 25);
  if (W > 64) { const ks = Object.keys(LOCAIS), alvo = 14; for (let k = 0; k < alvo; k++) { const t = ks[k % ks.length]; for (let v = 0; v < 260; v++) { const i = r2i(N), x = X(i), y = Y(i); if (x < 4 || y < 4 || x > W - 5 || y > H - 5 || !dry(i) || S.rec[i] || S.al[i] || S.des[i] || S.loc.some(o => dist(o.i, i) < 16) || S.ald.some(a => dist(a.i, i) < 7)) continue; const f = S.fresh[i]; if ((t === 'cach' && (f > 2 || !f)) || (t === 'ninhal' && f > 3) || (t === 'gruta' && S.ter[i] !== T.MORRO && v < 200) || (t === 'arv' && !S.mata[i])) continue; S.loc.push({ k: t, i, a: 0 }); break; } } }
  S.ald.forEach(tracos); baleias(); S.recB = 1;
}
function baleias() { // grupos em mar fundo. Por enquanto só para observar; um dia, óleo e carne
  S.bal = []; const l = []; for (let i = 0; i < N; i++) { if (S.ter[i] !== T.MAR) continue; const x = X(i), y = Y(i); if (x < 5 || y < 5 || x > W - 6 || y > H - 6) continue; let ok = true; for (const [a, b] of [[6, 0], [-6, 0], [0, 6], [0, -6], [4, 4], [-4, 4], [4, -4], [-4, -4]]) if (inside(x + a, y + b) && S.ter[I(x + a, y + b)] !== T.MAR) { ok = false; break; } if (ok) l.push(i); }
  l.sort((a, b) => hash(a, 811) - hash(b, 811)); for (const i of l) { if (S.bal.length >= Math.min(6, 1 + l.length / 700)) break; if (!S.bal.some(b => dist(b.i, i) < 26)) S.bal.push({ i, n: 2 + Math.floor(hash(i, 812) * 3) }); }
}
// ---------- Povos indígenas: cada aldeia tem o seu jeito, o que oferece e o que procura ----------
const JEITO = { guerreira: 'orgulhosa de seus guerreiros', comerciante: 'conhecida pelas trocas', reservada: 'reservada com estranhos' };
const OFERECE = { ali: 'mandioca, peixe e mel', arg: 'cerâmica', mad: 'madeira de lei', ped: 'pedra de amolar' }, PEDEM = { con: 'ferramentas e tecidos comprados com contos', ali: 'mantimentos', mad: 'madeira serrada' };
function tracos(a) { if (a.per) return; a.per = ['guerreira', 'comerciante', 'reservada'][r2i(3)]; a.of = ['ali', 'ali', 'arg', 'mad', 'ped'][r2i(5)]; a.con = a.con ?? (sabe(a.i) ? 1 : 0); a.ali = 0; a.eT = 0; a.medo = 0; }
const conhece = () => S.ald.filter(a => a.con), par = (a, b) => a < b ? a + '-' + b : b + '-' + a, aldId = id => S.ald.find(a => a.id === id), guerraDe = id => (S.gue || []).find(g => g.a === id || g.b === id), rival = (g, id) => aldId(g.a === id ? g.b : g.a);
function rixa(a, b) { const k = par(a.id, b.id); if (S.rix[k] === undefined) S.rix[k] = Math.round(-38 + rn2() * 70 - Math.max(0, 40 - dist(a.i, b.i)) * .5); return S.rix[k]; }
const rel = (a, d) => { a.rel = Math.max(-100, Math.min(100, a.rel + d)); };
function encontra(a) { if (a.con) return false; a.con = 1; revela(a.i, 5); return true; }

// ---------- Expedições de descoberta ----------
const EXPL = {
  bat: { n: 'Batedores', h: 4, m: 16, ali: 6, v: 8.5, vel: 1, sm: 8, sa: 3, d: 'Quatro pessoas a pé. Baratos e mais rápidos, não atravessam rio largo' },
  gra: { n: 'Grande expedição', h: 12, m: 55, ali: 25, v: 12.5, vel: .8, sm: 26, sa: 12, d: 'Doze pessoas com mantimentos. Enxerga longe, faz jangadas e aguenta feras' },
  ent: { n: 'Entrada ao sertão', de: 1600, ate: 1760, h: 22, m: 120, ali: 45, v: 15.5, vel: .9, sm: 50, sa: 20, d: 'Vinte e duas pessoas no mato. Enxerga mais longe que todas e, depois de 1693, pode achar ouro' },
  can: { n: 'Canoa', h: 3, m: 20, ali: 6, v: 10.5, vel: 1.3, sm: 9, sa: 3, d: 'Segue rios e costa. Precisa de água a até 12 quadras do centro' }
};
const explHa = k => !EXPL[k].de || (S.ini < 1750 && year() >= EXPL[k].de && year() < EXPL[k].ate), explQuote = k => ({ m: Math.round(EXPL[k].m * (k === 'can' && tem('estaleiro') ? .5 : 1) * Math.max(1, price() * .7)), ali: EXPL[k].ali });
function trilha(de, alvo, tp, livre) { // caminho mais fácil; se o alvo não tem acesso, vai até o ponto mais perto dele
  const D = new Float64Array(N).fill(1e9), P = new Int32Array(N).fill(-1), K = calado(), bal = [[]], lim = 6000, agua = tp === 'can';
  const c = i => agua ? S.ter[i] < 2 ? (S.ter[i] === T.MAR && !juntoTerra(i) ? 3 : 1) : 0 : S.al[i] ? 6 : S.muro[i] && !S.road[i] && !livre ? 0 : S.road[i] ? 1 : S.ter[i] === T.CHAO ? S.mata[i] ? 3 : 2 : S.ter[i] === T.MORRO ? 4 : S.ter[i] === T.SERRA ? 11 : S.ter[i] === T.RIO ? K[i] === 1 ? 7 : (tp === 'gra' || tp === 'ent') ? 12 : K[i] === 2 ? 16 : 0 : 0;
  D[de] = 0; bal[0].push(de); let best = de, bd = dist(de, alvo); for (let q = 0; q < bal.length && q < lim; q++) { const l = bal[q]; if (!l) continue; for (let n = 0; n < l.length; n++) { const i = l[n]; if (D[i] !== q) continue; const d = dist(i, alvo); if (d < bd) { bd = d; best = i; } if (i === alvo) { q = lim; break; } const x = X(i), y = Y(i); for (let b = -1; b <= 1; b++) for (let a = -1; a <= 1; a++) { if ((!a && !b) || !inside(x + a, y + b)) continue; const j = I(x + a, y + b), v = c(j); if (!v) continue; if (a && b && (!c(I(x + a, y)) || !c(I(x, y + b)))) continue; const nd = q + Math.round(v * (a && b ? 1.41 : 1) * 2); if (nd < D[j]) { D[j] = nd; P[j] = i; (bal[nd] = bal[nd] || []).push(j); } } } }
  const r = []; for (let i = best; i >= 0; i = P[i]) r.push(i); return r.reverse();
}
const juntoTerra = i => { let f = false; around(i, 2, j => { if (S.ter[j] > 1) f = true; }); return f; };
function partida(k) { if (k !== 'can') return S.center; let at = -1, bd = 12.5; around(S.center, 12, j => { if (S.ter[j] < 2 && !S.road[j]) { const d = dist(j, S.center) - (calado()[j] > 1 ? 2 : 0); if (d < bd) { bd = d; at = j; } } }); return at; }
function explFalta(k) { if (!explHa(k)) return EXPL[k].de && year() < EXPL[k].de ? `Só a partir de ${EXPL[k].de}.` : 'As entradas ficaram no passado.'; if (k === 'ent' && S.pop < 80) return 'A entrada leva 22 pessoas. Junte ao menos 80 moradores.'; if (!S.fund) return 'Finque antes o marco zero.'; if (S.pop < 14) return 'Há pouca gente no povoado.'; if (S.exr.length >= (S.pop > 400 ? 3 : 2)) return 'Os exploradores já estão em viagem. Espere a volta.'; if (k === 'can' && partida('can') < 0) return 'Não há rio nem mar a até 12 quadras do centro.'; const q = explQuote(k); return S.money < q.m ? 'Faltam contos no tesouro.' : (S.est.ali || 0) < q.ali ? 'Falta alimento para a viagem.' : ''; }
const vistaE = x => EXPL[x.t].v * Math.max(1, passoAg() ** -.5) + 1.5 * nLoc('arv');
const altoDe = i => S.ter[i] === T.SERRA ? 8 : S.ter[i] === T.MORRO ? 4 : 0; // do alto se vê mais longe, mas a subida é lenta
const SEIS = 24; // semanas entre uma decisão e outra
const explSeis = x => { const E = EXPL[x.t], f = x.n / x.n0; return { m: Math.max(2, Math.round(E.sm * f * (x.t === 'can' && tem('estaleiro') ? .5 : 1) * Math.max(1, price() * .7))), ali: Math.max(1, Math.round(E.sa * f)) }; };
const novasEm = (p, v) => { const v2 = new Set(); for (let q = 0; q < p.length; q += 3) around(p[q], Math.floor(v), j => { if (!S.des[j] && dist(j, p[q]) <= v - 1.6) v2.add(j); }); return v2.size; };
function rumo(x) { // o próprio grupo escolhe para onde seguir: procura névoa à frente, sem voltar sobre os passos nem repetir o caminho de outro grupo
  const agua = x.t === 'can', serve = j => !S.des[j] && (agua ? S.ter[j] < 2 : dry(j) || S.ter[j] === T.SERRA), nevoa = j => { let n = 0; for (let a = -8; a <= 8; a += 4) for (let b = -8; b <= 8; b += 4) if (inside(X(j) + a, Y(j) + b) && !S.des[I(X(j) + a, Y(j) + b)]) n++; return n; }, outro = j => S.exr.some(o => o !== x && !o.volta && dist(o.p[o.p.length - 1], j) < 32) ? 9 : 0, l = [];
  if (x.dir === undefined) x.dir = rn2() * 6.283; for (let k = 0; k < 90; k++) { const da = (rn2() + rn2() - 1) * 2.6, d = 12 + rn2() * 24, a = Math.round(X(x.i) + Math.cos(x.dir + da) * d), b = Math.round(Y(x.i) + Math.sin(x.dir + da) * d); if (!inside(a, b)) continue; const j = I(a, b); if (serve(j)) l.push([j, nevoa(j) - Math.abs(da) * (x.vi ? 3 : 1) - (x.vi ? 0 : d * .9) - outro(j) + (agua ? 0 : altoDe(j) * .8) + rn2() * 3]); }
  l.sort((a, b) => b[1] - a[1]); const longe = []; for (let k = 0; k < 500; k++) { const j = r2i(N); if (serve(j)) longe.push([j, nevoa(j) - dist(j, x.i) * .22 - outro(j)]); } longe.sort((a, b) => b[1] - a[1]);
  for (const [j] of [...l.slice(0, 4), ...longe.slice(0, 5)]) { const p = trilha(x.i, j, x.t); if (p.length < 4 || novasEm(p, vistaE(x)) < 8) continue; x.p = p; x.g = x.g0 = 0; const f = p[p.length - 1]; x.dir = Math.atan2(Y(f) - Y(x.i), X(f) - X(x.i)); x.vi = 1; return true; } return false;
}
function regressa(x) { // o caminho mais fácil de volta, a partir de onde o grupo está
  const a = Math.floor(x.g), b = Math.ceil(x.g), alvo = x.o; let p = trilha(x.p[b], alvo, x.t); if (dist(p[p.length - 1], alvo) > 3) p = trilha(x.p[b], alvo, x.t, 1); x.p = a !== b ? [x.p[a], ...p] : p; x.g = x.g0 = x.g - a; x.vt = 1;
}
function explorar(k) {
  const f = explFalta(k); if (f) return f; const de = partida(k), x = { id: 0, t: k, p: [de], g: 0, g0: 0, i: de, o: de, n: EXPL[k].h, n0: EXPL[k].h, rev: 0, ach: [], volta: 0, sem: 0, esp: 0, rk: 0, ak: 0 };
  if (!rumo(x)) return conhecido() > .97 ? 'A região já é toda conhecida.' : k === 'can' ? 'A canoa não alcança águas desconhecidas.' : 'O grupo não acha saída para terras novas. Se a cidade está cercada, abra um portão com uma via oficial.'; const q = explQuote(k); S.money -= q.m; S.est.ali -= q.ali; x.gas = q.m;
  x.id = S.nf = (S.nf || 0) + 1; S.exr.push(x); S.exN++; log(`${EXPL[k].n}: ${EXPL[k].h} pessoas partem para terras desconhecidas.`, 'marco', x.i); return '';
}
function banca(id) { // a cidade paga mais seis meses
  const x = S.exr.find(q => q.id === id); if (!x || x.volta) return 'Esta expedição já está voltando.'; const q = explSeis(x); if (S.money < q.m) return 'Faltam contos no tesouro.'; if ((S.est.ali || 0) < q.ali) return 'Falta alimento para a viagem.'; S.money -= q.m; S.est.ali -= q.ali; x.gas = (x.gas || 0) + q.m; x.sem = 0; x.esp = 0; x.rk = x.rev; x.ak = x.ach.length; S.evt = S.evt.filter(e => e !== 'viag:' + id); return '';
}
function voltarExpl(id) { const x = S.exr.find(q => q.id === id); if (!x) return 'Esta expedição já voltou.'; x.volta = 1; x.esp = 0; S.evt = S.evt.filter(e => e !== 'viag:' + id); return ''; }
const CAUSA = { ind: 'em ataques indígenas', lad: 'em assaltos', ani: 'por animais', doe: 'de doença', aci: 'em acidentes' }, perdasExpl = m => Object.entries(m || {}).map(([k, n]) => `${n} ${CAUSA[k]}`).join(', ');
const morrem = (x, n) => { n = Math.min(n, x.n); return n > 1 ? `${n} pessoas morrem` : 'uma pessoa morre'; };
function mortosExpl(x, n, txt, c = 'aci') { n = Math.min(n, x.n); if (n < 1) return; x.n -= n; x.mor = x.mor || {}; x.mor[c] = (x.mor[c] || 0) + n; const h = list('casa').filter(b => b.p > 1); for (let k = 0; k < n && h.length; k++) h[r2i(h.length)].p -= 1; x.ach.push(txt); log(txt, 'mau', x.i); }
function achaPerto(x) { // o que a vista alcança
  for (const o of S.loc) if (!o.a && S.des[o.i]) { o.a = year(); const L = LOCAIS[o.k], t = `${L.n}: ${L.d} ${L.fx()}`; log(t, 'marco', o.i); if (x) x.ach.push(t); }
  for (const a of S.ald) if (!a.con && S.des[a.i] && (x || vezAld())) { a.con = 1; a.novo = 1; if (!x) fezAld(); const v = x && dist(x.i, a.i) < 13; if (x) x.ach.push(`Contato com ${a.n}, ${JEITO[a.per]}.`); log(`${v ? 'A expedição encontra' : 'A cidade descobre'} ${a.n}, ${JEITO[a.per]}.`, 'marco', a.i); }
  const rs = new Set(S.recV || []); for (let i = 0; i < N; i++) if (S.rec[i] && S.des[i] && known(S.rec[i]) && !rs.has(S.rec[i])) { rs.add(S.rec[i]); if (x) { const t = `Sinais de ${REC[S.rec[i]].n.toLowerCase()} na terra.`; x.ach.push(t); log(t, 'bom', i); } } S.recV = [...rs];
}
function perigos(x) { // o que pode acontecer em uma semana de viagem, também na volta
  const gr = x.n >= 9, y = year(), mata = S.mata[x.i], t = S.ter[x.i], agua = x.t === 'can', nota = q => x.ach.push(q), um = (a, b) => 1 + r2i(gr ? b : a), l = [];
  const h = S.ald.find(a => a.rel <= -15 && !a.ali && !a.trt && dist(a.i, x.i) < 8 && !(a.medo > S.tick)); if (h && x.brig !== h.id) l.push([h.rel <= -50 ? .3 : .035, () => { x.brig = h.id; const n = um(2, 4), fora = h.rel <= -50; mortosExpl(x, n, `Guerreiros de ${h.con ? h.n : 'uma aldeia desconhecida'} atacam a expedição: ${morrem(x, n)}.${fora ? ' O grupo é expulso e toma o caminho de casa.' : ''}`, 'ind'); if (fora) x.volta = 1; }]);
  if (y >= 1530 && y < 1950 && !agua) l.push([.0045, () => { if (gr && rn2() < .55) return nota('Ladrões rondaram o grupo, mas recuaram diante de tanta gente.'); const n = um(2, 2), q = Math.min(S.est.ali || 0, 3 + r2i(6)); S.est.ali -= q; mortosExpl(x, n, `Ladrões assaltam a expedição e levam mantimentos: ${morrem(x, n)}.`, 'lad'); }]);
  if (mata && !agua) l.push([.005, () => { if (rn2() < (gr ? .65 : .4)) return nota('Uma onça rondou o acampamento, e o fogo a manteve longe.'); mortosExpl(x, 1, 'Uma onça ataca o acampamento: uma pessoa morre.', 'ani'); }]);
  if (t !== T.MAR) l.push([.003, () => mortosExpl(x, 1, agua ? 'Um jacaré ataca na margem: uma pessoa morre.' : 'Uma picada de cobra mata uma pessoa da expedição.', 'ani')]);
  l.push([(mata || S.fresh[x.i] < 3 ? .007 : .0035) * (y >= 1900 ? .4 : 1), () => { const n = um(1, 3); mortosExpl(x, n, `A febre se espalha no acampamento: ${morrem(x, n)}.`, 'doe'); }]);
  if (agua ? t === T.MAR : t === T.RIO) l.push([agua ? .004 : .012, () => mortosExpl(x, 1, agua ? 'Uma onda vira a canoa: uma pessoa morre.' : 'A correnteza leva uma pessoa da expedição.')]);
  if (!x.volta) l.push([.007, () => { S.est.ali = (S.est.ali || 0) + 8; nota('Boa caça no caminho: 8 de alimento.'); }]);
  let v = rn2(); for (const [p, f] of l) if ((v -= p) < 0) return f();
}
function desbrava() { // uma semana de viagem
  for (const x of S.exr) {
    const E = EXPL[x.t]; if (x.o === undefined) { x.o = x.p[0]; x.sem = x.sem || 0; x.rk = x.rev; x.ak = x.ach.length; } x.g0 = x.g;
    if (x.esp && !x.volta) { if (S.tick - x.esp > 2) x.volta = 1; else { if (!S.evt.includes('viag:' + x.id)) S.evt.push('viag:' + x.id); continue; } } // acampados, à espera da resposta
    if (x.volta && !x.vt) regressa(x); else if (!x.volta && x.g >= x.p.length - 1 && !rumo(x)) { x.volta = 1; x.ach.push('Não há mais terra desconhecida ao alcance deste grupo.'); regressa(x); }
    const L = x.p.length - 1, t = S.ter[x.i]; x.g = Math.min(L, x.g + E.vel * passoAg() * (x.volta || S.des[x.p[Math.min(L, Math.ceil(x.g) + 5)]] ? 1.35 : 1) * (x.t === 'can' ? 1 : t === T.SERRA ? .35 : t === T.MORRO ? .55 : t === T.RIO ? .6 : 1)); x.i = x.p[Math.round(x.g)];
    let n = 0; for (let q = Math.floor(Math.min(x.g, x.g0)); q <= Math.max(x.g, x.g0); q++) n += revela(x.p[Math.min(L, q)], vistaE(x) + altoDe(x.p[Math.min(L, q)])); x.rev += n; if (n) achaPerto(x);
    perigos(x);
    if (x.n <= 0) { x.fim = 1; log('A expedição não volta. Ninguém sobreviveu.', 'mau', x.i); bump(-3); S.relX = { n: E.n, rev: x.rev, ach: x.ach, m: x.n0, mor: x.mor }; S.evt.push('expl'); continue; }
    if (!x.volta && ++x.sem >= SEIS) { if (x.t === 'ent' && !x.our && year() >= 1693 && rn2() < .4 && conhOuro() < 24) { const o = achaOuro(x.i); if (o >= 0) { x.our = 1; x.ach.push('Ouro no leito de um ribeirão.'); } } x.esp = S.tick || 1; S.evt.push('viag:' + x.id); }
    if (x.volta && x.vt && x.g >= L) { x.fim = 1; bump(Math.min(3, x.rev / 500)); S.relX = { n: E.n, rev: x.rev, ach: x.ach, m: x.n0 - x.n, mor: x.mor, i: x.i }; S.evt.push('expl'); log(`${E.n}: a viagem termina com ${Math.round(x.rev)} quadras novas no mapa.`, 'bom', x.i); marcos(); }
  }
  if (S.exr.some(x => x.fim)) S.exr = S.exr.filter(x => !x.fim);
}

// ---------- Contato: escolhas de quem encontra uma aldeia pela primeira vez, ou recebe visitantes ----------
const nomeOf = k => ({ con: 'contos', ali: 'de alimento', mad: 'de madeira', arg: 'de tijolo e cerâmica', ped: 'de pedra' }[k]);
const paga = ([k, n]) => { if (k === 'con' ? S.money < n : (S.est[k] || 0) < n) return k === 'con' ? 'Faltam contos no tesouro.' : 'Falta mercadoria no estoque.'; if (k === 'con') S.money -= n; else S.est[k] -= n; return ''; }, recebe = ([k, n]) => { if (k === 'con') S.money += n; else S.est[k] = (S.est[k] || 0) + n; };
function oferta(a) { const f = Math.max(1, Math.min(5, S.pop / 160)), n = Math.round((22 + r2i(20)) * f), quer = a.of === 'ali' ? ['con', 'con', 'mad'][r2i(3)] : ['con', 'ali'][r2i(2)], gen = 1 + Math.max(-.25, a.rel / 260) + (a.per === 'comerciante' ? .2 : 0); return { da: [a.of, Math.round(n * gen)], quer: [quer, Math.round(n * (quer === 'con' ? .55 : .7))] }; }
function contato(k, id, ex) { // primeiro contato
  const a = aldId(id); if (!a) return ''; const x = S.exr.find(q => q.id === ex); a.t = S.tick; a.novo = 0;
  if (k === 'pre') { const e = paga(['con', presente()]); if (e) return e; rel(a, 16); S.msg = `${a.n} aceita os presentes e oferece abrigo e água. A conversa começa bem.`; }
  if (k === 'tro') { const g = a.per === 'comerciante' ? 11 : 4; rel(a, g); const n = 14 + r2i(12); recebe([a.of, n]); S.msg = `A aldeia mostra ${OFERECE[a.of]}. Uma primeira troca rende ${n} ${nomeOf(a.of)}.`; }
  if (k === 'seg') { rel(a, a.per === 'reservada' ? 7 : 0); S.msg = a.per === 'reservada' ? 'A aldeia nota o respeito à distância, e gosta.' : 'Vocês se observam de longe. Nada muda por enquanto.'; }
  if (k === 'for') { rel(a, -38); for (const b of S.ald) if (b !== a && b.con) rel(b, -8); if (x && rn2() < (a.per === 'guerreira' ? .75 : .45)) { mortosExpl(x, 1 + r2i(3), `${a.n} reage à ameaça e expulsa a expedição.`, 'ind'); x.volta = 1; S.msg = 'A ameaça termina em luta, e a expedição foge.'; } else { const n = 15 + r2i(20); recebe([a.of, n]); S.msg = `A aldeia entrega ${n} ${nomeOf(a.of)} para que vocês partam. Ninguém vai esquecer.`; } bump(-1); }
  log(`${a.n}: ${S.msg}`, k === 'for' ? 'mau' : 'bom', a.i); return '';
}
const presente = () => Math.round(12 * Math.max(1, price() * .7));
const EMI = { con: 'Visitantes da mata', tro: 'Proposta de troca', pre: 'Um presente da aldeia', pro: 'Queixa sobre as terras', ult: 'Ultimato', ali: 'Proposta de aliança', soc: 'Pedido de socorro', ref: 'Refugiados de guerra' };
// As aldeias tomam uma iniciativa a cada três a seis anos, somando todas: visitas, primeiros contatos e ataques
const vezAld = () => S.tick >= (S.aldN || 0) && !S.emi.some(e => !e.volta) && !S.feras.some(f => f.t === 'ataque'), fezAld = g => { S.aldN = S.tick + folgaT(12 + r2i(12)); if (g) S.aldG = S.tick + folgaT(18 + r2i(14)); };
const vezGrave = () => vezAld() && S.tick >= (S.aldG || 0); // assunto sério abre janela: no máximo um a cada quatro ou cinco anos
const quieta = e => e.t === 'con' || e.t === 'tro' || e.t === 'pre', ESPERA = 14; // visita comum não interrompe o jogo: espera na praça ou no portão e vai embora sem mágoa
function manda(a, t, ex = {}) { const p = route(a.i, S.center, 0, 8) || route(a.i, S.center, 0, 9); if (!p || p.length < 4) return false; S.emi.push({ id: S.nf = (S.nf || 0) + 1, al: a.id, t, p, g: 0, g0: 0, i: a.i, n: t === 'ref' ? 9 : t === 'ult' ? 6 : 3, ...ex }); a.eT = S.tick; return true; }
// Cidade cercada: quem chega para na entrada e pede licença. Alguns escondem armas
function ladoDe(i) { const dx = X(i) - X(S.center), dy = Y(i) - Y(S.center), v = Math.abs(dy) > Math.abs(dx) * .45 ? dy < 0 ? 'norte' : 'sul' : '', h = Math.abs(dx) > Math.abs(dy) * .45 ? dx < 0 ? 'oeste' : 'leste' : ''; return v && h ? (v === 'norte' ? 'nor' : 'su') + (h === 'oeste' ? 'doeste' : 'deste') : v || h; }
function barra(e, g1) {
  // b.hs: só pede licença quem encontra muro ou paliçada em volta da praça; vila aberta recebe direto na praça. S.visL deixa as visitas comuns passarem pelo portão sem perguntar
  if (!ENC || !dentro(S.center)) return false; for (let k = Math.floor(e.g) + 1; k <= Math.round(g1); k++) { const c = e.p[k], a = e.p[k - 1]; if (c === undefined || !(S.muro[c] || (dentro(c) && !dentro(a)))) continue; const al = aldId(e.al); if (!al) { e.fim = 1; return true; }
    if (muroFecha(c)) { const r = route(a, S.center, 0, 8) || route(a, S.center); if (r && r.length > 2) { e.p = [...e.p.slice(0, k), ...r.slice(1)]; e.g = k - 1; e.i = a; return true; } e.fech = 1; } // o muro mudou: procura o portão
    if (S.visL && quieta(e) && !e.fech) { e.ok = 1; return false; }
    e.g = k - 1; e.i = a; e.pede = 1; e.arm = rn2() < perigo(e, al) ? 1 : 0; e.sus = rn2() < (e.arm ? .35 + Math.min(.4, tropa() * .1) : .05) ? 1 : 0; fezAld(!quieta(e)); if (!quieta(e) || !S.visL) S.evt.push('port:' + e.id); return true; } return false;
}
const perigo = (e, a) => ['ref', 'ali', 'soc'].includes(e.t) || a.ali ? 0 : Math.min(.7, (a.rel <= -35 ? .5 : a.rel < -10 ? .28 : a.rel < 15 ? .09 : .01) * (a.per === 'guerreira' ? 1.5 : a.per === 'comerciante' ? .6 : 1) * (e.t === 'ult' ? 1.3 : 1));
function porta(id, k) { // ent: entra; des: entra sem armas; fora: conversa do lado de fora; nao: manda embora
  const e = S.emi.find(q => q.id === id), a = e && aldId(e.al); if (!a || !e.pede) { S.msg = 'Os visitantes já partiram.'; return ''; } if (e.fech && (k === 'ent' || k === 'des')) return 'O cerco não tem portão. Converse do lado de fora.'; const vai = (d, m, t = '') => { rel(a, d); S.msg = m; e.pede = 0; e.volta = 1; log(`${a.con ? a.n : 'Visitantes'}: ${m}`, t, e.i); return ''; };
  if (k === 'sem') { S.visL = 1; k = 'ent'; } if (k === 'ent') { e.pede = 0; e.ok = 1; rel(a, 2); S.msg = 'O portão se abre, e os visitantes seguem para a praça.'; return ''; }
  if (k === 'des') { if (e.arm) return vai(-3, 'Eles se recusam a mostrar o que trazem e vão embora. Parecia uma emboscada.', 'bom'); e.pede = 0; e.ok = 1; rel(a, -2); S.msg = 'Eles deixam arcos e facas com os guardas e entram.'; return ''; }
  if (k === 'fora') { e.pede = 0; e.fala = 1; e.fora = 1; e.arm = 0; rel(a, -1); encontra(a); S.msg = 'A conversa acontece do lado de fora.'; return ''; }
  if (e.t === 'ult') { e.pede = 0; e.fala = 1; return responde(id, 'nao'); } return vai(e.t === 'ref' ? -9 : -7, 'A cidade não abre o portão, e os visitantes vão embora ofendidos.', 'mau');
}
function emboscada(e, a) { // já dentro do cerco: ataque surpresa, sem muro no caminho
  e.fim = 1; encontra(a); rel(a, -20); a.com = 0; const h = list('casa').filter(q => dist(q.i, e.i) > 2.5).sort((p, q) => dist(p.i, e.i) - dist(q.i, e.i))[0], p = h && route(e.i, h.i, 0, 9); if (!p || p.length < 3) { log(`${a.n} revela as armas no meio da praça, mas os guardas reagem a tempo.`, 'mau', e.i); return; }
  S.feras.push({ id: S.nf = (S.nf || 0) + 1, t: 'ataque', p, k: 0, g: 0, i: e.i, al: a.id, n: e.n + 2 + r2i(3), surp: 1 }); log(`Emboscada! Os visitantes de ${a.n} tiram armas de baixo das mantas.`, 'mau', e.i); S.evt.push('ataque');
}
const VELEMI = 1.1;
function emissarios() { for (const e of S.emi) { const L = e.p.length - 1; e.g0 = e.g; if ((e.fala || e.pede) && quieta(e)) { e.w = (e.w || 0) + 1; if (e.w > ESPERA) { e.fala = e.pede = 0; e.volta = 1; } continue; } if (e.fala) continue; if (e.pede) { if (!S.evt.includes('port:' + e.id)) S.evt.push('port:' + e.id); continue; } if (e.volta) { e.g = Math.max(0, e.g - 1.2 * passoAg()); if (e.g <= 0) e.fim = 1; } else { const g1 = Math.min(L, e.g + VELEMI * passoAg()); if (!e.ok && barra(e, g1)) continue; e.g = g1; if (e.g >= L - 1) { const a = aldId(e.al); if (!a) { e.fim = 1; continue; } fezAld(!quieta(e)); if (e.arm && e.ok) { emboscada(e, a); continue; } e.fala = 1; e.w = 0; encontra(a); if (quieta(e) && S.visL) log(`${EMI[e.t]}: ${a.n} espera na praça para conversar.`, '', S.center); else S.evt.push('emi:' + e.id); } } e.i = e.p[Math.round(e.g)]; } if (S.emi.some(e => e.fim)) S.emi = S.emi.filter(e => !e.fim); }
function responde(id, k) {
  const e = S.emi.find(q => q.id === id), a = e && aldId(e.al); if (!a) { if (e) e.fim = 1; S.msg = 'Os visitantes já partiram.'; return ''; } const fim = (d, m, t = 'bom') => { rel(a, d); S.msg = m; log(`${a.n}: ${m}`, t, S.center); e.fala = 0; e.volta = 1; return ''; };
  if (k === 'sem') { S.visL = 1; S.msg = 'Combinado: as visitas comuns esperam na praça, com nome no mapa. Toque nelas para conversar.'; return ''; }
  if (e.t === 'con') { const r = contato(k === 'nao' ? 'seg' : k, a.id, 0); if (r) return r; e.fala = 0; e.volta = 1; return ''; }
  if (e.t === 'tro') {
    if (k === 'ace') { const r = paga(e.of.quer); if (r) return r; recebe(e.of.da); return fim(5, `Troca feita: chegam ${e.of.da[1]} ${nomeOf(e.of.da[0])}.`); }
    if (k === 'pec') { if (e.pec) return 'Eles já deram a última palavra.'; e.pec = 1; if (rn2() < (a.per === 'comerciante' ? .7 : .45)) { e.of.quer[1] = Math.max(1, Math.round(e.of.quer[1] * .72)); S.msg = 'Eles conversam entre si e baixam o pedido.'; } else { rel(a, -3); S.msg = 'Eles não gostam da pechincha e mantêm o preço.'; } return ''; }
    return fim(-1, 'Os visitantes voltam com as mercadorias.', '');
  }
  if (e.t === 'pre') { if (k === 'ret') { const r = paga(['con', presente()]); if (r) return r; recebe(e.of.da); return fim(13, 'Os dois lados trocam presentes e contam histórias até tarde.'); } recebe(e.of.da); return fim(4, `A cidade recebe ${e.of.da[1]} ${nomeOf(e.of.da[0])}.`); }
  if (e.t === 'pro') { if (k === 'ind') { const r = paga(['con', e.m]); if (r) return r; return fim(17, 'A cidade paga pelas terras tomadas. A aldeia aceita.'); } if (k === 'rec') { let n = 0; around(a.i, TERRA_AL, j => { if (dist(j, a.i) <= TERRA_AL && S.zone[j] && !S.b[j]) { S.zone[j] = 0; n++; } }); a.prom = S.tick + 16; a.promN = a.inv; return fim(12, `A cidade promete parar o avanço${n ? ` e retira a zona de ${n} lotes` : ''}. Se faltar à palavra, a aldeia não perdoa.`); } return fim(-14, 'Os visitantes saem em silêncio. A queixa fica.', 'mau'); }
  if (e.t === 'ult') { if (k === 'pag') { const r = paga(['con', e.m]); if (r) return r; a.medo = S.tick + 10; return fim(9, 'O pagamento acalma os guerreiros por um tempo.'); } if (k === 'neg') { if (rn2() < .45 + a.rel / 300 + (a.per === 'guerreira' ? -.1 : .1)) { a.medo = S.tick + 8; return fim(11, 'A conversa dura dois dias, e a guerra é evitada.'); } fim(-6, 'A conversa fracassa. Os guerreiros se preparam.', 'mau'); invasor('ataque', a); return ''; } fim(-12, 'A cidade recusa o ultimato. Os guerreiros se preparam.', 'mau'); invasor('ataque', a); return ''; }
  if (e.t === 'ali') { if (k === 'ace') { alia(a); return fim(14, `${a.n} e a cidade agora se defendem juntas.`, 'marco'); } return k === 'adi' ? fim(-2, 'A aldeia aceita esperar.', '') : fim(-11, 'A recusa ofende os visitantes.', 'mau'); }
  if (e.t === 'soc') { const g = guerraDe(a.id); if (k === 'hom') { if (tropa() < 1) return 'Falta tropa: construa casa da guarda, fortaleza ou quartel.'; const r = paga(['con', e.m]); if (r) return r; if (g) { g.aj = a.id; const v = rival(g, a.id); if (v) rel(v, -22); } return fim(18, 'Homens da cidade partem para lutar ao lado da aldeia.'); } if (k === 'ali') { const r = paga(['ali', e.c]); if (r) return r; return fim(9, 'Mantimentos seguem para a aldeia em guerra.'); } if (a.ali && a.rel < 45) a.ali = 0; return fim(-14, a.ali ? 'A aliada volta sem ajuda e se ressente.' : 'A aldeia volta sem ajuda. A confiança se rompe.', 'mau'); }
  if (e.t === 'ref') { if (k === 'ace') { S.disp += 3; S.est.ali = Math.max(0, (S.est.ali || 0) - 10); bump(-.5); e.volta = 0; fim(15, 'As famílias são acolhidas e passam a viver na cidade.'); e.fim = 1; return ''; } return fim(-9, 'As famílias seguem adiante, sem abrigo.', 'mau'); } return '';
}
function alia(a) { a.ali = S.tick || 1; for (const b of S.ald) if (b !== a && rixa(a, b) < -40) { rel(b, -10); if (b.con) log(`${b.n}, rival de ${a.n}, desconfia da aliança.`, '', b.i); } for (const j of [a.i]) revela(j, 14); }
// Ações do governo com uma aldeia conhecida, além de presentes, trocas e tratado
const DIPL = { ava: 10, gui: 15, ali: 60, ame: 20, paz: 40 }, diplQuote = k => ({ m: Math.round(DIPL[k] * Math.max(1, price() * .8)) });
function diplFalta(k, a) {
  if (k === 'ava') return a.rel < -20 ? 'A aldeia não quer conversa agora.' : ''; if (k === 'gui') return a.rel < 15 ? 'Ninguém guia estranhos em quem não confia.' : a.guia ? 'Os guias já mostraram o que conhecem.' : '';
  if (k === 'ali') return a.ali ? 'Vocês já são aliados.' : a.rel < 45 ? 'A relação precisa ser de amizade.' : !a.com && !a.trt ? 'Antes, firme trocas ou um tratado.' : ''; if (k === 'ame') return tropa() < 2 ? 'Exige quartel, castelo-fortaleza ou duas casas da guarda.' : a.ali ? 'É uma aldeia aliada.' : '';
  if (k === 'paz') { const g = guerraDe(a.id), b = g && rival(g, a.id); return !b ? 'A aldeia está em paz.' : !b.con ? 'A cidade ainda não conhece o outro lado.' : a.rel < 0 || b.rel < 0 ? 'Os dois lados precisam confiar na cidade.' : ''; } return '';
}
function diplomacia(k, id) {
  const a = aldId(id); if (!a) return 'Esta aldeia já partiu.'; const f = diplFalta(k, a); if (f) return f; if (S.tick - a.t < 2) return 'Uma visita recente ainda está sendo discutida na aldeia. Espere alguns meses.'; const e = pay(diplQuote(k)); if (e) return e; a.t = S.tick;
  if (k === 'ava') { const q = { id: S.nf = (S.nf || 0) + 1, al: a.id, t: 'tro', p: [a.i, a.i], g: 0, g0: 0, i: a.i, n: 0, fala: 1, of: oferta(a) }; S.emi.push(q); S.evt.push('emi:' + q.id); }
  if (k === 'gui') { a.guia = 1; rel(a, 3); let n = revela(a.i, 19); const o = S.ald.filter(b => b !== a && !b.con).sort((p, q) => dist(p.i, a.i) - dist(q.i, a.i))[0]; if (o) n += revela(o.i, 7); achaPerto(null); log(`Guias de ${a.n} mostram caminhos novos: ${n} quadras no mapa.`, 'bom', a.i); }
  if (k === 'ali') { alia(a); rel(a, 12); log(`Aliança com ${a.n}: quem atacar um enfrenta os dois.`, 'marco', a.i); marcos(); }
  if (k === 'ame') { for (const b of S.ald) if (b !== a && b.con) rel(b, -7); if (rn2() < Math.min(.85, .25 + tropa() * .09 - (a.per === 'guerreira' ? .2 : 0))) { rel(a, -24); a.medo = S.tick + 16; const o = [a.of, 25 + r2i(25)]; recebe(o); a.com = 0; log(`${a.n} cede à ameaça e entrega ${o[1]} ${nomeOf(o[0])}. O rancor cresce.`, 'mau', a.i); } else { rel(a, -34); log(`${a.n} não se curva à ameaça.`, 'mau', a.i); invasor('ataque', a); } bump(-1.5); }
  if (k === 'paz') { const g = guerraDe(a.id), b = rival(g, a.id); if (rn2() < .5 + (a.rel + b.rel) / 400) { acabaGuerra(g, 0); rel(a, 13); rel(b, 13); bump(2); log(`A cidade reúne ${a.n} e ${b.n}, e as duas fazem as pazes.`, 'marco', a.i); marcos(); } else { rel(a, -2); rel(b, -2); log(`${a.n} e ${b.n} se sentam para conversar, mas a guerra segue.`, '', a.i); } } return '';
}
// ---------- Conflitos entre aldeias: rixas crescem, bandos marcham, alguém pede ajuda, e um dia acaba ----------
function acabaGuerra(g, v) { S.gue = S.gue.filter(q => q !== g); S.ban = S.ban.filter(b => !b.g || b.g !== g.id || (b.volta = 1)); S.rix[par(g.a, g.b)] = v ? -25 : 15; }
function bandos() { for (const b of S.ban) { b.g0 = b.gg; if (b.luta > 0) b.luta--; else if (b.volta) { b.gg -= 1.1 * passoAg(); if (b.gg <= 0) b.fim = 1; } else { b.gg = Math.min(b.p.length - 1, b.gg + .8 * passoAg()); if (b.gg >= b.p.length - 2) batalha(b); } b.i = b.p[Math.max(0, Math.round(b.gg))]; } if (S.ban.some(b => b.fim)) S.ban = S.ban.filter(b => !b.fim); }
function batalha(b) {
  b.volta = 1; const a = aldId(b.de), d = aldId(b.al), g = S.gue.find(q => q.id === b.g); if (!a || !d || !g) return; const gd = guerreiros(d); const fa = b.n * (a.per === 'guerreira' ? 1.35 : 1) * (g.aj === a.id ? 1.6 : 1) * (.6 + rn2() * .8), fd = gd * .6 * (d.per === 'guerreira' ? 1.35 : 1) * (g.aj === d.id ? 1.6 : 1) * (.7 + rn2() * .8), v = fa > fd, pd = Math.round(2 + (v ? .07 : .03) * d.p), pa = Math.round(1 + b.n * (v ? .2 : .5));
  d.p = Math.max(8, d.p - pd); a.p = Math.max(8, a.p - pa); b.n = Math.max(2, b.n - pa); b.luta = 6; g.f += v === (g.a === a.id) ? 1 : -1; if (a.con || d.con) log(`${a.con ? a.n : 'Uma aldeia distante'} ataca ${d.con ? d.n : 'outra aldeia'}${v ? ' e vence' : ', mas é repelida'}.`, 'mau', d.i);
  if (v && d.con && S.fund && dist(d.i, S.center) < 70 && d.rel > -20 && rn2() < .4 && vezGrave() && manda(d, 'ref')) fezAld(1); if (Math.abs(g.f) >= 3 || d.p < 40) { const [w, l] = (g.f > 0) === (g.a === a.id) ? [a, d] : [d, a]; acabaGuerra(g, 1); if (l.p < 55 && S.ald.length > 2) { l.foi = 1; w.p += Math.round(l.p * .5); around(l.i, 1, j => { S.al[j] = 0; }); if (l.con || w.con) log(`${l.n} abandona suas terras. Parte das famílias se junta a ${w.n}.`, 'mau', l.i); } else if (w.con || l.con) log(`${w.n} vence a guerra contra ${l.n}.`, '', w.i); }
}
function povos() { // a cada trimestre
  for (const b of Object.values(S.B)) if (!b.vi) { b.vi = 1; revela(b.i, VISTA + (b.k === 'torre' ? 7 : 0)); } if (S.fund) achaPerto(null);
  const A = S.ald; for (let i = 0; i < A.length; i++) for (let j = i + 1; j < A.length; j++) { const a = A[i], b = A[j], k = par(a.id, b.id); S.rix[k] = Math.max(-100, Math.min(100, rixa(a, b) + (rn2() - .52) * 7)); if (S.tick > 8 && S.rix[k] < -52 && dist(a.i, b.i) < 90 && !guerraDe(a.id) && !guerraDe(b.id) && S.gue.length < 2 && rn2() < .016) { S.gue.push({ id: S.nf = (S.nf || 0) + 1, a: a.id, b: b.id, t: S.tick, f: 0 }); if (a.con || b.con) log(`Guerra entre ${a.con ? a.n : 'uma aldeia desconhecida'} e ${b.con ? b.n : 'uma aldeia desconhecida'}.`, 'mau', (a.con ? a : b).i); } }
  for (const g of S.gue.slice()) { const a = aldId(g.a), b = aldId(g.b); if (!a || !b) { acabaGuerra(g, 1); continue; } if (S.tick - g.t > 16) { acabaGuerra(g, 0); if (a.con || b.con) log(`${a.n} e ${b.n}, cansadas da guerra, fazem as pazes.`, 'bom', a.i); continue; } if (!S.ban.some(q => q.g === g.id) && rn2() < .5) { const [de, al] = rn2() < .5 ? [a, b] : [b, a], p = route(de.i, al.i, 0, 10); if (p && p.length > 4) S.ban.push({ id: S.nf = (S.nf || 0) + 1, g: g.id, de: de.id, al: al.id, p, gg: 0, g0: 0, i: de.i, n: Math.max(4, Math.round(guerreiros(de) * .6)) }); } }
  S.ald = S.ald.filter(a => !a.foi); if (!S.fund || S.tick < 4) return;
  for (const a of S.ald) { if (a.rel < 45) a.rel += .4 * nLoc('pedra'); if (a.p < ALDMAX && !guerraDe(a.id)) a.p += a.p * .004; if (a.ali && a.rel < 10) { a.ali = 0; log(`${a.n} rompe a aliança.`, 'mau', a.i); } if (a.prom) { if (a.inv > a.promN + 3) { a.prom = 0; rel(a, -26); log(`A cidade quebra a promessa feita a ${a.n}.`, 'mau', a.i); } else if (S.tick > a.prom) { a.prom = 0; rel(a, 8); log(`A cidade cumpriu a palavra dada a ${a.n}.`, 'bom', a.i); } } }
  if (S.emi.length || !vezAld()) return; const gv = vezGrave(), l = S.ald.filter(a => S.tick - (a.eT || 0) > 7 && dist(a.i, S.center) < 95).sort((a, b) => dist(a.i, S.center) - dist(b.i, S.center));
  for (const a of l) { const d = dist(a.i, S.center); if (!a.con) { if (d < 62 && rn2() < .035 + (S.pop > 120 ? .03 : 0)) { manda(a, 'con'); return; } continue; }
    const r = rn2(), k = Math.max(1, price() * .8), g = guerraDe(a.id); if (gv && g && !g.pediu && (a.ali || a.rel > 25) && r < .5) { g.pediu = 1; manda(a, 'soc', { m: Math.round(30 * k), c: Math.round(18 * Math.min(5, Math.max(1, S.pop / 150))) }); return; }
    if (gv && a.inv > 5 && a.rel <= -22 && !(a.medo > S.tick) && r < .16) { manda(a, 'ult', { m: Math.round((25 + a.inv) * k) }); return; } if (gv && a.inv > 4 && a.rel > -35 && !a.prom && r < .13) { manda(a, 'pro', { m: Math.round((18 + a.inv * .8) * k) }); return; }
    if (gv && a.rel >= 55 && !a.ali && (a.com || a.trt) && r < .07) { manda(a, 'ali'); return; } if (a.rel >= 30 && r < .1) { manda(a, 'pre', { of: { da: [a.of, 12 + r2i(16)] } }); return; } if (a.rel > -15 && r > (a.per === 'comerciante' ? .86 : .93)) { manda(a, 'tro', { of: oferta(a) }); return; } }
}
function migraMundo() { migraAld(); migraTerra(); // partidas de antes do mapa a descobrir: o que a cidade alcança já é conhecido
  if (!S.des) { iniciaMundo(); S.des.fill(W > 64 ? 0 : 1); if (S.fund) revela(S.center, 34); for (const b of Object.values(S.B)) { b.vi = 1; revela(b.i, hash(b.id, 5) < .3 || b.c ? 22 : 10); } for (const a of S.ald) { a.con = 1; revela(a.i, 6); } for (const o of S.loc) if (S.des[o.i]) o.a = year(); }
  for (const k of ['exr', 'loc', 'emi', 'ban', 'gue']) S[k] = S[k] || []; if (!S.bal) baleias(); if (!S.recB) desceMinas(); if (!S.fazV) S.fazV = 'antiga'; S.rix = S.rix || {}; S.exN = S.exN || 0; S.ald.forEach(tracos);
}
// ---------- Parceiros de fora: povos inventados, moldados nos que passaram por aqui. Compram, vendem, brigam entre si e podem fazer guerra ----------
const PARC = {
  norte: { n: 'Mercadores do norte', de: 1503, quer: ['pau', 'acu', 'caf', 'mad'], traz: ['tec', 'fer'], riv: 'ilhas', cor: ['#e0692a', '#1f4fa3'], d: 'Bons navios, pouca paciência com proibições.' },
  sul: { n: 'Vizinhos do sul', de: 1560, quer: ['acu', 'ali', 'mad', 'tec'], traz: ['our', 'fer'], riv: 'norte', cor: ['#c8301c', '#e8b93a'], terra: 1, d: 'Gado, prata e fronteira em disputa.' },
  ilhas: { n: 'Reino das ilhas', de: 1650, quer: ['acu', 'our', 'caf', 'mad'], traz: ['tec', 'fer', 'car', 'aco'], riv: 'norte', cor: ['#1f4590', '#f6f0e0'], d: 'Panos baratos, máquinas e canhões.' },
  planicie: { n: 'República das planícies', de: 1810, quer: ['caf', 'acu', 'mad'], traz: ['ali', 'que', 'aco'], riv: 'ilhas', cor: ['#f6f0e0', '#c8301c'], d: 'Compra café como ninguém.' },
  oriente: { n: 'Portos do oriente', de: 1880, quer: ['caf', 'ali', 'fer', 'ped'], traz: ['tec', 'aco'], riv: 'planicie', cor: ['#f2c230', '#3c8a5a'], gente: 1, d: 'Traz famílias de lavradores e, mais tarde, quase tudo o que se fabrica.' }
};
const parc = k => (S.parc || []).find(p => p.k === k), temG = k => !COLON[k] || (k === 'caf' ? year() >= 1800 : COLONIA() || S.est.acu > 1 || ativos('fazenda').some(b => b.cul === 'acu')), emGuerra = p => (p.gue || 0) > S.tick, proibido = () => year() < 1808;
const relP = (p, d) => { if (p) p.r = Math.max(0, Math.min(100, p.r + d)); }, saida = () => saidas().length > 0 || (year() < 1700 && temMar());
const pxP = k => (COLON[k] ? pxCol(k) : COM[k].px * (S.px[k] || 1) * .8 * (1 + price() * .1)), cargaP = () => 18 + 22 * saidas().length + 14 * ativos('estaleiro').length;
function negocia(p, nau) { // um navio ou uma tropa de mulas do parceiro chega
  const P = PARC[p.k], C = cargaP(); let cb = C, v = 0; const l = []; for (const k of P.quer) { if (!temG(k)) continue; const e = Math.floor((S.est[k] || 0) - armazem(k) * (COLON[k] ? .02 : .35)), q = Math.min(cb, e); if (q < 1) continue; cb -= q; S.est[k] -= q; v += q * pxP(k); l.push(`${q} de ${COM[k].n.toLowerCase()}`); }
  const t = []; for (const k of P.traz) { if (k === 'que' && year() < 1865 || k === 'aco' && year() < 1870 || k === 'car' && year() < 1815) continue; const q = Math.min(Math.floor(4 + C * .1), Math.floor(armazem(k) - (S.est[k] || 0))), c = q * pxP(k) * .7; if (q < 1 || c > v * .6 + 4) continue; v -= c; S.est[k] = (S.est[k] || 0) + q; t.push(COM[k].n.toLowerCase()); }
  v = Math.round(v); S.money += v; p.ult = { t: S.tick, v, l, tz: t }; p.vis = (p.vis || 0) + 1; p.tot = (p.tot || 0) + v; if (nau && year() >= 1808 && year() < 1975) p.ult.g = desembarca(Math.round(gentePorNavio() * (P.gente ? .6 : .22)), nau.i); else if (P.gente && year() < 1960) S.acc += 2 * folego(); /* b.hs: chegada.js */ relP(p, l.length ? 1.6 : .4); const riv = parc(P.riv); if (riv && l.length) relP(riv, -.8);
  if (p.vis === 1) log(`${P.n} fazem a primeira troca com a cidade${l.length ? `: levam ${l.join(' e ')}` : ''}.`.replace('Reino das ilhas fazem', 'O Reino das ilhas faz').replace('República das planícies fazem', 'A República das planícies faz'), 'marco', S.center);
  if (proibido() && v > 20 && rn2() < .1) { const m = Math.round(Math.min(S.money * .12, v * 2.2)); if (m > 0) { S.money -= m; log(`O fiscal do governo descobre a troca com estrangeiros: multa de ${m} contos.`, 'mau', S.center); } }
}
function parceiros() { // a cada trimestre
  if (!S.fund) return; S.parc = S.parc || []; const y = year(); for (const k in PARC) if (y >= PARC[k].de && !parc(k)) S.parc.push({ k, r: 38 + r2i(18), on: 0, prox: S.tick + 2 + r2i(6) });
  for (const p of S.parc) { const P = PARC[p.k]; p.r += (45 - p.r) * .012; if (emGuerra(p)) { if (p.gue - S.tick === 1) { p.gue = 0; p.r = Math.max(p.r, 30); log(`A guerra com ${oP(p.k)} acaba por cansaço.`, 'marco', S.center); } continue; }
    if (p.on && saida() && S.tick >= (p.prox || 0) && !S.ocup) { p.prox = S.tick + 3 + r2i(3); if (temMar() && !P.terra) { const n = chegaNau('merc'); if (n) n.q = p.k; else negocia(p); } else negocia(p); }
    const cob = Math.min(.004, ((S.est.our || 0) + (S.est.acu || 0) + Math.max(0, S.money) / 40) / 60000) * (defMar() < 9 ? 1.6 : .7); if (y >= 1550 && y < 1945 && S.pop > 150 && !S.ocup && !S.parc.some(emGuerra) && S.tick - (S.gueT ?? -99) > 60 && rn2() < Math.max(0, (24 - p.r) / 24) * .05 + cob) { declara(p); }
  }
}
const oP = k => ({ norte: 'os mercadores do norte', sul: 'os vizinhos do sul', ilhas: 'o Reino das ilhas', planicie: 'a República das planícies', oriente: 'os Portos do oriente' }[k] || 'os rebeldes');
function declara(p) { p.gue = S.tick + 14; p.r = Math.min(p.r, 15); S.gueT = S.tick; S.inv.push({ q: p.k, t: S.tick + 3 + r2i(4) }); if (rn2() < .4) S.inv.push({ q: p.k, t: S.tick + 9 + r2i(3) }); log(`Guerra: ${oP(p.k)} se voltam contra a cidade.`.replace(/(ilhas|planícies) se voltam/, '$1 se volta'), 'mau', S.center); S.evt.push('gue:' + p.k); }
const pazQuote = p => Math.round((60 + Math.min(500, S.pop * .08)) * price() / 5) * 5;
function guerra(k, o) { // 0 paz comprada, 1 preparar, 2 esperar
  const p = parc(k); if (!p || !emGuerra(p)) return ''; if (o === 0) { const c = pazQuote(p); if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos.`; S.money -= c; p.gue = 0; p.r = 34; S.inv = S.inv.filter(q => q.q !== k); bump(-2); log(`Paz assinada com ${oP(k)}, a peso de ouro.`, 'marco', S.center); }
  if (o === 1) { const c = Math.round(70 * price() / 5) * 5; if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos.`; S.money -= c; liga('vigia', 4); for (const b of Object.keys(BASE).flatMap(ativos)) { delete b.sd; delete b.rc; } bump(1); log('A cidade se prepara para a guerra: pólvora, trincheiras e quartéis completos.', '', S.center); } return '';
}
function parceria(k) { const p = parc(k); if (!p) return 'Este povo ainda não chegou por aqui.'; if (emGuerra(p)) return 'Não há comércio em tempo de guerra.'; if (!p.on && p.r < 15) return 'Eles não querem conversa com a cidade.'; if (!p.on && !saida()) return 'Falta um porto, uma estação ou um porto fluvial.'; p.on = p.on ? 0 : 1; if (p.on) p.prox = S.tick + 1; else relP(p, -4); return ''; }
const presenteP = () => Math.round(35 * price() / 5) * 5;
function agrada(k) { const p = parc(k), c = presenteP(); if (!p) return ''; if (S.tick - (p.pre ?? -99) < 4) return 'Um presente por ano basta.'; if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos.`; S.money -= c; p.pre = S.tick; relP(p, emGuerra(p) ? 4 : 11); return ''; }
// ---------- Exércitos e bandos: chegam pela estrada ou desembarcam. Na cidade, um combate pode acabar em saque ou em ocupação ----------
const FORCAS = {
  bando: { n: () => year() < 1800 ? 'Salteadores' : year() < 1900 ? 'Bandoleiros' : 'Cangaceiros', d: 'Querem dinheiro, comida e o que puderem carregar.', c: ['#8a6a3a', '#5b4632', '#c9a860'] },
  reb: { n: () => 'Tropa rebelde', d: 'Querem que a cidade passe para o lado deles.', toma: 1, c: ['#9c6a3a', '#e6d9b4', '#f0e4c4'] },
  gov: { n: () => 'Tropa do governo', d: 'Vêm punir a cidade que apoiou a rebelião.', toma: 1, c: ['#2c56a8', '#f0e8d4', '#24344f'] },
  mult: { n: () => 'Gente armada da estrada', d: 'Famílias expulsas voltam armadas, com fome e raiva.', c: ['#cbb98a', '#6b5a3a', '#d9c79a'] },
  est: { n: f => 'Exército ' + ({ norte: 'dos mercadores do norte', sul: 'dos vizinhos do sul', ilhas: 'do Reino das ilhas', planicie: 'da República das planícies', oriente: 'dos Portos do oriente' }[f.de] || 'estrangeiro'), d: 'Vêm tomar a cidade.', toma: 1, c: ['#c8301c', '#f0e8d8', '#2b2b30'] }
};
const eForca = f => f.t === 'forca', feraN = f => eForca(f) ? FORCAS[f.q].n(f) : FERA[f.t].n, feraD = f => eForca(f) ? FORCAS[f.q].d : FERA[f.t].d, corF = f => f.q === 'est' && PARC[f.de] ? [PARC[f.de].cor[0], '#efe8d8', PARC[f.de].cor[1]] : FORCAS[f.q].c;
const tamForca = m => Math.round(Math.max(8, Math.min(95, 9 + S.pop / 55)) * m * (.85 + rn2() * .3) * (dif().des > 1 ? 1.15 : 1));
function investe(q, n, o = {}) { // de: povo; mar: célula de onde o navio desembarca
  const cs = list('casa'); if (!cs.length) return null; const alvo = q === 'bando' || q === 'mult' ? cs.slice().sort((a, b) => dist(b.i, S.center) - dist(a.i, S.center))[r2i(Math.min(8, cs.length))].i : S.center; let p = null;
  if (o.mar >= 0) { const l = []; around(o.mar, 13, j => { if (S.ter[j] === T.CHAO && !S.b[j]) l.push(j); }); l.sort((a, b) => dist(a, o.mar) - dist(b, o.mar)); for (const j of l.slice(0, 40)) { p = route(j, alvo, 0, 9); if (p && p.length > 4) break; } }
  for (let k = 0; k < 160 && !(p && p.length > 4); k++) { const a = rn2() * 6.283, d = 30 + rn2() * 26, x = Math.round(X(S.center) + Math.cos(a) * d), y = Math.round(Y(S.center) + Math.sin(a) * d); if (!inside(x, y)) continue; const i = I(x, y); if (S.ter[i] !== T.CHAO || S.b[i] || S.al[i] || dentro(i)) continue; p = route(i, alvo, 0, 9); if (p && p.length > 130) p = null; }
  if (!p || p.length < 4) return null; const f = { id: S.nf = (S.nf || 0) + 1, t: 'forca', q, de: o.de || '', p, k: 0, g: 0, i: p[0], al: 0, n, n0: n }; S.feras.push(f); revela(p[0], 6); log(`${feraN(f)}: ${n} homens marcham para a cidade.`, 'mau', p[0]); S.evt.push('ataque'); return f;
}
function tomaCidade(f, casas, rocas) { // a força chegou ao alvo
  const F = FORCAS[f.q], v = Math.round(Math.max(0, S.money) * (F.toma ? .18 : .15)), q = casas.slice(0, 1 + r2i(Math.max(1, Math.min(4, Math.ceil(f.n / 12))))); S.money -= v; for (const k of ['ali', 'our', 'tec', 'acu', 'caf']) if (S.est[k]) S.est[k] *= .7; let m = 0; for (const h of q) { m += matar(h, .2); perde(h); } rocas.slice(0, 3).forEach(kill);
  if (F.toma && f.n > f.n0 * .55) { S.ocup = { q: f.q, de: f.de, n: Math.round(f.n), t: S.tick, ate: S.tick + 10 + r2i(12) }; bump(-9); log(`${feraN(f)}: a cidade é ocupada. ${v} contos levados do tesouro.`, 'mau', S.center); if (S.anais) S.anais.push([year(), 'A cidade é ocupada por tropas de fora.', 1]); S.evt.push('ocup'); f.fim = 1; }
  else { bump(-6); log(`${feraN(f)} saqueiam a borda da cidade: ${v} contos, ${q.length} ${q.length === 1 ? 'casa queimada' : 'casas queimadas'} e ${Math.max(0, Math.round(m))} mortos.`, 'mau', f.i); } needs();
}
const soldados = () => Math.round(Object.keys(BASE).flatMap(ativos).reduce((a, b) => a + homens(b), 0)), chanceRet = () => { const t = soldados() + Math.min(40, S.pop / 90) * (S.support > 40 ? 1 : .5); return S.ocup ? Math.max(.05, Math.min(.95, t / (t + S.ocup.n * 1.1))) : 0; };
const quemOc = () => S.ocup ? S.ocup.q === 'est' ? oP(S.ocup.de) : S.ocup.q === 'gov' ? 'a tropa do governo' : 'os rebeldes' : '';
function retoma() { if (!S.ocup) return ''; if (S.tick - (S.ocup.tt ?? -9) < 3) return 'O povo ainda junta forças. Espere alguns meses.'; S.ocup.tt = S.tick; if (rn2() < chanceRet()) { log('A cidade se levanta e expulsa os ocupantes. Os sinos tocam o dia inteiro.', 'marco', S.center); liberta(1); return ''; } const hs = list('casa').slice(0, 30); hs.forEach(h => { h.p = Math.max(1, h.p * .97); }); S.ocup.n = Math.round(S.ocup.n * .8); bump(-4); log('O levante contra a ocupação fracassa, mas eles também perdem gente.', 'mau', S.center); return ''; }
function liberta(v) { const p = parc(S.ocup.de); if (p) { p.gue = 0; p.r = 30; } S.inv = S.inv.filter(q => q.q !== S.ocup.de); S.ocup = null; bump(v ? 12 : 6); needs(); economy(); }
function invasoes() { // o que foi marcado para acontecer
  if (S.ocup && S.tick >= S.ocup.ate) { log('Um tratado põe fim à ocupação. A bandeira da cidade volta ao mastro.', 'marco', S.center); liberta(0); }
  const l = S.inv.filter(q => q.t <= S.tick); if (!l.length) return; S.inv = S.inv.filter(q => q.t > S.tick); for (const q of l) { if (S.ocup) continue; if (PARC[q.q]) { const p = parc(q.q); if (!p || !emGuerra(p)) continue; const n = tamForca(1.05); if (temMar() && !(PARC[q.q].terra && rn2() < .6)) { const s = chegaNau('esquadra', n); if (s) { s.q = q.q; continue; } } investe('est', n, { de: q.q }); } else investe(q.q, tamForca(q.m || .7)); }
}
function vidaMar() { // fortes atiram nos navios inimigos que se aproximam
  const cs = [...ativos('fortemar'), ...ativos('barra'), ...ativos('bateria')]; for (const n of S.naus) { n.tiro = 0; if (!n.f || n.ok || n.volta) continue; for (const b of cs) if (dist(b.i, n.i) <= alc(b) + 6) { n.tiro = b.id; n.f = Math.max(2, n.f - (b.k === 'barra' ? (b.m ? 5 : 3) : b.k === 'fortemar' ? 1.6 : .7) * (n.t === 'esquadra' ? 1 : .22) * .25 * passoAg() * podeF(b)); } } // b.hs: forte avariado ou sem gente atira menos
}
// ---------- O dia a dia: situações que nascem do estado da cidade. A última opção é o que ocorre se ninguém decidir, e nunca custa ----------
function levanta(t, f = 72) { let g = opo(t); if (!g) { g = { t, f: 0, m: 0, a: 0, at: -9, es: 0, i: S.center, lid: LID[0][r2i(12)] + ' ' + LID[1][r2i(10)] }; S.opo.push(g); } g.f = Math.max(g.f, f); g.m = Math.min(.6, g.m + .15); g.es = g.f >= REV ? 3 : 2; g.i = S.center; }
const acalma = (t, d) => { const g = opo(t); if (g) { g.f = Math.max(0, g.f - d); g.m *= .5; if (g.f < PROT) g.es = Math.min(g.es, 1); } }, alguem = () => { const l = (S.parc || []).filter(p => !emGuerra(p)); return l.length ? l[r2i(l.length)] : null; };
const SIT = {
  imposto: { cd: 14, w: () => (S.tax.casa === 2 ? 1 : 0) + (S.tax.com === 2 ? 1 : 0) + (S.money > 3000 * price() ? .4 : 0), n: 'Motim do imposto', p: () => 'O cobrador foi posto para correr, e a papelada dele virou fogueira na praça.', v: () => levanta(S.tax.com === 2 ? 'comercio' : 'donos'), o: [['Baixar o imposto', 'A praça esvazia no mesmo dia.', 0, () => { S.tax.casa = Math.max(0, S.tax.casa - 1); S.tax.com = Math.max(0, S.tax.com - 1); acalma('comercio', 50); acalma('donos', 50); bump(4); }], ['Perdoar as dívidas atrasadas', 'Custa caro e acalma quase todos.', 45, () => { acalma('comercio', 30); acalma('donos', 30); bump(2); }], ['Esperar a raiva passar', 'O protesto segue na rua.', 0, () => { bump(-2); }]] },
  fome: { cd: 10, w: () => S.ali < .97 ? 2.5 : (S.est.ali || 0) < S.pop * .12 ? 1 : S.seca ? .8 : 0, n: 'Panela vazia', p: () => year() < 1850 ? 'O preço da farinha dobrou em um mês. Mulheres batem panela na porta de quem tem estoque.' : 'O preço da comida dispara, e há fila antes do sol nascer.', o: [['Abrir o armazém', 'Metade da comida guardada vai para o povo.', 0, () => { S.est.ali = (S.est.ali || 0) * .5; bump(6); }], ['Tabelar os preços', 'O povo gosta. Os comerciantes, não.', 0, () => { bump(3); levanta('comercio', 45); }], ['Deixar o mercado se ajeitar', 'Alguns armazéns são arrombados.', 0, () => { bump(-5); const l = list('venda'); if (l.length > 5) kill(l[r2i(l.length)]); }]] },
  passagem: { cd: 12, w: () => tem('bondes') || tem('terminal') || tem('metro') ? .9 - .35 * plt('passe') : 0, n: 'A passagem subiu', p: () => `Por algumas moedas a mais, a multidão ${year() < 1955 ? 'vira bondes' : 'pula catracas'} e fecha a avenida.`, v: () => levanta('operarios', 66), o: [['Voltar ao preço antigo', 'O tesouro cobre a diferença.', 60, () => { acalma('operarios', 45); bump(5); }], ['Criar passe para estudante e operário', 'Custa menos, e divide o protesto.', 28, () => { acalma('operarios', 25); bump(2); }], ['Manter o aumento', 'Rende um pouco, e a rua ferve.', 0, () => { S.money += Math.round(30 * price()); bump(-5); }]] },
  sanitaria: { de: 1840, ate: 1960, cd: 18, w: () => (S.leis.vacina ? 1.6 : 0) + (S.leis.sanitario ? .5 : 0) + (S.epi ? .5 : 0), n: 'Não entrem na minha casa', p: () => 'Fiscais da saúde são recebidos com pedras. Ninguém explicou direito o que eles vieram fazer.', v: () => levanta('moradores', 70), o: [['Explicar de porta em porta', 'Médicos conversam com cada família.', 38, () => { acalma('moradores', 50); bump(4); }], ['Suspender a lei por um tempo', 'A rua se acalma. A doença agradece.', 0, () => { delete S.leis.vacina; acalma('moradores', 60); }], ['Seguir com a força da lei', 'Cumpre-se a lei, e fica o rancor.', 0, () => { bump(-5); }]] },
  greve: { de: 1850, cd: 11, w: () => list('fabrica').length >= 3 ? 1.6 - (S.need.saude ?? .6) - .3 * plt('tecnico') : 0, n: 'As máquinas pararam', p: () => 'Os operários cruzam os braços: jornada longa, salário curto e bairro sem esgoto.', v: () => levanta('operarios', 74), o: [['Mediar um acordo', 'Os patrões cedem um pouco, a cidade paga outro tanto.', 55, () => { acalma('operarios', 45); bump(4); }], ['Prometer obras no bairro', 'Funciona se você cumprir.', 0, () => { acalma('operarios', 20); bump(1); }], ['Não é assunto do governo', 'As fábricas ficam paradas por meses.', 0, () => { bump(-3); }]] },
  disputa: { de: 1535, ate: 1935, cd: 18, w: () => list('roca').length > 8 && list('venda').length > 2 ? .9 : 0, n: 'Quem planta contra quem vende', p: () => 'Os donos das lavouras devem aos comerciantes, e os comerciantes querem mandar na Câmara.', o: [['Ficar com quem planta', 'Dívidas adiadas: mais comida, comércio irritado.', 0, () => { S.est.ali = Math.min(armazem('ali'), (S.est.ali || 0) + S.pop * .3); levanta('comercio', 50); bump(1); }], ['Ficar com quem vende', 'O comércio paga adiantado.', 0, () => { S.money += Math.round(45 * price()); bump(-3); }], ['Mandar que se entendam', 'A briga azeda a cidade por um tempo.', 0, () => { bump(-3); }]] },
  semtrabalho: { de: 1880, cd: 10, w: () => S.soc && S.pop > 500 && S.soc.emp < .8 ? 1.4 * (1 - S.soc.emp) + .5 : 0, n: 'Uma vaga, trezentas pessoas', p: () => 'A fila dá a volta no quarteirão antes de amanhecer. Só há trabalho para um.', o: [['Abrir frentes de trabalho', 'A cidade contrata para obras por três anos.', 90, () => { liga('frente', 3); bump(4); }], ['Pagar cursos de ofício', 'Demora, mas o que se aprende fica.', 45, () => { liga('curso', 5); bump(2); }], ['Esperar a economia melhorar', 'Sem salário, sobra o que o crime oferece.', 0, () => { bump(-3); if (S.soc) S.soc.cri = ate01(S.soc.cri + .05); }]] },
  carga: { de: 1560, cd: 11, w: () => S.soc && S.pop > 150 && saidas().length ? S.soc.con * 2.2 : 0, n: 'Caixas sem selo', p: () => 'Descarregadas de noite, sem nota nem dono. O vigia conta cinquenta e espera a sua ordem.', o: [['Apreender tudo', 'A mercadoria vai para o armazém. Os donos não vão gostar.', 0, () => { S.est.tec = Math.min(armazem('tec'), (S.est.tec || 0) + 14); S.est.fer = Math.min(armazem('fer'), (S.est.fer || 0) + 8); liga('fiscal', 3); if (rn2() < .3 && year() < 1945) S.inv.push({ q: 'bando', t: S.tick + 2, m: .5 }); else if (S.soc) S.soc.cri = ate01(S.soc.cri + .03); }], ['Cobrar para deixar passar', 'Dinheiro agora, bandos mais fortes depois.', 0, () => { S.money += Math.round(40 * price()); liga('vistagrossa', 4); }], ['Fingir que não viu', 'Todo mundo no porto fica sabendo.', 0, () => { liga('vistagrossa', 3); bump(-1); }]] },
  portas: { de: 1955, cd: 9, w: () => favelas().some(o => o.dom) ? 1.5 : 0, n: 'As lojas não abriram', p: () => 'A ordem desceu do morro de madrugada: quem abrir a porta hoje, paga. As ruas estão vazias ao meio-dia.', o: [['Pôr a polícia em cada esquina', 'O comércio reabre no dia seguinte.', 60, () => { bump(2); const o = favelas().sort((a, b) => b.ctl - a.ctl)[0]; if (o) o.ctl = ate01(o.ctl - .08); }], ['Chamar os comerciantes e esperar', 'Um dia de prejuízo e muito medo.', 0, () => { S.money -= Math.round(Math.max(0, S.money) * .03); bump(-3); }], ['Mandar um recado de volta', 'O acerto funciona. E todos entendem quem manda.', 0, () => { const o = favelas().sort((a, b) => b.ctl - a.ctl)[0]; if (o) o.ctl = ate01(o.ctl + .12); liga('vistagrossa', 2); }]] },
  protecao: { de: 1980, cd: 12, w: () => favelas().some(o => o.ctl > .35) ? 1.1 : 0, n: 'Segurança que ninguém contratou', p: () => 'Ex-policiais batem de porta em porta. Vendem proteção, gás e sinal de TV. Quem recusa acorda com a loja quebrada.', o: [['Investigar e prender', 'Custa caro e mexe com gente de dentro.', 85, () => { bump(3); favelas().forEach(o => { o.ctl = ate01(o.ctl - .12); }); }], ['Levar luz, gás e internet legais', 'Tira deles o que vendem.', 70, () => { bump(3); favelas().forEach(o => { o.ctl = ate01(o.ctl - .08); }); }], ['Dizer que não há queixas', 'Ninguém se queixa. De medo.', 0, () => { favelas().forEach(o => { o.ctl = ate01(o.ctl + .12); }); bump(-2); }]] },
  mutirao: { de: 1935, cd: 10, w: () => favelas().some(o => !o.dom) ? .9 : 0, n: 'O morro faz um mutirão', p: () => { const o = favelas().filter(o => !o.dom).sort((a, b) => b.p - a.p)[0]; return `Os moradores de ${o ? o.name : 'uma comunidade'} já cavaram a vala e juntaram a areia. Falta o cimento, e falta alguém do governo aparecer.`; }, o: [['Mandar material e engenheiro', 'A viela ganha escada, água e respeito.', 35, () => { const o = favelas().filter(o => !o.dom).sort((a, b) => b.p - a.p)[0]; if (o) o.soc = Math.max(o.soc || 0, S.tick + 16); bump(4); }], ['Mandar só o cimento', 'Melhor que nada.', 12, () => { bump(2); }], ['Alegar falta de licença', 'Eles terminam sozinhos. E lembram.', 0, () => { bump(-2); const o = favelas()[0]; if (o) o.ctl = ate01((o.ctl || 0) + .06); }]] },
  titulo: { cd: 14, w: () => S.infShare > .25 && S.pop > 300 ? S.infShare * 1.4 : 0, n: 'Gente sem papel', p: () => 'Moradores das ocupações caminham até o largo. Querem um papel que diga que a casa é deles.', v: () => levanta('moradores', 62), o: [['Reconhecer a maior ocupação', 'As casas dela passam a ser regulares.', 0, () => { const o = Object.values(S.occ).sort((a, b) => b.p - a.p)[0]; if (o) { members(o.id).forEach(b => { b.f = 1; b.o = 0; }); occupations(); } acalma('moradores', 45); bump(4); }], ['Abrir um cadastro', 'Papelada primeiro, solução depois.', 15, () => { acalma('moradores', 20); }], ['Mandar voltar para casa', 'Eles voltam. E lembram.', 0, () => { bump(-3); }]] },
  bandido: { de: 1530, ate: 1945, cd: 9, w: () => S.pop > 70 ? .5 + Math.min(1.4, Math.max(0, S.money) / (3500 * price())) + (1 - (S.need.seguranca ?? .4)) * .8 : 0, n: 'Um bilhete na porta', p: () => `“${nfS(resgB())} contos até domingo, ou entramos.” Um bando acampa a um dia da cidade.`, o: [['Pagar', 'Vão embora. Mas a fama se espalha.', -1, () => { S.money -= resgB(); bump(-2); }], ['Preparar a recepção', 'Eles vêm. Tropa, muros e fortes decidem.', 0, () => { S.inv.push({ q: 'bando', t: S.tick + 1, m: .55 }); bump(1); }], ['Esconder tudo e esperar', 'Levam o que acharem de comida e madeira.', 0, () => { S.est.ali = (S.est.ali || 0) * .6; S.est.mad = (S.est.mad || 0) * .6; bump(-2); }]] },
  rebeliao: { de: 1640, ate: 1935, cd: 42, w: () => S.pop > 250 ? .55 + (S.support < 45 ? .5 : 0) : 0, n: 'A região se levanta', p: () => 'Fazendeiros e soldados das vilas vizinhas romperam com o governo. Os dois lados querem saber de que lado a sua cidade está.', o: [['Ficar com o governo', 'Tributo pela metade por oito anos. Os rebeldes virão.', 0, () => { liga('alivio', 8); S.inv.push({ q: 'reb', t: S.tick + 2 + r2i(3), m: .85 }); }], ['Apoiar os rebeldes', 'O povo se anima, e eles deixam armas. A tropa do governo virá.', 0, () => { bump(7); liga('vigia', 5); S.inv.push({ q: 'gov', t: S.tick + 4 + r2i(3), m: 1.05 }); }], ['Fechar as portas aos dois', 'Pode dar certo. Ou desagradar a ambos.', 0, () => { bump(-1); if (rn2() < .45) S.inv.push({ q: rn2() < .5 ? 'reb' : 'gov', t: S.tick + 3, m: .75 }); }]] },
  estrada: { de: 1600, ate: 1960, cd: 24, w: () => S.pop > 200 ? .6 + (S.seca ? 1.2 : 0) : 0, n: 'Uma multidão na estrada', p: () => 'A seca e a fé juntaram centenas de famílias em volta de um pregador. Acamparam perto da cidade e pedem madeira, comida e chão.', o: [['Dar terra e mantimentos', 'Dez famílias ficam. Um terço da comida se vai.', 0, () => { S.est.ali = (S.est.ali || 0) * .67; S.acc += 10; bump(3); }], ['Vender o que pedem', 'Pagam com o pouco que têm.', 0, () => { S.money += Math.round(18 * price()); S.est.mad = Math.max(0, (S.est.mad || 0) - 12); if (rn2() < .2) S.inv.push({ q: 'mult', t: S.tick + 2, m: .5 }); }], ['Mandar seguir viagem', 'Eles vão. Alguns voltam armados.', 0, () => { bump(-2); if (rn2() < .6) S.inv.push({ q: 'mult', t: S.tick + 2, m: .6 }); }]] },
  naufragio: { ate: 1950, cd: 16, w: () => temMar() && S.parc.length ? .6 : 0, n: 'Um navio nas pedras', p: () => 'A tempestade jogou um cargueiro estrangeiro na praia. Há gente na água e caixas boiando.', o: [['Socorrer a tripulação', 'Um povo de fora não vai esquecer.', 12, () => { const p = alguem(); relP(p, 18); bump(2); if (p) log(`${PARC[p.k].n}: a cidade salvou nossa gente.`, 'bom', S.center); }], ['Recolher a carga', 'Ferro, panos e um povo ofendido.', 0, () => { S.est.fer = (S.est.fer || 0) + 14; S.est.tec = (S.est.tec || 0) + 14; relP(alguem(), -16); }], ['Deixar por conta do mar', 'Ninguém fala no assunto.', 0, () => { bump(-1); }]] },
  doentes: { de: 1560, ate: 1935, cd: 20, w: () => temMar() && saidas().length && S.pop > 250 && !S.epi ? .7 : 0, n: 'Bandeira amarela no mastro', p: () => 'Um navio pede para atracar com doentes a bordo. Traz também quarenta passageiros sãos.', o: [['Quarentena na ilha', 'Barracas, remédio e quarenta dias de espera.', 26, () => { S.acc += 5; bump(1); }], ['Receber todo mundo', 'Mais gente. Talvez mais febre.', 0, () => { S.acc += 7; if (rn2() < .4) { const k = year() < 1850 ? 'variola' : 'febre'; if (EPI[k] && !S.epi) { S.epi = { k, t: EPI[k].t, m: 0 }; desastre(EPI[k].n, `${EPI[k].n} na cidade: veio no navio. ${EPI[k].d}`, S.center, true); } } }], ['Negar o porto', 'O navio some no horizonte.', 0, () => { relP(alguem(), -8); bump(-1); }]] },
  ratos: { ate: 1930, cd: 12, w: () => (S.est.ali || 0) > S.pop * .5 ? .8 : 0, n: 'Ratos no armazém', p: () => 'Os sacos amanhecem furados. O vigia jura que viu um do tamanho de um gato.', o: [['Contratar caçadores de ratos', 'E alguns gatos.', 9, () => { bump(1); }], ['Vender logo o que sobrou', 'Barato, mas vendido.', 0, () => { const q = (S.est.ali || 0) * .3; S.est.ali -= q; S.money += Math.round(q * .03 * price()); }], ['Fingir que não viu', 'Um terço da comida se perde.', 0, () => { S.est.ali = (S.est.ali || 0) * .67; }]] },
  festa: { cd: 7, w: () => S.pop > 50 ? .55 : 0, n: 'A festa do padroeiro', p: () => year() < 1900 ? 'Os festeiros pedem ajuda para a fogueira, a banda e o almoço de todos.' : 'O bairro quer fechar a avenida: palco, barracas e procissão.', o: [['Pagar a festa inteira', 'Ninguém fala de outra coisa por um mês.', 22, () => { bump(6); }], ['Dar a lenha e a comida', 'Festa simples, povo contente.', 0, () => { S.est.mad = Math.max(0, (S.est.mad || 0) - 6); S.est.ali = (S.est.ali || 0) * .85; bump(3); }], ['Este ano, não', 'Fazem assim mesmo, sem você.', 0, () => { bump(-1); }]] },
  gado: { de: 1560, ate: 1920, cd: 12, w: () => list('roca').length > 5 ? .6 + .3 * ativos('curral').length : 0, n: 'O gado comeu a roça', p: () => 'Os bois de um fazendeiro passaram a noite na mandioca do vizinho. Os dois vieram falar com você.', o: [['Mandar cercar os pastos', 'A cidade dá a madeira.', 0, () => { S.est.mad = Math.max(0, (S.est.mad || 0) - 10); bump(2); }], ['Cobrar multa do fazendeiro', 'Justo, e ele não esquece.', 0, () => { S.money += Math.round(9 * price()); levanta('donos', 34); }], ['Que resolvam entre si', 'Resolvem a pauladas.', 0, () => { bump(-2); }]] },
  mina: { cd: 14, w: () => list('ind').length > 1 ? .6 : 0, n: 'Desabou a galeria', p: () => 'Há gente viva atrás das pedras. Dá para ouvir as batidas.', o: [['Parar tudo e cavar', 'Todos os braços da cidade, três dias seguidos.', 16, () => { bump(5); }], ['Mandar uma turma pequena', 'Salvam alguns.', 5, () => { bump(1); }], ['Fechar a galeria', 'O silêncio pesa.', 0, () => { bump(-6); }]] },
  chegados: { de: 1815, ate: 1965, cd: 13, w: () => S.pop > 400 && saidas().length ? .8 : 0, n: 'Famílias de longe', p: () => 'Um grupo de lavradores estrangeiros procura um lugar para recomeçar. Trazem sementes, ofícios e uma língua que ninguém entende.', o: [['Dar lotes e ferramentas', 'Doze famílias chegam para ficar.', 40, () => { S.acc += 12; bump(2); S.est.ali = Math.min(armazem('ali'), (S.est.ali || 0) + 60); }], ['Empregar nas oficinas', 'Seis famílias, e mais panos.', 0, () => { S.acc += 6; S.est.tec = Math.min(armazem('tec'), (S.est.tec || 0) + 14); }], ['Indicar a cidade vizinha', 'A cidade vizinha agradece.', 0, () => {}]] },
  jornal: { de: 1810, cd: 13, w: () => S.pop > 700 ? .5 + (S.div > 0 ? .4 : 0) + (S.support < 45 ? .4 : 0) : 0, n: 'Saiu no jornal', p: () => 'A primeira página pergunta para onde vai o dinheiro da cidade. A edição esgotou antes do almoço.', o: [['Abrir as contas', 'Com as contas em dia, o povo aprova.', 0, () => { bump(S.div > 0 || S.money < 0 ? -3 : 5); }], ['Comprar anúncios', 'O tom muda na semana seguinte.', 20, () => { bump(2); }], ['Não comentar', 'O boato cresce sozinho.', 0, () => { bump(-3); }]] },
  ambulante: { de: 1955, cd: 12, w: () => list('venda').length > 10 ? .8 : 0, n: 'Barracas na calçada', p: () => 'Centenas de ambulantes ocupam o centro. Os lojistas pagam imposto e reclamam; os ambulantes precisam comer.', o: [['Construir um mercado popular', 'Todos com teto e registro.', 60, () => { bump(4); S.money += 0; }], ['Fiscalizar e recolher', 'As lojas agradecem.', 0, () => { S.money += Math.round(22 * price()); bump(-4); }], ['Deixar como está', 'As lojas vendem menos.', 0, () => { levanta('comercio', 40); }]] },
  empreiteira: { de: 1950, cd: 16, w: () => S.pop > 2500 ? .6 : 0, n: 'A obra que não acaba', p: () => 'A empreiteira pede mais dinheiro pela terceira vez. O engenheiro da cidade diz que a conta não fecha.', o: [['Mandar investigar', 'Demora, e recupera parte do dinheiro.', 12, () => { S.money += Math.round(50 * price()); bump(3); }], ['Pagar e acabar logo', 'Fica pronta. E cara.', 70, () => { bump(1); }], ['Parar a obra', 'O esqueleto vira paisagem.', 0, () => { bump(-3); }]] },
  boato: { de: 1995, cd: 11, w: () => .7, n: 'Está circulando um vídeo', p: () => 'Diz que a água da cidade está envenenada. É mentira, mas já chegou a todos os telefones.', o: [['Mostrar o teste da água ao vivo', 'Rápido e claro.', 14, () => { bump(3); }], ['Desmentir por nota', 'Quase ninguém lê nota.', 0, () => { bump(-1); }], ['Ignorar', 'As prateleiras de água se esvaziam.', 0, () => { bump(-4); }]] }
};
const nfS = n => Math.round(n).toLocaleString('pt-BR'), resgB = () => Math.round(Math.max(18 * price(), Math.max(0, S.money) * .1) / 5) * 5;
const custoS = o => o[2] < 0 ? resgB() : Math.round(o[2] * price() / 5) * 5;
function situacoes() {
  if (!S.fund || S.pop < 35) return; const y = year(); if (S.sitA) { if (S.tick - S.sitA.t > 3) resolve(S.sitA.k, 2); else if (!S.evt.includes('sit:' + S.sitA.k)) S.evt.push('sit:' + S.sitA.k); return; }
  if (S.ocup || S.tick - (S.sitT ?? S.tick - 99) < folgaT(6) || S.feras.some(eForca) || rn2() > .15) return; const l = [], c = S.sitC; for (const k in SIT) { const Q = SIT[k]; if (y < (Q.de || 0) || y >= (Q.ate || 9999) || S.tick - (c[k] ?? -999) < Q.cd * 4) continue; const w = Q.w(); if (w > 0) l.push([k, w]); }
  if (!l.length) return; let s = l.reduce((a, q) => a + q[1], 0) * rn2(); const k = (l.find(q => (s -= q[1]) <= 0) || l[0])[0]; S.sitA = { k, t: S.tick }; S.sitT = S.tick; c[k] = S.tick; if (SIT[k].v) SIT[k].v(); log(`${SIT[k].n}: a cidade espera uma decisão.`, '', S.center); S.evt.push('sit:' + k);
}
function resolve(k, n) { const Q = SIT[k], o = Q && Q.o[n]; if (!o || !S.sitA || S.sitA.k !== k) return ''; const c = custoS(o); if (c > S.money && c > 0) return `Faltam ${nfS(c - Math.floor(S.money))} contos.`; if (o[2] > 0) S.money -= c; S.sitA = null; S.evt = S.evt.filter(e => e !== 'sit:' + k); o[3](); if (S.anais) S.anais.push([year(), `${Q.n}: ${o[0].toLowerCase()}.`, 2]); if (S.anais && S.anais.length > 520) S.anais.shift(); needs(); economy(); return ''; }
// ---------- Da metrópole à cidade conectada: trânsito, energia, moradia, idade do povo, clima e acontecimentos ----------
const curva = (T0, y) => { if (y <= T0[0][0]) return T0[0][1]; for (let k = 1; k < T0.length; k++) if (y <= T0[k][0]) { const [a, p] = T0[k - 1], [b, q] = T0[k]; return p + (q - p) * (y - a) / (b - a); } return T0[T0.length - 1][1]; };
const CARROS = [[1922, 0], [1950, .02], [1970, .07], [1990, .15], [2010, .27], [2030, .34]]; // carros por morador
const IDOSOS = [[1950, .045], [1980, .06], [2000, .085], [2010, .108], [2022, .158], [2030, .19]]; // parte do povo com 60 anos ou mais
const CONSUMO = [[1949, 0], [1955, .8], [1980, 1.1], [2001, 1.35], [2030, 1.55]]; // energia por morador
const LEVA = { terminal: 6000, bondes: 2500, metro: 7000, vlt: 6000, bici: 800 }, GERA = { usina: 14000, subest: 18000, eolico: 12000, solar: 9000 }, RENDE = { shopping: 42, edificio: 24, polotec: 62, estadio: 8 }, MORA = 600;
const fx = k => !!S.fx && (S.fx[k] || 0) > S.tick, liga = (k, anos) => { S.fx[k] = S.tick + anos * 4; }, idosos = () => curva(IDOSOS, year());
function transito() { // S.jam: 0 anda livre, 1 parou. S.cole: parte das viagens feita em transporte coletivo
  S.jam = 0; S.cole = 0; if (year() < 1950 || S.pop < 1500) return; let vaga = 60; for (let i = 0; i < N; i++) { const r = S.road[i]; if (r > 2) vaga += r === 5 ? 4.5 : r === 4 ? 2.2 : .6; } for (const k in S.ave || {}) if (viaAve(+k)) vaga += 5.5; /* b.hs: avenida */ vaga += 700 * ativos('viaduto').length + vagaVd();
  let v = 0; for (const k in LEVA) { const n = ativos(k).length; v += LEVA[k] * (k === 'metro' && n < 2 ? .25 * n : n); } v += levaCor(); S.cole = Math.min(.75, .8 * v * (1 + .12 * plt('passe')) / S.pop);
  const carros = (S.pop * curva(CARROS, year()) + 260 * ativos('edificio').length) * (1 - S.cole) * (S.leis.rodizio ? .82 : 1) * (fx('petroleo') ? .85 : 1); S.carros = Math.round(carros); S.jam = Math.max(0, Math.min(1, (carros / vaga - .35) / .9));
}
function energia() { // S.ener: parte da energia pedida que a cidade consegue entregar
  S.ener = 1; const c = curva(CONSUMO, year()); if (!c || !tem('usina') || S.pop < 1500) return; const seca = (S.seca ? .85 : 1) * (fx('apagao') ? .7 : 1); let v = 0; for (const k in GERA) v += GERA[k] * ativos(k).length * (k === 'subest' ? seca : 1);
  if (year() >= 2001 && fx('apagao')) v -= (ativos('usina').length * GERA.usina) * .15; S.enP = Math.round(S.pop * c); S.enT = Math.round(v); S.ener = Math.max(.2, Math.min(1, v / Math.max(1, S.enP * (fx('poupa') ? .8 : 1))));
}
// ---------- Renda, trabalho, escola, crime e contrabando ----------
// S.soc: emp e edu (0 a 1), des = desigualdade, cri = criminalidade, con = contrabando, pod = parte do povo sob poder paralelo, cl = parte de cada classe [baixa, média, alta]
const PMEDIA = [[1500, .08], [1800, .14], [1900, .24], [1950, .36], [2000, .46], [2030, .5]], PESOEDU = [[1780, .1], [1850, .3], [1920, .7], [1970, 1]], BRACO = [[1500, 1.9], [1900, 1.6], [1960, 1], [2000, .5], [2030, .35]];
const soc0 = () => ({ emp: .85, edu: .6, des: .4, cri: .15, con: .1, pod: 0, cl: [.8, .16, .04] }), sc = () => S.soc || soc0(), ate01 = v => Math.max(0, Math.min(1, v)), rendaDe = b => b.rd ?? (b.f && !b.ru ? 1 : 0);
function postosT() { // postos de trabalho de toda a cidade
  const rc = curva(BRACO, year()); let v = S.pop * (year() < 1890 ? .16 : .11); // quem trabalha por conta própria ou na casa dos outros
  for (const b of Object.values(S.B)) { if (b.ob || b.h) continue; if (b.k === 'roca') v += rc; else if (b.k === 'venda') v += 5 * ANDARES[b.l || 1] ** .85; else if (b.k === 'oficina') v += 6; else if (b.k === 'fabrica') v += empregos(b) * 1.1 * (greve('operarios') ? .3 : 1); else if (b.k === 'ind') v += 16; else if (PUB[b.k]) v += 5 + upB(b) * 3.2 + (RENDE[b.k] || 0) * 9; }
  return v + (S.works.length + Object.values(S.B).reduce((n, b) => n + (b.ob ? 1 : 0), 0)) * 3;
}
const VIVE = { seg: ['delegacia', 'posto', 'guarda', 'quartel', 'upp'], edu: ['escola', 'liceu', 'faculdade', 'universidade'], sau: ['clinica', 'hospital', 'maternidade', 'botica'] };
const presenca = i => { const p = l => l.some(k => ativos(k).some(b => dist(b.i, i) <= 9)) ? 1 : 0; return .5 * p(VIVE.seg) + .3 * p(VIVE.edu) + .2 * p(VIVE.sau); }; // quanto o governo aparece num lugar
const ehFavela = o => !!o.fav, dominada = o => !!o.dom, favelas = () => Object.values(S.occ).filter(o => o.fav);
function dominioDe(i) { let v = 0; for (const o of favelas()) if (o.ctl > .2) { const d = Math.hypot(o.x - X(i), o.y - Y(i)); if (d < 12) v = Math.max(v, o.ctl * (1 - d / 12)); } return v; }
const crimeEm = h => ate01(sc().cri * (SERV.seguranca && SERV.seguranca(h) ? .7 : 1.25) + .45 * dominioDe(h.i));
function classes(q, todas) { // quem mora onde: renda conforme trabalho, serviços, verde e vizinhança
  const hs = list('casa').filter(h => !h.ob); if (!hs.length) return; const V = vizinhos(), nt = new Map(), vd = SERV.verde || (() => false);
  for (const h of hs) { let viz = 0, n = 0; if (hs.length > 1) around(h.i, 2, j => { const o = S.B[S.b[j]]; if (o && o.k === 'casa' && o !== h) { viz += rendaDe(o); n++; } }); const g = somaV(V.gente, h.i, 9), w = somaV(V.vaga, h.i, 9);
    nt.set(h.id, (h.sv ?? .5) * .9 - Math.min(1, dist(h.i, S.center) / (12 + S.pop / 900)) * (year() > 1975 ? .15 : .45) + (vd(h) ? .25 : 0) + (S.fresh[h.i] <= 3 ? .12 : 0) + (n ? viz / n * .42 : .2) + hash(h.i, 61) * .95 - (h.f ? 0 : 1.6) - (h.ru ? .5 : 0) - Math.min(.5, w / Math.max(40, g)) - dominioDe(h.i) * .9 + (rendaDe(h) - 1) * .12); }
  const l = hs.slice().sort((a, b) => nt.get(b.id) - nt.get(a.id)), tot = hs.reduce((a, h) => a + h.p, 0) || 1; let ac = 0; const cl = [0, 0, 0];
  for (const h of l) { ac += h.p / tot; const c = ac <= q[2] && h.f ? 2 : ac <= q[2] + q[1] && h.f ? 1 : 0; if (h.rd === undefined || todas) h.rd = c; else if (c !== h.rd && rn2() < ((h.l || 1) > 3 ? .03 : .08)) h.rd += Math.sign(c - h.rd); cl[h.rd] += h.p / tot; }
  sc().cl = cl;
}
function social() { // a cada trimestre
  if (!S.soc) { S.soc = soc0(); S.soc.novo = 1; } const s = S.soc, y = year(), seg = S.need.seguranca ?? (S.pop < 180 ? .8 : .4), vai = (k, v, t = .12) => { s[k] += (ate01(v) - s[k]) * (s.novo ? 1 : t); };
  s.vag = Math.round(S.tb.vag); s.frc = Math.max(1, Math.round(S.tb.w)); /* b.hs: trabalho.js */ const pe = curva(PESOEDU, y), edu = S.need.educacao ?? ((y < 1800 ? .5 : .3) + .4 * ensino());
  vai('emp', 1 - S.tb.des * 1.6); vai('edu', edu + (fx('curso') ? .15 : 0), .06); const pros = .55 * s.emp + .45 * (s.edu * pe + .6 * (1 - pe));
  vai('des', .95 - .75 * pros + .12 * S.infShare - (S.leis.aforamento ? .04 : 0) - .05 * Math.min(2, ativos('conjunto').length), .08);
  const al = proibido() && (S.parc || []).some(p => p.on) ? .22 : 0, rota = ate01((y - 1955) / 30) * .22, porta = saidas().length ? tem('alfandega') || y > 1960 && ativos('delegacia').length > 1 ? .03 : .14 : 0;
  vai('con', (.05 + (minas(1).length ? [0, .08, .24][S.tax.min] : 0) + [0, .05, .17][S.tax.com] + al + rota + porta + .25 * s.pod + (fx('vistagrossa') ? .2 : 0)) * (1.15 - .5 * seg) - (fx('fiscal') ? .15 : 0));
  const fv = favelas(), sob = fv.reduce((a, o) => a + (o.dom ? o.p : 0), 0); s.pod = ate01(sob / Math.max(1, S.pop));
  vai('cri', .04 + .85 * (1 - s.emp) + .24 * (1 - s.edu) * pe + .2 * Math.max(0, s.des - .3) + .42 * s.con + .5 * s.pod - .22 * seg - (tem('forum') ? .03 : 0) - (dec('toque') ? .1 : 0) + (fx('guerraf') ? .1 : 0));
  if (S.tick % 2 === 0 || s.novo) { const m = S.tb.med * (1 - 1.5 * S.tb.des) * (.8 + .4 * curva(PMEDIA, y) / .36), a = .015 + S.tb.alta * (.7 + .8 * s.des); /* b.hs: a renda vem do ofício */ classes([0, Math.min(.72, m), a], s.novo); }
  paralelo(); s.novo = 0;
  const av = (k, c, f, t) => { if (c && !S.mod[k]) { S.mod[k] = 1; log(t, 'mau', S.center); } else if (f && S.mod[k]) delete S.mod[k]; };
  if (S.pop > 400) { av('sEmp', s.emp < .72, s.emp > .85, 'Falta trabalho: há gente parada nas portas das oficinas e das lojas.'); av('sCri', s.cri > .42, s.cri < .3, 'A criminalidade sobe. Trabalho, escola e vigilância fazem o crime recuar.'); av('sCon', s.con > .4, s.con < .28, 'O contrabando corre solto e arma os bandos.'); }
}
function paralelo() { // favelas: onde o governo não aparece, o crime organizado assume o comando
  const y = year(), s = sc(), ritmo = y < 1895 ? 0 : y < 1960 ? .25 : y < 1985 ? .7 : 1;
  for (const o of Object.values(S.occ)) { if (!o.fav && ritmo && o.p >= 110 && o.n >= 9) { o.fav = 1; o.ctl = o.ctl || 0; if (!S.mod.fav1) { S.mod.fav1 = 1; log(`${o.name} vira a primeira favela da cidade: casas de tábua e tijolo que sobem sem rua nem esgoto.`, 'ocup', I(Math.round(o.x), Math.round(o.y))); } } if (!o.fav) continue; if (o.p < 60) { o.fav = o.dom = o.ctl = 0; continue; }
    const i = I(Math.round(o.x), Math.round(o.y)), pr = presenca(i), prog = (o.pac || 0) > S.tick, soci = (o.soc || 0) > S.tick; let d = ritmo * (.032 * s.cri + .018 * s.con + .02 * (1 - s.emp) - .004) * (1 - .8 * pr) - .01 * pr; if (soci) d = Math.min(d, 0) - .012; if (prog) { const c = 3 * price(); if (S.money >= c) { S.money -= c; d = -.055; } else o.pac = 0; }
    o.ctl = ate01((o.ctl || 0) + d); if (!o.dom && o.ctl > .6) { o.dom = 1; bump(-3); log(`Homens armados passam a mandar em ${o.name}. Cobram taxa, ditam regras e decidem quem entra.`, 'mau', i); } else if (o.dom && o.ctl < .35) { o.dom = 0; bump(4); log(`O governo volta a ${o.name}. As crianças brincam de novo na viela.`, 'bom', i); } }
}
const opQuote = o => ({ m: Math.round(28 * price() * (.6 + o.p / 500)) }), pacQuote = o => ({ m: Math.round(55 * price() * (.6 + o.p / 500)) }), socQuote = o => ({ m: Math.round(30 * price() * (.5 + o.p / 500)) }), chanceOp = o => Math.max(.1, Math.min(.9, .5 + .035 * tropa() - .35 * o.ctl));
function favela(k, id) { // o que o governo pode fazer numa favela
  const o = S.occ[id]; if (!o || !o.fav) return 'Esta comunidade não existe mais.'; const i = I(Math.round(o.x), Math.round(o.y));
  if (k === 'ope') { if (tropa() < 1) return 'Sem delegacia nem quartel, não há quem suba.'; if (S.tick - (o.op ?? -9) < 4) return 'A última operação foi há pouco. Espere alguns meses.'; const e = pay(opQuote(o)); if (e) return e; o.op = S.tick; const ok = rn2() < chanceOp(o), f = ok ? .004 : .011; members(o.id).forEach(b => { if (b.k === 'casa') matar(b, f * (.5 + rn2())); }); o.ctl = ate01(o.ctl - (ok ? .4 : .08)); bump(ok ? -1 : -4); if (!ok) liga('guerraf', 1); log(ok ? `A polícia toma ${o.name}. Sem escola nem posto por perto, os bandos voltam.` : `A operação em ${o.name} vira tiroteio. Morrem moradores, e os chefes escapam.`, ok ? 'bom' : 'mau', i); paralelo(); return ''; }
  if (k === 'pac') { if (!ativos('delegacia').length && !ativos('posto').length) return 'Pede uma delegacia ou um posto policial na cidade.'; if ((o.pac || 0) > S.tick) return 'O programa já está em andamento.'; const e = pay(pacQuote(o)); if (e) return e; o.pac = S.tick + 20; bump(1); log(`Polícia de proximidade, escola e luz chegam juntas a ${o.name}. O programa dura cinco anos.`, 'bom', i); return ''; }
  if (k === 'soc') { if (o.dom) return 'Quem manda no morro não deixa o projeto entrar. Retome a área primeiro.'; if ((o.soc || 0) > S.tick) return 'O projeto já está em andamento.'; const e = pay(socQuote(o)); if (e) return e; o.soc = S.tick + 24; bump(1.5); log(`Abre as portas em ${o.name} um centro com creche, curso e quadra.`, 'bom', i); return ''; }
  if (k === 'tre') { if (!o.dom) return 'Não há com quem negociar aqui.'; if (fx('tregua')) return 'O acordo ainda está de pé.'; liga('tregua', 2); liga('vistagrossa', 2); o.ctl = ate01(o.ctl + .15); bump(1); log(`Um recado sobe o morro: enquanto houver sossego, ninguém se mete em ${o.name}.`, 'mau', i); return ''; }
  return '';
}
const peso60 = () => year() < 1985 ? 0 : Math.max(0, idosos() - .08) * 1.7 * (tem('regional') ? .35 : 1) * (tem('asilo') ? .8 : 1); // uma cidade mais velha pede mais do serviço de saúde
const exodo = () => { const y = year(); return y < 1950 || y > 1988 ? 0 : (y < 1980 ? .0019 : .0009) * (fx('freio') ? .35 : 1); }; // a saída do campo
const REGIAO = [[1800, 5000], [1850, 11000], [1890, 20000], [1950, 36000], [1990, 54000], [2030, 70000]]; // gente que a região sustenta em cada época: acima disso, a cidade cresce cada vez mais devagar
const REGIAO0 = [[1500, 48], [1532, 80], [1640, 330], [1750, 850], [1800, 2800], [1850, 9000]]; // quem começa em 1500 cresce no ritmo da colônia
const folego = () => { const r = S.pop / curva(S.ini < 1750 && year() < 1850 ? REGIAO0 : REGIAO, year()); return r < .7 ? 1 : Math.max(.06, 1 - (r - .7) * 1.9); };
const atrai = () => (S.soc ? 1 - .25 * Math.max(0, S.soc.cri - .2) : 1) * (year() < 1950 ? 1 : (1 - .55 * (S.jam || 0)) * (.35 + .65 * (S.ener ?? 1)) * (S.support < 40 ? .75 : 1)); // cidade parada e no escuro atrai menos gente
const juventude = () => year() < 1985 ? 1 : Math.max(.3, 1 - (idosos() - .06) * 4.4); // famílias menores, cidade que cresce devagar
function conjuntos() { // recebem primeiro quem mora sem licença, dos mais próximos aos mais distantes
  for (const b of ativos('conjunto')) { if (b.ob) continue; b.p = b.p || 0; let v = Math.min(MORA - b.p, 60); if (v < 1) continue; if (!b.av) { b.av = 1; log('As primeiras famílias recebem as chaves do conjunto habitacional.', 'marco', b.i); }
    for (const h of list('casa').filter(h => !h.f && !h.w && !h.hs && (h.l || 1) < 3).sort((p, q) => dist(p.i, b.i) - dist(q.i, b.i))) { if (h.p > v) break; b.p += h.p; v -= h.p; kill(h); } while (S.disp >= 1 && v >= 6) { S.disp--; b.p += 6; v -= 6; } b.p = Math.min(MORA, b.p + v * .12); }
}
function calorao(D) { if (S.pop < 3000 || rn2() > .07 * D) return; const v = 1 - (S.need.verde ?? .5); let m = 0; for (const h of list('casa')) if (rn2() < .5) m += matar(h, .0006 * (1 + 2 * v) * (idosos() / .1)); bump(-1 - 2 * v); S.fx.calor = S.tick + 1; desastre('Onda de calor', `Onda de calor: semanas perto de 40 graus${m >= 1 ? ` e ${Math.round(m)} ${m >= 1.5 ? 'mortes' : 'morte'}, quase todas de idosos` : ''}. Bairros com parques sofrem menos.`, S.center, false); }
function moderna() { // a cada trimestre
  if (year() < 1950) return; conjuntos(); if (S.leis.estatuto) { let n = 0; for (const b of Object.values(S.B)) if (priv(b) && !b.f && S.tick - b.born > 20 && rn2() < .03) { b.f = 1; b.o = 0; n++; } if (n) S.reconhecidas = (S.reconhecidas || 0) + n; }
  const av = (k, c, t) => { if (c && !S.mod[k]) { S.mod[k] = 1; log(t, 'mau', S.center); } }; av('aJam', S.jam > .4, 'O trânsito para nas horas de pico. Transporte coletivo tira carros da rua.'); av('aLuz', S.ener < .8, 'Falta energia: há quedas de luz toda semana. A categoria Metrópole tem o que gerar mais.'); if (S.jam < .2) delete S.mod.aJam; if (S.ener > .95) delete S.mod.aLuz;
  const mc = (k, c, t) => { if (c && !S.mod[k]) { S.mod[k] = 1; log(t, 'marco', S.center); } }; mc('mMetro', ativos('metro').filter(b => !b.ob).length > 1, 'O metrô liga dois bairros por baixo da terra.'); mc('m10', S.pop >= 10000, 'A cidade passa de 10 mil moradores.'); mc('m25', S.pop >= 25000, 'A cidade passa de 25 mil moradores.'); mc('m50', S.pop >= 50000, 'A cidade passa de 50 mil moradores.'); mc('mSol', ativos('solar').length + ativos('eolico').length > 1, 'Sol e vento passam a mover parte da cidade.');
}
// Acontecimentos do país: cada um pede uma escolha. A última opção é o que ocorre se ninguém decidir
const anoFato = F => F.y + (F.j ? Math.floor(hash((S.seed || 1) % 9973 + F.n.length * 31, 733) * F.j) : 0); // o ano muda de partida para partida
const FATOS = {
  xodo: { y: 1952, j: 8, q: 1, n: 'A estrada traz o campo', p: 'Caminhões chegam cheios de famílias que deixam a roça. A cidade vai crescer depressa por trinta anos, com ou sem casa para todos.', o: [
    ['Abrir lotes populares', 'Põe o aforamento em vigor: menos gente sem licença.', 90, () => { S.leis.aforamento = S.leis.aforamento || S.tick; bump(3); }], ['Dificultar a chegada', 'Vem bem menos gente por dez anos. Parte do povo se revolta.', 0, () => { liga('freio', 10); bump(-6); }], ['Deixar acontecer', 'A cidade cresce como der.', 0, () => {}]] },
  petroleo: { y: 1973, j: 5, q: 3, n: 'O petróleo dispara', p: 'O preço do barril quadruplica em poucos meses. Obras ficam mais caras, e o combustível pesa no bolso.', o: [
    ['Segurar o preço da passagem', 'O povo sente menos. A conta fica com o tesouro.', 140, () => { liga('petroleo', 2); bump(5); }], ['Racionar combustível', 'Postos fecham no fim de semana. O aperto passa mais cedo.', 0, () => { liga('petroleo', 1); bump(-4); }], ['Esperar passar', 'Obras 12% mais caras por quatro anos.', 0, () => { liga('petroleo', 4); bump(-2); }]] },
  inflacao: { y: 1989, j: 5, q: 0, n: 'Os preços sobem todo dia', p: 'O salário de manhã compra mais que o da tarde. O dinheiro parado some.', o: [
    ['Congelar preços', 'Alívio agora, prateleira vazia depois.', 0, () => { liga('inflacao', 3); bump(7); S.est.ali = (S.est.ali || 0) * .5; }], ['Cortar gastos da cidade', 'Os preços se acalmam em um ano. O povo sofre com o corte.', 0, () => { liga('inflacao', 1); bump(-7); }], ['Aguentar até a poeira baixar', 'Tudo 20% mais caro por cinco anos.', 0, () => { liga('inflacao', 5); bump(-3); }]] },
  net: { y: 1995, j: 3, q: 2, n: 'A internet chega ao público', p: 'Um chiado no telefone, e a cidade conversa com o mundo.', o: [
    ['Levar cabos a toda a cidade', 'O comércio e as empresas rendem 8% mais, para sempre.', 260, () => { S.net = 1.08; bump(3); }], ['Começar por escolas e bibliotecas', 'Rende 4% mais, para sempre, e o povo gosta.', 110, () => { S.net = 1.04; bump(4); }], ['Deixar com as empresas', 'Rende 2% mais. Os bairros pobres ficam para depois.', 0, () => { S.net = 1.02; }]] },
  apagao: { y: 2001, j: 6, q: 1, n: 'Os reservatórios secaram', p: 'Choveu pouco, e as hidrelétricas do país estão no limite. O governo nacional manda poupar energia.', o: [
    ['Meta de consumo para cada casa', 'Todos gastam 20% menos por um ano. Quase não falta luz.', 0, () => { liga('apagao', 1); liga('poupa', 1); bump(-2); }], ['Alugar geradores', 'Ninguém fica no escuro.', 240, () => { bump(1); }], ['Desligar bairros em rodízio', 'Falta luz por um ano.', 0, () => { liga('apagao', 1); bump(-6); }]] },
  conecta: { y: 2013, j: 5, q: 2, n: 'O povo na rua', p: 'Começou pelo preço da passagem. Agora os cartazes pedem saúde, escola e transporte.', o: [
    ['Baixar a passagem e ouvir', 'A Prefeitura passa a pagar parte do bilhete.', 120, () => { if (tem('prefeitura')) S.plt.passe = Math.max(1, S.plt.passe || 0); bump(6); }], ['Prometer e ganhar tempo', 'Funciona por um tempo.', 0, () => { bump(2); }], ['Mandar a tropa dispersar', 'As ruas esvaziam. A lembrança fica.', 0, () => { S.rep.fo++; bump(-9); }]] },
  clima: { y: 2015, j: 6, q: 3, n: 'O clima mudou', p: 'O verão ficou mais quente, e a chuva cai toda de uma vez. O que era raro virou costume.', o: [
    ['Plantar árvores e abrir margens', 'Mudas em toda a cidade.', 180, () => { arboriza(); bump(3); }], ['Fazer um plano de prevenção', 'Vistorias nas encostas antes do verão.', 60, () => { if (tem('prefeitura')) S.plt.encosta = Math.max(1, S.plt.encosta || 0); bump(1); }], ['Tratar cada caso quando vier', 'Nada muda por agora.', 0, () => {}]] }
};
function arboriza() { let n = 0; for (const h of list('casa')) { if (n > 160) break; if (rn2() < .4) around(h.i, 2, j => { if (n <= 160 && !S.mata[j] && !S.zone[j] && free(j) && rn2() < .12) { S.mata[j] = 1; n++; } }); } return n; }
const custoF = o => Math.round(o[2] * price() / 5) * 5;
function decide(id, k) { const F = FATOS[id], o = F && F.o[k]; if (!o || S.mod[id] > 0) return ''; const c = custoF(o); if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos.`; S.money -= c; S.mod[id] = k + 1; o[3](); if (S.anais) S.anais.push([year(), `${F.n}: ${o[0].toLowerCase()}.`, 2]); needs(); economy(); return ''; }
function fatos() {
  const y = year(), q = S.tick % 4; for (const id in FATOS) { const F = FATOS[id], v = S.mod[id]; const fy = anoFato(F); if (v > 0 || (v !== -1 && (y !== fy || S.pop < (F.min ?? 400) || (F.y < 1750 && !COLONIA())))) continue; if (v === undefined && y === fy && q === F.q) { S.mod[id] = -1; S.evt.push('fato:' + id); } else if (v === -1 && !S.evt.includes('fato:' + id)) { if (y > fy) decide(id, F.o.length - 1); else S.evt.push('fato:' + id); } }
  if (y >= 2031 && !S.livro) { S.livro = 1; snap(); S.evt.push('livro'); }
}
// O Livro da cidade: o que a cidade foi, em medidas de 0 a 1
function livro() {
  const mt = S.matO ? S.matO.reduce((a, b) => a + b, 0) : 0, m1 = S.mata.reduce((a, b) => a + b, 0), hist = Object.values(S.B).filter(b => PUB[b.k] && (b.h || b.ex)).length, R = S.rep || {}, lim = v => Math.max(0, Math.min(1, v)), ald = S.ald || [];
  const l = [
    ['lar', 'Moradia', lim(1 - S.infShare * 1.6), S.infShare < .05 ? 'Quase todos moram com título.' : `${Math.round(S.infShare * 100)}% vivem sem título de moradia.`],
    ['serv', 'Serviços', lim(S.sat), `${Math.round(S.sat * 100)}% do que o povo pede está atendido.`],
    ['anda', 'Transporte', year() < 1950 ? lim(S.need.circulacao ?? .7) : lim(1 - S.jam), S.jam > .4 ? 'O trânsito para nas horas de pico.' : `${Math.round((S.cole || 0) * 100)}% das viagens são coletivas.`],
    ['nat', 'Natureza', lim(.75 * (mt ? m1 / mt : 1) + .25 * (1 - (S.suja || 0) * 3)), `Restam ${mt ? Math.round(Math.min(1, m1 / mt) * 100) : 100}% da mata que havia.`],
    ['povos', 'Convivência', lim(.35 + .15 * ald.filter(a => a.trt).length + .15 * ald.filter(a => a.ali).length + .06 * ald.length - .12 * (R.exp || 0) - .05 * ((R.per || 0) + (R.fo || 0))), ald.length ? `${ald.length} ${ald.length > 1 ? 'aldeias seguem' : 'aldeia segue'} em suas terras.` : 'Nenhuma aldeia resistiu na região.'],
    ['mem', 'Memória', lim(hist / 8 + (S.tomb ? .15 : 0)), `${hist} ${hist === 1 ? 'prédio histórico de pé' : 'prédios históricos de pé'}.`],
    ['cont', 'Contas', lim(.5 + (S.money - S.div * 1.5) / (2400 * price())), S.div > 0 ? `Deve ${Math.round(S.div)} contos.` : 'Sem dívidas.']
  ];
  const s = l.slice().sort((a, b) => b[2] - a[2]), T1 = { lar: 'Uma cidade com lugar para todos', serv: 'Uma cidade que cuida', anda: 'Uma cidade que anda', nat: 'Uma cidade dentro da mata', povos: 'Uma cidade de muitos povos', mem: 'Uma cidade que se lembra', cont: 'Uma cidade de contas em dia' }, T2 = { lar: 'falta teto com título', serv: 'os serviços não chegam a todos', anda: 'o trânsito cobra o seu preço', nat: 'a mata ficou na lembrança', povos: 'os primeiros donos da terra pagaram caro', mem: 'o passado foi ao chão', cont: 'a dívida ficou para os netos' };
  return { l, t: T1[s[0][0]], mas: s[s.length - 1][2] < .5 ? T2[s[s.length - 1][0]] : '' };
}
// ---------- De 1500 a 1750: a frota do reino, pau-brasil, açúcar, corsários e entradas ao sertão. Só em partidas que começam em 1500 ----------
const COLONIA = () => S.ini < 1750, COLON = { pau: 1, acu: 1, caf: 1 };
const PXPAU = [[1500, 1.5], [1560, 1.2], [1650, .7], [1750, .4]], PXACU = [[1532, 1.8], [1600, 2.6], [1650, 2.3], [1700, 1.6], [1808, 1.4]];
const PXCAF = [[1800, 1.4], [1860, 2], [1920, 2.2], [1932, .9], [1960, 1.4], [2030, 1.8]], QCAF = [[1800, 0], [1825, .35], [1860, 1], [1930, 1], [1970, .6], [2030, .6]];
const cafe = () => year() < 1800 ? 0 : Math.min(60, list('roca').filter(b => S.zone[b.i] === Z.LAVOURA).length * .22) * curva(QCAF, year()) * (S.seca > 0 ? .6 : 1);
const pxCol = k => curva(k === 'pau' ? PXPAU : k === 'caf' ? PXCAF : PXACU, year()) * Math.max(1, price() * .8);
const escambo = () => S.ald.filter(a => a.com || a.ali).length; // aldeias que cortam e trazem o pau-brasil em troca de ferramentas
const pauDe = b => b.ob || b.h ? 0 : Math.min(9, matasDe(b.i, 9) * .11) * (.35 + .4 * Math.min(2, escambo()));
const rocasDe = (b, r = 9) => { let n = 0; for (const o of list('roca')) if (dist(o.i, b.i) <= r) n++; return n; };
const acuDe = b => b.ob || b.h || !COLONIA() || year() < 1532 || year() >= 1808 ? 0 : Math.min(9, rocasDe(b, alc(b)) * .8) * (S.seca > 0 ? .6 : 1);
const cargaNau = () => 14 + 30 * ativos('feitoria').length + 60 * ativos('porto').length + 30 * ativos('estaleiro').length;
const regraVelha = () => S.fazV === 'antiga' && !tem('fazenda'); // partida antiga sem nenhuma sede: café e açúcar seguem como eram
function colheCol() { // produção do trimestre
  const p = { pau: 0, acu: 0, caf: 0 }, rv = regraVelha(); for (const b of ativos('fazenda')) if (b.cul === 'caf' || b.cul === 'acu') p[b.cul] += rendeFaz(b); else if (b.cul === 'soja') S.money += rendeSoja(b); if (rv) { p.caf = cafe(); for (const b of ativos('engenho')) p.acu += acuDe(b); }
  if (COLONIA()) for (const b of ativos('feitoria')) p.pau += pauDe(b); for (const k in p) if (!p[k] && !S.est[k] && !(COLONIA() && k !== 'caf')) { delete p[k]; if (S.com[k]) S.com[k].p = 0; }
  for (const k in p) { S.est[k] = Math.min(armazem(k), (S.est[k] || 0) + p[k]); S.com[k] = { p: p[k], c: 0, i: 0, x: 0, so: 0 }; }
}
function rotaMar() { // do horizonte até a praia mais perto do marco zero
  const P = new Int32Array(N).fill(-2), q = []; for (let i = 0; i < N; i++) if (S.ter[i] === T.MAR && (X(i) === 0 || Y(i) === 0 || X(i) === W - 1 || Y(i) === H - 1)) { P[i] = -1; q.push(i); } let at = -1, bd = 1e9;
  for (let k = 0; k < q.length; k++) { const i = q[k], d = dist(i, S.center), x = X(i), y = Y(i); if (d < bd) { bd = d; at = i; } for (const [a, b] of LIGA) { if (!inside(x + a, y + b)) continue; const j = I(x + a, y + b); if (P[j] === -2 && S.ter[j] === T.MAR) { P[j] = i; q.push(j); } } } if (at < 0) return null;
  const p = []; for (let i = at; i !== -1; i = P[i]) p.push(i); const raso = i => { let v = 0; around(i, 3, j => { if (S.ter[j] !== T.MAR) v = 1; }); return v; }; for (let k = 0; k < 9 && p.length > 14 && raso(p[0]); k++) p.shift(); return p.reverse(); // fundeia ao largo, sem encalhar
}
const VELNAU = 2.8;
function chegaNau(t, f = 0, perto = 0) { let p = rotaMar(); if (!p || p.length < 3) return null; p = p.slice(-Math.max(14, Math.round(16 * VELNAU * passoAg()))); /* surge no horizonte a umas 16 semanas do porto */ const n = { id: S.nf = (S.nf || 0) + 1, t, f, p, g: perto ? p.length - 1 : 0, g0: perto ? p.length - 1 : 0, s: perto ? 14 : 0, i: p[0] }; if (f) n.f0 = f; S.naus.push(n); if (t === 'corsario' || t === 'esquadra') { S.corT = S.tick; log(t === 'esquadra' ? 'Uma esquadra de guerra aparece no horizonte.' : 'Velas desconhecidas no horizonte. Podem ser corsários.', 'mau', p[p.length - 1]); } return n; }
function naus() { // uma semana no mar
  if (!S.naus.length) return; vidaMar(); for (const n of S.naus) { const L = n.p.length - 1, v = VELNAU * passoAg(); n.g0 = n.g; if (n.bt) n.bt--; if (n.volta) { n.g = Math.max(0, n.g - v); if (!n.g) n.fim = 1; } else if (n.g < L) { n.g = Math.min(L, n.g + v); if (n.g === L) aporta(n); } else if (n.f && !n.ok) { n.s++; if (n.s > 7) decideNau(n.id, 0); else if (n.s % 2 === 0 && !S.evt.includes('nau:' + n.id)) S.evt.push('nau:' + n.id); } else if (--n.s <= 0) n.volta = 1; n.i = n.p[Math.round(n.g)]; }
  S.naus = S.naus.filter(n => !n.fim);
}
function aporta(n) {
  n.s = 5; if (n.t === 'merc') { n.s = 3; const p = parc(n.q); if (p && !emGuerra(p) && !S.ocup) negocia(p, n); return; } if (n.f) { n.s = 0; S.evt.push('nau:' + n.id); return; } let cb = cargaNau(), v = 0; const l = []; for (const k of ['acu', 'pau']) { const q = Math.min(cb, Math.floor(S.est[k] || 0)); if (q < 1) continue; cb -= q; S.est[k] -= q; v += q * pxCol(k); l.push(`${q} de ${COM[k].n.toLowerCase()}`); }
  v = Math.round(v); S.money += v; S.frotaR = (S.frotaR || 0) + v; const y = year(), g = desembarca(gentePorNavio(), n.i); /* b.hs: gente de verdade, que desce do navio (chegada.js) */ S.est.fer = Math.min(armazem('fer'), (S.est.fer || 0) + 6); S.est.tec = Math.min(armazem('tec'), (S.est.tec || 0) + 3);
  log(`A frota do reino traz ${g ? `${g} pessoas, ferro e panos` : 'ferro e panos. Ninguém quis ficar: a fama da cidade anda ruim'}.${l.length ? ` Leva ${l.join(' e ')} e deixa ${v} contos.` : ' Volta com o porão vazio: falta pau-brasil ou açúcar para vender.'}`, l.length ? 'bom' : '', n.i);
}
const defMar = () => (.5 + S.pop / 160 + 2.4 * ativos('casaforte').length + 4 * somaF('bateria') + 6 * ativos('fortaleza').length + 7 * somaF('fortemar') + 13 * somaF('barra') + 2 * ativos('forte').length + 1.2 * ativos('torre').length + 1.6 * ativos('guarda').length + (dentro(S.center) ? 1.2 : 0) + (S.ald.some(a => a.ali) ? 2 : 0)) * (fx('vigia') ? 1.5 : 1);
const chanceNau = n => Math.max(.05, Math.min(.95, defMar() / (defMar() + n.f))), resgate = n => Math.round(Math.max(12 * price(), S.money * .1 + n.f * 5 * price()) / 5) * 5;
function decideNau(id, k) {
  const n = S.naus.find(q => q.id === id); if (!n || n.ok) return ''; const quem = n.t === 'esquadra' ? 'Os invasores' : 'Os corsários';
  if (n.t === 'esquadra') { const sai = () => { n.ok = 1; n.volta = 1; S.evt = S.evt.filter(e => e !== 'nau:' + id); needs(); economy(); }, p = parc(n.q);
    if (k === 1) { const c = resgate(n) * 2; if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos para comprar a paz.`; S.money -= c; if (p) { p.gue = 0; p.r = 32; } S.inv = S.inv.filter(q => q.q !== n.q); bump(-3); S.msg = 'A paz custa caro, e a esquadra levanta âncora.'; log(S.msg, 'marco', n.i); sai(); return ''; }
    if (k === 2) { S.ocup = { q: 'est', de: n.q, n: Math.round(n.f), t: S.tick, ate: S.tick + 10 + r2i(10) }; bump(-6); S.msg = 'A cidade abre as portas sem luta. Outra bandeira sobe no mastro do largo.'; log(S.msg, 'mau', S.center); S.evt.push('ocup'); sai(); return ''; }
    const f = investe('est', Math.max(4, Math.round(n.f)), { de: n.q, mar: n.i }); if (f) { S.msg = `${f.n} soldados desembarcam e marcham para o largo. Mande a tropa ao encontro deles.`; sai(); return ''; } }
  if (k === 1) { const c = resgate(n); if (c > S.money) return `Faltam ${c - Math.floor(S.money)} contos para o resgate.`; S.money -= c; bump(-2); S.msg = `${quem} contam o dinheiro e levantam âncora.`; }
  else if (k === 2) { for (const q of ['ali', 'pau', 'acu', 'mad']) S.est[q] = (S.est[q] || 0) * .45; bump(-3); S.msg = `O povo espera na mata. ${quem} levam mais da metade do que havia guardado, mas ninguém morre.`; }
  else if (rn2() < chanceNau(n)) { const v = Math.round((10 + n.f * 4) * price()); S.money += v; bump(6); S.msg = `${quem} são repelidos. O que largaram na praia vale ${v} contos.`; }
  else { const v = Math.round(Math.max(0, S.money) * .22), l = list('casa').filter(h => !dentro(h.i)).sort((a, b) => dist(a.i, n.i) - dist(b.i, n.i)).slice(0, Math.min(1 + r2i(3), Math.floor(list('casa').length / 6))); S.money -= v; S.est.pau = S.est.acu = 0; S.est.ali = (S.est.ali || 0) * .6; let m = 0; for (const h of l) { m += matar(h, .15); perde(h); } bump(-7); S.msg = `${quem} vencem na praia: levam ${v} contos e o que havia para vender${l.length ? `, e queimam ${l.length} ${l.length > 1 ? 'casas' : 'casa'}` : ''}.`; }
  if (!k) { n.bt = 6; n.rep = /repelidos/.test(S.msg) ? 1 : 0; } /* b.hs: a saída é debaixo de fogo */ n.ok = 1; n.volta = 1; S.evt = S.evt.filter(e => e !== 'nau:' + id); log(S.msg, k ? '' : /repelidos/.test(S.msg) ? 'marco' : 'mau', n.p[n.p.length - 1]); if (S.anais && k) S.anais.push([year(), S.msg, 2]); needs(); economy(); return '';
}
function mares() { // a cada trimestre
  if (!COLONIA() || !S.fund || !temMar() || year() >= 1808) return; const y = year(); if (S.tick % 4 === 1 && !S.ocup && !S.naus.some(n => n.t === 'frota')) chegaNau('frota');
  if (tem('colegio')) for (const a of S.ald) if (a.con && a.rel < 60) a.rel = Math.min(60, a.rel + .35);
  if (y >= 1510 && y < 1757 && S.pop >= 45 && S.tick - (S.corT ?? -99) > 20 && !S.ocup && !S.naus.some(n => n.f) && rn2() < (.013 + (y >= 1580 && y < 1654 ? .012 : 0) + Math.min(.01, ((S.est.acu || 0) + (S.est.pau || 0)) / 9000)) * dif().des) chegaNau('corsario', 2 + rn2() * 3 + Math.min(11, (y - 1500) / 14));
}
function achaOuro(perto) { // um veio novo de ouro perto do ponto dado
  let at = -1, best = -1e9; for (let k = 0; k < 900; k++) { const i = r2i(N); if (!livreMina(i) || S.rec[i] || S.al[i]) continue; const d = dist(i, perto); if (d > 30) continue; const v = -d + (S.ter[i] === T.MORRO ? 8 : 0) + rn2() * 6; if (v > best) { best = v; at = i; } } if (at < 0) return -1;
  let m = 4 + r2i(3); S.rec[at] = 1; around(at, 2, j => { if (m > 0 && livreMina(j) && !S.rec[j] && rn2() < .6) { S.rec[j] = 1; m--; } }); revela(at, 5); log('Os exploradores acham ouro no leito de um ribeirão.', 'marco', at); return at;
}
const conhOuro = () => { let n = 0; for (let i = 0; i < N; i++) if (S.rec[i] === 1 && sabe(i)) n++; return n; };
Object.assign(FATOS, {
  dono: { y: 1532, j: 14, q: 0, min: 20, n: 'A terra ganha um dono', p: 'O rei repartiu a costa e entregou esta parte a um fidalgo que nunca a viu. A vila agora tem dono no papel e muito o que fazer na prática.', o: [
    ['Distribuir terras', 'Chão de graça a quem vier plantar: bem mais gente nos navios por vinte anos.', 60, () => { liga('sesmaria', 20); bump(2); }], ['Pedir ajuda para o engenho', 'Ele manda 150 contos.', 0, () => { S.money += 150; }], ['Seguir como está', 'Nada muda.', 0, () => {}]] },
  enviado: { y: 1548, j: 14, q: 1, min: 20, n: 'Um enviado do governo', p: 'Desembarca um homem de chapéu caro, com um livro de contas e muitas perguntas. Quer saber do que a vila precisa.', o: [
    ['Pedir gente de ofício', 'Oito famílias de carpinteiros, ferreiros e pedreiros.', 0, () => { S.acc += 8; }], ['Pedir armas para a costa', 'A defesa cresce pela metade por trinta anos.', 40, () => { liga('vigia', 30); }], ['Não pedir nada', 'Ele elogia a economia e vai embora.', 0, () => { bump(1); }]] },
  inimigos: { y: 1578, j: 16, q: 2, min: 20, n: 'O reino arranja inimigos', p: 'Uma briga entre reis, do outro lado do mar, muda a lista de quem é amigo. Os mares ficam mais perigosos.', o: [
    ['Reforçar a costa', 'Vigias e pólvora por trinta anos.', 80, () => { liga('vigia', 30); relP(parc('norte'), -14); }], ['Mandar cartas aos dois lados', 'Mantém os velhos fregueses.', 25, () => { relP(parc('sul'), 8); }], ['Esperar para ver', 'Quem comprava aqui passa a desconfiar.', 0, () => { relP(parc('norte'), -20); }]] },
  rei: { y: 1636, j: 16, q: 3, min: 60, n: 'O reino tem um novo rei', p: 'A notícia demora meses, mas chega, com ordem de tocar os sinos.', o: [
    ['Fazer festa na praça', 'Três dias de sinos e fogueira.', 45, () => { bump(6); }], ['Pedir alívio no tributo', 'O rei novo quer amigos: tributo pela metade por dez anos.', 0, () => { liga('alivio', 10); }], ['Mandar só uma carta', 'Nada muda.', 0, () => {}]] },
  ouro: { y: 1690, j: 14, q: 1, min: 60, n: 'Febre do ouro', p: 'Gente que nunca viu uma mina fala em pepitas do tamanho de feijão. Metade da vila quer largar tudo e partir.', o: [
    ['Organizar uma entrada', 'A cidade paga a viagem e fica sabendo onde está o ouro.', 110, () => { achaOuro(S.center); bump(2); }], ['Proibir a partida', 'Todos ficam, de má vontade.', 0, () => { bump(-6); }], ['Deixar partir', 'Uma em cada dez pessoas vai embora. Um dia, notícias voltam.', 0, () => { for (const h of list('casa')) h.p = Math.max(1, h.p * .9); achaOuro(S.center); }]] },
  quinto: { y: 1714, j: 16, q: 2, min: 60, n: 'O reino aperta a cobrança do ouro', p: 'Uma parte de cada cinco vai para o rei. Quem minera esconde, quem cobra desconfia.', o: [
    ['Cobrar com rigor', 'O reino agradece com 160 contos. O povo, não.', 0, () => { S.money += 160; bump(-6); levanta('donos', 66); }], ['Negociar uma quantia fixa', 'A cidade paga a diferença e segue em paz.', 90, () => { bump(3); }], ['Fechar os olhos', 'O contrabando corre solto, e o caixa encurta.', 0, () => { S.money -= Math.min(S.money * .1, 60); bump(1); }]] },
  cafe: { y: 1722, j: 18, q: 1, min: 60, n: 'Sementes na bagagem', p: 'Um viajante traz mudas de uma planta de frutinhas vermelhas. Diz que em outras terras já se faz fortuna com ela.', o: [
    ['Plantar nas lavouras', 'Uma bebida nova para vender: 5% mais renda no comércio, para sempre.', 50, () => { S.cafe = 1.05; }], ['Plantar um pé na praça', 'O povo adora a novidade.', 0, () => { bump(3); }], ['Passar adiante', 'Outro lugar fará fortuna com isso.', 0, () => {}]] }
});
if (typeof module !== 'undefined') module.exports = { social, sc, rendaDe, postosT, favelas, favela, opQuote, pacQuote, socQuote, chanceOp, crimeEm, dominioDe, presenca, occupations, denUrb, cinza, verdeNovo, adensado, urbaniza, terrasAld, passoAg, folgaT, peSerra, desceMinas, nLoc, cuidaLocal, locQuote, baleias, fazendas, fazDe, cultDe, rocasF, terrasF, rendeFaz, cultiva, bracos, vistaE, rocas, anoFato, PARC, parc, relP, negocia, parceiros, parceria, agrada, declara, guerra, pazQuote, emGuerra, FORCAS, investe, tomaCidade, retoma, chanceRet, liberta, invasoes, vidaMar, SIT, situacoes, resolve, resgB, levanta, custoS, feraN, feraD, soldados, cafe, temG, feras, esquadras, enviarTropa, milicia, mares, naus, chegaNau, decideNau, chanceNau, resgate, defMar, rotaMar, pauDe, acuDe, cargaNau, achaOuro, conhOuro, colheCol, explHa, velho, price, lei, kill, economy, custoF, idosos, folego, addShop, LEVA, GERA, MORA, RITMO, semanaMs, CARROS, transito, energia, exodo, juventude, conjuntos, fatos, FATOS, decide, livro, moderna, fx, IDOSOS, curva, RENDE, calorao, ini, anoDe, carne, mataCaca, cacada, parciais, muroFecha, route, porta, barra, emboscada, muroFecha, temPortao, cercado, linhaR, cardumesRio, semAcesso, aPe, obraLivre, matCol, gastaCol, zonaDQuote, zonaD, matDe, matEvo, matVia, faltaMat, textoFalta, comprar, compraQuote, vendeT, modernizar, sabe, revela, conhecido, LOCAIS, EXPL, explQuote, explFalta, banca, explSeis, desbrava, vezGrave, quieta, altoDe, rumo, perigos, perdasExpl, vezAld, fezAld, explorar, voltarExpl, desbrava, contato, responde, manda, diplomacia, diplFalta, diplQuote, povos, bandos, batalha, emissarios, aldeia, conhece, guerraDe, rixa, oferta, tracos, get S() { return S; }, guarda, estoques, armazem, trava, escoa, perto, cargas, carreto, bosqueQuote, plantarBosque, covVerde, VERDE, DIF, EPI, RURAL, rurQuote, melhoraRural, alaga, enchente, clima, epidemias, dqQuote, buildDq, rocas, colhe, safra, girar, velhice, reformar, redeEsg, redeAgua, aguQuote, denQuote, adensar, quadraDe, DENS, POLT, plt, ajustar, homens, alistar, treino, efetivo, faltamR, equipo, MOD3, frete, esgQuote, poluicao, sujoEm, sujoPerto, ruaDe, preenche, setZone, planeja, alinhaFim, ficha, eficiencia, humorCasa, peixe, pesqueiro, cardumes, comercio, livreMina, nomeInd, nomeCidade, rumoVia, encaixe, TAM, ESTILOS, calado, navega, temMar, frete, around, put, pedidos, PEDE, COBRE: () => COBRE, needs, novo, tick, passo, migrar, falta, faltaEvo, todos, act, build, buildRoad, setZone, members, quote, list, canBuild, cost, roadQuote, year, PUB, Z, get W() { return W; }, get H() { return H; }, get N() { return N; }, I, X, Y, route, trailFrom, buildMuro, tombar, converter, convQuote, modernizar, modQuote, MOD, MOD2, teto, sobe, LOTA, buildLuz, corte, matasDe, ativos, nomeB, dentro, memoria, lei, LEIS, zoneQuote, SERV: () => SERV, procura, expedicao, expFalta, fundar, podeFundar, covas, avalia, aldeia, invasor, enviarTropa, milicia, defesa, humor, emprestar, quitar, reagir, decretar, replantar, COM, DEC, OPO, concede, REC, T, credito, free, dist };

"""Que família de receita ergue cada construção e com quais materiais.
Fonte da lista: Cidade viva 3D, versão 25b030a, só como referência de época, renda e lugar.
Formato: nome | família | paredes possíveis | coberturas possíveis"""
R = 'reboco'; RR = 'reboco_rustico'; P = 'parede'; T = 'telha'
CASAS = f'''
Casa de porta e janela|casario|{R} {RR}|telha
Casa de fachada estreita|casario|{R} {RR} azulejo|telha
Cortiço|casario|{RR} descascado tijolo_velho|telha zinco
Vila operária|casario|tijolo_velho {R}|telha
Casa de tábuas|popular|tabua tabua_pintada|telha zinco
Casa geminada popular|bairro|{R} {P}|telha
Casa de laje com puxadinho|popular|{RR} bloco|concreto zinco
Sobrado de tijolo aparente|popular|bloco tijolo|concreto zinco
Predinho sem elevador|predio_antigo|{P} {RR} pastilha|telha concreto
Pensão de ladeira|casario|{R} tabua_pintada|telha
Casa rosa de bairro|bairro|{R} {RR}|telha
Barraco de zinco|popular|zinco zinco_velho tabua|zinco zinco_velho
Barraco sobre estacas|popular|tabua zinco_velho|zinco_velho palha
Casa de bloco sem reboco|popular|bloco bloco_concreto|zinco concreto
Casas empilhadas|popular|bloco {RR} bloco_concreto|concreto zinco
Casa com laje de festa|popular|{RR} bloco pastilha|concreto zinco
Venda da viela|popular|{RR} bloco|concreto zinco
Barraco de três pisos|popular|tabua zinco_velho bloco|zinco_velho
Casa de periferia com muro|popular|{RR} bloco_concreto {P}|telha zinco
Meia-morada|casario|{R} {RR}|telha
Sobrado de azulejos|casario|azulejo|telha
Casa de platibanda|casario|{R} {RR}|telha
Chalé de lambrequim|bairro|{R} tabua_pintada tijolo_velho|telha
Bangalô|bairro|{R} pedra {RR}|telha
Sobrado geminado|bairro|{R} {P} tijolo|telha
Casa de telhado borboleta|moderna|{P} pedra_cinza madeira|concreto metal
Casa de cobogó|moderna|{P} pastilha tijolo|concreto telha
Casa com garagem e grade|bairro|{P} pedra_cinza {RR}|telha
Sobrado de condomínio|bairro|{P} revestimento|telha concreto
Casa contêiner|moderna|metal zinco madeira|metal grama
Casa térrea de bairro novo|bairro|{P} revestimento|telha
Casa ecológica|moderna|taipa madeira musgo|grama metal
Casa de esquina com quintal|bairro|{R} {P}|telha
Solar de pedra|casario|pedra cantaria {R}|telha
Palacete eclético|palacete|{R} cantaria marmore|ardosia telha
Palacete de mansarda|palacete|cantaria {R}|ardosia
Casarão neocolonial|palacete|{R} {RR} azulejo|telha
Casarão de enxaimel|palacete|{R} tijolo_velho|ardosia telha
Mansão modernista|moderna|{P} travertino pedra_cinza|concreto
Mansão de colunas|palacete|{P} marmore|telha
Casa de vidro|moderna|vidro_alto madeira concreto|concreto grama
Casa de concreto aparente|moderna|concreto madeira|concreto
Casa de pau a pique|rural|taipa|palha
Casa de colono|rural|{RR} tabua|telha
Casa bandeirista|rural|taipa {RR}|telha
Casa-grande|rural|{RR} pedra {R}|telha
Sede de café|rural|{R} pedra|telha
Fazenda de alpendre|rural|{RR} {R}|telha
Casa enxaimel de colônia|rural|tijolo_velho {R}|telha
Casa de madeira com varanda|rural|tabua tabua_pintada|telha zinco
Sítio moderno|rural|{P} tijolo|telha
Fazenda de vidro e madeira|moderna|vidro_alto madeira pedra_cinza|metal telha
Casa rural nova|rural|{P} {RR}|telha
Casarão de fazenda de gado|rural|{R} pedra|telha
Casa de pescador|rural|tabua_pintada {RR} taipa|palha telha
Casa de veraneio|bairro|{P} madeira|telha
Chalé alpino|bairro|madeira pedra_cinza|telha ardosia
Casa de pedra da serra|rural|pedra pedra_cinza|telha ardosia
Prédio de rendimento|predio_antigo|{R} cantaria azulejo|telha zinco
Edifício de esquina com cúpula|predio_antigo|cantaria {R}|metal ardosia
Edifício art déco|predio_antigo|{P} granilite travertino|concreto
Conjunto popular em lâmina|predio|{P} {RR} tijolo|concreto
Prédio de quitinetes|predio|{P} pastilha|concreto
Edifício de pilotis|predio|{P} pastilha concreto|concreto
Prédio de pastilhas|predio|pastilha|concreto
Torre com varandas redondas|predio|{P} pastilha tijolo|concreto
Residencial de varanda ampla|predio|{P} revestimento|concreto
Torre de alto padrão|predio|granito travertino {P}|concreto
Edifício-jardim|predio|concreto madeira musgo|grama
Edifício à beira-mar|predio|{P} pastilha porcelanato|concreto
Habitação social contemporânea|predio|{P} concreto tijolo|concreto
Bloco popular com sacadas|predio|{P} {RR}|telha concreto
'''
LOJAS = f'''
Venda de secos e molhados|casario|{RR} {R}|telha
Botequim|loja|{R} azulejo|telha
Armazém de bairro|loja|{R} tijolo_velho|telha
Mercadinho|loja|{P} {RR}|zinco concreto
Loja de rua com porta de aço|loja|{P} pastilha|concreto zinco
Padaria|loja|{R} azulejo {P}|telha concreto
Botica e farmácia|loja|{R} {P} porcelanato|telha concreto
Loja de tecidos|casario|{R} azulejo|telha
Magazine|predio_antigo|cantaria {P}|concreto
Lanchonete de esquina|loja|{P} pastilha metal|concreto
Posto de gasolina|loja|{P} metal|metal concreto
Supermercado|loja|{P} metal|metal
Mercado da esquina com moradia|loja|{R} {P}|telha
Confeitaria|casario|{R} marmore|telha
Joalheria|loja|marmore granito {R}|concreto telha
Butique|loja|{P} travertino|concreto
Galeria comercial|loja|{P} granilite pastilha|concreto
Concessionária|loja|vidro_alto metal|metal
Café com mesas na calçada|loja|{R} tijolo madeira|telha concreto
Loja conceito|loja|concreto vidro_alto madeira|concreto grama
Venda de estrada|rural|taipa {RR} tabua|telha palha
Bar de praia|rural|madeira tabua_pintada|palha
Edifício de escritórios antigo|predio_antigo|cantaria {R}|ardosia concreto
Edifício comercial déco|predio_antigo|{P} travertino granilite|concreto
Edifício de lâminas de sol|predio|{P} concreto|concreto
Torre de escritórios|predio|vidro_alto granito concreto|concreto
Torre espelhada torcida|predio|vidro_alto metal|metal
Centro empresarial verde|predio|vidro_alto musgo madeira|grama
Casa de comércio em sobrado|casario|{R} azulejo pedra|telha
Edifício comercial popular|predio|{P} pastilha|concreto
Ferraria|galpao|pedra tabua|telha
Carpintaria|galpao|tabua tijolo_velho|telha zinco
Olaria pequena|galpao|tijolo_velho taipa|telha
Oficina mecânica|galpao|bloco_concreto {RR}|zinco
Oficina de tijolo|galpao|tijolo_velho|telha zinco
Ateliê e oficina criativa|galpao|tijolo metal concreto|metal
'''
# Prédios da cidade: chave do jogo de referência -> família | paredes | coberturas
PUBLICOS = {}
def _p(chaves, fam, par, cob):
    for c in chaves.split(): PUBLICOS[c] = (fam, par.split(), cob.split())
_p('ermida capela igreja', 'templo', 'reboco pedra cantaria', 'telha')
_p('catedral', 'templo', 'cantaria marmore', 'ardosia metal')
_p('convento colegio', 'templo', 'reboco_rustico pedra', 'telha')
_p('camara cartorio tesouro correio alfandega donatario fundicao secretaria escola liceu botica hospital asilo', 'publico_antigo', 'reboco cantaria pedra', 'telha')
_p('forum palacio prefeitura minind mincom museu biblioteca teatro faculdade', 'publico_classico', 'cantaria marmore reboco', 'ardosia metal telha')
_p('universidade clinica maternidade pesquisa cinema telefone delegacia prisao bombeiros quartel posto', 'publico_classico', 'reboco tijolo_velho parede', 'telha concreto')
_p('centro regional polotec shopping edificio conjunto defesac', 'publico_moderno', 'parede concreto vidro_alto granito', 'concreto grama')
_p('fortaleza forte fortemar fronteira barra bateria casaforte torre guarda', 'fortificacao', 'pedra cantaria pedra_cinza', 'pedra telha')
_p('patiocg garagem cocheira', 'galpao', 'tijolo_velho', 'zinco telha')
_p('galpaolog', 'galpao', 'metal concreto', 'zinco')
_p('mulas', 'rural', 'taipa tabua', 'palha telha')
_p('porto fluvial pesca estaleiro armazem silo celeiro bondes coleta matadouro usina', 'galpao', 'tijolo_velho pedra tabua metal', 'telha zinco')
_p('estacao terminal metro vlt aeroporto', 'transporte', 'tijolo_velho parede vidro_alto', 'metal zinco concreto')
_p('viaduto subest eolico solar tvtorre esgoto eta reservat recicla captacao', 'engenharia', 'concreto metal parede', 'concreto metal')
_p('madeireira caca feitoria farinha rancho curral engenho fazenda alquimista', 'rural', 'tabua taipa pedra reboco_rustico', 'palha telha')
_p('poco chafariz lavadouro fossa sumidouro acude feira', 'obra_de_pedra', 'pedra cantaria', 'telha pedra')
_p('estadio campo', 'esporte', 'concreto parede', 'metal grama')
_p('jardim pracinha horto parque bosque parquelin bici', 'area_verde', 'cantaria madeira', 'grama')
_p('lampiao rede encan', 'rede_de_rua', 'metal', 'metal')
_p('ouro pedra_mina argila ferro carvao petroleo madeira_mina', 'galpao', 'tabua tijolo_velho pedra', 'zinco telha')

def linhas(t): return [l.split('|') for l in t.strip().split('\n')]
PRONTAS = {"casario", "predio", "templo", "publico_antigo", "publico_classico", "publico_moderno", "fortificacao", "galpao", "transporte", "engenharia", "rural", "obra_de_pedra", "esporte", "palacete", "predio_antigo", "popular", "bairro", "moderna", "loja"}   # famílias que já têm receita escrita

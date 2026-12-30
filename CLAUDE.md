# Marco Zero: notas para o Claude

- Projeto independente. O repositório `cidade-viva-3d` serve só para consulta: nunca altere nada nele. Nenhuma decisão de um projeto vale para o outro.
- Plano: https://claude.ai/artifact/UXWPFzrG9vCx5BipdhbmyV (seis etapas; cada uma só começa se a anterior for aprovada no PC com RTX 3080 e no Mac M5).
- João aprova prévias antes de cada construção nova. Decisões dele ficam em `docs/decisoes.md`.
- Prédio nunca é modelo fixo: é receita com sorteio (`receita()` e `constroi()`), e vizinhos não se repetem (`rua()`).
- Prédio histórico (`cena/historico.gd`) nunca é trocado pela passagem dos anos: todo código que substitui construção pergunta antes a `Historico.pode_substituir(id)`.
- Construção nova entra em `dados/cobertura.py`; antes de commitar, rode `python3 testes/cobertura.py`.
- Cor de vértice vai de 0 a 1; para clarear além da foto, use `clara` em `materiais.gd`.
- Texturas entram sem compressão no desenvolvimento (`importer_defaults` em `project.godot`). Para gerar o jogo, é preciso ligar a compressão, que é lenta.
- A partida: ver `docs/partida.md`. As regras em `regras/` são cópia; toda mudança nelas leva a marca `b.hs` ou vai em `servidor2.js`.
- Em GDScript, `if a: x; if b: y` seguido de `else` numa linha nova prende o `else` ao último `if`: abra o bloco.
- Sombras aproximadas e água sem espelho no jogo, por decisão do João. O bairro de teste continua em `principal.tscn`.
- Textos em português do Brasil.
- Praça por níveis: `S.pn`, `PRACA`, `nivelDe(k)` e `sobePraca()` em `regras/sim.js`. Construção nova entra sozinha no nível do ano dela (`nivelAno()`); exceção vai em `NIVP`. Partida antiga recebe o nível do ano em `migrar()`. Casas seguem o gosto da época da praça (`anoCasa()`).
- `pay()` e `gasta()` recebem o preço como `{ m: contos }`. Um número solto transforma o tesouro em nada.
- Fotos da bandeja em `interface/obras/`: refaça com a cena `miniaturas` do estúdio quando um prédio público mudar de desenho.
- Peixe a menos de 0,35 m da superfície vira espuma no desenho da água.

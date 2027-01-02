// Escolas por vagas, por decisão do João: não há raio de ação. Um quinto da cidade está sempre em idade escolar, e quem tem vaga é atendido, more onde morar.
const IDADE_ESC = .2, VAGAS_ESC = { convento: 50, colegio: 90, escola: 150, liceu: 400, universidade: 1500, faculdade: 500 }, TURMAS = [[1890, 1], [1950, 2], [9999, 4]]; // turmas maiores e mais turnos com o tempo
const vagasEsc = b => b.ob || b.h || !VAGAS_ESC[b.k] ? 0 : Math.round(VAGAS_ESC[b.k] * (b.k === 'colegio' ? 1 : TURMAS.find(t => year() < t[0])[1]) * zeloP(b) * lot(b) / 10) * 10; // sem professor, sem vaga
const NIVEL_ESC = [['escola', 'colegio', 'convento'], ['liceu', 'universidade', 'faculdade']], vagasNivel = n => NIVEL_ESC[n].flatMap(k => list(k)).reduce((a, b) => a + vagasEsc(b), 0);
const alunos = () => Math.round(S.pop * IDADE_ESC), vagasTot = () => Object.keys(VAGAS_ESC).flatMap(k => list(k)).reduce((a, b) => a + vagasEsc(b), 0);
const ensino = () => S.pop > 0 ? Math.min(1, vagasTot() / Math.max(1, alunos())) : 1; // parte das crianças com vaga
const temVaga = h => hash(h.i, 811) < ensino(); // quais famílias conseguiram: sorteio fixo por casa
const faltaVagas = () => Math.max(0, alunos() - vagasTot());

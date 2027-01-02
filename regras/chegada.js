// Gente que desembarca dos navios: desce na praia, anda até a praça e ergue casa, uma família por vez. Antes, a frota só somava uma fração de família escondida.
// S.cheg: [{ id, n: pessoas, p: caminho, g, i, s: semanas de espera }]
const NAVIO_N = [[1500, 5], [1532, 8], [1580, 11], [1640, 16], [1700, 22], [1760, 28], [1808, 34], [1880, 60], [1930, 50], [1960, 24]]; // pessoas por navio, conforme o ano
function gentePorNavio() { // a fama da cidade corre o mar: fome, desgosto e falta de trabalho afastam; vaga sobrando atrai
  const v = Math.max(.45, folego()) * atraiVaga() * (S.ali < .7 ? .45 : 1) * (S.support < 35 ? .6 : 1) * (dec('quarentena') ? .25 : dec('embargo') ? .6 : 1) * (S.epi ? .5 : 1) * (fx('sesmaria') ? 1.8 : 1) * (.8 + .45 * rn2());
  if ((S.support < 30 || S.ali < .55) && rn2() < .6) return 0; // má fama: quem vem no navio segue para outro porto
  return Math.max(4, Math.round(curva(NAVIO_N, year()) * v)); }
function praiaDe(de) { // a terra mais perto do navio que tenha caminho até a praça
  const pe = aPe(), c = []; for (const k of ['porto', 'cais', 'alfandega']) if (PUB[k]) for (const b of ativos(k)) if (dist(b.i, de) < 30) return route(b.i, S.center, 0, 8);
  around(de, 14, j => { if (pe[j] && S.ter[j] !== T.MORRO) c.push(j); }); c.sort((a, b) => dist(a, de) - dist(b, de)); for (const j of c.slice(0, 40).filter((_, k) => k % 4 === 0)) { const p = route(j, S.center, 0, 8); if (p && p.length > 1) return p; } return null; }
function desembarca(n, de) { if (!(n > 0)) return 0; const p = praiaDe(de) || [S.center]; (S.cheg = S.cheg || []).push({ id: S.nf = (S.nf || 0) + 1, n, p, g: 0, i: p[0], s: 0 }); S.chegN = (S.chegN || 0) + n; return n; }
const marcaCasa = () => { let p = 0; for (const k in S.B) { const b = S.B[k]; if (b.k === 'casa') p += 1 + (b.ad || 0) + (b.l || 1) * 20; } return p; }; // muda quando uma família se instala: casa nova (ainda em obra, sem moradores) ou andar que cresce
function chegadas() { // uma semana
  if (!S.cheg || !S.cheg.length) return; for (const x of S.cheg) { const L = x.p.length - 1;
    if (x.g < L) { x.g = Math.min(L, x.g + 1.3 * passoAg()); x.i = x.p[Math.floor(x.g)]; continue; } x.s++;
    for (let k = Math.max(1, Math.ceil(x.n / 24)); k > 0 && x.n > 0; k--) { // sem madeira no armazém, depois de um mês a família se arranja com palha e pau do mato
      const a = marcaCasa(), m = (S.mot || []).length, pal = x.s > 4; settle(pal); if (marcaCasa() === a) break; if (pal && S.mot.length > m && S.mot[S.mot.length - 1][1] === 'removidos') S.mot[S.mot.length - 1][1] = 'lote'; x.n -= 5; }
    if (x.n > 0 && x.s > 40) { log(`${Math.round(x.n)} recém-chegados não acham onde morar e seguem viagem.`, 'mau', x.i); x.n = 0; } }
  S.cheg = S.cheg.filter(x => x.n > 0); }

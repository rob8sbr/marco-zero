// ---------- Gente das aldeias: de 50 a 300 moradores, um em cada dez a um em cada cinco é guerreiro ----------
const ALDMIN = 50, ALDMAX = 300;
const agressiva = a => a.per === 'guerreira' || a.per === 'reservada' && hash(a.id * 7 + 3, 977 + S.seed % 997) < .4;
const indole = a => agressiva(a) ? 'agressiva' : 'dócil', parteG = a => agressiva(a) ? .16 + .04 * hash(a.id, 978 + S.seed % 997) : .10 + .03 * hash(a.id, 979 + S.seed % 997);
const guerreiros = a => Math.max(0, Math.round(a.p * parteG(a)) - Math.round(a.bx || 0)); // a.bx: mortos e feridos do último combate
function baixasA(f) { if (!f.al || f.bxd || f.t !== 'ataque') return; f.bxd = 1; const a = aldId(f.al), d = Math.max(0, Math.round((f.n0 || f.n) - f.n)); if (a && d) { a.p = Math.max(20, a.p - d); a.bx = (a.bx || 0) + d; } }
const treguaQuote = f => ({ m: Math.round((15 + f.n * 1.4) * Math.max(1, price() * .8)) });
function tregua(id) { // oferta aos guerreiros a caminho
  const f = alvoVivo(id), a = f && aldId(f.al); if (!a) return 'A ameaça já passou.'; if (f.trg) return 'Eles já recusaram uma oferta.'; const e = pay(treguaQuote(f)); if (e) return e; f.trg = 1;
  if (rn2() < (agressiva(a) ? .38 : .72) + a.rel / 400) { a.medo = S.tick + 8; rel(a, 6); recua(f, `${a.n} aceita os presentes, e os guerreiros voltam para casa.`); } else log(`${a.n} fica com os presentes, mas os guerreiros seguem em marcha.`, 'mau', f.i); return ''; }
function migraAld() { if (S.aldV) return; S.aldV = 1; for (const a of S.ald) a.p = Math.max(ALDMIN, Math.min(ALDMAX, Math.round(a.p * (1 + 1.7 * hash(a.id, 975 + S.seed % 997))))); }
// ---------- Missionários: saem de uma capela, convivem com a aldeia e, se ela aceitar, nasce uma comunidade em volta de uma ermida ----------
// S.mis: { id, b: templo, al, p, g, i, n, f: 'ida' | 'fica' | 'volta', con: 0 a 100 }
const TEMPLOS = ['capela', 'igreja', 'convento', 'colegio', 'catedral'], SANTOS = ['Santo Antônio', 'São Miguel', 'São José', 'Nossa Senhora da Conceição', 'São João', 'Santa Ana', 'São Pedro', 'São Francisco', 'Santa Luzia', 'São Lourenço'];
const missoes = () => S.mis || (S.mis = []), missaoDe = id => missoes().find(x => x.al === id), livreT = b => !missoes().some(x => x.b === b.id), templosLivres = () => TEMPLOS.flatMap(ativos).filter(b => !b.h && livreT(b));
const misQuote = () => ({ m: Math.round(30 * Math.max(1, price() * .8)) });
const recep = a => Math.max(.05, Math.min(.95, .48 + a.rel / 160 + (agressiva(a) ? -.22 : .2) + (a.com ? .08 : 0) + (a.trt ? .08 : 0) - Math.min(.3, (a.inv || 0) * .03) + (hash(a.id, 981 + S.seed % 997) - .5) * .3));
const dizRecep = a => { const r = recep(a); return r > .66 ? 'parece receptiva' : r > .4 ? 'está dividida' : 'não quer estranhos'; };
function misFalta(a) { return !TEMPLOS.some(tem) ? 'Construa uma capela para formar missionários.' : missaoDe(a.id) ? 'Já há uma missão para esta aldeia.' : !templosLivres().length ? 'Cada capela cuida de uma missão por vez. As suas já estão ocupadas.' : S.exp.some(x => x.al === a.id) ? 'Há uma expedição armada contra ela.' : S.tick < (a.misT || 0) ? 'A aldeia mandou os últimos missionários embora. Espere alguns anos.' : ''; }
function enviaMissao(id, bid) {
  const a = aldId(id); if (!a) return 'Esta aldeia já partiu.'; const f = misFalta(a); if (f) return f; const l = templosLivres(), b = l.find(q => q.id === bid) || l.sort((p, q) => dist(p.i, a.i) - dist(q.i, a.i))[0];
  const p = route(b.i, a.i, 0, 8) || route(b.i, a.i, 0, 9) || route(b.i, a.i, 0, 1); if (!p || p.length < 3) return 'Não há caminho até a aldeia.'; const e = pay(misQuote()); if (e) return e;
  missoes().push({ id: S.nf = (S.nf || 0) + 1, b: b.id, al: id, p, g: 0, i: b.i, n: 3, f: 'ida', con: 0 }); log(`Missionários saem ${/^(Igreja|Capela|Catedral)/.test(nomeB(b)) ? 'da' : 'do'} ${nomeB(b).toLowerCase()} rumo a ${a.n}.`, '', b.i); return ''; }
function chamaMissao(id) { const x = missaoDe(id); if (!x) return 'Não há missão nesta aldeia.'; x.f = 'volta'; const a = aldId(id); if (a) log(`Os missionários deixam ${a.n}.`, '', x.i); return ''; }
function chegaMissao(x, a) {
  const r = recep(a); if (rn2() < r) { x.f = 'fica'; x.con = 4; x.t = S.tick; rel(a, 5); a.con = 1; a.novo = 0; log(`${a.n} recebe bem os missionários. A catequese começa.`, 'bom', a.i); return; }
  a.misT = S.tick + 16; if (!agressiva(a) || rn2() < .3) { x.f = 'volta'; rel(a, -5); log(`${a.n} não aceita a pregação e manda os missionários embora.`, 'mau', a.i); return; }
  x.fim = 1; rel(a, -16); bump(-1.5); S.rep.mC = (S.rep.mC || 0) + x.n; log(`${a.n} reage aos missionários: ${x.n} mortos.`, 'mau', a.i); if (a.rel <= -35 && !(a.medo > S.tick) && rn2() < .4 && vezGrave()) { fezAld(1); invasor('ataque', a); } }
function trimMissao(x, a) { // a cada trimestre de convivência
  const r = recep(a); if (a.rel < -30 || a.inv > 8 && rn2() < .18) { a.misT = S.tick + 16; rel(a, -6); x.f = 'volta'; log(`${a.n} se revolta com a cidade e expulsa a missão.`, 'mau', a.i); return; }
  x.con = Math.min(100, x.con + 1.6 + 3.4 * r); if (a.rel < 60) a.rel += .5; if (rn2() < .018) { const m = Math.round(a.p * .1); a.p = Math.max(ALDMIN * .6, a.p - m); rel(a, -5); log(`Uma doença trazida de fora mata ${m} pessoas em ${a.n}.`, 'mau', a.i); }
  if (x.con >= 100) converte(a, x); }
function converte(a, x) { // a aldeia deixa de ser aldeia: ermida no centro, casas e roças em volta, sem ruas nem serviços
  for (const g of S.gue.slice()) if (g.a === a.id || g.b === a.id) acabaGuerra(g, 1); const fica = Math.round(a.p * (agressiva(a) ? .7 : .88)), vai = Math.round(a.p - fica), at = a.i; a.foi = 1; around(at, 1, j => { S.al[j] = 0; }); S.ald = S.ald.filter(q => !q.foi); x.fim = 1; S.cateq = (S.cateq || 0) + 1;
  const o = S.ald.slice().sort((p, q) => dist(p.i, at) - dist(q.i, at))[0]; if (o) o.p = Math.min(ALDMAX, o.p + Math.round(vai * .6)); revela(at, 12);
  const pronta = (k, j, e) => { const n0 = S.next; put(k, j, e); const b = S.B[n0]; if (b) { b.ob = 0; delete b.obt; Object.assign(b, e); } return b; }, e = pronta('ermida', at, { md: 1, mi: 1 }); if (e) S.feito.ermida = S.feito.ermida || year();
  const l = []; around(at, 9, j => { if (j !== at && free(j) && S.ter[j] === T.CHAO && !S.rec[j] && !S.zone[j] && S.road[j] < 2) l.push(j); }); l.sort((p, q) => dist(p, at) - dist(q, at) + (hash(p, 31) - hash(q, 31)) * .8);
  const nc = Math.min(Math.ceil(fica / 6), Math.max(4, Math.floor(l.length * .45))); let c = 0, ro = 0; const nr = Math.ceil(fica / (safraB() * .7)) + 1, resto = []; for (const j of l) { const roda = dist(j, at); if (c < nc && roda > 1.3 && (X(j) + 2 * Y(j)) % 3) { S.mata[j] = 0; pronta('casa', j, { f: 1, ru: 1, l: 1, p: fica / nc, et: hash(j, 33) < .55 ? 1 : 0, mi: 1 }); c++; } else if (roda > 2.2) resto.push(j); } for (const j of resto) { if (ro >= nr) break; if (!free(j)) continue; S.mata[j] = 0; pronta('roca', j, { f: 0 }); ro++; }
  const fim = a.n.replace(/^Aldeia /, ''); let s = SANTOS[(a.id * 3 + S.cateq) % SANTOS.length]; margens(1); S.rurais.push({ i: at, t: S.tick, n: `${s} ${fim}`, mi: 1 }); APE = null; needs(); bump(2); marcos();
  log(`${a.n} se torna a comunidade de ${s} ${fim}: ${fica} moradores em volta de uma ermida.${vai > 4 ? ` ${vai} não aceitam e partem.` : ''}`, 'marco', at); }
function semanaMissao() {
  const l = missoes(); if (!l.length) return; for (const x of l) { const a = aldId(x.al), b = S.B[x.b]; if (!a && x.f !== 'volta') { x.f = 'volta'; if (!x.p) { x.fim = 1; continue; } }
    if (x.f === 'ida') { x.g = Math.min(x.p.length - 1, x.g + 1.05 * passoAg()); x.i = x.p[Math.floor(x.g)]; revela(x.i, 4); if (x.g >= x.p.length - 2) chegaMissao(x, a); }
    else if (x.f === 'volta') { x.g -= 1.15 * passoAg(); if (x.g <= 0 || !b) { x.fim = 1; continue; } x.i = x.p[Math.floor(x.g)]; }
    else if (x.tk !== S.tick) { x.tk = S.tick; trimMissao(x, a); } }
  S.mis = S.mis.filter(x => !x.fim); }
function semanaAld() { if (S.aldQ === S.tick) return; S.aldQ = S.tick; for (const a of S.ald) if (a.bx) a.bx = a.bx < 1 ? 0 : a.bx * .9; }
// Fichas
function opMissao(a) { const x = missaoDe(a.id); if (x && x.f !== 'volta') return `<p><b>${x.f === 'ida' ? 'Missionários a caminho.' : `Catequese: ${Math.round(x.con)}%.`}</b>${x.f === 'fica' ? ' Ao completar, a aldeia vira uma comunidade rural em volta de uma ermida.' : ''}</p><button class="op" data-a="misx">Chamar os missionários de volta<small>A catequese se perde.</small></button>`;
  const f = misFalta(a), q = misQuote().m; return `<button class="op" data-a="mis2" ${f || S.money < q ? 'disabled' : ''}>Enviar missionários: ${nf(q)} contos<small>${f || `A aldeia ${dizRecep(a)}. ${agressiva(a) ? 'Se reagir, pode matar os missionários.' : 'Se recusar, eles voltam.'}`}</small></button>`; }
function fichaTemplo(b) { if (!TEMPLOS.includes(b.k) || b.ob || b.h) return ''; const x = missoes().find(q => q.b === b.id), a = x && aldId(x.al); if (x) return `<p><b>Missão em ${a ? a.n : 'viagem'}:</b> ${x.f === 'ida' ? 'a caminho' : x.f === 'volta' ? 'de volta para casa' : `catequese em ${Math.round(x.con)}%`}.</p>`;
  return `<button class="op" data-a="mis">Formar missionários<small>${S.ald.some(q => q.con) ? 'Escolha a aldeia. Se ela aceitar, vira com os anos uma comunidade em volta de uma ermida.' : 'A cidade ainda não conhece nenhuma aldeia.'}</small></button>`; }
function missaoV(bid, msg) { const b = S.B[bid], l = S.ald.filter(a => a.con).sort((p, q) => dist(p.i, b.i) - dist(q.i, b.i)).slice(0, 7), q = misQuote().m; modal('Para onde vão os missionários?', `${nomeB(b)}. A viagem custa ${nf(q)} contos.`, (msg ? `<p class="alr">${esc(msg)}</p>` : '') + (l.length ? l.map(a => { const f = misFalta(a); return `<button class="pr" data-m="misv" data-id="${a.id}" data-k="${bid}" ${f || S.money < q ? 'disabled' : ''}>${a.n}<small>${f || `${Math.round(a.p)} pessoas, ${indole(a)}, ${humor(a)}: ${dizRecep(a)}.`}</small></button>`; }).join('') : '<p>A cidade ainda não conhece nenhuma aldeia. Mande uma expedição.</p>') + '<div class="row"><button data-m="ok">Agora não</button></div>'); }

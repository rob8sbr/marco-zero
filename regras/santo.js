// ---------- Cemitério e depósito de lixo: o que a tela desenha ----------
// S.cov[i] = anos em que cada cova foi aberta naquela quadra. As covas aparecem aos poucos, conforme a cidade enterra os seus mortos (S.tum).
const COVA_Q = 16; // covas desenhadas por quadra
function semanaSanto() {
  S.cov = S.cov || {}; const l = celZ(Z.CEMITERIO), v = new Set(l); for (const k in S.cov) if (!v.has(+k)) delete S.cov[k]; if (!l.length) { S.covR = .85; return; }
  const ha = l.reduce((n, i) => n + (S.cov[i] || []).length, 0), alvo = Math.ceil(COVA_Q * l.length * Math.min(1, S.tum / Math.max(1, covas()))); if (ha >= alvo && ha) return;
  S.covR = Math.min(6, (S.covR ?? .85) + Math.max(.08, S.pop * .006 / 12 / 3)); while (S.covR >= 1) { S.covR--; const i = l.find(q => (S.cov[q] || []).length < COVA_Q); if (i === undefined) return; (S.cov[i] = S.cov[i] || []).push(year()); }
}
const listaSanto = () => celZ(Z.CEMITERIO).map(i => [i, (S.cov || {})[i] || []]);
const listaLixo = () => celZ(Z.LIXO).map((i, k) => [i, year() < LIMPEZA ? .35 : k ? .12 : Math.max(.12, Math.min(1, Math.round(S.lxf / CHEIO * 8) / 8)), year() >= ATERRO ? 1 : 0]);
// ---------- Quem anda pelo mapa, com nome e cores ----------
function rotuloT(x) { const f = S.feras.find(q => q.id === x.f), n = Math.max(1, Math.round(x.n)); return `${x.mil ? 'Milícia' : 'Tropa'}: ${n} ${n > 1 ? 'homens' : 'homem'}${x.luta ? '\nem combate' : f && x.enc !== undefined && !x.volta ? '\nreúne-se com os outros' : x.volta || !f ? '\nvolta para casa' : '\nvai ao encontro ' + (eForca(f) ? 'da força inimiga' : f.t === 'onca' ? 'da onça' : f.t === 'queixada' ? 'das queixadas' : 'dos guerreiros')}`; }
const rotuloF = f => { const n = Math.max(1, Math.round(f.n)); return feraN(f) + (f.t === 'onca' || f.t === 'queixada' ? '' : `: ${n}`) + (f.luta ? '\nem combate' : f.cer ? '\ncerco à cidade' : f.volta ? '\nvão embora' : ''); };
function parados() { // multidões na rua e tropa de ocupação
  const o = []; for (const g of S.opo || []) if (g.es > 1 && g.i >= 0) o.push(['opo' + g.t, 'protesto', g.es === 3 ? 'revolta' : '', g.es === 3 ? 34 : 20, X(g.i) + .5, Y(g.i) + .5, `${OPO[g.t].n}\n${g.es === 3 ? 'em revolta' : 'em protesto'}`, '', []]);
  for (const x of S.mis || []) if (x.f === 'fica') { const a = aldId(x.al); if (a) o.push(['mis' + x.id, 'missao', 'fica', 3, X(a.i) + .5, Y(a.i) + 1.7, `Missão: ${Math.round(x.con)}%`, '', []]); }
  if (S.ocup) o.push(['ocupa', 'ocupa', S.ocup.q, Math.min(24, Math.max(8, Math.round(S.ocup.n / 2))), X(S.center) + 1.6, Y(S.center) + 1.6, 'Cidade ocupada', '', S.ocup.q === 'est' && PARC[S.ocup.de] ? [PARC[S.ocup.de].cor[0], '#efe8d8', PARC[S.ocup.de].cor[1]] : (FORCAS[S.ocup.q] || FORCAS.reb).c]); return o; }

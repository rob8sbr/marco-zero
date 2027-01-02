// Moradia e trabalho: a conta que a tela mostra no alto. Por enquanto só informa; a lotação dos prédios, a escolaridade e os salários vêm depois (ver docs/decisoes.md, 02/01/2027).
const SETOR = { roca: 'Roças', campo: 'Fazendas, engenhos e pesca', mina: 'Minas e madeira', ofi: 'Oficinas', fab: 'Fábricas', com: 'Lojas e vendas', pub: 'Governo e serviços', obra: 'Obras' }, CAMPO_T = ['fazenda', 'engenho', 'farinha', 'feitoria', 'pesca', 'caca', 'curral', 'matadouro'];
const guarnicao = () => postosA().reduce((a, b) => a + BASE[b.k].n * BASE[b.k].v, 0) + extras(); // todos os fardados, os da guarnição fixa também
function vagasSetor() {
  const rc = curva(BRACO, year()), V = {}, p = (k, v) => { V[k] = (V[k] || 0) + v; };
  for (const b of Object.values(S.B)) { if (b.ob) { p('obra', 3); continue; } if (b.h) continue; const k = b.k;
    if (k === 'roca') p('roca', rc); else if (k === 'venda') p('com', 5 * ANDARES[b.l || 1] ** .85); else if (k === 'oficina') p('ofi', 6); else if (k === 'fabrica') p('fab', empregos(b) * 1.1); else if (k === 'ind' || k === 'madeireira') p('mina', 16); else if (PUB[k] && !BASE[k]) p(CAMPO_T.includes(k) ? 'campo' : 'pub', 5 + upB(b) * 3.2 + (RENDE[k] || 0) * 9); }
  p('obra', S.works.length * 3); return V;
}
let TRC = null; function contaCidade() {
  if (TRC && TRC.S === S && TRC.t === S.tick && TRC.n === S.next && TRC.p === Math.round(S.pop)) return TRC.v; const V = vagasSetor(), idade = S.pop * (year() < 1890 ? .5 : .44), tropa = guarnicao(), lug = list('casa').reduce((a, h) => a + (h.ob ? 0 : LOTA[h.l || 1] + (h.ad || 0) * 6), 0) + ativos('conjunto').length * MORA;
  const r = Math.round, v = { lug: r(lug), pes: r(S.pop + S.disp * 6), sem: r(S.disp * 6), vag: r(Object.values(V).reduce((a, x) => a + x, 0)), tra: r(Math.max(0, idade - tropa)), trp: r(tropa), set: Object.keys(SETOR).filter(k => V[k] >= 1).map(k => [SETOR[k], r(V[k])]) };
  TRC = { S, t: S.tick, n: S.next, p: Math.round(S.pop), v }; return v;
}

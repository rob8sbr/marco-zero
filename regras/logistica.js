// Logística: a cidade tem uma carga a transportar, e cada casa de transporte leva uma parte. Quanto maior a parte levada, mais longe vão as carroças e menos se perde. Sem nenhuma, vale o alcance de sempre: nada piora.
const LEVA_LOG = { mulas: [60], rancho: [90], cocheira: [170, 340], patiocg: [1100], garagem: [650, 1800], galpaolog: [1500, 3000] };
const frotaDe = b => b.ob || b.h || !LEVA_LOG[b.k] ? 0 : LEVA_LOG[b.k][b.m || 0] * zelo(b), frotaTot = () => Object.keys(LEVA_LOG).flatMap(ativos).reduce((a, b) => a + frotaDe(b), 0);
const cargaCid = () => Object.entries(S.com || {}).reduce((a, [k, c]) => a + (k === 'our' ? 0 : (c.p || 0) * (k === 'ali' ? .07 : 1)), 0); // a comida pesa menos por unidade
let FRC = null; const frotaCob = () => { if (!FRC || FRC.S !== S || FRC.t !== S.tick || FRC.n !== S.next) { FRC = { S, t: S.tick, n: S.next, v: 0 }; const f = frotaTot(); FRC.v = f ? Math.min(1, f / Math.max(40, cargaCid())) : 0; } return FRC.v; };
function cartaoFrota(b, M, q1, pede) {
  const f = frotaDe(b), c = cargaCid(), cob = frotaCob(), t = frotaTot(); M('Carga que leva', `${q1(Math.round(f))} por trimestre`); M('Carga da cidade atendida', `${q1(Math.round(Math.min(t, Math.max(c, 40))))} de ${q1(Math.round(Math.max(c, 40)))}`, cob); M('Alcance do transporte', `${Math.round(alcCarga())} quadras`, Math.min(1, alcCarga() / 58));
  if (cob < .95) { const k = ['galpaolog', 'garagem', 'patiocg', 'cocheira', 'mulas'].find(k => !falta(k) && !velho(k) && !cheio(k)); if (k) pede.push([`mais transporte para ${q1(Math.round(c - t))} de carga: ${PUB[k].n.toLowerCase()}`, `k:${k}:`, '']); }
}

// ---------- Solo e lençol freático (Marco Zero, 01/01/2027) ----------
// Sai da semente e do relevo, nunca é guardado na partida: a mesma cidade tem sempre a mesma terra.
// Cada cultura tem a sua região. A parte do mapa que serve para cada uma é fixa (COTA_T), e o lugar muda com morro, rio, mar e sorte.
const COTA_T = { ali: .30, mil: .24, pas: .32, caf: .17, acu: .17, soja: .20, agua: .33 }, CULS = ['ali', 'mil', 'caf', 'acu', 'soja', 'pas'];
const COR_T = { ali: '#58b04a', mil: '#f2c230', caf: '#8a4b2a', acu: '#b7e06a', soja: '#d98a2b', pas: '#7fb8a0', agua: '#2f7fe0' };
const TERRA_B = { bom: 1.25, fraco: .55, pasto: .8 }; // quanto a fazenda rende em terra boa e em terra fraca
let SOLOT = null;
function solo() {
  if (SOLOT && SOLOT.ter === S.ter && SOLOT.sd === S.seed) return SOLOT; const o = { ter: S.ter, sd: S.seed, n: {} }, LG = 17;
  const longe = f => { const d = new Uint8Array(N).fill(LG); let q = []; for (let i = 0; i < N; i++) if (f(i)) { d[i] = 0; q.push(i); } for (let k = 1; k < LG && q.length; k++) { const p = []; for (const i of q) around(i, 1, j => { if (d[j] === LG) { d[j] = k; p.push(j); } }); q = p; } return d; };
  const dm = longe(i => S.ter[i] === T.MAR), dh = longe(i => S.ter[i] >= T.MORRO), V = {}, terra = []; for (const k in COTA_T) V[k] = new Float32Array(N).fill(-9);
  for (let i = 0; i < N; i++) { if (S.ter[i] !== T.CHAO && S.ter[i] !== T.MORRO) continue; terra.push(i); const x = X(i), y = Y(i), r = S.fresh[i], m = S.ter[i] === T.MORRO, h = dh[i], s = dm[i];
    V.ali[i] = .5 * noise(x, y, 19, 701) + .15 * noise(x, y, 7, 702) + (r <= 6 ? .16 : 0) - (m ? .18 : 0);
    V.mil[i] = .6 * noise(x, y, 23, 711) + .15 * noise(x, y, 8, 712) + (r > 2 && r < 9 ? .10 : 0) - (m ? .12 : 0) - (s < 3 ? .2 : 0);
    V.caf[i] = .45 * noise(x, y, 21, 721) + .12 * noise(x, y, 7, 722) + (m ? .40 : h < 7 ? .34 - h * .04 : 0) - (r <= 2 ? .15 : 0) - (s < 7 ? .22 : 0);
    V.acu[i] = .48 * noise(x, y, 20, 731) + .12 * noise(x, y, 7, 732) + (r <= 4 ? .26 : r <= 7 ? .14 : 0) + (s > 2 && s < LG ? .12 : 0) - (m ? .5 : h < 3 ? .12 : 0);
    V.soja[i] = .62 * noise(x, y, 30, 741) + .12 * noise(x, y, 9, 742) + Math.min(.2, h * .025) - (m ? .4 : 0) - (r <= 2 ? .15 : 0) - (s < 9 ? .2 : 0);
    V.pas[i] = .6 * noise(x, y, 25, 751) + .12 * noise(x, y, 8, 752) + (r > 6 ? .08 : 0) - (m ? .05 : 0);
    V.agua[i] = .55 * noise(x, y, 14, 761) + .15 * noise(x, y, 6, 762) + (r <= 3 ? .2 : r <= 6 ? .1 : 0) - (m ? .22 : 0) - (s <= 2 ? .5 : 0); }
  for (const k in COTA_T) { const l = terra.map(i => V[k][i]).sort((a, b) => b - a), c = l[Math.floor(l.length * COTA_T[k])] ?? 9, b = new Uint8Array(N); for (const i of terra) if (V[k][i] > c) b[i] = 1; o[k] = b; o.n[k] = c; }
  o.V = V; return SOLOT = o;
}
const lencol = i => solo().agua[i] === 1, boaPara = (i, k) => !!solo()[k] && solo()[k][i] === 1, culAno = () => CULS.filter(k => !CULTIVO[k].de || year() >= CULTIVO[k].de);
const fertil = i => boaPara(i, 'ali') || boaPara(i, 'mil') || boaPara(i, 'caf') || boaPara(i, 'acu');
// Só a fazenda depende do solo. Roça que o colono abre por conta própria rende o de sempre, em qualquer terra.
function fatorT(i, k, b) { const v = boaPara(i, k) ? TERRA_B.bom : k === 'pas' ? TERRA_B.pasto : TERRA_B.fraco; return b && b.tv ? Math.max(1, v) : v; } // b.tv: fazenda de antes desta regra não perde
const parteBoa = (l, k) => l.length ? l.filter(i => boaPara(i, k)).length / l.length : 0;
const nomesCul = l => l.map(k => CULTIVO[k].n.toLowerCase().replace('pasto para vacas', 'pasto')).join(', ').replace(/, ([^,]*)$/, ' e $1');
function dizTerra(l) { // resumo de uma área, para o rótulo do cursor
  const p = culAno().map(k => [k, parteBoa(l, k)]).filter(q => q[1] >= .25).sort((a, b) => b[1] - a[1]).slice(0, 3); return p.length ? 'Boa para ' + (l.length < 3 ? nomesCul(p.map(q => q[0])) : p.map(([k, v]) => `${nomesCul([k])} (${Math.round(v * 100)}%)`).join(', ')) : 'Terra fraca para fazenda'; }
function melhorCul(i) { const o = solo(); let m = '', v = -9; for (const k of culAno()) if (o[k][i]) { const s = (o.V[k][i] - o.n[k]) / COTA_T[k] * (k === 'pas' ? .45 : 1); if (s > v) { v = s; m = k; } } return m; }
function lenteTerra(v) { // v: 'poco', 'terra' ou 'terra:caf'
  const m = new Uint8Array(N), o = solo(), q = v.slice(6), cs = v === 'poco' ? [] : q ? [q] : culAno(), l = cs.map(k => [COR_T[k], CULTIVO[k].n]); let nm = v === 'poco' ? 'Lençol freático' : q ? `Terra para ${nomesCul([q])}` : 'Terra boa para plantar';
  if (v === 'poco') l.push([COR_T.agua, 'Há água: dá para abrir poço'], ['#8fd07a', 'Terra fértil']); else if (!q) l.push([COR_T.agua, 'Lençol freático (pontos azuis)']);
  for (let i = 0; i < N; i++) { if (S.ter[i] < 2 || S.ter[i] === T.SERRA || !sabe(i)) continue; if (v === 'poco') { m[i] = o.agua[i] ? 1 : fertil(i) ? 2 : 0; continue; } const k = q ? (o[q][i] ? q : '') : melhorCul(i); m[i] = (k ? cs.indexOf(k) + 1 : 0) + (!q && o.agua[i] ? 64 : 0); } // 64: a tela desenha os pontos azuis
  return { nm, l, m }; }
// A lente liga sozinha enquanto se escolhe poço, lavoura ou sede de fazenda
const lenteAuto = () => !S.fund ? '' : tool === 'obra' && sub === 'poco' ? 'poco' : tool === 'zona' && (sub === '3' || eR()) || tool === 'obra' && sub === 'fazenda' ? 'terra' : '';
function migraTerra() { if (!S.solV) { if (S.fund) for (const b of Object.values(S.B)) if (b.k === 'fazenda') b.tv = 1; S.solV = 1; } }

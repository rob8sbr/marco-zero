// ---------- Ruas arborizadas (Marco Zero, 01/01/2027) ----------
// Faixa de grama entre a calçada e a pista, com árvores. S.arb = { quadra: 1 }. Vale para rua calçada ou asfaltada; a avenida já tem canteiro.
const ARB_DE = 1870;
const podeArb = i => S.road[i] > 3 && !aveDe(i) && !praca(i) && S.ter[i] !== T.RIO && S.ter[i] !== T.MAR && !(S.anel && cheb(i, S.center) <= 2);
function ruaReta(i) { // a rua inteira, em linha reta, passando pelos cruzamentos
  const anda = (dx, dy) => { const o = []; for (const s of [1, -1]) for (let k = 1; k < 60; k++) { const x = X(i) + dx * s * k, y = Y(i) + dy * s * k; if (!inside(x, y) || !podeArb(I(x, y))) break; o.push(I(x, y)); } return o; };
  const h = anda(1, 0), v = anda(0, 1); return podeArb(i) ? [i, ...(h.length >= v.length ? h : v)] : []; }
const faltaArb = () => year() < ARB_DE ? 'a partir de ' + ARB_DE : pedeN(3) ? 'falta: ' + pedeN(3) : '';
const arbQuote = l => ({ m: Math.ceil(l.filter(j => !(S.arb || {})[j]).length * 3.5 * Math.max(1, price() * .7)) });
function arborizaRua(i) { const f = faltaArb(); if (f) return 'Arborizar: ' + f + '.'; const l = ruaReta(i), n = l.filter(j => !(S.arb || {})[j]).length; if (l.length < 3) return 'A rua é curta demais para arborizar.'; if (!n) return 'Esta rua já é arborizada.'; const e = pay(arbQuote(l)); if (e) return e; S.arb ||= {}; for (const j of l) S.arb[j] = 1; bump(Math.min(1.5, n * .06)); log(`Rua arborizada: ${n} quadras ganham grama e árvores na calçada.`, 'bom', i); return ''; }
function desarboriza(i) { if (!(S.arb || {})[i]) return 'Esta rua não é arborizada.'; for (const j of ruaReta(i)) delete S.arb[j]; log('As árvores da rua foram retiradas.', '', i); return ''; }
function semanaArb() { for (const k in S.arb || {}) if (!podeArb(+k)) delete S.arb[k]; }
function pertoArb(i) { if (!S.arb) return 0; let v = 0; around(i, 1, j => { if (S.arb[j]) v = .07; }); return v; } // a sombra valoriza o lote
function fichaArb(i) { const l = ruaReta(i); if (l.length < 3) return ''; if ((S.arb || {})[i] && !l.some(j => !S.arb[j])) return '<p><b>Rua arborizada.</b> A sombra valoriza os lotes dos dois lados.</p><button class="op" data-a="arx">Retirar as árvores<small>A calçada volta a ser toda de pedra ou cimento.</small></button>'; const f = faltaArb(); return f ? `<p class="mut">Arborizar a rua: ${f}.</p>` : opB('arb', `Arborizar a rua: ${l.length} quadras`, arbQuote(l), 'Faixa de grama e árvores entre a calçada e a pista. Valoriza os lotes e agrada a quem mora ali.'); }

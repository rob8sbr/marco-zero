// ---------- Criação no curral, pasto, milho e soja (Marco Zero, 31/12/2026) ----------
var CRIA = {
  gal: { n: 'Galinhas', v: 14, d: 'Ovos e carne: alimenta 14 pessoas. Vai bem em qualquer lugar.' },
  por: { n: 'Porcos', v: 24, d: 'Alimenta 24 pessoas, e 32 com milharal por perto.' },
  cab: { n: 'Cabras', v: 19, d: 'Leite e carne: alimenta 19 pessoas, e 26 perto de morro.' }
};
function criaDe(b) { return CRIA[b.cri] ? b.cri : 'gal'; }
function rendeCria(b) { const k = criaDe(b); let x = CRIA[k].v; if (k === 'por' && list('roca').some(o => dist(o.i, b.i) < 14 && cultDe(o.i) === 'mil')) x = 32; if (k === 'cab') { let m = 0; around(b.i, 6, j => { m += S.ter[j] === T.MORRO; }); if (m > 6) x = 26; } return x; }
function mudaCria(b, k) { if (!CRIA[k] || criaDe(b) === k) return ''; const e = pay({ m: Math.round(8 * price()) }); if (e) return e; b.cri = k; log(`O curral passa a criar ${CRIA[k].n.toLowerCase()}.`, 'bom', b.i); return ''; }
function fichaCria(b) { if (b.k !== 'curral' || b.ob) return ''; const k = criaDe(b); return `<p>Cria <b>${CRIA[k].n.toLowerCase()}</b> e alimenta ${rendeCria(b)} pessoas. Vacas precisam de pasto: escolha na sede de uma fazenda.</p>` + Object.keys(CRIA).filter(q => q !== k).map(q => opB('cri' + q, `Trocar por ${CRIA[q].n.toLowerCase()}`, { m: Math.round(8 * price()) }, CRIA[q].d)).join(''); }
var COMIDA = { ali: 1.5, mil: 1.65, pas: 1.05 }; // quanto cada cultura de fazenda alimenta, em relação à roça simples
function rendeSoja(b) { return b.cul === 'soja' ? rocasF(b).reduce((a, o) => a + fatorT(o.i, 'soja', b), 0) * bracos() * .62 * price() * (S.seca > 0 ? .6 : 1) : 0; } // contos por trimestre

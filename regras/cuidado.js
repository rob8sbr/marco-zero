// ---------- Manutenção, ruína e modernização (Marco Zero, 31/12/2026) ----------
// Prédio público pede manutenção aos 50 anos sem cuidado; particular, só se for tombado (b.hs). Passou de 100, vira ruína; a partir de 75 pode desabar antes.
// b.nv é a data do último cuidado. A ruína é uma construção própria (k: 'ruina') que guarda em rk o que havia ali.
var SEMCUIDADO = { pracinha: 1, jardim: 1, horto: 1, parque: 1, campo: 1, bosque: 1, parquelin: 1, lampiao: 1, rede: 1, encan: 1, acude: 1, sumidouro: 1, solar: 1 };
var MODERNOS = 'escola liceu hospital clinica maternidade regional delegacia quartel prisao bombeiros cartorio correio tesouro alfandega forum secretaria camara prefeitura biblioteca museu teatro cinema faculdade universidade pesquisa estacao bondes telefone matadouro usina coleta minind mincom'.split(' ');
// Valor do terreno, de 0 a 1: água, rua, igreja e prédios públicos por perto, e a renda de quem mora ali
var VLOTE = new Map();
function valorLote(b) { const g = VLOTE.get(b.id); if (g && g[0] === S.tick) return g[1]; let v = 0, n = 0, fe = 0, via = 0; around(b.i, 6, j => { const o = S.B[S.b[j]]; if (o && o.i === j && PUB[o.k] && !o.ob && !o.h) { n++; if (FE.includes(o.k)) fe = 1; } }); around(b.i, 2, j => { via = Math.max(via, S.road[j]); });
  let ag = 0; try { ag = aguaCasa(b.i) ? 1 : 0; } catch (e) {} v = .20 * ag + .12 * fe + Math.min(.24, n * .045) + (via > 3 ? .14 : via > 2 ? .08 : 0) + pertoAve(b.i) + pertoArb(b.i) + .30 * (b.k === 'casa' ? rendaDe(b) : b.rd ?? 1) / 2; v = Math.max(0, Math.min(1, v)); if (VLOTE.size > 9000) VLOTE.clear(); VLOTE.set(b.id, [S.tick, v]); return v; }
function pedeCuidado(b) { return !b.ob && (PUB[b.k] ? !SEMCUIDADO[b.k] : !!b.hs && ['casa', 'venda', 'oficina', 'fabrica'].includes(b.k)); }
function semCuidado(b) { return (S.tick - Math.max(b.nv ?? 0, PUB[b.k] ? 0 : b.rf ?? 0, b.born)) / 4; } // anos desde a última manutenção
function desgaste(b) { if (!pedeCuidado(b)) return 0; const a = semCuidado(b); return a < 50 ? 0 : a < 75 ? 1 : 2; }
function zeloP(b) { return [1, .85, .7][desgaste(b)] * (b.cn ? 1.2 : 1); }
function zelo(b) { return zeloP(b) * fatorLot(b); } // malcuidado atende menos longe; modernizado, mais
function cuidaQuote(b) { return { m: Math.max(5, Math.round((PUB[b.k] ? cost(b.k) * .15 : 9 * (b.l || 1) * price()) * (b.h ? 1.4 : 1))) }; }
function cuidar(b) { const e = pay(cuidaQuote(b)); if (e) return e; b.nv = S.tick; log(`${nomeQ(b)}: manutenção feita.`, 'bom', b.i); needs(); return ''; }
function nomeQ(b) { return PUB[b.k] ? nomeB(b) : { casa: 'Casa histórica', venda: 'Loja histórica', oficina: 'Oficina histórica', fabrica: 'Fábrica histórica' }[b.k] || 'Prédio'; }
function velhos() { return Object.values(S.B).filter(b => desgaste(b)).sort((a, b) => semCuidado(b) - semCuidado(a)); }
function cuidaTodos() { const l = velhos(); let n = 0, m = 0; for (const b of l) { const q = cuidaQuote(b); if (S.money < q.m) break; if (pay(q)) break; b.nv = S.tick; n++; m += q.m; } if (!n) return l.length ? 'Falta dinheiro para a primeira manutenção.' : 'Nenhum prédio pede manutenção.'; log(`Manutenção em ${n} ${n > 1 ? 'prédios' : 'prédio'}, por ${nf(m)} contos.`, 'bom', l[0].i); needs(); return ''; }
function ermidaPedra(b) { const e = pay({ m: Math.round(cost('ermida') * .7) }); if (e) return e; b.md = 0; b.nv = S.tick; log('A ermida é refeita em pedra e cal.', 'bom', b.i); return ''; }
function podeRenovar(b) { return PUB[b.k] && MODERNOS.includes(b.k) && !b.ob && !b.h && !b.mo && !b.mc && !b.cn && !(evoDe(b) && !faltaEvo(b.k, saltoM(b) - 1)) && year() >= 1900 && year() - anoDe(b.rf ?? b.born) >= 50; }
function renovaQuote(b) { return { m: Math.round(cost(b.k) * .65) }; }
function renovar(b) { if (!podeRenovar(b)) return 'Este prédio não pode ser modernizado agora.'; const e = pay(renovaQuote(b)); if (e) return e; b.mc = 40; return ''; }
function perdeCarater(b) { if (b.hs) { delete b.hs; delete b.hm; bump(-1); log(`${nomeB(b)}: modernizado, deixa de ser prédio histórico.`, '', b.i); } b.rf = b.nv = S.tick; }
function semanaCuidado() { for (const b of Object.values(S.B)) if (b.mc && --b.mc <= 0) { delete b.mc; b.cn = 1; perdeCarater(b); log(`${nomeB(b)}: modernização pronta, ${VAGAS_ESC[b.k] ? 'com mais vagas' : 'atende mais longe'}.`, 'bom', b.i); needs(); } }
function arruina(b, txt) { // o prédio cai e fica a ruína no lugar
  const p = !!PUB[b.k], o = { rk: b.k, rl: b.l || 1, rm: b.m || 0, ry: anoDe(b.rf ?? b.born), rn: nomeQ(b), rh: b.hs || b.h || b.t ? 1 : 0, rp: p ? 1 : 0, c: b.c, ...(b.g ? { g: b.g } : {}), ...(b.ga !== undefined ? { ga: b.ga } : {}), ...(b.f ? { f: 1 } : {}), ...(b.hm ? { rhm: b.hm } : {}) }, i = b.i;
  if (!p) o.rn = { casa: b.l > 1 ? 'Sobrado' : 'Casa', venda: 'Loja', oficina: 'Oficina', fabrica: 'Fábrica' }[b.k] || 'Prédio';
  if (b.k === 'casa') S.disp += fam(b); delete b.hs; kill(b); const r = put('ruina', i, o); delete r.ob; delete r.obt; r.c || delete r.c; if (txt) log(txt, 'mau', i); return r; }
function cuidado() { // uma vez por ano
  if (!S.cuV) { S.cuV = 1; if (S.tick > 8) for (const b of Object.values(S.B)) if (pedeCuidado(b) && semCuidado(b) > 40) b.nv = S.tick - 4 * Math.round(20 + hash(b.i, 41) * 34); } // partida antiga: ninguém cai de surpresa
  if (S.tick % 4 || S.cuT === S.tick) return; S.cuT = S.tick; let novos = [], nr = todos('ruina').filter(r => !r.rp).length; const z = cinza();
  for (const b of Object.values(S.B)) {
    if (b.k === 'ruina') { if (!b.rp && !b.pt && !b.rh && S.tick - b.born > 100 && rn2() < .07) kill(b); continue; } // ruína particular um dia dá lugar a um lote livre
    if (b.ob || b.k === 'roca' || b.k === 'ind') continue;
    if (pedeCuidado(b)) { const a = semCuidado(b); if (a >= 50 && a < 51) novos.push(b);
      if (a > 100) { const n = nomeQ(b); arruina(b, `${n}: mais de cem anos sem manutenção. Agora é uma ruína.`); bump(-2); }
      else if (a > 75 && rn2() < .012) { const n = nomeQ(b); arruina(b, `${n} desaba por falta de manutenção.`); bump(-3); } continue; }
    if (PUB[b.k] || b.hs || !['casa', 'venda', 'oficina'].includes(b.k) || !b.f || b.et < 3) continue; // particular: o cuidado é do dono
    { const a = (S.tick - (b.rf ?? b.born)) / 4, vl = a > 22 ? valorLote(b) : 0; if (a > 60 - 45 * vl && rn2() < .05 * vl * vl) { b.rf = S.tick; continue; } } // reforma por conta do dono
    if ((S.tick - (b.rf ?? b.born)) / 4 > 100 && rn2() < .035) { if (z && rn2() < .4 + .5 * z || nr >= 1 + todos('casa').length * .02) b.rf = S.tick; else { nr++; arruina(b, ''); } } }
  if (novos.length) log(novos.length > 1 ? `${novos.length} prédios completam 50 anos sem reparos e pedem manutenção.` : `${nomeQ(novos[0])}: 50 anos sem reparos. Pede manutenção.`, '', novos[0].i); }
function refazQuote(r) { return { m: Math.round((r.rp ? cost(r.rk) * .85 : 26 * r.rl * price())) }; }
function refazer(r) { const e = pay(refazQuote(r)); if (e) return e; const i = r.i, o = { c: r.c, hs: 1, m: r.rm || undefined, l: r.rp ? undefined : r.rl, f: r.rp ? undefined : 1, g: r.g, ga: r.ga, hm: r.rhm }; for (const k in o) if (o[k] === undefined && k !== 'c') delete o[k];
  const rk = r.rk, ry = r.ry, rn = r.rn; kill(r); const b = put(rk, i, o); if (!b.c) delete b.c; b.rf = Math.round((ry - ini()) * 4); b.nv = S.tick; bump(2); log(`${rn}: a ruína volta a ficar de pé, como era.`, 'bom', i); needs(); return ''; }
function preservaQuote() { return { m: Math.round(35 * price()) }; }
function preservar(r) { const e = pay(preservaQuote()); if (e) return e; r.pt = 1; bump(1.5); log(`Ruína preservada: ${r.rn.toLowerCase()}, de ${r.ry}.`, 'bom', r.i); return ''; }
function limpar(r) { const e = pay({ m: Math.ceil(6 * celulas(r).length * price()) }); if (e) return e; kill(r); if (r.rh) bump(-1); needs(); return ''; }
function fichaRuina(r) { return `<h2>Ruína: ${r.rn.toLowerCase()}</h2><p>${r.rn} de ${r.ry}, em ruínas desde ${anoDe(r.born)}. ${r.pt ? 'Preservada como memória da cidade: soma apoio enquanto existir.' : r.rp ? 'Não atende ninguém até ser reerguida.' : 'Era particular. Com o tempo, o lote volta a ficar livre.'}</p>` + (falta(r.rk) && r.rp && !velho(r.rk) && !DURO[r.rk] ? '' : r.rp && velho(r.rk) ? '' : opB('rre', 'Reerguer como era', refazQuote(r), 'Volta a funcionar e fica marcado como histórico.')) + (r.pt ? '' : opB('rpr', 'Preservar como ruína', preservaQuote(), 'Ninguém constrói em cima, e a memória soma apoio.')) + opB('rli', 'Limpar o terreno', { m: Math.ceil(6 * celulas(r).length * price()) }, 'O lote fica livre para outra construção.'); }
function fichaCuidado(b) { if (!b || b.k === 'ruina' || b.k === 'roca') return ''; let h = '';
  if (pedeCuidado(b)) { const a = Math.floor(semCuidado(b)), d = desgaste(b), n = velhos().length;
    h += d ? `<p class="alr"><b>${d > 1 ? 'Pode desabar.' : 'Pede manutenção.'}</b> São ${a} anos sem reparos${PUB[b.k] && PUB[b.k].r ? `, e o alcance caiu ${d > 1 ? 30 : 15}%` : ''}. Com mais de 100, vira ruína.</p>` : a > 25 ? `<p class="mut">Última manutenção há ${a} anos. Aos 50, começa a se desgastar.</p>` : '';
    if (a >= 25) h += opB('cui', 'Fazer manutenção', cuidaQuote(b), 'Conserva o prédio e o seu caráter por mais 50 anos.');
    if (d && n > 1) h += opB('cuT', `Cuidar dos ${n} que pedem`, { m: velhos().reduce((s, q) => s + cuidaQuote(q).m, 0) }, 'Começa pelos mais antigos, até onde o dinheiro der.'); }
  if (b.k === 'ermida' && b.md && (S.pn || 1) >= 3) h += opB('erp', 'Reconstruir em pedra', { m: Math.round(cost('ermida') * .7) }, 'A capelinha de madeira dá lugar a uma ermida de pedra e cal.');
  if (b.mc) h += `<p><b>Em modernização:</b> faltam cerca de ${Math.ceil(b.mc / 4)} meses. Continua funcionando.</p>`; else if (podeRenovar(b)) h += opB('cnv', 'Modernizar', renovaQuote(b), `Prédio novo, no gosto de hoje, com ${VAGAS_ESC[b.k] ? '20% mais vagas' : 'alcance 20% maior'}.${b.hs ? ' Deixa de ser histórico.' : ' Perde a aparência antiga.'}`);
  return h; }
function acaoCuidado(a, b) { return a === 'cui' ? cuidar(b) : a === 'erp' ? ermidaPedra(b) : a === 'cuT' ? cuidaTodos() : a === 'cnv' ? renovar(b) : a === 'rre' ? refazer(b) : a === 'rpr' ? preservar(b) : a === 'rli' ? limpar(b) : ''; }

// Conversa com o programa das regras e confere uma partida. Uso: node testes/regras.js <programa ou regras.js> [anos]
const { spawn } = require('child_process'), a = process.argv[2], p = a.endsWith('.js') ? spawn('node', [a]) : spawn(a), fila = []; let resto = '';
p.stdout.on('data', d => { resto += d; let k; while ((k = resto.indexOf('\n')) >= 0) { const m = JSON.parse(resto.slice(0, k)); resto = resto.slice(k + 1); fila.push(m); esp && esp(); } }); p.stderr.on('data', d => process.stderr.write(d)); let esp = null;
const vem = async t => { for (;;) { const i = fila.findIndex(m => t.includes(m.t)); if (i >= 0) return fila.splice(i, 1)[0]; await new Promise(r => { esp = r; }); } }, manda = (m, ...t) => { p.stdin.write(JSON.stringify(m) + '\n'); return vem(t); };
const ok = (c, m) => { console.log(c ? 'certo  ' : 'ERRO   ', m); if (!c) process.exitCode = 1; };
(async () => {
  await vem(['pronto']); const es = await manda({ c: 'estilos' }, 'estilos'); ok(es.l.length === 10, 'dez tipos de mapa');
  const w = await manda({ c: 'novo', nome: 'Teste', semente: 7, estilo: 'rio', ini: 1750 }, 'mundo'), e0 = await vem(['estado']); ok(w.W === 256 && e0.onde > 0, 'mundo novo');
  let e = await manda({ c: 'fundar', i: e0.onde }, 'estado', 'erro'); ok(e.t === 'estado' && e.B.length >= 6 && e.vias.length > 20, `fundação: ${e.B && e.B.length} construções, ${e.vias && e.vias.length} trechos de via`);
  const c = e.cen, W = w.W, q = await manda({ c: 'cota', o: 'via', a: c + 2, b: c + 14, tipo: 'terra', n: 1 }, 'cota', 'erro'); ok(q.ok && q.ok.length > 5 && q.m > 0, `cotação de rua: ${q.ok && q.ok.length} trechos, ${q.m} contos ${q.m && ''}${q.e || ''}`);
  let r = await manda({ c: 'via', a: c + 2, b: c + 14, tipo: 'terra' }, 'estado', 'erro'); ok(r.t === 'estado', 'rua em obras ' + (r.m || ''));
  r = await manda({ c: 'zona', a: c + 4 + W, b: c + 12 + 4 * W, z: 1 }, 'estado', 'erro'); ok(r.t === 'estado' && r.zone, 'zona de moradia ' + (r.m || ''));
  r = await manda({ c: 'zona', a: c - 9 - 5 * W, b: c - 4 + 3 * W, z: 3 }, 'estado', 'erro'); ok(r.t === 'estado', 'zona de lavoura ' + (r.m || ''));
  const cat = await manda({ c: 'catalogo' }, 'catalogo'); ok(cat.l.filter(p => !p.f).length > 3, `catálogo: ${cat.l.length} obras, ${cat.l.filter(p => !p.f).length} liberadas`);
  const f = await manda({ c: 'ficha', i: e.B.find(b => b.k === 'casa').i }, 'ficha'); if (process.env.VER) console.log(JSON.stringify(f, null, 1)); ok(f.txt.length > 20 && !f.erro, 'ficha de casa: ' + (f.erro || f.txt.replace(/\s+/g, ' ').slice(0, 90)));
  const anos = +(process.argv[3] || 60); let jan = 0, t0 = Date.now(), pior = 0, mod = new Set(), hs = 0, mh = '', B = new Map(e.B.map(b => [b.id, b]));
  for (let s = 0; s < anos * 48 && !r.over; ) { const t = Date.now(); r = await manda({ c: 'passo', n: 4 }, 'estado', 'erro'); pior = Math.max(pior, Date.now() - t); if (r.t === 'erro') { ok(false, r.m); break; } s += 4; for (const b of r.B || []) { B.set(b.id, b); if (b.mod) mod.add(b.mod); } for (const k of r.fora || []) B.delete(k);
    if (!hs && r.ano >= 1760) { const b = [...B.values()].find(b => b.k === 'casa' && !b.ob && b.mod); if (b) { hs = b.id; mh = b.mod; const x = await manda({ c: 'historico', id: hs }, 'estado'); for (const b of x.B || []) B.set(b.id, b); } }
    if (r.jan) { jan++; const b = r.jan.bt.find(b => !b.off) || null; r = b ? await manda({ c: 'escolhe', ds: b.ds }, 'estado') : await manda({ c: 'fecha' }, 'estado'); if (r.jan && jan > 4000) break; if (r.jan) await manda({ c: 'fecha' }, 'estado'); } }
  ok(r.ano >= 1750 + anos - 2 || r.over, `${anos} anos: ${r.ano}, ${r.pop} moradores, ${B.size} construções, ${jan} janelas, ${mod.size} modelos, ${((Date.now() - t0) / 1000).toFixed(1)} s, pior resposta ${pior} ms ${r.over}`);
  const h = B.get(hs); ok(h && h.hs && h.mod === mh, `casa histórica continua ${mh}` + (h ? '' : ' (sumiu)'));
  const sv = await manda({ c: 'salvar' }, 'salvo'); await manda({ c: 'abrir', s: sv.s }, 'mundo'); const e2 = await vem(['estado']); ok(Math.abs(e2.pop - r.pop) < r.pop * .06 && e2.ano === r.ano && e2.B.find(b => b.id === hs)?.mod === mh, `salvar e abrir: ${e2.pop} ${r.pop}, ${e2.ano} ${r.ano}`);
  { // a praça sobe de nível, cobra o preço certo e abre construções
    const t = JSON.parse(sv.s); t.pn = 1; t.money = 5000; t.pop = Math.max(t.pop, 300); Object.assign(t.est, { mad: 90, ped: 90 }); t.feito.chafariz = t.feito.chafariz || 1760; t.feito.capela = t.feito.capela || 1760; await manda({ c: 'abrir', s: JSON.stringify(t) }, 'mundo'); const x0 = await vem(['estado']), c0 = await manda({ c: 'catalogo' }, 'catalogo');
    const x1 = await manda({ c: 'toca', i: x0.cen, ds: { praca: 1 } }, 'estado', 'erro'), av = await vem(['praca', 'aviso']), c1 = await manda({ c: 'catalogo' }, 'catalogo'), lv = c => c.l.filter(p => !p.f).length; ok(x0.pn === 1 && x1.pn === 2 && av.t === 'praca' && x1.din > 3000 && x1.din < 5000 && lv(c1) > lv(c0), `praça de pedra: nível ${x1.pn}, tesouro ${x0.din} para ${x1.din}, ${lv(c0)} para ${lv(c1)} obras liberadas ${av.m || ''}`);
  }
  p.stdin.end();
})();

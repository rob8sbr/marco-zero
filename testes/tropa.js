// Tropa: mobilização total, ponto de encontro, treino, soldo, comida e braços. Uso: node testes/tropa.js <regras.js> <partida.json> [saída.json]
const fs = require('fs'), { spawn } = require('child_process'), p = spawn('node', [process.argv[2]]); let b = '', w = [], er = 0;
p.stdout.on('data', d => { b += d; let k; while ((k = b.indexOf('\n')) >= 0) { w.push(JSON.parse(b.slice(0, k))); b = b.slice(k + 1); } }); p.stderr.on('data', d => { er++; console.log('ERRO ' + d); });
const s = async o => { w = []; p.stdin.write(JSON.stringify(o) + '\n{"c":"fim-da-resposta"}\n'); while (!w.length || !/fim-da-resposta/.test(w[w.length - 1].m || '')) await new Promise(r => setTimeout(r, 1)); return w.slice(0, -1); };
const ok = (c, t) => { if (!c) er++; console.log((c ? 'certo   ' : 'ERRADO  ') + t); }, estado = async () => JSON.parse((await s({ c: 'salvar' })).find(m => m.s).s);
const anda = async n => { let an = []; for (let k = 0; k < n; k++) { let r = await s({ c: 'passo', n: 1 }); const e = r.find(m => m.an); if (e) an.push(e.an); for (let g = 0; g < 4; g++) { const j = (r.find(m => m.jan) || {}).jan; if (!j) break; const q = j.bt.filter(x => !x.off).pop(); r = await s(q ? { c: 'escolhe', ds: q.ds } : { c: 'fecha' }); } } return an; };
(async () => {
  const S = JSON.parse(fs.readFileSync(process.argv[3])), W = 256, c = S.center, y = Math.floor(c / W), x = c % W; S.evt = []; S.feras = []; S.esq = []; S.money = 9000; S.opo = [];
  const q = Object.values(S.B).filter(b => ['guarda', 'quartel', 'forte'].includes(b.k) && !b.ob); console.log('postos', q.map(b => b.k).join(' '), 'povo', Math.round(S.pop)); for (const b of q) { delete b.sd; delete b.rc; }
  let r = await s({ c: 'abrir', s: JSON.stringify(S) }); const g = q[0], ficha = async () => (await s({ c: 'clica', i: g.i })).find(m => m.t === 'ficha');
  let f = await ficha(); ok(f.bt.some(b => /^Treinar 10/.test(b.t)), 'a ficha do posto oferece o treino: ' + f.bt.map(b => b.t).filter(t => /rein/.test(t)).join(' | ')); const d0 = (await estado()).money;
  await s({ c: 'toca', i: g.i, ds: { a: 'tp10' } }); let e = await estado(), G = e.B[g.id]; ok(G.tx === 10 && G.rc >= 10 && e.money < d0, `treinados ${G.tx}, em treino ${G.rc}, custo ${Math.round(d0 - e.money)} contos`);
  await anda(50); e = await estado(); G = e.B[g.id]; ok(G.sd === undefined || G.sd >= 17, `um ano depois há ${G.sd === undefined ? 'guarnição completa' : G.sd + ' prontos'}`);
  f = await ficha(); const txt = JSON.stringify(f); ok(/contos por trimestre/.test(txt), 'a ficha mostra o custo por trimestre');
  // ataque
  const E = e; E.evt = []; E.esq = []; E.feras = []; E.money = 9000; const L = []; for (let k = 22; k >= 0; k--) L.push(y * W + x + k); E.feras = [{ id: 90003, t: 'forca', q: 'reb', p: L, k: 0, g: 0, i: L[0], al: 0, n: 40, n0: 40 }];
  await s({ c: 'abrir', s: JSON.stringify(E) }); f = (await s({ c: 'clica', i: L[0] })).find(m => m.t === 'ficha'); const bt = f.bt.find(b => /toda a tropa/.test(b.t)); ok(bt && !bt.off, 'botão: ' + (bt && bt.t)); await s({ c: 'toca', i: L[0], ds: bt.ds }); await s({ c: 'toca', i: L[0], ds: { a: 'mil' } });
  e = await estado(); const n = e.esq.filter(z => !z.mil).reduce((a, z) => a + z.n, 0); ok(n > 12, `saem ${n} homens em ${e.esq.length} grupos`); if (process.argv[4]) fs.writeFileSync(process.argv[4], JSON.stringify(e));
  const an = await anda(60); let lut = 0, pri = -1; an.forEach((l, k) => { if (l.some(a => a[1] === 'tropa' && a[9])) { lut++; if (pri < 0) pri = k; } }); ok(lut > 2, `combate de ${lut} semanas, começando na ${pri}ª`); e = await estado(); console.log(e.log.slice(0, 6).map(l => '   ' + l.txt).reverse().join('\n')); ok(!e.feras.some(z => z.id === 90003 && !z.volta) || e.esq.length === 0, 'o ataque teve desfecho');
  ok(!an.flat().some(a => a.some(v => typeof v === 'number' && !isFinite(v))), 'nenhum número quebrado');
  // dispensa e falência
  f = await ficha(); const t0 = (await estado()).B[g.id].tx; if (t0) { await s({ c: 'toca', i: g.i, ds: { a: 'td10' } }); ok((await estado()).B[g.id].tx === 0, 'dispensados voltam ao trabalho'); }
  ok(er === 0, 'sem erros'); p.kill(); process.exit(er ? 1 : 0);
})();

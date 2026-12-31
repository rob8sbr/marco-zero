// Ruas que saem do largo têm de ficar retas e na grade. Uso: node testes/largo.js /tmp/regras.js
const { spawn } = require('child_process'); const p = spawn('node', [process.argv[2]]); let b = ''; const w = [];
p.stdout.on('data', d => { b += d; let k; while ((k = b.indexOf('\n')) >= 0) { w.push(JSON.parse(b.slice(0, k))); b = b.slice(k + 1); } });
const s = async (o, t = 60) => { w.length = 0; p.stdin.write(JSON.stringify(o) + '\n'); while (!w.length) await new Promise(r => setTimeout(r, 2)); await new Promise(r => setTimeout(r, t)); return w.slice(); };
(async () => {
  let r = await s({ c: 'novo', nome: 'T', semente: 1, estilo: 'planicie', ini: 1750, dif: 0, rit: 0 }, 1500); const W = r.find(m => m.t === 'mundo').W, e = r.find(m => m.t === 'estado');
  r = await s({ c: 'fundar', i: e.onde ?? e.cen }, 400); const c = r.find(m => m.t === 'estado').cen, v = r.find(m => m.vias).vias; let mau = 0, desvio = 0; const ocupa = new Set(); for (const q of (r.find(m => m.t === 'estado').B || [])) for (const i of (q.c || [q.i])) ocupa.add(i);
  const x0 = c % W + .5, y0 = Math.floor(c / W) + .5; for (const [i, t, x, y] of v) if (Math.max(Math.abs(i % W - c % W), Math.abs(Math.floor(i / W) - Math.floor(c / W))) === 2 && (Math.abs(x - i % W - .5) > .01 || Math.abs(y - Math.floor(i / W) - .5) > .01)) { mau++; console.log('fora da grade', i, x - x0, y - y0); }
  await s({ c: 'pega', f: 'via' }); let n = 0;
  for (const D of [6, 10, 16]) for (let l = -3; l <= 3; l++) for (const [dx, dy] of [[D, l], [-D, l], [l, D], [l, -D]]) for (const a of [c, c + 2, c - 2 * W, c + 2 * W + 2, c - 1]) {
    const q = (await s({ c: 'risca', a, b: c + dx + dy * W, n: ++n }, 0)).find(m => m.t === 'risca'); if (!q || !q.p || !q.p.length) continue; const l0 = q.p[0], X = l0.map(z => z[0]), Y = l0.map(z => z[1]), torta = Math.min(Math.max(...X) - Math.min(...X), Math.max(...Y) - Math.min(...Y));
    if (torta > .01) { const a0 = Math.floor(l0[0][0]) + Math.floor(l0[0][1]) * W, z = l0[l0.length - 1], hz = Math.abs(dx) >= Math.abs(dy), tem = l0.some((_, k) => { const g = hz ? a0 + k * Math.sign(z[0] - l0[0][0]) : a0 + k * Math.sign(z[1] - l0[0][1]) * W; return ocupa.has(g); }); if (tem) { desvio++; continue; } mau++; if (mau < 12) console.log('torta', [dx, dy], 'de', [a % W - c % W, Math.floor(a / W) - Math.floor(c / W)], torta.toFixed(2), JSON.stringify(l0).slice(0, 160)); } }
  console.log(`${n} traçados, ${mau} tortos, ${desvio} desviam de construção`); p.kill(); process.exit(mau ? 1 : 0);
})();

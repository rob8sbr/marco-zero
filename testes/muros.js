// Portão escolhido, torres, fosso e quina. Uso: node testes/muros.js /tmp/regras.js <partida com muro fechado> [saida.json]
const { spawn } = require('child_process'), fs = require('fs'); const p = spawn('node', [process.argv[2]]); let b = '', w = [], mau = 0;
p.stdout.on('data', d => { b += d; let k; while ((k = b.indexOf('\n')) >= 0) { w.push(JSON.parse(b.slice(0, k))); b = b.slice(k + 1); } }); p.stderr.on('data', d => console.log(String(d)));
const s = async o => { w = []; p.stdin.write(JSON.stringify(o) + '\n{"c":"fim-da-resposta"}\n'); while (!w.length || !/fim-da-resposta/.test(w[w.length - 1].m || '')) await new Promise(r => setTimeout(r, 1)); return w.slice(0, -1); };
const ok = (c, m) => { console.log(c ? 'certo  ' : 'ERRO   ', m); if (!c) mau = 1; }, salva = async () => JSON.parse((await s({ c: 'salvar' })).find(m => m.s).s);
(async () => { const S = JSON.parse(fs.readFileSync(process.argv[3], 'utf8')); S.money = 1e6; const W = S.w; await s({ c: 'abrir', s: JSON.stringify(S) });
  const mu = S.muro.map((v, i) => v ? i : -1).filter(i => i >= 0), reto = mu.filter(i => !(S.road[i] > 2) && (S.muro[i - 1] && S.muro[i + 1] && !S.muro[i - W] && !S.muro[i + W])), i = reto[reto.length >> 1]; console.log(mu.length, 'trechos de muro; prova em', i, '; ano', S.tick / 4 + (S.ini || 1750), 'centro', S.center);
  const toca = async (i, a) => { const f = (await s({ c: 'ficha', i })).find(m => m.t === 'ficha'), q = f.bt.find(x => x.ds.a === a); if (!q) { console.log('   sem botão', a, f.bt.map(x => x.ds.a).join(), JSON.stringify(f.txt).slice(0, 200)); return 0; } await s({ c: 'toca', ds: q.ds, i }); return 1; };
  ok(await toca(i, 'pg'), 'ficha oferece abrir portão'); let T = await salva(); ok(T.road[i] === 3 && T.gat[i] === 1, 'portão aberto');
  if (await toca(i, 'pt')) { T = await salva(); ok(T.gat[i] === 2, 'torres no portão'); }
  ok(await toca(i, 'fo'), 'ficha oferece fosso'); let r; for (let k = 0; k < 40; k++) { r = await s({ c: 'passo', n: 4 }); const j = r.find(m => m.jan); if (j) { const q = j.jan.bt.filter(x => !x.off).pop(); await s(q ? { c: 'escolhe', ds: q.ds } : { c: 'fecha' }); } }
  T = await salva(); const f = Object.keys(T.fos || {}).length, m = T.muro.filter(Boolean).length; ok(f > 0 && !(T.fosq || []).length, `fosso cavado em ${f} trechos, muro com ${m}`); ok(T.road[i] === 3, 'o portão continua lá depois de meses');
  if (process.argv[4]) fs.writeFileSync(process.argv[4], JSON.stringify(T));
  await s({ c: 'abrir', s: JSON.stringify(T) }); ok(await toca(i, 'pf'), 'portão pode ser fechado'); T = await salva(); ok(!T.road[i] && !T.gat[i], 'fechado'); p.kill(); process.exit(mau); })();

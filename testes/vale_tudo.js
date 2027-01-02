// Jogador automático: entra no pacote das regras (node regras/monta.js saida.js testes/vale_tudo.js) e mexe em tudo ao acaso, à procura de erro, de conta estragada e de texto com "undefined".
// Uso: node saida.js vale_tudo <ano inicial ou partida.json> <trimestres> <semente>
if (process.argv[2] === 'vale_tudo') {
  const [, , , ini, N3, sem] = process.argv, fs0 = require('fs'); let u = +sem * 7919 + 13; const az = () => (u = (u * 16807) % 2147483647) / 2147483647, um = l => l[Math.floor(az() * l.length)], visto = new Map(); let acoes = 0;
  const falha = (q, x) => { const s = String(x && x.stack || x).split('\n').slice(0, 4).join(' | ').slice(0, 420), k = q + s.replace(/\d+/g, '#').slice(0, 130); if (!visto.has(k)) { visto.set(k, 1); console.log('ERRO', year(), q, '::', s); } else visto.set(k, visto.get(k) + 1); };
  globalThis.PEGO = e => { if (e && e.message !== 'x') falha('engolido', e); };
  const ruim = /undefined|NaN|\[object|null (de|contos)|Infinity/, olha = (q, r) => { for (const m of [].concat(r)) { if (!m) continue; if (m.t === 'erro' && /Falha|Error/.test(m.m)) falha(q, m.m); if (m.erro) falha(q + ' ficha', m.erro); const { s, ...o } = m; const j = JSON.stringify(o, (k, v) => typeof v === 'number' && !Number.isFinite(v) ? 'NaN' : v), a = j && j.match(ruim); if (a) falha(q + ' texto', j.slice(Math.max(0, a.index - 90), a.index + 60)); } return [].concat(r); };
  const c = (q, m) => { acoes++; try { return olha(q + ' ' + JSON.stringify(m || {}).slice(0, 60), CMD[q](m || {})); } catch (e) { falha(q + ' ' + JSON.stringify(m || {}).slice(0, 60).replace(/\d+/g, '#'), e); return []; } };
  const janelas = r => { for (let g = 0; g < 8; g++) { const e = r.filter(m => m && m.t === 'estado').pop(); if (!e || !e.jan) return; const l = e.jan.bt.filter(b => !b.off); r = l.length && az() < .85 ? c('escolhe', { ds: um(l).ds }) : c('fecha'); } };
  if (/json$/.test(ini)) c('abrir', { s: fs0.readFileSync(ini, 'utf8') }); else { const r = c('novo', { nome: 'Vale', semente: +sem, estilo: um(Object.keys(ESTILOS)), ini: +ini, dif: 0, rit: 0 }); c('fundar', { i: r.find(m => m.onde !== undefined).onde }); }
  const perto = n => { const x = X(S.center) + Math.round((az() - .5) * 2 * n), y = Y(S.center) + Math.round((az() - .5) * 2 * n); return inside(x, y) ? I(x, y) : S.center; };
  for (let t = 0; t < +N3 && !S.over; t++) {
    const raio = 8 + Math.sqrt(S.pop) * .5; if (az() < .8) { S.money = Math.max(S.money, 4e4); for (const k in S.est) S.est[k] = Math.max(S.est[k], armazem(k) * .8); }
    for (let n = 0; n < 5; n++) { const a = az();
      if (a < .32) { const k = um(Object.keys(PUB).filter(k => !PUB[k].via && !velho(k) && !falta(k) && !cheio(k))); if (k) for (let g = 0; g < 25; g++) { const i = perto(raio); let ok = false; try { ok = !canBuild(k, i); } catch (e) { falha('canBuild ' + k, e); } if (ok) { c('obra', { k, i }); break; } } }
      else if (a < .45) { const p = perto(raio), q = I(Math.min(W - 2, X(p) + 1 + Math.floor(az() * 7)), Math.min(H - 2, Y(p) + 1 + Math.floor(az() * 6))); c('zona', { a: p, b: q, z: um([1, 1, 2, 3, 3, 4, 6, 7, 8, 0]) }); }
      else if (a < .58) { const p = perto(raio), q = perto(raio); c('cota', { o: 'via', a: p, b: q, tipo: 'terra' }); c('via', { a: p, b: q, tipo: um(['terra', 'pedra', 'asfalto', 'luz', 'esgoto', 'agua']) }); }
      else if (a < .62) c('destruir', { a: perto(raio), b: perto(raio) % 2 ? perto(raio) : perto(3), modo: 'tudo' }) && 0;
      else if (a < .66) { const p = perto(raio); c('muro', { a: p, b: I(Math.min(W - 2, X(p) + 6), Y(p)), tipo: um(['pal', 'muro']) }); }
      else if (a < .7) { for (const f of ['via', 'zona', 'obra', 'expl', 'dest']) { const r = c('pega', { f }), b = (r[0] && r[0].bt || []).filter(b => !b.off); if (b.length) c('bandeja', { ds: um(b).ds }); const p = perto(raio), q = perto(raio); c('risca', { a: p, b: q, n: 1 }); if (az() < .5) { c('onde', {}); c('solta', { a: p, b: q, n: 1 }); } } c('pega', { f: 'ver' }); }
      else if (a < .76) c('toca', { ds: { praca: 1 } });
      else { const l = Object.values(S.B), b = um(l); if (b) { const r = c('ficha', { i: b.i }), f = r.find(m => m.t === 'ficha'), q = f && f.bt ? f.bt.filter(b => !b.off && !/de[mr]|rem/.test(String(b.ds.a))) : []; if (q.length) janelas(c('toca', { i: b.i, ds: um(q).ds })); if (az() < .1) c('historico', { id: b.id }); } } }
    if (t % 6 === 0) for (const g of Object.keys(GRUPOS)) { const r = c('painel', { g }), l = r[0] && r[0].s ? r[0].s.flatMap(s => s.bt || []).filter(b => !b.off) : []; if (l.length && az() < .5) janelas(c('lado', { ds: um(l).ds })); }
    if (t % 10 === 0) { for (const v of ['armazem', 'livro', 'biblioteca']) { janelas(c('mostra', { v })); c('fecha'); } c('galeria'); c('catalogo'); c('cidade'); c('orcamento', {}); for (const b of Object.values(S.B)) if (az() < .25) c('ficha', { i: b.i }); for (let n = 0; n < 40; n++) c('clica', { i: perto(raio * 1.5) }); for (const k of ['agua', 'esg', 'educacao', 'seguranca', 'carga', 'zona', 'solo', '']) c('lente', { v: k }); }
    for (let n = 0; n < 6; n++) { const r = c('passo', { n: 2 }); janelas(r); }
    for (const [k, v] of Object.entries({ money: S.money, pop: S.pop, support: S.support, ali: S.ali, sat: S.sat, ...S.est })) if (!Number.isFinite(v)) { falha('conta ' + k, 'valor ' + v); S.money = Number.isFinite(S.money) ? S.money : 1e4; }
    if (S.tb) for (const [k, v] of Object.entries(S.tb)) if (typeof v === 'number' && (!Number.isFinite(v) || v < -1e-6)) falha('trabalho ' + k, 'valor ' + v);
    for (let i = 0; i < N; i++) if (S.b[i] && !S.B[S.b[i]]) { falha('mapa', 'quadra aponta para prédio que não existe'); break; }
    if (t % 40 === 39) { const a = JSON.stringify(S); c('abrir', { s: a }); if (Object.keys(S.B).length !== Object.keys(JSON.parse(a).B).length) falha('salvar', 'número de prédios mudou ao reabrir'); } }
  if (process.env.SALVA) fs0.writeFileSync(process.env.SALVA, JSON.stringify(S));
  console.log('fim', ini, 'semente', sem, 'ano', year(), 'gente', Math.round(S.pop), 'prédios', Object.keys(S.B).length, 'ações', acoes, 'erros distintos', visto.size, S.over ? 'acabou: ' + S.over : ''); process.exit(visto.size ? 1 : 0);
}

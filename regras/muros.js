// ---------- Portões escolhidos, portão com torres e fosso (Marco Zero, 31/12/2026) ----------
// S.gat[i]: 1 portão, 2 portão com torres. S.fos[i]: 1 quando o fosso daquele trecho está cavado; S.fosq é o que falta cavar.
// Portão é sempre um trecho de via oficial (S.road > 2) em cima do muro: assim todas as regras de passagem valem sem mudar nada.
const viz4 = i => [[1, 0], [-1, 0], [0, 1], [0, -1]].filter(([a, b]) => inside(X(i) + a, Y(i) + b)).map(([a, b]) => I(X(i) + a, Y(i) + b));
const portaoQuote = i => ({ m: Math.ceil((S.muro[i] === 2 ? 6 : 16) * price()) }), torresQuote = i => ({ m: Math.ceil((S.muro[i] === 2 ? 26 : 60) * price()) });
function todoMuro(i) { const q = [i], s = new Set(q); for (let k = 0; k < q.length; k++) around(q[k], 1, j => { if (!s.has(j) && S.muro[j]) { s.add(j); q.push(j); } }); return q; }
const semFosso = i => todoMuro(i).filter(j => !(S.fos || {})[j] && !(S.fosq || []).includes(j)), fossoQuote = i => ({ m: Math.ceil(semFosso(i).length * 2.6 * price()) });
function abrePortao(i) { if (S.road[i] > 2) return 'Este trecho já é um portão.'; const e = pay(portaoQuote(i)); if (e) return e; S.road[i] = 3; (S.gat ||= {})[i] = 1; for (const j of viz4(i)) if (!S.muro[j] && dry(j) && !S.road[j] && !S.b[j] && !S.al[j]) { S.road[j] = 1; S.wear[j] = Math.max(S.wear[j], 9); S.mata[j] = 0; } cercado(); LAB = null; log('Um portão novo se abre no muro.', 'bom', i); needs(); return ''; }
function fechaPortao(i) { S.road[i] = S.wear[i] = S.tr[i] = 0; delete S.gat[i]; cercado(); LAB = null; return ''; }
function poeTorres(i) { const e = pay(torresQuote(i)); if (e) return e; (S.gat ||= {})[i] = 2; log('Duas torres passam a guardar o portão.', 'bom', i); return ''; }
function cavaFosso(i) { const l = semFosso(i); if (!l.length) return 'O fosso já está completo.'; const e = pay(fossoQuote(i)); if (e) return e; (S.fosq ||= []).push(...l); return ''; }
function semanaMuros() {
  if (S.fosq && S.fosq.length) { const l = S.fosq.splice(0, 3); for (const i of l) if (S.muro[i]) (S.fos ||= {})[i] = 1; if (!S.fosq.length) log('O fosso está pronto em volta do muro.', 'bom', l[0]); }
  for (const c of ['gat', 'fos']) if (S[c]) for (const i in S[c]) if (!S.muro[i] || (c === 'gat' && !(S.road[i] > 2))) delete S[c][i];
  for (let i = 0; i < N; i++) if (S.muro[i]) for (const d of [1, -1]) { const x = X(i), y = Y(i); if (!inside(x + d, y + 1)) continue; const j = I(x + d, y + 1), a = I(x + d, y), b = I(x, y + 1); if (S.muro[j] && !S.muro[a] && !S.muro[b] && S.road[a] > 2 && S.road[b] > 2 && !(S.road[i] > 2) && !(S.road[j] > 2)) { S.road[i] = Math.min(S.road[a], S.road[b]); LAB = null; } } } // rua que passava pela quina do muro sem portão
function fichaMuro(i) { const pa = S.muro[i] === 2, porta = S.road[i] > 2, g = (S.gat || {})[i] || 0, velhos_ = year() >= MURO.ate; let h = '';
  if (!porta) h += opB('pg', 'Abrir portão neste trecho', portaoQuote(i), 'As pessoas passam a entrar e sair por aqui.');
  else { if (g < 2 && !velhos_) h += teve('torre') ? opB('pt', 'Pôr torres no portão', torresQuote(i), 'O portão deixa de ser o ponto fraco do cerco.') : '<p class="mut">Pode ganhar torres depois de uma torre de vigia.</p>'; else if (g === 2) h += '<p>Portão guardado por duas torres.</p>'; if (S.gat && S.gat[i] && !viz4(i).some(j => S.road[j] > 2)) h += '<button class="op" data-a="pf">Fechar o portão<small>O muro volta a ser contínuo aqui.</small></button>'; }
  if (S.fosq && S.fosq.length) h += `<p><b>Fosso em obras:</b> faltam ${S.fosq.length} trechos.</p>`; else if (!velhos_) { const n = semFosso(i).length; h += n ? opB('fo', 'Cavar fosso em volta do muro', fossoQuote(i), `${n} trechos, do lado de fora. Invasores demoram mais e desistem mais vezes.`) : '<p>O muro tem fosso.</p>'; }
  return h; }
function acaoMuro(a, i) { return a === 'pg' ? abrePortao(i) : a === 'pt' ? poeTorres(i) : a === 'pf' ? fechaPortao(i) : a === 'fo' ? cavaFosso(i) : ''; }
function ladoFosso() { const o = []; for (const k in S.fos || {}) { const i = +k; let a = 0, b = 0; if (ENC) around(i, 1, j => { if (ENC[j]) { a += X(j) - X(i); b += Y(j) - Y(i); } }); if (!a && !b) { a = X(i) - X(S.center); b = Y(i) - Y(S.center); } const l = Math.hypot(a, b) || 1; o.push([i, +(a / l).toFixed(2), +(b / l).toFixed(2)]); } return o; }

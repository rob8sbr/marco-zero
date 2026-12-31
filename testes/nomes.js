// As regras viram um arquivo só: função de topo com nome repetido apaga a primeira em silêncio. Uso: node testes/nomes.js
const fs = require('fs'), p = require('path'), d = p.join(__dirname, '..', 'regras'), v = {}; let mau = 0;
for (const f of fs.readdirSync(d).filter(f => f.endsWith('.js') && f !== 'monta.js')) for (const m of fs.readFileSync(p.join(d, f), 'utf8').matchAll(/^(?:async )?function ([\w$]+)/gm)) { if (v[m[1]]) { console.log('ERRO   ', m[1], 'em', v[m[1]], 'e', f); mau = 1; } v[m[1]] = f; }
console.log(mau ? 'há nomes repetidos' : `certo   ${Object.keys(v).length} funções, nenhuma repetida`); process.exit(mau);

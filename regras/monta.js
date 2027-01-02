// Junta as regras em um arquivo só: node regras/monta.js <saida.js>
const fs = require('fs'), p = require('path'), le = f => fs.readFileSync(p.join(__dirname, f), 'utf8');
let j = le('jogo.js').replace(/^'use strict';$/m, '').replace(/\bfunction save\(/, 'let save = function (').replace(/\bconst save =/, 'let save =');
fs.writeFileSync(process.argv[2], ['(function () {', le('servidor.js'), le('sim.js').replace(/if \(typeof module !== 'undefined'\) module\.exports[\s\S]*$/, ''), le('arte.js'), le('casas.js'), le('cuidado.js'), le('muros.js'), le('campo.js'), le('avenidas.js'), le('viaduto.js'), le('arborizar.js'), le('santo.js'), le('terra.js'), le('missao.js'), le('tropa.js'), j, le('servidor2.js'), ...process.argv.slice(3).map(f => fs.readFileSync(f, 'utf8')), '})();'].join('\n'));

// Gera o webapp/Component-preload.js (sem build do UI5 tooling): junta os modulos do app num arquivo so.
// Uso: node preload.js  (rodar antes do deploy; o preload sai da fonte, nunca e editado a mao)
const fs = require('fs'), path = require('path');
const raiz = path.join(__dirname, 'webapp');
const ns = 'aig/central/agentes';
const mods = {};
(function andar(dir) {
  for (const f of fs.readdirSync(dir)) {
    const p = path.join(dir, f);
    if (fs.statSync(p).isDirectory()) { andar(p); continue; }
    const rel = path.relative(raiz, p).split(path.sep).join('/');
    if (rel === 'Component-preload.js' || rel === 'index.html' || rel.startsWith('css/') || rel.startsWith('test/')) continue;  // os testes OPA rodam pela pagina deles
    if (/\.(js|xml|json|properties)$/.test(rel)) mods[ns + '/' + rel] = fs.readFileSync(p, 'utf8');
  }
})(raiz);
fs.writeFileSync(path.join(raiz, 'Component-preload.js'),
  '//@ui5-bundle ' + ns + '/Component-preload.js\nsap.ui.require.preload(' + JSON.stringify(mods, null, 1) + ', "' + ns + '/Component-preload");\n');
console.log('Component-preload.js:', Object.keys(mods).join(', '));

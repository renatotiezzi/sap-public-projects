// Item 7 (27/11/2026): o i18n_en tem as mesmas chaves do i18n padrão, e toda chave que o app usa existe.
// Uso: node test/i18nChaves.js  (na pasta webapp ou de qualquer lugar). Sai com código 1 quando falta algo.
// Confere: (1) as chaves do i18n.properties contra as do i18n_en.properties e do i18n_pt.properties, nos dois
// sentidos; (2) as chaves lidas no controller (_t("...") e _plural(n, "...") + Um/Muitos, e as das tabelas de
// chaves) e na view ({i18n>...}) existem no padrão; (3) o mesmo número de {0}, {1} em cada idioma; (4) nenhum
// apóstrofo no texto com {0} (a UI5 o lê como escape e some com o texto).
"use strict";
const fs = require("fs"), path = require("path");
const raiz = path.join(__dirname, "..");

function ler(sArq) {
	const o = {};
	fs.readFileSync(path.join(raiz, "i18n", sArq), "latin1").split(/\r?\n/).forEach(function (l) {
		const s = l.trim();
		if (!s || s[0] === "#" || s[0] === "!") { return; }
		const i = s.search(/[=:]/);
		if (i < 0) { return; }
		const k = s.slice(0, i).trim();
		if (o[k] !== undefined) { erros.push(sArq + ": a chave " + k + " aparece duas vezes"); }
		o[k] = s.slice(i + 1).trim();
	});
	return o;
}
function marcadores(s) { return (s.match(/\{\d+\}/g) || []).sort().filter(function (x, i, a) { return a.indexOf(x) === i; }).join(","); }

const erros = [];
const padrao = ler("i18n.properties");
const chaves = Object.keys(padrao);
["i18n_en.properties", "i18n_pt.properties"].forEach(function (sArq) {
	const outro = ler(sArq);
	chaves.forEach(function (k) {
		if (outro[k] === undefined) { erros.push(sArq + ": falta a chave " + k); return; }
		if (marcadores(outro[k]) !== marcadores(padrao[k])) { erros.push(sArq + ": " + k + " tem " + (marcadores(outro[k]) || "nenhum marcador") + ", o padrão tem " + (marcadores(padrao[k]) || "nenhum")); }
		if (/\{\d+\}/.test(outro[k]) && outro[k].indexOf("'") >= 0) { erros.push(sArq + ": " + k + " tem apóstrofo com marcador"); }
	});
	Object.keys(outro).forEach(function (k) { if (padrao[k] === undefined) { erros.push(sArq + ": a chave " + k + " não existe no i18n.properties"); } });
});

// As chaves que o app usa
const usadas = {};
function usar(k, sOnde) { (usadas[k] = usadas[k] || []).push(sOnde); }
const sCtrl = fs.readFileSync(path.join(raiz, "controller", "Main.controller.js"), "utf8");
(sCtrl.match(/_t\(\s*"([A-Za-z0-9_]+)"/g) || []).forEach(function (m) { usar(m.match(/"(.+)"/)[1], "controller"); });
(sCtrl.match(/_plural\([^,]+,\s*"([A-Za-z0-9_]+)"\)/g) || []).forEach(function (m) {
	const b = m.match(/"(.+)"/)[1]; usar(b + "Um", "controller (plural)"); usar(b + "Muitos", "controller (plural)");
});
// As chaves escritas em ternário ou em tabela (GRAV_TXT, PEND_EST): toda string "torre..." do controller
(sCtrl.match(/"torre[A-Za-z0-9_]+"/g) || []).forEach(function (m) {
	const k = m.slice(1, -1);
	if (padrao[k] === undefined && padrao[k + "Um"] !== undefined) { return; }  // a base de um plural
	usar(k, "controller");
});
const sView = fs.readFileSync(path.join(raiz, "view", "Main.view.xml"), "utf8");
(sView.match(/i18n>([A-Za-z0-9_]+)/g) || []).forEach(function (m) { usar(m.slice(5), "view"); });
const sManifest = fs.readFileSync(path.join(raiz, "manifest.json"), "utf8");
(sManifest.match(/\{\{([A-Za-z0-9_]+)\}\}/g) || []).forEach(function (m) { usar(m.slice(2, -2), "manifest"); });
Object.keys(usadas).forEach(function (k) {
	if (padrao[k] === undefined) { erros.push("a chave " + k + " é usada (" + usadas[k][0] + ") e não existe no i18n.properties"); }
});
const semUso = chaves.filter(function (k) { return !usadas[k]; });

console.log("i18n.properties: " + chaves.length + " chaves; i18n_en e i18n_pt conferidos; " + Object.keys(usadas).length + " chaves usadas pelo app" +
	(semUso.length ? "; sem uso: " + semUso.join(", ") : ""));
if (erros.length) {
	console.error("FALHOU (" + erros.length + "):\n- " + erros.join("\n- "));
	process.exit(1);
}
console.log("OK: as chaves batem.");

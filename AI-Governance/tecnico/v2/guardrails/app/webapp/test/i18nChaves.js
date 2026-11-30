// O teste das chaves do i18n do Guardrails V2 (item 7, 27/11/2026). Uso: node test/i18nChaves.js (na pasta webapp)
// Confere: (1) o i18n_en e o i18n_pt têm as mesmas chaves do i18n padrão; (2) nenhum valor vazio; (3) o inglês não
// tem letra acentuada do português (sinal de texto que ficou sem tradução); (4) o mesmo {0}, {1} nos dois idiomas;
// (5) toda chave que a view ({i18n>chave}) e o controller (_t("chave") e _tn("chave")) pedem existe no padrão.
// Sai com código 1 quando algo falha.
const fs = require("fs"), path = require("path");
const raiz = path.join(__dirname, "..");

function ler(sArq) {
	const m = new Map();
	fs.readFileSync(path.join(raiz, "i18n", sArq), "utf8").split(/\r?\n/).forEach(function (l) {
		if (!l.trim() || /^\s*[#!]/.test(l)) { return; }
		const i = l.indexOf("=");
		if (i < 0) { return; }
		const k = l.slice(0, i).trim();
		const v = l.slice(i + 1).trim().replace(/\\u([0-9a-fA-F]{4})/g, function (_, h) { return String.fromCharCode(parseInt(h, 16)); });
		if (m.has(k)) { falhas.push(sArq + ": a chave " + k + " aparece duas vezes"); }
		m.set(k, v);
	});
	return m;
}
function marcadores(s) {
	return (s.match(/\{\d+\}/g) || []).sort().join(",");
}

const falhas = [];
const padrao = ler("i18n.properties");
const outros = { "i18n_en.properties": ler("i18n_en.properties"), "i18n_pt.properties": ler("i18n_pt.properties") };

Object.keys(outros).forEach(function (sArq) {
	const m = outros[sArq];
	padrao.forEach(function (v, k) { if (!m.has(k)) { falhas.push(sArq + ": falta a chave " + k); } });
	m.forEach(function (v, k) {
		if (!padrao.has(k)) { falhas.push(sArq + ": a chave " + k + " não existe no i18n.properties"); return; }
		if (!v) { falhas.push(sArq + ": a chave " + k + " está vazia"); }
		if (marcadores(v) !== marcadores(padrao.get(k))) { falhas.push(sArq + ": " + k + " tem outros marcadores ({0}...) que o padrão"); }
	});
});
padrao.forEach(function (v, k) { if (!v) { falhas.push("i18n.properties: a chave " + k + " está vazia"); } });
outros["i18n_en.properties"].forEach(function (v, k) {
	if (/[áàâãéêíóôõúçÁÀÂÃÉÊÍÓÔÕÚÇ]/.test(v)) { falhas.push("i18n_en.properties: " + k + " parece português: " + v); }
	// O ResourceBundle trata o apóstrofo como aspas quando há {0}: no inglês, nada de contração
	if (/\{\d+\}/.test(v) && v.indexOf("'") >= 0) { falhas.push("i18n_en.properties: " + k + " tem apóstrofo com {0}"); }
});

// As chaves que a tela pede
const sView = fs.readFileSync(path.join(raiz, "view", "Main.view.xml"), "utf8");
const sCtrl = fs.readFileSync(path.join(raiz, "controller", "Main.controller.js"), "utf8");
const pedidas = new Set();
(sView.match(/i18n>([A-Za-z0-9_]+)/g) || []).forEach(function (s) { pedidas.add(s.slice(5)); });
(sCtrl.match(/_t\("([A-Za-z0-9_]+)"/g) || []).forEach(function (s) { pedidas.add(s.slice(4, -1)); });
(sCtrl.match(/_tn\("([A-Za-z0-9_]+)"/g) || []).forEach(function (s) { pedidas.add(s.slice(5, -1) + "Um"); pedidas.add(s.slice(5, -1) + "Muitos"); });
// As chaves montadas no controller (o efeito, a gravidade, os tipos de usuário, o plural por regra)
(sCtrl.match(/"(efeito|painel|cartao|grupo|quebras|req|funcao)[A-Z][A-Za-z0-9]*"/g) || []).forEach(function (s) {
	const k = s.slice(1, -1);
	if (k !== "painelRegra" && k !== "grupos") { pedidas.add(k); }
});
pedidas.forEach(function (k) {
	if (padrao.has(k) || padrao.has(k + "Um")) { return; }
	falhas.push("a tela pede a chave " + k + ", que não existe no i18n.properties");
});

console.log("i18n.properties: " + padrao.size + " chaves; i18n_en: " + outros["i18n_en.properties"].size +
	"; i18n_pt: " + outros["i18n_pt.properties"].size + "; pedidas pela view e pelo controller: " + pedidas.size);
if (falhas.length) {
	console.log("FALHOU (" + falhas.length + "):\n- " + falhas.join("\n- "));
	process.exit(1);
}
console.log("OK: as mesmas chaves nos três arquivos, o inglês sem português e toda chave pedida existe.");

// O teste das chaves do i18n do app IA & Agentes (item 7, 27/11/2026).
// Confere que o i18n_en.properties (e o i18n_pt) têm as mesmas chaves do i18n.properties padrão, que cada texto tem os
// mesmos {0}, {1} nos dois idiomas e que nenhum texto com {0} tem apóstrofo solto (o formatMessage o engoliria).
// Também confere que toda chave que a view ({i18n>chave}) e o controller (_t("chave")) pedem existe no padrão.
// Uso: node test/i18nChaves.js   (na pasta webapp; sai com código 1 quando algo não bate)
"use strict";
const fs = require("fs");
const path = require("path");

const raiz = path.join(__dirname, "..");
const pasta = path.join(raiz, "i18n");

function ler(sArquivo) {
	const m = new Map();
	fs.readFileSync(path.join(pasta, sArquivo), "utf8").split(/\r?\n/).forEach(function (l, i) {
		if (!l.trim() || /^\s*[#!]/.test(l)) { return; }
		const j = l.indexOf("=");
		if (j < 0) { throw new Error(sArquivo + ":" + (i + 1) + " sem '='"); }
		const k = l.slice(0, j).trim();
		if (m.has(k)) { throw new Error(sArquivo + ": a chave " + k + " aparece duas vezes"); }
		m.set(k, l.slice(j + 1).replace(/\\u([0-9a-fA-F]{4})/g, function (x, h) { return String.fromCharCode(parseInt(h, 16)); }));
	});
	return m;
}
function marcas(s) {
	return (s.match(/\{\d+\}/g) || []).sort().filter(function (x, i, a) { return a.indexOf(x) === i; }).join("");
}

const padrao = ler("i18n.properties");
const erros = [];
["i18n_en.properties", "i18n_pt.properties"].forEach(function (sOutro) {
	const outro = ler(sOutro);
	padrao.forEach(function (v, k) {
		if (!outro.has(k)) { erros.push(sOutro + ": falta a chave " + k); return; }
		if (marcas(v) !== marcas(outro.get(k))) { erros.push(sOutro + ": " + k + " tem " + (marcas(outro.get(k)) || "nenhum {n}") + ", o padrão tem " + (marcas(v) || "nenhum {n}")); }
		if (!outro.get(k).trim()) { erros.push(sOutro + ": " + k + " está vazia"); }
	});
	outro.forEach(function (v, k) {
		if (!padrao.has(k)) { erros.push(sOutro + ": a chave " + k + " não existe no i18n.properties"); }
	});
	outro.forEach(function (v, k) {
		if (/\{\d+\}/.test(v) && /'/.test(v)) { erros.push(sOutro + ": " + k + " tem {n} e apóstrofo ' (use ’)"); }
	});
});

// As chaves que a fonte pede ({i18n>chave} nas views, _t("chave") e _plural("chave") no controller)
function arquivos(dir) {
	return fs.readdirSync(dir).reduce(function (a, f) {
		const p = path.join(dir, f);
		if (fs.statSync(p).isDirectory()) { return f === "test" || f === "i18n" ? a : a.concat(arquivos(p)); }
		return /\.(js|xml)$/.test(f) && f !== "Component-preload.js" ? a.concat([p]) : a;
	}, []);
}
const fonte = arquivos(raiz).map(function (f) { return fs.readFileSync(f, "utf8"); }).join("\n");
const pedidas = new Set();
(fonte.match(/i18n>\w+/g) || []).forEach(function (x) { pedidas.add(x.slice(5)); });
// (a chave montada em código, como _t("iasTipo" + t.chave + "Texto"), fica de fora: o prefixo não é chave)
(fonte.match(/_t\("\w+"(?!\s*\+)/g) || []).forEach(function (x) { pedidas.add(x.slice(4, -1)); });
(fonte.match(/_plural\("\w+"/g) || []).forEach(function (x) { const k = x.slice(9, -1); pedidas.add(k + "Um"); pedidas.add(k + "Muitos"); });
pedidas.forEach(function (k) {
	if (!padrao.has(k)) { erros.push("a fonte pede a chave " + k + ", que não existe no i18n.properties"); }
});

if (erros.length) {
	console.error("i18nChaves: " + erros.length + " problema(s)\n- " + erros.join("\n- "));
	process.exit(1);
}
console.log("i18nChaves: ok - " + padrao.size + " chaves iguais no i18n, i18n_pt e i18n_en; " + pedidas.size + " chaves pedidas pela fonte, todas existem.");

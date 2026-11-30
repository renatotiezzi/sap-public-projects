// O i18n do Raio-X V2 (item 7, tecnico/v2/README.md): o i18n_en e o i18n_pt têm as mesmas chaves do i18n padrão,
// sem chave repetida e sem valor vazio. Uso: node test/i18nChaves.js (na pasta webapp). Sai com 1 se algo falhar.
"use strict";
const fs = require("fs"), path = require("path");
const pasta = path.join(__dirname, "..", "i18n");

function chaves(sArquivo) {
	const aLinhas = fs.readFileSync(path.join(pasta, sArquivo), "utf8").split(/\r?\n/);
	const mValor = new Map(), aRepetidas = [], aVazias = [];
	aLinhas.forEach(function (s) {
		const sLinha = s.trim();
		if (!sLinha || sLinha.charAt(0) === "#" || sLinha.charAt(0) === "!") { return; }
		const i = sLinha.search(/[=:]/);
		const k = (i < 0 ? sLinha : sLinha.slice(0, i)).trim(), v = i < 0 ? "" : sLinha.slice(i + 1).trim();
		if (mValor.has(k)) { aRepetidas.push(k); }
		if (!v) { aVazias.push(k); }
		mValor.set(k, v);
	});
	return { mValor: mValor, aRepetidas: aRepetidas, aVazias: aVazias };
}

const oPadrao = chaves("i18n.properties");
let nFalhas = 0;
function falha(s) { nFalhas++; console.log("FALHA " + s); }
[["i18n.properties", oPadrao]].concat(["i18n_pt.properties", "i18n_en.properties"].map(function (s) { return [s, chaves(s)]; }))
	.forEach(function (a) {
		const sNome = a[0], o = a[1];
		if (o.aRepetidas.length) { falha(sNome + ": chave repetida: " + o.aRepetidas.join(", ")); }
		if (o.aVazias.length) { falha(sNome + ": valor vazio: " + o.aVazias.join(", ")); }
		if (o === oPadrao) { return; }
		const aFaltam = [...oPadrao.mValor.keys()].filter(function (k) { return !o.mValor.has(k); });
		const aSobram = [...o.mValor.keys()].filter(function (k) { return !oPadrao.mValor.has(k); });
		if (aFaltam.length) { falha(sNome + ": faltam " + aFaltam.length + " chaves: " + aFaltam.join(", ")); }
		if (aSobram.length) { falha(sNome + ": sobram " + aSobram.length + " chaves: " + aSobram.join(", ")); }
		// Os marcadores {0}, {1} são os mesmos nas duas línguas
		oPadrao.mValor.forEach(function (v, k) {
			if (!o.mValor.has(k)) { return; }
			const f = function (x) { return (x.match(/\{\d+\}/g) || []).sort().join(""); };
			if (f(v) !== f(o.mValor.get(k))) { falha(sNome + ": a chave " + k + " tem marcadores diferentes do padrão"); }
		});
		console.log(sNome + ": " + o.mValor.size + " chaves");
	});
console.log("i18n.properties: " + oPadrao.mValor.size + " chaves");
console.log(nFalhas ? nFalhas + " falha(s)" : "OK: as chaves batem");
process.exit(nFalhas ? 1 : 0);

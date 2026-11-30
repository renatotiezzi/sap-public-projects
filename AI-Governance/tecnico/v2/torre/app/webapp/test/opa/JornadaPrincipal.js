/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A Torre abre com os números de hoje. O esperado sai da própria fixture: as chamadas somam permitidas e barradas.
	var nChamadas = Dados.fixture("kpi").linhas.reduce(function (n, x) {
		return n + (x.tipo === "CHAMADA" || x.tipo === "BARRADA" ? x.qtd : 0);
	}, 0);

	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.torrev2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Torre de controle: a tela com dados");

	opaTest("A Torre abre com os números de hoje", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheTela.iSeeOnlyTheContent();
		Then.onTheTela.iSeeTheValue("sap.m.NumericContent", "value", "/cards/chamadas/valor", String(nChamadas), "Chamadas de hoje");
		Then.onTheTela.iSeeTheValue("sap.m.NumericContent", "value", "/cards/ias/valor", "1", "IAs fora da política (a que teve barrada)");
		Given.iTeardownTheApp();
	});
});

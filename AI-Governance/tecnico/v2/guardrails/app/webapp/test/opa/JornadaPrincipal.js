/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// O Guardrails abre com as regras. O esperado sai da própria fixture.
	var oAtencao = Dados.fixture("atencao");

	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.regrasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Guardrails: a tela com dados");

	opaTest("O Guardrails abre com as regras e o que pede atenção", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheTela.iSeeOnlyTheContent();
		Then.onTheTela.iSeeTheValue("sap.m.NumericContent", "value", "/c/atencao", String(oAtencao.pedemAtencao), "Pedem atenção");
		Given.iTeardownTheApp();
	});
});

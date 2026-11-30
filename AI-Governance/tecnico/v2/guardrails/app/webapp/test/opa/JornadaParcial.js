/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota v2/atencao caída: as regras aparecem, com a faixa, e "Pedem atenção" é "—" (não sei), nunca 0.
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.regrasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Guardrails: a rota secundária caída (parcial)");

	opaTest("Sem o que pede atenção, a faixa avisa e \"Pedem atenção\" mostra —", function (Given, When, Then) {
		Given.iStartTheApp("parcial");
		Then.onTheTela.iSeeTheWarningStrip();
		Then.onTheTela.iSeeTheValue("sap.m.NumericContent", "value", "/c/atencao", "—", "Pedem atenção");
		Given.iTeardownTheApp();
	});
});

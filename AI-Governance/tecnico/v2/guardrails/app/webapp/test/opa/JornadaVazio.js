/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// O dia 1: nenhuma regra ligada. A tela leva a ativar o modelo Essencial, não mostra "0 regras ligadas".
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.regrasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Guardrails: o dia 1 (vazio)");

	opaTest("Sem regra ligada, a tela leva a ativar o modelo Essencial", function (Given, When, Then) {
		Given.iStartTheApp("vazio");
		Then.onTheTela.iSeeTheState("vazio", "Nenhuma regra ligada ainda", "Ativar o modelo Essencial");
		Given.iTeardownTheApp();
	});
});

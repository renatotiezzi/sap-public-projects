/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente na Investigação: escolher uma IA mostra o caso dela. Sem ninguém pedido, a tela já abre
	// a IA mais arriscada; o gerente escolhe a outra. O esperado sai da própria fixture.
	var oQuem = Dados.fixture("quem");
	var oCasos = Dados.fixture("casos");

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.investigacao.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("Investigação: o fluxo do gerente");

	opaTest("A lista de quem investigar aparece e abre a IA mais arriscada", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheInvestigacao.iSeeWhoToInvestigate(oQuem.quem.length);
		Then.onTheInvestigacao.iSeeTheCaseOf("CLAUDE-CODE-TESTE", oCasos["CLAUDE-CODE-TESTE"].trabalhos.length);
	});

	opaTest("Escolher uma IA mostra o caso dela", function (Given, When, Then) {
		When.onTheInvestigacao.iChoose("COPILOT-VENDAS");
		Then.onTheInvestigacao.iSeeTheCaseOf("COPILOT-VENDAS", oCasos["COPILOT-VENDAS"].trabalhos.length);
		Given.iTeardownTheApp();
	});
});

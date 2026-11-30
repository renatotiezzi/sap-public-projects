/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota quem caída: a tela diz que não conseguiu ler, nunca uma lista vazia que parece "ninguém fez nada".
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.raioxv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Investigação: a rota principal caída (erro)");

	opaTest("A rota quem caída mostra \"Não consegui ler\" e esconde a lista", function (Given, When, Then) {
		Given.iStartTheApp("erro");
		Then.onTheTela.iSeeTheState("erro", "Não consegui ler quem investigar", "Tentar de novo");
	});

	opaTest("Quando a rota volta, \"Tentar de novo\" mostra a lista", function (Given, When, Then) {
		Given.iChangeTheCaseTo("ok");
		When.onTheTela.iPressTryAgain();
		Then.onTheTela.iSeeOnlyTheContent();
		Then.onTheInvestigacao.iSeeWhoToInvestigate(Dados.fixture("quem").quem.length);
		Given.iTeardownTheApp();
	});
});

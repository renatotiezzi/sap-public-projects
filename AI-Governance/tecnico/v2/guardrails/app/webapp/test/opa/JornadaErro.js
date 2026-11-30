/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota catalogo caída: a tela diz que não conseguiu ler, nunca "0 regras ligadas".
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.regrasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Guardrails: a rota principal caída (erro)");

	opaTest("A rota catalogo caída mostra \"Não consegui ler\" e esconde as regras", function (Given, When, Then) {
		Given.iStartTheApp("erro");
		Then.onTheTela.iSeeTheState("erro", "Não consegui ler as regras", "Tentar de novo");
	});

	opaTest("Quando a rota volta, \"Tentar de novo\" mostra as regras", function (Given, When, Then) {
		Given.iChangeTheCaseTo("ok");
		When.onTheTela.iPressTryAgain();
		Then.onTheTela.iSeeOnlyTheContent();
		Given.iTeardownTheApp();
	});
});

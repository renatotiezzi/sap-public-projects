/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota v2/kpi caída: a tela diz que não conseguiu ler, nunca zero nem "tudo bem".
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.torrev2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Torre de controle: a rota principal caída (erro)");

	opaTest("A rota v2/kpi caída mostra \"Não consegui ler\" e esconde os números", function (Given, When, Then) {
		Given.iStartTheApp("erro");
		Then.onTheTela.iSeeTheState("erro", "torreErroTitulo", "torreErroTentar");
	});

	opaTest("Quando a rota volta, \"Tentar de novo\" mostra os números", function (Given, When, Then) {
		Given.iChangeTheCaseTo("ok");
		When.onTheTela.iPressTryAgain();
		Then.onTheTela.iSeeOnlyTheContent();
		Given.iTeardownTheApp();
	});
});

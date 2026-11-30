/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota resumo caída: a tela diz que não conseguiu ler, nunca "0 IAs" nem "nenhuma pede você".
	var aIds = Dados.fixture("resumo").agentes.map(function (a) { return a.agenteId; });
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.iasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("IAs e agentes: a rota principal caída (erro)");

	opaTest("A rota resumo caída mostra \"Não consegui ler\" e esconde as IAs", function (Given, When, Then) {
		Given.iStartTheApp("erro");
		Then.onTheTela.iSeeTheState("erro", "Não consegui ler as IAs e os agentes", "Tentar de novo");
	});

	opaTest("Quando a rota volta, \"Tentar de novo\" mostra as IAs", function (Given, When, Then) {
		Given.iChangeTheCaseTo("ok");
		When.onTheTela.iPressTryAgain();
		Then.onTheTela.iSeeOnlyTheContent();
		Then.onTheIas.iSeeTheIas(aIds);
		Given.iTeardownTheApp();
	});
});

/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente no Painel: os números aparecem, com as contas do dicionário único (chamadas = permitidas
	// + barradas + erro; IAs fora = cadastradas com barrada ou entrada por fora; graves = casos ALTA ou CRITICA).
	var oKpi = Dados.fixture("kpi");

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.visao.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("Painel: o fluxo do gerente");

	opaTest("Os números do dia aparecem", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onThePainel.iSeeTheNumber("chamadas", oKpi.esperado.chamadas);
		Then.onThePainel.iSeeTheNumber("ias", oKpi.esperado.ias);
		Then.onThePainel.iSeeTheNumber("graves", oKpi.esperado.graves);
		Then.onThePainel.iSeeTheIas(oKpi.agentes.length);
		Given.iTeardownTheApp();
	});
});

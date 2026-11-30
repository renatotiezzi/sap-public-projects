/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente no Monitor: abrir as chamadas pela porta e ver a lista. O esperado sai da fixture.
	var aEsperadas = Dados.fixture("monitor").chamadas.lista.map(function (c) { return c.alvo + ":" + c.resultado; });

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.monitor.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("Monitor: o fluxo do gerente");

	opaTest("A lista de chamadas aparece", function (Given, When, Then) {
		Given.iStartTheApp();
		When.onTheMonitor.iOpenTheTab("chamadas");
		Then.onTheMonitor.iSeeTheCalls(aEsperadas);
		Given.iTeardownTheApp();
	});
});

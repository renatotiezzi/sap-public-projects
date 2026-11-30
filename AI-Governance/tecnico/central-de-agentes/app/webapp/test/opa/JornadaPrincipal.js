/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente na Central: a lista de agentes aparece (as IAs de fora e os agentes do produto, num
	// cartão só quando o agente do produto também tem cadastro na porta). O esperado sai da fixture.
	var oEsperado = Dados.fixture("central").esperado;

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.central.agentes.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("Central de Agentes: o fluxo do gerente");

	opaTest("A lista de agentes aparece", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheCentral.iSeeTheAgents(oEsperado.cartoes);
		Then.onTheCentral.iSeeTheOutsideCount(oEsperado.fora);
		Given.iTeardownTheApp();
	});
});

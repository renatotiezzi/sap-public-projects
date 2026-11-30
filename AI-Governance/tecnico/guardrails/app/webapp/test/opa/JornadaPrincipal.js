/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente em IAs e agentes: a lista de IAs aparece e abrir uma mostra o acesso dela.
	// O esperado sai da própria fixture.
	var oResumo = Dados.fixture("resumo");
	var aIds = oResumo.agentes.map(function (a) { return a.agenteId; });
	var oPol = oResumo.politicas.filter(function (p) { return p.id === "CONSULTA"; })[0];

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.guardrails.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("IAs e agentes: o fluxo do gerente");

	opaTest("A lista de IAs aparece", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheIas.iSeeTheIas(aIds);
	});

	opaTest("Abrir uma IA mostra o acesso", function (Given, When, Then) {
		When.onTheIas.iOpenTheIa("CLAUDE-CODE-TESTE");
		Then.onTheIas.iSeeTheAccessOf("CLAUDE-CODE-TESTE", oPol.funcoesTxt);
		Given.iTeardownTheApp();
	});
});

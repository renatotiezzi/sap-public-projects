/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Main"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A jornada do gerente nas Regras: o catálogo aparece com os grupos, abrir uma regra mostra o porquê,
	// e "Criar uma regra" abre o assistente. O esperado sai da própria fixture.
	var oCat = Dados.fixture("catalogo");
	var oQuebras = Dados.fixture("quebras");
	var oP01 = oCat.grupos[0].regras[0];

	Opa5.extendConfig({
		arrangements: new Dados(),
		viewNamespace: "aig.regras.view.",
		autoWait: true,
		timeout: 30
	});

	QUnit.module("Regras: o fluxo do gerente");

	opaTest("O catálogo aparece com as três partes e os grupos", function (Given, When, Then) {
		Given.iStartTheApp();
		Then.onTheRegras.iSeeTheCatalog({ vigias: ["P", "L", "F"], grupos: 3, regras: ["P01", "P02", "L01"] });
		Then.onTheRegras.iSeeTheNumberOfRulesOn(String(oCat.ligadas));
	});

	opaTest("Abrir uma regra mostra o porquê e as quebras", function (Given, When, Then) {
		Then.onTheRegras.iSeeTheWhyOfRule(oP01.id, oP01.porque);
		When.onTheRegras.iPressTheBreaksOfRule(oP01.id);
		Then.onTheRegras.iSeeTheBreaksOfRule(oP01.id, oQuebras.quebras.length);
		When.onTheRegras.iCloseTheBreaksDialog();
	});

	opaTest("Criar uma regra abre o assistente", function (Given, When, Then) {
		When.onTheRegras.iPressCreateRule();
		Then.onTheRegras.iSeeTheWizard(oCat.funcoes.length);
		Given.iTeardownTheApp();
	});
});

/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// O dia 1: nenhuma IA cadastrada e nenhum número. A tela guia para conectar a primeira, não mostra zeros.
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.torrev2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Torre de controle: o dia 1 (vazio)");

	opaTest("Sem IA e sem número, a tela leva a conectar a primeira", function (Given, When, Then) {
		Given.iStartTheApp("vazio");
		Then.onTheTela.iSeeTheState("vazio", "torreVazioTitulo", "torreVazioConectar");
		Given.iTeardownTheApp();
	});
});

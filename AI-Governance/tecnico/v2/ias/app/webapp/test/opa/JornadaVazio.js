/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// O dia 1: nenhuma IA cadastrada. A tela guia para conectar a primeira, não mostra "0 IAs".
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.iasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("IAs e agentes: o dia 1 (vazio)");

	opaTest("Sem IA cadastrada, a tela leva a conectar a primeira", function (Given, When, Then) {
		Given.iStartTheApp("vazio");
		Then.onTheTela.iSeeTheState("vazio", "Conecte a primeira IA", "Conectar a primeira IA");
		Given.iTeardownTheApp();
	});
});

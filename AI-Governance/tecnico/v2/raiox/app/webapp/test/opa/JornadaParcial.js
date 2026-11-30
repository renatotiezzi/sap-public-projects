/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota v2/nivel caída: a lista aparece, com a faixa, e ninguém aparece como Normal (é "Sem leitura").
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.raioxv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Investigação: a rota secundária caída (parcial)");

	opaTest("Sem o nível dos casos, a faixa avisa e a lista diz \"Sem leitura\"", function (Given, When, Then) {
		Given.iStartTheApp("parcial");
		Then.onTheTela.iSeeTheWarningStrip();
		Then.onTheTela.iSeeTheValue("sap.m.ObjectStatus", "text", "riscoTexto", "Sem leitura", "O nível de cada um na lista", "/quem");
		Given.iTeardownTheApp();
	});
});

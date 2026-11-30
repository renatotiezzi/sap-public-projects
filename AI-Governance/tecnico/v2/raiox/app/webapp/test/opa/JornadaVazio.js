/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// O dia 1: ninguém usou a porta nos últimos 7 dias. A tela guia, não mostra uma lista vazia.
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.raioxv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("Investigação: o dia 1 (vazio)");

	opaTest("Sem ninguém na semana, a tela diz isso e leva às IAs conectadas", function (Given, When, Then) {
		Given.iStartTheApp("vazio");
		Then.onTheTela.iSeeTheState("vazio", "Ninguém para investigar nos últimos 7 dias", "Ver as IAs conectadas");
		Given.iTeardownTheApp();
	});
});

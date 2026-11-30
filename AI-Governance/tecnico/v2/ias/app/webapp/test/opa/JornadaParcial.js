/* global QUnit */
sap.ui.define([
	"sap/ui/test/opaQunit",
	"sap/ui/test/Opa5",
	"./Dados",
	"./pages/Estados"
], function (opaTest, Opa5, Dados) {
	"use strict";

	// A rota v2/ias caída: as IAs aparecem, com a faixa, e "Pedem você" é "—" (não sei), nunca 0.
	Opa5.extendConfig({ arrangements: new Dados(), viewNamespace: "aig.iasv2.view.", autoWait: true, timeout: 30 });

	QUnit.module("IAs e agentes: a rota secundária caída (parcial)");

	opaTest("Sem os casos de cada IA, a faixa avisa e \"Pedem você\" mostra —", function (Given, When, Then) {
		Given.iStartTheApp("parcial");
		Then.onTheTela.iSeeTheWarningStrip();
		Then.onTheTela.iSeeTheValue("sap.m.NumericContent", "value", "/v2num/pedem", "—", "Pedem você");
		Given.iTeardownTheApp();
	});
});

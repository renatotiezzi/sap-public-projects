/* global QUnit */
// Todas as jornadas do app Guardrails. O QUnit (carregado pela página) não começa sozinho: espera a UI5 iniciar
// e as jornadas serem lidas.
QUnit.config.autostart = false;
QUnit.config.reorder = false;

sap.ui.getCore().attachInit(function () {
	"use strict";
	sap.ui.require([
		"aig/regrasv2/test/opa/JornadaPrincipal",
		"aig/regrasv2/test/opa/JornadaVazio",
		"aig/regrasv2/test/opa/JornadaErro",
		"aig/regrasv2/test/opa/JornadaParcial"
	], function () {
		QUnit.start();
	});
});

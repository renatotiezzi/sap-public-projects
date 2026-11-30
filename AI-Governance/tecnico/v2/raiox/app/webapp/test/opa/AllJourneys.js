/* global QUnit */
// Todas as jornadas do app Investigação. O QUnit (carregado pela página) não começa sozinho: espera a UI5 iniciar
// e as jornadas serem lidas.
QUnit.config.autostart = false;
QUnit.config.reorder = false;

sap.ui.getCore().attachInit(function () {
	"use strict";
	sap.ui.require([
		"aig/raioxv2/test/opa/JornadaPrincipal",
		"aig/raioxv2/test/opa/JornadaVazio",
		"aig/raioxv2/test/opa/JornadaErro",
		"aig/raioxv2/test/opa/JornadaParcial"
	], function () {
		QUnit.start();
	});
});

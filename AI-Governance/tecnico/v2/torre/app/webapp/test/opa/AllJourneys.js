/* global QUnit */
// Todas as jornadas do app Torre de controle. O QUnit (carregado pela página) não começa sozinho: espera a UI5 iniciar
// e as jornadas serem lidas.
QUnit.config.autostart = false;
QUnit.config.reorder = false;

sap.ui.getCore().attachInit(function () {
	"use strict";
	sap.ui.require([
		"aig/torrev2/test/opa/JornadaPrincipal",
		"aig/torrev2/test/opa/JornadaVazio",
		"aig/torrev2/test/opa/JornadaErro"
	], function () {
		QUnit.start();
	});
});

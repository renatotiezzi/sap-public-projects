/* global QUnit */
// Todas as jornadas do app Central de Agentes. O QUnit (carregado pela página) não começa sozinho: espera a UI5 iniciar
// e as jornadas serem lidas.
QUnit.config.autostart = false;
QUnit.config.reorder = false;

sap.ui.getCore().attachInit(function () {
	"use strict";
	sap.ui.require(["aig/central/agentes/test/opa/JornadaPrincipal"], function () {
		QUnit.start();
	});
});

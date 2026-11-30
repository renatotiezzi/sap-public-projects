/* global QUnit */
// Todas as jornadas do app IAs e agentes. O QUnit (carregado pela página) não começa sozinho: espera a UI5 iniciar
// e as jornadas serem lidas.
QUnit.config.autostart = false;
QUnit.config.reorder = false;

sap.ui.getCore().attachInit(function () {
	"use strict";
	sap.ui.require(["aig/guardrails/test/opa/JornadaPrincipal"], function () {
		QUnit.start();
	});
});

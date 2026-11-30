sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/matchers/BindingPath"
], function (Opa5, BindingPath) {
	"use strict";

	// A Central de Agentes. Os controles são achados pelo tipo e pela ligação ao modelo "v", nunca pelo texto da
	// tela, que vai para o i18n.
	var VIEW = "Main";

	Opa5.createPageObjects({
		onTheCentral: {
			viewName: VIEW,
			assertions: {
				iSeeTheAgents: function (aIds) {
					return this.waitFor({
						controlType: "sap.m.FlexBox",
						viewName: VIEW,
						matchers: function (o) {
							var b = o.getBinding("items");
							return !!b && b.getPath() === "/cartoes";
						},
						success: function (a) {
							var aCartoes = a[0].getItems();
							Opa5.assert.ok(aCartoes.every(function (c) { return c.isA("sap.f.Card"); }), "Cada agente é um cartão");
							Opa5.assert.deepEqual(aCartoes.map(function (c) { return c.getBindingContext("v").getProperty("AgenteId"); }), aIds,
								"A lista mostra os " + aIds.length + " agentes, primeiro quem está fora da política");
						},
						errorMessage: "A lista de agentes não apareceu"
					});
				},
				iSeeTheOutsideCount: function (sValor) {
					return this.waitFor({
						controlType: "sap.m.NumericContent",
						viewName: VIEW,
						matchers: new BindingPath({ modelName: "v", propertyPath: "/resumo/fora" }),
						success: function (a) {
							Opa5.assert.strictEqual(a[0].getValue(), sValor, "O cartão de fora da política mostra " + sValor);
						},
						errorMessage: "O número de fora da política não apareceu"
					});
				}
			}
		}
	});
});

sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/matchers/BindingPath"
], function (Opa5, BindingPath) {
	"use strict";

	// O Painel. Os números são achados pelo tipo (NumericContent) e pela ligação ao modelo "v", nunca pelo texto
	// da tela, que vai para o i18n.
	var VIEW = "Main";

	Opa5.createPageObjects({
		onThePainel: {
			viewName: VIEW,
			assertions: {
				iSeeTheNumber: function (sCartao, sValor) {
					return this.waitFor({
						controlType: "sap.m.NumericContent",
						viewName: VIEW,
						matchers: new BindingPath({ modelName: "v", propertyPath: "/cards/" + sCartao + "/valor" }),
						success: function (a) {
							Opa5.assert.strictEqual(a[0].getValue(), sValor, "O cartão " + sCartao + " mostra " + sValor);
						},
						errorMessage: "O cartão " + sCartao + " não apareceu"
					});
				},
				iSeeTheIas: function (nIas) {
					return this.waitFor({
						controlType: "sap.m.VBox",
						viewName: VIEW,
						matchers: function (o) {
							var b = o.getBinding("items");
							return !!b && b.getPath() === "/ias" && o.getItems().length === nIas;
						},
						success: function () {
							Opa5.assert.ok(true, "A lista das IAs do período mostra as " + nIas + " IAs ativas");
						},
						errorMessage: "A lista das IAs do período não apareceu"
					});
				}
			}
		}
	});
});

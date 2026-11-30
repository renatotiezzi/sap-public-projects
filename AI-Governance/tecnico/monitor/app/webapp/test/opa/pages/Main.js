sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/actions/Press",
	"sap/ui/test/matchers/PropertyStrictEquals"
], function (Opa5, Press, PropertyStrictEquals) {
	"use strict";

	// O Monitor. Os controles são achados pelo id, pelo tipo, pela chave da aba e pela ligação ao modelo "v",
	// nunca pelo texto da tela, que vai para o i18n.
	var VIEW = "Main";

	Opa5.createPageObjects({
		onTheMonitor: {
			viewName: VIEW,
			actions: {
				iOpenTheTab: function (sChave) {
					return this.waitFor({
						controlType: "sap.m.IconTabFilter",
						viewName: VIEW,
						matchers: new PropertyStrictEquals({ name: "key", value: sChave }),
						actions: new Press(),
						errorMessage: "Não achei a aba " + sChave
					});
				}
			},
			assertions: {
				iSeeTheCalls: function (aEsperadas) {
					this.waitFor({
						id: "abas",
						viewName: VIEW,
						success: function (oAbas) {
							Opa5.assert.strictEqual(oAbas.getSelectedKey(), "chamadas", "A aba das chamadas está aberta");
						},
						errorMessage: "A aba das chamadas não abriu"
					});
					return this.waitFor({
						controlType: "sap.m.FlexBox",
						viewName: VIEW,
						matchers: function (o) {
							var b = o.getBinding("items");
							return !!b && b.getPath() === "/chFiltradas";
						},
						success: function (a) {
							var aItens = a[0].getItems().map(function (o) {
								var c = o.getBindingContext("v");
								return c.getProperty("alvo") + ":" + c.getProperty("resultado");
							});
							Opa5.assert.deepEqual(aItens, aEsperadas, "A lista mostra as " + aEsperadas.length + " chamadas, da mais recente");
						},
						errorMessage: "A lista de chamadas não apareceu"
					});
				}
			}
		}
	});
});

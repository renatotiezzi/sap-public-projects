sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/actions/Press",
	"sap/ui/test/matchers/BindingPath"
], function (Opa5, Press, BindingPath) {
	"use strict";

	// A tela da Investigação. Os controles são achados pelo tipo e pelos dados (a ligação ao modelo "d" do
	// componente), nunca pelo texto da tela, que vai para o i18n.
	var VIEW = "Main";

	function ligadoA(sCaminho) {
		return function (o) {
			var b = o.getBinding("items");
			return !!b && b.getPath() === sCaminho;
		};
	}

	Opa5.createPageObjects({
		onTheInvestigacao: {
			viewName: VIEW,
			actions: {
				iChoose: function (sSujeito) {
					return this.waitFor({
						controlType: "sap.m.Link",
						viewName: VIEW,
						matchers: function (oLink) {
							var oCtx = oLink.getBindingContext("d");
							return !!oCtx && /^\/quem\/\d+$/.test(oCtx.getPath()) && oCtx.getProperty("sujeito") === sSujeito;
						},
						actions: new Press(),
						errorMessage: "Não achei " + sSujeito + " na lista de quem investigar"
					});
				}
			},
			assertions: {
				iSeeWhoToInvestigate: function (nQuem) {
					return this.waitFor({
						controlType: "sap.m.VBox",
						viewName: VIEW,
						matchers: ligadoA("/quem"),
						success: function (a) {
							Opa5.assert.strictEqual(a[0].getItems().length, nQuem, "A lista de quem investigar tem " + nQuem + " sujeitos");
						},
						errorMessage: "A lista de quem investigar não apareceu"
					});
				},
				iSeeTheCaseOf: function (sSujeito, nTemas) {
					this.waitFor({
						controlType: "sap.m.Title",
						viewName: VIEW,
						matchers: [new BindingPath({ modelName: "d", propertyPath: "/sel/sujeito" }), function (o) { return o.getText() === sSujeito; }],
						success: function () {
							Opa5.assert.ok(true, "O caso aberto é de " + sSujeito);
						},
						errorMessage: "O caso de " + sSujeito + " não abriu"
					});
					this.waitFor({
						controlType: "sap.m.Text",
						viewName: VIEW,
						matchers: new BindingPath({ modelName: "d", propertyPath: "/frase" }),
						success: function (a) {
							Opa5.assert.ok(a[0].getText().length > 0, "A frase do caso aparece");
						},
						errorMessage: "A frase do caso não apareceu"
					});
					return this.waitFor({
						controlType: "sap.m.FlexBox",
						viewName: VIEW,
						matchers: [ligadoA("/temas"), function (o) { return o.getItems().length === nTemas; }],
						success: function () {
							Opa5.assert.ok(true, "O caso mostra os " + nTemas + " temas de trabalho");
						},
						errorMessage: "Os temas do caso de " + sSujeito + " não apareceram"
					});
				}
			}
		}
	});
});

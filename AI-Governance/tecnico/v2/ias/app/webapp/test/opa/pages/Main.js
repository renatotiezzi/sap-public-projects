sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/actions/Press",
	"sap/ui/test/matchers/BindingPath"
], function (Opa5, Press, BindingPath) {
	"use strict";

	// A tela de IAs e agentes. Os controles são achados pelo id, pelo tipo e pelos dados (a ligação ao modelo "v"),
	// nunca pelo texto da tela, que vai para o i18n.
	var VIEW = "Main";

	function daIa(oControle, sAgente) {
		var oCtx = oControle.getBindingContext("v");
		return !!oCtx && /^\/ias\/\d+$/.test(oCtx.getPath()) && oCtx.getProperty("agenteId") === sAgente;
	}

	Opa5.createPageObjects({
		onTheIas: {
			viewName: VIEW,
			actions: {
				iOpenTheIa: function (sAgente) {
					// O nome da IA no cartão é o link que abre a ficha
					return this.waitFor({
						controlType: "sap.m.Link",
						viewName: VIEW,
						matchers: function (oLink) { return daIa(oLink, sAgente); },
						actions: new Press(),
						errorMessage: "Não achei o cartão da IA " + sAgente
					});
				}
			},
			assertions: {
				iSeeTheIas: function (aAgentes) {
					return this.waitFor({
						id: "gradeIas",
						viewName: VIEW,
						success: function (oGrade) {
							var aIds = oGrade.getItems().map(function (o) { return o.getBindingContext("v").getProperty("agenteId"); });
							Opa5.assert.deepEqual(aIds.slice().sort(), aAgentes.slice().sort(), "A lista mostra as " + aAgentes.length + " IAs");
							Opa5.assert.strictEqual(aIds[0], "CLAUDE-CODE-TESTE", "Primeiro a IA que passou de uma regra hoje");
						},
						errorMessage: "A lista de IAs não apareceu"
					});
				},
				iSeeTheAccessOf: function (sAgente, sPode) {
					// A ficha abre na segunda coluna do FlexibleColumnLayout (a página pIa)
					this.waitFor({
						id: "fcl",
						viewName: VIEW,
						matchers: function (oFcl) { return oFcl.getLayout() !== "OneColumn"; },
						success: function (oFcl) {
							Opa5.assert.ok(/--pIa$/.test(oFcl.getCurrentMidColumnPage().getId()), "A ficha da IA abriu na segunda coluna");
						},
						errorMessage: "A ficha da IA não abriu"
					});
					return this.waitFor({
						controlType: "sap.m.Text",
						viewName: VIEW,
						matchers: new BindingPath({ modelName: "v", propertyPath: "/ia/acessoPode" }),
						success: function (aTextos) {
							var oModelo = aTextos[0].getModel("v");
							Opa5.assert.strictEqual(oModelo.getProperty("/ia/agenteId"), sAgente, "A ficha é da IA " + sAgente);
							Opa5.assert.ok(aTextos[0].getText().indexOf(sPode) >= 0, "A ficha mostra o acesso: o que a IA pode");
						},
						errorMessage: "O acesso da IA não apareceu na ficha"
					});
				}
			}
		}
	});
});

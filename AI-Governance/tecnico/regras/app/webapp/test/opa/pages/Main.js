sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/actions/Press",
	"sap/ui/test/matchers/BindingPath",
	"sap/ui/test/matchers/PropertyStrictEquals"
], function (Opa5, Press, BindingPath, PropertyStrictEquals) {
	"use strict";

	// A tela de Regras. Os controles são achados pelo id, pelo tipo e pelos dados (o ID da regra, a ligação ao
	// modelo), nunca pelo texto da tela, que vai para o i18n.
	var VIEW = "Main";

	// O cartão de uma regra é montado no controller, sem id: ele é o VBox com a classe aigRegraCard que tem o
	// Text aigId com o ID da regra (o dado da fixture)
	function cartaoDe(oControle) {
		var o = oControle;
		while (o && !(o.hasStyleClass && o.hasStyleClass("aigRegraCard"))) {
			o = o.getParent();
		}
		return o;
	}
	function idDoCartao(oCartao) {
		var aId = oCartao ? oCartao.findAggregatedObjects(true, function (x) {
			return x.isA("sap.m.Text") && x.hasStyleClass("aigId");
		}) : [];
		return aId.length ? aId[0].getText() : "";
	}
	function caixaDeGrupos(oVBox) {
		return oVBox.getItems();
	}

	Opa5.createPageObjects({
		onTheRegras: {
			viewName: VIEW,
			actions: {
				iPressTheBreaksOfRule: function (sRegra) {
					return this.waitFor({
						controlType: "sap.m.Link",
						viewName: VIEW,
						matchers: function (oLink) {
							var oCartao = cartaoDe(oLink);
							return !!oCartao && idDoCartao(oCartao) === sRegra;
						},
						actions: new Press(),
						errorMessage: "Não achei o link das quebras no cartão da regra " + sRegra
					});
				},
				iCloseTheBreaksDialog: function () {
					return this.waitFor({
						id: "dlgQuebras",
						viewName: VIEW,
						actions: function (oDlg) { new Press().executeOn(oDlg.getEndButton()); },
						errorMessage: "Não consegui fechar o diálogo das quebras"
					});
				},
				iPressCreateRule: function () {
					// O botão de criar no título da página (o do grupo da empresa tem o mesmo ícone, mas mora no cartão)
					return this.waitFor({
						controlType: "sap.m.Button",
						viewName: VIEW,
						matchers: [
							new PropertyStrictEquals({ name: "icon", value: "sap-icon://add" }),
							function (oBotao) { return !!oBotao.getParent() && oBotao.getParent().isA("sap.f.DynamicPageTitle"); }
						],
						actions: new Press(),
						errorMessage: "Não achei o botão de criar uma regra no título"
					});
				}
			},
			assertions: {
				iSeeTheCatalog: function (oEsperado) {
					return this.waitFor({
						id: "grupos",
						viewName: VIEW,
						success: function (oVBox) {
							var aItens = caixaDeGrupos(oVBox);
							var aVigias = aItens.filter(function (o) { return o.isA("sap.m.HBox") && o.data("vigia"); });
							var aGrupos = aItens.filter(function (o) { return o.isA("sap.m.VBox"); });
							var aCartoes = oVBox.findAggregatedObjects(true, function (o) {
								return o.isA("sap.m.VBox") && o.hasStyleClass("aigRegraCard") && !o.hasStyleClass("aigNova");
							});
							Opa5.assert.deepEqual(aVigias.map(function (o) { return o.data("vigia"); }), oEsperado.vigias,
								"As partes do catálogo aparecem: " + oEsperado.vigias.join(", "));
							Opa5.assert.strictEqual(aGrupos.length, oEsperado.grupos, "Os grupos aparecem: " + oEsperado.grupos);
							Opa5.assert.deepEqual(aCartoes.map(idDoCartao), oEsperado.regras, "Um cartão por regra: " + oEsperado.regras.join(", "));
						},
						errorMessage: "O catálogo de regras não apareceu"
					});
				},
				iSeeTheNumberOfRulesOn: function (sValor) {
					return this.waitFor({
						controlType: "sap.m.NumericContent",
						viewName: VIEW,
						matchers: new BindingPath({ modelName: "v", propertyPath: "/c/ligadas" }),
						success: function (aNum) {
							Opa5.assert.strictEqual(aNum[0].getValue(), sValor, "O número de regras ligadas é " + sValor);
						},
						errorMessage: "O número de regras ligadas não apareceu"
					});
				},
				iSeeTheWhyOfRule: function (sRegra, sPorque) {
					return this.waitFor({
						controlType: "sap.m.Text",
						viewName: VIEW,
						matchers: function (oText) {
							var oPai = oText.getParent();
							return oText.getText() === sPorque && !!oPai && oPai.hasStyleClass("aigPorque") && idDoCartao(cartaoDe(oText)) === sRegra;
						},
						success: function () {
							Opa5.assert.ok(true, "O cartão da regra " + sRegra + " mostra o porquê dela");
						},
						errorMessage: "O porquê da regra " + sRegra + " não apareceu no cartão"
					});
				},
				iSeeTheBreaksOfRule: function (sRegra, nQuebras) {
					return this.waitFor({
						controlType: "sap.m.List",
						searchOpenDialogs: true,
						matchers: function (oLista) {
							var b = oLista.getBinding("items");
							return !!b && b.getPath() === "/q/quebras";
						},
						success: function (aListas) {
							var oDlg = aListas[0];
							while (oDlg && !oDlg.isA("sap.m.Dialog")) { oDlg = oDlg.getParent(); }
							Opa5.assert.ok(oDlg && oDlg.isOpen(), "O diálogo da regra abriu");
							Opa5.assert.ok(oDlg.getTitle().indexOf(sRegra) === 0, "O diálogo é da regra " + sRegra);
							Opa5.assert.strictEqual(aListas[0].getItems().length, nQuebras, "As " + nQuebras + " quebras da regra aparecem");
						},
						errorMessage: "As quebras da regra " + sRegra + " não apareceram"
					});
				},
				iSeeTheWizard: function (nFuncoes) {
					this.waitFor({
						id: "dlgAssistente",
						viewName: VIEW,
						success: function (oDlg) {
							Opa5.assert.ok(oDlg.isOpen(), "O assistente de criar uma regra abriu");
						},
						errorMessage: "O assistente não abriu"
					});
					this.waitFor({
						id: "wiz",
						viewName: VIEW,
						success: function (oWiz) {
							Opa5.assert.ok(/passo1$/.test(oWiz.getCurrentStep()), "O assistente começa no primeiro passo (a função)");
						},
						errorMessage: "O assistente não está no primeiro passo"
					});
					return this.waitFor({
						controlType: "sap.m.FlexBox",
						viewName: VIEW,
						searchOpenDialogs: true,
						matchers: function (oFlex) {
							var b = oFlex.getBinding("items");
							var oPasso = oFlex.getParent();
							return !!b && b.getPath() === "/funcoes" && !!oPasso && oPasso.isA("sap.m.WizardStep");
						},
						success: function (aFlex) {
							Opa5.assert.strictEqual(aFlex[0].getItems().length, nFuncoes, "O primeiro passo lista as " + nFuncoes + " funções de IA");
						},
						errorMessage: "As funções de IA não apareceram no assistente"
					});
				}
			}
		}
	});
});

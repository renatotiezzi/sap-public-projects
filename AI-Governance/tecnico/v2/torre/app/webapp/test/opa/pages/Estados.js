sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/test/actions/Press"
], function (Opa5, Press) {
	"use strict";

	// Os estados da tela que não são o "tudo certo": o erro (rota principal caída), o vazio (o dia 1) e a faixa
	// (rota secundária caída). O estado mora na propriedade /tela do modelo da tela: "ok", "erro" ou "vazio".
	var VIEW = "Main";
	var MODELO = "v";

	// O controle cujo visible depende de /tela (o conteúdo, a faixa e as ilustrações)
	function dependeDaTela(o) {
		var oInfo = o.getBindingInfo && o.getBindingInfo("visible");
		return !!oInfo && (oInfo.parts || []).some(function (p) { return p.path === "/tela" && p.model === MODELO; });
	}
	// Item 7: o texto esperado sai do i18n do app (a chave), e o teste roda em qualquer idioma (sap-language=EN)
	function texto(o, sChave) {
		return o.getModel("i18n").getResourceBundle().getText(sChave);
	}
	function botoes(oIlustracao) {
		return oIlustracao.getAdditionalContent().map(function (b) { return b.getText(); });
	}
	function ligadoA(o, sProp, sCaminho) {
		var oInfo = o.getBindingInfo(sProp);
		return !!oInfo && (oInfo.parts || []).some(function (p) { return p.path === sCaminho && p.model === MODELO; });
	}

	Opa5.createPageObjects({
		onTheTela: {
			viewName: VIEW,
			actions: {
				iPressTryAgain: function () {
					return this.waitFor({
						controlType: "sap.m.Button",
						viewName: VIEW,
						matchers: function (b) { return b.getText() === texto(b, "torreErroTentar"); },
						actions: new Press(),
						errorMessage: "O botão \"Tentar de novo\" não apareceu"
					});
				}
			},
			assertions: {
				// A ilustração do estado, com o botão que guia, e o conteúdo principal escondido. sTitulo e sBotao são as
				// chaves do i18n (torreErroTitulo, torreErroTentar...)
				iSeeTheState: function (sTela, sTitulo, sBotao) {
					this.waitFor({
						controlType: "sap.m.IllustratedMessage",
						viewName: VIEW,
						matchers: function (o) { return o.getTitle() === texto(o, sTitulo); },
						success: function (a) {
							Opa5.assert.ok(true, "A tela mostra \"" + texto(a[0], sTitulo) + "\"");
							Opa5.assert.ok(botoes(a[0]).indexOf(texto(a[0], sBotao)) >= 0, "Com o botão \"" + texto(a[0], sBotao) + "\"");
							Opa5.assert.strictEqual(a[0].getModel(MODELO).getProperty("/tela"), sTela, "O estado da tela é " + sTela);
						},
						errorMessage: "A tela não mostrou \"" + sTitulo + "\""
					});
					return this.waitFor({
						viewName: VIEW,
						visible: false,
						matchers: function (o) { return dependeDaTela(o) && !o.isA("sap.m.IllustratedMessage"); },
						success: function (a) {
							var aVisiveis = a.filter(function (o) { return o.getVisible(); });
							Opa5.assert.strictEqual(aVisiveis.length, 0, "O conteúdo principal e a faixa ficam escondidos (" + a.length + " controles)");
						},
						errorMessage: "Não achei o conteúdo principal da tela"
					});
				},
				iSeeOnlyTheContent: function () {
					return this.waitFor({
						viewName: VIEW,
						visible: false,
						matchers: function (o) { return o.isA("sap.m.IllustratedMessage") && dependeDaTela(o); },
						success: function (a) {
							Opa5.assert.strictEqual(a.filter(function (o) { return o.getVisible(); }).length, 0, "Nenhuma ilustração de erro ou de vazio aparece");
							Opa5.assert.strictEqual(a[0].getModel(MODELO).getProperty("/tela"), "ok", "O estado da tela é ok");
						},
						errorMessage: "Não achei as ilustrações da tela"
					});
				},
				// A faixa da rota secundária caída
				iSeeTheWarningStrip: function () {
					return this.waitFor({
						controlType: "sap.m.MessageStrip",
						viewName: VIEW,
						matchers: function (o) { return ligadoA(o, "text", "/parcial"); },
						success: function (a) {
							Opa5.assert.ok(!!a[0].getText(), "A faixa diz: " + a[0].getText());
						},
						errorMessage: "A faixa \"Não consegui ler…\" não apareceu"
					});
				},
				// Um número (ou texto) ligado ao caminho do modelo mostra o esperado. Na lista, sCaminho é relativo e
				// sLista (por exemplo "/quem") diz de que lista são as linhas
				iSeeTheValue: function (sTipo, sProp, sCaminho, sEsperado, sDiz, sLista) {
					return this.waitFor({
						controlType: sTipo,
						viewName: VIEW,
						matchers: function (o) {
							var oCtx = sLista && o.getBindingContext(MODELO);
							return ligadoA(o, sProp, sCaminho) && (!sLista || (!!oCtx && oCtx.getPath().indexOf(sLista + "/") === 0));
						},
						success: function (a) {
							var aV = a.map(function (o) { return String(o.getProperty(sProp)); });
							Opa5.assert.ok(aV.every(function (v) { return v === String(sEsperado); }), sDiz + ": " + aV.join(", "));
						},
						errorMessage: sDiz + ": o controle não apareceu"
					});
				}
			}
		}
	});
});

sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/central/agentes/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. O teste não simula o fetch nem o XHR nem o modelo OData V4: a troca acontece
	// por dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): _get(caminho, base), que devolve a lista de linhas
	// (ou a linha) do ZUI_AIG_CENTRAL ou do ZUI_AIG_INVEST, e _enviar(método, caminho, corpo), que devolve
	// { dados, mensagens }.

	var PASTA = "aig/central/agentes/test/opa/dados/";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	// "Agentes?$filter=..." vira "Agentes"; "Agentes(AgenteId='X',...)" vira "Agentes"
	function entidade(s) {
		return String(s || "").split("?")[0].split("(")[0];
	}

	var DADOS = {
		_get: function (sCaminho) {
			var a = fixture("central")[entidade(sCaminho)];
			return a ? Promise.resolve(a) : Promise.resolve([]);
		},
		_enviar: function () {
			return Promise.resolve({ dados: null, mensagens: [] });
		}
	};

	var aTrocas = [];
	function trocar() {
		desfazer();
		Object.keys(DADOS).forEach(function (sNome) {
			if (typeof Main.prototype[sNome] !== "function") {
				throw new Error("O controller não tem mais o método de dados " + sNome + ": o teste depende desse nome.");
			}
			// A forma sinon.stub(objeto, nome, função) é a que o sinon antigo da UI5 1.120 entende
			aTrocas.push(sinon.stub(Main.prototype, sNome, DADOS[sNome]));
		});
	}
	function desfazer() {
		aTrocas.forEach(function (o) { o.restore(); });
		aTrocas = [];
	}

	var Dados = Opa5.extend("aig.central.agentes.test.opa.Dados", {
		iStartTheApp: function () {
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.central.agentes", manifest: true, async: true }
			});
		},
		iTeardownTheApp: function () {
			this.iTeardownMyUIComponent();
			return this.waitFor({ success: desfazer });
		}
	});
	Dados.fixture = fixture;
	return Dados;
});

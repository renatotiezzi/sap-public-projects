sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/regras/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller (os que chamam o serviço)
	// são trocados por funções que devolvem a fixture de dados/. O teste não simula o fetch nem o XHR: a troca do
	// fetch pelo modelo OData V4 acontece por dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): _get(rota) e _post(rota, corpo).

	var PASTA = "aig/regras/test/opa/dados/";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}

	// O que cada método devolve, pela rota do serviço /sap/bc/zaig/regras
	var DADOS = {
		_get: function (sRota) {
			var s = rota(sRota);
			if (s === "catalogo" || s === "categorias" || s === "quebras") {
				return Promise.resolve(fixture(s));
			}
			if (s === "classificar") {
				return Promise.resolve({ ok: false, mensagem: "Fixture: sem classificação no teste" });
			}
			return Promise.reject(new Error("Rota sem fixture no teste: " + sRota));
		},
		_post: function (sRota) {
			if (rota(sRota) === "montar") {
				return Promise.resolve(fixture("montar"));
			}
			// As gravações (ligar, efeito, criar...) respondem ok, sem mudar nada
			return Promise.resolve({ ok: true, mensagem: "Fixture: gravado" });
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

	var Dados = Opa5.extend("aig.regras.test.opa.Dados", {
		iStartTheApp: function () {
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.regras", manifest: true, async: true }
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

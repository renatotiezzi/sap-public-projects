sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/guardrails/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. O teste não simula o fetch nem o XHR: a troca pelo modelo OData V4 acontece por
	// dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): _get(rota) e _post(rota, corpo), do serviço
	// /sap/bc/zaig/guardrails; _getCentral(caminho) e _enviar(método, caminho, corpo), do serviço da Central (RAP).

	var PASTA = "aig/guardrails/test/opa/dados/";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}

	var DADOS = {
		_get: function (sRota) {
			if (rota(sRota) === "resumo") {
				return Promise.resolve(fixture("resumo"));
			}
			return Promise.reject(new Error("Rota sem fixture no teste: " + sRota));
		},
		_post: function () {
			return Promise.resolve({ ok: true, mensagem: "Fixture: gravado" });
		},
		_getCentral: function () {
			return Promise.resolve([]);
		},
		_enviar: function () {
			return Promise.resolve(null);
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

	var Dados = Opa5.extend("aig.guardrails.test.opa.Dados", {
		iStartTheApp: function () {
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.guardrails", manifest: true, async: true }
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

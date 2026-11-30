sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/iasv2/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. O teste não simula o fetch nem o XHR: a troca pelo modelo OData V4 acontece por
	// dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): _get(rota) e _post(rota, corpo), do serviço
	// /sap/bc/zaig/guardrails; _getCentral(caminho) e _enviar(método, caminho, corpo), do serviço da Central (RAP).

	var PASTA = "aig/iasv2/test/opa/dados/";

	// O caso do teste, escolhido pela jornada ao iniciar o app (iStartTheApp("vazio")):
	// "ok" (os dados), "vazio" (o dia 1: nenhuma IA cadastrada), "erro" (a rota resumo caída), "parcial" (a rota v2/ias caída)
	var CASO = "ok";
	function caida(sRota) {
		return Promise.reject(new Error("Fixture: a rota " + sRota + " caiu (HTTP 503)"));
	}

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}

	var DADOS = {
		_get: function (sRota) {
			var s = rota(sRota);
			if (s === "resumo") {
				if (CASO === "erro") { return caida(s); }
				var d = fixture("resumo");
				if (CASO === "vazio") { d.agentes = []; d.fora = []; }
				return Promise.resolve(d);
			}
			if (s === "v2/ias") {
				return CASO === "parcial" ? caida(s) : Promise.resolve(fixture("ias"));
			}
			if (s === "v2/cust") {
				return Promise.resolve({ modo: "LIVRE" });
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

	var Dados = Opa5.extend("aig.iasv2.test.opa.Dados", {
		iStartTheApp: function (sCaso) {
			CASO = sCaso || "ok";
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.iasv2", manifest: true, async: true }
			});
		},
		// Muda o caso com o app aberto (por exemplo, a rota volta antes do "Tentar de novo")
		iChangeTheCaseTo: function (sCaso) {
			return this.waitFor({ success: function () { CASO = sCaso; } });
		},
		iTeardownTheApp: function () {
			this.iTeardownMyUIComponent();
			return this.waitFor({ success: desfazer });
		}
	});
	Dados.fixture = fixture;
	return Dados;
});

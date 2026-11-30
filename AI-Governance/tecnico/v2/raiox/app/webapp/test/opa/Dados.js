sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/raioxv2/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. O teste não simula o fetch nem o XHR: a troca pelo modelo OData V4 acontece por
	// dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): ler(caminho), do serviço ZUI_AIG_INVEST (a lista de
	// linhas de Trabalhos e Evidencias), e api(rota, post), do serviço /sap/bc/zaig/investigacao (quem, dias, atualizar).

	var PASTA = "aig/raioxv2/test/opa/dados/";

	// O caso do teste, escolhido pela jornada ao iniciar o app (iStartTheApp("vazio")):
	// "ok" (os dados), "vazio" (o dia 1: ninguém na semana), "erro" (a rota quem caída), "parcial" (a rota v2/nivel caída)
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
	// O sujeito pedido: "Sujeito eq 'X'" no filtro do OData, ou "sujeito=X" na rota do serviço
	function sujeito(s) {
		var t = decodeURIComponent(String(s || ""));
		var m = /Sujeito eq '([^']+)'/.exec(t) || /[?&]sujeito=([^&]+)/.exec(t);
		return m ? m[1] : "";
	}
	function casoDe(s) {
		var o = fixture("casos")[sujeito(s)];
		if (!o) {
			throw new Error("Sujeito sem fixture no teste: " + s);
		}
		return o;
	}

	var DADOS = {
		ler: function (sCaminho) {
			return new Promise(function (fOk) {
				var o = casoDe(sCaminho);
				fOk(rota(sCaminho) === "Trabalhos" ? o.trabalhos : (rota(sCaminho) === "Evidencias" ? o.evidencias : []));
			});
		},
		api: function (sRota) {
			var s = rota(sRota);
			if (s === "quem") {
				if (CASO === "erro") { return caida(s); }
				return Promise.resolve(CASO === "vazio" ? { ok: true, quem: [] } : fixture("quem"));
			}
			if (s === "v2/nivel" && CASO === "parcial") {
				return caida(s);
			}
			if (s === "dias") {
				return new Promise(function (fOk) { fOk(casoDe(sRota).dias); });
			}
			return Promise.resolve({ ok: true, mensagem: "Fixture" });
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

	var Dados = Opa5.extend("aig.raioxv2.test.opa.Dados", {
		iStartTheApp: function (sCaso) {
			CASO = sCaso || "ok";
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.raioxv2", manifest: true, async: true }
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

sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/monitor/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. O método de dados do controller é trocado por uma função que
	// devolve a fixture de dados/. O teste não simula o fetch nem o XHR: qualquer troca de acesso acontece por
	// dentro do método, que guarda o nome e a forma do que devolve.
	// O método trocado (a outra sessão precisa mantê-lo): _get(rota), do serviço /sap/bc/zaig/monitor
	// (resumo, chamadas, saude, frase, caso, dossie).

	var PASTA = "aig/monitor/test/opa/dados/";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}

	var DADOS = {
		_get: function (sRota) {
			var o = fixture("monitor")[rota(sRota)];
			return o ? Promise.resolve(o) : Promise.reject(new Error("Rota sem fixture no teste: " + sRota));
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

	var Dados = Opa5.extend("aig.monitor.test.opa.Dados", {
		iStartTheApp: function () {
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.monitor", manifest: true, async: true }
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

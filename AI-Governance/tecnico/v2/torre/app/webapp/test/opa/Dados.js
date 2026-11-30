sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/torrev2/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. Os métodos trocados (a outra sessão precisa mantê-los): _odLer(caminho), do modelo
	// OData V4 (Agentes), e _getMon(rota), do serviço /sap/bc/zaig/monitor (v2/kpi, v2/casos, v2/pedem).
	// A Torre não tem rota secundária: as quatro leituras são a principal, e qualquer uma caída é o erro.

	var PASTA = "aig/torrev2/test/opa/dados/";

	// O caso do teste, escolhido pela jornada ao iniciar o app (iStartTheApp("vazio")):
	// "ok" (os dados), "vazio" (o dia 1: nenhuma IA e nenhum número), "erro" (a rota v2/kpi caída)
	var CASO = "ok";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}
	// As linhas do KPI caem no período "hoje", que é o padrão da tela
	function hoje() {
		var d = new Date();
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	function kpi() {
		var j = fixture("kpi");
		j.linhas.forEach(function (x) { x.dia = hoje(); x.atualizado = new Date().toISOString(); });
		return j;
	}

	var DADOS = {
		_odLer: function (sCaminho) {
			if (rota(sCaminho) === "Agentes") {
				return Promise.resolve(CASO === "vazio" ? [] : fixture("agentes"));
			}
			return Promise.reject(new Error("Caminho sem fixture no teste: " + sCaminho));
		},
		_getMon: function (sRota) {
			var s = rota(sRota);
			if (s === "v2/kpi") {
				if (CASO === "erro") { return Promise.reject(new Error("Fixture: a rota v2/kpi caiu (HTTP 503)")); }
				return Promise.resolve(CASO === "vazio" ? { linhas: [] } : kpi());
			}
			if (s === "v2/casos") {
				return Promise.resolve({ casos: [] });
			}
			if (s === "v2/pedem") {
				return Promise.resolve({ pendencias: [], evidencias: [] });
			}
			return Promise.reject(new Error("Rota sem fixture no teste: " + sRota));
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

	var Dados = Opa5.extend("aig.torrev2.test.opa.Dados", {
		iStartTheApp: function (sCaso) {
			CASO = sCaso || "ok";
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.torrev2", manifest: true, async: true }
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

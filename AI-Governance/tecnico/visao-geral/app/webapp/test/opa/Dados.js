sap.ui.define([
	"sap/ui/test/Opa5",
	"sap/ui/thirdparty/sinon",
	"sap/base/util/LoaderExtensions",
	"aig/visao/controller/Main.controller"
], function (Opa5, sinon, LoaderExtensions, Main) {
	"use strict";

	// Os dados do teste: o app não fala com o SAP. Os métodos de dados do controller são trocados por funções que
	// devolvem a fixture de dados/. O teste não simula o fetch nem o XHR: a troca pelo modelo OData V4 acontece por
	// dentro destes métodos, que guardam o nome e a forma do que devolvem.
	// Os métodos trocados (a outra sessão precisa mantê-los): _getKpi(caminho), do serviço ZUI_AIG_VISAO (a lista
	// de linhas de Kpi e Agentes), e _getMon(rota), do serviço /sap/bc/zaig/monitor (resumo, chamadas, frase...).

	var PASTA = "aig/visao/test/opa/dados/";

	// Uma cópia nova a cada chamada: o controller muda os objetos que recebe
	function fixture(sNome) {
		return LoaderExtensions.loadResource(PASTA + sNome + ".json", { dataType: "json", async: false });
	}
	function rota(s) {
		return String(s || "").split("?")[0];
	}
	function iso(d) {
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	// O Painel abre em "hoje": a fixture diz HOJE e ONTEM, e o teste põe as datas do dia em que roda
	function datar(aLinhas) {
		var dHoje = new Date(), dOntem = new Date();
		dOntem.setDate(dOntem.getDate() - 1);
		var mDia = { HOJE: iso(dHoje), ONTEM: iso(dOntem) };
		return aLinhas.map(function (x) { x.Dia = mDia[x.Dia] || x.Dia; return x; });
	}

	var DADOS = {
		_getKpi: function (sCaminho) {
			var s = rota(sCaminho), o = fixture("kpi");
			if (s === "Kpi") {
				return Promise.resolve(datar(o.linhas));
			}
			if (s === "Agentes") {
				return Promise.resolve(o.agentes);
			}
			return Promise.reject(new Error("Caminho sem fixture no teste: " + sCaminho));
		},
		_getMon: function (sRota) {
			var o = fixture("monitor")[rota(sRota)];
			return o ? Promise.resolve(o) : Promise.resolve({});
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

	var Dados = Opa5.extend("aig.visao.test.opa.Dados", {
		iStartTheApp: function () {
			trocar();
			return this.iStartMyUIComponent({
				componentConfig: { name: "aig.visao", manifest: true, async: true }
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

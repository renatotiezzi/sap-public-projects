sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/model/json/JSONModel",
	"sap/ui/core/Fragment",
	"sap/m/MessageBox",
	"sap/m/MessageToast",
	"sap/m/Dialog",
	"sap/m/Button",
	"sap/m/Label",
	"sap/m/Input",
	"sap/m/Select",
	"sap/m/DatePicker",
	"sap/m/StepInput",
	"sap/m/Text",
	"sap/ui/core/Item",
	"sap/ui/layout/form/SimpleForm"
], function (Controller, JSONModel, Fragment, MessageBox, MessageToast, Dialog, Button, Label, Input, Select,
	DatePicker, StepInput, Text, Item, SimpleForm) {
	"use strict";

	// Central de Agentes 3.0 (AI Governance, 25/11/2026): um cartão por agente, a ficha 360 de cada um
	// e o assistente "Novo agente (guiado)". Tudo pelo serviço ZUI_AIG_CENTRAL (RAP): o draft, as
	// validações (um usuário técnico por agente, a política que existe) e as ações moram no SAP.
	// A investigação vem do serviço ZUI_AIG_INVEST. A chave de IA nunca passa por esta tela.

	var NS = "com.sap.gateway.srvd.zui_aig_central.v0001.";
	var SEMANA = ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"];

	function iso(d) {
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	function hoje() {
		var d = new Date();
		d.setHours(0, 0, 0, 0);
		return d;
	}
	function mais(d, n) {
		var r = new Date(d);
		r.setDate(r.getDate() + n);
		return r;
	}
	function deIso(s) {
		if (!s) { return null; }
		var p = String(s).slice(0, 10).split("-");
		return new Date(+p[0], +p[1] - 1, +p[2]);
	}
	function br(s) {
		if (!s) { return "sem data"; }
		var p = String(s).slice(0, 10).split("-");
		return p[2] + "/" + p[1] + "/" + p[0];
	}
	function quando(ts) {
		if (!ts) { return ""; }
		var d = new Date(ts);
		return String(d.getDate()).padStart(2, "0") + "/" + String(d.getMonth() + 1).padStart(2, "0") + " " +
			String(d.getHours()).padStart(2, "0") + ":" + String(d.getMinutes()).padStart(2, "0");
	}
	function chave(s) {
		return "'" + String(s).replace(/'/g, "''") + "'";
	}
	function milhar(n) {
		return (n || 0).toLocaleString("pt-BR");
	}

	return Controller.extend("aig.central.agentes.controller.Main", {

		onInit: function () {
			this.oModel = new JSONModel({
				carregando: true, filtro: "todos", busca: "", cartoes: [], resumo: {},
				perfis: [], produto: [], ias: [], modelosTodos: [], f: { temas: [], barradas: [], periodos: [], uso: [] }, w: {}
			});
			this.oModel.setSizeLimit(10000);
			this.getView().setModel(this.oModel, "v");
			this.sUrl = this.getOwnerComponent().getManifestEntry("/sap.app/dataSources/mainService/uri");
			this.sInvest = this.getOwnerComponent().getManifestEntry("/sap.app/dataSources/investService/uri");
			this._configurarGrafico();
			this.carregar();
		},

		// ---------- o acesso ao serviço ----------

		_endereco: function (sBase, sCaminho) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return sBase + sCaminho + (sCliente ? (sCaminho.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
		},

		// ---------- o acesso ao serviço RAP pelo modelo OData V4 (item 9 da auditoria v2, 25/11/2026) ----------
		// O modelo do manifest (sap.ui.model.odata.v4.ODataModel, sobre o serviço RAP) faz a leitura, o token CSRF,
		// a ETag e as ações de rascunho; estes métodos devolvem a mesma forma de antes (a lista de linhas, a linha,
		// { dados, mensagens }), e a tela não muda.

		// "Entidade?$filter=...&$orderby=...&$top=N" vira o caminho, os parâmetros da ligação e o teto
		_odCaminho: function (sCaminho) {
			var i = sCaminho.indexOf("?"), mPar = {}, iTop = Infinity;
			var sPath = "/" + (i < 0 ? sCaminho : sCaminho.slice(0, i));
			(i < 0 ? "" : sCaminho.slice(i + 1)).split("&").forEach(function (s) {
				if (!s) { return; }
				var j = s.indexOf("="), k = decodeURIComponent(j < 0 ? s : s.slice(0, j)), v = j < 0 ? "" : decodeURIComponent(s.slice(j + 1));
				if (k === "$top") { iTop = Number(v); } else if (k.charAt(0) === "$") { mPar[k] = v; }
			});
			return { path: sPath, par: mPar, top: iTop, lista: !/\)$/.test(sPath) };
		},
		_odModelo: function (sNome) {
			return this.getOwnerComponent().getModel(sNome || "odata");
		},
		// Lê uma coleção (a lista de linhas) ou uma entidade (a linha), como o JSON do serviço trazia
		_odLer: function (sCaminho, sModelo) {
			var c = this._odCaminho(sCaminho), oModelo = this._odModelo(sModelo);
			if (!c.lista) {
				var oUma = oModelo.bindContext(c.path, null, c.par);
				return oUma.requestObject().then(function (o) { oUma.destroy(); return o; });
			}
			var oLista = oModelo.bindList(c.path, null, null, null, c.par);
			return oLista.requestContexts(0, c.top).then(function (a) {
				var aLinhas = a.map(function (ctx) { return ctx.getObject(); });
				oLista.destroy();
				return aLinhas;
			});
		},
		// Os textos de erro que o SAP deu, sem repetição
		_odErro: function (e) {
			var oE = (e && e.error) || {};
			var aTxt = [oE.message || (e && e.message)].concat((oE.details || []).map(function (d) { return d.message; }));
			var aUnicos = aTxt.filter(function (s, i) { return s && aTxt.indexOf(s) === i && !/inconsist/i.test(s); });
			return new Error(aUnicos.join("\n") || "O SAP não respondeu.");
		},
		// As mensagens que o SAP mandou junto (as de sucesso e aviso de uma ação), as mais novas primeiro
		_odMensagens: function (iAntes) {
			var aTodas = sap.ui.getCore().getMessageManager().getMessageModel().getData() || [];
			return aTodas.slice(iAntes).map(function (m) {
				return { message: m.getMessage(), severity: m.getType(), code: m.getCode && m.getCode() };
			});
		},
		// Escreve no serviço e devolve { dados, mensagens }: POST numa ação (".../NS.acao") ou numa coleção (criar),
		// PATCH numa entidade (mudar os campos) e DELETE (apagar)
		_odEnviar: function (sMetodo, sCaminho, oCorpo) {
			var that = this, oModelo = this._odModelo(), sPath = "/" + sCaminho;
			var iAntes = (sap.ui.getCore().getMessageManager().getMessageModel().getData() || []).length;
			var fim = function (o) { return { dados: o || null, mensagens: that._odMensagens(iAntes) }; };
			var p;
			if (sMetodo === "POST" && /\/[\w.]+\.\w+$/.test(sPath)) {
				// A acao ligada a entidade ja lida: o modelo manda o If-Match com a ETag, que o RAP exige
				var i = sPath.lastIndexOf("/"), oEnt = oModelo.bindContext(sPath.slice(0, i), null,
					{ $$groupId: "$direct", $$updateGroupId: "$direct" });
				var oCtxEnt = oEnt.getBoundContext();
				p = oCtxEnt.requestObject().then(function () {
					var oAcao = oModelo.bindContext(sPath.slice(i + 1) + "(...)", oCtxEnt, { $$groupId: "$direct" });
					Object.keys(oCorpo || {}).forEach(function (k) { oAcao.setParameter(k, oCorpo[k]); });
					return oAcao.execute();
				}).then(function (oRet) { return fim(oRet && oRet.getObject ? oRet.getObject() : null); });
			} else if (sMetodo === "POST") {
				var oNova = oModelo.bindList(sPath, null, null, null, { $$updateGroupId: "$direct" }).create(oCorpo || {});
				p = oNova.created().then(function () { return fim(oNova.getObject()); });
			} else if (sMetodo === "PATCH") {
				var oCtx = oModelo.bindContext(sPath, null, { $$updateGroupId: "$direct" }).getBoundContext();
				p = oCtx.requestObject().then(function () {
					return Promise.all(Object.keys(oCorpo || {}).map(function (k) { return oCtx.setProperty(k, oCorpo[k]); }));
				}).then(function () { return fim(oCtx.getObject()); });
			} else if (sMetodo === "DELETE") {
				var oApagar = oModelo.bindContext(sPath, null, { $$groupId: "$direct", $$updateGroupId: "$direct" }).getBoundContext();
				p = oApagar.requestObject().then(function () { return oApagar.delete("$direct"); }).then(function () { return fim(null); });
			} else {
				p = Promise.reject(new Error("Método " + sMetodo + " sem caminho no modelo."));
			}
			return p.catch(function (e) { throw that._odErro(e); });
		},

		_get: function (sCaminho, sBase) {
			// Pelo modelo OData V4 dos serviços RAP ZUI_AIG_CENTRAL e ZUI_AIG_INVEST (a lista, ou a linha, como antes)
			return this._odLer(sCaminho, sBase && sBase === this.sInvest ? "invest" : "odata");
		},



		// Escreve no serviço e devolve { dados, mensagens } ou rejeita com o texto que o SAP deu
		// Escreve no serviço e devolve { dados, mensagens } ou rejeita com o texto que o SAP deu (o modelo cuida do token)
		_enviar: function (sMetodo, sCaminho, oCorpo) {
			return this._odEnviar(sMetodo, sCaminho, oCorpo);
		},

		// ---------- a lista ----------

		carregar: function () {
			var that = this;
			this.oModel.setProperty("/carregando", true);
			return Promise.all([
				this._get("Agentes?$filter=IsActiveEntity eq true&$select=AgenteId,Nome,Dono,Usuario,PerfilId,Estado,EstadoTexto,ValidoAte,PoliticaNome,Endereco&$top=2000"),
				this._get("AgentesDoProduto?$top=200"),
				this._get("Periodos?$top=5000"),
				this._get("Perfis?$filter=IsActiveEntity eq true&$select=PerfilId,Nome,Descricao,Regras&$top=500"),
				this._get("IaValores"),
				this._get("ModeloValores"),
				this._get("Conformidade?$filter=" + encodeURIComponent("Dia ge " + iso(mais(hoje(), -6)) + " and Violacoes gt 0") +
					"&$select=AgenteId,Dia,RegraMaisQuebrada,VezesRegra,UltimoAlvo,UltimoTexto,Violacoes&$top=5000")
			]).then(function (a) {
				that._porque = that._porqueDe(a[6]);
				that._externos = a[0];
				that._produtos = a[1];
				that._periodos = a[2];
				that.oModel.setProperty("/perfis", a[3]);
				that.oModel.setProperty("/produto", a[1]);
				that.oModel.setProperty("/ias", a[4]);
				that.oModel.setProperty("/modelosTodos", a[5]);
				that._sEndereco = (a[0].filter(function (x) { return x.Endereco; })[0] || {}).Endereco || "";
				that._montarCartoes();
			}).catch(function (e) {
				MessageBox.error("Não consegui ler a Central: " + e.message);
			}).finally(function () {
				that.oModel.setProperty("/carregando", false);
			});
		},

		_periodo: function (sAgente, iOrdem) {
			return (this._periodos || []).filter(function (p) { return p.AgenteId === sAgente && p.Ordem === iOrdem; })[0] ||
				{ Chamadas: 0, Violacoes: 0, DiasFora: 0, DiasComUso: 0 };
		},

		// O porquê de quem está fora: a regra mais quebrada nos 7 dias, o último alvo e quantas vezes
		_porqueDe: function (aDias) {
			var m = {};
			aDias.forEach(function (d) {
				var x = m[d.AgenteId] = m[d.AgenteId] || { regras: {}, ultimoDia: "", alvo: "", ultimoTexto: "" };
				x.regras[d.RegraMaisQuebrada] = (x.regras[d.RegraMaisQuebrada] || 0) + (d.VezesRegra || d.Violacoes || 0);
				if (d.Dia >= x.ultimoDia) { x.ultimoDia = d.Dia; x.alvo = d.UltimoAlvo || ""; x.ultimoTexto = d.UltimoTexto || ""; }
			});
			Object.keys(m).forEach(function (k) {
				var x = m[k];
				var sRegra = Object.keys(x.regras).sort(function (a, b) { return x.regras[b] - x.regras[a]; })[0] || "";
				var n = x.regras[sRegra] || 0;
				// O alvo da última violação pode ser de outra regra (F6, 25/11: "fora da lista: MARA", quando a MARA
				// foi barrada pelo limite por dia). Por isso a última vai à parte, com o texto da própria porta.
				x.texto = "Por quê: " + sRegra.charAt(0).toLowerCase() + sRegra.slice(1) + " (" + n + (n === 1 ? " vez)" : " vezes)") +
					(x.ultimoTexto ? "\nA última: " + x.ultimoTexto : (x.alvo ? "\nA última: " + String(x.alvo).split(/[ ,;]/)[0] : ""));
			});
			return m;
		},

		_conformidade: function (p7) {
			if (p7.Violacoes > 0) {
				return { texto: "Fora da política", cor: "Error", icone: "sap-icon://error" };
			}
			if (p7.Chamadas > 0) {
				return { texto: "Dentro da política", cor: "Success", icone: "sap-icon://sys-enter-2" };
			}
			return { texto: "Sem uso em 7 dias", cor: "None", icone: "sap-icon://lateness" };
		},

		_cartaoExterno: function (a) {
			var p7 = this._periodo(a.AgenteId, 1);
			var c = this._conformidade(p7);
			var dVal = deIso(a.ValidoAte);
			var bVencido = dVal && dVal < hoje();
			var bVence = dVal && !bVencido && dVal <= mais(hoje(), 30);
			var e = a.Estado === "S" ? { t: "Suspenso", c: "Error", i: "sap-icon://stop" }
				: (bVencido ? { t: "Vencido", c: "Warning", i: "sap-icon://past" } : { t: "Ativo", c: "Success", i: "sap-icon://sys-enter-2" });
			return {
				Id: "E:" + a.AgenteId, Tipo: "E", AgenteId: a.AgenteId, Nome: a.Nome || a.AgenteId,
				Subtitulo: "IA de fora · " + a.AgenteId, Icone: "sap-icon://person-placeholder",
				EstadoTexto: e.t, EstadoCor: e.c, EstadoIcone: e.i,
				ConformidadeTexto: c.texto, ConformidadeCor: c.cor, ConformidadeIcone: c.icone,
				Linha1: "Política: " + (a.PoliticaNome || a.PerfilId) + " · dono: " + (a.Dono || "sem dono"),
				Linha2: "Usuário SAP " + a.Usuario + " · válido até " + br(a.ValidoAte) + (bVence ? " (vence logo)" : ""),
				Chamadas7: milhar(p7.Chamadas), Violacoes7: p7.Violacoes,
				Porque: p7.Violacoes > 0 ? ((this._porque || {})[a.AgenteId] || {}).texto || "" : "",
				ativo: a.Estado === "A" && !bVencido, fora: p7.Violacoes > 0, vencendo: !!(bVence || bVencido),
				busca: [a.AgenteId, a.Nome, a.Dono, a.Usuario, a.PerfilId].join(" ").toLowerCase()
			};
		},

		_cartaoProduto: function (a) {
			var p7 = this._periodo(a.AgenteId, 1);
			var c = this._conformidade(p7);
			var e = a.Criticidade === 3 ? { c: "Success", i: "sap-icon://sys-enter-2" }
				: (a.Criticidade === 0 ? { c: "None", i: "sap-icon://along-stacked-chart" } : { c: "Warning", i: "sap-icon://pause" });
			return {
				Id: "P:" + a.AgenteId, Tipo: "P", AgenteId: a.AgenteId, Nome: a.Nome,
				Subtitulo: "Agente do produto · " + a.AdaptadorTexto, Icone: "sap-icon://robot",
				EstadoTexto: a.Estado, EstadoCor: e.c, EstadoIcone: e.i,
				ConformidadeTexto: c.texto, ConformidadeCor: c.cor, ConformidadeIcone: c.icone,
				Linha1: a.Descricao,
				Linha2: "Modelo " + a.Modelo + " · conta de IA: " + (a.CriticidadeConta === 3 ? "cadastrada" : "não cadastrada"),
				Chamadas7: milhar(p7.Chamadas), Violacoes7: p7.Violacoes,
				Porque: p7.Violacoes > 0 ? ((this._porque || {})[a.AgenteId] || {}).texto || "" : "",
				ativo: a.Criticidade === 3, fora: p7.Violacoes > 0, vencendo: false,
				busca: [a.AgenteId, a.Nome, a.Descricao, a.Modelo].join(" ").toLowerCase()
			};
		},

		_montarCartoes: function () {
			var that = this;
			// O agente do produto também tem cadastro na porta (o mesmo id): um cartão só, o do produto.
			// O uso e a conformidade são do mesmo id, logo já são os do cadastro na porta.
			var mProd = {};
			this._produtos.forEach(function (p) { mProd[p.AgenteId] = true; });
			this._todos = this._externos.filter(function (a) { return !mProd[a.AgenteId]; }).map(function (a) { return that._cartaoExterno(a); })
				.concat(this._produtos.map(function (a) { return that._cartaoProduto(a); }));
			// Primeiro quem está fora da política, depois os ativos, depois o resto
			this._todos.sort(function (x, y) {
				return (y.fora - x.fora) || (y.ativo - x.ativo) || (x.Tipo === y.Tipo ? 0 : (x.Tipo === "E" ? -1 : 1)) || x.Nome.localeCompare(y.Nome);
			});
			var nChamadas = this._todos.reduce(function (s, c) { return s + (that._periodo(c.AgenteId, 1).Chamadas || 0); }, 0);
			var nFora = this._todos.filter(function (c) { return c.fora; }).length;
			var nVence = this._todos.filter(function (c) { return c.vencendo; }).length;
			var nAtivos = this._todos.filter(function (c) { return c.ativo; }).length;
			this.oModel.setProperty("/resumo", {
				ativos: String(nAtivos), rodapeAtivos: "de " + this._todos.length + " cadastrados",
				fora: String(nFora), rodapeFora: nFora ? "clique para ver quais" : "todos dentro da política",
				chamadas: milhar(nChamadas), rodapeChamadas: "de todos os agentes",
				vencem: String(nVence), rodapeVencem: nVence ? "ou já vencidos" : "nenhum perto de vencer",
				produto: String(this._produtos.length), rodapeProduto: this._produtos.filter(function (p) { return p.Criticidade === 3; }).length + " ligado(s)"
			});
			this.aplicarFiltro();
		},

		aplicarFiltro: function () {
			var m = this.oModel.getData();
			var sBusca = (m.busca || "").toLowerCase().trim();
			var aCartoes = (this._todos || []).filter(function (c) {
				var bFiltro = m.filtro === "todos" || (m.filtro === "fora" && c.fora) || (m.filtro === "externos" && c.Tipo === "E") ||
					(m.filtro === "produto" && c.Tipo === "P") || (m.filtro === "vencendo" && c.vencendo) || (m.filtro === "ativos" && c.ativo);
				return bFiltro && (!sBusca || c.busca.indexOf(sBusca) >= 0);
			});
			this.oModel.setProperty("/cartoes", aCartoes);
		},

		onFiltroCard: function (oEvent) {
			var sFiltro = oEvent.getSource().data("filtro");
			this.oModel.setProperty("/filtro", sFiltro === "ativos" ? "todos" : sFiltro);
			if (sFiltro === "ativos") {
				this.oModel.setProperty("/filtro", "ativos");
			}
			this.aplicarFiltro();
		},

		// ---------- a ficha 360 ----------

		onAbrirCartao: function (oEvent) {
			var sId = oEvent.getSource().data("id");
			this.abrirFicha(sId);
		},

		abrirFicha: function (sId) {
			var that = this;
			var c = (this._todos || []).filter(function (x) { return x.Id === sId; })[0];
			if (!c) { return; }
			this._oCartao = c;
			this.oModel.setProperty("/f", Object.assign({}, c, { Externo: c.Tipo === "E", janela: "7", temas: [], barradas: [], periodos: [], uso: [] }));
			this.byId("nav").to(this.byId("ficha"));
			this.oModel.setProperty("/fichaCarregando", true);
			var sAg = chave(c.AgenteId);
			var sDe = iso(mais(hoje(), -29));
			var aLer = [
				c.Tipo === "E" ? this._get("Agentes(AgenteId=" + sAg + ",IsActiveEntity=true)") : this._get("AgentesDoProduto(" + sAg + ")"),
				this._get("Periodos?$filter=AgenteId eq " + sAg),
				this._get("Conformidade?$filter=" + encodeURIComponent("AgenteId eq " + sAg + " and Dia ge " + sDe) + "&$top=100"),
				this._get("Chamadas?$filter=" + encodeURIComponent("AgenteId eq " + sAg + " and ResultadoCodigo eq 'B'") + "&$orderby=Carimbo desc&$top=8"),
				this._get("Trabalhos?$filter=" + encodeURIComponent("Sujeito eq " + sAg) + "&$orderby=RiscoNum desc&$top=4", this.sInvest).catch(function () { return []; })
			];
			return Promise.all(aLer).then(function (a) {
				var d = a[0];
				var f = that.oModel.getProperty("/f");
				Object.assign(f, d);
				var p7 = a[1].filter(function (p) { return p.Ordem === 1; })[0] || { Chamadas: 0, Violacoes: 0 };
				var p30 = a[1].filter(function (p) { return p.Ordem === 2; })[0] || { Chamadas: 0, Violacoes: 0, DiasFora: 0 };
				f.periodos = a[1].length ? a[1] : [{ Periodo: "Últimos 7 e 30 dias", Situacao: "Sem uso", Chamadas: 0, Violacoes: 0, DiasFora: 0 }];
				f.Chamadas7 = milhar(p7.Chamadas);
				f.Violacoes7 = p7.Violacoes;
				f.DiasFora30 = p30.DiasFora || 0;
				f.rodape30 = milhar(p30.Chamadas) + " em 30 dias";
				f.rodapeBarr30 = p30.Violacoes + " em 30 dias";
				f.rodapeDias = (p30.DiasComUso || 0) + " dia(s) com uso";
				that._dias = a[2];
				f.barradas = a[3].map(function (x) {
					return { Quando: quando(x.Carimbo), Pediu: x.Ferramenta + (x.Alvo ? ": " + x.Alvo : ""), Texto: x.Texto };
				});
				f.temas = a[4];
				if (f.Externo) {
					var dVal = deIso(d.ValidoAte);
					var nDias = dVal ? Math.round((dVal - hoje()) / 864e5) : 0;
					f.DiasRestantes = String(Math.max(nDias, 0));
					f.ValidadeSub = "até " + br(d.ValidoAte);
					f.ValidadeRodape = nDias < 0 ? "vencido" : (nDias <= 30 ? "renovar logo" : "em dia");
					f.ValidadeCor = nDias < 0 ? "Error" : (nDias <= 30 ? "Critical" : "Good");
				} else {
					f.IaTexto = d.AdaptadorTexto;
					f.ContaCurta = d.CriticidadeConta === 3 ? "Sim" : "Não";
					f.ContaCor = d.CriticidadeConta === 3 ? "Good" : "Error";
					f.MaxTokensDiaTexto = milhar(d.MaxTokensDia);
					var oPorta = (that._externos || []).filter(function (x) { return x.AgenteId === d.AgenteId; })[0];
					f.Porta = oPorta ? {
						Nome: oPorta.Nome, Usuario: oPorta.Usuario, Politica: (oPorta.PoliticaNome || oPorta.PerfilId) + " (" + oPorta.PerfilId + ")",
						Estado: oPorta.EstadoTexto || (oPorta.Estado === "A" ? "Ativo" : "Suspenso"), EstadoCor: oPorta.Estado === "A" ? "Success" : "Error",
						Validade: br(oPorta.ValidoAte), Dono: oPorta.Dono
					} : null;
					var oPol = oPorta && that.oModel.getProperty("/perfis").filter(function (x) { return x.PerfilId === oPorta.PerfilId; })[0];
					f.PoliticaNome = oPol ? oPol.Nome : "a do agente do produto";
					f.PoliticaFrases = oPol ? (oPol.Regras || oPol.Descricao) : "Este agente ainda não tem cadastro na porta: a política dele entra quando ele for cadastrado.";
				}
				that.oModel.setProperty("/f", f);
				that._montarUso();
			}).catch(function (e) {
				MessageBox.error("Não consegui abrir a ficha: " + e.message);
			}).finally(function () {
				that.oModel.setProperty("/fichaCarregando", false);
			});
		},

		_montarUso: function () {
			var n = this.oModel.getProperty("/f/janela") === "30" ? 30 : 7;
			var mDia = {};
			(this._dias || []).forEach(function (x) { mDia[x.Dia] = x; });
			var aUso = [];
			for (var i = n - 1; i >= 0; i--) {
				var d = mais(hoje(), -i);
				var x = mDia[iso(d)] || { Permitidas: 0, Violacoes: 0, Chamadas: 0 };
				aUso.push({
					Rotulo: String(d.getDate()).padStart(2, "0") + "/" + String(d.getMonth() + 1).padStart(2, "0") + (n === 7 ? " " + SEMANA[d.getDay()] : ""),
					Permitidas: x.Permitidas || 0, Barradas: x.Violacoes || 0
				});
			}
			this.oModel.setProperty("/f/uso", aUso);
			// O gráfico nasce com a página escondida (largura zero): redesenha depois que ela aparece
			var oVf = this.byId("vfUso");
			setTimeout(function () { if (oVf) { oVf.invalidate(); } }, 300);
		},

		onJanela: function () {
			this._montarUso();
		},

		_configurarGrafico: function () {
			var oVf = this.byId("vfUso");
			if (!oVf) { return; }
			oVf.setVizProperties({
				title: { visible: false },
				legendGroup: { layout: { position: "bottom" } },
				valueAxis: { title: { visible: false } },
				categoryAxis: { title: { visible: false } },
				plotArea: { dataLabel: { visible: false }, colorPalette: ["#1B90FF", "#D20A0A"] }
			});
		},

		onVoltar: function () {
			this.byId("nav").back();
		},

		_navegar: function (sHash) {
			if (sap.ushell && sap.ushell.Container) {
				sap.ushell.Container.getServiceAsync("CrossApplicationNavigation").then(function (s) {
					s.toExternal({ target: { shellHash: sHash } });
				});
			} else {
				window.location.hash = "#" + sHash;
			}
		},

		onAbrirInvestigacao: function () {
			this._navegar("AigInvestigacao-display?sujeito=" + encodeURIComponent(this.oModel.getProperty("/f/AgenteId")));
		},

		onAbrirMonitor: function () {
			this._navegar("AigMonitor-analyze");
		},

		onAbrirGuardrails: function () {
			this._navegar("AigGuardrails-manage");
		},

		_copiar: function (sTexto) {
			if (navigator.clipboard) {
				navigator.clipboard.writeText(sTexto).then(function () {
					MessageToast.show("Arquivo MCP copiado.");
				}, function () {
					MessageToast.show("Não consegui copiar: selecione o texto e copie.");
				});
			}
		},

		onCopiarMcp: function () {
			this._copiar(this.oModel.getProperty("/f/McpJson"));
		},

		// ---------- as ações do agente ----------

		_depois: function (sTexto) {
			var that = this;
			var sId = this._oCartao.Id;
			MessageToast.show(sTexto);
			return this.carregar().then(function () { return that.abrirFicha(sId); });
		},

		onSuspender: function () {
			var that = this;
			var sAg = this.oModel.getProperty("/f/AgenteId");
			MessageBox.confirm("Suspender " + sAg + "? A porta passa a barrar tudo o que ele pedir, até alguém reativar.", {
				title: "Suspender o agente",
				onClose: function (sAcao) {
					if (sAcao !== MessageBox.Action.OK) { return; }
					that._enviar("POST", "Agentes(AgenteId=" + chave(sAg) + ",IsActiveEntity=true)/" + NS + "suspender", {})
						.then(function () { return that._depois(sAg + " suspenso."); })
						.catch(function (e) { MessageBox.error(e.message); });
				}
			});
		},

		onReativar: function () {
			var that = this;
			var sAg = this.oModel.getProperty("/f/AgenteId");
			this._enviar("POST", "Agentes(AgenteId=" + chave(sAg) + ",IsActiveEntity=true)/" + NS + "reativar", {})
				.then(function () { return that._depois(sAg + " reativado."); })
				.catch(function (e) { MessageBox.error(e.message); });
		},

		// Editar = o draft do RAP: Edit, a mudança no rascunho e o Activate (que roda as validações)
		onEditar: function () {
			var that = this;
			var f = this.oModel.getProperty("/f");
			var oNome = new Input({ value: f.Nome });
			var oDono = new Input({ value: f.Dono });
			var oPol = new Select({ width: "100%", selectedKey: f.PerfilId,
				items: this.oModel.getProperty("/perfis").map(function (p) { return new Item({ key: p.PerfilId, text: p.Nome + " (" + p.PerfilId + ")" }); }) });
			var oVal = new DatePicker({ dateValue: deIso(f.ValidoAte), displayFormat: "dd/MM/yyyy" });
			var oDlg = new Dialog({
				title: "Editar " + f.AgenteId, contentWidth: "28rem",
				content: [new SimpleForm({ editable: true, layout: "ResponsiveGridLayout", content: [
					new Label({ text: "Nome", required: true }), oNome,
					new Label({ text: "Dono" }), oDono,
					new Label({ text: "Política", required: true }), oPol,
					new Label({ text: "Válido até" }), oVal
				] })],
				beginButton: new Button({ text: "Gravar", type: "Emphasized", press: function () {
					var sChaveR = "Agentes(AgenteId=" + chave(f.AgenteId) + ",IsActiveEntity=false)";
					oDlg.setBusy(true);
					that._enviar("POST", "Agentes(AgenteId=" + chave(f.AgenteId) + ",IsActiveEntity=true)/" + NS + "Edit", { PreserveChanges: true })
						.then(function () {
							return that._enviar("PATCH", sChaveR, { Nome: oNome.getValue(), Dono: oDono.getValue(), PerfilId: oPol.getSelectedKey(),
								ValidoAte: oVal.getDateValue() ? iso(oVal.getDateValue()) : null });
						})
						.then(function () { return that._enviar("POST", sChaveR + "/" + NS + "Activate", {}); })
						.then(function () { oDlg.close(); return that._depois(f.AgenteId + " gravado."); })
						.catch(function (e) {
							that._enviar("DELETE", sChaveR).catch(function () { return null; });
							MessageBox.error(e.message);
						})
						.finally(function () { oDlg.setBusy(false); });
				} }),
				endButton: new Button({ text: "Cancelar", press: function () { oDlg.close(); } }),
				afterClose: function () { oDlg.destroy(); }
			});
			this.getView().addDependent(oDlg);
			oDlg.open();
		},

		onTrocarIa: function () {
			var that = this;
			var f = this.oModel.getProperty("/f");
			var oIa = new Select({ width: "100%", selectedKey: f.Adaptador,
				items: this.oModel.getProperty("/ias").map(function (p) { return new Item({ key: p.Adaptador, text: p.Texto }); }) });
			var oMod = new Input({ value: f.Modelo, showSuggestion: true,
				suggestionItems: this.oModel.getProperty("/modelosTodos").map(function (p) { return new Item({ key: p.Modelo, text: p.Modelo }); }) });
			var oPas = new StepInput({ value: f.MaxPassos, min: 1, max: 50 });
			var oTok = new StepInput({ value: f.MaxTokensDia, min: 1000, step: 100000 });
			var oDlg = new Dialog({
				title: "Trocar a IA de " + f.Nome, contentWidth: "30rem",
				content: [new SimpleForm({ editable: true, layout: "ResponsiveGridLayout", content: [
					new Label({ text: "IA", required: true }), oIa,
					new Label({ text: "Modelo", required: true }), oMod,
					new Label({ text: "Máximo de passos" }), oPas,
					new Label({ text: "Teto de tokens por dia" }), oTok,
					new Text({ text: "A chave da conta fica no programa ZAIG_AG_CONTA; aqui só se escolhe qual IA e qual modelo." })
				] })],
				beginButton: new Button({ text: "Gravar", type: "Emphasized", press: function () {
					oDlg.setBusy(true);
					that._enviar("POST", "AgentesDoProduto(" + chave(f.AgenteId) + ")/" + NS + "trocarIa",
						{ Adaptador: oIa.getSelectedKey(), Modelo: oMod.getValue(), MaxPassos: oPas.getValue(), MaxTokensDia: oTok.getValue() })
						.then(function () { oDlg.close(); return that._depois("A IA de " + f.Nome + " foi gravada."); })
						.catch(function (e) { MessageBox.error(e.message); })
						.finally(function () { oDlg.setBusy(false); });
				} }),
				endButton: new Button({ text: "Cancelar", press: function () { oDlg.close(); } }),
				afterClose: function () { oDlg.destroy(); }
			});
			this.getView().addDependent(oDlg);
			oDlg.open();
		},

		// Testar conexão: a ação do RAP faz uma chamada mínima à IA; o resultado volta em mensagem
		_testar: function (sAgente) {
			return this._enviar("POST", "AgentesDoProduto(" + chave(sAgente) + ")/" + NS + "testarConexao", {})
				.then(function (r) {
					var m = (r.mensagens || [])[0];
					if (!m) { return { ok: true, texto: "Conexão ok." }; }
					return { ok: m.numericSeverity <= 1, aviso: m.numericSeverity === 2 || m.numericSeverity === 3, texto: m.message };
				}, function (e) {
					return { ok: false, texto: e.message };
				});
		},

		onTestar: function () {
			var f = this.oModel.getProperty("/f");
			this.oModel.setProperty("/fichaCarregando", true);
			var that = this;
			this._testar(f.AgenteId).then(function (r) {
				if (r.ok) { MessageBox.success(r.texto); } else if (r.aviso) { MessageBox.warning(r.texto); } else { MessageBox.error(r.texto); }
			}).finally(function () { that.oModel.setProperty("/fichaCarregando", false); });
		},

		// ---------- o assistente "Novo agente (guiado)" ----------

		onNovo: function () {
			var that = this;
			var dAno = new Date(hoje().getFullYear(), 11, 31);
			this.oModel.setProperty("/w", {
				tipoIdx: 0, Nome: "", AgenteId: "", Dono: "", Usuario: "", PerfilId: "CONSULTA", ValidoAte: mais(hoje(), 90),
				ProdutoId: "", produtoDescricao: "", Adaptador: "ANTHROPIC", Modelo: "", modelos: [], testeTexto: "", testeCor: "None",
				Endereco: this._sEndereco, McpJson: "", resumo: [], podeGravar: false, ocupado: false,
				recomendacao: "Comece pela CONSULTA: só lê, só as tabelas da lista, com o CPF e o CNPJ escondidos. Dá para abrir mais depois, no Guardrails MCP, quando o uso mostrar a necessidade.",
				fimDoAno: dAno
			});
			this.onWizPolitica();
			this.onWizIa();
			var p = this._oNovo ? Promise.resolve(this._oNovo) : Fragment.load({ id: this.getView().getId(), name: "aig.central.agentes.view.NovoAgente", controller: this })
				.then(function (o) { that._oNovo = o; that.getView().addDependent(o); return o; });
			p.then(function (o) {
				var oWiz = that.byId("wiz");
				oWiz.discardProgress(that.byId("pTipo"));
				that._conferir();
				o.open();
			});
		},

		onNovoFechado: function () {
			var oWiz = this.byId("wiz");
			if (oWiz) { oWiz.discardProgress(this.byId("pTipo")); }
		},

		onWizCancelar: function () {
			this.byId("dlgNovo").close();
		},

		onWizTipo: function () {
			this.byId("wiz").discardProgress(this.byId("pTipo"));
			this._conferir();
		},

		onWizConferir: function () {
			this._conferir();
		},

		onWizUsuario: function () {
			this._conferir();
		},

		onWizPolitica: function () {
			var w = this.oModel.getProperty("/w");
			var p = this.oModel.getProperty("/perfis").filter(function (x) { return x.PerfilId === w.PerfilId; })[0];
			this.oModel.setProperty("/w/politicaFrases", p ? (p.Regras || p.Descricao || "") : "");
			this._conferir();
		},

		onWizIa: function () {
			var sIa = this.oModel.getProperty("/w/Adaptador");
			var aMod = this.oModel.getProperty("/modelosTodos").filter(function (m) { return m.Adaptador === sIa; });
			this.oModel.setProperty("/w/modelos", aMod);
			if (aMod.length && !aMod.some(function (m) { return m.Modelo === this.oModel.getProperty("/w/Modelo"); }, this)) {
				this.oModel.setProperty("/w/Modelo", aMod.filter(function (m) { return /sonnet/.test(m.Modelo); })[0] ? "claude-sonnet-5-5" : aMod[0].Modelo);
			}
			this._conferir();
		},

		onWizValidade: function (oEvent) {
			var s = oEvent.getSource().data("dias");
			this.oModel.setProperty("/w/ValidoAte", s === "ano" ? this.oModel.getProperty("/w/fimDoAno") : mais(hoje(), +s));
			this._conferir();
		},

		onWizCopiar: function () {
			this._copiar(this.oModel.getProperty("/w/McpJson"));
		},

		onWizTestar: function () {
			var that = this;
			var w = this.oModel.getProperty("/w");
			if (!w.ProdutoId) { return; }
			this.oModel.setProperty("/w/ocupado", true);
			// O teste usa a IA e o modelo escolhidos: grava a escolha e testa
			this._enviar("POST", "AgentesDoProduto(" + chave(w.ProdutoId) + ")/" + NS + "trocarIa", { Adaptador: w.Adaptador, Modelo: w.Modelo })
				.then(function () { return that._testar(w.ProdutoId); })
				.then(function (r) {
					that.oModel.setProperty("/w/testeTexto", r.texto);
					that.oModel.setProperty("/w/testeCor", r.ok ? "Success" : (r.aviso ? "Warning" : "Error"));
				})
				.catch(function (e) {
					that.oModel.setProperty("/w/testeTexto", e.message);
					that.oModel.setProperty("/w/testeCor", "Error");
				})
				.finally(function () { that.oModel.setProperty("/w/ocupado", false); });
		},

		_mcpJson: function (sUsuario) {
			return "{\n  \"mcpServers\": {\n    \"sap-central-de-agentes\": {\n      \"type\": \"http\",\n      \"url\": \"" + this._sEndereco +
				"\",\n      \"headers\": { \"Authorization\": \"Basic <base64 de " + (sUsuario || "USUARIO") + ":senha>\" }\n    }\n  }\n}";
		},

		// Confere cada passo e monta a revisão (o SAP confere de novo ao gravar)
		_conferir: function () {
			var m = this.oModel;
			var w = m.getProperty("/w");
			var bExt = w.tipoIdx === 0;
			var that = this;
			if (bExt && w.Nome && !w._idManual) {
				var sSug = w.Nome.toUpperCase().normalize("NFD").replace(/[̀-ͯ]/g, "").replace(/[^A-Z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 20);
				if (!w.AgenteId || w.AgenteId === w._idSugerido) {
					m.setProperty("/w/AgenteId", sSug);
					m.setProperty("/w/_idSugerido", sSug);
				}
			}
			w = m.getProperty("/w");
			var sUsu = (w.Usuario || "").toUpperCase();
			if (w.Usuario !== sUsu) { m.setProperty("/w/Usuario", sUsu); }
			var oDono = (this._externos || []).filter(function (a) { return a.Usuario === sUsu; })[0];
			m.setProperty("/w/usuarioAviso", !sUsu ? "" : (oDono ? "O usuário " + sUsu + " já é do agente " + oDono.AgenteId + ". Um usuário técnico é de um agente só: é por ele que a porta reconhece quem é quem."
				: "O SAP confere, ao gravar, se o usuário " + sUsu + " existe."));
			m.setProperty("/w/usuarioAvisoTipo", oDono ? "Error" : "Information");
			var oProd = (this._produtos || []).filter(function (p) { return p.AgenteId === w.ProdutoId; })[0];
			m.setProperty("/w/produtoDescricao", oProd ? oProd.Descricao + " Hoje: " + oProd.AdaptadorTexto + ", " + oProd.Modelo + "." : "");
			var bIdLivre = !(this._externos || []).some(function (a) { return a.AgenteId === w.AgenteId; });
			m.setProperty("/w/okDono", bExt ? !!(w.Nome && w.AgenteId && w.Dono && bIdLivre) : !!w.ProdutoId);
			m.setProperty("/w/okUsuario", bExt ? !!(sUsu && !oDono) : true);
			m.setProperty("/w/okPolitica", bExt ? !!w.PerfilId : true);
			m.setProperty("/w/okValidade", bExt ? !!(w.ValidoAte && w.ValidoAte >= hoje()) : true);
			m.setProperty("/w/okConexao", bExt ? true : !!(w.Adaptador && w.Modelo));
			m.setProperty("/w/McpJson", this._mcpJson(sUsu));
			var oPol = m.getProperty("/perfis").filter(function (x) { return x.PerfilId === w.PerfilId; })[0];
			var oIa = m.getProperty("/ias").filter(function (x) { return x.Adaptador === w.Adaptador; })[0];
			m.setProperty("/w/resumo", bExt ? [
				{ rotulo: "Tipo", valor: "IA de fora, pela porta MCP" },
				{ rotulo: "Agente", valor: w.Nome + " (" + w.AgenteId + ")" },
				{ rotulo: "Dono", valor: w.Dono },
				{ rotulo: "Usuário SAP técnico", valor: sUsu },
				{ rotulo: "Política", valor: oPol ? oPol.Nome + " (" + oPol.PerfilId + ")" : w.PerfilId },
				{ rotulo: "Válido até", valor: w.ValidoAte ? iso(w.ValidoAte).split("-").reverse().join("/") : "" },
				{ rotulo: "Conexão", valor: "o arquivo MCP aponta para " + this._sEndereco }
			] : [
				{ rotulo: "Tipo", valor: "Agente do produto" },
				{ rotulo: "Agente", valor: oProd ? oProd.Nome + " (" + oProd.AgenteId + ")" : "" },
				{ rotulo: "IA", valor: oIa ? oIa.Texto : w.Adaptador },
				{ rotulo: "Modelo", valor: w.Modelo },
				{ rotulo: "Teste de conexão", valor: w.testeTexto || "não testado" }
			]);
			var bTudo = ["okDono", "okUsuario", "okPolitica", "okValidade", "okConexao"].every(function (k) { return m.getProperty("/w/" + k); });
			m.setProperty("/w/podeGravar", bTudo);
			// O passo só valida para a frente; um passo que voltou a ficar incompleto apaga os seguintes
			var oWiz = that.byId("wiz");
			if (oWiz) {
				["pDono", "pUsuario", "pPolitica", "pValidade", "pConexao"].forEach(function (s, i) {
					var k = ["okDono", "okUsuario", "okPolitica", "okValidade", "okConexao"][i];
					var oPasso = that.byId(s);
					if (oPasso) { oPasso.setValidated(!!m.getProperty("/w/" + k)); }
				});
			}
		},

		onWizRevisar: function () {
			this._conferir();
		},

		onWizGravar: function () {
			var that = this;
			var w = this.oModel.getProperty("/w");
			this.oModel.setProperty("/w/ocupado", true);
			var p;
			if (w.tipoIdx === 0) {
				var sChaveR = "Agentes(AgenteId=" + chave(w.AgenteId) + ",IsActiveEntity=false)";
				p = this._enviar("POST", "Agentes", {
					AgenteId: w.AgenteId, Nome: w.Nome, Dono: w.Dono, Usuario: (w.Usuario || "").toUpperCase(),
					PerfilId: w.PerfilId, ValidoAte: iso(w.ValidoAte)
				}).then(function () {
					return that._enviar("POST", sChaveR + "/" + NS + "Activate", {});
				}).catch(function (e) {
					// O SAP recusou (a validação): o rascunho é descartado e a mensagem volta para o passo
					return that._enviar("DELETE", sChaveR).catch(function () { return null; }).then(function () { throw e; });
				}).then(function () { return "E:" + w.AgenteId; });
			} else {
				p = this._enviar("POST", "AgentesDoProduto(" + chave(w.ProdutoId) + ")/" + NS + "trocarIa", { Adaptador: w.Adaptador, Modelo: w.Modelo })
					.then(function () { return "P:" + w.ProdutoId; });
			}
			p.then(function (sId) {
				that.byId("dlgNovo").close();
				MessageToast.show(w.tipoIdx === 0 ? "Agente " + w.AgenteId + " criado." : "A IA do agente foi gravada.");
				return that.carregar().then(function () { return that.abrirFicha(sId); });
			}).catch(function (e) {
				MessageBox.error("O SAP não gravou: " + e.message);
			}).finally(function () {
				that.oModel.setProperty("/w/ocupado", false);
			});
		}
	});
});

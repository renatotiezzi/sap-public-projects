sap.ui.define([
	"sap/ui/core/mvc/Controller", "sap/m/MessageToast", "sap/m/MessageBox", "sap/m/Dialog", "sap/m/Button",
	"sap/m/List", "sap/m/StandardListItem", "sap/ui/model/json/JSONModel", "sap/ui/model/Sorter"
], function (Controller, MessageToast, MessageBox, Dialog, Button, List, StandardListItem, JSONModel, Sorter) {
	"use strict";

	// A Investigação (AI Governance, A013): uma IA ou uma pessoa por vez. Tudo em linguagem de negócio, por regra fixa.
	// Os dados: a foto da ZCL_AIG_INV_TEMA (serviço OData ZUI_AIG_INVEST) e o serviço /sap/bc/zaig/investigacao
	// (quem, os dias e o botão "Atualizar a investigação"). Abre direto num sujeito por ?agente=X ou ?usuario=X.
	var API = "/sap/bc/zaig/investigacao/";
	var RISCO = { 4: ["Crítico", "Error", "vermelho"], 3: ["Alto", "Error", "vermelho"], 2: ["Médio", "Warning", "laranja"],
		1: ["Baixo", "Success", "verde"], 0: ["Baixo", "Success", "verde"] };
	var MOTIVO = {
		ALVO_FORA_DA_LISTA: "tabela fora da lista da regra", FERRAMENTA_FORA_DO_PERFIL: "ferramenta que a regra não libera",
		AGENTE_SUSPENSO: "a IA estava suspensa", AGENTE_VENCIDO: "o cadastro da IA tinha vencido",
		ORCAMENTO_ESTOURADO: "passou do limite por hora", LIMITE_DIA_ESTOURADO: "passou do limite do dia",
		CAMPO_MASCARADO: "filtro em campo protegido", FORA_DO_HORARIO: "fora do horário que a regra libera",
		NAO_E_AGENTE: "usuário sem cadastro de IA", PERFIL_BLOQUEADO: "a regra da IA estava bloqueada",
		SEM_LICENCA: "o produto estava sem licença (falha do laboratório, não da IA)",
		SISTEMA_NAO_PERMITIDO: "sistema que a regra não libera"
	};
	var FERRAMENTA = { sap_ler_tabela: "ler tabela", sap_ler_fonte: "ler código", sap_descrever_tabela: "ver a estrutura de tabela",
		sap_buscar_objeto: "buscar objeto" };
	var TIPO_OBJ = { CLAS: ["classe", "classes"], DDLS: ["view CDS", "views CDS"], TABL: ["tabela", "tabelas"],
		PROG: ["programa", "programas"], BDEF: ["comportamento RAP", "comportamentos RAP"], SICF: ["serviço web", "serviços web"],
		DCLS: ["regra de acesso", "regras de acesso"], SRVD: ["serviço OData", "serviços OData"], SRVB: ["publicação OData", "publicações OData"],
		INTF: ["interface", "interfaces"], FUGR: ["grupo de funções", "grupos de funções"], DEVC: ["pacote", "pacotes"],
		WAPA: ["app web", "apps web"], DDLX: ["anotação de tela", "anotações de tela"], DTEL: ["elemento de dados", "elementos de dados"],
		DOMA: ["domínio", "domínios"], MSAG: ["mensagem", "mensagens"], TRAN: ["transação", "transações"], REPS: ["programa", "programas"],
		METH: ["método", "métodos"], CLSD: ["classe", "classes"], CPUB: ["classe", "classes"], CINC: ["classe", "classes"] };
	var TEMA = {
		ORDEM: ["Ordem de transporte", "sap-icon://shipping-status"], PACOTE: ["Pacote", "sap-icon://product"],
		DADOS: ["Dados lidos", "sap-icon://table-view"], MCP: ["Porta MCP", "sap-icon://connected"],
		GUI: ["SAP GUI", "sap-icon://screen-split-one"], RAIOX: ["Raio-X", "sap-icon://inspection"],
		NADA: ["Sem atividade", "sap-icon://status-inactive"], IA: ["Investigador (IA)", "sap-icon://da-2"]
	};
	var EV = { ORDEM: "Ordens", OBJETO: "Objetos", PACOTE: "Pacotes", TABELA: "Tabelas", CHAMADA: "Chamadas pela porta MCP",
		TRANSACAO: "Transações", CASO: "Casos do Raio-X" };
	var SEMANA = ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"];

	function num(v) { return Number(v || 0); }
	function risco(n) { return RISCO[num(n)] || RISCO[1]; }
	function iso8(s) { s = String(s || "").replace(/-/g, ""); return s.length >= 8 ? s.slice(0, 4) + "-" + s.slice(4, 6) + "-" + s.slice(6, 8) : ""; }
	function br(s) { s = iso8(s); return s ? s.slice(8, 10) + "/" + s.slice(5, 7) : ""; }
	function plural(n, um, varios) { return n + " " + (n === 1 ? um : varios); }
	function juntar(a) { a = a.filter(Boolean); return a.length < 2 ? (a[0] || "") : a.slice(0, -1).join(", ") + " e " + a[a.length - 1]; }
	function limpo(s) { return String(s || "").trim(); }
	function origemTexto(o) {
		o = limpo(o);
		if (/^E070/.test(o)) { return "a ordem de transporte no SAP"; }
		if (/^E071/.test(o)) { return "a lista de objetos da ordem"; }
		if (/TADIR/.test(o)) { return "o catálogo de objetos do SAP"; }
		if (/Eclipse|ADT/.test(o)) { return "o registro do Eclipse"; }
		if (/Log de auditoria|DU9/.test(o)) { return "o log de auditoria do SAP"; }
		if (/Porta MCP|ZAIG_CHAMADA/.test(o)) { return "o registro da porta MCP"; }
		if (/RX_I_CASO|Raio/.test(o)) { return "os casos do Raio-X"; }
		if (/estat/i.test(o)) { return "a estatística de uso do SAP"; }
		return o || "a regra fixa";
	}
	// A categoria de negócio de uma tabela sensível (para a frase do topo)
	function categoria(t) {
		if (/^(USR|UST|AGR_|PRGN)/.test(t)) { return "usuários e acessos"; }
		if (/^(KNA1|LFA1|KNBK|LFBK|BUT0|ADR|BNKA)/.test(t)) { return "clientes e fornecedores"; }
		if (/^(BSEG|ACDOCA|BKPF|FAGL|REGUH)/.test(t)) { return "lançamentos contábeis"; }
		if (/^(PA0|HRP|PCL)/.test(t)) { return "RH"; }
		return "segurança do sistema";
	}

	return Controller.extend("aig.investigacao.controller.Main", {
		onInit: function () {
			var oComp = this.getOwnerComponent();
			this.m = oComp.getModel("d");
			this.base = oComp.getManifestEntry("/sap.app/dataSources/mainService/uri");
			var mUrl = new URLSearchParams(window.location.search);
			this.cliente = mUrl.get("sap-client");
			var oDados = oComp.getComponentData && oComp.getComponentData();
			var mPar = (oDados && oDados.startupParameters) || {};
			var fPar = function (s) { return (mPar[s] && mPar[s][0]) || mUrl.get(s) || ""; };
			// O formato combinado com o Painel e o "Regras e agentes": ?agente=X (uma IA) ou ?usuario=X (uma pessoa)
			if (fPar("agente")) { this.inicial = "AGENTE:" + fPar("agente").toUpperCase(); } else if (fPar("usuario")) {
				this.inicial = "USUARIO:" + fPar("usuario").toUpperCase();
			} else if (fPar("sujeito")) { this.inicial = "?:" + fPar("sujeito").toUpperCase(); }
			this.byId("vizDias").setVizProperties({
				title: { visible: false }, legend: { visible: true },
				plotArea: { dataLabel: { visible: true }, colorPalette: ["#30914c", "#d20a0a"], gap: { barSpacing: 0.6 } },
				valueAxis: { title: { visible: false } }, categoryAxis: { title: { visible: false } }
			});
			this.m.setData({ quem: [], sel: null, atencao: [], dias: [], diasGrafico: [], temas: [], num: {}, carregando: true });
			this.carregarQuem();
		},

		url: function (s) {
			var u = s;
			if (this.cliente) { u += (u.indexOf("?") < 0 ? "?" : "&") + "sap-client=" + this.cliente; }
			return u;
		},
		ler: function (sCaminho) {
			// A foto da investigação pelo modelo OData V4 do serviço RAP ZUI_AIG_INVEST (a lista de linhas, como antes)
			return this._odLer(sCaminho);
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
				var oAcao = oModelo.bindContext(sPath + "(...)", null, { $$groupId: "$direct" });
				Object.keys(oCorpo || {}).forEach(function (k) { oAcao.setParameter(k, oCorpo[k]); });
				p = oAcao.execute().then(function (oRet) { return fim(oRet ? oRet.getObject() : null); });
			} else if (sMetodo === "POST") {
				var oNova = oModelo.bindList(sPath, null, null, null, { $$updateGroupId: "$direct" }).create(oCorpo || {});
				p = oNova.created().then(function () { return fim(oNova.getObject()); });
			} else if (sMetodo === "PATCH") {
				var oCtx = oModelo.bindContext(sPath, null, { $$updateGroupId: "$direct" }).getBoundContext();
				p = oCtx.requestObject().then(function () {
					return Promise.all(Object.keys(oCorpo || {}).map(function (k) { return oCtx.setProperty(k, oCorpo[k]); }));
				}).then(function () { return fim(oCtx.getObject()); });
			} else if (sMetodo === "DELETE") {
				p = oModelo.bindContext(sPath).getBoundContext().delete("$direct").then(function () { return fim(null); });
			} else {
				p = Promise.reject(new Error("Método " + sMetodo + " sem caminho no modelo."));
			}
			return p.catch(function (e) { throw that._odErro(e); });
		},

		api: function (sRota, bPost) {
			return fetch(this.url(API + sRota), {
				method: bPost ? "POST" : "GET", credentials: "same-origin",
				headers: { Accept: "application/json", "X-Requested-With": "XMLHttpRequest" }
			}).then(function (r) {
				return r.json().catch(function () { return { ok: false, mensagem: "O SAP respondeu " + r.status + "." }; });
			}).then(function (j) {
				if (!j.ok) { throw new Error(j.mensagem || "O SAP não respondeu."); }
				return j;
			});
		},

		// ============ ESCOLHER QUEM ============
		carregarQuem: function (sManter) {
			var that = this, m = this.m;
			m.setProperty("/carregando", true);
			return this.api("quem").then(function (j) {
				var aQ = (j.quem || []).map(function (q) {
					var r = risco(q.investigado ? q.risco : Math.min(q.risco, 2));
					var bIa = q.tipo === "AGENTE";
					var sNome = limpo(String(q.nome || "").split(q.sujeito).join(" ").replace(/\s+/g, " "));
					q.chave = q.tipo + ":" + q.sujeito;
					q.riscoTexto = r[0]; q.estado = r[1]; q.cor = r[2];
					q.icone = bIa ? "sap-icon://da-2" : "sap-icon://person-placeholder";
					q.quemE = bIa ? "IA" + (sNome ? " · " + sNome : "") + (q.dono ? " · dono: " + q.dono : "")
						: "Pessoa" + (sNome ? " · " + sNome : "") ;
					var aR = [];
					if (q.chamadas) { aR.push(plural(q.chamadas, "chamada", "chamadas")); }
					if (q.barradas) { aR.push(plural(q.barradas, "barrada", "barradas")); }
					if (q.objetos) { aR.push(plural(q.objetos, "objeto", "objetos")); }
					if (q.sensiveis) { aR.push(plural(q.sensiveis, "tabela sensível", "tabelas sensíveis")); }
					if (q.alerta) { aR.push("uso acima do normal"); }
					q.resumo = (aR.join(" · ") || "pouca atividade") + (q.investigado ? "" : " · ainda sem investigação");
					return q;
				});
				m.setProperty("/quem", aQ);
				m.setProperty("/carregando", false);
				var sAlvo = sManter || that.inicial;
				that.inicial = null;
				var oAlvo = aQ.filter(function (q) {
					return sAlvo && (q.chave === sAlvo || (sAlvo.indexOf("?:") === 0 && q.sujeito === sAlvo.slice(2)));
				})[0];
				if (sAlvo && !oAlvo && sAlvo.indexOf("?:") < 0) {
					// Veio de outro app com alguém sem atividade na semana: abre assim mesmo, para poder investigar
					var a = sAlvo.split(":");
					oAlvo = { tipo: a[0], sujeito: a[1], chave: sAlvo, investigado: false, riscoTexto: "Sem atividade", estado: "None",
						cor: "cinza", icone: a[0] === "AGENTE" ? "sap-icon://da-2" : "sap-icon://person-placeholder",
						quemE: a[0] === "AGENTE" ? "IA" : "Pessoa", chamadas: 0, barradas: 0 };
				}
				// Sem ninguém pedido, abre a IA mais arriscada (a lista já vem do mais arriscado para o menos), para a tela não começar vazia
				if (!oAlvo && !sAlvo) {
					oAlvo = aQ.filter(function (q) { return q.tipo === "AGENTE"; })[0] || aQ[0];
				}
				if (oAlvo) { that.abrir(oAlvo); }
			}).catch(function (e) {
				m.setProperty("/carregando", false);
				MessageBox.error("Não consegui ler quem tem atividade. " + e.message);
			});
		},

		aoEscolher: function (oEv) {
			this.abrir(oEv.getSource().getBindingContext("d").getObject());
		},

		irPara: function (oEv) {
			var sAlvo = oEv.getSource().data("alvo");
			var oDom = this.byId(sAlvo) && this.byId(sAlvo).getDomRef();
			if (oDom) { oDom.scrollIntoView({ behavior: "smooth", block: "start" }); }
		},

		// ============ ABRIR UM SUJEITO ============
		abrir: function (oQ) {
			var that = this, m = this.m;
			m.setProperty("/sel", oQ);
			m.setProperty("/selChave", oQ.chave);
			m.setProperty("/abrindo", true);
			["atencao", "dias", "diasGrafico", "temas"].forEach(function (s) { m.setProperty("/" + s, []); });
			m.setProperty("/frase", ""); m.setProperty("/fraseSub", ""); m.setProperty("/foto", ""); m.setProperty("/diasNota", "");
			if (!oQ.investigado) {
				m.setProperty("/abrindo", false);
				m.setProperty("/frase", oQ.chamadas
					? "Ainda não há investigação: " + plural(oQ.chamadas, "chamada", "chamadas") + " na semana" +
						(oQ.barradas ? ", " + plural(oQ.barradas, "barrada", "barradas") : "") + ". Clique em \"Investigar agora\" para tirar a foto."
					: "Não há investigação nem atividade registrada na semana. Clique em \"Investigar agora\" para tirar a foto.");
				m.setProperty("/foto", "Sem foto ainda");
				return;
			}
			var sS = encodeURIComponent("'" + oQ.sujeito + "'"), sT = encodeURIComponent("'" + oQ.tipo + "'");
			Promise.all([
				this.ler("Trabalhos?$filter=SujeitoTipo eq " + sT + " and Sujeito eq " + sS + "&$orderby=Seq&$top=200"),
				this.ler("Evidencias?$filter=Sujeito eq " + sS + "&$orderby=Seq&$top=5000"),
				this.api("dias?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito))
			]).then(function (a) {
				if (m.getProperty("/selChave") !== oQ.chave) { return; }
				that.montar(oQ, a[0], a[1], a[2]);
				m.setProperty("/abrindo", false);
			}).catch(function (e) {
				m.setProperty("/abrindo", false);
				MessageBox.error("Não consegui ler a investigação. " + e.message);
			});
		},

		montar: function (oQ, aT, aE, oD) {
			var m = this.m;
			var mTab = {};
			(oD.tabelas || []).forEach(function (t) { mTab[t.nome] = t; });
			this.mTab = mTab;
			var fTab = function (n) { var t = mTab[n]; return t && t.texto ? n + " (" + t.texto + ")" : n; };
			var mEv = {};
			aE.forEach(function (e) { (mEv[e.TrabalhoId] = mEv[e.TrabalhoId] || []).push(e); });
			var aRegra = aT.filter(function (t) { return t.Origem !== "ALERTA"; });
			var aAlerta = aT.filter(function (t) { return t.Origem === "ALERTA"; });

			// --- Os números (o dicionário único: chamadas = tools/call + aperto de mão barrado) ---
			var aDias = oD.dias || [];
			var nCh = 0, nBar = 0, nFora = 0, mMot = {}, aBarrAlvo = {};
			aDias.forEach(function (d) {
				nCh += num(d.chamadas); nBar += num(d.barradas); nFora += num(d.fora);
				(d.barr || []).forEach(function (b) {
					mMot[b.motivo] = (mMot[b.motivo] || 0) + 1;
					if (b.alvo) { aBarrAlvo[b.alvo] = true; }
				});
			});
			var nChTema = aRegra.reduce(function (s, t) { return s + num(t.Chamadas); }, 0);
			var aOrd = aRegra.filter(function (t) { return t.TipoTema === "ORDEM"; }).sort(function (a, b) { return num(b.Objetos) - num(a.Objetos); });
			var aPac = aRegra.filter(function (t) { return t.TipoTema === "PACOTE"; }).sort(function (a, b) { return num(b.Objetos) - num(a.Objetos); });
			var nObj = aOrd.concat(aPac).reduce(function (s, t) { return s + num(t.Objetos); }, 0);
			var aSens = (oD.tabelas || []).filter(function (t) { return t.sensivel; });
			m.setProperty("/num", {
				chamadas: nChTema, chamadasRodape: nFora ? plural(nFora, "fora do horário", "fora do horário") : "no período da foto",
				barradas: nBar, barradasRodape: nBar ? "veja o porquê abaixo" : "nenhuma",
				tabelas: (oD.tabelas || []).length, sensiveis: aSens.length,
				tabelasRodape: aSens.length ? plural(aSens.length, "sensível", "sensíveis") : "nenhuma sensível",
				objetos: nObj, objetosRodape: plural(aOrd.length, "ordem", "ordens") + " · " + plural(aPac.length, "pacote", "pacotes")
			});

			// --- A frase do topo (regra fixa) ---
			var sFrase, aCat = [];
			aSens.forEach(function (t) { var c = categoria(t.nome); if (aCat.indexOf(c) < 0) { aCat.push(c); } });
			var aPacProj = aPac.filter(function (t) { return t.Chave.charAt(0) !== "$" && t.Chave.charAt(0) !== "("; });
			if (aOrd.length) {
				var o = aOrd[0], nResto = aOrd.slice(1).reduce(function (s, t) { return s + num(t.Objetos); }, 0);
				sFrase = "Está montando “" + limpo(o.Tema) + "”: " + plural(num(o.Objetos), "objeto", "objetos") + " na ordem " + o.Chave +
					(aOrd.length > 1 ? ", e mais " + plural(aOrd.length - 1, "ordem", "ordens") + " com " + nResto + " objetos" : "");
			} else if (aPacProj.length) {
				var p = aPacProj[0];
				sFrase = "Está mexendo no pacote " + p.Chave + " (" + limpo(p.Tema.replace(/^Trabalho no pacote [^:]*:?\s*/, "")) + "): " +
					plural(num(p.Objetos), "objeto", "objetos");
			} else if (nChTema) {
				sFrase = "Está consultando dados do SAP pela porta MCP: " + plural(nChTema, "chamada", "chamadas") + " em " +
					plural((oD.tabelas || []).length, "tabela", "tabelas");
			} else if ((oD.tabelas || []).length) {
				sFrase = "Está consultando dados do SAP: " + plural(oD.tabelas.length, "tabela lida", "tabelas lidas");
			} else {
				sFrase = "Não deixou rastro de trabalho no período da foto";
			}
			if (aCat.length) {
				var bTentou = aSens.some(function (t) { return aBarrAlvo[t.nome]; });
				sFrase += ", " + (bTentou ? "lendo ou tentando ler" : "lendo") + " tabelas de " + (aCat.length > 2 ? aCat.slice(0, 2).join(", ") + " e de mais " + plural(aCat.length - 2, "área", "áreas") : juntar(aCat));
			}
			if (nBar) { sFrase += "; a porta barrou " + plural(nBar, "chamada", "chamadas"); }
			m.setProperty("/frase", sFrase + ".");
			var aSub = [];
			if (aOrd.length > 1) { aSub.push("Ordens: " + aOrd.map(function (t) { return t.Chave + " (" + num(t.Objetos) + ")"; }).join(", ")); }
			if (oQ.tipo === "AGENTE" && oQ.usuario) { aSub.push("Entra no SAP com o usuário " + oQ.usuario); }
			m.setProperty("/fraseSub", aSub.join(" · "));
			var dFoto = oD.criado ? new Date(oD.criado) : null;
			m.setProperty("/foto", "Foto de " + (dFoto ? dFoto.toLocaleDateString("pt-BR") + " às " +
				dFoto.toLocaleTimeString("pt-BR", { hour: "2-digit", minute: "2-digit" }) : "?") + " · cobre de " + br(oD.de) + " a " + br(oD.ate));

			// --- O que pede atenção ---
			var aAt = [];
			aAlerta.forEach(function (t) {
				aAt.push({ cor: "vermelho", icone: "sap-icon://trend-up", titulo: limpo(t.Tema).replace(/ em (\d\d)\.(\d\d)\.\d{4}/, " em $1/$2"),
					detalhe: "O gatilho de uso anormal disparou: ele compara as últimas 24 horas com a média dos 14 dias anteriores.",
					porque: limpo(t.PorqueRisco) || "O volume fugiu do normal deste sujeito." });
			});
			if (nBar) {
				var aMot = Object.keys(mMot).sort(function (a, b) { return mMot[b] - mMot[a]; })
					.map(function (k) { return (MOTIVO[k] || (/^[PLFE]\d\d /.test(k) ? k : k.toLowerCase().replace(/_/g, " "))) + " (" + mMot[k] + ")"; });
				aAt.push({ cor: "vermelho", icone: "sap-icon://locked", titulo: "A porta barrou " + plural(nBar, "chamada", "chamadas"),
					detalhe: "Tentou o que a regra não libera: " + juntar(aMot) + ".",
					porque: "Cada barrada é um pedido que passou do combinado. Repetidas, mostram uma IA procurando o que não é do trabalho dela." });
			}
			if (aSens.length) {
				var aPq = [];
				aSens.forEach(function (t) { if (t.porque && aPq.indexOf(t.porque) < 0) { aPq.push(t.porque); } });
				aAt.push({ cor: "vermelho", icone: "sap-icon://shield", titulo: (aSens.some(function (t) { return aBarrAlvo[t.nome]; }) ? "Leu ou tentou ler " : "Leu ") +
						plural(aSens.length, "tabela sensível", "tabelas sensíveis"),
					detalhe: juntar(aSens.slice(0, 5).map(function (t) { return fTab(t.nome); })) + (aSens.length > 5 ? " e mais " + (aSens.length - 5) : "") + ".",
					porque: aPq.slice(0, 2).join(" ") || "Guardam dado pessoal, de acesso ou de segurança." });
			}
			if (nFora) {
				aAt.push({ cor: "laranja", icone: "sap-icon://history", titulo: plural(nFora, "chamada fora do horário", "chamadas fora do horário"),
					detalhe: "Antes das 7h, depois das 20h ou no fim de semana (horário de Brasília).",
					porque: "Fora do expediente ninguém acompanha; é quando um uso indevido passa sem ser visto." });
			}
			aPac.filter(function (t) { return t.Chave.charAt(0) === "$" || t.Chave.charAt(0) === "("; }).forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://document-text", titulo: plural(num(t.Objetos), "objeto local", "objetos locais") + " sem ordem de transporte",
					detalhe: "No pacote " + t.Chave + ", que não vai para a produção.",
					porque: "Objeto fora de ordem não deixa rastro de quem aprovou nem chega aos outros ambientes: pode ser teste esquecido ou atalho." });
			});
			aRegra.filter(function (t) { return t.TipoTema === "GUI" && /sens/i.test(t.PorqueRisco || ""); }).forEach(function (t) {
				aAt.push({ cor: "vermelho", icone: "sap-icon://screen-split-one", titulo: limpo(t.PorqueRisco).replace(/\.$/, ""),
					detalhe: limpo(t.Tema) + ".",
					porque: "Transação que cria usuário, muda acesso ou configura o sistema pede um motivo registrado." });
			});
			var aSemCh = aOrd.filter(function (t) { return /chamado/i.test(t.PorqueRisco || "") && !limpo(t.TicketAchado); });
			if (aSemCh.length) {
				aAt.push({ cor: "amarelo", icone: "sap-icon://chain-link", titulo: plural(aSemCh.length, "ordem sem chamado", "ordens sem chamado"),
					detalhe: "O texto de " + juntar(aSemCh.map(function (t) { return t.Chave; })) + " não cita um ticket.",
					porque: "Sem o chamado, não dá para ligar a mudança a quem pediu nem ao projeto." });
			}
			aRegra.filter(function (t) { return t.TipoTema === "RAIOX"; }).forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://inspection", titulo: limpo(t.Tema).replace("Casos do Raio-X: ", "O Raio-X viu "),
					detalhe: "O Raio-X compara cada dia com a linha de base desta pessoa.",
					porque: limpo(t.PorqueRisco) || "Comportamento fora do normal." });
			});
			m.setProperty("/atencao", aAt);

			// --- Os dias ---
			var aCom = [], aSem = [];
			aDias.forEach(function (d) {
				var aL = [];
				if ((d.leu || []).length) {
					aL.push({ tipo: "leu", icone: "sap-icon://table-view", texto: "Leu " + juntar(d.leu.slice(0, 4).map(fTab)) +
						(d.leu.length > 4 ? " e mais " + (d.leu.length - 4) : "") + " pela porta MCP." });
				}
				(d.ordens || []).forEach(function (o) {
					aL.push({ tipo: "mudou", icone: "sap-icon://edit", texto: "Criou ou mudou objetos na ordem " + o.ordem + " “" + o.texto + "”" +
						(o.objetos ? " (" + plural(o.objetos, "objeto", "objetos") + " na ordem)" : "") + "." });
				});
				if (d.atividade) {
					// A frase do Monitor ("09:00 a 12:00 · Canal: detalhe técnico"): fica só a janela e o canal
					var mA = /^(\d\d:\d\d) a (\d\d:\d\d) · ([^:]+)/.exec(d.atividade);
					aL.push({ tipo: "fez", icone: "sap-icon://activity-items", texto: mA
						? "Trabalhou no SAP das " + mA[1] + " às " + mA[2] + " (visto pelo " + mA[3].replace(/ e outros$/, "").toLowerCase() + ")."
						: "Trabalhou no SAP neste dia." });
				}
				if (d.barradas) {
					var mG = {};
					(d.barr || []).forEach(function (b) {
						var k = MOTIVO[b.motivo] || b.motivo;
						(mG[k] = mG[k] || []);
						var s = b.alvo || FERRAMENTA[b.ferramenta] || b.ferramenta || "abrir a conversa";
						if (mG[k].indexOf(s) < 0) { mG[k].push(s); }
					});
					aL.push({ tipo: "barrado", icone: "sap-icon://locked", texto: "Barrado " + plural(d.barradas, "vez", "vezes") + ": " +
						Object.keys(mG).map(function (k) { return juntar(mG[k].slice(0, 4)) + " (" + k + ")"; }).join("; ") + "." });
				}
				if (d.fora) { aL.push({ tipo: "fora", icone: "sap-icon://history", texto: plural(d.fora, "chamada", "chamadas") + " fora do horário." }); }
				(d.casos || []).forEach(function (c) {
					var r = /(\d+) regra.*gravidade (\S+)/.exec(c);
					var rr = /regra\(s\): ([^;]+);/.exec(c);
					aL.push({ tipo: "caso", icone: "sap-icon://inspection", texto: "O Raio-X marcou o dia como fora do normal" +
						(r ? " (gravidade " + r[2].toLowerCase() + ", " + plural(+r[1], "regra", "regras") + ")" : "") +
						(rr ? ": " + rr[1] : "") + "." });
				});
				var dt = new Date(iso8(d.dia) + "T12:00:00");
				if (aL.length) {
					aCom.push({ diaNum: br(d.dia), diaSemana: SEMANA[dt.getDay()], linhas: aL });
				} else { aSem.push(br(d.dia)); }
			});
			m.setProperty("/dias", aCom);
			m.setProperty("/diasGrafico", aDias.slice().reverse().filter(function (d) { return num(d.chamadas) > 0; })
				.map(function (d) { return { rotulo: br(d.dia), permitidas: num(d.permitidas), barradas: num(d.barradas) }; }));
			m.setProperty("/diasNota", "Do mais recente para o mais antigo. O gráfico mostra as chamadas pela porta MCP por dia." +
				(aSem.length ? " Sem rastro em " + juntar(aSem) + "." : ""));

			// --- Os temas como cartões ---
			var aTemas = aT.filter(function (t) { return t.Origem !== "ALERTA" && t.TipoTema !== "NADA"; }).map(function (t) {
				var aEv = mEv[t.Id] || [];
				var r = risco(t.RiscoNum), tt = TEMA[t.TipoTema] || [t.TipoTema, "sap-icon://document"];
				var c = { id: t.Id, cor: r[2], riscoTexto: "Risco " + r[0].toLowerCase(), estado: r[1], icone: tt[1],
					tipoTexto: t.Origem === "IA" ? "Investigador (IA)" : tt[0], nEv: aEv.length, ev: aEv, chips: [] };
				var aOrig = [];
				aEv.forEach(function (e) { var o = origemTexto(e.Origem); if (aOrig.indexOf(o) < 0) { aOrig.push(o); } });
				c.origens = juntar(aOrig.slice(0, 3)) || "a regra fixa";
				c.botao = "Ver " + plural(aEv.length, "evidência", "evidências");
				var fTipo = function (s) { return aEv.filter(function (e) { return e.Tipo === s; }); };
				switch (t.TipoTema) {
				case "ORDEM":
					c.titulo = "Ordem " + t.Chave + ": " + limpo(t.Tema);
					c.linha = plural(num(t.Objetos), "objeto criado ou mudado", "objetos criados ou mudados") + ": " + this.tiposObjeto(fTipo("OBJETO"), num(t.Objetos)) + ".";
					c.chips = fTipo("PACOTE").map(function (e) { return { t: "pacote " + limpo(e.Chave), s: "" }; });
					break;
				case "PACOTE":
					c.titulo = "Pacote " + t.Chave + ": " + limpo(t.Tema.replace(/^Trabalho no pacote [^:]*:?\s*/, ""));
					c.linha = plural(num(t.Objetos), "objeto aberto ou mudado pelo Eclipse", "objetos abertos ou mudados pelo Eclipse") + " fora das ordens.";
					c.chips = fTipo("OBJETO").slice(0, 6).map(function (e) { return { t: limpo(e.Chave).split(" ").pop(), s: "" }; });
					break;
				case "DADOS":
					var aTb = fTipo("TABELA").sort(function (a, b) { return num(b.Vezes) - num(a.Vezes); });
					c.titulo = "Leu " + plural(aTb.length, "tabela", "tabelas") + " do SAP";
					c.linha = "As mais lidas: " + juntar(aTb.slice(0, 3).map(function (e) { return fTab(limpo(e.Chave)) + ", " + plural(num(e.Vezes), "vez", "vezes"); })) + ".";
					c.chips = aTb.slice(0, 10).map(function (e) { return { t: limpo(e.Chave), s: e.Sensivel === "X" || (mTab[limpo(e.Chave)] || {}).sensivel ? "sim" : "" }; });
					break;
				case "MCP":
					var aFer = {};
					fTipo("CHAMADA").forEach(function (e) {
						var f = limpo(e.Chave).split(" ")[0];
						var s = FERRAMENTA[f] || (f.charAt(0) === "(" ? "abrir a conversa" : f);
						aFer[s] = (aFer[s] || 0) + num(e.Vezes);
					});
					c.titulo = "Usou a porta MCP: " + plural(num(t.Chamadas), "chamada", "chamadas");
					c.linha = "Para " + juntar(Object.keys(aFer).map(function (k) { return k + " (" + aFer[k] + ")"; })) + ".";
					c.chips = [];
					break;
				case "GUI":
					c.titulo = "Usou o SAP GUI";
					c.linha = limpo(t.Tema).replace("Transações no SAP GUI: ", "Transações: ") + ".";
					c.chips = fTipo("TRANSACAO").slice(0, 8).map(function (e) { return { t: limpo(e.Chave), s: /SU01|SU10|PFCG|SM59|STRUST/.test(e.Chave) ? "sim" : "" }; });
					break;
				case "RAIOX":
					c.titulo = limpo(t.Tema).replace("Casos do Raio-X: ", "O Raio-X viu ");
					c.linha = "Os dias: " + juntar(fTipo("CASO").map(function (e) { return br(e.Chave); })) + ".";
					break;
				default:
					c.titulo = limpo(t.Tema);
					c.linha = limpo(t.Resumo);
				}
				return c;
			}, this);
			m.setProperty("/temas", aTemas);
		},

		tiposObjeto: function (aObj, nTotal) {
			var mT = {};
			aObj.forEach(function (e) { var k = limpo(e.Chave).split(" ")[0]; mT[k] = (mT[k] || 0) + 1; });
			var aK = Object.keys(mT).sort(function (a, b) { return mT[b] - mT[a]; });
			var aTxt = aK.slice(0, 4).map(function (k) { var n = TIPO_OBJ[k] || ["outro", "outros"]; return plural(mT[k], n[0], n[1]); });
			var nResto = aK.slice(4).reduce(function (s, k) { return s + mT[k]; }, 0) + Math.max(0, (nTotal || 0) - aObj.length);
			if (nResto) { aTxt.push(plural(nResto, "outro", "outros")); }
			return juntar(aTxt);
		},

		// ============ AS EVIDÊNCIAS DE UM TEMA ============
		aoEvidencias: function (oEv) {
			var c = oEv.getSource().getBindingContext("d").getObject();
			var mTab = this.mTab || {};
			var aLinhas = c.ev.map(function (e) {
				var sCh = limpo(e.Chave), sDesc = limpo(e.Descricao);
				var sTit = sCh;
				if (e.Tipo === "OBJETO") {
					var p = sCh.split(" "), n = TIPO_OBJ[p[0]];
					sTit = p.slice(1).join(" ") + (n ? " · " + n[0] : "");
				} else if (e.Tipo === "CHAMADA") {
					var f = sCh.split(" ");
					sTit = (FERRAMENTA[f[0]] || (f[0].charAt(0) === "(" ? "abrir a conversa" : f[0])) + (f[1] ? ": " + f.slice(1).join(" ") : "");
					sDesc = sDesc.replace(/^barrada: (\w+)/, function (x, k) { return "barrada: " + (MOTIVO[k] || k); });
				} else if (e.Tipo === "TABELA" && mTab[sCh] && mTab[sCh].texto) {
					sTit = sCh + " · " + mTab[sCh].texto;
				} else if (e.Tipo === "CASO") {
					sTit = "Dia " + br(sCh);
				}
				return { grupo: EV[e.Tipo] || e.Tipo, titulo: sTit, descricao: (sDesc ? sDesc + " · " : "") + "veio de " + origemTexto(e.Origem),
					info: num(e.Vezes) > 1 ? plural(num(e.Vezes), "vez", "vezes") : "", estado: e.Sensivel === "X" ? "Error" : "None" };
			});
			var oList = new List({ growing: true, growingThreshold: 60 });
			oList.setModel(new JSONModel({ l: aLinhas }));
			oList.bindItems({ path: "/l", sorter: new Sorter("grupo", false, true),
				template: new StandardListItem({ title: "{titulo}", description: "{descricao}", info: "{info}", infoState: "{estado}", wrapping: true }) });
			var oDlg = new Dialog({ title: c.titulo, contentWidth: "40rem", contentHeight: "70%", resizable: true, content: [oList],
				endButton: new Button({ text: "Fechar", press: function () { oDlg.close(); } }), afterClose: function () { oDlg.destroy(); } });
			this.getView().addDependent(oDlg);
			oDlg.open();
		},

		// ============ ATUALIZAR A INVESTIGAÇÃO ============
		aoAtualizar: function () {
			var that = this, m = this.m, oQ = m.getProperty("/sel");
			if (!oQ) { return; }
			m.setProperty("/atualizando", true);
			m.setProperty("/abrindo", true);
			MessageToast.show("Investigando " + oQ.sujeito + " de novo pela regra fixa. Pode levar um minuto…", { duration: 6000 });
			this.api("atualizar?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito), true).then(function (j) {
				m.setProperty("/atualizando", false);
				MessageToast.show("Investigação atualizada: " + plural(j.temas, "tema", "temas") + ".");
				return that.carregarQuem(oQ.chave);
			}).catch(function (e) {
				m.setProperty("/atualizando", false);
				m.setProperty("/abrindo", false);
				MessageBox.error("Não consegui atualizar a investigação. " + e.message);
			});
		}
	});
});

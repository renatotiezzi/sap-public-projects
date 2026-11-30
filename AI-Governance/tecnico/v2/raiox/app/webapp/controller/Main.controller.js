sap.ui.define([
	"sap/ui/core/mvc/Controller", "sap/m/MessageToast", "sap/m/MessageBox", "sap/m/Dialog", "sap/m/Button",
	"sap/m/List", "sap/m/StandardListItem", "sap/ui/model/json/JSONModel", "sap/ui/model/Sorter",
	"sap/m/TextArea", "sap/m/VBox", "sap/m/Input", "sap/m/DatePicker", "sap/m/Label",
	"sap/ui/core/format/NumberFormat", "sap/ui/core/format/DateFormat"
], function (Controller, MessageToast, MessageBox, Dialog, Button, List, StandardListItem, JSONModel, Sorter,
	TextArea, VBox, Input, DatePicker, Label, NumberFormat, DateFormat) {
	"use strict";

	// O Raio-X V2 (AI Governance, A008, 26/11/2026; funcional/APROVACAO_DAS_QUATRO_TELAS.md 1.1, seção 4), nascido da
	// Investigação V1, que fica intacta. O que a V2 traz: o nível pelos pontos do Caso (ZAIG_CASO), "o normal dela"
	// (a média de 14 dias do gatilho), o caminho pessoa -> IA -> pedido -> dado, zero código no texto principal
	// (vai para "Ver detalhe técnico"), os botões "É esperado" e "Virar pendência" (a ação fechar do Caso) e
	// anterior/próximo. A cor diz bom ou ruim: barrada é neutra; vermelho só com caso crítico aberto.
	// Uma IA ou uma pessoa por vez. Tudo em linguagem de negócio, por regra fixa.
	// Os dados: a foto da ZCL_AIG_INV_TEMA (serviço OData ZUI_AIG_INVEST) e o serviço /sap/bc/zaig/investigacao (as rotas v2/*)
	// (quem, os dias e o botão "Atualizar a investigação"). Abre direto num sujeito por ?agente=X ou ?usuario=X.
	// Item 7 (i18n, 27/11/2026; tecnico/v2/README.md): todo texto que a pessoa lê sai do i18n do app (pt no padrão e
	// no i18n_pt, inglês no i18n_en), lido pelo _t(chave, args); número e data pelo sap/ui/core/format, no idioma da
	// sessão. O texto que vem do ABAP (motivo, tema, porquê, descrição) o app só mostra, sem traduzir.
	var API = "/sap/bc/zaig/investigacao/";
	// O texto do i18n nas funções deste módulo: trocado no onInit pelo _t do controller
	var T = function (k) { return k; };
	// V2: o risco do tema não pinta de vermelho (o vermelho fica só para o caso crítico aberto, aceite A3)
	var RISCO = { 4: ["rxRiscoCritico", "Warning", "laranja"], 3: ["rxRiscoAlto", "Warning", "laranja"], 2: ["rxRiscoMedio", "None", "cinza"],
		1: ["rxRiscoBaixo", "Success", "verde"], 0: ["rxRiscoBaixo", "Success", "verde"] };
	// O motivo da barrada (o código vem do ABAP; a frase, do i18n)
	var MOTIVO = {
		ALVO_FORA_DA_LISTA: "rxMotivoAlvoForaDaLista", FERRAMENTA_FORA_DO_PERFIL: "rxMotivoFerramentaForaDoPerfil",
		AGENTE_SUSPENSO: "rxMotivoAgenteSuspenso", AGENTE_VENCIDO: "rxMotivoAgenteVencido",
		ORCAMENTO_ESTOURADO: "rxMotivoOrcamentoEstourado", LIMITE_DIA_ESTOURADO: "rxMotivoLimiteDiaEstourado",
		CAMPO_MASCARADO: "rxMotivoCampoMascarado", FORA_DO_HORARIO: "rxMotivoForaDoHorario",
		NAO_E_AGENTE: "rxMotivoNaoEAgente", PERFIL_BLOQUEADO: "rxMotivoPerfilBloqueado",
		SEM_LICENCA: "rxMotivoSemLicenca", SISTEMA_NAO_PERMITIDO: "rxMotivoSistemaNaoPermitido"
	};
	var FERRAMENTA = { sap_ler_tabela: "rxFerLerTabela", sap_ler_fonte: "rxFerLerFonte", sap_descrever_tabela: "rxFerDescreverTabela",
		sap_buscar_objeto: "rxFerBuscarObjeto" };
	// O tipo de objeto: a chave-base no i18n (rxObj<base>Um, rxObj<base>Muitos e rxObj<base>Nome)
	var TIPO_OBJ = { CLAS: "Clas", DDLS: "Ddls", TABL: "Tabl", PROG: "Prog", BDEF: "Bdef", SICF: "Sicf", DCLS: "Dcls", SRVD: "Srvd",
		SRVB: "Srvb", INTF: "Intf", FUGR: "Fugr", DEVC: "Devc", WAPA: "Wapa", DDLX: "Ddlx", DTEL: "Dtel", DOMA: "Doma", MSAG: "Msag",
		TRAN: "Tran", REPS: "Prog", METH: "Meth", CLSD: "Clas", CPUB: "Clas", CINC: "Clas" };
	var TEMA = {
		ORDEM: ["rxTemaOrdem", "sap-icon://shipping-status"], PACOTE: ["rxTemaPacote", "sap-icon://product"],
		DADOS: ["rxTemaDados", "sap-icon://table-view"], MCP: ["rxTemaMcp", "sap-icon://connected"],
		GUI: ["rxTemaGui", "sap-icon://screen-split-one"], RAIOX: ["rxTemaRaiox", "sap-icon://inspection"],
		NADA: ["rxTemaNada", "sap-icon://status-inactive"], IA: ["rxTemaIa", "sap-icon://da-2"]
	};
	var EV = { ORDEM: "rxEvOrdem", OBJETO: "rxEvObjeto", PACOTE: "rxEvPacote", TABELA: "rxEvTabela", CHAMADA: "rxEvChamada",
		TRANSACAO: "rxEvTransacao", CASO: "rxEvCaso" };
	// O nível pelo Caso aberto (resposta 7: o caso é só o ZAIG_CASO). Sem caso aberto, "Normal", em cinza
	var NIVEL = { CRITICA: ["rxNivelCritico", "Error", "vermelho", 4], ALTA: ["rxNivelAlto", "Warning", "laranja", 3],
		MEDIA: ["rxNivelMedio", "Warning", "laranja", 2], BAIXA: ["rxNivelBaixo", "Information", "azul", 1] };
	var SEM_CASO = ["rxNivelNormal", "None", "cinza", 0];
	// P6 (27/11/2026): se o nível não pôde ser lido, a lista não diz "Normal": diz que não sabe
	var SEM_NIVEL = ["rxNivelSemLeitura", "None", "cinza", 0];
	var FECHAR_ACAO = "com.sap.gateway.srvd.zui_aig_objetos.v0001.fechar";
	function semId(k) { return String(k || "").replace(/^[PLFE]\d\d\s+/, ""); }
	function dec(v) { return v === null || v === undefined ? null : Number(v); }
	// Número e data no idioma da sessão (sap/ui/core/format), nunca montados à mão
	function nInt(n) { return NumberFormat.getIntegerInstance().format(n); }
	function fmt(v) { return v === null ? nInt(0) : NumberFormat.getFloatInstance({ maxFractionDigits: 1 }).format(Math.round(v * 10) / 10); }

	function num(v) { return Number(v || 0); }
	function risco(n) { return RISCO[num(n)] || RISCO[1]; }
	function iso8(s) { s = String(s || "").replace(/-/g, ""); return s.length >= 8 ? s.slice(0, 4) + "-" + s.slice(4, 6) + "-" + s.slice(6, 8) : ""; }
	function dataDe(s) { s = iso8(s); return s ? new Date(s + "T12:00:00") : null; }
	// O dia e o mês (27/11 em português, 11/27 em inglês)
	function br(s) { var d = dataDe(s); return d ? DateFormat.getDateInstance({ format: "Md" }).format(d) : ""; }
	function diaSemana(d) { return DateFormat.getDateInstance({ pattern: "EEE" }).format(d); }
	// O plural tem duas chaves no i18n: <base>Um e <base>Muitos, com o número em {0}
	function plural(n, sBase) { return T(sBase + (n === 1 ? "Um" : "Muitos"), [nInt(n)]); }
	function juntar(a) { a = a.filter(Boolean); return a.length < 2 ? (a[0] || "") : T("rxListaE", [a.slice(0, -1).join(", "), a[a.length - 1]]); }
	// "a, b e c" e, se passar do teto, "a, b e c e mais N"
	function juntarMais(a, nTeto, nResto) { return nResto > 0 ? T("rxListaMais", [juntar(a.slice(0, nTeto)), nInt(nResto)]) : juntar(a.slice(0, nTeto)); }
	function minus(x) { x = String(x || ""); return x.charAt(0).toLowerCase() + x.slice(1); }
	function limpo(s) { return String(s || "").trim(); }
	// A2 (zero codigo no texto principal, 27/11/2026): o ID da regra sai do inicio do motivo ("P06 Senha..." -> "Senha...")
	// e o "(grupo de autorizacao SPWD)" sai da frase; o codigo fica na dica da linha (o detalhe tecnico)
	function semRegra(s) { return limpo(s).replace(/^[PLX]\d{2}\s+/, ""); }
	function semCodigo(s) { return limpo(s).replace(/\s*\(grupo de autoriza[çc][ãa]o [A-Z0-9_]+\)/g, ""); }
	// O tema dos casos vem do ABAP como "Casos do Raio-X: ..."; o app troca só o começo
	function raioxViu(s) { var r = /^Casos do Raio-X: (.*)$/.exec(limpo(s)); return r ? T("rxRaioxViu", [r[1]]) : limpo(s); }
	function origemTexto(o) {
		o = limpo(o);
		if (/^E070/.test(o)) { return T("rxOrigemE070"); }
		if (/^E071/.test(o)) { return T("rxOrigemE071"); }
		if (/TADIR/.test(o)) { return T("rxOrigemTadir"); }
		if (/Eclipse|ADT/.test(o)) { return T("rxOrigemEclipse"); }
		if (/Log de auditoria|DU9/.test(o)) { return T("rxOrigemAuditoria"); }
		if (/Porta MCP|ZAIG_CHAMADA/.test(o)) { return T("rxOrigemMcp"); }
		if (/RX_I_CASO|Raio/.test(o)) { return T("rxOrigemCasos"); }
		if (/estat/i.test(o)) { return T("rxOrigemEstatistica"); }
		return o || T("rxOrigemRegra");
	}
	function motivoTexto(k) { return MOTIVO[k] ? T(MOTIVO[k]) : ""; }
	function ferramentaTexto(f) { return FERRAMENTA[f] ? T(FERRAMENTA[f]) : ""; }
	// O nome de negócio de uma tabela (Validação, 27/11/2026, item 3): a categoria, nunca o texto cru do SAP
	var NOME_TAB = { USR02: "rxTabUsuarios", USH02: "rxTabUsuarios", USR40: "rxTabUsuarios", MARA: "rxTabMateriais",
		KNA1: "rxTabClientes", KNB1: "rxTabClientes", KNBK: "rxTabBancoClientes", LFA1: "rxTabFornecedores", LFB1: "rxTabFornecedores",
		LFBK: "rxTabBancoFornecedores", T001: "rxTabEmpresas", BSEG: "rxTabLancamentos", ACDOCA: "rxTabLancamentos",
		BKPF: "rxTabLancamentos", PA0008: "rxTabSalarios", PA0002: "rxTabPessoais", REPOSRC: "rxTabFonte",
		ZAIG_REGRA: "rxTabRegras" };
	// A categoria de negócio de uma tabela sensível (para a frase do topo)
	function categoria(t) {
		if (/^(USR|UST|AGR_|PRGN)/.test(t)) { return T("rxCatAcessos"); }
		if (/^(KNA1|LFA1|KNBK|LFBK|BUT0|ADR|BNKA)/.test(t)) { return T("rxCatClientesFornecedores"); }
		if (/^(BSEG|ACDOCA|BKPF|FAGL|REGUH)/.test(t)) { return T("rxCatLancamentos"); }
		if (/^(PA0|HRP|PCL)/.test(t)) { return T("rxCatRh"); }
		return T("rxCatSeguranca");
	}

	return Controller.extend("aig.raioxv2.controller.Main", {
		onInit: function () {
			var that = this;
			T = function (k, a) { return that._t(k, a); };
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
				plotArea: { dataLabel: { visible: true }, colorPalette: ["#30914c", "#8396a8"], gap: { barSpacing: 0.6 } },
				valueAxis: { title: { visible: false } }, categoryAxis: { title: { visible: false } }
			});
			this.m.setData({ quem: [], sel: null, atencao: [], dias: [], diasGrafico: [], temas: [], num: {}, carregando: true, tela: "carregando", erroTexto: "", parcial: "", selErro: "", selParcial: "" });
			this.carregarQuem();
		},

		// O texto do i18n (o resource bundle do modelo i18n), com os argumentos em {0}, {1}
		_t: function (sChave, aArgs) {
			if (!this._oRb) { this._oRb = this.getOwnerComponent().getModel("i18n").getResourceBundle(); }
			return this._oRb.getText(sChave, aArgs);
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
			return new Error(aUnicos.join("\n") || this._t("rxErroSemResposta"));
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
				p = Promise.reject(new Error(this._t("rxErroMetodo", [sMetodo])));
			}
			return p.catch(function (e) { throw that._odErro(e); });
		},

		api: function (sRota, bPost) {
			var that = this;
			return fetch(this.url(API + sRota), {
				method: bPost ? "POST" : "GET", credentials: "same-origin",
				headers: { Accept: "application/json", "X-Requested-With": "XMLHttpRequest" }
			}).then(function (r) {
				return r.json().catch(function () { return { ok: false, mensagem: that._t("rxErroStatus", [r.status]) }; });
			}).then(function (j) {
				if (!j.ok) { throw new Error(j.mensagem || that._t("rxErroSemResposta")); }
				return j;
			});
		},

		// ============ ESCOLHER QUEM ============
		carregarQuem: function (sManter) {
			var that = this, m = this.m;
			m.setProperty("/carregando", true);
			return Promise.all([this.api("quem"), this.api("v2/nivel").catch(function () { return null; })]).then(function (aR2) {
				var j = aR2[0], mNiv = {}, bSemNivel = !aR2[1];
				m.setProperty("/parcial", bSemNivel ? that._t("rxParcialNivel") : "");
				((aR2[1] || {}).nivel || []).forEach(function (n) { mNiv[n.tipo + ":" + n.sujeito] = n; });
				that.mNiv = mNiv;
				var aQ = (j.quem || []).map(function (q) {
					var oN = mNiv[q.tipo + ":" + q.sujeito];
					var r = oN ? (NIVEL[String(oN.gravidade).toUpperCase()] || NIVEL.BAIXA) : (bSemNivel ? SEM_NIVEL : SEM_CASO);
					q.caso = oN || null; q.nivelNum = r[3];
					var bIa = q.tipo === "AGENTE";
					var sNome = limpo(String(q.nome || "").split(q.sujeito).join(" ").replace(/\s+/g, " "));
					q.chave = q.tipo + ":" + q.sujeito;
					q.riscoTexto = that._t(r[0]); q.estado = r[1]; q.cor = r[2];
					q.icone = bIa ? "sap-icon://da-2" : "sap-icon://person-placeholder";
					q.quemE = bIa ? that._t("rxQuemIa") + (sNome ? " · " + sNome : "") + (q.dono ? " · " + that._t("rxQuemDono", [q.dono]) : "")
						: that._t("rxQuemPessoa") + (sNome ? " · " + sNome : "");
					var aR = [];
					if (q.chamadas) { aR.push(plural(q.chamadas, "rxQtdChamada")); }
					if (q.barradas) { aR.push(plural(q.barradas, "rxQtdBarrada")); }
					if (q.objetos) { aR.push(plural(q.objetos, "rxQtdObjeto")); }
					if (q.sensiveis) { aR.push(plural(q.sensiveis, "rxQtdTabSensivel")); }
					if (q.alerta) { aR.push(that._t("rxResumoAcimaNormal")); }
					q.resumo = (aR.join(" · ") || that._t("rxResumoPoucaAtividade")) + (q.investigado ? "" : " · " + that._t("rxResumoSemInvestigacao"));
					if (oN) { q.resumo = that._t("rxResumoCaso", [plural(num(oN.casos), "rxQtdCasoAberto"), plural(num(oN.pontos), "rxQtdPonto")]) + " · " + q.resumo; }
					return q;
				});
				// Do maior caso para o menor; quem não tem caso fica na ordem que o serviço já dá
				aQ = aQ.map(function (q, i) { q.ordem = i; return q; }).sort(function (a, b) {
					return (b.nivelNum - a.nivelNum) || (num((b.caso || {}).pontos) - num((a.caso || {}).pontos)) || (a.ordem - b.ordem);
				});
				m.setProperty("/quem", aQ);
				m.setProperty("/carregando", false);
				m.setProperty("/tela", aQ.length ? "ok" : "vazio");
				var sAlvo = sManter || that.inicial;
				that.inicial = null;
				var oAlvo = aQ.filter(function (q) {
					return sAlvo && (q.chave === sAlvo || (sAlvo.indexOf("?:") === 0 && q.sujeito === sAlvo.slice(2)));
				})[0];
				if (sAlvo && !oAlvo && sAlvo.indexOf("?:") < 0) {
					// Veio de outro app com alguém sem atividade na semana: abre assim mesmo, para poder investigar
					var a = sAlvo.split(":");
					oAlvo = { tipo: a[0], sujeito: a[1], chave: sAlvo, investigado: false, riscoTexto: that._t("rxNivelSemAtividade"), estado: "None", caso: null,
						cor: "cinza", icone: a[0] === "AGENTE" ? "sap-icon://da-2" : "sap-icon://person-placeholder",
						quemE: a[0] === "AGENTE" ? that._t("rxQuemIa") : that._t("rxQuemPessoa"), chamadas: 0, barradas: 0 };
				}
				// Sem ninguém pedido, abre a IA mais arriscada (a lista já vem do mais arriscado para o menos), para a tela não começar vazia
				if (!oAlvo && !sAlvo) {
					oAlvo = aQ.filter(function (q) { return q.tipo === "AGENTE"; })[0] || aQ[0];
				}
				if (oAlvo) { that.abrir(oAlvo); }
			}).catch(function (e) {
				// Rota caída: a tela diz que não conseguiu ler, em vez de uma lista vazia que parece "ninguém fez nada"
				m.setProperty("/carregando", false);
				m.setProperty("/tela", "erro");
				m.setProperty("/erroTexto", that._t("rxErroQuem", [String(e.message).replace(/\.?\s*$/, ".")]));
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
			m.setProperty("/selErro", ""); m.setProperty("/selParcial", "");
			["atencao", "dias", "diasGrafico", "temas"].forEach(function (s) { m.setProperty("/" + s, []); });
			m.setProperty("/frase", ""); m.setProperty("/fraseSub", ""); m.setProperty("/foto", ""); m.setProperty("/diasNota", "");
			var aLista = m.getProperty("/quem") || [], iPos = aLista.map(function (q) { return q.chave; }).indexOf(oQ.chave);
			m.setProperty("/temAnterior", iPos > 0);
			m.setProperty("/temProximo", iPos >= 0 && iPos < aLista.length - 1);
			m.setProperty("/caminhos", []); m.setProperty("/normal", {});
			m.setProperty("/casoAberto", oQ.caso ? oQ.caso.casoId : "");
			m.setProperty("/casoTexto", oQ.caso
				? this._t("rxCasoAberto", [limpo(oQ.caso.numero), plural(num(oQ.caso.pontos), "rxQtdPonto"), nInt(num(oQ.caso.limiar))]) +
					(oQ.caso.motivo ? ". " + limpo(oQ.caso.motivo) : "")
				: this._t(oQ.tipo === "AGENTE" ? "rxCasoNenhumIa" : "rxCasoNenhumPessoa"));
			if (!oQ.investigado) {
				m.setProperty("/abrindo", false);
				m.setProperty("/frase", oQ.chamadas
					? this._t("rxFraseSemInvestigacao", [plural(oQ.chamadas, "rxQtdChamada") + (oQ.barradas ? ", " + plural(oQ.barradas, "rxQtdBarrada") : "")])
					: this._t("rxFraseSemInvestigacaoNada"));
				m.setProperty("/foto", this._t("rxFotoSemFoto"));
				return;
			}
			var sS = encodeURIComponent("'" + oQ.sujeito + "'"), sT = encodeURIComponent("'" + oQ.tipo + "'");
			Promise.all([
				this.ler("Trabalhos?$filter=SujeitoTipo eq " + sT + " and Sujeito eq " + sS + "&$orderby=Seq&$top=200"),
				this.ler("Evidencias?$filter=Sujeito eq " + sS + "&$orderby=Seq&$top=5000"),
				this.api("dias?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito)),
				this.api("v2/normal?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito)).catch(function () { return null; }),
				this.api("v2/caminho?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito)).catch(function () { return null; })
			]).then(function (a) {
				if (m.getProperty("/selChave") !== oQ.chave) { return; }
				that.montar(oQ, a[0], a[1], a[2]);
				that.montarNormal(a[3]);
				that.montarCaminho(oQ, a[4]);
				var aFalta = [];
				if (!a[3]) { aFalta.push(that._t("rxFaltaNormal")); }
				if (!a[4]) { aFalta.push(that._t("rxFaltaCaminho")); }
				m.setProperty("/selParcial", aFalta.length ? that._t("rxParcialSel", [juntar(aFalta)]) : "");
				m.setProperty("/abrindo", false);
			}).catch(function (e) {
				// A investigação não lida: a tela diz isso, nunca mostra números zerados
				m.setProperty("/abrindo", false);
				m.setProperty("/selErro", that._t("rxErroSel", [e.message]));
			});
		},

		montar: function (oQ, aT, aE, oD) {
			var that = this, m = this.m;
			var mTab = {};
			(oD.tabelas || []).forEach(function (t) { mTab[t.nome] = t; });
			this.mTab = mTab;
			var fTab = function (n) { var t = mTab[n]; return t && t.texto ? n + " (" + t.texto + ")" : n; };
			// O nome de negocio (o texto da tabela); sem texto, o tipo da coisa, nunca o codigo
			var fNeg = function (n) {
				if (NOME_TAB[n]) { return that._t(NOME_TAB[n]); }
				var t = mTab[n];
				if (t && t.sensivel) { return categoria(n); }
				return t && t.texto ? t.texto : that._t(/^Z/.test(n) ? "rxTabObjetoAig" : "rxTabOutra");
			};
			this.fNeg = fNeg;
			var fNegs = function (a) { var r = []; a.forEach(function (n) { var x = fNeg(n); if (r.indexOf(x) < 0) { r.push(x); } }); return r; };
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
				chamadas: nChTema, chamadasRodape: nFora ? plural(nFora, "rxQtdForaHorario") : this._t("rxRodapeNoPeriodo"),
				barradas: nBar, barradasRodape: this._t(nBar ? "rxRodapeVejaPorque" : "rxRodapeNenhuma"),
				tabelas: (oD.tabelas || []).length, sensiveis: aSens.length,
				tabelasRodape: aSens.length ? plural(aSens.length, "rxQtdSensivel") : this._t("rxRodapeNenhumaSensivel"),
				objetos: nObj, objetosRodape: plural(aOrd.length, "rxQtdOrdem") + " · " + plural(aPac.length, "rxQtdPacote")
			});

			// --- A frase do topo (regra fixa) ---
			var sFrase, aCat = [];
			aSens.forEach(function (t) { var c = categoria(t.nome); if (aCat.indexOf(c) < 0) { aCat.push(c); } });
			var aPacProj = aPac.filter(function (t) { return t.Chave.charAt(0) !== "$" && t.Chave.charAt(0) !== "("; });
			if (aOrd.length) {
				var o = aOrd[0], nResto = aOrd.slice(1).reduce(function (s, t) { return s + num(t.Objetos); }, 0);
				sFrase = this._t("rxFraseMontando", [limpo(o.Tema), plural(num(o.Objetos), "rxQtdObjeto"), o.Chave]) +
					(aOrd.length > 1 ? this._t("rxFraseMaisOrdens", [plural(aOrd.length - 1, "rxQtdOrdem"), plural(nResto, "rxQtdObjeto")]) : "");
			} else if (aPacProj.length) {
				var p = aPacProj[0];
				sFrase = this._t("rxFrasePacote", [p.Chave, limpo(p.Tema.replace(/^Trabalho no pacote [^:]*:?\s*/, "")), plural(num(p.Objetos), "rxQtdObjeto")]);
			} else if (nChTema) {
				sFrase = this._t("rxFraseMcp", [plural(nChTema, "rxQtdChamada"), plural((oD.tabelas || []).length, "rxQtdTabela")]);
			} else if ((oD.tabelas || []).length) {
				sFrase = this._t("rxFraseDados", [plural(oD.tabelas.length, "rxQtdTabelaLida")]);
			} else {
				sFrase = this._t("rxFraseSemRastro");
			}
			if (aCat.length) {
				var bTentou = aSens.some(function (t) { return aBarrAlvo[t.nome]; });
				var sCats = aCat.length > 2 ? this._t("rxFraseCatsMais", [aCat.slice(0, 2).join(", "), plural(aCat.length - 2, "rxQtdArea")]) : juntar(aCat);
				sFrase += this._t(bTentou ? "rxFraseLendoOuTentando" : "rxFraseLendo", [sCats]);
			}
			if (nBar) { sFrase += this._t("rxFraseBarrou", [plural(nBar, "rxQtdChamada")]); }
			m.setProperty("/frase", sFrase + ".");
			var aSub = [];
			if (aOrd.length > 1) { aSub.push(this._t("rxSubOrdens", [aOrd.map(function (t) { return t.Chave + " (" + nInt(num(t.Objetos)) + ")"; }).join(", ")])); }
			if (oQ.tipo === "AGENTE" && oQ.usuario) { aSub.push(this._t("rxSubUsuario", [oQ.usuario])); }
			m.setProperty("/fraseSub", aSub.join(" · "));
			var dFoto = oD.criado ? new Date(oD.criado) : null;
			var nHoras = dFoto ? Math.max(0, Math.round((Date.now() - dFoto.getTime()) / 36e5)) : null;
			m.setProperty("/fotoIdade", nHoras === null ? "" : (nHoras < 1 ? this._t("rxFotoAgora")
				: (nHoras < 48 ? this._t("rxFotoHoras", [nInt(nHoras)]) : this._t("rxFotoDias", [nInt(Math.round(nHoras / 24))]))));
			var sQuando = dFoto ? this._t("rxFotoQuando", [DateFormat.getDateInstance({ style: "short" }).format(dFoto),
				DateFormat.getTimeInstance({ style: "short" }).format(dFoto)]) : "?";
			m.setProperty("/foto", this._t("rxFoto", [sQuando, br(oD.de), br(oD.ate)]));

			// --- O que pede atenção ---
			var aAt = [];
			aAlerta.forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://trend-up", titulo: limpo(t.Tema).replace(/ em (\d\d)\.(\d\d)\.\d{4}/, " em $1/$2"),
					detalhe: that._t("rxAtAlertaDetalhe"),
					tecnico: that._t("rxAtAlertaTecnico"),
					porque: limpo(t.PorqueRisco) || that._t("rxAtAlertaPorque") });
			});
			if (nBar) {
				var aMotK = Object.keys(mMot).sort(function (a, b) { return mMot[b] - mMot[a]; });
				var aMot = aMotK.map(function (k) {
					var t = motivoTexto(k) || (/^[PLFE]\d\d /.test(k) ? minus(semId(k)) : k.toLowerCase().replace(/_/g, " "));
					return t + " (" + nInt(mMot[k]) + ")";
				});
				// Barrar é o controle funcionando: o cartão é neutro (azul), nunca vermelho
				aAt.push({ cor: "azul", icone: "sap-icon://locked", titulo: this._t("rxAtBarrouTitulo", [plural(nBar, "rxQtdChamada")]),
					detalhe: this._t("rxAtBarrouDetalhe", [juntarMais(aMot, 4, aMot.length - 4)]),
					tecnico: this._t("rxAtBarrouTecnico", [aMotK.map(function (k) { return k + " (" + nInt(mMot[k]) + ")"; }).join(", ")]),
					porque: this._t("rxAtBarrouPorque") });
			}
			if (aSens.length) {
				var aPq = [];
				aSens.forEach(function (t) { if (t.porque && aPq.indexOf(t.porque) < 0) { aPq.push(t.porque); } });
				var bTudoBarrado = aSens.every(function (t) { return aBarrAlvo[t.nome]; });
				var bAlgumBarrado = aSens.some(function (t) { return aBarrAlvo[t.nome]; });
				var sQtdSens = plural(aSens.length, "rxQtdTabSensivel");
				aAt.push({ cor: bTudoBarrado ? "azul" : "laranja", icone: "sap-icon://shield",
					titulo: this._t(bTudoBarrado ? "rxAtSensTentou" : (bAlgumBarrado ? "rxAtSensLeuOuTentou" : "rxAtSensLeu"), [juntar(aCat)]),
					detalhe: this._t(bTudoBarrado ? "rxAtSensTodasBarradas" : (bAlgumBarrado ? "rxAtSensParteBarrada" : "rxAtSensSemBarreira"), [sQtdSens]),
					tecnico: this._t("rxAtSensTecnico", [aSens.map(function (t) {
						return that._t(aBarrAlvo[t.nome] ? "rxAtSensTabBarrada" : "rxAtSensTabLida", [fTab(t.nome)]);
					}).join("; ")]),
					porque: semCodigo(aPq.slice(0, 2).join(" ")) || this._t("rxAtSensPorque") });
			}
			if (nFora) {
				aAt.push({ cor: "laranja", icone: "sap-icon://history", titulo: plural(nFora, "rxQtdChamadaFora"),
					detalhe: this._t("rxAtForaDetalhe"),
					porque: this._t("rxAtForaPorque") });
			}
			aPac.filter(function (t) { return t.Chave.charAt(0) === "$" || t.Chave.charAt(0) === "("; }).forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://document-text", titulo: that._t("rxAtLocalTitulo", [plural(num(t.Objetos), "rxQtdObjetoLocal")]),
					detalhe: that._t("rxAtLocalDetalhe"), tecnico: that._t("rxAtLocalTecnico", [t.Chave]),
					porque: that._t("rxAtLocalPorque") });
			});
			aRegra.filter(function (t) { return t.TipoTema === "GUI" && /sens/i.test(t.PorqueRisco || ""); }).forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://screen-split-one", titulo: limpo(t.PorqueRisco).replace(/\.$/, ""),
					detalhe: that._t("rxAtGuiDetalhe"), tecnico: limpo(t.Tema) + ".",
					porque: that._t("rxAtGuiPorque") });
			});
			var aSemCh = aOrd.filter(function (t) { return /chamado/i.test(t.PorqueRisco || "") && !limpo(t.TicketAchado); });
			if (aSemCh.length) {
				aAt.push({ cor: "amarelo", icone: "sap-icon://chain-link", titulo: plural(aSemCh.length, "rxQtdOrdemSemChamado"),
					detalhe: this._t("rxAtChamadoDetalhe"), tecnico: this._t("rxAtChamadoTecnico", [juntar(aSemCh.map(function (t) { return t.Chave; }))]),
					porque: this._t("rxAtChamadoPorque") });
			}
			aRegra.filter(function (t) { return t.TipoTema === "RAIOX"; }).forEach(function (t) {
				aAt.push({ cor: "laranja", icone: "sap-icon://inspection", titulo: raioxViu(t.Tema),
					detalhe: that._t("rxAtRaioxDetalhe"),
					porque: limpo(t.PorqueRisco) || that._t("rxAtRaioxPorque") });
			});
			m.setProperty("/atencao", aAt);

			// --- Os dias ---
			var aCom = [], aSem = [];
			aDias.forEach(function (d) {
				var aL = [];
				if ((d.leu || []).length) {
					aL.push({ tipo: "leu", icone: "sap-icon://table-view",
						texto: that._t("rxDiaLeu", [juntarMais(fNegs(d.leu.slice(0, 4)).map(minus), 4, d.leu.length - 4)]),
						tecnico: that._t("rxDiaLeuTecnico", [d.leu.map(fTab).join("; ")]) });
				}
				(d.ordens || []).forEach(function (o) {
					aL.push({ tipo: "mudou", icone: "sap-icon://edit", texto: o.objetos
						? that._t("rxDiaOrdemComObjetos", [o.ordem, o.texto, plural(o.objetos, "rxQtdObjeto")])
						: that._t("rxDiaOrdem", [o.ordem, o.texto]) });
				});
				if (d.atividade) {
					// A frase do Monitor ("09:00 a 12:00 · Canal: detalhe técnico"): fica só a janela e o canal
					var mA = /^(\d\d:\d\d) (?:a|to) (\d\d:\d\d) · ([^:]+)/.exec(d.atividade);
					aL.push({ tipo: "fez", icone: "sap-icon://activity-items", texto: mA
						? that._t("rxDiaTrabalhou", [mA[1], mA[2], mA[3].replace(/ e outros$/, "").toLowerCase()])
						: that._t("rxDiaTrabalhouSemHora") });
				}
				if (d.barradas) {
					// 9.1 (27/11/2026): pela categoria e sem a parede de texto. Os 3 motivos que mais barraram, com a
					// contagem, e o que pediu em até 4 categorias; a lista inteira fica na dica (o detalhe técnico)
					var mMotD = {}, aCatD = [], aTecB = [];
					(d.barr || []).forEach(function (b) {
						var k = motivoTexto(b.motivo) || semRegra(b.motivo);
						mMotD[k] = (mMotD[k] || 0) + 1;
						aTecB.push((b.alvo || b.ferramenta || "") + " (" + b.motivo + ")");
						var sC = b.alvo ? fNeg(b.alvo) : (ferramentaTexto(b.ferramenta) || (b.ferramenta ? that._t("rxFerForaDoAcesso") : ""));
						sC = minus(sC);
						if (sC && aCatD.indexOf(sC) < 0) { aCatD.push(sC); }
					});
					var aMotD = Object.keys(mMotD).sort(function (x, y) { return mMotD[y] - mMotD[x]; });
					var sMot = aMotD.slice(0, 3).map(function (k) { return minus(k) + " (" + nInt(mMotD[k]) + ")"; }).join("; ");
					if (aMotD.length > 3) { sMot = that._t("rxListaMais", [sMot, plural(aMotD.length - 3, "rxQtdMotivo")]); }
					aL.push({ tipo: "barrado", icone: "sap-icon://locked", texto: that._t("rxDiaBarrado", [plural(d.barradas, "rxQtdVez"), sMot]) +
						(aCatD.length ? " " + that._t("rxDiaPediu", [juntarMais(aCatD, 4, aCatD.length - 4)]) : ""),
						tecnico: aTecB.filter(function (x, i) { return aTecB.indexOf(x) === i; }).join("; ") });
				}
				if (d.fora) { aL.push({ tipo: "fora", icone: "sap-icon://history", texto: that._t("rxDiaFora", [plural(d.fora, "rxQtdChamada")]) }); }
				(d.casos || []).forEach(function (c) {
					var r = /(\d+) (?:regra|rule).*(?:gravidade|severity) (\S+)/.exec(c);
					var rr = /(?:regra\(s\)|rule\(s\)): ([^;]+);/.exec(c);
					aL.push({ tipo: "caso", icone: "sap-icon://inspection", texto: r
						? that._t("rxDiaCasoCom", [r[2].toLowerCase(), plural(+r[1], "rxQtdRegra")])
						: that._t("rxDiaCaso"), tecnico: rr ? that._t("rxDiaCasoRegras", [rr[1]]) : "" });
				});
				var dt = dataDe(d.dia);
				if (aL.length) {
					aCom.push({ diaNum: br(d.dia), diaSemana: dt ? diaSemana(dt) : "", linhas: aL });
				} else { aSem.push(br(d.dia)); }
			});
			m.setProperty("/dias", aCom);
			m.setProperty("/diasGrafico", aDias.slice().reverse().filter(function (d) { return num(d.chamadas) > 0; })
				.map(function (d) { return { rotulo: br(d.dia), permitidas: num(d.permitidas), barradas: num(d.barradas) }; }));
			m.setProperty("/diasNota", this._t("rxDiasNota") + (aSem.length ? " " + this._t("rxDiasSemRastro", [juntar(aSem)]) : ""));

			// --- Os temas como cartões ---
			var aTemas = aT.filter(function (t) { return t.Origem !== "ALERTA" && t.TipoTema !== "NADA"; }).map(function (t) {
				var aEv = mEv[t.Id] || [];
				var r = risco(t.RiscoNum), tt = TEMA[t.TipoTema];
				var c = { id: t.Id, cor: r[2], riscoTexto: that._t(r[0]), estado: r[1], icone: tt ? tt[1] : "sap-icon://document",
					tipoTexto: t.Origem === "IA" ? that._t("rxTemaIa") : (tt ? that._t(tt[0]) : t.TipoTema), nEv: aEv.length, ev: aEv, chips: [] };
				var aOrig = [];
				aEv.forEach(function (e) { var o = origemTexto(e.Origem); if (aOrig.indexOf(o) < 0) { aOrig.push(o); } });
				c.origens = juntar(aOrig.slice(0, 3)) || that._t("rxOrigemRegra");
				c.origensTexto = that._t("evidenciasDeOndeVeio", [c.origens]);
				c.botao = that._t("rxBotaoEvidencias", [plural(aEv.length, "rxQtdEvidencia")]);
				var fTipo = function (s) { return aEv.filter(function (e) { return e.Tipo === s; }); };
				switch (t.TipoTema) {
				case "ORDEM":
					c.titulo = that._t("rxTemaOrdemTitulo", [t.Chave, limpo(t.Tema)]);
					c.linha = that._t("rxTemaOrdemLinha", [plural(num(t.Objetos), "rxQtdObjetoCriado"), that.tiposObjeto(fTipo("OBJETO"), num(t.Objetos))]);
					c.chips = fTipo("PACOTE").map(function (e) { return { t: that._t("rxChipPacote", [limpo(e.Chave)]), s: "" }; });
					break;
				case "PACOTE":
					c.titulo = that._t("rxTemaPacoteTitulo", [t.Chave, limpo(t.Tema.replace(/^Trabalho no pacote [^:]*:?\s*/, ""))]);
					c.linha = that._t("rxTemaPacoteLinha", [plural(num(t.Objetos), "rxQtdObjetoEclipse")]);
					c.chips = fTipo("OBJETO").slice(0, 6).map(function (e) { return { t: limpo(e.Chave).split(" ").pop(), s: "" }; });
					break;
				case "DADOS":
					var aTb = fTipo("TABELA").sort(function (a, b) { return num(b.Vezes) - num(a.Vezes); });
					c.titulo = that._t("rxTemaDadosTitulo", [plural(aTb.length, "rxQtdTabela")]);
					c.linha = that._t("rxTemaDadosLinha", [juntar(aTb.slice(0, 3).map(function (e) {
						return that._t("rxTemaDadosItem", [minus(fNeg(limpo(e.Chave))), plural(num(e.Vezes), "rxQtdVez")]);
					}))]);
					c.chips = aTb.slice(0, 10).map(function (e) { return { t: fNeg(limpo(e.Chave)), c: fTab(limpo(e.Chave)), s: e.Sensivel === "X" || (mTab[limpo(e.Chave)] || {}).sensivel ? "sim" : "" }; });
					break;
				case "MCP":
					var aFer = {};
					fTipo("CHAMADA").forEach(function (e) {
						var f = limpo(e.Chave).split(" ")[0];
						var s = ferramentaTexto(f) || (f.charAt(0) === "(" ? that._t("rxFerConversa") : f);
						aFer[s] = (aFer[s] || 0) + num(e.Vezes);
					});
					c.titulo = that._t("rxTemaMcpTitulo", [plural(num(t.Chamadas), "rxQtdChamada")]);
					c.linha = that._t("rxTemaMcpLinha", [juntar(Object.keys(aFer).map(function (k) { return k + " (" + nInt(aFer[k]) + ")"; }))]);
					c.chips = [];
					break;
				case "GUI":
					c.titulo = that._t("rxTemaGuiTitulo");
					var rG = /^Transações no SAP GUI: (.*)$/.exec(limpo(t.Tema));
					c.linha = rG ? that._t("rxTemaGuiLinha", [rG[1]]) : limpo(t.Tema) + ".";
					c.chips = fTipo("TRANSACAO").slice(0, 8).map(function (e) { return { t: limpo(e.Chave), s: /SU01|SU10|PFCG|SM59|STRUST/.test(e.Chave) ? "sim" : "" }; });
					break;
				case "RAIOX":
					c.titulo = raioxViu(t.Tema);
					c.linha = that._t("rxTemaRaioxLinha", [juntar(fTipo("CASO").map(function (e) { return br(e.Chave); }))]);
					break;
				default:
					c.titulo = limpo(t.Tema);
					c.linha = limpo(t.Resumo);
				}
				return c;
			});
			m.setProperty("/temas", aTemas);
		},

		// ============ V2: O NORMAL DELA ============
		montarNormal: function (oN) {
			var that = this, m = this.m, o = {};
			["chamadas", "barradas", "tabelas", "objetos"].forEach(function (k) {
				if (!oN || !oN.ok) { o[k] = ""; return; }
				var x = oN[k] || {}, vN = dec(x.normal), vF = dec(x.foto);
				o[k] = oN.historico ? that._t("rxNormalComHistorico", [fmt(vN), fmt(vF)]) : that._t("rxNormalSoFoto", [fmt(vF)]);
			});
			// Sem histórico, o aviso aparece uma vez, acima dos números (Validação, 27/11/2026, item 1)
			o.nota = oN && oN.ok && !oN.historico ? this._t("rxNormalNota") : "";
			m.setProperty("/normal", o);
		},

		// ============ V2: O CAMINHO ============
		montarCaminho: function (oQ, oC) {
			var m = this.m, aC = (oC && oC.caminhos) || [];
			var aRows = aC.slice(0, 1).map(function (c) {
				// (this: o controller, pelo segundo argumento do map)
				var bSens = !!c.sensivel, bTudoBarrado = num(c.barradas) >= num(c.vezes);
				var sFer = ferramentaTexto(c.ferramenta) || this._t("rxFerPedir");
				var sAlvo = (c.alvo && this.fNeg ? this.fNeg(limpo(c.alvo)) : "") || limpo(c.alvoTexto) || this._t("rxCamTabelaSap");
				var sNome = limpo(c.pessoaNome);
				var sVezes = plural(num(c.vezes), "rxQtdVez");
				var aNos = [
					{ rotulo: this._t("rxCamPessoa"), icone: "sap-icon://person-placeholder", texto: sNome && sNome !== limpo(c.pessoa) + " " + limpo(c.pessoa) ? sNome : limpo(c.pessoa), cor: "" },
					{ rotulo: this._t("rxCamIa"), icone: "sap-icon://da-2", texto: limpo(c.iaNome) || limpo(c.ia) || this._t("rxCamSemIa"), cor: "" },
					{ rotulo: this._t("rxCamPediu"), icone: "sap-icon://table-view", texto: !num(c.barradas) ? this._t("rxCamPediuTexto", [sFer, sAlvo, sVezes])
						: (bTudoBarrado ? this._t("rxCamPediuTodasBarradas", [sFer, sAlvo, sVezes]) : this._t("rxCamPediuParteBarrada", [sFer, sAlvo, sVezes, nInt(num(c.barradas))])), cor: "" },
					{ rotulo: this._t("rxCamDado"), icone: limpo(c.catIcone) || "sap-icon://document", texto: limpo(c.catTitulo) || this._t("rxCamSemCategoria"),
						cor: bSens ? (bTudoBarrado ? "azul" : "laranja") : "", ultimo: true }
				];
				return { nos: aNos };
			}, this);
			m.setProperty("/caminhos", aRows);
			var nResto = Math.max(0, aC.length - 1);
			m.setProperty("/caminhoNota", aRows.length ? this._t("rxCamNota") +
				(nResto ? " " + this._t("rxCamNotaMais", [plural(nResto, "rxQtdCaminho")]) : "") : "");
		},

		// ============ V2: ANTERIOR E PRÓXIMO ============
		aoTentarDeNovo: function () { this.carregarQuem(this.m.getProperty("/selChave")); },
		aoReabrir: function () { var o = this.m.getProperty("/sel"); if (o) { this.abrir(o); } },
		aoVerIas: function () {
			if (sap.ushell && sap.ushell.Container) {
				sap.ushell.Container.getServiceAsync("CrossApplicationNavigation").then(function (oNav) {
					oNav.toExternal({ target: { semanticObject: "AigIasV2", action: "display" } });
				});
			}
		},
		aoAnterior: function () { this._andar(-1); },
		aoProximo: function () { this._andar(1); },
		_andar: function (d) {
			var a = this.m.getProperty("/quem") || [], k = this.m.getProperty("/selChave");
			var i = a.map(function (q) { return q.chave; }).indexOf(k) + d;
			if (i >= 0 && i < a.length) { this.abrir(a[i]); }
		},

		// ============ V2: FECHAR O CASO (a ação fechar do Caso, serviço ZUI_AIG_OBJETOS_O4) ============
		_fechar: function (oPar, sOk) {
			var that = this, m = this.m, sId = m.getProperty("/casoAberto"), oQ = m.getProperty("/sel");
			if (!sId) { return Promise.resolve(); }
			var oAcao = this._odModelo("obj").bindContext("/Caso(" + sId + ")/" + FECHAR_ACAO + "(...)", null, { $$groupId: "$direct" });
			Object.keys(oPar).forEach(function (k) { oAcao.setParameter(k, oPar[k]); });
			m.setProperty("/abrindo", true);
			return oAcao.execute().then(function () {
				MessageToast.show(sOk, { duration: 5000 });
				return that.carregarQuem(oQ.chave);
			}).catch(function (e) {
				m.setProperty("/abrindo", false);
				MessageBox.error(that._t("rxErroFechar", [that._odErro(e).message]));
			});
		},
		// I4 (27/11/2026): a decisão do caso, num botão só no topo
		aoDecidir: function (oEv) {
			var k = oEv.getParameter("item").getKey();
			if (k === "E") { this.aoEsperado(); } else if (k === "P") { this.aoPendencia(); } else { this.aoOutraClassificacao(oEv); }
		},
		aoEsperado: function () {
			this._classificar("E", this._t("rxDecEsperadoTitulo"), this._t("rxDecEsperadoDica"), this._t("rxDecEsperadoOk"));
		},
		// P8 (27/11/2026): as outras classificações do caso, pela mesma ação fechar do Caso (RAP): falso positivo, já tratado, escalado
		aoOutraClassificacao: function (oEv) {
			var k = oEv.getParameter("item").getKey();
			var s = { F: "rxDecFalso", T: "rxDecTratado", S: "rxDecEscalar" }[k];
			if (s) { this._classificar(k, this._t(s + "Titulo"), this._t(s + "Dica"), this._t(s + "Ok")); }
		},
		_classificar: function (sClass, sTitulo, sDica, sOk) {
			var that = this;
			var oNota = new TextArea({ width: "100%", rows: 3, placeholder: sDica });
			var oDlg = new Dialog({ title: sTitulo, contentWidth: "28rem",
				content: [new VBox({ items: [oNota] }).addStyleClass("sapUiSmallMargin")],
				beginButton: new Button({ text: this._t("rxDlgFecharCaso"), type: "Emphasized", press: function () {
					var sNota = limpo(oNota.getValue());
					if (!sNota) { oNota.setValueState("Error"); oNota.setValueStateText(that._t("rxDlgEscrevaMotivo")); return; }
					oDlg.close();
					that._fechar({ Classificacao: sClass, Nota: sNota.slice(0, 255) }, sOk);
				} }),
				endButton: new Button({ text: this._t("rxDlgCancelar"), press: function () { oDlg.close(); } }),
				afterClose: function () { oDlg.destroy(); } });
			this.getView().addDependent(oDlg);
			oDlg.open();
		},
		aoPendencia: function () {
			var that = this;
			var oDono = new Input({ width: "100%", placeholder: this._t("rxPendDonoDica") });
			var dPrazo = new Date(); dPrazo.setDate(dPrazo.getDate() + 7);
			// A data aparece no formato do idioma da sessão; o valor vai ao SAP sempre como yyyy-MM-dd
			var oPrazo = new DatePicker({ width: "100%", valueFormat: "yyyy-MM-dd", displayFormat: "medium", dateValue: dPrazo });
			var oNota = new TextArea({ width: "100%", rows: 3, placeholder: this._t("rxPendFazerDica") });
			var oDlg = new Dialog({ title: this._t("rxPendTitulo"), contentWidth: "28rem",
				content: [new VBox({ items: [new Label({ text: this._t("rxPendDono"), required: true }), oDono, new Label({ text: this._t("rxPendPrazo"), required: true }), oPrazo,
					new Label({ text: this._t("rxPendOQueFazer"), required: true }), oNota] }).addStyleClass("sapUiSmallMargin")],
				beginButton: new Button({ text: this._t("rxPendAbrir"), type: "Emphasized", press: function () {
					var sDono = limpo(oDono.getValue()).toUpperCase(), sPrazo = oPrazo.getValue(), sNota = limpo(oNota.getValue());
					if (!sDono || !sPrazo || !sNota) { MessageToast.show(that._t("rxPendPreencha")); return; }
					oDlg.close();
					that._fechar({ Classificacao: "P", Nota: sNota.slice(0, 255), Dono: sDono.slice(0, 12), Prazo: sPrazo },
						that._t("rxPendOk", [sDono]));
				} }),
				endButton: new Button({ text: this._t("rxDlgCancelar"), press: function () { oDlg.close(); } }),
				afterClose: function () { oDlg.destroy(); } });
			this.getView().addDependent(oDlg);
			oDlg.open();
		},

		tiposObjeto: function (aObj, nTotal) {
			var mT = {};
			aObj.forEach(function (e) { var k = limpo(e.Chave).split(" ")[0]; mT[k] = (mT[k] || 0) + 1; });
			var aK = Object.keys(mT).sort(function (a, b) { return mT[b] - mT[a]; });
			var aTxt = aK.slice(0, 4).map(function (k) { return plural(mT[k], "rxObj" + (TIPO_OBJ[k] || "Outro")); });
			var nResto = aK.slice(4).reduce(function (s, k) { return s + mT[k]; }, 0) + Math.max(0, (nTotal || 0) - aObj.length);
			if (nResto) { aTxt.push(plural(nResto, "rxObjOutro")); }
			return juntar(aTxt);
		},

		// ============ AS EVIDÊNCIAS DE UM TEMA ============
		aoEvidencias: function (oEv) {
			var that = this;
			var c = oEv.getSource().getBindingContext("d").getObject();
			var mTab = this.mTab || {};
			var aLinhas = c.ev.map(function (e) {
				var sCh = limpo(e.Chave), sDesc = limpo(e.Descricao);
				var sTit = sCh;
				if (e.Tipo === "OBJETO") {
					var p = sCh.split(" "), n = TIPO_OBJ[p[0]];
					sTit = p.slice(1).join(" ") + (n ? " · " + that._t("rxObj" + n + "Nome") : "");
				} else if (e.Tipo === "CHAMADA") {
					var f = sCh.split(" ");
					sTit = (ferramentaTexto(f[0]) || (f[0].charAt(0) === "(" ? that._t("rxFerConversa") : f[0])) + (f[1] ? ": " + f.slice(1).join(" ") : "");
					sDesc = sDesc.replace(/^barrada: (\w+)/, function (x, k) { return that._t("rxEvBarrada", [motivoTexto(k) || k]); });
				} else if (e.Tipo === "TABELA" && mTab[sCh] && mTab[sCh].texto) {
					sTit = sCh + " · " + mTab[sCh].texto;
				} else if (e.Tipo === "CASO") {
					sTit = that._t("rxEvDia", [br(sCh)]);
				}
				return { grupo: EV[e.Tipo] ? that._t(EV[e.Tipo]) : e.Tipo, titulo: sTit,
					descricao: (sDesc ? sDesc + " · " : "") + that._t("rxEvVeioDe", [origemTexto(e.Origem)]),
					info: num(e.Vezes) > 1 ? plural(num(e.Vezes), "rxQtdVez") : "", estado: e.Sensivel === "X" ? "Error" : "None" };
			});
			var oList = new List({ growing: true, growingThreshold: 60 });
			oList.setModel(new JSONModel({ l: aLinhas }));
			oList.bindItems({ path: "/l", sorter: new Sorter("grupo", false, true),
				template: new StandardListItem({ title: "{titulo}", description: "{descricao}", info: "{info}", infoState: "{estado}", wrapping: true }) });
			var oDlg = new Dialog({ title: c.titulo, contentWidth: "40rem", contentHeight: "70%", resizable: true, content: [oList],
				endButton: new Button({ text: this._t("rxDlgFechar"), press: function () { oDlg.close(); } }), afterClose: function () { oDlg.destroy(); } });
			this.getView().addDependent(oDlg);
			oDlg.open();
		},

		// ============ ATUALIZAR A INVESTIGAÇÃO ============
		aoAtualizar: function () {
			var that = this, m = this.m, oQ = m.getProperty("/sel");
			if (!oQ) { return; }
			m.setProperty("/atualizando", true);
			m.setProperty("/abrindo", true);
			MessageToast.show(this._t("rxAtualizando", [oQ.sujeito]), { duration: 6000 });
			this.api("atualizar?tipo=" + encodeURIComponent(oQ.tipo) + "&sujeito=" + encodeURIComponent(oQ.sujeito), true).then(function (j) {
				m.setProperty("/atualizando", false);
				MessageToast.show(that._t("rxAtualizado", [plural(num(j.temas), "rxQtdTema")]));
				return that.carregarQuem(oQ.chave);
			}).catch(function (e) {
				m.setProperty("/atualizando", false);
				m.setProperty("/abrindo", false);
				MessageBox.error(that._t("rxErroAtualizar", [e.message]));
			});
		}
	});
});

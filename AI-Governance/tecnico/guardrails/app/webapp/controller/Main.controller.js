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
	"sap/ui/core/Item",
	"sap/ui/layout/form/SimpleForm"
], function (Controller, JSONModel, Fragment, MessageBox, MessageToast, Dialog, Button, Label, Input, Select, DatePicker, Item, SimpleForm) {
	"use strict";

	// A regra em minúscula no meio da frase, mas o ID do catálogo único fica como é: "P06 senha, credencial..."
	function minRegra(s) {
		s = String(s || "");
		var m = /^([PLFE]\d\d) (.*)$/.exec(s);
		return m ? m[1] + " " + m[2].charAt(0).toLowerCase() + m[2].slice(1) : s.toLowerCase();
	}

	// IAs e agentes (AI Governance, 25/11/2026; era "Regras e agentes"). Duas abas:
	// - IAs conectadas: os clientes MCP de fora, cada um com o tipo, o dono, o usuário técnico (com o aviso quando é de
	//   pessoa ou compartilhado), a validade, o acesso resumido (o que pode, onde, quanto), o selo e "Investigar";
	//   "Conectar uma IA" é o assistente de cadastro e de como ligar o cliente MCP.
	// - Agentes do produto: os seis do ZAIG_AG_CAD, com o que falta para funcionar (hoje, a chave da IA) e o fluxo do
	//   Investigador. Esta tela não chama a IA.
	// As regras de governança saíram daqui (app Regras). O que era "política" de uma IA chama-se acesso, e é ajustado
	// na ficha da IA com o assistente de antes. Os números vêm prontos do /sap/bc/zaig/guardrails (ZCL_AIG_GR_API, o
	// dicionário único de TRES_APPS.md); o cadastro e as ações da IA vão pelo serviço da Central (RAP).

	var GRUPOS = [
		{ grupo: "Onde", pergunta: "Em que sistemas a IA pode entrar?" },
		{ grupo: "Quando", pergunta: "Em que horário?" },
		{ grupo: "Quem", pergunta: "Quem pode usar a porta?" },
		{ grupo: "O quê", pergunta: "Que ferramentas e que dados?" },
		{ grupo: "Quanto", pergunta: "Em que volume?" },
		{ grupo: "Dados protegidos", pergunta: "O que nunca chega à IA?" }
	];
	var EFEITO = {
		barra: { estado: "Error", cor: "vermelho", corIcone: "Negative", icone: "sap-icon://decline" },
		esconde: { estado: "Success", cor: "verde", corIcone: "Positive", icone: "sap-icon://hide" },
		corta: { estado: "Warning", cor: "amarelo", corIcone: "Critical", icone: "sap-icon://scissors" },
		avisa: { estado: "None", cor: "cinza", corIcone: "Neutral", icone: "sap-icon://message-information" }
	};
	var ICONE_POL = {
		BLOQUEADO: "sap-icon://locked", CONSULTA: "sap-icon://search", DESENVOLVEDOR: "sap-icon://source-code",
		INVESTIGADOR: "sap-icon://inspection", "SO-DEV": "sap-icon://lab"
	};
	var ICONE_FERR = {
		sap_ler_tabela: "sap-icon://table-view", sap_descrever_tabela: "sap-icon://detail-view",
		sap_ler_fonte: "sap-icon://source-code", sap_buscar_objeto: "sap-icon://search"
	};
	var RISCO = { A: "Error", M: "Warning", B: "Success" };
	var REGRAS_DO_PASSO = {
		onde: ["ONDE", "QUANDO"], oque: ["FERRAMENTA", "TABELA"], quanto: ["LINHAS", "HORA", "DIA"],
		protegido: ["CAMPOS", "CPF_M", "CPF_B"], salvar: ["AGENTE"]
	};
	var LINHAS_PADRAO = { sap_ler_tabela: 100, sap_descrever_tabela: 500, sap_ler_fonte: 2000, sap_buscar_objeto: 200 };
	var MASC_PADRAO = ["STCD*", "STCEG", "TELF*", "TELTX", "TELX1", "STRAS", "PSTLZ", "PFACH", "ADRNR", "SMTP_ADDR", "BANKN", "BANKL", "IBAN"];
	var TABELAS_DE_DADO = { sap_ler_tabela: 1, sap_descrever_tabela: 1 };
	var NS = "com.sap.gateway.srvd.zui_aig_central.v0001.";
	// Os tipos de cliente MCP do "Conectar uma IA" (o prefixo vai no código, e o tipo sai dele no cartão)
	var TIPOS = [
		{ id: "CLAUDE", titulo: "Claude Code", icone: "sap-icon://source-code", prefixo: "CLAUDE", exemplo: "Claude Code do time de ABAP",
			texto: "O assistente de programação da Anthropic, no terminal ou no editor de quem desenvolve." },
		{ id: "COPILOT", titulo: "Copilot", icone: "sap-icon://collaborate", prefixo: "COPILOT", exemplo: "Copilot do time de vendas",
			texto: "O GitHub Copilot no VS Code, ou um agente do Copilot Studio." },
		{ id: "ROBO", titulo: "Robô ou script", icone: "sap-icon://process", prefixo: "ROBO", exemplo: "Robô de conciliação",
			texto: "Um programa que chama a porta sozinho, sem uma pessoa conversando: um job, uma automação." },
		{ id: "OUTRO", titulo: "Outro cliente MCP", icone: "sap-icon://connected", prefixo: "", exemplo: "Assistente do time de compras",
			texto: "Qualquer outra IA que fale o protocolo MCP: ChatGPT, Joule, um agente próprio." }
	];

	function lista(s) {
		return (s || "").split(/[,;]/).map(function (x) { return x.trim().toUpperCase(); }).filter(Boolean);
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
	function iso(d) {
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	function deBr(s) {
		if (!s) { return null; }
		var p = s.split("/");
		return new Date(+p[2], +p[1] - 1, +p[0]);
	}
	function chave(s) {
		return "'" + String(s).replace(/'/g, "''") + "'";
	}
	function vezes(n) {
		return n + (n === 1 ? " vez" : " vezes");
	}

	return Controller.extend("aig.guardrails.controller.Main", {

		onInit: function () {
			this.oModel = new JSONModel({
				carregando: true, aba: "ias", abaConfig: "ferramentas", sistema: "", agora: "", numeros: {}, rodape: {}, frase: "",
				tiposIa: TIPOS, invest: { casos: [], fluxo: [] }, outros: [], semChave: false, faltaTitulo: "", faltaTexto: "", filtroTexto: "",
				politicas: [], ias: [], fora: [], ferramentas: [], agentes: [], modelos: [], regras: [], ajudas: [], config: { modos: [] },
				selRegra: "", selRegraNome: "", selRegraTexto: "", ia: {}, motivo: { regras: [], ultimas: [] }, w: {},
				atual: {}, revisao: {}, sim: { agenteId: "", ferramenta: "sap_ler_tabela", alvo: "", campos: "" }, simResp: {},
				assist: { pol: {}, sis: {}, ferr: [], masc: [], busca: [], teste: {}, resp: {}, agentes: [], ajuda: {}, rec: {}, porque: {} }
			});
			this.oModel.setSizeLimit(100000);
			this.getView().setModel(this.oModel, "v");
			this.sCentral = this.getOwnerComponent().getManifestEntry("/sap.app/dataSources/centralService/uri");
			this.carregar();
		},

		// ---------- o serviço do Guardrails ----------

		_url: function (sRota) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return "/sap/bc/zaig/guardrails/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
		},
		_get: function (sRota) {
			return fetch(this._url(sRota), { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(this._json);
		},
		_post: function (sRota, oCorpo) {
			return fetch(this._url(sRota), {
				method: "POST", credentials: "same-origin", body: JSON.stringify(oCorpo),
				headers: { Accept: "application/json", "Content-Type": "application/json", "X-Requested-With": "aig.guardrails" }
			}).then(this._json);
		},
		_json: function (r) {
			return r.json().catch(function () { return {}; }).then(function (j) {
				if (!r.ok) {
					throw new Error(j.mensagem || ("HTTP " + r.status));
				}
				return j;
			});
		},

		// ---------- o serviço da Central (RAP): o cadastro e as ações da IA ----------

		_central: function (sCaminho) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return this.sCentral + sCaminho + (sCliente ? (sCaminho.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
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

		_getCentral: function (sCaminho) {
			// O serviço RAP da Central pelo modelo OData V4 (a lista, ou a linha, como antes)
			return this._odLer(sCaminho);
		},

		// Escreve no serviço da Central e devolve o corpo, ou rejeita com o texto que o SAP deu
		// Escreve no serviço da Central e devolve o corpo, ou rejeita com o texto que o SAP deu (o modelo cuida do token)
		_enviar: function (sMetodo, sCaminho, oCorpo) {
			return this._odEnviar(sMetodo, sCaminho, oCorpo).then(function (r) { return r.dados; });
		},

		// ---------- carregar e arrumar ----------

		carregar: function () {
			var m = this.oModel;
			m.setProperty("/carregando", true);
			return this._get("resumo").then(function (d) {
				this._dados = d;
				var n = d.numeros || {};
				var aAg = d.agentes || [];
				this._fora = {};
				(d.fora || []).forEach(function (f) { this._fora[f.sujeito] = f; }.bind(this));
				var aPol = (d.politicas || []).map(this._arrumarPolitica.bind(this));
				aPol.sort(function (x, y) { return (y.nIas - x.nIas) || ((x.id === "BLOQUEADO") - (y.id === "BLOQUEADO")) || x.nome.localeCompare(y.nome); });
				m.setProperty("/sistema", d.sistema);
				m.setProperty("/agora", d.agora);
				m.setProperty("/numeros", n);
				var nOutros = (n.semAgente7 || 0) - (n.barradasLic7 || 0);
				var aAviso = aAg.filter(function (a) { return a.usuarioAviso; });
				var aPessoa = aAviso.filter(function (a) { return /pessoa/i.test(a.usuarioTipo); });
				var oUsu = {};
				aPessoa.forEach(function (a) { oUsu[a.usuario] = (oUsu[a.usuario] || 0) + 1; });
				m.setProperty("/rodape", {
					foraHoje: "de " + (n.iasAtivas || 0) + " IAs ativas",
					ias: "Chamadas das IAs cadastradas em 7 dias: " + (n.chamadasCad7 || 0) + " (+" + (n.semAgente7 || 0) + " sem agente: " +
						(n.barradasLic7 || 0) + " barradas pela falta de licença" + (nOutros > 0 ? " e " + nOutros + " de usuário sem cadastro" : "") +
						"). Clique no nome para ver a ficha; no selo vermelho, o motivo.",
					aviso: aAviso.length + (aAviso.length === 1 ? " IA usa" : " IAs usam") + " o usuário de uma pessoa ou um usuário compartilhado" +
						(Object.keys(oUsu).length ? ": " + Object.keys(oUsu).map(function (u) { return oUsu[u] + " com o " + u; }).join(", ") +
							(oUsu.RXTIEZZI ? " (as IAs de prova e o Investigador)" : "") : "") +
						". No log, não dá para separar o que a pessoa fez do que cada IA fez. Cada IA precisa de um usuário técnico só dela (regra P02)."
				});
				m.setProperty("/frase", this._frase(n, d.fora || []));
				m.setProperty("/politicas", aPol);
				m.setProperty("/agentes", aAg);
				this._ias = aAg.map(this._arrumarIa.bind(this));
				this._ias.sort(function (x, y) {
					return (y.hoje - x.hoje) || (y.fora7 - x.fora7) || ((y.estado === "A") - (x.estado === "A")) || (y.chamadas7 - x.chamadas7) || x.nome.localeCompare(y.nome);
				});
				this._arrumarProduto(d.produto || []);
				m.setProperty("/fora", (d.fora || []).filter(function (f) { return f.ultima.motivo !== "SEM_LICENCA"; }));
				m.setProperty("/ferramentas", (d.ferramentas || []).map(function (f) {
					f.icone = ICONE_FERR[f.ferramenta] || "sap-icon://wrench";
					f.riscoEstado = RISCO[f.risco] || "None";
					return f;
				}));
				m.setProperty("/modelos", d.modelos || []);
				m.setProperty("/funcoes", d.funcoes || []);
				m.setProperty("/regras", d.regras || []);
				m.setProperty("/ajudas", d.ajudas || []);
				m.setProperty("/config", d.config || { modos: [] });
				if (!m.getProperty("/sim/agenteId") && aAg.length) {
					var oTeste = aAg.filter(function (a) { return a.agenteId === "CLAUDE-CODE-TESTE"; })[0] || aAg[0];
					m.setProperty("/sim/agenteId", oTeste.agenteId);
				}
				// o filtro, o acesso aberto e a ficha aberta continuam, com os dados novos
				this._aplicarRealce();
				var sAtual = m.getProperty("/atual/id");
				if (sAtual) {
					var oNova = aPol.filter(function (p) { return p.id === sAtual; })[0];
					if (oNova) { m.setProperty("/atual", oNova); }
				}
				var sIa = m.getProperty("/ia/agenteId");
				if (sIa) { this._montarFicha(sIa); }
			}.bind(this)).catch(function (e) {
				MessageBox.error("Não consegui ler as IAs e os agentes: " + e.message);
			}).finally(function () {
				m.setProperty("/carregando", false);
			});
		},

		// A frase do estado, no topo
		_frase: function (n, aFora) {
			var nHoje = n.agentesForaHoje || 0;
			var sProd = " Dos " + (n.prodTotal || 0) + " agentes do produto, " + (n.prodProntos || 0) + " funcionando" +
				(n.prodFila ? ": " + n.prodFila + " casos esperando o Investigador." : ".");
			if (!nHoje) {
				return "Nenhuma IA passou de uma regra hoje. Nos últimos 7 dias foram " + (n.chamadas7 || 0) + " chamadas, " + (n.barradas7 || 0) + " barradas pela porta." + sProd;
			}
			var aCad = aFora.filter(function (f) { return f.agenteId && f.hoje > 0; });
			var f = aCad[0];
			var s = nHoje + (nHoje === 1 ? " IA passou de uma regra hoje" : " IAs passaram de uma regra hoje");
			if (f) {
				s += ". A que mais passou: " + f.nome + ", " + vezes(f.hoje) + " hoje" +
					((f.regras || [])[0] ? ", quase sempre por \"" + minRegra(f.regras[0].regra) + "\"" : "") + ".";
			}
			return s + " A porta barrou: nada saiu do SAP." + sProd;
		},

		// Os agentes do produto: o Investigador em destaque, com o fluxo; os outros em cartões
		_arrumarProduto: function (aProd) {
			var m = this.oModel;
			var EST = {
				PRONTO: { cor: "Success", icone: "sap-icon://sys-enter-2" },
				SEM_CHAVE: { cor: "Error", icone: "sap-icon://key" },
				DESLIGADO: { cor: "None", icone: "sap-icon://stop" },
				CONSTRUCAO: { cor: "Warning", icone: "sap-icon://wrench" }
			};
			aProd.forEach(function (p) {
				var e = EST[p.estado] || EST.CONSTRUCAO;
				p.estadoCor = e.cor;
				p.estadoIcone = e.icone;
			});
			var oInv = aProd.filter(function (p) { return p.agenteId === "INVESTIGADOR"; })[0] || {};
			if (oInv.agenteId) {
				var bChave = oInv.temChave;
				oInv.fluxo = [
					{ n: "1", icone: "sap-icon://flag", titulo: "O caso marcado",
						texto: "A parte determinística acha: o Raio-X (um caso grave, uma modificação em tabela standard) ou a porta MCP (uma IA barrada várias vezes, o uso acima do normal).",
						agora: oInv.naFila + " casos na fila agora", estado: oInv.naFila ? "ok" : "vazio" },
					{ n: "2", icone: "sap-icon://open-folder", titulo: "A leitura dos objetos",
						texto: "Ele abre o que o caso envolve: a ordem, o objeto, a tabela, o histórico do usuário, as chamadas da IA. Lê pela mesma porta, com o acesso dele, e cada leitura fica registrada.",
						agora: bChave ? "Pronto" : "Parado: falta a chave da IA", estado: bChave ? "ok" : "parado" },
					{ n: "3", icone: "sap-icon://comment", titulo: "O parecer humano",
						texto: "Escreve, em linguagem de gente: o que a pessoa ou a IA estava fazendo, se faz sentido para o trabalho dela, por que é estranho ou normal, e o que fazer.",
						agora: oInv.pareceres + " parecer(es) até hoje", estado: oInv.pareceres ? "ok" : "parado" },
					{ n: "4", icone: "sap-icon://attachment", titulo: "A evidência", ultimo: true,
						texto: "Cada fato do parecer vem com a linha de onde saiu (o registro da chamada, o log, o objeto). Quem lê pode conferir, e a pessoa diz se concorda.",
						agora: "Na Investigação, ao lado do caso", estado: oInv.pareceres ? "ok" : "parado" }
				];
			}
			m.setProperty("/invest", oInv);
			m.setProperty("/outros", aProd.filter(function (p) { return p.agenteId !== "INVESTIGADOR"; }));
			var bSemChave = aProd.some(function (p) { return !p.temChave; });
			var nConst = aProd.filter(function (p) { return p.estado === "CONSTRUCAO"; }).length;
			m.setProperty("/semChave", bSemChave);
			m.setProperty("/faltaTitulo", bSemChave ? "Falta a chave da IA: hoje nenhum agente do produto roda" :
				(nConst ? nConst + " agente(s) ainda em construção" : ""));
			m.setProperty("/faltaTexto", bSemChave ?
				"Os agentes conversam com uma IA (a Anthropic, ou o Generative AI Hub da SAP) para ler e escrever o parecer. Sem a chave dessa conta cadastrada no SAP, o motor roda de 5 em 5 minutos, vê a fila e espera: nada sai do SAP e nada é gasto. " +
				(oInv.naFila ? oInv.naFila + " casos já esperam o Investigador. " : "") +
				(nConst ? "Além disso, " + nConst + " dos " + aProd.length + " agentes ainda estão em construção (só o Investigador tem a classe pronta)." : "") :
				"Os agentes em construção ainda não rodam e não gastam nada.");
		},

		_arrumarPolitica: function (p) {
			p.icone = ICONE_POL[p.id] || "sap-icon://shield";
			p.tipoTexto = p.predefinido ? "Acesso do produto" : "Criado pela empresa";
			p.cor = (p.permissoes || []).length === 0 ? "cinza" : (p.barradas7 > 0 ? "amarelo" : "");
			p.corIcone = (p.permissoes || []).length === 0 ? "Neutral" : (p.barradas7 > 0 ? "Critical" : "Default");
			p.liberaChips = (p.libera || []).map(function (c) { return { texto: c.texto, icone: c.icone, estado: "Information" }; });
			if (!p.liberaChips.length) {
				p.liberaChips = [{ texto: "Nada: quarentena", icone: "sap-icon://locked", estado: "Error" }];
			}
			var aAg = p.agentes || [];
			p.nIas = aAg.length;
			var nPass = aAg.filter(function (a) { return a.fora7 > 0; }).length;
			p.passaramTexto = nPass ? (nPass === 1 ? "1 IA passou" : nPass + " IAs passaram") : "";
			p.passaramEstado = nPass ? "Error" : "None";
			if (p.chamadas7 > 0) {
				var nD = Math.round((p.chamadas7 - p.barradas7) * 100 / p.chamadas7);
				p.barraHtml = "<div class='aigBarra'><div class='d' style='width:" + nD + "%'></div><div class='f' style='width:" + (100 - nD) + "%'></div></div>";
				p.confTexto = "7 dias: " + nD + "% dentro · " + p.barradas7 + " barrada(s) de " + p.chamadas7 + " chamada(s) das IAs que a seguem";
			} else {
				p.barraHtml = "<div class='aigBarra'></div>";
				p.confTexto = "Sem uso nos últimos 7 dias";
			}
			// o porquê curto do cartão: a regra que mais pesa nesta política
			var aB = p.blocos || [];
			var oB = aB.filter(function (b) { return b.tipo === "NADA"; })[0] ||
				aB.filter(function (b) { return b.tipo === "TABELA" && b.frase !== "Qualquer tabela ou objeto."; })[0] ||
				aB.filter(function (b) { return b.tipo === "ONDE" && b.efeitoTipo === "barra"; })[0] || aB[0];
			p.porqueCurto = oB ? oB.porque : "";
			p.grupos = this._grupos(aB);
			return p;
		},

		// O cartão da IA: o tipo, o dono, o usuário, a validade, o acesso resumido e o selo
		_arrumarIa: function (a) {
			var o = Object.assign({}, a);
			o.politicaNome = a.politicaNome || a.perfilId;
			o.dono = a.dono || "sem dono";
			o.tipo = a.tipo || "Cliente MCP";
			o.tipoIcone = a.tipoIcone || "sap-icon://connected";
			var bAtiva = a.estado === "A";
			var f = (this._fora || {})[a.agenteId];
			o.seloMotivo = "";
			if (a.fora7 > 0) {
				o.seloTexto = "Passou de uma regra " + a.fora7 + "× em 7 dias";
				o.seloIcone = "sap-icon://error";
				o.seloEstado = "Error";
				o.seloAtivo = true;
				o.seloDica = "A porta barrou " + vezes(a.fora7) + " um pedido desta IA nos últimos 7 dias. Clique para ver o motivo.";
				o.cor = "vermelho";
				o.corIcone = "Negative";
				var r0 = f && (f.regras || [])[0];
				var u = f && f.ultima;
				if (r0) {
					o.seloMotivo = "Mais vezes: " + minRegra(r0.regra) + " (" + r0.n + "×)" +
						(u && u.quando ? ". A última em " + u.quando + (u.alvo ? ", ao pedir " + u.alvo : "") : "") + ".";
				}
			} else if (a.chamadas7 > 0) {
				o.seloTexto = "Dentro do combinado";
				o.seloIcone = "sap-icon://sys-enter-2";
				o.seloEstado = "Success";
				o.seloAtivo = false;
				o.seloDica = "Nos últimos 7 dias a porta não barrou nenhum pedido desta IA.";
				o.cor = "verde";
				o.corIcone = "Positive";
			} else {
				o.seloTexto = bAtiva ? "Sem uso em 7 dias" : "Suspensa";
				o.seloIcone = bAtiva ? "sap-icon://lateness" : "sap-icon://stop";
				o.seloEstado = bAtiva ? "None" : "Warning";
				o.seloAtivo = false;
				o.seloDica = bAtiva ? "Nenhuma chamada nos últimos 7 dias." : "Suspensa: a porta barra tudo o que ela pedir, até alguém reativar.";
				o.cor = "cinza";
				o.corIcone = "Neutral";
			}
			o.icone = o.tipoIcone;
			if (!bAtiva) {
				o.validadeTexto = a.estadoTxt + ": a porta barra tudo";
				o.validadeEstado = "Warning";
			} else if (!a.validoAte) {
				o.validadeTexto = "Sem validade";
				o.validadeEstado = "Warning";
			} else if (a.diasValidade < 0) {
				o.validadeTexto = "Venceu em " + a.validoAte;
				o.validadeEstado = "Error";
			} else {
				o.validadeTexto = "Válida até " + a.validoAte + " (" + a.diasValidade + " dias)";
				o.validadeEstado = a.diasValidade <= 30 ? "Warning" : "None";
			}
			o.usoTexto = "7 dias: " + a.chamadas7 + " chamada(s), " + a.barradas7 + " barrada(s)" + (a.hoje > 0 ? " · hoje passou de uma regra " + vezes(a.hoje) : "");
			var oPol = (this.oModel.getProperty("/politicas") || []).filter(function (p) { return p.id === a.perfilId; })[0] || {};
			Object.assign(o, this._acesso(oPol));
			o.acessoNome = oPol.nome || a.perfilId;
			o.realce = "";
			return o;
		},
		// O acesso resumido: o que pode, onde e quanto (as frases saem dos campos do acesso)
		_acesso: function (p) {
			var aPerm = p.permissoes || [];
			var fAlvos = function (s) {
				var a = lista(s);
				if (!a.length) { return "nada"; }
				if (a.length === 1 && a[0] === "*") { return "qualquer tabela ou objeto"; }
				return a.slice(0, 3).join(", ") + (a.length > 3 ? " e mais " + (a.length - 3) : "");
			};
			// 25/11: o acesso é por função (o que a IA faz sobre uma categoria de dado), nunca por lista de tabelas
			var sPode = p.funcoesTxt ? p.funcoesTxt : "nada: o acesso está em quarentena";
			void fAlvos;
			var aSis = lista(p.sistemas);
			var sOnde = (aSis.length ? "só " + aSis.join(" e ") : "qualquer sistema, inclusive a produção") +
				(p.horaDe || p.horaAte ? ", das " + p.horaDe + " às " + p.horaAte : ", a qualquer hora");
			var oLer = aPerm.filter(function (x) { return x.ferramenta === "sap_ler_tabela"; })[0];
			var sQuanto = (p.limiteDia > 0 ? "até " + p.limiteDia + " chamadas por dia" : "sem teto por dia") +
				(oLer ? ", " + (oLer.maxLinhas || 100) + " linhas por resposta" : "") +
				(p.cpfCnpj === "M" ? "; CPF e CNPJ escondidos" : (p.cpfCnpj === "B" ? "; CPF e CNPJ barram a resposta" : ""));
			return { acessoPode: sPode, acessoOnde: sOnde, acessoQuanto: sQuanto };
		},
		_grupos: function (aBlocos) {
			return GRUPOS.map(function (g) {
				var aB = aBlocos.filter(function (b) { return b.grupo === g.grupo; }).map(function (b) {
					var e = EFEITO[b.efeitoTipo] || EFEITO.avisa;
					b.estado = e.estado;
					b.cor = e.cor;
					b.corIcone = e.corIcone;
					b.efeitoIcone = e.icone;
					b.sensiveis = [];
					(b.areas || []).forEach(function (a) {
						(a.tabelas || []).forEach(function (t) {
							if (t.sensivel) { b.sensiveis.push(t.nome + " é sensível: " + t.sensivel); }
						});
					});
					return b;
				});
				return { grupo: g.grupo, pergunta: g.pergunta, blocos: aB };
			}).filter(function (g) { return g.blocos.length > 0; });
		},

		// ---------- navegação ----------

		_nav: function () { return this.byId("nav"); },
		// ---------- os filtros dos números do topo ----------

		// Destaca as IAs que passam no filtro (quem passou de uma regra hoje, ou quem tem o aviso do usuário)
		_aplicarRealce: function () {
			var m = this.oModel;
			var sFiltro = this._filtroIa || "";
			var fPassa = sFiltro === "hoje" ? function (o) { return o.hoje > 0; } :
				(sFiltro === "aviso" ? function (o) { return !!o.usuarioAviso; } : function () { return true; });
			var aIas = (this._ias || []).map(function (o) {
				o.realce = sFiltro ? (fPassa(o) ? "sim" : "nao") : "";
				return o;
			});
			if (sFiltro) {
				aIas = aIas.filter(function (o) { return o.realce === "sim"; }).concat(aIas.filter(function (o) { return o.realce !== "sim"; }));
			}
			m.setProperty("/ias", aIas);
			var nSim = aIas.filter(function (o) { return o.realce === "sim"; }).length;
			m.setProperty("/filtroTexto", !sFiltro ? "" : (sFiltro === "hoje"
				? (nSim ? "No começo, as " + nSim + " IAs que passaram de uma regra hoje. Clique no selo vermelho para ver o motivo." : "Nenhuma IA passou de uma regra hoje.")
				: "No começo, as " + nSim + " IAs que usam o usuário de uma pessoa ou um usuário compartilhado."));
		},
		onLimparFiltro: function () {
			this._filtroIa = "";
			this._aplicarRealce();
		},
		onTileIas: function () {
			this.oModel.setProperty("/aba", "ias");
			this.onLimparFiltro();
		},
		onTileFora: function () {
			this.oModel.setProperty("/aba", "ias");
			this._filtroIa = "hoje";
			this._aplicarRealce();
		},
		onTileAviso: function () {
			this.oModel.setProperty("/aba", "ias");
			this._filtroIa = "aviso";
			this._aplicarRealce();
		},
		onTileProduto: function () {
			this.oModel.setProperty("/aba", "agentes");
		},
		onAbrirConta: function () {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client") || "";
			window.open("/sap/bc/gui/sap/its/webgui?~transaction=*SA38%20RS38M-PROGRAMM=ZAIG_AG_CONTA" + (sCliente ? "&sap-client=" + sCliente : ""), "_blank");
		},
		onAbrirInvestigacao: function () {
			this._cruzar("AigInvestigacao", "display");
		},

		// ---------- a ficha da IA e o motivo ----------

		_montarFicha: function (sId) {
			var m = this.oModel;
			var o = (this._ias || []).filter(function (x) { return x.agenteId === sId; })[0];
			if (!o) { return false; }
			var oPol = (m.getProperty("/politicas") || []).filter(function (p) { return p.id === o.perfilId; })[0] || {};
			var f = Object.assign({}, o, {
				politicaDescricao: oPol.descricao || "",
				acessoDividido: (oPol.agentes || []).length > 1 ? "Este acesso é de " + oPol.agentes.length + " IAs: " +
					oPol.agentes.map(function (a) { return a.nome; }).join(", ") + ". Ajustar muda para todas." : "",
				validadeGrande: o.estado !== "A" ? o.estadoTxt : (!o.validoAte ? "sem data" : (o.diasValidade < 0 ? "vencida" : o.diasValidade + " dias")),
				entradasTexto: o.entradasFora7 ? "E mais " + o.entradasFora7 + " entrada(s) por fora da porta (RFC, ADT ou OData direto com o usuário dela), vistas pelo Raio-X." : ""
			});
			m.setProperty("/ia", f);
			m.setProperty("/motivo", this._motivo(o, oPol));
			return true;
		},
		_motivo: function (o, oPol) {
			var f = (this._fora || {})[o.agenteId];
			if (!f || !o.fora7) {
				return { titulo: o.nome, frase: "", regras: [], ultimas: [], dono: o.dono, politicaNome: oPol.nome || o.perfilId, entradas: "" };
			}
			var r0 = (f.regras || [])[0] || {};
			var u = f.ultima || {};
			return {
				titulo: o.nome + ": por que passou de uma regra",
				frase: o.nome + " pediu " + vezes(f.violacoes) + " o que o acesso " + (oPol.nome || o.perfilId) + " ou as regras de governança não deixam, nos últimos 7 dias" +
					(f.hoje ? " (" + f.hoje + " hoje)" : "") + ". A última foi em " + u.quando + ": " + minRegra(u.regra) +
					(u.alvo ? ", ao pedir " + u.alvo : "") + ". O mais frequente: " + minRegra(r0.regra) + " (" + vezes(r0.n || 0) + ").",
				regras: f.regras || [],
				ultimas: (f.ultimas || []).map(function (v) {
					return { quando: v.quando, regra: v.regra, pediu: v.ferramenta + (v.alvo ? " · " + v.alvo : ""), texto: v.texto, porque: v.porque };
				}),
				dono: o.dono, politicaNome: oPol.nome || o.perfilId,
				entradas: o.entradasFora7 ? "Fora da porta: " + o.entradasFora7 + " entrada(s) com o usuário desta IA por RFC, ADT ou OData direto nos últimos 7 dias. A Investigação mostra o que foi feito." : ""
			};
		},
		onIa: function (oEvent) {
			// o toque no selo já abriu o motivo: não abre a ficha por baixo
			if (this._seloEm && Date.now() - this._seloEm < 600) { return; }
			var o = oEvent.getSource().getBindingContext("v").getObject();
			this._abrirFicha(o.agenteId);
		},
		_abrirFicha: function (sId) {
			if (this._montarFicha(sId)) {
				this._nav().to(this.byId("pIa"));
				this.byId("pIa").scrollTo(0, 0);
			}
		},
		onSelo: function (oEvent) {
			this._seloEm = Date.now();
			var o = oEvent.getSource().getBindingContext("v").getObject();
			if (!o.fora7) { return; }
			this._montarFicha(o.agenteId);
			var that = this;
			var p = this._oMotivo ? Promise.resolve(this._oMotivo) : Fragment.load({ id: this.getView().getId(), name: "aig.guardrails.view.MotivoDialogo", controller: this })
				.then(function (d) { that._oMotivo = d; that.getView().addDependent(d); return d; });
			p.then(function (d) { d.open(); });
		},
		onMotivoFechar: function () {
			this.byId("dlgMotivo").close();
		},
		onMotivoFicha: function () {
			this.byId("dlgMotivo").close();
			this._abrirFicha(this.oModel.getProperty("/ia/agenteId"));
		},
		onAjustarRegra: function () {
			var m = this.oModel;
			if (this._oMotivo && this._oMotivo.isOpen()) { this._oMotivo.close(); }
			var sPol = m.getProperty("/ia/perfilId");
			var oPol = (m.getProperty("/politicas") || []).filter(function (p) { return p.id === sPol; })[0];
			if (!oPol) { return; }
			m.setProperty("/atual", oPol);
			this._abrirAssistente(oPol, m.getProperty("/ia/agenteId"));
		},
		onFalarDono: function () {
			var m = this.oModel, o = m.getProperty("/ia"), mo = m.getProperty("/motivo");
			var u = (mo.ultimas || [])[0] || {};
			var s = "Olá, " + o.dono + ". A IA \"" + o.nome + "\" (" + o.agenteId + "), que está no seu nome, pediu " + vezes(o.fora7) +
				" o que o acesso \"" + mo.politicaNome + "\" ou as regras de governança não deixam, nos últimos 7 dias. A última foi em " + u.quando + ": " + minRegra(u.regra) +
				(u.pediu ? " (" + u.pediu + ")" : "") + ". A porta barrou e nada saiu do SAP. Esses pedidos fazem parte do trabalho dela? " +
				"Se sim, ajustamos o acesso; se não, vamos olhar o que ela está fazendo.";
			if (navigator.clipboard) {
				navigator.clipboard.writeText(s).then(function () {
					MessageToast.show("Mensagem copiada: cole no e-mail ou no chat do dono.");
				}, function () {
					MessageBox.information(s, { title: "A mensagem ao dono" });
				});
			} else {
				MessageBox.information(s, { title: "A mensagem ao dono" });
			}
		},
		onAjustarAcesso: function () {
			var m = this.oModel, sPol = m.getProperty("/ia/perfilId");
			var oPol = (m.getProperty("/politicas") || []).filter(function (p) { return p.id === sPol; })[0];
			if (!oPol) { return; }
			m.setProperty("/atual", oPol);
			this._abrirAssistente(oPol, m.getProperty("/ia/agenteId"));
		},
		onInvestigarIa: function () {
			this._cruzar("AigInvestigacao", "display", { sujeito: this.oModel.getProperty("/ia/agenteId") });
		},
		onAbrirRegraDaIa: function () {
			var m = this.oModel, sPol = m.getProperty("/ia/perfilId");
			var oPol = (m.getProperty("/politicas") || []).filter(function (p) { return p.id === sPol; })[0];
			if (oPol) { this._abrirPolitica(oPol); }
		},

		// As ações da IA vão pelo serviço da Central (RAP): o draft, as validações e as ações moram no SAP
		_depoisIa: function (sTexto) {
			MessageToast.show(sTexto);
			return this.carregar();
		},
		onSuspender: function () {
			var that = this, o = this.oModel.getProperty("/ia");
			MessageBox.confirm("Suspender " + o.nome + "? A porta passa a barrar tudo o que ela pedir, até alguém reativar.", {
				title: "Suspender a IA",
				onClose: function (sAcao) {
					if (sAcao !== MessageBox.Action.OK) { return; }
					that.oModel.setProperty("/fichaOcupada", true);
					that._enviar("POST", "Agentes(AgenteId=" + chave(o.agenteId) + ",IsActiveEntity=true)/" + NS + "suspender", {})
						.then(function () { return that._depoisIa(o.nome + " suspensa."); })
						.catch(function (e) { MessageBox.error(e.message); })
						.finally(function () { that.oModel.setProperty("/fichaOcupada", false); });
				}
			});
		},
		onReativar: function () {
			var that = this, o = this.oModel.getProperty("/ia");
			this.oModel.setProperty("/fichaOcupada", true);
			this._enviar("POST", "Agentes(AgenteId=" + chave(o.agenteId) + ",IsActiveEntity=true)/" + NS + "reativar", {})
				.then(function () { return that._depoisIa(o.nome + " reativada."); })
				.catch(function (e) { MessageBox.error(e.message); })
				.finally(function () { that.oModel.setProperty("/fichaOcupada", false); });
		},
		// Editar = o draft do RAP: Edit, a mudança no rascunho e o Activate (que roda as validações)
		onEditarIa: function () {
			var that = this;
			var f = this.oModel.getProperty("/ia");
			var oNome = new Input({ value: f.nome });
			var oDono = new Input({ value: f.dono === "sem dono" ? "" : f.dono });
			var oPol = new Select({ width: "100%", selectedKey: f.perfilId,
				items: this.oModel.getProperty("/politicas").map(function (p) { return new Item({ key: p.id, text: p.nome }); }) });
			var oVal = new DatePicker({ dateValue: deBr(f.validoAte), displayFormat: "dd/MM/yyyy" });
			var oDlg = new Dialog({
				title: "Editar " + f.nome, contentWidth: "28rem",
				content: [new SimpleForm({ editable: true, layout: "ResponsiveGridLayout", content: [
					new Label({ text: "Nome", required: true }), oNome,
					new Label({ text: "Dono" }), oDono,
					new Label({ text: "Acesso", required: true }), oPol,
					new Label({ text: "Válida até" }), oVal,
					new Button({ text: "Renovar por 90 dias", type: "Transparent", press: function () { oVal.setDateValue(mais(hoje(), 90)); } })
				] })],
				beginButton: new Button({ text: "Gravar", type: "Emphasized", press: function () {
					var sChaveR = "Agentes(AgenteId=" + chave(f.agenteId) + ",IsActiveEntity=false)";
					oDlg.setBusy(true);
					that._enviar("POST", "Agentes(AgenteId=" + chave(f.agenteId) + ",IsActiveEntity=true)/" + NS + "Edit", { PreserveChanges: true })
						.then(function () {
							return that._enviar("PATCH", sChaveR, { Nome: oNome.getValue(), Dono: oDono.getValue(), PerfilId: oPol.getSelectedKey(),
								ValidoAte: oVal.getDateValue() ? iso(oVal.getDateValue()) : null });
						})
						.then(function () { return that._enviar("POST", sChaveR + "/" + NS + "Activate", {}); })
						.then(function () { oDlg.close(); return that._depoisIa(f.nome + " gravada."); })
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

		// ---------- "Conectar uma IA": o assistente de cadastro e de como ligar o cliente MCP ----------

		onNovaIa: function () {
			var that = this;
			this._usu = null;
			this.oModel.setProperty("/w", {
				tipo: "", tipoTitulo: "", Nome: "", AgenteId: "", Dono: "", Usuario: "", PerfilId: "CONSULTA", ValidoAte: mais(hoje(), 90), idLivre: true,
				Endereco: this._sEndereco || "", McpJson: "", resumo: [], passos: [], podeGravar: false, ocupado: false, politicaFrases: [],
				exemploNome: "Ex.: Copilot do time de vendas", arquivoNome: "O arquivo",
				fimDoAno: new Date(hoje().getFullYear(), 11, 31)
			});
			var pEnd = this._sEndereco ? Promise.resolve() : this._getCentral("Agentes?$filter=IsActiveEntity eq true&$select=AgenteId,Endereco&$top=1")
				.then(function (a) { that._sEndereco = ((a || [])[0] || {}).Endereco || ""; that.oModel.setProperty("/w/Endereco", that._sEndereco); })
				.catch(function () { return null; });
			var p = this._oNovaIa ? Promise.resolve(this._oNovaIa) : Fragment.load({ id: this.getView().getId(), name: "aig.guardrails.view.NovaIa", controller: this })
				.then(function (o) { that._oNovaIa = o; that.getView().addDependent(o); return o; });
			Promise.all([p, pEnd]).then(function (a) {
				that.byId("agWiz").discardProgress(that.byId("agTipo"));
				that._conferir();
				a[0].open();
			});
		},
		onNovaIaFechada: function () {
			var oWiz = this.byId("agWiz");
			if (oWiz) { oWiz.discardProgress(this.byId("agTipo")); }
		},
		onWizCancelar: function () {
			this.byId("agDlg").close();
		},
		onWizTipo: function (oEvent) {
			var t = oEvent.getSource().getBindingContext("v").getObject();
			var m = this.oModel;
			m.setProperty("/w/tipo", t.id);
			m.setProperty("/w/tipoTitulo", t.titulo);
			m.setProperty("/w/exemploNome", "Ex.: " + t.exemplo);
			this._conferir();
		},
		onWizConferir: function () {
			this._conferir();
		},
		onWizIdMuda: function () {
			this.oModel.setProperty("/w/_idManual", true);
			this._conferir();
		},
		onWizValidade: function (oEvent) {
			var s = oEvent.getSource().data("dias");
			this.oModel.setProperty("/w/ValidoAte", s === "ano" ? this.oModel.getProperty("/w/fimDoAno") : mais(hoje(), +s));
			this._conferir();
		},
		// O usuário é conferido no SAP (existe? é de pessoa? já é de outra IA?), um pouco depois de parar de digitar
		onWizUsuario: function () {
			var that = this;
			this._usu = null;
			this._conferir();
			clearTimeout(this._tUsu);
			this._tUsu = setTimeout(function () { that.onWizConferirUsuario(); }, 450);
		},
		onWizConferirUsuario: function () {
			var that = this, sU = (this.oModel.getProperty("/w/Usuario") || "").trim().toUpperCase();
			if (!sU) { return; }
			this._get("usuario?u=" + encodeURIComponent(sU)).then(function (r) {
				if ((that.oModel.getProperty("/w/Usuario") || "").trim().toUpperCase() !== r.usuario) { return; }
				that._usu = r;
				that._conferir();
			}).catch(function (e) { MessageToast.show("Não consegui conferir o usuário: " + e.message); });
		},
		onWizCopiar: function () {
			var s = this.oModel.getProperty("/w/McpJson");
			if (navigator.clipboard) {
				navigator.clipboard.writeText(s).then(function () { MessageToast.show("Copiado."); },
					function () { MessageToast.show("Não consegui copiar: selecione o texto e copie."); });
			}
		},
		// Como ligar, para cada tipo de cliente MCP: os passos e o arquivo
		_comoLigar: function (sTipo, sUsuario) {
			var sUrl = this._sEndereco || "<o endereço da porta>";
			var sAuth = "\"Authorization\": \"Basic <base64 de " + (sUsuario || "USUARIO") + ":senha>\"";
			var sServ = "\"sap-ai-governance\": {\n      \"type\": \"http\",\n      \"url\": \"" + sUrl + "\",\n      \"headers\": { " + sAuth + " }\n    }";
			switch (sTipo) {
			case "CLAUDE":
				return { arquivo: "O arquivo .mcp.json (na pasta do projeto)", json: "{\n  \"mcpServers\": {\n    " + sServ + "\n  }\n}", passos: [
					"Na pasta do projeto, crie o arquivo .mcp.json com o conteúdo abaixo.",
					"Troque o <base64 de ...> pelo usuário e a senha do usuário técnico, em base64 (a senha fica só na máquina do dono).",
					"Abra o Claude Code na pasta e aprove o servidor sap-ai-governance quando ele perguntar (ou em /mcp)."] };
			case "COPILOT":
				return { arquivo: "O arquivo .vscode/mcp.json", json: "{\n  \"servers\": {\n    " + sServ + "\n  }\n}", passos: [
					"No VS Code, crie o arquivo .vscode/mcp.json com o conteúdo abaixo.",
					"Troque o <base64 de ...> pelo usuário e a senha do usuário técnico, em base64.",
					"No chat do Copilot, modo Agente, ligue o servidor sap-ai-governance na lista de ferramentas."] };
			case "ROBO":
				return { arquivo: "A chamada (exemplo com curl)", json: "curl -X POST \"" + sUrl + "\" \\\n  -u " + (sUsuario || "USUARIO") + ":<senha> \\\n" +
					"  -H \"Content-Type: application/json\" \\\n  -d '{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"tools/list\"}'", passos: [
					"O robô fala com a porta por HTTP POST, em JSON-RPC 2.0 (o protocolo MCP): tools/list para ver as ferramentas, tools/call para usar.",
					"A autenticação é a básica, com o usuário técnico do robô. Guarde a senha no cofre do robô, nunca no código.",
					"Teste com o exemplo abaixo: a resposta lista só as ferramentas que o acesso libera."] };
			default:
				return { arquivo: "A configuração do servidor MCP", json: "{\n  \"mcpServers\": {\n    " + sServ + "\n  }\n}", passos: [
					"No cliente de IA, adicione um servidor MCP remoto (HTTP) com o endereço abaixo.",
					"Autenticação básica, com o usuário técnico desta IA. A senha fica no cliente, na máquina do dono.",
					"Se o cliente aceita um arquivo de configuração, use o modelo abaixo."] };
			}
		},
		// Confere cada passo e monta a revisão (o SAP confere de novo ao gravar)
		_conferir: function () {
			var m = this.oModel;
			var w = m.getProperty("/w");
			var aAg = m.getProperty("/agentes") || [];
			var oTipo = TIPOS.filter(function (t) { return t.id === w.tipo; })[0];
			if (w.Nome && !w._idManual) {
				var sBase = this._codigoDoNome(w.Nome);
				if (oTipo && oTipo.prefixo && sBase.indexOf(oTipo.prefixo) !== 0) { sBase = (oTipo.prefixo + "-" + sBase); }
				m.setProperty("/w/AgenteId", sBase.slice(0, 20).replace(/-$/, ""));
			}
			w = m.getProperty("/w");
			var sId = (w.AgenteId || "").toUpperCase();
			if (w.AgenteId !== sId) { m.setProperty("/w/AgenteId", sId); }
			var sUsu = (w.Usuario || "").toUpperCase();
			if (w.Usuario !== sUsu) { m.setProperty("/w/Usuario", sUsu); }
			var u = this._usu && this._usu.usuario === sUsu ? this._usu : null;
			m.setProperty("/w/usuarioAviso", !sUsu ? "" : (u ? u.aviso : "Conferindo o usuário " + sUsu + " no SAP..."));
			m.setProperty("/w/usuarioAvisoTipo", u ? u.nivel : "Information");
			var bIdLivre = !aAg.some(function (a) { return a.agenteId === sId; });
			m.setProperty("/w/idLivre", bIdLivre);
			var oPol = (m.getProperty("/politicas") || []).filter(function (x) { return x.id === w.PerfilId; })[0];
			m.setProperty("/w/politicaFrases", oPol ? oPol.frases || [] : []);
			m.setProperty("/w/okTipo", !!oTipo);
			m.setProperty("/w/okDono", !!(w.Nome && sId && w.Dono && bIdLivre && /^[A-Z0-9_-]{2,20}$/.test(sId)));
			// de pessoa passa, com o aviso (a P02 alerta, não barra); inexistente ou de outra IA não passa
			m.setProperty("/w/okUsuario", !!(u && u.existe && !(u.ias || []).length));
			m.setProperty("/w/okPolitica", !!oPol);
			m.setProperty("/w/okValidade", !!(w.ValidoAte && w.ValidoAte >= hoje()));
			var c = this._comoLigar(w.tipo, sUsu);
			m.setProperty("/w/McpJson", c.json);
			m.setProperty("/w/arquivoNome", c.arquivo);
			m.setProperty("/w/passos", c.passos.map(function (s, i) { return { n: String(i + 1), texto: s }; }));
			m.setProperty("/w/resumo", [
				{ rotulo: "IA", valor: (w.Nome || "") + " (" + sId + ")" },
				{ rotulo: "Tipo", valor: oTipo ? oTipo.titulo : "" },
				{ rotulo: "Dono", valor: w.Dono },
				{ rotulo: "Usuário SAP técnico", valor: sUsu + (u ? " · " + u.tipoTxt : "") },
				{ rotulo: "Acesso", valor: oPol ? oPol.nome : w.PerfilId },
				{ rotulo: "Válida até", valor: w.ValidoAte ? iso(w.ValidoAte).split("-").reverse().join("/") : "" },
				{ rotulo: "Conexão", valor: "a porta MCP em " + (this._sEndereco || "este SAP") }
			]);
			var aOk = ["okTipo", "okDono", "okUsuario", "okPolitica", "okValidade"];
			m.setProperty("/w/podeGravar", aOk.every(function (k) { return m.getProperty("/w/" + k); }));
			var that = this;
			["agTipo", "agDono", "agUsuario", "agRegra", "agValidade"].forEach(function (s, i) {
				var oPasso = that.byId(s);
				if (oPasso) { oPasso.setValidated(!!m.getProperty("/w/" + aOk[i])); }
			});
		},
		onWizGravar: function () {
			var that = this;
			var w = this.oModel.getProperty("/w");
			if (!w.podeGravar) { return; }
			var sChaveR = "Agentes(AgenteId=" + chave(w.AgenteId) + ",IsActiveEntity=false)";
			this.oModel.setProperty("/w/ocupado", true);
			this._enviar("POST", "Agentes", {
				AgenteId: w.AgenteId, Nome: w.Nome, Dono: w.Dono, Usuario: (w.Usuario || "").toUpperCase(),
				PerfilId: w.PerfilId, ValidoAte: iso(w.ValidoAte)
			}).then(function () {
				return that._enviar("POST", sChaveR + "/" + NS + "Activate", {});
			}).catch(function (e) {
				// O SAP recusou (a validação): o rascunho é descartado e a mensagem volta para a tela
				return that._enviar("DELETE", sChaveR).catch(function () { return null; }).then(function () { throw e; });
			}).then(function () {
				that.byId("agDlg").close();
				MessageToast.show(w.Nome + " conectada, com o acesso " + w.PerfilId + ".");
				return that.carregar().then(function () { that._abrirFicha(w.AgenteId); });
			}).catch(function (e) {
				MessageBox.error("O SAP não gravou: " + e.message);
			}).finally(function () {
				that.oModel.setProperty("/w/ocupado", false);
			});
		},
		// Desconectar: apaga o cadastro da IA (o registro das chamadas dela continua)
		onDesconectar: function () {
			var that = this, o = this.oModel.getProperty("/ia");
			MessageBox.confirm("Desconectar " + o.nome + "? O cadastro some e a porta passa a barrar o usuário " + o.usuario +
				". O registro das chamadas dela continua.", {
				title: "Desconectar a IA",
				onClose: function (sAcao) {
					if (sAcao !== MessageBox.Action.OK) { return; }
					that.oModel.setProperty("/fichaOcupada", true);
					that._enviar("DELETE", "Agentes(AgenteId=" + chave(o.agenteId) + ",IsActiveEntity=true)")
						.then(function () {
							that.oModel.setProperty("/ia", {});
							that.onVoltar();
							return that._depoisIa(o.nome + " desconectada.");
						})
						.catch(function (e) { MessageBox.error(e.message); })
						.finally(function () { that.oModel.setProperty("/fichaOcupada", false); });
				}
			});
		},

		// ---------- configuração e apagar uma regra ----------

		onConfig: function () {
			this._nav().to(this.byId("pConfig"));
		},
		onApagarRegra: function () {
			var that = this, p = this.oModel.getProperty("/atual");
			MessageBox.confirm("Apagar o acesso " + p.nome + "? Ele some do SAP; só se apaga acesso criado pela empresa e sem nenhuma IA ligada.", {
				title: "Apagar o acesso",
				onClose: function (sAcao) {
					if (sAcao !== MessageBox.Action.OK) { return; }
					that._post("apagar", { id: p.id }).then(function (r) {
						if (!r.ok) { MessageBox.error(r.mensagem); return; }
						MessageToast.show(r.mensagem);
						that.oModel.setProperty("/atual", {});
						that.onVoltar();
						return that.carregar();
					}).catch(function (e) { MessageBox.error(e.message); });
				}
			});
		},
		_abrirPolitica: function (p) {
			this.oModel.setProperty("/atual", p);
			this._nav().to(this.byId("pPolitica"));
			this.byId("pPolitica").scrollTo(0, 0);
		},
		onVoltar: function () {
			this._nav().to(this.byId("pInicio"));
		},
		_cruzar: function (sObjeto, sAcao, oParams) {
			var sHash = "#" + sObjeto + "-" + sAcao + (oParams ? "?" + new URLSearchParams(oParams).toString() : "");
			if (sap.ushell && sap.ushell.Container) {
				sap.ushell.Container.getServiceAsync("CrossApplicationNavigation").then(function (s) {
					s.toExternal({ target: { semanticObject: sObjeto, action: sAcao }, params: oParams || {} });
				});
			} else {
				window.open(window.location.pathname.replace(/[^/]*$/, "") + sHash, "_blank");
			}
		},
		onMonitor: function () { this._cruzar("AigMonitor", "analyze"); },
		onVisao: function () { this._cruzar("AigVisao", "display"); },
		onInvestigar: function (oEvent) {
			var f = oEvent.getSource().getBindingContext("v").getObject();
			this._cruzar("AigInvestigacao", "display", { sujeito: f.agenteId || f.usuario || f.sujeito });
		},

		// ---------- o simulador ----------

		onExemplo: function (oEvent) {
			this.oModel.setProperty("/sim/alvo", oEvent.getSource().data("alvo"));
			this.oModel.setProperty("/sim/ferramenta", "sap_ler_tabela");
			this.onSimular();
		},
		onSimular: function () {
			var m = this.oModel, s = m.getProperty("/sim");
			if (!s.alvo) {
				MessageToast.show("Diga a tabela ou o objeto que o agente pediria.");
				return;
			}
			var oAg = m.getProperty("/agentes").filter(function (a) { return a.agenteId === s.agenteId; })[0] || {};
			m.setProperty("/carregando", true);
			this._post("simular", { agenteId: s.agenteId, ferramenta: s.ferramenta, alvo: s.alvo, campos: s.campos }).then(function (r) {
				r.agenteNome = (oAg.nome || s.agenteId) + " · acesso " + (oAg.politicaNome || oAg.perfilId || "") + " · " + s.ferramenta + " em " + s.alvo.toUpperCase();
				m.setProperty("/simResp", r);
			}).catch(function (e) {
				MessageBox.error(e.message);
			}).finally(function () { m.setProperty("/carregando", false); });
		},
		onTestarAtual: function () {
			var m = this.oModel, p = m.getProperty("/atual");
			var oAg = (p.agentes || [])[0];
			if (oAg) {
				m.setProperty("/sim/agenteId", oAg.agenteId);
			}
			m.setProperty("/abaConfig", "simulador");
			this._nav().to(this.byId("pConfig"));
			if (!oAg) {
				MessageToast.show("Nenhuma IA tem este acesso: o teste usa uma IA. Para o acesso sem IA, use o teste do assistente (Editar no assistente).");
			}
		},

		// ---------- ferramentas e bloqueio ----------

		onModo: function (oEvent) {
			var sModo = oEvent.getSource().getBindingContext("v").getProperty("modo");
			var bSim = this.oModel.getProperty("/config/simulacao");
			var fGravar = function () { this._gravarConfig(sModo, bSim); }.bind(this);
			if (sModo === "B") {
				MessageBox.confirm("No modo Bloquear, o usuário técnico de uma IA cadastrada que entrar por fora da porta é travado" +
					(bSim ? " (com a simulação ligada, só fica registrado o que travaria)." : ". A simulação está desligada: o travamento é de verdade.") +
					" Continuar?", { onClose: function (a) { if (a === MessageBox.Action.OK) { fGravar(); } } });
			} else {
				fGravar();
			}
		},
		onSimulacao: function (oEvent) {
			this._gravarConfig(this.oModel.getProperty("/config/modoBloqueio"), oEvent.getParameter("state"));
		},
		_gravarConfig: function (sModo, bSim) {
			this._post("config", { modoBloqueio: sModo, simulacao: bSim }).then(function (r) {
				MessageToast.show(r.mensagem);
				return this.carregar();
			}.bind(this)).catch(function (e) { MessageBox.error(e.message); });
		},

		// ---------- o assistente ----------

		onEditar: function () { this._abrirAssistente(this.oModel.getProperty("/atual")); },

		// O assistente do acesso (o de antes, das regras). Da ficha de uma IA, ela já vem marcada no último passo
		_abrirAssistente: function (oPol, sIa) {
			var m = this.oModel, d = this._dados || {};
			this._daFicha = sIa || "";
			var aSis = oPol ? lista(oPol.sistemas) : ["DEV", "QAS"];
			var a = {
				editando: !!oPol, idTocado: !!oPol, idOk: !!oPol, idMsg: "",
				pol: oPol ? {
					id: oPol.id, nome: oPol.nome, descricao: oPol.descricao, limiteDia: oPol.limiteDia, cpfCnpj: oPol.cpfCnpj || "",
					horaDe: oPol.horaDe || "", horaAte: oPol.horaAte || "", predefinido: oPol.predefinido
				} : { id: "", nome: "", descricao: "", limiteDia: 500, cpfCnpj: "M", horaDe: "", horaAte: "" },
				modelo: oPol ? "(atual)" : "",
				sis: { DEV: aSis.indexOf("DEV") >= 0, QAS: aSis.indexOf("QAS") >= 0, PRD: aSis.indexOf("PRD") >= 0 },
				ferr: [], masc: [], linhas: 100, hora: 60, q: "", busca: [],
				teste: { ferramenta: "sap_ler_tabela", alvo: "USR02", campos: "" }, resp: {},
				rec: { linhas: 100, hora: 60, dia: 500 }, porque: {}, ajuda: {},
				agentes: (d.agentes || []).map(function (g) {
					var o = Object.assign({}, g);
					o.sel = (!!oPol && g.perfilId === oPol.id) || (!!sIa && g.agenteId === sIa);
					return o;
				})
			};
			(d.regras || []).forEach(function (r) { a.porque[r.tipo] = r.porque; });
			var aCom = oPol ? (d.agentes || []).filter(function (g) { return g.perfilId === oPol.id; }) : [];
			a.divididoTexto = aCom.length > 1 ? "Este acesso é de " + aCom.length + " IAs (" + aCom.map(function (g) { return g.nome; }).join(", ") +
				"). Ajustar muda para todas." + (sIa ? " Para mudar só esta, use \"Fazer um acesso só desta IA\": nasce um acesso novo, com os mesmos valores, ligado só a ela." : "") : "";
			a.soDela = aCom.length > 1 && !!sIa;
			m.setProperty("/assist", a);
			this._carregarFerramentas(oPol || { permissoes: [] });
			if (oPol) { this._atualizarRec(oPol); }
			m.setProperty("/revisao", {});
			var oWiz = this.byId("wiz");
			oWiz.discardProgress(this.byId("sProposito"), false);
			oWiz.goToStep(this.byId("sProposito"));
			this._ajuda("proposito");
			this._nav().to(this.byId("pAssistente"));
		},

		_carregarFerramentas: function (oBase) {
			var m = this.oModel;
			var aPerm = oBase.permissoes || [];
			var aMasc = [];
			var nLinhas = 0, nHora = 0;
			var aFerr = (m.getProperty("/ferramentas") || []).map(function (f) {
				var p = aPerm.filter(function (x) { return x.ferramenta === f.ferramenta; })[0];
				if (p && p.mascarados && !aMasc.length) { aMasc = lista(p.mascarados); }
				if (p && f.ferramenta === "sap_ler_tabela") { nLinhas = p.maxLinhas || 100; }
				if (p) { nHora = Math.max(nHora, p.chamadasHora || 60); }
				return {
					ferramenta: f.ferramenta, titulo: f.titulo, porque: f.porque || f.descricao, riscoTexto: f.riscoTexto,
					riscoEstado: f.riscoEstado, ativo: !!p, maxLinhas: (p && p.maxLinhas) || LINHAS_PADRAO[f.ferramenta] || 100,
					alvos: p ? lista(p.alvos).map(function (n) { return { nome: n, sensivel: "" }; }) : [], aviso: ""
				};
			});
			m.setProperty("/assist/ferr", aFerr);
			var aSel = oBase.funcoes || [];
			m.setProperty("/assist/fun", (m.getProperty("/funcoes") || []).map(function (f) {
				return Object.assign({}, f, { sel: aSel.indexOf(f.id) >= 0 });
			}));
			this._funTxt();
			m.setProperty("/assist/masc", aMasc.map(function (n) { return { nome: n }; }));
			m.setProperty("/assist/linhas", nLinhas || 100);
			m.setProperty("/assist/hora", nHora || 60);
			aFerr.forEach(function (f, i) { this._conferirSensiveis(i); }.bind(this));
		},

		_atualizarRec: function (oBase) {
			var p = (oBase.permissoes || []).filter(function (x) { return x.ferramenta === "sap_ler_tabela"; })[0];
			this.oModel.setProperty("/assist/rec", {
				linhas: (p && p.maxLinhas) || 100,
				hora: (p && p.chamadasHora) || 60,
				dia: oBase.limiteDia || 500
			});
		},

		onNomeMuda: function (oEvent) {
			var m = this.oModel;
			if (m.getProperty("/assist/editando") || m.getProperty("/assist/idTocado")) { return; }
			m.setProperty("/assist/pol/id", this._codigoDoNome(oEvent.getParameter("value")));
			this._validarId();
		},
		// O código sai do nome por palavras inteiras (sem "de", "da", "e"...), até 20 caracteres:
		// "Copilot de vendas cadastro" vira COPILOT-VENDAS, e não COPILOT-DE-VENDAS-CA cortado no meio.
		_codigoDoNome: function (sNome) {
			var LIGA = { DE: 1, DA: 1, DO: 1, DAS: 1, DOS: 1, E: 1, A: 1, O: 1, AS: 1, OS: 1, PARA: 1, POR: 1, COM: 1, EM: 1, NO: 1, NA: 1 };
			var aPal = (sNome || "").normalize("NFD").replace(/[̀-ͯ]/g, "").toUpperCase()
				.split(/[^A-Z0-9]+/).filter(function (p) { return p && !LIGA[p]; });
			var s = "";
			aPal.forEach(function (p) {
				var t = s ? s + "-" + p : p;
				if (t.length <= 20) { s = t; }
			});
			if (!s && aPal.length) { s = aPal[0].slice(0, 20); }
			return s;
		},
		onIdMuda: function (oEvent) {
			this.oModel.setProperty("/assist/idTocado", true);
			this.oModel.setProperty("/assist/pol/id", (oEvent.getParameter("value") || "").toUpperCase());
			this._validarId();
		},
		_validarId: function () {
			var m = this.oModel, s = m.getProperty("/assist/pol/id") || "";
			var sMsg = "";
			if (!/^[A-Z0-9_-]{2,20}$/.test(s)) {
				sMsg = "Use de 2 a 20 letras, números, - ou _.";
			} else if (!m.getProperty("/assist/editando") && (m.getProperty("/politicas") || []).some(function (p) { return p.id === s; })) {
				sMsg = "Já existe um acesso com o código " + s + ".";
			}
			m.setProperty("/assist/idOk", !sMsg);
			m.setProperty("/assist/idMsg", sMsg);
		},

		onModelo: function (oEvent) {
			var m = this.oModel;
			var oMod = oEvent.getSource().getBindingContext("v").getObject();
			var oBase = (m.getProperty("/politicas") || []).filter(function (p) { return p.id === oMod.basePerfil; })[0] ||
				{ permissoes: [], limiteDia: 500, cpfCnpj: "M", sistemas: "DEV,QAS" };
			m.setProperty("/assist/modelo", oMod.id);
			m.setProperty("/assist/pol/limiteDia", oBase.limiteDia);
			m.setProperty("/assist/pol/cpfCnpj", oBase.cpfCnpj || (oBase.permissoes.length ? "M" : ""));
			m.setProperty("/assist/pol/horaDe", oBase.horaDe || "");
			m.setProperty("/assist/pol/horaAte", oBase.horaAte || "");
			var aSis = lista(oBase.sistemas);
			m.setProperty("/assist/sis", { DEV: aSis.indexOf("DEV") >= 0, QAS: aSis.indexOf("QAS") >= 0, PRD: aSis.indexOf("PRD") >= 0 });
			if (!m.getProperty("/assist/pol/descricao")) {
				m.setProperty("/assist/pol/descricao", oMod.paraQuem);
			}
			this._carregarFerramentas(oBase);
			this._atualizarRec(oBase);
			MessageToast.show("Modelo " + oMod.titulo + " aplicado: ajuste nos próximos passos.");
		},

		onPasso: function (oEvent) {
			var oPasso = oEvent.getParameter("index") !== undefined ? this.byId("wiz").getSteps()[oEvent.getParameter("index") - 1] : null;
			var sPasso = oPasso ? oPasso.data("passo") : "";
			this._ajuda(sPasso);
			if (sPasso === "revisao") { this._montarRevisao(); }
		},
		_ajuda: function (sPasso) {
			var m = this.oModel;
			var oA = (m.getProperty("/ajudas") || []).filter(function (a) { return a.passo === sPasso; })[0] || {};
			var aTipos = REGRAS_DO_PASSO[sPasso] || [];
			var aRegras = (m.getProperty("/regras") || []).filter(function (r) { return aTipos.indexOf(r.tipo) >= 0; });
			m.setProperty("/assist/ajuda", { titulo: oA.titulo || "", texto: oA.texto || "", regras: aRegras });
		},

		onHorarioComercial: function () {
			this.oModel.setProperty("/assist/pol/horaDe", "08:00");
			this.oModel.setProperty("/assist/pol/horaAte", "20:00");
		},
		onSemHorario: function () {
			this.oModel.setProperty("/assist/pol/horaDe", "");
			this.oModel.setProperty("/assist/pol/horaAte", "");
		},
		onRecomendados: function () {
			var m = this.oModel, r = m.getProperty("/assist/rec");
			m.setProperty("/assist/linhas", r.linhas);
			m.setProperty("/assist/hora", r.hora);
			m.setProperty("/assist/pol/limiteDia", r.dia);
		},

		// as tabelas de cada ferramenta
		onBuscarTabela: function () {
			var m = this.oModel, q = (m.getProperty("/assist/q") || "").trim();
			if (q.length < 2) { return; }
			this._get("tabelas?q=" + encodeURIComponent(q)).then(function (a) {
				m.setProperty("/assist/busca", a);
				if (!a.length) { MessageToast.show("Nenhuma tabela com " + q + "."); }
			}).catch(function (e) { MessageBox.error(e.message); });
		},
		onAddTabela: function (oEvent) {
			var m = this.oModel;
			var t = oEvent.getSource().getBindingContext("v").getObject();
			var sFerr = oEvent.getSource().data("ferr");
			var aFerr = m.getProperty("/assist/ferr");
			var i = aFerr.findIndex(function (f) { return f.ferramenta === sFerr; });
			if (i < 0) { return; }
			aFerr[i].ativo = true;
			if (!aFerr[i].alvos.some(function (a) { return a.nome === t.nome; })) {
				aFerr[i].alvos.push({ nome: t.nome, sensivel: t.sensivel || "" });
			}
			m.setProperty("/assist/ferr", aFerr);
			this._conferirSensiveis(i);
			MessageToast.show(t.nome + " liberada em " + aFerr[i].titulo + (t.sensivel ? ". Atenção: tabela sensível." : "."));
		},
		_indiceDe: function (oSource) {
			var sPath = oSource.getBindingContext("v").getPath();
			return parseInt(sPath.split("/").pop(), 10);
		},
		onAlvoDigita: function (oEvent) {
			var oMi = oEvent.getSource(), m = this.oModel;
			var aNovos = lista(oEvent.getParameter("value"));
			if (!aNovos.length) { return; }
			var i = this._indiceDe(oMi);
			var oF = m.getProperty("/assist/ferr/" + i);
			aNovos.forEach(function (n) {
				if (!oF.alvos.some(function (a) { return a.nome === n; })) { oF.alvos.push({ nome: n, sensivel: "" }); }
			});
			m.setProperty("/assist/ferr/" + i, oF);
			oMi.setValue("");
			this._conferirSensiveis(i);
		},
		onAlvoTira: function (oEvent) {
			var m = this.oModel, i = this._indiceDe(oEvent.getSource());
			var aFora = (oEvent.getParameter("removedTokens") || []).map(function (t) { return t.getKey(); });
			var oF = m.getProperty("/assist/ferr/" + i);
			oF.alvos = oF.alvos.filter(function (a) { return aFora.indexOf(a.nome) < 0; });
			m.setProperty("/assist/ferr/" + i, oF);
			this._conferirSensiveis(i);
		},
		// pergunta ao backend se cada alvo é sensível (a lista mora na ZCL_AIG_GR_PORQUE)
		_conferirSensiveis: function (i) {
			var m = this.oModel, oF = m.getProperty("/assist/ferr/" + i);
			// 25/11: sem lista de tabelas, o aviso de sensível vem da categoria (no bloco "O que pode")
			if (oF) { m.setProperty("/assist/ferr/" + i + "/aviso", ""); }
			return;
			/* eslint-disable no-unreachable */
			if (!oF || !TABELAS_DE_DADO[oF.ferramenta]) {
				if (oF) { m.setProperty("/assist/ferr/" + i + "/aviso", ""); }
				return;
			}
			var aPol = { id: "X", nome: "x", permissoes: [{ ferramenta: oF.ferramenta, alvos: oF.alvos.map(function (a) { return a.nome; }).join(",") }] };
			if (!oF.alvos.length) {
				m.setProperty("/assist/ferr/" + i + "/aviso", "");
				return;
			}
			this._post("montar", aPol).then(function (p) {
				var aSens = [];
				(p.blocos || []).forEach(function (b) {
					(b.areas || []).forEach(function (a) {
						(a.tabelas || []).forEach(function (t) {
							if (t.sensivel) { aSens.push(t.nome + ": " + t.sensivel); }
							var oA = oF.alvos.filter(function (x) { return x.nome === t.nome; })[0];
							if (oA) { oA.sensivel = t.sensivel || ""; }
						});
					});
				});
				m.setProperty("/assist/ferr/" + i + "/alvos", oF.alvos);
				m.setProperty("/assist/ferr/" + i + "/aviso", aSens.length ? "Tabela sensível liberada. " + aSens.join(" · ") : "");
			}).catch(function () { /* o aviso é ajuda, não trava */ });
		},
		onFerrLiga: function () { /* o estado vai pelo binding */ },
		// As funções do acesso (25/11): o que a IA faz sobre cada categoria de dado
		onFuncaoLiga: function () { this._funTxt(); },
		_funTxt: function () {
			var aF = (this.oModel.getProperty("/assist/fun") || []).filter(function (f) { return f.sel; });
			this.oModel.setProperty("/assist/funTxt", aF.map(function (f) { return f.titulo; }).join(", "));
		},

		// os campos escondidos
		onMascDigita: function (oEvent) {
			var m = this.oModel, aM = m.getProperty("/assist/masc");
			lista(oEvent.getParameter("value")).forEach(function (n) {
				if (!aM.some(function (x) { return x.nome === n; })) { aM.push({ nome: n }); }
			});
			m.setProperty("/assist/masc", aM);
			oEvent.getSource().setValue("");
		},
		onMascTira: function (oEvent) {
			var aFora = (oEvent.getParameter("removedTokens") || []).map(function (t) { return t.getKey(); });
			this.oModel.setProperty("/assist/masc", this.oModel.getProperty("/assist/masc").filter(function (x) { return aFora.indexOf(x.nome) < 0; }));
		},
		onMascPadrao: function () {
			var m = this.oModel, aM = m.getProperty("/assist/masc");
			MASC_PADRAO.forEach(function (n) {
				if (!aM.some(function (x) { return x.nome === n; })) { aM.push({ nome: n }); }
			});
			m.setProperty("/assist/masc", aM);
		},

		// a política que o assistente montou, no formato do serviço
		_rascunho: function () {
			var a = this.oModel.getProperty("/assist");
			var aSis = ["DEV", "QAS", "PRD"].filter(function (s) { return a.sis[s]; });
			var sMasc = a.masc.map(function (x) { return x.nome; }).join(", ");
			return {
				id: a.pol.id, nome: a.pol.nome, descricao: a.pol.descricao, limiteDia: parseInt(a.pol.limiteDia, 10) || 0,
				sistemas: aSis.join(","), cpfCnpj: a.pol.cpfCnpj || "", horaDe: a.pol.horaDe || "", horaAte: a.pol.horaAte || "",
				predefinido: !!a.pol.predefinido,
				funcoes: (a.fun || []).filter(function (f) { return f.sel; }).map(function (f) { return f.id; }),
				// as ferramentas saem das funções escolhidas (o servidor confere do mesmo jeito)
				permissoes: a.ferr.filter(function (f) {
					return (a.fun || []).some(function (x) { return x.sel && (x.ferramentas || []).indexOf(f.ferramenta) >= 0; });
				}).map(function (f) {
					return {
						ferramenta: f.ferramenta,
						mascarados: TABELAS_DE_DADO[f.ferramenta] ? sMasc : "",
						maxLinhas: f.ferramenta === "sap_ler_tabela" ? (parseInt(a.linhas, 10) || 100) : f.maxLinhas,
						chamadasHora: parseInt(a.hora, 10) || 60
					};
				})
			};
		},
		_montarRevisao: function () {
			var m = this.oModel;
			return this._post("montar", this._rascunho()).then(function (p) {
				m.setProperty("/revisao", this._arrumarPolitica(p));
			}.bind(this)).catch(function (e) { MessageBox.error(e.message); });
		},
		onTestarRascunho: function () {
			var m = this.oModel, t = m.getProperty("/assist/teste");
			this._montarRevisao();
			this._post("simular", { politica: this._rascunho(), ferramenta: t.ferramenta, alvo: t.alvo, campos: t.campos }).then(function (r) {
				m.setProperty("/assist/resp", r);
			}).catch(function (e) { MessageBox.error(e.message); });
		},
		onAgenteSel: function () { /* a seleção vai pelo binding */ },

		onSalvar: function () {
			var m = this.oModel, a = m.getProperty("/assist");
			var oPol = this._rascunho();
			var aAg = a.agentes.filter(function (g) { return g.sel; }).map(function (g) { return g.agenteId; });
			var aMuda = a.agentes.filter(function (g) { return g.sel && g.perfilId !== oPol.id; });
			var fGravar = function () {
				m.setProperty("/carregando", true);
				this._post("salvar", { politica: oPol, agentes: aAg }).then(function (r) {
					if (!r.ok) {
						MessageBox.error(r.mensagem);
						return;
					}
					MessageToast.show(r.mensagem, { duration: 4000 });
					return this.carregar().then(function () {
						var p = (m.getProperty("/politicas") || []).filter(function (x) { return x.id === r.id; })[0];
						if (this._daFicha) {
							this._abrirFicha(this._daFicha);
						} else if (p) {
							this._abrirPolitica(p);
						} else {
							this.onVoltar();
						}
					}.bind(this));
				}.bind(this)).catch(function (e) { MessageBox.error(e.message); })
					.finally(function () { m.setProperty("/carregando", false); });
			}.bind(this);
			if (aMuda.length) {
				MessageBox.confirm(aMuda.length + " IA(s) mudam de acesso: " + aMuda.map(function (g) { return g.nome + " (hoje " + g.perfilId + ")"; }).join(", ") +
					". A nova vale na próxima chamada. Salvar?", { onClose: function (x) { if (x === MessageBox.Action.OK) { fGravar(); } } });
			} else {
				fGravar();
			}
		},
		// O acesso dividido por várias IAs: nasce um acesso novo, com os mesmos valores, ligado só à IA da ficha
		onAcessoSoDela: function () {
			var m = this.oModel, a = m.getProperty("/assist");
			var oIa = (a.agentes || []).filter(function (g) { return g.agenteId === this._daFicha; }.bind(this))[0] || {};
			m.setProperty("/assist/editando", false);
			m.setProperty("/assist/idTocado", false);
			m.setProperty("/assist/soDela", false);
			m.setProperty("/assist/divididoTexto", "");
			m.setProperty("/assist/pol/predefinido", false);
			m.setProperty("/assist/pol/nome", (a.pol.nome + " de " + (oIa.nome || this._daFicha)).slice(0, 60));
			m.setProperty("/assist/pol/id", this._codigoDoNome(a.pol.id + " " + this._daFicha));
			m.setProperty("/assist/agentes", (a.agentes || []).map(function (g) { g.sel = g.agenteId === this._daFicha; return g; }.bind(this)));
			this._validarId();
			MessageToast.show("Um acesso novo, só desta IA: confira o nome e o código e siga os passos.");
		},
		onCancelarAssistente: function () {
			if (this._daFicha) {
				this._abrirFicha(this._daFicha);
			} else if (this.oModel.getProperty("/assist/editando")) {
				this._nav().to(this.byId("pPolitica"));
			} else {
				this.onVoltar();
			}
		}
	});
});

sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/model/json/JSONModel",
	"sap/m/MessageBox",
	"sap/m/ActionSheet",
	"sap/m/Button"
], function (Controller, JSONModel, MessageBox, ActionSheet, Button) {
	"use strict";

	// Painel "Está tudo bem?" (AI Governance, 25/11/2026, A013): a Visão geral com o essencial do Monitor MCP.
	// Os números e o gráfico vêm da ZAIG_KPI_DIA (serviço OData ZUI_AIG_VISAO), somados no navegador, com o
	// dicionário único de docs/TRES_APPS.md. A linha do tempo, os casos e o relato do dia vêm do serviço do
	// Monitor (SICF /sap/bc/zaig/monitor: resumo, chamadas, caso, frase, dossie).

	var TIPO = {
		CHAMADA: { texto: "Chamada permitida", estado: "Success" },
		BARRADA: { texto: "Chamada barrada", estado: "Error" },
		ERRO: { texto: "Chamada com erro", estado: "Warning" },
		FORA: { texto: "Entrada por fora da porta", estado: "Error" },
		CASO: { texto: "Caso do Raio-X", estado: "Information" }
	};
	var SEMANA = ["dom", "seg", "ter", "qua", "qui", "sex", "sáb"];
	var COR_GRAV = { 3: "vermelho", 2: "laranja", 1: "amarelo", 0: "cinza" };
	var ESTADO_GRAV = { 3: "Error", 2: "Warning", 1: "Information", 0: "None" };
	var ICONE_COR = { vermelho: "Negative", laranja: "Critical", amarelo: "Critical", verde: "Positive", cinza: "Neutral" };
	var ICONE_TIPO = {
		"IA cadastrada": "sap-icon://da-2", "Pessoa": "sap-icon://person-placeholder", "Técnico": "sap-icon://action-settings",
		"Sem usuário": "sap-icon://question-mark", "Usuário da SAP": "sap-icon://sap-box", "Sem cadastro": "sap-icon://question-mark"
	};
	// O que a tabela guarda, em linguagem de negócio, e o peso para a frase do topo (3 = o mais sensível)
	var TABELA = {
		USR02: [3, "senha de usuário"], USH02: [3, "senha de usuário"], PA0008: [3, "salário de funcionário"], PA0002: [3, "dado pessoal de funcionário"],
		BSEG: [3, "dado de pagamento"], REGUH: [3, "dado de pagamento"], PAYR: [3, "dado de pagamento"], BKPF: [2, "lançamento contábil"],
		ACDOCA: [3, "lançamento contábil"], BNKA: [3, "dado bancário"], LFBK: [3, "conta bancária de fornecedor"], KNBK: [3, "conta bancária de cliente"],
		KNA1: [2, "cadastro de cliente"], LFA1: [2, "cadastro de fornecedor"], BUT000: [2, "cadastro de parceiro"], T001: [1, "dado da empresa"],
		MARA: [1, "cadastro de material"], VBAK: [1, "pedido de venda"], EKKO: [1, "pedido de compra"]
	};
	var PESO_MOTIVO = {
		CAMPO_MASCARADO: 3, CPF_CNPJ_NA_RESPOSTA: 3, ALVO_FORA_DA_LISTA: 2, TABELA_FORA_DO_PERFIL: 2, SISTEMA_NAO_PERMITIDO: 2,
		FERRAMENTA_FORA_DO_PERFIL: 2, FORA_DO_HORARIO: 2, AGENTE_SUSPENSO: 2, AGENTE_VENCIDO: 2, PERFIL_BLOQUEADO: 2
	};
	var CORES = ["#30914C", "#D20A0A", "#E76500"];

	function esc(s) {
		return String(s === undefined || s === null ? "" : s).replace(/[&<>"']/g, function (c) {
			return { "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" }[c];
		});
	}
	function iso(d) {
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	function deIso(s) {
		var p = s.split("-");
		return new Date(+p[0], +p[1] - 1, +p[2]);
	}
	function br(s) {
		var p = s.split("-");
		return p[2] + "/" + p[1] + "/" + p[0];
	}
	function curto(s) {
		return s.slice(8, 10) + "/" + s.slice(5, 7) + " " + SEMANA[deIso(s).getDay()];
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
	function grave(x) {
		return x.Tipo === "CASO" && (x.Motivo === "ALTA" || x.Motivo === "CRITICA");
	}
	function num(n) {
		return Number(n || 0).toLocaleString("pt-BR", { maximumFractionDigits: 1 });
	}

	return Controller.extend("aig.visao.controller.Main", {

		onInit: function () {
			this.oModel = new JSONModel({
				periodo: "H", dia: hoje(), carregando: true, periodoTexto: "", atualizado: "", cards: {},
				estado: { cor: "cinza", icone: "sap-icon://pending", frase: "Lendo os números…", sub: "" },
				tituloSerie: "", serie: [], ias: [], timelineHtml: "", casos: [], casosVisiveis: [], totalCasos: 0, temMaisCasos: false,
				monitorErro: "", det: { titulo: "", explica: "", modo: "linhas", linhas: [], ias: [], casos: [], total: 0 },
				caso: { achados: [], chamadas: [] }, dossie: { aberto: false, linhas: [] }
			});
			this.oModel.setSizeLimit(100000);
			this.getView().setModel(this.oModel, "v");
			this.sUrl = this.getOwnerComponent().getManifestEntry("/sap.app/dataSources/mainService/uri");
			this._configurarGrafico();
			this.carregar();
		},

		// ---------- leitura ----------

		_cliente: function () {
			return new URLSearchParams(window.location.search).get("sap-client");
		},
		_getKpi: function (sCaminho) {
			// Os KPIs pelo modelo OData V4 do serviço RAP ZUI_AIG_VISAO (a lista de linhas, como antes)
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

		_getMon: function (sRota) {
			var sCliente = this._cliente();
			var sUrl = "/sap/bc/zaig/monitor/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
			return fetch(sUrl, { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(function (r) {
				return r.json().catch(function () { return {}; }).then(function (j) {
					if (!r.ok) {
						throw new Error(j.mensagem || ("HTTP " + r.status));
					}
					return j;
				});
			});
		},

		_intervalo: function () {
			var m = this.oModel.getData();
			var de, ate;
			if (m.periodo === "H") {
				de = hoje();
				ate = de;
			} else if (m.periodo === "1") {
				de = new Date(m.dia || hoje());
				de.setHours(0, 0, 0, 0);
				ate = de;
			} else {
				var n = m.periodo === "30" ? 30 : 7;
				ate = hoje();
				de = mais(ate, -(n - 1));
			}
			var dias = Math.round((ate - de) / 864e5) + 1;
			var sQuando;
			if (dias === 1) {
				sQuando = iso(de) === iso(hoje()) ? "hoje" : "em " + br(iso(de));
			} else {
				sQuando = "nos últimos " + dias + " dias";
			}
			return { de: de, ate: ate, dias: dias, quando: sQuando };
		},

		carregar: function () {
			var that = this;
			var r = this._intervalo();
			var antDe = mais(r.de, -r.dias);
			var sDe = iso(r.de).replace(/-/g, ""), sAte = iso(r.ate).replace(/-/g, "");
			this._geracao = (this._geracao || 0) + 1;
			var nGer = this._geracao;
			this.oModel.setProperty("/carregando", true);
			this.oModel.setProperty("/monitorErro", "");
			var sFiltro = encodeURIComponent("Dia ge " + iso(antDe) + " and Dia le " + iso(r.ate));
			var pKpi = Promise.all([
				this._getKpi("Kpi?$filter=" + sFiltro + "&$top=200000"),
				this._getKpi("Agentes?$top=5000")
			]);
			// O Monitor não segura a tela: se falhar, os números aparecem e a seção "O que aconteceu" diz o porquê
			var pMon = Promise.all([
				this._getMon("resumo?de=" + sDe + "&ate=" + sAte),
				this._getMon("chamadas?de=" + sDe + "&ate=" + sAte)
			]).catch(function (e) {
				that.oModel.setProperty("/monitorErro", "Não consegui ler o Monitor: " + e.message);
				return [{ eventos: [], casos: [] }, { lista: [] }];
			});
			return Promise.all([pKpi, pMon]).then(function (a) {
				if (nGer !== that._geracao) {
					return;
				}
				var aKpi = a[0][0];
				var sIni = iso(r.de);
				// A hora (NUMC 2) chega sem o zero da esquerda pelo OData V4: "7" vira "07"
				aKpi.forEach(function (x) { x.Hora = String(parseInt(x.Hora, 10) || 0).padStart(2, "0"); });
				that._r = r;
				that._linhas = aKpi.filter(function (x) { return x.Dia >= sIni; });
				that._anterior = aKpi.filter(function (x) { return x.Dia < sIni; });
				that._agentes = a[0][1];
				that._resumo = a[1][0] || {};
				that._chamadas = (a[1][1] && a[1][1].lista) || [];
				that._calcular();
				that._oQueAconteceu(nGer);
				that._redesenhar();
			}).catch(function (e) {
				MessageBox.error("Não consegui ler os números do Painel: " + e.message);
			}).finally(function () {
				that.oModel.setProperty("/carregando", false);
			});
		},

		// ---------- as contas (o dicionário de docs/TRES_APPS.md) ----------

		_somar: function (aLinhas) {
			var s = { CHAMADA: 0, BARRADA: 0, ERRO: 0, FORA: 0, CASO: 0, GRAVE: 0, LICENCA: 0 };
			aLinhas.forEach(function (x) {
				s[x.Tipo] = (s[x.Tipo] || 0) + x.Qtd;
				// Barrada por falta de licença é falha do produto, não ação de IA: fica fora da porcentagem (auditoria de 25/11)
				if (x.Tipo === "BARRADA" && x.Agente === "(sem licença)") {
					s.LICENCA += x.Qtd;
				}
				if (grave(x)) {
					s.GRAVE += x.Qtd;
				}
			});
			s.TOTAL = s.CHAMADA + s.BARRADA + s.ERRO;
			s.FORAPOL = s.BARRADA - s.LICENCA + s.FORA;
			s.ACOES = s.TOTAL - s.LICENCA + s.FORA;
			s.PCT = s.ACOES ? Math.round(1000 * s.FORAPOL / s.ACOES) / 10 : 0;
			return s;
		},

		// As IAs cadastradas com pelo menos uma barrada ou entrada por fora no período
		_iasFora: function (aLinhas) {
			var o = {};
			aLinhas.forEach(function (x) {
				if ((x.Tipo === "BARRADA" || x.Tipo === "FORA") && x.Cadastrado === "X") {
					o[x.Agente] = true;
				}
			});
			return Object.keys(o);
		},

		_card: function (nValor, nAntes, oOpc) {
			var r = this._r;
			// O rodapé cabe no cartão (o GenericTile corta em ~22 caracteres): "+4 vs. 7 dias antes"
			var sAntes = r.dias === 1 ? "o dia antes" : r.dias + " dias antes";
			var nDif = Math.round((nValor - nAntes) * 10) / 10;
			var sUn = oOpc.unidade || "";
			return {
				valor: num(nValor),
				cor: oOpc.cor,
				seta: nDif > 0 ? "Up" : (nDif < 0 ? "Down" : "None"),
				sub: oOpc.sub,
				rodape: nDif === 0 ? "igual a " + sAntes : (nDif > 0 ? "+" : "") + num(nDif) + sUn + " vs. " + sAntes
			};
		},

		_calcular: function () {
			var that = this;
			var r = this._r;
			var L = this._linhas;
			var s = this._somar(L);
			var a = this._somar(this._anterior);
			var aAtivos = this._agentes.filter(function (x) { return x.Ativo === "X"; });
			var aFora = this._iasFora(L);
			this._s = s;

			var sPer = r.dias === 1 ? br(iso(r.de)) : br(iso(r.de)) + " a " + br(iso(r.ate)) + " (" + r.dias + " dias)";
			var sAtual = L.reduce(function (m, x) { return x.Atualizado > m ? x.Atualizado : m; }, "");
			this.oModel.setProperty("/periodoTexto", "Período: " + sPer);
			this.oModel.setProperty("/atualizado", sAtual ? "Números de " + new Date(sAtual).toLocaleString("pt-BR") +
				" (atualizados de hora em hora)" : "Ainda sem números neste período");

			// os quatro cartões
			this.oModel.setProperty("/cards", {
				ias: this._card(aFora.length, this._iasFora(this._anterior).length, {
					cor: aFora.length > 0 ? "Error" : "Good", sub: "de " + aAtivos.length + " IA(s) ativa(s)"
				}),
				pct: this._card(s.PCT, a.PCT, {
					unidade: " pt", cor: s.PCT > 20 ? "Error" : (s.PCT > 5 ? "Critical" : "Good"),
					sub: s.FORAPOL + " de " + s.ACOES + " ações" + (s.LICENCA ? " (sem as " + s.LICENCA + " sem licença)" : "")
				}),
				chamadas: this._card(s.TOTAL, a.TOTAL, {
					cor: "Neutral", sub: s.BARRADA + " barradas pela porta"
				}),
				graves: this._card(s.GRAVE, a.GRAVE, {
					cor: s.GRAVE > 0 ? "Critical" : "Good", sub: "de " + s.CASO + " casos do Raio-X"
				})
			});

			// o gráfico: por hora quando é um dia, por dia nos outros
			var aSerie = [];
			var oSerie = {};
			if (r.dias === 1) {
				for (var h = 0; h < 24; h++) {
					var sH = String(h).padStart(2, "0");
					oSerie[sH] = { Chave: sH, Rotulo: h + "h", Permitidas: 0, Barradas: 0, Casos: 0 };
					aSerie.push(oSerie[sH]);
				}
			} else {
				for (var d = new Date(r.de); d <= r.ate; d = mais(d, 1)) {
					var sD = iso(d);
					oSerie[sD] = { Chave: sD, Rotulo: r.dias > 10 ? sD.slice(8, 10) + "/" + sD.slice(5, 7) : curto(sD), Permitidas: 0, Barradas: 0, Casos: 0 };
					aSerie.push(oSerie[sD]);
				}
			}
			this.oModel.setProperty("/tituloSerie", r.dias === 1 ? "Ao longo do dia, por hora" : "Dia a dia");

			// as IAs do período (as cadastradas e quem apareceu sem cadastro)
			var oIa = {};
			L.forEach(function (x) {
				var t = oSerie[r.dias === 1 ? x.Hora : x.Dia];
				if (t) {
					if (x.Tipo === "CHAMADA") { t.Permitidas += x.Qtd; }
					if (x.Tipo === "BARRADA") { t.Barradas += x.Qtd; }
					if (x.Tipo === "CASO") { t.Casos += x.Qtd; }
				}
				if (x.Tipo === "CASO") {
					return;
				}
				var g = oIa[x.Agente] || (oIa[x.Agente] = { Agente: x.Agente, Nome: x.AgenteNome || x.Agente, Cadastrado: x.Cadastrado,
					Permitidas: 0, Barradas: 0, Fora: 0, Erro: 0, motivos: {} });
				if (x.Tipo === "CHAMADA") { g.Permitidas += x.Qtd; }
				if (x.Tipo === "ERRO") { g.Erro += x.Qtd; }
				if (x.Tipo === "BARRADA" || x.Tipo === "FORA") {
					if (x.Tipo === "BARRADA") { g.Barradas += x.Qtd; } else { g.Fora += x.Qtd; }
					var sMot = (x.Tipo === "FORA" ? "entrou por fora da porta: " : "") + that._motivoTexto(x.Motivo);
					g.motivos[sMot] = (g.motivos[sMot] || 0) + x.Qtd;
				}
			});
			this.oModel.setProperty("/serie", aSerie);
			this._montarIas(oIa, aAtivos);
			this._frase(aFora, aAtivos, s);
		},

		_montarIas: function (oIa, aAtivos) {
			var that = this;
			var oCad = {};
			this._agentes.forEach(function (ag) { oCad[ag.AgenteId] = ag; });
			var aIas = [];
			// todas as IAs ativas aparecem, mesmo sem uso; as sem cadastro só quando agiram
			aAtivos.forEach(function (ag) {
				aIas.push(that._linhaIa(ag.AgenteId, ag.Nome || ag.AgenteId, oIa[ag.AgenteId], ag));
			});
			Object.keys(oIa).forEach(function (k) {
				var g = oIa[k];
				if (g.Cadastrado !== "X" && k !== "(sem licença)") {
					aIas.push(that._linhaIa(k, g.Nome, g, null));
				} else if (g.Cadastrado === "X" && oCad[k] && oCad[k].Ativo !== "X") {
					aIas.push(that._linhaIa(k, g.Nome, g, oCad[k]));
				}
			});
			aIas.sort(function (p, q) { return p.Ordem - q.Ordem || q.Problemas - p.Problemas || q.Chamadas - p.Chamadas; });
			this.oModel.setProperty("/ias", aIas);
		},

		_linhaIa: function (sId, sNome, u, oCad) {
			u = u || { Permitidas: 0, Barradas: 0, Fora: 0, Erro: 0, motivos: {} };
			var nProb = u.Barradas + u.Fora;
			var nTudo = u.Permitidas + u.Barradas + u.Fora + u.Erro;
			var aMot = Object.keys(u.motivos).sort(function (p, q) { return u.motivos[q] - u.motivos[p]; });
			var o = {
				Agente: sId, Nome: sNome, Cadastrada: !!oCad, Problemas: nProb, Chamadas: u.Permitidas + u.Barradas + u.Erro,
				Barradas: u.Barradas, Fora: u.Fora,
				Info: oCad ? (oCad.Dono || "sem dono") + " · regra " + (oCad.PerfilId || "-") : "Usuário SAP sem cadastro de IA",
				Motivo: aMot.length ? "Principal: " + aMot[0] + (aMot.length > 1 ? " e mais " + (aMot.length - 1) + " motivo(s)" : "") : ""
			};
			if (nProb > 0) {
				o.Selo = "Passou da regra " + nProb + "×";
				o.Estado = "Error";
				o.Cor = "vermelho";
				o.Ordem = 0;
			} else if (nTudo > 0) {
				o.Selo = "Dentro da regra";
				o.Estado = "Success";
				o.Cor = "verde";
				o.Ordem = 1;
			} else {
				o.Selo = "Sem uso no período";
				o.Estado = "None";
				o.Cor = "cinza";
				o.Ordem = 2;
			}
			if (!oCad) {
				o.Ordem += 0.5;
			}
			o.Resumo = o.Chamadas + " chamada(s)" + (o.Barradas ? " · " + o.Barradas + " barrada(s)" : "") + (o.Fora ? " · " + o.Fora + " por fora" : "");
			return o;
		},

		// A frase do topo: quantas IAs passaram da regra e o que a mais grave fez
		_frase: function (aFora, aAtivos, s) {
			var r = this._r;
			var that = this;
			var oNome = {};
			this._agentes.forEach(function (ag) { oNome[ag.AgenteId] = ag.Nome || ag.AgenteId; });
			// o pior pedido de cada IA: a tabela mais sensível que a porta barrou
			var oPior = {};
			this._chamadas.forEach(function (c) {
				if (c.resultado !== "Barrada") {
					return;
				}
				var aT = TABELA[String(c.alvo || "").toUpperCase()];
				var nPeso = aT ? aT[0] : 1;
				var o = oPior[c.agente];
				if (!o || nPeso > o.peso) {
					oPior[c.agente] = { peso: nPeso, alvo: c.alvo, oQue: aT ? aT[1] : "", motivo: c.motivo };
				}
			});
			var aIas = this.oModel.getProperty("/ias").filter(function (i) { return i.Cadastrada && i.Problemas > 0; });
			aIas.forEach(function (i) {
				var p = oPior[i.Nome];
				var nMot = 1;
				that._linhas.forEach(function (x) {
					if (x.Agente === i.Agente && (x.Tipo === "BARRADA" || x.Tipo === "FORA")) {
						nMot = Math.max(nMot, x.Tipo === "FORA" ? 3 : (PESO_MOTIVO[x.Motivo] || 1));
					}
				});
				i._peso = Math.max(p ? p.peso : 1, nMot);
				i._pior = p;
			});
			aIas.sort(function (p, q) { return q._peso - p._peso || q.Problemas - p.Problemas; });
			var e = {};
			var n = aFora.length;
			if (!n && !s.GRAVE) {
				e.cor = "verde";
				e.icone = "sap-icon://sys-enter-2";
				e.frase = "Tudo em ordem " + r.quando + ": nenhuma IA passou da regra e não há caso grave.";
			} else {
				var sFrase = n ? (n === 1 ? "1 IA passou da regra " : n + " IAs passaram da regra ") + r.quando : "Nenhuma IA passou da regra " + r.quando;
				var w = aIas[0];
				if (w) {
					var p = w._pior;
					var sFez;
					if (p && p.oQue) {
						sFez = "pediu " + p.oQue + " (tabela " + p.alvo + ")";
					} else if (p && p.alvo) {
						sFez = "pediu " + p.alvo + ", que a regra não libera";
					} else if (w.Fora) {
						sFez = "entrou no SAP por fora da porta";
					} else {
						sFez = "teve " + w.Barradas + " chamada(s) barrada(s)";
					}
					sFrase += "; a mais grave, " + w.Nome + ", " + sFez;
				}
				if (!n && s.GRAVE) {
					sFrase += ", mas há " + s.GRAVE + " caso(s) grave(s) do Raio-X para olhar";
				}
				e.frase = sFrase + ".";
				e.cor = (w && w._peso >= 3) || s.GRAVE > 0 ? "vermelho" : "laranja";
				e.icone = e.cor === "vermelho" ? "sap-icon://alert" : "sap-icon://warning";
			}
			e.sub = s.TOTAL + " chamada(s) pela porta, " + s.BARRADA + " barrada(s) · " + num(s.PCT) + "% das ações fora da regra · " +
				s.GRAVE + " caso(s) grave(s) de " + s.CASO + " no Raio-X · " + aAtivos.length + " IA(s) ativa(s)";
			this.oModel.setProperty("/estado", e);
		},

		_motivoTexto: function (s) {
			var M = {
				FERRAMENTA_FORA_DO_PERFIL: "ferramenta que a regra não libera",
				NAO_E_AGENTE: "usuário que não é IA cadastrada",
				AGENTE_SUSPENSO: "IA suspensa",
				AGENTE_VENCIDO: "IA com o cadastro vencido",
				SEM_LICENCA: "sem licença do produto",
				TABELA_FORA_DO_PERFIL: "tabela que a regra não libera",
				ALVO_FORA_DA_LISTA: "tabela fora da lista da regra",
				CAMPO_MASCARADO: "pediu campo protegido",
				ORCAMENTO_ESTOURADO: "passou do limite de chamadas",
				PERFIL_BLOQUEADO: "regra bloqueada",
				FORA_DO_HORARIO: "fora do horário permitido",
				METODO_DESCONHECIDO: "pedido MCP desconhecido",
				LIMITE_DIA_ESTOURADO: "passou do limite por dia",
				SISTEMA_NAO_PERMITIDO: "sistema que a regra não libera",
				CPF_CNPJ_NA_RESPOSTA: "CPF/CNPJ na resposta",
				ARGUMENTO_INVALIDO: "pedido incompleto",
				LIMITE: "passou do limite"
			};
			if (M[s]) {
				return M[s];
			}
			var t = String(s || "-");
			// desde 25/11/2026 (catálogo único) o motivo com regra já vem com o ID e o nome do catálogo: "P06 Senha..."
			if (/^[PLFE]\d\d /.test(t)) {
				return t.length >= 40 ? t.replace(/\s+\S*$/, "…") : t;
			}
			// o nome da regra de "fora do caminho" vem cortado em 40 caracteres: tira o parêntese aberto
			if (t.indexOf("(") > 0 && t.indexOf(")") < 0) {
				t = t.slice(0, t.indexOf("(")).trim();
			}
			t = /^[A-Z_]+$/.test(t) ? t.toLowerCase().replace(/_/g, " ") : t;
			var ACENTO = { generico: "genérico", Generico: "Genérico", generica: "genérica", Generica: "Genérica", Codigo: "Código", codigo: "código",
				previa: "prévia", nao: "não", permissao: "permissão", publica: "pública", saida: "saída" };
			return t.replace(/[A-Za-z]+/g, function (w) { return ACENTO[w] || w; });
		},

		// ---------- "O que aconteceu": a linha do tempo e os casos do Monitor ----------

		_oQueAconteceu: function (nGer) {
			var d = this._resumo || {};
			this.oModel.setProperty("/timelineHtml", this._timeline(d.eventos || []));
			var aCasos = (d.casos || []).map(this._arrumarCaso.bind(this));
			this.oModel.setProperty("/casos", aCasos);
			var nTotal = d.totalCasos || aCasos.length;
			this.oModel.setProperty("/totalCasos", nTotal);
			// Os cartões vêm da ZAIG_KPI_DIA (o job de hora em hora); os casos, do Monitor lido agora. Quando o Raio-X
			// achou algo depois da última atualização, a tela diz a diferença em vez de mostrar dois números sem explicar.
			var nKpi = this._s ? this._s.CASO : nTotal;
			this.oModel.setProperty("/notaCasos", nTotal === nKpi ? "" : "Lidos agora: " + nTotal + " caso(s). Os números de cima contam " + nKpi +
				" porque são da última atualização de hora em hora; a diferença é o que o Raio-X achou depois.");
			this._mostrar = 6;
			this._casosVisiveis();
			this._frases(nGer);
		},
		_timeline: function (aEv) {
			if (!aEv.length) {
				return "<div class='aigVazio'>Nada grave no período.</div>";
			}
			var s = "<div class='aigTlRolar'><div class='aigTl'>";
			aEv.forEach(function (e) {
				s += "<div class='aigTlItem' data-cor='" + esc(e.cor) + "'><span class='aigTlPonto'></span>" +
					"<div class='aigTlHora'>" + esc(e.dia) + " · " + esc(e.hora) + "</div>" +
					"<div class='aigTlTitulo'><span class='aigTlTag'>" + esc(e.tipo) + "</span>" + esc(e.quem) + ": " + esc(e.titulo) + "</div>" +
					(e.detalhe ? "<div class='aigTlTexto'>" + esc(e.detalhe) + "</div>" : "") + "</div>";
			});
			return s + "</div></div>";
		},
		_arrumarCaso: function (c) {
			var g = c.gravidadeNum || 0;
			c.cor = COR_GRAV[g];
			c.estado = ESTADO_GRAV[g];
			c.corIcone = ICONE_COR[c.cor];
			c.icone = ICONE_TIPO[c.tipo] || "sap-icon://person-placeholder";
			c.titulo = c.tipo === "IA cadastrada" && c.agente ? c.agente : c.usuario;
			c.sub = (c.tipo === "IA cadastrada" ? "IA cadastrada · usuário " + c.usuario : c.tipo) + " · " + c.diaTxt + " · " + c.de + " a " + c.ate;
			c.fraseRegras = (c.regras || []).slice(0, 3).map(function (rg) {
				return rg.regra + " " + rg.nome + (rg.vezes > 1 ? " (" + num(rg.vezes) + "×)" : "");
			}).join(" · ") + ((c.regras || []).length > 3 ? " e mais " + (c.regras.length - 3) : "");
			c.atividade = "";
			return c;
		},
		_casosVisiveis: function () {
			var a = this.oModel.getProperty("/casos");
			this.oModel.setProperty("/casosVisiveis", a.slice(0, this._mostrar));
			this.oModel.setProperty("/temMaisCasos", a.length > this._mostrar);
		},
		onMaisCasos: function () {
			this._mostrar += 6;
			this._casosVisiveis();
			this._frases(this._geracao);
		},
		// A frase do que a pessoa ou a IA fez, uma por vez (o dossiê é lido na hora)
		_frases: function (nGer) {
			var that = this;
			var aFila = this.oModel.getProperty("/casosVisiveis").filter(function (c) { return !c._frase; });
			var fProx = function () {
				var c = aFila.shift();
				if (!c || nGer !== that._geracao) {
					return;
				}
				c._frase = true;
				that._getMon("frase?dia=" + c.dia.replace(/-/g, "") + "&usuario=" + encodeURIComponent(c.usuario)).then(function (d) {
					var n = that.oModel.getProperty("/casosVisiveis").indexOf(c);
					if (n >= 0 && d.frase) {
						that.oModel.setProperty("/casosVisiveis/" + n + "/atividade", "O que fez: " + d.frase);
					}
				}).catch(function () { /* o cartão fica com as regras */ }).then(fProx);
			};
			fProx();
		},

		// ---------- o relato do dia (o caso aberto) ----------

		onAbrirCaso: function (oEvent) {
			var c = oEvent.getSource().getBindingContext("v").getObject();
			if (this.byId("dlgDetalhe").isOpen()) {
				this.byId("dlgDetalhe").close();
			}
			this._abrirCaso(c.dia.replace(/-/g, ""), c.usuario);
		},
		_abrirCaso: function (sDia, sUsuario) {
			var m = this.oModel;
			var that = this;
			m.setProperty("/caso", { titulo: sUsuario, usuario: sUsuario, achados: [], chamadas: [], atividadesHtml: "", temParecer: false,
				carregado: false, gravidade: "", tipo: "", diaTxt: "", resumo: "Lendo o relato do dia (as atividades podem levar alguns segundos)…" });
			m.setProperty("/dossie", { aberto: false, linhas: [] });
			m.setProperty("/carregandoCaso", true);
			this.byId("nav").to(this.byId("pCaso"));
			this._getMon("caso?dia=" + sDia + "&usuario=" + encodeURIComponent(sUsuario)).then(function (d) {
				var g = d.gravidadeNum || 0;
				d.cor = COR_GRAV[g];
				d.estado = ESTADO_GRAV[g];
				d.titulo = (d.tipo === "IA cadastrada" && d.agente ? d.agente + " (" + d.usuario + ")" : d.usuario) + " · " + d.diaTxt;
				if (d.agente && d.tipo !== "IA cadastrada") {
					d.tipo = d.tipo + ", também usado pela IA " + d.agente;
				}
				(d.achados || []).forEach(function (x) { x.cor = x.aceito ? "cinza" : x.cor; });
				d.atividadesHtml = that._atividades(d.atividades || []);
				d.diaAAAAMMDD = sDia;
				d.carregado = true;
				m.setProperty("/caso", d);
			}).catch(function (e) {
				MessageBox.error("Não consegui abrir o relato: " + e.message);
			}).then(function () {
				m.setProperty("/carregandoCaso", false);
			});
		},
		_atividades: function (aAt) {
			if (!aAt.length) {
				return "<div class='aigVazio'>Sem atividade no dossiê deste dia.</div>";
			}
			var s = "<div class='aigTl'>";
			aAt.forEach(function (x) {
				s += "<div class='aigTlItem'><span class='aigTlPonto'></span>" +
					"<div class='aigTlTitulo'>" + esc(x.de) + (x.ate && x.ate !== x.de ? " a " + esc(x.ate) : "") +
					" <span class='aigBlocoCanal'>" + esc(x.canal) + "</span></div>" +
					"<div class='aigTlTexto'>" + esc(x.resumo) + "</div>" +
					"<div class='aigTlHora'>" + esc(x.vezes) + " registro(s)" + (x.ip ? " · de " + esc(x.ip) : "") + "</div></div>";
			});
			return s + "</div>";
		},
		onDossie: function () {
			var m = this.oModel, c = m.getProperty("/caso");
			m.setProperty("/dossie", { aberto: true, carregando: true, linhas: [] });
			this._getMon("dossie?dia=" + c.diaAAAAMMDD + "&usuario=" + encodeURIComponent(c.usuario)).then(function (d) {
				(d.linhas || []).forEach(function (l) {
					var q = String(l.quando || "");
					if (/^\d{14}$/.test(q)) {
						l.quando = q.substr(8, 2) + ":" + q.substr(10, 2) + ":" + q.substr(12, 2);
					}
				});
				m.setProperty("/dossie", { aberto: true, carregando: false, linhas: d.linhas || [],
					mensagem: d.mensagem || (d.total + " linha(s) no dossiê.") });
			}).catch(function (e) {
				m.setProperty("/dossie", { aberto: true, carregando: false, linhas: [], mensagem: "Não consegui ler o dossiê: " + e.message });
			});
		},
		onVoltar: function () {
			this.byId("nav").to(this.byId("pInicio"));
			this._redesenhar();
		},
		onInvestigarCaso: function () {
			var c = this.oModel.getProperty("/caso");
			this._investigar(this._idDaIa(c.agente) || c.usuario);
		},
		onInvestigarCartao: function (oEvent) {
			var c = oEvent.getSource().getBindingContext("v").getObject();
			this._investigar(c.tipo === "IA cadastrada" ? (this._idDaIa(c.agente) || c.usuario) : c.usuario);
		},
		_idDaIa: function (sNome) {
			if (!sNome) {
				return "";
			}
			var ag = (this._agentes || []).filter(function (x) { return x.Nome === sNome || x.AgenteId === sNome; })[0];
			return ag ? ag.AgenteId : "";
		},

		// ---------- as saídas: o nome de uma IA leva à ficha e à investigação ----------

		onNomeIa: function (oEvent) {
			var oSrc = oEvent.getSource();
			var o = oSrc.getBindingContext("v").getObject();
			var that = this;
			if (this._oAcoes) {
				this._oAcoes.destroy();
			}
			var aBotoes = [];
			if (o.Cadastrada) {
				aBotoes.push(new Button({ text: "Ver a ficha em Regras e agentes", icon: "sap-icon://customer-briefing",
					press: function () { that._ficha(o.Agente); } }));
			}
			aBotoes.push(new Button({ text: "Investigar o que " + o.Nome + " está fazendo", icon: "sap-icon://inspection",
				press: function () { that._investigar(o.Agente); } }));
			aBotoes.push(new Button({ text: "Ver as ações no período", icon: "sap-icon://list",
				press: function () { that._abrirLinhas("O que " + o.Nome + " fez", "Cada chamada pela porta e cada entrada por fora desta IA no período.",
					function (x) { return x.Tipo !== "CASO" && x.Agente === o.Agente; }); } }));
			this._oAcoes = new ActionSheet({ title: o.Nome, showCancelButton: true, placement: "Bottom", buttons: aBotoes });
			this.getView().addDependent(this._oAcoes);
			this._oAcoes.openBy(oSrc);
		},
		_cruzar: function (sObjeto, sAcao, oParams) {
			var sHash = "#" + sObjeto + "-" + sAcao + (oParams ? "?" + new URLSearchParams(oParams).toString() : "");
			if (sap.ushell && sap.ushell.Container && sap.ushell.Container.getServiceAsync) {
				sap.ushell.Container.getServiceAsync("CrossApplicationNavigation").then(function (oNav) {
					oNav.toExternal({ target: { semanticObject: sObjeto, action: sAcao }, params: oParams || {} });
				});
			} else {
				window.open("/sap/bc/ui2/flp?sap-client=" + (this._cliente() || "") + sHash, "_blank");
			}
		},
		_ficha: function (sAgente) {
			this._cruzar("AigGuardrails", "manage", { agente: sAgente });
		},
		_investigar: function (sSujeito) {
			this._cruzar("AigInvestigacao", "display", { sujeito: sSujeito });
		},

		// ---------- os cartões abrem a lista que explica o número ----------

		onCard: function (oEvent) {
			var sCard = oEvent.getSource().data("card");
			var s = this._s;
			var r = this._r;
			if (sCard === "ias") {
				var aIas = this.oModel.getProperty("/ias").filter(function (i) { return i.Cadastrada && i.Problemas > 0; });
				this._abrir({ modo: "ias", ias: aIas, titulo: "IAs que passaram da regra " + r.quando, total: aIas.length,
					explica: "Uma IA passa da regra quando a porta barra um pedido dela (uma tabela, uma ferramenta ou um sistema que a regra não libera) " +
						"ou quando o Raio-X a vê entrando no SAP por fora da porta. Contam só as IAs cadastradas. Clique no nome para ver a ficha ou investigar." });
			} else if (sCard === "pct") {
				this._abrirLinhas("Ações fora da regra " + r.quando,
					"A conta: " + s.FORAPOL + " ações fora da regra (barradas e entradas por fora) ÷ " + s.ACOES + " ações no período = " + num(s.PCT) + "%. " +
					(s.LICENCA ? "As " + s.LICENCA + " chamadas barradas por falta de licença ficaram de fora da conta: são falha da licença do produto, não ação de IA." : ""),
					function (x) { return (x.Tipo === "BARRADA" && x.Agente !== "(sem licença)") || x.Tipo === "FORA"; });
			} else if (sCard === "chamadas") {
				this._abrirLinhas("Chamadas pela porta " + r.quando,
					"Chamada é cada pedido de ferramenta (tools/call) que uma IA fez pela porta MCP, mais o aperto de mão que a porta barrou. " +
					"Inclui as sem agente e as barradas por falta de licença. " + s.CHAMADA + " permitidas, " + s.BARRADA + " barradas" + (s.ERRO ? ", " + s.ERRO + " com erro." : "."),
					function (x) { return x.Tipo === "CHAMADA" || x.Tipo === "BARRADA" || x.Tipo === "ERRO"; });
			} else {
				var aGraves = this.oModel.getProperty("/casos").filter(function (c) { return c.gravidadeNum >= 2; });
				this._abrir({ modo: "casos", casos: aGraves, titulo: "Casos graves " + r.quando, total: aGraves.length,
					explica: "Um caso é uma pessoa, um usuário técnico ou uma IA num dia, com pelo menos um achado do Raio-X em aberto. " +
						"Grave é o caso com gravidade alta ou crítica. Abra um caso para ler o relato do dia." +
						(aGraves.length !== s.GRAVE ? " A lista foi lida agora (" + aGraves.length + "); o cartão conta " + s.GRAVE + ", da última atualização de hora em hora." : "") });
			}
		},
		onSelSerie: function (oEvent) {
			var aSel = oEvent.getParameter("data") || [];
			var oFrame = oEvent.getSource();
			if (!aSel.length) {
				return;
			}
			var t = this.oModel.getProperty("/serie")[aSel[0].data._context_row_number];
			setTimeout(function () { oFrame.vizSelection([], { clearSelection: true }); }, 300);
			if (!t) {
				return;
			}
			var bHora = this._r.dias === 1;
			this._abrirLinhas("O que aconteceu " + (bHora ? "às " + t.Rotulo : "em " + br(t.Chave)), "As chamadas, as entradas por fora e os casos do Raio-X neste ponto do gráfico.",
				function (x) { return bHora ? x.Hora === t.Chave : x.Dia === t.Chave; });
		},
		_abrirLinhas: function (sTitulo, sExplica, fFiltro) {
			var that = this;
			var aDet = this._linhas.filter(fFiltro).map(function (x) {
				return {
					Dia: x.Dia, Hora: x.Hora, DiaBr: br(x.Dia), HoraBr: x.Hora + "h",
					TipoTexto: (TIPO[x.Tipo] || { texto: x.Tipo }).texto, Estado: (TIPO[x.Tipo] || { estado: "None" }).estado,
					AgenteNome: x.AgenteNome || x.Agente,
					Motivo: x.Tipo === "CASO" ? "gravidade " + String(x.Motivo).toLowerCase() : (x.Tipo === "CHAMADA" ? "" : that._motivoTexto(x.Motivo)),
					Qtd: x.Qtd
				};
			}).sort(function (p, q) { return (q.Dia + q.Hora).localeCompare(p.Dia + p.Hora); });
			this._abrir({ modo: "linhas", linhas: aDet, titulo: sTitulo, explica: sExplica,
				total: aDet.reduce(function (n, x) { return n + x.Qtd; }, 0) });
		},
		_abrir: function (o) {
			this.oModel.setProperty("/det", Object.assign({ linhas: [], ias: [], casos: [] }, o));
			this.byId("dlgDetalhe").open();
		},
		onFecharDetalhe: function () {
			this.byId("dlgDetalhe").close();
		},

		onPeriodo: function () {
			if (this.oModel.getProperty("/periodo") === "1" && !this.oModel.getProperty("/dia")) {
				this.oModel.setProperty("/dia", hoje());
			}
			this.carregar();
		},

		// ---------- o gráfico ----------

		// Na primeira abertura pelo launchpad, o VizFrame se desenha enquanto a página ainda entra animada, com
		// largura zero, e fica em branco até o "Atualizar" (F6, 25/11). Redesenhar quando o dado chega e logo depois.
		_redesenhar: function () {
			var that = this;
			[50, 700, 2000].forEach(function (ms) {
				setTimeout(function () {
					var o = that.byId("vfSerie");
					if (o && o.getDomRef() && o.getDomRef().offsetWidth > 0) {
						o.invalidate();
					}
				}, ms);
			});
		},
		_configurarGrafico: function () {
			// plotArea.window do primeiro ao último ponto: as 24 horas e os 30 dias cabem sem barra de rolagem
			// (medido no UI5 1.108 na F6: um desenho só). isFixedDataPointSize fica fora: trava a página.
			this.byId("vfSerie").setVizProperties({
				title: { visible: false },
				legendGroup: { layout: { position: "bottom" } },
				valueAxis: { title: { visible: false } },
				categoryAxis: { title: { visible: false } },
				interaction: { selectability: { mode: "SINGLE" } },
				plotArea: { dataLabel: { visible: false }, colorPalette: CORES, marker: { visible: true, size: 6 },
					window: { start: "firstDataPoint", end: "lastDataPoint" } }
			});
		}
	});
});

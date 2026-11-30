sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/model/json/JSONModel",
	"sap/m/MessageToast",
	"sap/m/MessageBox",
	"sap/m/VBox",
	"sap/m/HBox",
	"sap/m/FlexBox",
	"sap/m/Text",
	"sap/m/Title",
	"sap/m/Switch",
	"sap/m/Button",
	"sap/m/Link",
	"sap/m/Input",
	"sap/m/Label",
	"sap/m/ObjectStatus",
	"sap/m/SegmentedButton",
	"sap/m/SegmentedButtonItem",
	"sap/m/TimePicker",
	"sap/ui/core/Icon",
	"sap/ui/core/CustomData",
	"sap/m/MenuButton",
	"sap/m/Menu",
	"sap/m/MenuItem",
	"sap/m/MessageStrip",
	"sap/m/CheckBox",
	"sap/m/RadioButton",
	"sap/m/Select",
	"sap/ui/core/Item",
	"sap/m/Dialog",
	"sap/suite/ui/microchart/HarveyBallMicroChart",
	"sap/suite/ui/microchart/HarveyBallMicroChartItem",
	"sap/suite/ui/microchart/ColumnMicroChart",
	"sap/suite/ui/microchart/ColumnMicroChartData",
	"sap/ui/core/format/NumberFormat",
	"sap/ui/core/format/DateFormat",
	"sap/base/strings/formatMessage",
	"sap/ui/core/format/ListFormat"
], function (Controller, JSONModel, MessageToast, MessageBox, VBox, HBox, FlexBox, Text, Title, Switch, Button, Link,
	Input, Label, ObjectStatus, SegmentedButton, SegmentedButtonItem, TimePicker, Icon, CustomData,
	MenuButton, Menu, MenuItem, MessageStrip, CheckBox, RadioButton, Select, Item, Dialog, HarveyBallMicroChart, HarveyBallMicroChartItem, ColumnMicroChart, ColumnMicroChartData,
	NumberFormat, DateFormat, formatMessage, ListFormat) {
	"use strict";
	// Item 7 (27/11/2026, i18n): todo texto que a pessoa le sai do i18n (pt no padrao e no i18n_pt, ingles no i18n_en),
	// pelo _t(chave, [args]); o numero e a hora saem pelo sap/ui/core/format no idioma da sessao. O texto que vem do ABAP
	// (titulo, porque, como, motivo, mensagem) o app so mostra.

	// Guardrails V2 (AI Governance, 26/11/2026): copia da V1 (aig.regras) com o que manda a APROVACAO_DAS_QUATRO_TELAS 1.1,
	// secao 2: a frase, os 4 numeros com micrografico, "Pedem atencao" (rota v2/atencao, ZCL_AIG_RG2), os modelos sem a lista
	// de codigos, os temas com "N de M ligadas", o cartao em 5 partes e o painel lateral da regra. A V1 nao muda.
	// Regras (AI Governance, 25/11/2026, A013): as regras de governança que valem para toda IA no SAP.
	// Tudo vem do serviço SICF /sap/bc/zaig/regras (ZCL_AIG_RG_HTTP): o catálogo, os modelos, o estado na
	// empresa, as exceções e as quebras em 7 dias. Toda mudança é gravada lá, com quem e quando.
	// 25/11/2026 (categorias e funções): nenhuma tela pede tabela. A regra da empresa é uma ou duas funções de IA
	// e o contexto; a aba Funções mostra o que cada uma faz; a aba Categorias mostra de onde o SAP tira cada
	// categoria e responde "em que categoria cai…?", de onde nasce a exceção.
	// 25/11/2026 (catálogo único): o catálogo inteiro, em três partes, pelo que a regra vigia: P, a IA na porta;
	// L, as pessoas e os usuários no log (o Raio-X); F, a IA por fora da porta. Um ID por regra, um interruptor,
	// uma exceção (de uma IA na P e na F; de um usuário SAP na L) e um rastro para todas.

	// P2: as rotas que gravam configuração (as mesmas do servidor, ZCL_AIG_RG_HTTP); seguem a SCC4
	var ROTAS_CONFIG = ["ligar", "efeito", "parametros", "modelo", "criar", "apagar", "excecao_categoria", "funcao"];
	// O efeito de cada regra da porta; o texto e a explicacao saem do i18n (efeito<Nome> e efeito<Nome>Explica)
	var EFEITO = {
		B: { chave: "efeitoBarrar", estado: "Error", icone: "sap-icon://decline" },
		A: { chave: "efeitoAlertar", estado: "Warning", icone: "sap-icon://alert" },
		M: { chave: "efeitoEsconder", estado: "Information", icone: "sap-icon://hide" },
		S: { chave: "efeitoSuspender", estado: "Error", icone: "sap-icon://locked" }
	};
	var COR_GRUPO = { IDENTIDADE: "azul", ONDE: "azul", DADO: "vermelho", ACAO: "laranja", VOLUME: "laranja", FORA: "vermelho", EMPRESA: "verde",
		L_LOGON: "azul", L_DADO: "vermelho", L_CODIGO: "laranja", L_CONTA: "vermelho", L_PADRAO: "laranja", L_SAUDE: "azul" };
	// O efeito de uma regra do log e da F01: o log conta o que já aconteceu, não barra
	var EFEITO_LOG = { chave: "efeitoViraCaso", chaveExplica: "efeitoLogExplica", estado: "Warning", icone: "sap-icon://inspection" };
	var EFEITO_FORA = { chave: "efeitoViraCaso", chaveExplica: "efeitoForaExplica", estado: "Error", icone: "sap-icon://journey-depart" };

	function cd(sChave, sValor) {
		return new CustomData({ key: sChave, value: sValor, writeToDom: true });
	}
	// O número no idioma da sessão
	var oNum = null;
	function numero(i) {
		if (!oNum) { oNum = NumberFormat.getIntegerInstance({ groupingEnabled: true }); }
		return oNum.format(i);
	}
	// [padrão, arg0, arg1...] -> o texto; número sai formatado, vazio vira ""
	function padrao(a) {
		var sPadrao = a[0];
		var aArgs = a.slice(1).map(function (x) {
			return typeof x === "number" ? numero(x) : (x === undefined || x === null ? "" : x);
		});
		return sPadrao ? formatMessage(sPadrao, aArgs) : "";
	}
	function hora(s) {
		s = String(s || "");
		return s.length >= 4 ? s.substr(0, 2) + ":" + s.substr(2, 2) : s;
	}

	return Controller.extend("aig.regrasv2.controller.Main", {

		onInit: function () {
			this.oModel = new JSONModel({ carregando: true, tela: "carregando", erroTexto: "", parcial: "", filtro: "atencao", vigiaSel: "todas", vigias: [], modelos: [], grupos: [], dias: [], diasBarr: [], agentes: [],
				layout: "OneColumn", painel: { id: "", titulo: "" },
				estado: {}, c: {}, q: {}, x: {}, a: {}, aba: "regras", funcoes: [], agentesSel: [],
				cat: { categorias: [] }, busca: { q: "", r: {}, msg: "" }, xc: {}, nf: {} });
			this.oModel.setSizeLimit(10000);
			this.getView().setModel(this.oModel, "v");
			this.carregar();
			this.carregarCategorias();
		},

		// ---------- o idioma: o texto, o número e a hora ----------

		// O texto do i18n; os números dos args saem formatados no idioma da sessão
		_t: function (sChave, aArgs) {
			if (!this._oBundle) {
				var oI18n = (this.getOwnerComponent() && this.getOwnerComponent().getModel("i18n")) || this.getView().getModel("i18n");
				this._oBundle = oI18n.getResourceBundle();
			}
			var that = this;
			return this._oBundle.getText(sChave, aArgs && aArgs.map(function (x) { return typeof x === "number" ? that._n(x) : x; }));
		},
		// O plural: a chave ...Um quando é 1, ...Muitos no resto
		_tn: function (sChave, iN, aArgs) {
			return this._t(sChave + (Number(iN) === 1 ? "Um" : "Muitos"), [iN].concat(aArgs || []));
		},
		_n: function (i) {
			return numero(i);
		},
		// Os formatters da view (não dependem do this): o primeiro valor é o padrão do i18n ({i18n>chave}), os outros os {0}, {1}...
		fmt: function () {
			return padrao(Array.prototype.slice.call(arguments));
		},
		// O plural na view: (n, padrão de 1, padrão de muitos)
		fmtPlural: function (iN, sUm, sMuitos) {
			return padrao([Number(iN) === 1 ? sUm : sMuitos, iN]);
		},
		// "3 chamadas em 7 dias, 1 barradas" do cartão da categoria
		fmtCatSub: function (iN, sUm, sMuitos, iBarr, sBarr) {
			var s = padrao([Number(iN) === 1 ? sUm : sMuitos, iN]);
			return iBarr ? s + ", " + padrao([sBarr, iBarr]) : s;
		},
		// A lista na view: (padrão com {0}, a lista, padrão quando vazia); a lista sai junta no idioma ("A, B e C" / "A, B and C")
		fmtLista: function (sPadrao, aLista, sVazio) {
			if (!aLista || !aLista.length) { return sVazio || ""; }
			return padrao([sPadrao, ListFormat.getInstance().format(aLista.map(String))]);
		},
		// O texto com valor só quando o valor existe: (valor, padrão com {0}, padrão quando não há)
		// (valor, padrão com {0}, padrão quando não há, o que vai no {0}: o próprio valor quando não vem)
		fmtSe: function (vValor, sPadrao, sSenao, vArg) {
			return vValor ? padrao([sPadrao, arguments.length > 3 ? vArg : vValor]) : (sSenao || "");
		},
		// "Tabela · pacote X · componente Y": só o que existe
		fmtObjeto: function (sTipo, sPacote, sPadPacote, sComp, sPadComp) {
			var a = [sTipo || ""];
			if (sPacote) { a.push(padrao([sPadPacote, sPacote])); }
			if (sComp) { a.push(padrao([sPadComp, sComp])); }
			return a.filter(Boolean).join(" · ");
		},
		fmtTamanho: function (a) {
			return (a || []).length;
		},
		_efTexto: function (oEf) { return this._t(oEf.chave); },
		_efExplica: function (oEf) { return this._t(oEf.chaveExplica || (oEf.chave + "Explica")); },

		// ---------- o serviço ----------

		_url: function (sRota) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return "/sap/bc/zaig/regras/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
		},
		_get: function (sRota) {
			return fetch(this._url(sRota), { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(this._json);
		},
		_post: function (sRota, oCorpo, sRequest) {
			// P2 (27/11/2026): a V2 se identifica (x-aig-v2) e, no mandante com gravação automática, manda a request escolhida
			var oCab = { Accept: "application/json", "Content-Type": "application/json", "X-Requested-With": "aig.regrasv2", "x-aig-v2": "X" };
			if (sRequest) { oCab["x-aig-request"] = sRequest; }
			return fetch(this._url(sRota), {
				method: "POST", credentials: "same-origin", body: JSON.stringify(oCorpo), headers: oCab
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
		_gravar: function (sRota, oCorpo) {
			var that = this;
			// P2 (27/11/2026, §9.5): a configuração segue a SCC4. FECHADO não grava; REQUEST pede a request antes; LIVRE avisa
			var oCust = this.oModel.getProperty("/cust") || {};
			var bConfig = ROTAS_CONFIG.indexOf(sRota) >= 0;
			if (bConfig && oCust.modo === "FECHADO") {
				MessageBox.warning(oCust.frase);
				return Promise.resolve();
			}
			var pReq = bConfig && oCust.modo === "REQUEST" ? this._escolherRequest(this._descricao(sRota, oCorpo)) : Promise.resolve("");
			return pReq.then(function (sReq) {
				if (sReq === null) { return null; }
				that.oModel.setProperty("/carregando", true);
				return that._post(sRota, oCorpo, sReq);
			}).then(function (r) {
				if (!r) { return r; }
				if (r.ok === false) {
					MessageBox.warning(r.mensagem);
				} else {
					MessageToast.show(r.mensagem + (r.aviso ? " " + r.aviso : "") + (r.request ? " " + that._t("reqNaRequest", [r.request]) : ""),
						{ duration: 5000, width: "32rem" });
				}
				return that.carregar().then(function () { return r; });
			}).catch(function (e) {
				that.oModel.setProperty("/carregando", false);
				MessageBox.error(e.message);
			});
		},

		// ---------- P2: a request de customizing (o diálogo, como no tile do Fiori) ----------

		_lerCust: function () {
			var m = this.oModel;
			return this._get("v2/cust").then(function (c) {
				m.setProperty("/cust", c);
				m.setProperty("/fechado", c.modo === "FECHADO");
			}).catch(function () {
				m.setProperty("/cust", { modo: "?" });
			});
		},
		_descricao: function (sRota, o) {
			var sQue = (o && (o.regra || o.modelo || o.objeto || o.titulo)) || "";
			var oEf = EFEITO[o && o.efeito];
			var mAcao = { ligar: this._t(o && o.ligada ? "reqAcaoLigar" : "reqAcaoDesligar"),
				efeito: this._t("reqAcaoEfeito", [oEf ? this._efTexto(oEf) : ""]),
				parametros: this._t("reqAcaoParametros"), modelo: this._t(o && o.ativar ? "reqAcaoAtivarModelo" : "reqAcaoDesativarModelo"),
				criar: this._t("reqAcaoCriar"), apagar: this._t("reqAcaoApagar"), excecao_categoria: this._t("reqAcaoExcecaoCategoria"),
				funcao: this._t("reqAcaoFuncao") };
			// "AI Governance" é o nome do produto: não se traduz
			return ("AI Governance: " + (sQue ? sQue + " " : "") + (mAcao[sRota] || sRota)).slice(0, 60);
		},
		// Devolve a request escolhida, ou null se a pessoa cancelou
		_escolherRequest: function (sDesc) {
			var that = this, c = this.oModel.getProperty("/cust") || {}, aReq = c.requests || [];
			return new Promise(function (fOk) {
				var bPodeNova = !!c.podeCriar;
				var oNova = new RadioButton({ text: that._t("reqCriarNova"), selected: bPodeNova, enabled: bPodeNova, groupName: "aigReq" });
				var oDesc = new Input({ value: sDesc, width: "100%", enabled: bPodeNova, maxLength: 60 });
				var oExiste = new RadioButton({ text: that._t("reqIncluirSua"), selected: !bPodeNova && aReq.length > 0, enabled: aReq.length > 0, groupName: "aigReq" });
				var oSel = new Select({ width: "100%", enabled: aReq.length > 0, items: aReq.map(function (r) {
					return new Item({ key: r.request, text: r.request + " · " + (r.descricao || that._t("reqSemDescricao")) });
				}) });
				var aConteudo = [new Text({ text: c.frase }).addStyleClass("sapUiSmallMarginBottom"), oNova, oDesc];
				if (!bPodeNova) { aConteudo.push(new Text({ text: c.semAutorizacao }).addStyleClass("aigNota")); }
				aConteudo.push(oExiste, oSel);
				if (!aReq.length) { aConteudo.push(new Text({ text: that._t("reqSemRequestAberta") }).addStyleClass("aigNota")); }
				var bFeito = false;
				var oDlg = new Dialog({ title: that._t("reqTitulo"), contentWidth: "30rem",
					content: [new VBox({ items: aConteudo }).addStyleClass("sapUiSmallMargin")],
					beginButton: new Button({ text: that._t("reqGravar"), type: "Emphasized", press: function () {
						if (oNova.getSelected()) {
							that._post("v2/cust/nova", { descricao: oDesc.getValue() }).then(function (r) {
								if (!r.request) { MessageBox.warning(r.mensagem || that._t("reqNaoCriou")); return; }
								bFeito = true; oDlg.close(); fOk(r.request);
							}).catch(function (e) { MessageBox.error(e.message); });
						} else if (oExiste.getSelected() && oSel.getSelectedKey()) {
							bFeito = true; oDlg.close(); fOk(oSel.getSelectedKey());
						} else {
							MessageToast.show(that._t("reqEscolha"));
						}
					} }),
					endButton: new Button({ text: that._t("comumCancelar"), press: function () { oDlg.close(); } }),
					afterClose: function () { oDlg.destroy(); if (!bFeito) { fOk(null); } }
				});
				that.getView().addDependent(oDlg);
				oDlg.open();
			});
		},

		// ---------- carregar e montar ----------

		carregar: function () {
			var that = this;
			this.oModel.setProperty("/carregando", true);
			// A V2 le tambem o "pede atencao" e a serie dos 7 dias de cada regra (ZCL_AIG_RG2, rota v2/atencao)
			var pAtencao = this._get("v2/atencao").catch(function () { return null; });
			this._lerCust();
			return Promise.all([this._get("catalogo"), pAtencao]).then(function (aR) {
				var d = aR[0], at = aR[1] || {}, bSemAtencao = !aR[1];
				// P6 (27/11/2026): sem a rota v2/atencao, "Pedem atenção" não é zero: é "não sei"
				that.oModel.setProperty("/parcial", bSemAtencao ? that._t("parcialAviso") : "");
				var mAt = {};
				(at.regras || []).forEach(function (x) { mAt[x.id] = x; });
				(d.grupos || []).forEach(function (g) {
					(g.regras || []).forEach(function (r) {
						var x = mAt[r.id] || {};
						r.atencao = !!x.atencao;
						r.frasesAtencao = x.frases || [];
						r.serie = (x.serie || []).map(Number);
						r.semana = x.semana !== undefined ? x.semana : r.quebras7;
						// O texto da V2 (a D4, ZAIG_RG_TXV2): sem codigo no titulo e no porque; o tecnico vai para o painel
						if (x.titulo) { r.titulo = x.titulo; }
						if (x.porque) { r.porque = x.porque; }
						if (x.como) { r.como = x.como; }
					});
				});
				var m = that.oModel;
				m.setProperty("/modelos", d.modelos || []);
				m.setProperty("/lidoEm", DateFormat.getTimeInstance({ style: "short" }).format(new Date()));
				m.setProperty("/grupos", d.grupos || []);
				m.setProperty("/vigias", d.vigias || []);
				m.setProperty("/dias", d.dias || []);
				m.setProperty("/diasBarr", (d.dias || []).map(function (x) { return { dia: x.dia, barradas: Number(x.barradas) || 0 }; }));
				m.setProperty("/agentes", d.agentes || []);
				m.setProperty("/funcoes", d.funcoes || []);
				m.setProperty("/agentesSel", [{ id: "", nome: that._t("assistenteTodasIas") }].concat((d.agentes || []).map(function (g) {
					return { id: g.id, nome: g.nome };
				})));
				var iAt = at.pedemAtencao || 0;
				m.setProperty("/c", { total: d.total, ligadas: d.ligadas, barradas: d.barradas7, alertas: d.alertas7, emBreve: d.emBreve,
					atencao: bSemAtencao ? "—" : iAt, ligadasSub: that._tn("tileProntas", d.total - d.ligadas - d.emBreve) });
				// O dia 1: nenhuma regra ligada; a tela leva a ativar o modelo Essencial
				m.setProperty("/tela", d.ligadas ? "ok" : "vazio");
				var aFrase = [that._t("fraseLigadas", [d.ligadas, d.total]), that._tn("fraseBarrou", d.barradas7), that._tn("fraseAlerta", d.alertas7)];
				if (bSemAtencao) { aFrase.push(that._t("fraseSemAtencao")); } else if (iAt > 0) { aFrase.push(that._tn("fraseAtencao", iAt)); }
				var sFrase = aFrase.join(" ");
				// Azul; laranja so quando alguma regra pede atencao (a barrada e o controle funcionando)
				m.setProperty("/estado", { frase: sFrase, tipo: (iAt > 0 || bSemAtencao) ? "Warning" : "Information" });
				if (!that._bFiltroInicial) {
					that._bFiltroInicial = true;
					m.setProperty("/filtro", iAt > 0 ? "atencao" : "ligadas");
				}
				that.montarGrupos();
				var sAberta = m.getProperty("/painel/id");
				if (sAberta) {
					that._montarPainel(sAberta);
				}
				m.setProperty("/carregando", false);
			}).catch(function (e) {
				// Rota caída: "não consegui ler", nunca "0 regras ligadas"
				that.oModel.setProperty("/carregando", false);
				that.oModel.setProperty("/tela", "erro");
				that.oModel.setProperty("/erroTexto", that._t("erroSapRespondeu", [String(e.message).replace(/\.?\s*$/, ".")]));
				that.oModel.setProperty("/estado", { frase: that._t("erroFrase"), tipo: "Warning" });
			});
		},

		_regra: function (sId) {
			var oAchou = null;
			(this.oModel.getProperty("/grupos") || []).forEach(function (g) {
				(g.regras || []).forEach(function (r) { if (r.id === sId) { oAchou = r; } });
			});
			return oAchou;
		},

		_passa: function (r, sFiltro) {
			if (sFiltro === "atencao") { return r.atencao; }
			if (sFiltro === "ligadas") { return r.ligada && r.disponivel; }
			return true;
		},

		_harvey: function (iParte, iTotal) {
			return new HarveyBallMicroChart({ size: "XS", total: iTotal || 1, showTotal: false, showFractions: false,
				items: [new HarveyBallMicroChartItem({ fraction: iParte, color: "Neutral" })] }).addStyleClass("sapUiTinyMarginBegin");
		},

		montarGrupos: function () {
			var oCaixa = this.byId("grupos");
			var sFiltro = this.oModel.getProperty("/filtro");
			var that = this;
			oCaixa.destroyItems();
			var sVigia = this.oModel.getProperty("/vigiaSel") || "todas";
			var aGrupos = this.oModel.getProperty("/grupos") || [];
			var iMostradas = 0;
			(this.oModel.getProperty("/vigias") || []).forEach(function (v) {
				if (sVigia !== "todas" && sVigia !== v.id) {
					return;
				}
				var aDoVigia = aGrupos.filter(function (g) { return g.vigia === v.id; });
				var iQuantas = 0;
				aDoVigia.forEach(function (g) { iQuantas += (g.regras || []).filter(function (r) { return that._passa(r, sFiltro); }).length; });
				if (!iQuantas) {
					return;
				}
				iMostradas += iQuantas;
				var iAt = 0;
				aDoVigia.forEach(function (g) { iAt += (g.regras || []).filter(function (r) { return r.atencao; }).length; });
				oCaixa.addItem(new HBox({ alignItems: "Center", items: [
					new Icon({ src: v.icone, size: "1.5rem", width: "2.75rem", height: "2.75rem" }).addStyleClass("aigIcoRedondo").addCustomData(cd("cor", "azul")),
					new VBox({ items: [
						new Title({ text: v.titulo, level: "H2" }).addStyleClass("aigVigiaTitulo"),
						new HBox({ alignItems: "Center", items: [
							new Text({ text: that._ligadasDe(v.ligadas, v.regras, iAt) }).addStyleClass("aigCartaoSub"),
							that._harvey(v.ligadas, v.regras)
						] })
					] }).addStyleClass("sapUiSmallMarginBegin")
				] }).addStyleClass("aigVigia").addCustomData(cd("vigia", v.id)));
				aDoVigia.forEach(function (g) {
					that._grupo(oCaixa, g, aGrupos.indexOf(g), sFiltro);
				});
			});
			if (!iMostradas) {
				oCaixa.addItem(new HBox({ alignItems: "Center", items: [
					new Icon({ src: "sap-icon://message-success", size: "1.25rem" }).addStyleClass("sapUiSmallMarginEnd"),
					new Text({ text: this._t(sFiltro === "atencao" ? "grupoNenhumaAtencao" : "grupoNenhumaFiltro") })
				] }).addStyleClass("sapUiMediumMarginTop"));
			}
		},

		// "3 de 5 ligadas · 1 pede atenção"
		_ligadasDe: function (iLig, iDe, iAt) {
			var s = this._t(Number(iDe) === 1 ? "grupoLigadasUm" : "grupoLigadasMuitos", [iLig, iDe]);
			return iAt ? s + " · " + this._tn("grupoAtencao", iAt) : s;
		},

		_grupo: function (oCaixa, g, iG, sFiltro) {
			var that = this;
			var aRegras = (g.regras || []).filter(function (r) { return that._passa(r, sFiltro); });
			if (!aRegras.length && !(g.id === "EMPRESA" && sFiltro === "todas")) {
				return;
			}
			var aTodas = g.regras || [];
			var iLig = aTodas.filter(function (r) { return r.ligada && r.disponivel; }).length;
			var iDisp = aTodas.filter(function (r) { return r.disponivel; }).length;
			var iAt = aTodas.filter(function (r) { return r.atencao; }).length;
			var oTopo = new HBox({ alignItems: "Center", items: [
				new Icon({ src: g.icone, size: "1.25rem", width: "2.25rem", height: "2.25rem" }).addStyleClass("aigIcoRedondo").addCustomData(cd("cor", COR_GRUPO[g.id])),
				new VBox({ items: [
					new Title({ text: g.titulo, level: "H3" }).addStyleClass("aigGrupoTitulo"),
					new HBox({ alignItems: "Center", items: [
						new Text({ text: that._ligadasDe(iLig, iDisp, iAt) }).addStyleClass("aigNota"),
						that._harvey(iLig, iDisp)
					] })
				] }).addStyleClass("sapUiSmallMarginBegin")
			] }).addStyleClass("sapUiMediumMarginTop");
			var oGrade = new FlexBox({ wrap: "Wrap" }).addStyleClass("aigGrade sapUiSmallMarginTop");
			aRegras.forEach(function (r) {
				oGrade.addItem(that._cartao(r));
			});
			if (g.id === "EMPRESA" && sFiltro === "todas") {
				oGrade.addItem(new VBox({ justifyContent: "Center", alignItems: "Center", items: [
					new Icon({ src: "sap-icon://add-activity", size: "2rem" }).addStyleClass("aigNovaIco"),
					new Text({ text: that._t(aRegras.length ? "grupoMaisUma" : "grupoEmpresaSem") }).addStyleClass("aigCartaoSub sapUiSmallMarginTop"),
					new Button({ text: that._t("cabCriarRegra"), type: "Emphasized", icon: "sap-icon://add", press: that.abrirAssistente.bind(that) }).addStyleClass("sapUiSmallMarginTop")
				] }).addStyleClass("aigCartao aigRegraCard aigNova"));
			}
			oCaixa.addItem(new VBox({ items: [oTopo, oGrade] }));
		},

		// O cartao da regra em 5 partes: (1) o icone e o titulo, com o ID pequeno e cinza no fim; (2) o interruptor com o
		// estado; (3) o sinal da semana; (4) "Por que existe" em uma linha; (5) o menu com Excecao e Ajustes.
		// O resto (efeito, parametros, como confere, de fabrica, antes, modelos, ultima mudanca, excecoes) mora no painel lateral.
		_cartao: function (r) {
			var that = this;
			var bSempre = r.id === "L00";
			var oEf = r.vigia === "L" ? EFEITO_LOG : (r.vigia === "F" ? EFEITO_FORA : (EFEITO[r.efeito] || EFEITO.B));
			var sEstado = !r.disponivel ? "breve" : (!r.ligada && !bSempre ? "desligada" : (r.vigia === "P" && r.efeito === "A" ? "alerta" : "barra"));
			var oCartao = new VBox().addStyleClass("aigCartao aigRegraCard aigV2Regra");
			oCartao.addCustomData(cd("estado2", sEstado));
			oCartao.addCustomData(cd("atencao", r.atencao ? "sim" : "nao"));

			// (1) o icone da funcao e o titulo de negocio, com o ID pequeno e cinza
			oCartao.addItem(new HBox({ alignItems: "Start", items: [
				new Icon({ src: (that._funcaoIcone(r) || "sap-icon://shield"), size: "1rem", width: "2rem", height: "2rem" }).addStyleClass("aigIcoRedondo"),
				new VBox({ items: [
					new HBox({ wrap: "Wrap", alignItems: "Baseline", items: [
						new Text({ text: r.titulo }).addStyleClass("aigCartaoTitulo"),
						new Text({ text: r.id }).addStyleClass("aigV2Id")
					] })
				] }).addStyleClass("aigTituloBox sapUiSmallMarginBegin")
			] }).addStyleClass("aigCartaoTopo"));

			// (2) o interruptor junto com o estado
			var sTextoEstado = !r.disponivel ? this._t("cartaoEmBreve") : (bSempre ? this._t("cartaoSempreLigada", [this._efTexto(oEf)]) :
				(r.ligada ? this._t("cartaoLigada", [r.vigia === "P" ? this._t(r.efeito === "A" ? "cartaoAlerta" : "cartaoBarra") : this._efTexto(oEf)]) :
					this._t("cartaoDesligada")));
			oCartao.addItem(new HBox({ alignItems: "Center", justifyContent: "SpaceBetween", items: [
				new Text({ text: sTextoEstado }).addStyleClass("aigV2Estado"),
				(r.disponivel && !bSempre) ? new Switch({ enabled: !that.oModel.getProperty("/fechado"), state: !!r.ligada,
					customTextOn: this._t("cartaoSim"), customTextOff: this._t("cartaoNao"),
					tooltip: this._t(r.ligada ? "cartaoDesligar" : "cartaoLigar"),
					change: function (e) { that._gravar("ligar", { regra: r.id, ligada: e.getParameter("state") }); } }) : new Text({ text: "" })
			] }).addStyleClass("sapUiTinyMarginTop"));

			// (3) o sinal da semana: a coluna dos 7 dias e o numero, em cor neutra
			var aSerie = (r.serie && r.serie.length) ? r.serie : [0, 0, 0, 0, 0, 0, 0];
			var iSemana = r.semana || 0;
			oCartao.addItem(new HBox({ alignItems: "Center", items: [
				new ColumnMicroChart({ size: "XS", width: "5rem", height: "1.5rem",
					columns: aSerie.map(function (n) { return new ColumnMicroChartData({ value: n, color: "Neutral" }); }) }),
				new Text({ text: iSemana === 0 ? this._t("cartaoSemanaNada") :
					this._tn(r.id === "P02" ? "cartaoSemanaIaDia" : (r.vigia === "L" ? "cartaoSemanaAchado" : "cartaoSemanaQuebra"), iSemana) })
					.addStyleClass("aigNota sapUiSmallMarginBegin")
			] }).addStyleClass("sapUiTinyMarginTop"));

			// O motivo do "pede atencao", quando houver
			if (r.atencao && r.frasesAtencao.length) {
				oCartao.addItem(new ObjectStatus({ text: r.frasesAtencao.join(" · "), icon: "sap-icon://flag", state: "Warning" }).addStyleClass("sapUiTinyMarginTop"));
			}

			// (4) "Por que existe" em uma linha, com a norma em cinza
			oCartao.addItem(new VBox({ items: [
				new Text({ text: r.porque, maxLines: 2 }),
				new Text({ text: r.referencia, maxLines: 1 }).addStyleClass("aigRef")
			] }).addStyleClass("aigV2Porque sapUiTinyMarginTop"));

			// (5) o menu: Excecao e Ajustes
			var oMenu = new Menu({ items: [
				new MenuItem({ text: this._t("cartaoAjustes"), icon: "sap-icon://action-settings", press: function () { that.abrirPainel(r.id); } })
			] });
			if (r.disponivel && !bSempre) {
				oMenu.addItem(new MenuItem({ text: this._t("cartaoExcecao"), icon: "sap-icon://add-employee", press: function () { that.abrirExcecao(r); } }));
			}
			oMenu.addItem(new MenuItem({ text: this._t("cartaoQuebras"), icon: "sap-icon://history", press: function () { that.abrirQuebras(r); } }));
			oCartao.addItem(new HBox({ justifyContent: "End", items: [
				new MenuButton({ icon: "sap-icon://overflow", type: "Transparent", tooltip: this._t("cartaoMais"), menu: oMenu })
			] }));
			// O clique no cartao abre o painel lateral (o interruptor e o menu nao)
			oCartao.attachBrowserEvent("click", function (e) {
				if (!(e.target.closest && e.target.closest(".sapMSwt, .sapMMenuBtn, .sapMBtn"))) {
					that.abrirPainel(r.id);
				}
			});
			return oCartao;
		},

		_funcaoIcone: function (r) {
			var aF = this.oModel.getProperty("/funcoes") || [];
			var oF = aF.filter(function (f) { return f.titulo === r.funcaoTitulo; })[0];
			return oF ? oF.icone : null;
		},

		// ---------- o painel lateral da regra ----------

		abrirPainel: function (sId) {
			this.oModel.setProperty("/painel/id", sId);
			this._montarPainel(sId);
			this.oModel.setProperty("/layout", "TwoColumnsBeginExpanded");
		},
		fecharPainel: function () {
			this.oModel.setProperty("/layout", "OneColumn");
			this.oModel.setProperty("/painel/id", "");
		},

		_montarPainel: function (sId) {
			var that = this;
			var r = this._regra(sId);
			var oP = this.byId("painelRegra");
			oP.destroyItems();
			if (!r) {
				return;
			}
			var bSempre = r.id === "L00";
			var oEf = r.vigia === "L" ? EFEITO_LOG : (r.vigia === "F" ? EFEITO_FORA : (EFEITO[r.efeito] || EFEITO.B));
			this.oModel.setProperty("/painel/titulo", r.titulo + " (" + r.id + ")");
			if (r.vigia === "L") {
				oP.addItem(new Text({ text: this._t("painelFonteLog") }).addStyleClass("aigNota sapUiSmallMarginBottom"));
			}
			if (r.atencao && r.frasesAtencao.length) {
				oP.addItem(new MessageStrip({ text: this._t("painelPedeAtencao", [r.frasesAtencao.join(" · ")]), type: "Warning", showIcon: true }).addStyleClass("sapUiSmallMarginBottom"));
			}
			// O efeito
			oP.addItem(new Text({ text: this._t("painelEfeito") }).addStyleClass("aigRotulo"));
			var aEfeitos = (r.efeitos || "B").split("");
			if (r.disponivel && aEfeitos.length > 1 && r.vigia === "P") {
				var oSeg = new SegmentedButton({ enabled: !that.oModel.getProperty("/fechado"), selectedKey: r.efeito, selectionChange: function (e) {
					that._gravar("efeito", { regra: r.id, efeito: e.getParameter("item").getKey() });
				} });
				aEfeitos.forEach(function (k) {
					oSeg.addItem(new SegmentedButtonItem({ key: k, text: that._efTexto(EFEITO[k]), icon: EFEITO[k].icone }));
				});
				oP.addItem(oSeg);
			} else {
				oP.addItem(new ObjectStatus({ text: this._efTexto(oEf), icon: oEf.icone, state: "None" }));
			}
			oP.addItem(new Text({ text: this._efExplica(oEf) }).addStyleClass("aigNota sapUiTinyMarginTop"));

			// Os parametros, com Gravar
			if (r.params && r.params.length && r.disponivel) {
				oP.addItem(new Text({ text: this._t("painelParametros") }).addStyleClass("aigRotulo"));
				var aCampos = [];
				r.params.forEach(function (p) {
					// 9.1 (27/11/2026): a lista de tipos de usuário (B,S) vira caixas de marcar com o nome, não texto livre
					var bTipos = p.tipo === "L" && /^[ABCLS](,[ABCLS])*$/.test(String(p.valor || p.recomendado || "").replace(/\s/g, ""));
					if (bTipos) {
						var aMarc = String(p.valor || "").replace(/\s/g, "").split(",");
						var aCx = [["B", "painelTipoSistema"], ["S", "painelTipoServico"], ["A", "painelTipoDialogo"]].map(function (t) {
							return new CheckBox({ enabled: !that.oModel.getProperty("/fechado"), text: that._t(t[1]), selected: aMarc.indexOf(t[0]) >= 0 }).data("tipo", t[0]);
						});
						var oGrupo = new HBox({ wrap: "Wrap", items: aCx });
						oGrupo.getValue = function () {
							return aCx.filter(function (c) { return c.getSelected(); }).map(function (c) { return c.data("tipo"); }).join(",");
						};
						aCampos.push({ param: p.param, campo: oGrupo });
						oP.addItem(new VBox({ items: [
							new Label({ text: that._t(p.valor !== p.recomendado ? "painelRecomendadoTipos" : "painelRecomendadoIgual", [p.titulo]), wrapping: true }),
							oGrupo,
							new Text({ text: that._t("painelTiposAjuda") }).addStyleClass("aigNota")
						] }).addStyleClass("sapUiTinyMarginTop"));
						return;
					}
					var oCampo = p.tipo === "H" ?
						new TimePicker({ editable: !that.oModel.getProperty("/fechado"), value: hora(p.valor), valueFormat: "HH:mm", displayFormat: "HH:mm", width: "8rem" }) :
						new Input({ editable: !that.oModel.getProperty("/fechado"), value: p.valor, type: p.tipo === "N" ? "Number" : "Text", width: p.tipo === "L" ? "100%" : "8rem" });
					aCampos.push({ param: p.param, campo: oCampo });
					oP.addItem(new VBox({ items: [
						new Label({ text: p.valor !== p.recomendado ? that._t("painelRecomendado", [p.titulo, p.tipo === "H" ? hora(p.recomendado) : String(p.recomendado)]) :
							that._t("painelRecomendadoIgual", [p.titulo]), wrapping: true }),
						oCampo,
						p.ajuda ? new Text({ text: p.ajuda }).addStyleClass("aigNota") : new Text({ text: "" })
					] }).addStyleClass("sapUiTinyMarginTop"));
				});
				oP.addItem(new HBox({ justifyContent: "End", items: [
					new Button({ text: this._t("painelGravar"), icon: "sap-icon://save", type: "Emphasized", visible: !that.oModel.getProperty("/fechado"), press: function () {
						that._gravar("parametros", { regra: r.id, params: aCampos.map(function (c) {
							return { param: c.param, valor: c.campo.getValue() };
						}) });
					} })
				] }).addStyleClass("sapUiTinyMarginTop"));
			}

			// Como confere, de fabrica, antes, os modelos e a ultima mudanca (o detalhe tecnico)
			oP.addItem(new Text({ text: this._t(r.vigia === "L" ? "painelComoRaioX" : (r.vigia === "F" ? "painelComoFora" : "painelComoPorta")) }).addStyleClass("aigRotulo"));
			oP.addItem(new Text({ text: r.como }));
			oP.addItem(new Text({ text: this._t("painelPorque") }).addStyleClass("aigRotulo"));
			oP.addItem(new Text({ text: r.porque }));
			oP.addItem(new Text({ text: r.referencia }).addStyleClass("aigRef"));
			var aFicha = [];
			if (!r.empresa) { aFicha.push(this._t(bSempre ? "painelSempreLigada" : (r.ligadaFabrica ? "painelFabricaLigada" : "painelFabricaDesligada"))); }
			if (r.antes) { aFicha.push(this._t("painelAntes", [r.antes])); }
			if (r.gravidade) {
				// A gravidade vem como código (BAIXA, MEDIA, ALTA, CRITICA); o nome sai do i18n
				var sGrav = String(r.gravidade).toUpperCase();
				aFicha.push(/^(BAIXA|MEDIA|ALTA|CRITICA)$/.test(sGrav) ? this._t("painelGravidade" + sGrav) : this._t("painelGravidade", [r.gravidade]));
			}
			if (r.funcaoTitulo) { aFicha.push(this._t("painelFuncao", [r.funcaoTitulo])); }
			if (r.modelos && r.modelos.length) {
				var aMod = this.oModel.getProperty("/modelos") || [];
				aFicha.push(this._t("painelNosModelos", [r.modelos.map(function (id) {
					var o = aMod.filter(function (m) { return m.id === id; })[0];
					return o ? o.titulo : id;
				}).join(", ")]));
			}
			if (r.alteradoPor) { aFicha.push(this._t("painelUltimaMudanca", [r.alteradoPor, r.alteradoEm])); }
			oP.addItem(new Text({ text: this._t("painelFicha") }).addStyleClass("aigRotulo"));
			aFicha.forEach(function (s) { oP.addItem(new Text({ text: s }).addStyleClass("aigNota")); });

			// As excecoes
			oP.addItem(new HBox({ alignItems: "Center", justifyContent: "SpaceBetween", items: [
				new Text({ text: this._t("painelExcecoes") }).addStyleClass("aigRotulo"),
				(r.disponivel && !bSempre) ? new Button({ text: this._t("painelNovaExcecao"), icon: "sap-icon://add-employee", type: "Transparent", press: function () { that.abrirExcecao(r); } }) : new Text({ text: "" })
			] }));
			if (!(r.excecoes || []).length) {
				oP.addItem(new Text({ text: this._t("painelNenhumaExcecao") }).addStyleClass("aigNota"));
			}
			(r.excecoes || []).forEach(function (x) {
				oP.addItem(new HBox({ alignItems: "Center", items: [
					new ObjectStatus({ text: x.vencida ? that._t("painelExcecaoVencida", [x.agente]) : that._t("painelExcecaoAte", [x.agente, x.validoAte]),
						icon: "sap-icon://employee-rejections", state: x.vencida ? "Warning" : "None" }),
					new Text({ text: x.motivo }).addStyleClass("aigNota sapUiSmallMarginBegin aigTituloBox"),
					new Button({ icon: "sap-icon://decline", type: "Transparent", tooltip: that._t("painelRetirarExcecao"), press: function () {
						that._gravar("excecao", { regra: r.id, agente: x.agente, remover: true });
					} })
				] }).addStyleClass("aigExcecao"));
			});
			oP.addItem(new HBox({ justifyContent: "SpaceBetween", items: [
				new Link({ text: this._t("painelVerQuebras"), press: function () { that.abrirQuebras(r); } }),
				r.empresa ? new Button({ text: this._t("painelApagar"), icon: "sap-icon://delete", type: "Transparent", press: function () {
					MessageBox.confirm(that._t("painelApagarConfirma", [r.titulo]), { onClose: function (a) {
						if (a === MessageBox.Action.OK) { that.fecharPainel(); that._gravar("apagar", { regra: r.id }); }
					} });
				} }) : new Text({ text: "" })
			] }).addStyleClass("sapUiMediumMarginTop"));
		},

		onTile: function (oEvt) {
			var sFiltro = oEvt.getSource().data("filtro");
			this.oModel.setProperty("/filtro", sFiltro);
			this.oModel.setProperty("/vigiaSel", "todas");
			this.montarGrupos();
			var oG = this.byId("grupos");
			setTimeout(function () { if (oG.getDomRef()) { oG.getDomRef().scrollIntoView({ behavior: "smooth" }); } }, 50);
		},

		irModelos: function () {
			this.oModel.setProperty("/aba", "regras");
			var o = this.byId("tituloModelos");
			setTimeout(function () { if (o.getDomRef()) { o.getDomRef().scrollIntoView({ behavior: "smooth" }); } }, 50);
		},

		onVigia: function () {
			this.montarGrupos();
		},

		irPara: function () {
			var oGrupos = this.byId("grupos");
			if (oGrupos.getDomRef()) { oGrupos.getDomRef().scrollIntoView({ behavior: "smooth" }); }
		},

		// ---------- os modelos ----------

		// P6: o dia 1, sem regra ligada, leva a ativar o modelo Essencial
		onAtivarEssencial: function () {
			var that = this;
			var oEss = (this.oModel.getProperty("/modelos") || []).filter(function (x) { return /essencial/i.test(x.titulo || x.id); })[0];
			if (!oEss) { this.irModelos(); return; }
			MessageBox.confirm(this._t("modelosAtivarEssencialConfirma", [oEss.titulo, (oEss.regras || []).length]), { onClose: function (a) {
				if (a === MessageBox.Action.OK) { that._gravar("modelo", { modelo: oEss.id, ativar: true }); }
			} });
		},
		onModelo: function (e) {
			var m = e.getSource().getBindingContext("v").getObject();
			var that = this;
			var sTexto = m.ativo ? this._t("modelosDesativarConfirma", [m.titulo]) :
				this._t("modelosAtivarConfirma", [m.titulo, m.regras.length]);
			MessageBox.confirm(sTexto, { onClose: function (a) {
				if (a === MessageBox.Action.OK) { that._gravar("modelo", { modelo: m.id, ativar: !m.ativo }); }
			} });
		},

		// ---------- as quebras ----------

		abrirQuebras: function (r) {
			var that = this;
			this.oModel.setProperty("/q", { titulo: r.id + " · " + r.titulo, sub: this._t("quebrasCarregando"), quebras: [], historico: [] });
			this.byId("dlgQuebras").open();
			this._get("quebras?regra=" + encodeURIComponent(r.id)).then(function (d) {
				var iN = (d.quebras || []).length;
				that.oModel.setProperty("/q/quebras", d.quebras || []);
				that.oModel.setProperty("/q/historico", d.historico || []);
				that.oModel.setProperty("/q/sub", that._tn(r.vigia === "L" ? "quebrasSubAchados" : "quebrasSubQuebras", iN) + " " +
					that._t(r.vigia === "F" ? "quebrasExplicaF" : (r.vigia === "L" ? "quebrasExplicaL" : "quebrasExplicaP")));
			}).catch(function (e) { MessageBox.error(e.message); });
		},

		// ---------- as exceções ----------

		abrirExcecao: function (r) {
			var d = new Date(); d.setDate(d.getDate() + 30);
			this.oModel.setProperty("/x", { regra: r.id, agente: "", motivo: "", log: r.vigia === "L",
				validoAte: d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0") });
			this.byId("dlgExcecao").open();
		},
		gravarExcecao: function () {
			var x = Object.assign({}, this.oModel.getProperty("/x"));
			delete x.log;
			var that = this;
			this._gravar("excecao", x).then(function (r) {
				if (r && r.ok) { that.byId("dlgExcecao").close(); }
			});
		},

		// ---------- as abas: as funções e as categorias ----------

		onAba: function (e) {
			var sAba = e.getParameter("key");
			if ((sAba === "categorias") && !(this.oModel.getProperty("/cat/categorias") || []).length) {
				this.carregarCategorias();
			}
		},
		carregarCategorias: function () {
			var that = this;
			return this._get("categorias").then(function (d) {
				that.oModel.setProperty("/cat", d);
				return d;
			}).catch(function (e) { MessageBox.error(that._t("categoriasErro", [e.message])); });
		},
		onClassificar: function () {
			var m = this.oModel, q = (m.getProperty("/busca/q") || "").trim();
			if (q.length < 2) { return; }
			m.setProperty("/busca/msg", this._t("categoriasPerguntando"));
			this._get("classificar?objeto=" + encodeURIComponent(q)).then(function (d) {
				var oCat = (m.getProperty("/cat/categorias") || []).filter(function (c) { return c.id === d.categoria; })[0] || {};
				m.setProperty("/busca/r", d.ok ? d : {});
				m.setProperty("/busca/sensivel", !!oCat.sensivel);
				m.setProperty("/busca/msg", d.ok ? "" : d.mensagem);
			}).catch(function (e) { m.setProperty("/busca/msg", e.message); });
		},
		abrirExcecaoCat: function () {
			var m = this.oModel, r = m.getProperty("/busca/r"), that = this;
			if (r.excecao) {
				MessageBox.confirm(this._t("categoriasTirarConfirma", [r.objeto]), { onClose: function (a) {
					if (a === MessageBox.Action.OK) {
						that._gravar("excecao_categoria", { objeto: r.objeto, remover: true }).then(function () {
							that.carregarCategorias(); that.onClassificar();
						});
					}
				} });
				return;
			}
			m.setProperty("/xc", { objeto: r.objeto, atual: r.titulo, categoria: r.categoria, motivo: "" });
			this.byId("dlgExcCat").open();
		},
		gravarExcecaoCat: function () {
			var that = this, x = this.oModel.getProperty("/xc");
			this._gravar("excecao_categoria", { objeto: x.objeto, categoria: x.categoria, motivo: x.motivo }).then(function (r) {
				if (r && r.ok) {
					that.byId("dlgExcCat").close();
					that.carregarCategorias();
					that.onClassificar();
				}
			});
		},
		abrirFuncao: function () {
			var m = this.oModel, that = this;
			var fAbrir = function () {
				m.setProperty("/nf", { titulo: "", descricao: "",
					cats: (m.getProperty("/cat/categorias") || []).filter(function (c) { return c.id !== "SEM"; })
						.map(function (c) { return { id: c.id, titulo: c.titulo, sel: false }; }),
					ferr: [{ id: "sap_ler_tabela", titulo: that._t("funcaoFerrLer"), sel: true }, { id: "sap_descrever_tabela", titulo: that._t("funcaoFerrEstrutura"), sel: true },
						{ id: "sap_ler_fonte", titulo: that._t("funcaoFerrFonte"), sel: false }, { id: "sap_buscar_objeto", titulo: that._t("funcaoFerrBuscar"), sel: false }] });
				that.byId("dlgFuncao").open();
			};
			if ((m.getProperty("/cat/categorias") || []).length) { fAbrir(); } else { this.carregarCategorias().then(fAbrir); }
		},
		criarFuncao: function () {
			var that = this, f = this.oModel.getProperty("/nf");
			this._gravar("funcao", { titulo: f.titulo, descricao: f.descricao,
				categorias: f.cats.filter(function (c) { return c.sel; }).map(function (c) { return c.id; }),
				ferramentas: f.ferr.filter(function (c) { return c.sel; }).map(function (c) { return c.id; }) }).then(function (r) {
				if (r && r.ok) { that.byId("dlgFuncao").close(); }
			});
		},
		apagarFuncao: function (e) {
			var f = e.getSource().getBindingContext("v").getObject(), that = this;
			MessageBox.confirm(this._t("funcoesApagarConfirma", [f.titulo]), { onClose: function (a) {
				if (a === MessageBox.Action.OK) { that._gravar("funcao", { funcao: f.id, remover: true }); }
			} });
		},

		// ---------- o assistente: a regra por função ----------

		abrirAssistente: function () {
			this.oModel.setProperty("/a", { funcao1: "", funcao2: "", titulo1: "", titulo2: "", agente: "", sistema: "",
				horaDe: "", horaAte: "", volume: 0, efeito: "B", titulo: "", porque: "", frase: "", pegou: "" });
			var oWiz = this.byId("wiz");
			oWiz.discardProgress(this.byId("passo1"));
			this.byId("dlgAssistente").open();
		},
		// Marca até duas funções: a primeira e a segunda (a combinação); a terceira troca a segunda
		onEscolherFuncao: function (e) {
			var m = this.oModel, a = m.getProperty("/a");
			var f = e.getSource().getBindingContext("v").getObject();
			var bSel = e.getParameter("selected");
			if (bSel) {
				if (!a.funcao1) { a.funcao1 = f.id; } else if (a.funcao1 !== f.id) { a.funcao2 = f.id; }
			} else if (a.funcao1 === f.id) {
				a.funcao1 = a.funcao2; a.funcao2 = "";
			} else if (a.funcao2 === f.id) {
				a.funcao2 = "";
			}
			var aF = m.getProperty("/funcoes") || [];
			var fTit = function (id) { return (aF.filter(function (x) { return x.id === id; })[0] || {}).titulo || ""; };
			a.titulo1 = fTit(a.funcao1);
			a.titulo2 = fTit(a.funcao2);
			m.setProperty("/a", a);
			m.refresh(true);
			this.onCondicao();
		},
		onForaExpediente: function () {
			this.oModel.setProperty("/a/horaDe", "20:00");
			this.oModel.setProperty("/a/horaAte", "07:00");
			this.onCondicao();
		},
		onDiaTodo: function () {
			this.oModel.setProperty("/a/horaDe", "");
			this.oModel.setProperty("/a/horaAte", "");
			this.onCondicao();
		},
		onCondicao: function () {
			var a = this.oModel.getProperty("/a");
			clearTimeout(this._tMontar);
			if (a.funcao1) { this._tMontar = setTimeout(this._montar.bind(this), 350); } else { this.oModel.setProperty("/a/frase", ""); }
		},
		onEfeitoAssistente: function (e) {
			this.oModel.setProperty("/a/efeito", e.getParameter("selectedIndex") === 1 ? "A" : "B");
			this._montar();
		},
		onCompletar: function () {
			this._montar();
		},
		_corpo: function () {
			var a = this.oModel.getProperty("/a");
			return { funcao1: a.funcao1, funcao2: a.funcao2, agente: a.agente, sistema: a.sistema, horaDe: a.horaDe, horaAte: a.horaAte,
				volume: +a.volume || 0, efeito: a.efeito, titulo: a.titulo, porque: a.porque };
		},
		_montar: function () {
			var that = this;
			if (!this.oModel.getProperty("/a/funcao1")) { return; }
			this._post("montar", this._corpo()).then(function (d) {
				that.oModel.setProperty("/a/frase", d.ok ? d.frase : "");
				that.oModel.setProperty("/a/pegou", d.mensagem ? d.mensagem :
					(d.exemplos && d.exemplos.length ? that._t("assistentePegouExemplos", [Number(d.pegaria) || 0, Number(d.agentes) || 0, d.exemplos.slice(0, 3).join("; ")]) :
						that._t("assistentePegou", [Number(d.pegaria) || 0, Number(d.agentes) || 0])));
			}).catch(function () { /* o resumo do assistente é só uma ajuda */ });
		},
		criarRegra: function () {
			var that = this;
			this._gravar("criar", this._corpo()).then(function (r) {
				if (r && r.ok) { that.byId("dlgAssistente").close(); }
			});
		},

		fechar: function (e) {
			var o = e.getSource();
			while (o && !o.isA("sap.m.Dialog")) { o = o.getParent(); }
			if (o) { o.close(); }
		}
	});
});

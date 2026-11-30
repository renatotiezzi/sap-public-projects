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
	"sap/ui/core/CustomData"
], function (Controller, JSONModel, MessageToast, MessageBox, VBox, HBox, FlexBox, Text, Title, Switch, Button, Link,
	Input, Label, ObjectStatus, SegmentedButton, SegmentedButtonItem, TimePicker, Icon, CustomData) {
	"use strict";

	// Regras (AI Governance, 25/11/2026, A013): as regras de governança que valem para toda IA no SAP.
	// Tudo vem do serviço SICF /sap/bc/zaig/regras (ZCL_AIG_RG_HTTP): o catálogo, os modelos, o estado na
	// empresa, as exceções e as quebras em 7 dias. Toda mudança é gravada lá, com quem e quando.
	// 25/11/2026 (categorias e funções): nenhuma tela pede tabela. A regra da empresa é uma ou duas funções de IA
	// e o contexto; a aba Funções mostra o que cada uma faz; a aba Categorias mostra de onde o SAP tira cada
	// categoria e responde "em que categoria cai…?", de onde nasce a exceção.
	// 25/11/2026 (catálogo único): o catálogo inteiro, em três partes, pelo que a regra vigia: P, a IA na porta;
	// L, as pessoas e os usuários no log (o Raio-X); F, a IA por fora da porta. Um ID por regra, um interruptor,
	// uma exceção (de uma IA na P e na F; de um usuário SAP na L) e um rastro para todas.

	var EFEITO = {
		B: { texto: "Barrar", estado: "Error", icone: "sap-icon://decline", explica: "A porta recusa a chamada, e o pedido não sai do SAP." },
		A: { texto: "Alertar", estado: "Warning", icone: "sap-icon://alert", explica: "A chamada passa, mas vira um risco no Painel e entra na fila do Investigador." },
		M: { texto: "Esconder", estado: "Information", icone: "sap-icon://hide", explica: "A resposta sai com o campo mascarado (***)." },
		S: { texto: "Suspender", estado: "Error", icone: "sap-icon://locked", explica: "No teto, a IA é suspensa e o caso vira risco." }
	};
	var COR_GRUPO = { IDENTIDADE: "azul", ONDE: "azul", DADO: "vermelho", ACAO: "laranja", VOLUME: "laranja", FORA: "vermelho", EMPRESA: "verde",
		L_LOGON: "azul", L_DADO: "vermelho", L_CODIGO: "laranja", L_CONTA: "vermelho", L_PADRAO: "laranja", L_SAUDE: "azul" };
	// O efeito de uma regra do log e da F01: o log conta o que já aconteceu, não barra
	var EFEITO_LOG = { texto: "Vira caso", estado: "Warning", icone: "sap-icon://inspection",
		explica: "O Raio-X grava o achado de hora em hora; ele aparece no Monitor, na Investigação e no Painel. O log não barra: conta o que já aconteceu." };
	var EFEITO_FORA = { texto: "Vira caso", estado: "Error", icone: "sap-icon://journey-depart",
		explica: "A IA que aparece no log por outro caminho vira caso; com o bloqueio ligado na configuração, ela é suspensa." };

	function cd(sChave, sValor) {
		return new CustomData({ key: sChave, value: sValor, writeToDom: true });
	}
	function hora(s) {
		s = String(s || "");
		return s.length >= 4 ? s.substr(0, 2) + ":" + s.substr(2, 2) : s;
	}

	return Controller.extend("aig.regras.controller.Main", {

		onInit: function () {
			this.oModel = new JSONModel({ carregando: true, filtro: "todas", vigiaSel: "todas", vigias: [], modelos: [], grupos: [], dias: [], agentes: [],
				estado: {}, c: {}, q: {}, x: {}, a: {}, aba: "regras", funcoes: [], agentesSel: [],
				cat: { categorias: [] }, busca: { q: "", r: {}, msg: "" }, xc: {}, nf: {} });
			this.oModel.setSizeLimit(10000);
			this.getView().setModel(this.oModel, "v");
			this.carregar();
			this.carregarCategorias();
		},

		// ---------- o serviço ----------

		_url: function (sRota) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return "/sap/bc/zaig/regras/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
		},
		_get: function (sRota) {
			return fetch(this._url(sRota), { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(this._json);
		},
		_post: function (sRota, oCorpo) {
			return fetch(this._url(sRota), {
				method: "POST", credentials: "same-origin", body: JSON.stringify(oCorpo),
				headers: { Accept: "application/json", "Content-Type": "application/json", "X-Requested-With": "aig.regras" }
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
			this.oModel.setProperty("/carregando", true);
			return this._post(sRota, oCorpo).then(function (r) {
				if (r.ok === false) {
					MessageBox.warning(r.mensagem);
				} else {
					MessageToast.show(r.mensagem, { duration: 4000, width: "30rem" });
				}
				return that.carregar().then(function () { return r; });
			}).catch(function (e) {
				that.oModel.setProperty("/carregando", false);
				MessageBox.error(e.message);
			});
		},

		// ---------- carregar e montar ----------

		carregar: function () {
			var that = this;
			this.oModel.setProperty("/carregando", true);
			return this._get("catalogo").then(function (d) {
				var m = that.oModel;
				m.setProperty("/modelos", d.modelos || []);
				m.setProperty("/grupos", d.grupos || []);
				m.setProperty("/vigias", d.vigias || []);
				m.setProperty("/dias", d.dias || []);
				m.setProperty("/agentes", d.agentes || []);
				m.setProperty("/funcoes", d.funcoes || []);
				m.setProperty("/agentesSel", [{ id: "", nome: "Todas as IAs" }].concat((d.agentes || []).map(function (g) {
					return { id: g.id, nome: g.id + ": " + g.nome };
				})));
				m.setProperty("/c", { total: d.total, ligadas: d.ligadas, barradas: d.barradas7, alertas: d.alertas7, emBreve: d.emBreve,
					log: d.log7, fora: d.fora7,
					ligadasSub: (d.total - d.ligadas - d.emBreve) + " prontas para ligar" });
				m.setProperty("/rodape", "Sistema " + d.sistema + " · atualizado em " + d.agora + " · " + d.usuario);
				var sFrase = d.ligadas + " de " + d.total + " regras ligadas, num catálogo só: na porta, no log e por fora";
				var sSub = "Nos últimos 7 dias: na porta, " + d.barradas7 + " chamadas barradas e " + d.alertas7 +
					" que passaram com alerta; no log, " + d.log7 + " achados do Raio-X; por fora da porta, " + d.fora7 + ".";
				m.setProperty("/estado", { frase: sFrase + ".", sub: sSub, cor: d.barradas7 > 0 ? "laranja" : "verde" });
				that.montarGrupos();
				m.setProperty("/carregando", false);
			}).catch(function (e) {
				that.oModel.setProperty("/carregando", false);
				MessageBox.error("Não consegui ler as regras: " + e.message);
			});
		},

		montarGrupos: function () {
			var oCaixa = this.byId("grupos");
			var sFiltro = this.oModel.getProperty("/filtro");
			var that = this;
			oCaixa.destroyItems();
			var sVigia = this.oModel.getProperty("/vigiaSel") || "todas";
			var aGrupos = this.oModel.getProperty("/grupos") || [];
			(this.oModel.getProperty("/vigias") || []).forEach(function (v) {
				if (sVigia !== "todas" && sVigia !== v.id) {
					return;
				}
				oCaixa.addItem(new HBox({ alignItems: "Center", items: [
					new Icon({ src: v.icone, size: "1.5rem", width: "2.75rem", height: "2.75rem" }).addStyleClass("aigIcoRedondo").addCustomData(cd("cor", v.id === "P" ? "azul" : (v.id === "L" ? "laranja" : "vermelho"))),
					new VBox({ items: [
						new Title({ text: v.id + " · " + v.titulo, level: "H2" }).addStyleClass("aigVigiaTitulo"),
						new Text({ text: v.pergunta + ". " + v.fonte }).addStyleClass("aigNota"),
						new Text({ text: v.regras + (v.regras === 1 ? " regra, " : " regras, ") + v.ligadas + (v.ligadas === 1 ? " ligada · " : " ligadas · ") + v.quebras7 + (v.id === "L" ? " achados" : " quebras") + " em 7 dias" }).addStyleClass("aigCartaoSub")
					] }).addStyleClass("sapUiSmallMarginBegin")
				] }).addStyleClass("aigVigia").addCustomData(cd("vigia", v.id)));
				aGrupos.forEach(function (g, iG) {
					if (g.vigia === v.id) {
						that._grupo(oCaixa, g, iG, sFiltro);
					}
				});
			});
		},

		_grupo: function (oCaixa, g, iG, sFiltro) {
			var that = this;
			(function () {
				var aRegras = (g.regras || []).filter(function (r) {
					return sFiltro === "todas" || (sFiltro === "ligadas" && r.ligada) || (sFiltro === "quebradas" && r.quebras7 > 0);
				});
				if (!aRegras.length && g.id !== "EMPRESA") {
					return;
				}
				var oTopo = new HBox({ alignItems: "Center", items: [
					new Icon({ src: g.icone, size: "1.25rem", width: "2.25rem", height: "2.25rem" }).addStyleClass("aigIcoRedondo").addCustomData(cd("cor", COR_GRUPO[g.id])),
					new VBox({ items: [
						new Title({ text: g.titulo, level: "H3" }).addStyleClass("aigGrupoTitulo"),
						new Text({ text: g.pergunta }).addStyleClass("aigNota")
					] }).addStyleClass("sapUiSmallMarginBegin")
				] }).addStyleClass("sapUiMediumMarginTop");
				var oGrade = new FlexBox({ wrap: "Wrap" }).addStyleClass("aigGrade sapUiSmallMarginTop");
				aRegras.forEach(function (r) {
					var iR = g.regras.indexOf(r);
					oGrade.addItem(that._cartao(r, "/grupos/" + iG + "/regras/" + iR));
				});
				if (g.id === "EMPRESA") {
					oGrade.addItem(new VBox({ justifyContent: "Center", alignItems: "Center", items: [
						new Icon({ src: "sap-icon://add-activity", size: "2rem" }).addStyleClass("aigNovaIco"),
						new Text({ text: aRegras.length ? "Mais uma regra da empresa" : "A empresa ainda não criou regras." }).addStyleClass("aigCartaoSub sapUiSmallMarginTop"),
						new Button({ text: "Criar uma regra", type: "Emphasized", icon: "sap-icon://add", press: that.abrirAssistente.bind(that) }).addStyleClass("sapUiSmallMarginTop")
					] }).addStyleClass("aigCartao aigRegraCard aigNova"));
				}
				oCaixa.addItem(new VBox({ items: [oTopo, oGrade] }));
			}());
		},

		// Um cartão por regra: o interruptor, o efeito, os parâmetros, o porquê, a referência, as quebras e as exceções
		_cartao: function (r, sCaminho) {
			var that = this;
			var oEf = r.vigia === "L" ? EFEITO_LOG : (r.vigia === "F" ? EFEITO_FORA : (EFEITO[r.efeito] || EFEITO.B));
			var bSempre = r.id === "L00";
			var oCartao = new VBox().addStyleClass("aigCartao aigRegraCard");
			oCartao.addCustomData(cd("estado", !r.disponivel ? "breve" : (r.ligada ? "ligada" : "desligada")));
			oCartao.addCustomData(cd("efeito", r.efeito));

			// O topo: o ID, o nome e o interruptor
			oCartao.addItem(new HBox({ alignItems: "Start", items: [
				new Text({ text: r.id }).addStyleClass("aigId"),
				new VBox({ items: [
					new Text({ text: r.titulo }).addStyleClass("aigCartaoTitulo"),
					new Text({ text: !r.disponivel ? "Em breve" : (bSempre ? "Sempre ligada" : (r.ligada ? "Ligada" : "Desligada") +
						(r.ligadaFabrica && !r.empresa ? " · de fábrica: ligada" : (!r.empresa ? " · de fábrica: desligada" : ""))) +
						(r.antes ? " · antes " + r.antes : "") }).addStyleClass("aigCartaoSub")
				] }).addStyleClass("aigTituloBox sapUiSmallMarginBegin"),
				bSempre ? new ObjectStatus({ text: "Não desliga", state: "Information", inverted: true }) :
				r.disponivel ? new Switch({ state: !!r.ligada, customTextOn: "Sim", customTextOff: "Não", tooltip: r.ligada ? "Desligar a regra" : "Ligar a regra",
					change: function (e) { that._gravar("ligar", { regra: r.id, ligada: e.getParameter("state") }); } })
					: new ObjectStatus({ text: "Em breve", state: "None", inverted: true })
			] }).addStyleClass("aigCartaoTopo"));

			if (r.gravidade) {
				oCartao.addItem(new ObjectStatus({ text: "Gravidade " + r.gravidade.toLowerCase().replace("critica", "crítica").replace("media", "média"),
					state: r.gravidade === "CRITICA" || r.gravidade === "ALTA" ? "Error" : "Warning", inverted: true }).addStyleClass("aigFuncaoChip"));
			}
			if (r.funcaoTitulo) {
				oCartao.addItem(new ObjectStatus({ text: "Função: " + r.funcaoTitulo, icon: "sap-icon://activity-items", state: "Information",
					inverted: true }).addStyleClass("aigFuncaoChip"));
			}
			var aFun = (r.funcoes || []).filter(Boolean);
			if (r.empresa && aFun.length) {
				oCartao.addItem(new ObjectStatus({ text: (aFun.length > 1 ? "Combinação: " : "Função: ") + aFun.join(" + "),
					icon: "sap-icon://activity-items", state: aFun.length > 1 ? "Warning" : "Information", inverted: true }).addStyleClass("aigFuncaoChip"));
			}
			if (r.empresa && r.condicao) {
				oCartao.addItem(new Text({ text: r.condicao }).addStyleClass("aigFraseCaso"));
			}

			// O efeito: só os que a regra aceita
			var aEfeitos = (r.efeitos || "B").split("");
			if (r.disponivel && aEfeitos.length > 1 && r.vigia === "P") {
				var oSeg = new SegmentedButton({ selectedKey: r.efeito, selectionChange: function (e) {
					that._gravar("efeito", { regra: r.id, efeito: e.getParameter("item").getKey() });
				} }).addStyleClass("sapUiSmallMarginTop");
				aEfeitos.forEach(function (k) {
					oSeg.addItem(new SegmentedButtonItem({ key: k, text: EFEITO[k].texto, icon: EFEITO[k].icone }));
				});
				oCartao.addItem(oSeg);
			} else {
				oCartao.addItem(new ObjectStatus({ text: "Efeito: " + oEf.texto, icon: oEf.icone, state: oEf.estado }).addStyleClass("sapUiSmallMarginTop"));
			}
			oCartao.addItem(new Text({ text: oEf.explica }).addStyleClass("aigNota sapUiTinyMarginTop"));

			// O porquê e a referência
			oCartao.addItem(new VBox({ items: [
				new Text({ text: "Por que existe" }).addStyleClass("aigPorqueTitulo"),
				new Text({ text: r.porque }),
				new Text({ text: r.referencia }).addStyleClass("aigRef sapUiTinyMarginTop")
			] }).addStyleClass("aigPorque").addCustomData(cd("cor", COR_GRUPO[r.grupo] === "vermelho" ? "vermelho" : "amarelo")));
			oCartao.addItem(new Text({ text: (r.vigia === "L" ? "Como o Raio-X confere: " : (r.vigia === "F" ? "Como é achada: " : "Como a porta confere: ")) + r.como })
				.addStyleClass("aigNota sapUiTinyMarginTop"));

			// Os parâmetros, com o valor recomendado
			if (r.params && r.params.length && r.disponivel) {
				oCartao.addItem(new Text({ text: "Parâmetros" }).addStyleClass("aigRotulo"));
				var aCampos = [];
				r.params.forEach(function (p) {
					var oCampo = p.tipo === "H" ?
						new TimePicker({ value: hora(p.valor), valueFormat: "HH:mm", displayFormat: "HH:mm", width: "8rem" }) :
						new Input({ value: p.valor, type: p.tipo === "N" ? "Number" : "Text", width: p.tipo === "L" ? "100%" : "8rem" });
					aCampos.push({ param: p.param, campo: oCampo });
					oCartao.addItem(new VBox({ items: [
						new Label({ text: p.titulo + (p.valor !== p.recomendado ? " (recomendado: " + (p.tipo === "H" ? hora(p.recomendado) : p.recomendado) + ")" : " (o recomendado)"), wrapping: true }),
						oCampo,
						p.ajuda ? new Text({ text: p.ajuda }).addStyleClass("aigNota") : new Text({ text: "" })
					] }).addStyleClass("sapUiTinyMarginTop"));
				});
				oCartao.addItem(new HBox({ justifyContent: "End", items: [
					new Button({ text: "Gravar os parâmetros", icon: "sap-icon://save", type: "Transparent", press: function () {
						that._gravar("parametros", { regra: r.id, params: aCampos.map(function (c) {
							return { param: c.param, valor: c.campo.getValue() };
						}) });
					} })
				] }));
			}

			// As quebras em 7 dias e as exceções
			var oRodape = new VBox().addStyleClass("aigRodape");
			oRodape.addItem(new HBox({ alignItems: "Center", justifyContent: "SpaceBetween", wrap: "Wrap", items: [
				r.quebras7 > 0 ?
					new Link({ text: (r.vigia === "L" ? r.quebras7 + (r.quebras7 === 1 ? " achado" : " achados") + " em 7 dias" :
						"Quebrada " + r.quebras7 + (r.quebras7 === 1 ? " vez" : " vezes") + " em 7 dias") +
						(r.barradas7 && r.barradas7 !== r.quebras7 ? " (" + r.barradas7 + " barradas)" : ""), press: function () { that.abrirQuebras(r); } })
						.addStyleClass("aigQuebras") :
					new Link({ text: r.vigia === "L" ? "Nenhum achado em 7 dias" : "Nenhuma quebra em 7 dias", press: function () { that.abrirQuebras(r); } }),
				r.disponivel && !bSempre ? new Button({ text: "Exceção", icon: "sap-icon://add-employee", type: "Transparent",
					tooltip: r.vigia === "L" ? "Tirar um usuário SAP desta regra, com motivo e validade" : "Tirar uma IA desta regra, com motivo e validade",
					press: function () { that.abrirExcecao(r); } }) : new Text({ text: "" })
			] }));
			(r.excecoes || []).forEach(function (x) {
				oRodape.addItem(new HBox({ alignItems: "Center", items: [
					new ObjectStatus({ text: x.agente + (x.vencida ? " (vencida)" : " até " + x.validoAte), icon: "sap-icon://employee-rejections",
						state: x.vencida ? "None" : "Warning" }),
					new Text({ text: x.motivo }).addStyleClass("aigNota sapUiSmallMarginBegin aigTituloBox"),
					new Button({ icon: "sap-icon://decline", type: "Transparent", tooltip: "Retirar a exceção", press: function () {
						that._gravar("excecao", { regra: r.id, agente: x.agente, remover: true });
					} })
				] }).addStyleClass("aigExcecao"));
			});
			if (r.alteradoPor) {
				oRodape.addItem(new Text({ text: "Última mudança: " + r.alteradoPor + " em " + r.alteradoEm +
					(r.modelos && r.modelos.length ? " · nos modelos " + r.modelos.join(", ") : "") }).addStyleClass("aigNota sapUiTinyMarginTop"));
			}
			if (r.empresa) {
				oRodape.addItem(new HBox({ justifyContent: "End", items: [new Button({ text: "Apagar a regra", icon: "sap-icon://delete", type: "Transparent",
					press: function () {
						MessageBox.confirm("Apagar a regra " + r.id + " (" + r.titulo + ")? O rastro fica.", { onClose: function (a) {
							if (a === MessageBox.Action.OK) { that._gravar("apagar", { regra: r.id }); }
						} });
					} })] }));
			}
			oCartao.addItem(oRodape);
			return oCartao;
		},

		onVigia: function () {
			this.montarGrupos();
		},

		irPara: function () {
			var oGrupos = this.byId("grupos");
			if (oGrupos.getDomRef()) { oGrupos.getDomRef().scrollIntoView({ behavior: "smooth" }); }
		},

		// ---------- os modelos ----------

		onModelo: function (e) {
			var m = e.getSource().getBindingContext("v").getObject();
			var that = this;
			var sTexto = m.ativo ?
				"Desativar o modelo " + m.titulo + "? As regras que só ele pede são desligadas." :
				"Ativar o modelo " + m.titulo + "? Ele liga as regras " + m.regras.join(", ") + " (as que chegam em breve ficam para depois).";
			MessageBox.confirm(sTexto, { onClose: function (a) {
				if (a === MessageBox.Action.OK) { that._gravar("modelo", { modelo: m.id, ativar: !m.ativo }); }
			} });
		},

		// ---------- as quebras ----------

		abrirQuebras: function (r) {
			var that = this;
			this.oModel.setProperty("/q", { titulo: r.id + " · " + r.titulo, sub: "Carregando…", quebras: [], historico: [] });
			this.byId("dlgQuebras").open();
			this._get("quebras?regra=" + encodeURIComponent(r.id)).then(function (d) {
				that.oModel.setProperty("/q/quebras", d.quebras || []);
				that.oModel.setProperty("/q/historico", d.historico || []);
				that.oModel.setProperty("/q/sub", (d.quebras || []).length + (r.vigia === "L" ? " achados" : " quebras") + " nos últimos 7 dias (até 100). " +
					(r.vigia === "F" ? "A F01 vem do cruzamento do Raio-X: a IA que entrou por fora da porta MCP, e por qual regra do log." :
						(r.vigia === "L" ? "Cada linha é um achado do Raio-X: o usuário, quantas vezes na hora e de onde." :
							"Cada linha é uma chamada da porta, com o ID da regra no registro.")));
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
			}).catch(function (e) { MessageBox.error("Não consegui ler as categorias: " + e.message); });
		},
		onClassificar: function () {
			var m = this.oModel, q = (m.getProperty("/busca/q") || "").trim();
			if (q.length < 2) { return; }
			m.setProperty("/busca/msg", "Perguntando ao SAP…");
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
				MessageBox.confirm("Tirar a exceção de " + r.objeto + "? Ele volta à categoria que o SAP diz.", { onClose: function (a) {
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
					ferr: [{ id: "sap_ler_tabela", titulo: "Ler dados", sel: true }, { id: "sap_descrever_tabela", titulo: "Ver a estrutura", sel: true },
						{ id: "sap_ler_fonte", titulo: "Ler o código", sel: false }, { id: "sap_buscar_objeto", titulo: "Buscar objetos", sel: false }] });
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
			MessageBox.confirm("Apagar a função " + f.titulo + "?", { onClose: function (a) {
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
					"Nos últimos 7 dias, esta regra teria pego " + d.pegaria + " chamadas de " + d.agentes + " IAs" +
					(d.exemplos && d.exemplos.length ? " (por exemplo, " + d.exemplos.slice(0, 3).join("; ") + ")." : "."));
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

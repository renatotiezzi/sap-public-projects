sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/model/json/JSONModel",
	"sap/m/MessageBox"
], function (Controller, JSONModel, MessageBox) {
	"use strict";

	// Monitor MCP 3.0 (AI Governance, 25/11/2026): o que está acontecendo no SAP em cartões, gráficos e linha do tempo;
	// o caso aberto com as atividades do dia, o porquê de cada regra e o parecer; as chamadas pela porta; as exceções e a saúde.
	// Fala com o serviço SICF /sap/bc/zaig/monitor (ZCL_AIG_MON_HTTP). O porquê de cada regra vem do backend
	// (ZCL_AIG_MON_PORQUE); aqui só se arruma a tela.

	var COR_GRAV = { 3: "vermelho", 2: "laranja", 1: "amarelo", 0: "cinza" };
	var ESTADO_GRAV = { 3: "Error", 2: "Warning", 1: "Information", 0: "None" };
	var ICONE_COR = { vermelho: "Negative", laranja: "Critical", amarelo: "Critical", verde: "Positive", cinza: "Neutral" };
	var ICONE_TIPO = {
		"IA cadastrada": "sap-icon://lightbulb", "Pessoa": "sap-icon://person-placeholder", "Técnico": "sap-icon://action-settings",
		"Sem usuário": "sap-icon://question-mark", "Usuário da SAP": "sap-icon://sap-box", "Sem cadastro": "sap-icon://question-mark"
	};
	var GRAV_NUM = { "CRITICA": 3, "ALTA": 2, "MEDIA": 1 };
	var GRAV_TXT = { "CRITICA": "crítica", "ALTA": "alta", "MEDIA": "média" };
	var PAGINA = 24;
	var CORES = ["#E76500", "#D20A0A", "#7C1F1F", "#8396A8"];

	function esc(s) {
		return String(s === undefined || s === null ? "" : s).replace(/[&<>"']/g, function (c) {
			return { "&": "&amp;", "<": "&lt;", ">": "&gt;", "\"": "&quot;", "'": "&#39;" }[c];
		});
	}
	function iso(d) {
		var p = function (n) { return (n < 10 ? "0" : "") + n; };
		return d.getFullYear() + "-" + p(d.getMonth() + 1) + "-" + p(d.getDate());
	}

	return Controller.extend("aig.monitor.controller.Main", {

		onInit: function () {
			var oHoje = new Date();
			this.oModel = new JSONModel({
				carregando: true, aba: "agora", modo: "dia", diaTxt: iso(oHoje), periodo: "", coleta: "", num: {},
				serie: [], tituloSerie: "", timelineHtml: "", casos: [], casosFiltrados: [], totalCasos: 0, temMais: false,
				tipo: "", soGraves: false, busca: "", ch: { serie: [], agentes: [], lista: [] }, chFiltradas: [], chFiltro: "",
				sa: { saude: [], excecoes: [], regras: [] }, caso: { achados: [], chamadas: [] }, dossie: { aberto: false, linhas: [] }
			});
			this.oModel.setSizeLimit(100000);
			this.getView().setModel(this.oModel, "v");
			this._mostrar = PAGINA;
			this._configurarGraficos();
			this.carregar().then(this._abrirDoLink.bind(this));
		},

		// ---------- o serviço ----------

		_url: function (sRota) {
			var sCliente = new URLSearchParams(window.location.search).get("sap-client");
			return "/sap/bc/zaig/monitor/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
		},
		_get: function (sRota) {
			return fetch(this._url(sRota), { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(function (r) {
				return r.json().catch(function () { return {}; }).then(function (j) {
					if (!r.ok) {
						throw new Error(j.mensagem || ("HTTP " + r.status));
					}
					return j;
				});
			});
		},

		// ---------- o período ----------

		_periodo: function () {
			var m = this.oModel;
			var sAte = m.getProperty("/diaTxt") || iso(new Date());
			var oAte = new Date(sAte + "T12:00:00");
			var nDias = m.getProperty("/modo") === "dia" ? 1 : parseInt(m.getProperty("/modo"), 10);
			var oDe = new Date(oAte.getTime() - (nDias - 1) * 86400000);
			return { de: iso(oDe).replace(/-/g, ""), ate: sAte.replace(/-/g, ""), umDia: nDias === 1 };
		},
		onModo: function () { this.carregar(); },
		onDia: function () { this.carregar(); },

		carregar: function () {
			var m = this.oModel;
			var p = this._periodo();
			m.setProperty("/carregando", true);
			this._geracao = (this._geracao || 0) + 1;
			var nGer = this._geracao;
			var pResumo = this._get("resumo?de=" + p.de + "&ate=" + p.ate).then(function (d) {
				if (nGer !== this._geracao) {
					return;
				}
				var oNum = {};
				(d.numeros || []).forEach(function (n) { oNum[n.chave] = n.valor; });
				oNum.chamadas = (oNum.permitidas || 0) + (oNum.barradas || 0);
				oNum.rodapeCasos = d.totalCasos > (d.casos || []).length ? "mostrando os " + d.casos.length + " mais graves" : "pessoas, técnicos, IAs";
				m.setProperty("/num", oNum);
				m.setProperty("/periodo", d.periodo);
				m.setProperty("/coleta", d.coleta || "nenhuma");
				m.setProperty("/serie", d.serie || []);
				m.setProperty("/tituloSerie", p.umDia ? "Ao longo do dia, por hora (0 a 23 h)" : "Dia a dia no período");
				m.setProperty("/timelineHtml", this._timeline(d.eventos || []));
				m.setProperty("/totalCasos", d.totalCasos || 0);
				m.setProperty("/casos", (d.casos || []).map(this._arrumarCaso.bind(this)));
				this._mostrar = PAGINA;
				this._filtrar();
				this._frases(nGer);
			}.bind(this));
			var pCh = this._get("chamadas?de=" + p.de + "&ate=" + p.ate).then(function (d) {
				if (nGer !== this._geracao) {
					return;
				}
				m.setProperty("/ch", d);
				this._filtrarCh();
			}.bind(this));
			var pSa = this._sa ? Promise.resolve() : this._get("saude").then(function (d) {
				this._sa = true;
				(d.regras || []).forEach(function (r) {
					r.cor = { CRITICA: "vermelho", ALTA: "laranja", MEDIA: "amarelo" }[r.gravidade] || "cinza";
					r.gravTxt = GRAV_TXT[r.gravidade] || r.gravidade;
				});
				m.setProperty("/sa", d);
			}.bind(this));
			return Promise.all([pResumo, pCh, pSa]).catch(function (e) {
				MessageBox.error("Não consegui ler o Monitor: " + e.message);
			}).then(function () {
				m.setProperty("/carregando", false);
			});
		},

		// ---------- os casos ----------

		_arrumarCaso: function (c) {
			var g = c.gravidadeNum || 0;
			c.cor = COR_GRAV[g];
			c.estado = ESTADO_GRAV[g];
			c.corIcone = ICONE_COR[c.cor];
			c.icone = ICONE_TIPO[c.tipo] || "sap-icon://person-placeholder";
			c.titulo = c.tipo === "IA cadastrada" && c.agente ? c.agente : c.usuario;
			c.sub = (c.tipo === "IA cadastrada" ? "IA cadastrada · usuário " + c.usuario : c.tipo + (c.agente ? " · também usado pela IA " + c.agente : "")) +
				" · " + c.diaTxt + " · " + c.de + " a " + c.ate;
			c.fraseRegras = (c.regras || []).slice(0, 3).map(function (r) {
				return (r.regra ? r.regra + " " : "") + r.nome + (r.vezes > 1 ? " (" + r.vezes.toLocaleString("pt-BR") + "x)" : "");
			}).join(" · ") + ((c.regras || []).length > 3 ? " e mais " + (c.regras.length - 3) : "");
			c.busca = (c.usuario + " " + c.agente + " " + c.fraseRegras).toLowerCase();
			c.atividade = "";
			return c;
		},
		onFiltro: function () {
			this._mostrar = PAGINA;
			this._filtrar();
		},
		onBusca: function (oEvent) {
			this.oModel.setProperty("/busca", oEvent.getParameter("newValue"));
			this._filtrar();
		},
		onMais: function () {
			this._mostrar += PAGINA;
			this._filtrar();
			this._frases(this._geracao);
		},
		_filtrar: function () {
			var m = this.oModel;
			var sTipo = m.getProperty("/tipo"), bGraves = m.getProperty("/soGraves"), sBusca = (m.getProperty("/busca") || "").toLowerCase();
			var a = m.getProperty("/casos").filter(function (c) {
				return (!sTipo || c.tipo === sTipo || (sTipo === "Sem usuário" && c.tipo === "Sem cadastro")) &&
					(!bGraves || c.gravidadeNum >= 2) && (!sBusca || c.busca.indexOf(sBusca) >= 0);
			});
			m.setProperty("/temMais", a.length > this._mostrar);
			m.setProperty("/casosFiltrados", a.slice(0, this._mostrar));
		},
		// A frase das atividades de cada cartão visível, uma por vez (o dossiê de cada um é lido na hora)
		_frases: function (nGer) {
			var aFila = this.oModel.getProperty("/casosFiltrados").filter(function (c) { return !c._frase; }).slice(0, 12);
			var fProx = function () {
				var c = aFila.shift();
				if (!c || nGer !== this._geracao) {
					return;
				}
				c._frase = true;
				this._get("frase?dia=" + c.dia.replace(/-/g, "") + "&usuario=" + encodeURIComponent(c.usuario)).then(function (d) {
					c.atividade = d.frase ? "O que fez: " + d.frase : "";
					// só o cartão muda (um refresh do modelo inteiro redesenhava os gráficos a cada frase)
					var n = this.oModel.getProperty("/casosFiltrados").indexOf(c);
					if (n >= 0) {
						this.oModel.setProperty("/casosFiltrados/" + n + "/atividade", c.atividade);
					}
				}.bind(this)).catch(function () { /* o cartão fica com as regras */ }).then(fProx);
			}.bind(this);
			fProx();
		},
		onTileCasos: function () {
			this.oModel.setProperty("/aba", "agora");
			this.oModel.setProperty("/soGraves", false);
			this._filtrar();
		},
		onTileGraves: function () {
			this.oModel.setProperty("/aba", "agora");
			this.oModel.setProperty("/soGraves", true);
			this._filtrar();
		},
		onTileChamadas: function () { this.oModel.setProperty("/aba", "chamadas"); },
		onTileFora: function () { this.oModel.setProperty("/aba", "agora"); },
		onAba: function () { /* o selectedKey já está ligado ao modelo */ },

		// ---------- a linha do tempo ----------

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

		// ---------- as chamadas ----------

		onFiltroCh: function () { this._filtrarCh(); },
		_filtrarCh: function () {
			var m = this.oModel, f = m.getProperty("/chFiltro");
			m.setProperty("/chFiltradas", (m.getProperty("/ch/lista") || []).filter(function (c) { return !f || c.resultado === f; }));
		},

		// ---------- o caso aberto ----------

		onAbrirCaso: function (oEvent) {
			var c = oEvent.getSource().getBindingContext("v").getObject();
			this._abrirCaso(c.dia.replace(/-/g, ""), c.usuario);
		},
		_abrirDoLink: function () {
			// #AigMonitor-analyze?dia=AAAAMMDD&usuario=X abre o caso direto (a Investigação e a Visão geral usam)
			var oParams = {};
			try {
				var oComp = this.getOwnerComponent();
				oParams = (oComp.getComponentData() && oComp.getComponentData().startupParameters) || {};
			} catch (e) { /* sem o launchpad */ }
			var sUsuario = oParams.usuario && oParams.usuario[0];
			if (sUsuario) {
				var sDia = (oParams.dia && oParams.dia[0]) || iso(new Date()).replace(/-/g, "");
				this._abrirCaso(sDia.replace(/-/g, ""), sUsuario.toUpperCase());
			}
		},
		_abrirCaso: function (sDia, sUsuario) {
			var m = this.oModel;
			m.setProperty("/caso", { titulo: sUsuario, usuario: sUsuario, achados: [], chamadas: [], atividadesHtml: "", temParecer: false,
				carregado: false, gravidade: "", tipo: "", diaTxt: "", resumo: "Lendo o caso (as atividades do dia podem levar alguns segundos)…" });
			m.setProperty("/dossie", { aberto: false, linhas: [] });
			m.setProperty("/carregandoCaso", true);
			this.byId("nav").to(this.byId("pCaso"));
			this._get("caso?dia=" + sDia + "&usuario=" + encodeURIComponent(sUsuario)).then(function (d) {
				var g = d.gravidadeNum || 0;
				d.cor = COR_GRAV[g];
				d.estado = ESTADO_GRAV[g];
				d.titulo = (d.tipo === "IA cadastrada" && d.agente ? d.agente + " (" + d.usuario + ")" : d.usuario) + " · " + d.diaTxt;
				if (d.agente && d.tipo !== "IA cadastrada") {
					d.tipo = d.tipo + ", também usado pela IA " + d.agente;
				}
				(d.achados || []).forEach(function (a) { a.cor = a.aceito ? "cinza" : a.cor; });
				d.atividadesHtml = this._atividades(d.atividades || []);
				d.diaAAAAMMDD = sDia;
				d.carregado = true;
				m.setProperty("/caso", d);
			}.bind(this)).catch(function (e) {
				MessageBox.error("Não consegui abrir o caso: " + e.message);
			}).then(function () {
				m.setProperty("/carregandoCaso", false);
			});
		},
		_atividades: function (aAt) {
			if (!aAt.length) {
				return "<div class='aigVazio'>Sem atividade no dossiê deste dia.</div>";
			}
			var s = "<div class='aigTl'>";
			aAt.forEach(function (a) {
				s += "<div class='aigTlItem'><span class='aigTlPonto'></span>" +
					"<div class='aigTlTitulo'>" + esc(a.de) + (a.ate && a.ate !== a.de ? " a " + esc(a.ate) : "") +
					" <span class='aigBlocoCanal'>" + esc(a.canal) + "</span></div>" +
					"<div class='aigTlTexto'>" + esc(a.resumo) + "</div>" +
					"<div class='aigTlHora'>" + esc(a.vezes) + " registro(s)" + (a.ip ? " · de " + esc(a.ip) : "") + "</div></div>";
			});
			return s + "</div>";
		},
		onDossie: function () {
			var m = this.oModel, c = m.getProperty("/caso");
			m.setProperty("/dossie", { aberto: true, carregando: true, linhas: [] });
			this._get("dossie?dia=" + c.diaAAAAMMDD + "&usuario=" + encodeURIComponent(c.usuario)).then(function (d) {
				(d.linhas || []).forEach(function (l) {
					// AAAAMMDDHHMMSS -> HH:MM:SS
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
		onVoltar: function () { this.byId("nav").to(this.byId("pInicio")); },

		// ---------- os outros apps ----------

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
		onVisao: function () { this._cruzar("AigVisao", "display"); },
		onGuardrails: function () { this._cruzar("AigGuardrails", "manage"); },
		onInvestigar: function () { this._cruzar("AigInvestigacao", "display", { sujeito: this.oModel.getProperty("/caso/usuario") }); },

		// ---------- os gráficos ----------

		_configurarGraficos: function () {
			var oBase = {
				title: { visible: false },
				legendGroup: { layout: { position: "bottom" } },
				valueAxis: { title: { visible: false } },
				categoryAxis: { title: { visible: false } },
				// plotArea.window do primeiro ao último ponto: cabe tudo, sem a barra de rolagem que cortava as 21 a 23 h
				// (F6, 25/11: medido no UI5 1.108, um desenho só e nenhum laço em 16 s). isFixedDataPointSize segue fora.
				plotArea: { dataLabel: { visible: false }, colorPalette: CORES, window: { start: "firstDataPoint", end: "lastDataPoint" } }
			};
			var fCopia = function (o) { return JSON.parse(JSON.stringify(o)); };
			var oLinha = fCopia(oBase);
			oLinha.plotArea.marker = { visible: true, size: 6 };
			this.byId("vfSerie").setVizProperties(oLinha);
			var oCol = fCopia(oBase);
			oCol.plotArea.colorPalette = ["#30914C", "#D20A0A", "#8396A8"];
			this.byId("vfHora").setVizProperties(oCol);
			var oBar = fCopia(oCol);
			oBar.plotArea.dataLabel = { visible: true, showTotal: true };
			this.byId("vfAgente").setVizProperties(oBar);
		}
	});
});

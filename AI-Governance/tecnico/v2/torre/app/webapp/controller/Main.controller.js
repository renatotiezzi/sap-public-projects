sap.ui.define([
	"sap/ui/core/mvc/Controller",
	"sap/ui/model/json/JSONModel",
	"sap/m/MessageBox",
	"sap/m/MessageToast",
	"sap/ui/core/format/NumberFormat",
	"sap/ui/core/format/DateFormat"
], function (Controller, JSONModel, MessageBox, MessageToast, NumberFormat, DateFormat) {
	"use strict";

	// Torre de Controle V2 (AI Governance, A008, 26/11/2026): funcional/APROVACAO_DAS_QUATRO_TELAS.md 1.1, seção 1.2.
	// Nasce do Painel V1 (app ZAIG_VISAO), que fica intacto. Responde "estou bem?" em cinco blocos: a frase do dia,
	// os 4 números com o micrográfico, "Pedem você", o gráfico por hora e as IAs no período.
	// Os números vêm da ZAIG_KPI_DIA (serviço ZUI_AIG_VISAO), com o dicionário único de docs/TRES_APPS.md; os
	// casos e as pendências, do Caso e da Pendência novos (serviço ZUI_AIG_OBJETOS, resposta 7: o caso é só o
	// ZAIG_CASO). A cor diz bom ou ruim: a porta barrar é o controle funcionando (azul ou cinza); laranja é
	// caso ou pendência aberta; vermelho só com caso crítico aberto.

	var NS = "com.sap.gateway.srvd.zui_aig_objetos.v0001.";
	var GRAV = { CRITICA: 4, ALTA: 3, MEDIA: 2, BAIXA: 1 };
	// Item 7 (27/11/2026): os textos saem do i18n (pt e en); aqui ficam só as chaves e as cores
	var GRAV_TXT = { CRITICA: "torreGravCritica", ALTA: "torreGravAlta", MEDIA: "torreGravMedia", BAIXA: "torreGravBaixa" };
	var PEND_EST = { A: ["torrePendEstA", "Warning"], C: ["torrePendEstC", "Information"], V: ["torrePendEstV", "Information"], F: ["torrePendEstF", "Success"] };
	// Número e data no idioma da sessão (sap-language ou o idioma do launchpad), nunca montados à mão
	var fNum = NumberFormat.getFloatInstance({ maxFractionDigits: 1 });
	var fData = DateFormat.getDateInstance({ format: "yMd" });
	var fDiaSemana = DateFormat.getDateInstance({ format: "MEd" });
	var fDiaMes = DateFormat.getDateInstance({ format: "Md" });
	var fDataHora = DateFormat.getDateTimeInstance({ style: "medium" });
	// P4 (27/11/2026): a lista de tabelas sensíveis saiu daqui. O dado mais sensível barrado vem do banco, pela categoria
	// que a porta grava na chamada e o cadastro de categorias (ZAIG_CATEG), na rota v2/kpi (ZCL_AIG_TORRE2)

	function iso(d) {
		return d.getFullYear() + "-" + String(d.getMonth() + 1).padStart(2, "0") + "-" + String(d.getDate()).padStart(2, "0");
	}
	function deIso(s) { var p = s.split("-"); return new Date(+p[0], +p[1] - 1, +p[2]); }
	function br(s) { return fData.format(deIso(s)); }
	function hoje() { var d = new Date(); d.setHours(0, 0, 0, 0); return d; }
	function mais(d, n) { var r = new Date(d); r.setDate(r.getDate() + n); return r; }
	function num(n) { return fNum.format(Number(n || 0)); }
	function limpo(s) { return String(s || "").trim(); }

	return Controller.extend("aig.torrev2.controller.Main", {

		// ---------- o texto (item 7): tudo do resource bundle do modelo i18n ----------

		_t: function (sChave, aArgs) {
			if (!this._rb) { this._rb = this.getOwnerComponent().getModel("i18n").getResourceBundle(); }
			return this._rb.getText(sChave, aArgs);
		},
		// O plural tem duas chaves: sBase + "Um" e sBase + "Muitos"; o {0} é o número formatado
		_plural: function (n, sBase) { return this._t(sBase + (Number(n) === 1 ? "Um" : "Muitos"), [num(n)]); },
		_horasDesde: function (sTs) {
			var d = sTs ? new Date(sTs) : null;
			if (!d || isNaN(d)) { return ""; }
			var h = Math.max(0, Math.round((Date.now() - d.getTime()) / 36e5));
			return h < 1 ? this._t("torreHaMenos1h") : (h < 48 ? this._t("torreHaHoras", [num(h)]) : this._t("torreHaDias", [num(Math.round(h / 24))]));
		},

		onInit: function () {
			this.oModel = new JSONModel({
				periodo: "H", dia: hoje(), carregando: true, periodoTexto: "", atualizado: "", cards: {}, layout: "OneColumn",
				estado: { tipo: "Information", icone: "", frase: this._t("torreEstadoLendo") },
				tituloSerie: "", serie: [], ias: [], iasVisiveis: [], iasSub: "", verTodasTexto: "", todas: false,
				pedem: [], pedemSub: "", filtro: "", filtroTexto: "", pend: {}, pendTexto: "", pendDica: "",
				// P6 (27/11/2026): a tela nunca mente. "ok", "erro" (não consegui ler) ou "vazio" (o dia 1, que guia)
				tela: "carregando", erroTexto: "", parcial: ""
			});
			this.oModel.setSizeLimit(100000);
			this.getView().setModel(this.oModel, "v");
			this.byId("vfSerie").setVizProperties({
				title: { visible: false }, legend: { visible: true },
				// Permitidas em verde, a barrada em cinza (neutra: o controle funcionou), o caso em laranja
				plotArea: { colorPalette: ["#30914C", "#8396A8", "#E76500"], dataLabel: { visible: false }, marker: { visible: true, size: 5 } },
				valueAxis: { title: { visible: false } }, categoryAxis: { title: { visible: false } },
				interaction: { selectability: { mode: "SINGLE" } }
			});
			this.carregar();
		},

		// ---------- leitura (o modelo OData V4 dos dois serviços RAP) ----------

		_cliente: function () { return new URLSearchParams(window.location.search).get("sap-client"); },
		_odLer: function (sCaminho, sModelo) {
			var i = sCaminho.indexOf("?"), mPar = {}, iTop = Infinity;
			var sPath = "/" + (i < 0 ? sCaminho : sCaminho.slice(0, i));
			(i < 0 ? "" : sCaminho.slice(i + 1)).split("&").forEach(function (s) {
				if (!s) { return; }
				var j = s.indexOf("="), k = decodeURIComponent(j < 0 ? s : s.slice(0, j)), v = j < 0 ? "" : decodeURIComponent(s.slice(j + 1));
				if (k === "$top") { iTop = Number(v); } else if (k.charAt(0) === "$") { mPar[k] = v; }
			});
			var oLista = this.getOwnerComponent().getModel(sModelo || "odata").bindList(sPath, null, null, null, mPar);
			return oLista.requestContexts(0, iTop).then(function (a) {
				var aL = a.map(function (ctx) { return ctx.getObject(); });
				oLista.destroy();
				return aL;
			});
		},
		_odErro: function (e) {
			var oE = (e && e.error) || {};
			var aTxt = [oE.message || (e && e.message)].concat((oE.details || []).map(function (d) { return d.message; }));
			return aTxt.filter(function (s, i) { return s && aTxt.indexOf(s) === i; }).join("\n") || this._t("torreSapNaoRespondeu");
		},
		_getMon: function (sRota) {
			var sCliente = this._cliente();
			var sUrl = "/sap/bc/zaig/monitor/" + sRota + (sCliente ? (sRota.indexOf("?") >= 0 ? "&" : "?") + "sap-client=" + sCliente : "");
			return fetch(sUrl, { headers: { Accept: "application/json" }, credentials: "same-origin" }).then(function (r) {
				return r.json().catch(function () { return {}; }).then(function (j) {
					if (!r.ok) { throw new Error(j.mensagem || ("HTTP " + r.status)); }
					return j;
				});
			});
		},

		_intervalo: function () {
			var m = this.oModel.getData(), de, ate;
			if (m.periodo === "H") {
				de = hoje(); ate = de;
			} else if (m.periodo === "1") {
				de = new Date(m.dia || hoje()); de.setHours(0, 0, 0, 0); ate = de;
			} else {
				ate = hoje(); de = mais(ate, -((m.periodo === "30" ? 30 : 7) - 1));
			}
			var dias = Math.round((ate - de) / 864e5) + 1;
			return { de: de, ate: ate, dias: dias,
				quando: dias === 1 ? (iso(de) === iso(hoje()) ? this._t("torreQuandoHoje") : this._t("torreQuandoEm", [br(iso(de))])) : this._t("torreQuandoDias", [num(dias)]),
				antes: dias === 1 ? this._t("torreAntesOntem") : this._t("torreAntesDias", [num(dias)]) };
		},

		onPeriodo: function () { this.carregar(); },

		carregar: function () {
			var that = this, r = this._intervalo();
			var antDe = mais(r.de, -r.dias);
			var sDe = iso(r.de).replace(/-/g, ""), sAte = iso(r.ate).replace(/-/g, "");
			this._ger = (this._ger || 0) + 1;
			var nGer = this._ger;
			this.oModel.setProperty("/carregando", true);
			// P3/P4 (27/11/2026): a conta no banco. As linhas já vêm somadas por dia (ou por hora, num dia só), tipo e IA,
			// das views ZI_AIG_V2_KPI_DIA/_HORA; os casos, abertos (ZI_AIG_V2_CASO_ABERTO) e os que abriram no período.
			// Antes: até 200 mil linhas por motivo e hora e 5.000 casos, somados aqui.
			var sAntDe = iso(antDe).replace(/-/g, "");
			var fKpi = function (j) {
				that._pior = j.barradaMaisSensivel || null;
				return (j.linhas || []).map(function (x) {
					return { Dia: x.dia, Hora: x.hora, Tipo: x.tipo, Agente: x.agente, AgenteNome: x.agenteNome, Cadastrado: x.cadastrado,
						Qtd: Number(x.qtd) || 0, Atualizado: x.atualizado };
				});
			};
			var fCasos = function (j) {
				return (j.casos || []).map(function (c) {
					return { CasoId: c.casoId, Numero: c.numero, AgenteId: c.agenteId, Humano: c.humano, Estado: c.estado, Gravidade: c.gravidade,
						Pontos: Number(c.pontos) || 0, Limiar: Number(c.limiar) || 0, AbertoEm: c.abertoEm };
				});
			};
			return Promise.all([
				this._getMon("v2/kpi?de=" + sAntDe + "&ate=" + sAte + "&pde=" + sDe + (r.dias === 1 ? "&hora=X" : "")).then(fKpi),
				this._odLer("Agentes?$top=5000"),
				this._getMon("v2/casos?de=" + sAntDe + "&ate=" + sAte).then(fCasos),
				this._getMon("v2/pedem")
			]).then(function (a) {
				if (nGer !== that._ger) { return; }
				that.oModel.setProperty("/parcial", "");
				// O dia 1: nenhuma IA cadastrada e nenhum número no período
				if (!a[1].length && !a[0].length) {
					that.oModel.setProperty("/tela", "vazio");
					that.oModel.setProperty("/estado", { tipo: "Information", icone: "", frase: that._t("torreEstadoVazio") });
					return;
				}
				that.oModel.setProperty("/tela", "ok");
				var sIni = iso(r.de);
				a[0].forEach(function (x) { x.Hora = String(parseInt(x.Hora, 10) || 0).padStart(2, "0"); });
				that._r = r;
				that._linhas = a[0].filter(function (x) { return x.Dia >= sIni; });
				that._anterior = a[0].filter(function (x) { return x.Dia < sIni; });
				that._agentes = a[1];
				that._casos = a[2];
				// P8 (27/11/2026): as pendências abertas e as evidências a validar vêm prontas do servidor
				that._pends = ((a[3] || {}).pendencias || []).map(function (x) {
					return { PendId: x.pendId, Numero: x.numero, Origem: x.origem, OrigemRef: x.origemRef, Titulo: x.titulo, Dono: x.dono,
						Prazo: x.prazo, Passo: x.passo, Estado: x.estado, Prova: x.prova };
				});
				that._evids = (a[3] || {}).evidencias || [];
				that._calcular();
			}).catch(function (e) {
				// Rota caída: nunca zero nem "tudo bem"; a tela diz que não conseguiu ler
				if (nGer !== that._ger) { return; }
				that.oModel.setProperty("/tela", "erro");
				that.oModel.setProperty("/erroTexto", that._t("torreErroTexto", [that._odErro(e)]));
				that.oModel.setProperty("/estado", { tipo: "Warning", icone: "", frase: that._t("torreEstadoErro") });
			}).finally(function () {
				that.oModel.setProperty("/carregando", false);
			});
		},

		// ---------- as contas (o mesmo dicionário do Painel V1) ----------

		_somar: function (aLinhas) {
			var s = { CHAMADA: 0, BARRADA: 0, ERRO: 0, FORA: 0, LICENCA: 0 };
			aLinhas.forEach(function (x) {
				if (x.Tipo === "CASO") { return; }
				s[x.Tipo] = (s[x.Tipo] || 0) + x.Qtd;
				if (x.Tipo === "BARRADA" && x.Agente === "(sem licença)") { s.LICENCA += x.Qtd; }
			});
			s.TOTAL = s.CHAMADA + s.BARRADA + s.ERRO;
			s.FORAPOL = s.BARRADA - s.LICENCA + s.FORA;
			s.ACOES = s.TOTAL - s.LICENCA + s.FORA;
			s.PCT = s.ACOES ? Math.round(1000 * s.FORAPOL / s.ACOES) / 10 : 0;
			return s;
		},
		_iasFora: function (aLinhas) {
			var o = {};
			aLinhas.forEach(function (x) {
				if ((x.Tipo === "BARRADA" || x.Tipo === "FORA") && x.Cadastrado === "X") { o[x.Agente] = true; }
			});
			return Object.keys(o);
		},
		// O caso cai no período pela hora em que abriu
		_casosEntre: function (de, ateIncl) {
			var nDe = de.getTime(), nAte = mais(ateIncl, 1).getTime();
			return this._casos.filter(function (c) {
				var t = new Date(c.AbertoEm).getTime();
				return t >= nDe && t < nAte;
			});
		},

		_calcular: function () {
			var that = this, r = this._r, L = this._linhas;
			var s = this._somar(L), a = this._somar(this._anterior);
			var aAtivos = this._agentes.filter(function (x) { return x.Ativo === "X"; });
			var aFora = this._iasFora(L), aForaAnt = this._iasFora(this._anterior);
			var oNome = {};
			this._agentes.forEach(function (ag) { oNome[ag.AgenteId] = ag.Nome || ag.AgenteId; });
			this._nome = oNome;

			// Os casos abertos (estado N ou A) e as pendências abertas: o que "pede você"
			var aAbertos = this._casos.filter(function (c) { return c.Estado === "N" || c.Estado === "A"; });
			var aCriticos = aAbertos.filter(function (c) { return c.Gravidade === "CRITICA"; });
			var oCasoIa = {};
			aAbertos.forEach(function (c) {
				var k = limpo(c.AgenteId);
				if (!oCasoIa[k] || (GRAV[c.Gravidade] || 0) > (GRAV[oCasoIa[k].Gravidade] || 0)) { oCasoIa[k] = c; }
			});
			this._casoIa = oCasoIa;
			var nNovos = this._casosEntre(r.de, r.ate).length, nNovosAnt = this._casosEntre(mais(r.de, -r.dias), mais(r.de, -1)).length;

			var sPer = r.dias === 1 ? br(iso(r.de)) : this._t("torrePeriodoIntervalo", [br(iso(r.de)), br(iso(r.ate)), num(r.dias)]);
			var sAtual = L.reduce(function (m, x) { return x.Atualizado > m ? x.Atualizado : m; }, "");
			this.oModel.setProperty("/periodoTexto", this._t("torrePeriodoTexto", [sPer]));
			this.oModel.setProperty("/atualizado", sAtual ? this._t("torreAtualizado", [fDataHora.format(new Date(sAtual))]) : this._t("torreAtualizadoSem"));

			// --- O micrográfico: por hora quando é um dia, por dia nos outros ---
			var aChaves = [], oIdx = {};
			if (r.dias === 1) {
				for (var h = 0; h < 24; h++) { var sH = String(h).padStart(2, "0"); oIdx[sH] = aChaves.length; aChaves.push(sH); }
			} else {
				for (var d = new Date(r.de); d <= r.ate; d = mais(d, 1)) { oIdx[iso(d)] = aChaves.length; aChaves.push(iso(d)); }
			}
			var fChave = function (x) { return r.dias === 1 ? x.Hora : x.Dia; };
			var aMicro = aChaves.map(function () { return { ch: 0, bar: 0, acoes: 0, fora: 0, ias: {}, casos: 0 }; });
			L.forEach(function (x) {
				var b = aMicro[oIdx[fChave(x)]];
				if (!b || x.Tipo === "CASO") { return; }
				var bLic = x.Tipo === "BARRADA" && x.Agente === "(sem licença)";
				if (x.Tipo !== "FORA") { b.ch += x.Qtd; }
				if (!bLic) { b.acoes += x.Qtd; }
				if ((x.Tipo === "BARRADA" && !bLic) || x.Tipo === "FORA") {
					b.fora += x.Qtd;
					if (x.Cadastrado === "X") { b.ias[x.Agente] = true; }
				}
			});
			this._casosEntre(r.de, r.ate).forEach(function (c) {
				var t = new Date(c.AbertoEm), k = r.dias === 1 ? String(t.getHours()).padStart(2, "0") : iso(t);
				if (aMicro[oIdx[k]]) { aMicro[oIdx[k]].casos += 1; }
			});
			var fMicro = function (f) { return aMicro.map(function (b, i) { return { x: i, y: f(b) }; }); };

			// --- Os 4 números: a cor da variação diz bom ou ruim, nunca subiu ou desceu ---
			var bPede = aAbertos.length > 0 || this._pends.length > 0;
			var fVar = function (nAgora, nAntes, bMenosEBom, bPt) {
				var nDif = Math.round((nAgora - nAntes) * 10) / 10;
				var sTxt = nDif === 0 ? that._t(r.dias === 1 ? "torreVarIgualOntem" : "torreVarIgualPeriodo")
					: that._t(bPt ? "torreVarDifPt" : "torreVarDif", [nDif > 0 ? "+" : "−", num(Math.abs(nDif)), r.antes]);
				var sCor = nDif === 0 ? "Neutral" : ((nDif < 0) === bMenosEBom ? "Good" : (bPede ? "Critical" : "Neutral"));
				return { rodape: sTxt, rodapeCor: sCor };
			};
			var oIas = fVar(aFora.length, aForaAnt.length, true);
			var oPct = fVar(s.PCT, a.PCT, true, true);
			var oCh = fVar(s.TOTAL, a.TOTAL, true);
			oCh.rodapeCor = "Neutral";  // menos volume não é problema, e mais volume sozinho também não
			var oCs = fVar(nNovos, nNovosAnt, true);
			oCs.rodape = this._plural(nNovos, "torreCasosNovos") + " · " + oCs.rodape;
			this.oModel.setProperty("/cards", {
				ias: Object.assign(oIas, { valor: num(aFora.length), sub: this._t("torreIasSub", [num(aAtivos.length)]),
					cor: aFora.some(function (k) { return oCasoIa[k]; }) ? "Critical" : "Neutral",
					anormal: aFora.some(function (k) { return oCasoIa[k]; }) ? "sim" : "nao",
					micro: fMicro(function (b) { return Object.keys(b.ias).length; }), microCor: "Neutral" }),
				pct: Object.assign(oPct, { valor: num(s.PCT), sub: this._t("torrePctSub", [num(s.FORAPOL), num(s.ACOES)]),
					cor: s.PCT > 20 && bPede ? "Critical" : "Neutral", anormal: s.PCT > 20 && bPede ? "sim" : "nao",
					micro: fMicro(function (b) { return b.acoes ? Math.round(1000 * b.fora / b.acoes) / 10 : 0; }), microCor: "Neutral" }),
				chamadas: Object.assign(oCh, { valor: num(s.TOTAL), sub: this._plural(s.BARRADA, "torreChamadasSub"),
					anormal: "nao", micro: fMicro(function (b) { return b.ch; }), microCor: "Neutral" }),
				casos: Object.assign(oCs, { valor: num(aAbertos.length), sub: aCriticos.length ? this._plural(aCriticos.length, "torreCasosCriticos") : this._t("torreCasosNenhumCritico"),
					cor: aCriticos.length ? "Error" : (aAbertos.length ? "Critical" : "Good"), anormal: aAbertos.length ? "sim" : "nao",
					micro: fMicro(function (b) { return b.casos; }), microCor: aAbertos.length ? "Critical" : "Neutral" })
			});

			// --- O gráfico ---
			this.oModel.setProperty("/tituloSerie", this._t(r.dias === 1 ? "torreSerieTituloDia" : "torreSerieTituloDias"));
			var aSerie = aChaves.map(function (k) {
				return { Chave: k, Rotulo: r.dias === 1 ? that._t("torreSerieHora", [String(parseInt(k, 10))]) : (r.dias > 10 ? fDiaMes.format(deIso(k)) : fDiaSemana.format(deIso(k))),
					Permitidas: 0, Barradas: 0, Casos: aMicro[oIdx[k]].casos };
			});
			L.forEach(function (x) {
				var t = aSerie[oIdx[fChave(x)]];
				if (!t) { return; }
				if (x.Tipo === "CHAMADA") { t.Permitidas += x.Qtd; }
				if (x.Tipo === "BARRADA") { t.Barradas += x.Qtd; }
			});
			this.oModel.setProperty("/serie", aSerie);

			this._pedem(aAbertos);
			this._montarIas(aAtivos);
			this._frase(aFora, aAbertos, aCriticos, s);
			this._aplicarFiltro();
		},

		// ---------- "Pedem você": os casos abertos e as pendências abertas, até 3 ----------

		_pedem: function (aAbertos) {
			var that = this, aItens = [];
			aAbertos.forEach(function (c) {
				var g = GRAV[c.Gravidade] || 1;
				aItens.push({ tipo: "CASO", ordem: 10 + g, id: c.CasoId, agente: limpo(c.AgenteId),
					icone: "sap-icon://alert", cor: g >= 4 ? "vermelho" : "laranja", estado: g >= 4 ? "Error" : "Warning",
					frase: that._t("torrePedeCasoFrase", [that._nome[limpo(c.AgenteId)] || limpo(c.AgenteId) || limpo(c.Humano),
						that._horasDesde(c.AbertoEm), that._plural(c.Pontos, "torrePontos")]),
					sub: that._t(c.Estado === "A" ? "torrePedeCasoSubAnalise" : "torrePedeCasoSubNovo", [that._t(GRAV_TXT[c.Gravidade] || "torreGravBaixa")]),
					valor: num(c.Pontos), pontos: Number(c.Pontos || 0), unidade: that._t("torreUnPontos"), botao: that._t("torreBotaoRaioX") });
			});
			this._pends.forEach(function (p) {
				var nDias = p.Prazo ? Math.round((deIso(p.Prazo) - hoje()) / 864e5) : null;
				var bVencida = nDias !== null && nDias < 0;
				aItens.push({ tipo: "PEND", ordem: bVencida ? 13 : 5, id: p.PendId, icone: "sap-icon://task", cor: bVencida ? "laranja" : "azul",
					estado: bVencida ? "Warning" : "Information",
					frase: limpo(p.Titulo) || that._t("torrePendNumero", [limpo(p.Numero)]),
					sub: [that._estadoPend(p.Estado)[0], p.Dono ? that._t("torrePendSubDono", [limpo(p.Dono)]) : "",
						p.Prazo ? that._t("torrePendSubPrazo", [br(p.Prazo)]) : ""].filter(Boolean).join(" · "),
					valor: nDias === null ? "" : num(Math.abs(nDias)), unidade: nDias === null ? "" : that._t(bVencida ? "torreUnDiasAtraso" : "torreUnDiasPrazo"),
					botao: that._t("torreBotaoAbrir") });
			});
			// P8: a evidência que espera validação também pede você (depois dos casos e das pendências vencidas)
			(this._evids || []).forEach(function (e) {
				aItens.push({ tipo: "EVID", ordem: 4, id: e.evidId, icone: "sap-icon://inspect", cor: "azul", estado: "Information",
					frase: that._t("torreEvidFrase", [limpo(e.titulo)]),
					sub: e.coletadoEm ? that._t("torreEvidColetadaPorEm", [limpo(e.coletadoPor), fData.format(new Date(e.coletadoEm))])
						: that._t("torreEvidColetadaPor", [limpo(e.coletadoPor)]),
					valor: "", unidade: "", botao: that._t("torreBotaoConferir") });
			});
			// No mesmo nível, o caso com mais pontos vem primeiro
			aItens.sort(function (x, y) { return y.ordem - x.ordem || ((y.pontos || 0) - (x.pontos || 0)); });
			this._todosPedem = aItens;
			var sSub = this._t("torrePedemSubVazio");
			if (aItens.length) {
				var sCasos = this._plural(aAbertos.length, "torreCasosAbertos"), sPends = this._plural(this._pends.length, "torrePendAbertas");
				sSub = (this._evids || []).length ? this._t("torreLista3", [sCasos, sPends, this._plural(this._evids.length, "torreEvidValidar")])
					: this._t("torreLista2", [sCasos, sPends]);
				if (aItens.length > 3) { sSub = this._t("torrePedemSubTop3", [sSub]); }
			}
			this.oModel.setProperty("/pedemSub", sSub);
			this.oModel.setProperty("/pedem", aItens.slice(0, 3));
		},

		onPede: function (oEv) {
			var o = oEv.getSource().getBindingContext("v").getObject();
			if (o.tipo === "CASO") {
				this._cruzar("AigRaioXV2", "display", { agente: o.agente });
				return;
			}
			if (o.tipo === "EVID") {
				var ev = (this._evids || []).filter(function (x) { return x.evidId === o.id; })[0];
				if (ev) { this._abrirEvid(ev); }
				return;
			}
			var p = this._pends.filter(function (x) { return x.PendId === o.id; })[0];
			if (p) { this._abrirPend(p); }
		},

		// ---------- o painel lateral da pendência (iniciar, corrigir, fechar: as ações que ela já tem) ----------

		// O estado da pendência: [o texto, a cor]; o código desconhecido aparece como veio
		_estadoPend: function (sEstado) {
			var e = PEND_EST[sEstado];
			return e ? [this._t(e[0]), e[1]] : [sEstado, "None"];
		},
		_abrirPend: function (p) {
			var e = this._estadoPend(p.Estado);
			this.oModel.setProperty("/pend", Object.assign({}, p, {
				Numero: limpo(p.Numero), Titulo: limpo(p.Titulo), Dono: limpo(p.Dono) || this._t("torrePendSemDono"), Passo: limpo(p.Passo) || "—", Prova: limpo(p.Prova),
				estadoTexto: e[0], estadoCor: e[1], prazoTexto: p.Prazo ? br(p.Prazo) : this._t("torrePendSemPrazo"),
				origemTexto: p.Origem === "CASO" ? this._t("torrePendOrigemCaso") : (limpo(p.Origem) || this._t("torrePendOrigemMao"))
			}));
			this.oModel.setProperty("/pendTexto", "");
			this.oModel.setProperty("/pendDica", this._t(p.Estado === "V" ? "torrePendDicaVerificar" : "torrePendDica"));
			this.oModel.setProperty("/painel", "PEND");
			this.oModel.setProperty("/layout", "TwoColumnsMidExpanded");
		},
		_abrirEvid: function (e) {
			this.oModel.setProperty("/evid", { id: e.evidId, Titulo: limpo(e.titulo), Conteudo: limpo(e.conteudo),
				coletada: e.coletadoEm ? this._t("torreEvidColetadaPainel", [limpo(e.coletadoPor), fDataHora.format(new Date(e.coletadoEm))])
					: this._t("torreEvidColetadaPainelSemData", [limpo(e.coletadoPor)]) });
			this.oModel.setProperty("/painel", "EVID");
			this.oModel.setProperty("/layout", "TwoColumnsMidExpanded");
		},
		// P8 (27/11/2026): validar e reprovar a evidência (as ações da Evidência no RAP). O motor decide: quem coletou
		// não valida, e a validação é uma linha nova (a evidência nunca muda).
		_evidAcao: function (sAcao, sOk) {
			var that = this, m = this.oModel, e = m.getProperty("/evid");
			if (!e || !e.id) { return; }
			var oAcao = this.getOwnerComponent().getModel("obj").bindContext("/Evidencia(" + e.id + ")/" + NS + sAcao + "(...)", null, { $$groupId: "$direct" });
			m.setProperty("/pendOcupada", true);
			oAcao.execute().then(function () {
				MessageToast.show(sOk);
				m.setProperty("/layout", "OneColumn");
				return that.carregar();
			}).catch(function (err) {
				MessageBox.error(that._t("torreSapNaoAceitou", [that._odErro(err)]));
			}).finally(function () { m.setProperty("/pendOcupada", false); });
		},
		onEvidValidar: function () { this._evidAcao("validar", this._t("torreEvidValidada")); },
		onEvidReprovar: function () { this._evidAcao("reprovar", this._t("torreEvidReprovada")); },
		onFecharPainel: function () { this.oModel.setProperty("/layout", "OneColumn"); },
		_pendAcao: function (sAcao, bTexto, sOk) {
			var that = this, m = this.oModel, p = m.getProperty("/pend"), sTexto = limpo(m.getProperty("/pendTexto"));
			if (bTexto && !sTexto) { MessageToast.show(this._t("torrePendEscrevaProva")); return; }
			var oAcao = this.getOwnerComponent().getModel("obj").bindContext("/Pendencia(" + p.PendId + ")/" + NS + sAcao + "(...)", null, { $$groupId: "$direct" });
			if (bTexto) { oAcao.setParameter("Texto", sTexto.slice(0, 255)); }
			m.setProperty("/pendOcupada", true);
			oAcao.execute().then(function () {
				MessageToast.show(sOk);
				m.setProperty("/layout", "OneColumn");
				return that.carregar();
			}).catch(function (e) {
				MessageBox.error(that._t("torreSapNaoAceitou", [that._odErro(e)]));
			}).finally(function () { m.setProperty("/pendOcupada", false); });
		},
		onPendIniciar: function () { this._pendAcao("iniciar", false, this._t("torrePendIniciada")); },
		onPendCorrigir: function () { this._pendAcao("corrigir", true, this._t("torrePendCorrigida")); },
		onPendFechar: function () { this._pendAcao("fechar", true, this._t("torrePendFechada")); },

		// ---------- as IAs no período: até 5, sem rolagem interna ----------

		_montarIas: function (aAtivos) {
			var that = this, oUso = {}, oCad = {};
			this._agentes.forEach(function (ag) { oCad[ag.AgenteId] = ag; });
			this._linhas.forEach(function (x) {
				if (x.Tipo === "CASO" || x.Agente === "(sem licença)") { return; }
				var u = oUso[x.Agente] || (oUso[x.Agente] = { Nome: x.AgenteNome || x.Agente, Cadastrado: x.Cadastrado, ch: 0, bar: 0, fora: 0 });
				if (x.Tipo === "CHAMADA" || x.Tipo === "ERRO") { u.ch += x.Qtd; }
				if (x.Tipo === "BARRADA") { u.bar += x.Qtd; u.ch += x.Qtd; }
				if (x.Tipo === "FORA") { u.fora += x.Qtd; }
			});
			var oPede = {};
			(this.oModel.getProperty("/pedem") || []).forEach(function (p) { if (p.agente) { oPede[p.agente] = true; } });
			var aIds = aAtivos.map(function (ag) { return ag.AgenteId; });
			Object.keys(oUso).forEach(function (k) { if (aIds.indexOf(k) < 0) { aIds.push(k); } });
			var aIas = aIds.map(function (k) {
				var ag = oCad[k], u = oUso[k] || { ch: 0, bar: 0, fora: 0 }, c = that._casoIa[k];
				var o = { Agente: k, Nome: (ag && (ag.Nome || ag.AgenteId)) || u.Nome || k, Cadastrada: !!ag, Chamadas: u.ch, Barradas: u.bar, Fora: u.fora, Caso: !!c };
				if (c) {
					o.Selo = that._t("torreSeloCaso"); o.Estado = c.Gravidade === "CRITICA" ? "Error" : "Warning"; o.Cor = c.Gravidade === "CRITICA" ? "vermelho" : "laranja"; o.Ordem = 0;
				} else if (u.fora) {
					o.Selo = that._t("torreSeloAlerta"); o.Estado = "Warning"; o.Cor = "laranja"; o.Ordem = 1;
				} else if (u.bar) {
					o.Selo = that._t("torreSeloBarrada"); o.Estado = "Information"; o.Cor = "azul"; o.Ordem = 2;
				} else if (u.ch) {
					o.Selo = that._t("torreSeloAtiva"); o.Estado = "Success"; o.Cor = "verde"; o.Ordem = 3;
				} else {
					o.Selo = that._t("torreSeloSemUso"); o.Estado = "None"; o.Cor = "cinza"; o.Ordem = 4;
				}
				if (!ag) { o.Ordem += 0.5; }
				// A IA que já está em "Pedem você" aparece aqui só com a faixa de estado, sem repetir a frase
				var sUso = u.ch ? (u.bar ? that._t("torreIaUsoBarradas", [that._plural(u.ch, "torreChamadas"), num(u.bar)]) : that._plural(u.ch, "torreChamadas"))
					: that._t("torreIaSemChamadas");
				o.Linha = oPede[k] ? "" : [ag ? (limpo(ag.Dono) || that._t("torreIaSemDono")) : that._t("torreIaSemCadastro"), sUso,
					u.fora ? that._t("torreIaPorFora", [num(u.fora)]) : ""].filter(Boolean).join(" · ");
				return o;
			});
			aIas.sort(function (p, q) { return p.Ordem - q.Ordem || q.Barradas - p.Barradas || q.Chamadas - p.Chamadas; });
			this._ias = aIas;
		},
		_mostrarIas: function (aLista) {
			var bTodas = this.oModel.getProperty("/todas");
			this.oModel.setProperty("/iasVisiveis", bTodas ? aLista : aLista.slice(0, 5));
			this.oModel.setProperty("/iasSub", this._t("torreIasCardSub"));
			this.oModel.setProperty("/verTodasTexto", aLista.length <= 5 ? "" : (bTodas ? this._t("torreIasSo5") : this._t("torreIasVerTodas", [num(aLista.length)])));
		},
		onVerTodas: function () {
			this.oModel.setProperty("/todas", !this.oModel.getProperty("/todas"));
			this._aplicarFiltro();
		},

		// ---------- a frase do dia: a cor segue a regra ----------

		_frase: function (aFora, aAbertos, aCriticos, s) {
			var r = this._r, that = this, e = {};
			// O dado mais sensível que a porta barrou no período, pela categoria (vem do banco, na rota v2/kpi)
			var oPior = this._pior && this._pior.sensivel ? { agente: this._nome[this._pior.agente] || this._pior.agente, oQue: this._pior.frase } : null;
			var nPend = this._pends.length;
			if (aCriticos.length) {
				var c = aCriticos.sort(function (x, y) { return y.Pontos - x.Pontos; })[0];
				e.tipo = "Error"; e.icone = "sap-icon://alert";
				var sIa = that._nome[limpo(c.AgenteId)] || limpo(c.AgenteId), sPontos = that._plural(c.Pontos, "torrePontos");
				e.frase = aCriticos.length === 1 ? that._t("torreFraseCriticoUm", [sIa, sPontos])
					: that._t("torreFraseCriticoMuitos", [num(aCriticos.length), sIa, sPontos]);
			} else if (aAbertos.length || nPend) {
				e.tipo = "Warning"; e.icone = "sap-icon://warning";
				var sCasos = aAbertos.length ? that._plural(aAbertos.length, "torreCasosAbertos") : "", sPends = nPend ? that._plural(nPend, "torrePendAbertas") : "";
				var sQuem = sCasos && sPends ? that._t("torreLista2", [sCasos, sPends]) : (sCasos || sPends);
				var sPede = that._t(aAbertos.length + nPend === 1 ? "torreFrasePedeUm" : "torreFrasePedeMuitos", [sQuem]);
				e.frase = aFora.length ? that._t("torreFraseComFora", [that._t(aFora.length === 1 ? "torreFraseForaUm" : "torreFraseForaMuitos",
					[num(aFora.length), r.quando]), sPede]) : sPede;
			} else if (s.BARRADA || s.FORA) {
				e.tipo = "Information"; e.icone = "sap-icon://locked";
				var sPedidos = that._plural(s.BARRADA - s.LICENCA, "torrePedidos");
				// O "o quê" do mais sensível vem do banco (a categoria em ZAIG_CATEG): o app só o mostra
				e.frase = oPior && oPior.oQue ? that._t("torreFraseBarrouSensivel", [sPedidos, r.quando, oPior.agente, oPior.oQue])
					: that._t("torreFraseBarrou", [sPedidos, r.quando]);
			} else {
				e.tipo = "Success"; e.icone = "sap-icon://sys-enter-2";
				e.frase = that._t("torreFraseOk", [r.quando]);
			}
			this.oModel.setProperty("/estado", e);
		},

		// ---------- clicar no número filtra a tela (sem diálogo) ----------

		onCard: function (oEv) {
			var sCard = oEv.getSource().data("card");
			this.oModel.setProperty("/filtro", this.oModel.getProperty("/filtro") === sCard ? "" : sCard);
			this._aplicarFiltro();
		},
		onLimparFiltro: function () {
			this.oModel.setProperty("/filtro", "");
			this._aplicarFiltro();
		},
		_aplicarFiltro: function () {
			var f = this.oModel.getProperty("/filtro"), a = this._ias || [], aPed = this._todosPedem || [], sTxt = "";
			if (f === "ias" || f === "pct") {
				a = a.filter(function (i) { return i.Cadastrada && (i.Barradas || i.Fora); });
				sTxt = this._t("torreFiltroIas", [this._r.quando, num(a.length)]);
			} else if (f === "chamadas") {
				a = a.filter(function (i) { return i.Chamadas > 0; });
				sTxt = this._t("torreFiltroChamadas", [this._r.quando, num(a.length)]);
			} else if (f === "casos") {
				a = a.filter(function (i) { return i.Caso; });
				aPed = aPed.filter(function (p) { return p.tipo === "CASO"; });
				sTxt = this._t("torreFiltroCasos", [num(a.length)]);
			}
			this.oModel.setProperty("/filtroTexto", sTxt);
			if (f === "casos" || !f) { this.oModel.setProperty("/pedem", aPed.slice(0, 3)); }
			this._mostrarIas(a);
		},

		onSelSerie: function (oEv) {
			var d = (oEv.getParameter("data") || [])[0];
			if (!d) { return; }
			var t = this.oModel.getProperty("/serie")[d.data._context_row_number];
			if (t) {
				MessageToast.show(this._t("torreSerieToast", [t.Rotulo, this._plural(t.Permitidas, "torrePermitidas"), this._plural(t.Barradas, "torreBarradas"),
					this._plural(t.Casos, "torreCasosAbertos")]), { duration: 4000 });
			}
		},

		// ---------- navegar ----------

		// P6: o dia 1 leva a conectar a primeira IA
		onConectarPrimeira: function () { this._cruzar("AigIasV2", "display"); },

		onNomeIa: function (oEv) {
			var o = oEv.getSource().getBindingContext("v").getObject();
			this._cruzar("AigRaioXV2", "display", { agente: o.Agente });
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
		}
	});
});

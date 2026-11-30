# Inventário do SAP

O que o AI Governance tem no S/4 de teste (RIEVO, client 250) e onde cada coisa mora no repositório. Se o acesso ao S/4 cair, este repositório basta para reconstruir o produto noutro SAP: o fonte de cada objeto de texto, os apps, a configuração em `dados/` e, para o que não tem fonte, a classe que o recria.

Gerado em 26/11/2026 pela IA, objeto por objeto: o fonte ativo no SAP lido pelo Speed Up (só leitura) e comparado com o repositório, sem diferença de fim de linha nem de espaço no fim. O que faltava ou estava diferente foi gravado no repositório com o fonte do SAP. A gravação segue o `node gerar_inventario.js` da sessão; o próximo inventário refaz a conta.

**Os números:** 350 objetos de texto; 327 iguais ao SAP; 2 diferentes e 11 faltando, agora gravados com o fonte do SAP; 10 com o repositório à frente do SAP (o fonte novo pronto e preso numa reserva do Speed Up, ou a subir pela sessão dona); 0 sem leitura de texto no SAP. Mais 7 apps e 113 objetos sem fonte em texto.

## O pacote ZAIG: o código e o dicionário

| Objeto | Tipo | Pacote | Ordem | No repositório | Igual ao SAP |
|---|---|---|---|---|---|
| ZC_AIG_AG_CAD | Comportamento RAP | ZAIG | S4HK914348 | `agentes/zc_aig_ag_cad.bdef.asbdef` | sim |
| ZC_AIG_AGENTE | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_agente.bdef.asbdef` | sim |
| ZC_AIG_CONFIG | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_config.bdef.asbdef` | sim |
| ZC_AIG_PERFIL | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_perfil.bdef.asbdef` | sim |
| ZC_AIG_RX_CFG | Comportamento RAP | ZAIG | S4HK914263 | `raiox-s4/zc_aig_rx_cfg.bdef.asbdef` | sim |
| ZC_AIG_RX_EXC | Comportamento RAP | ZAIG | S4HK914263 | `raiox-s4/zc_aig_rx_exc.bdef.asbdef` | sim |
| ZI_AIG_CASO | Comportamento RAP | ZAIG | — | `objetos/zi_aig_caso.bdef.asbdef` | sim |
| ZI_AIG_EVID | Comportamento RAP | ZAIG | — | `objetos/zi_aig_evid.bdef.asbdef` | sim |
| ZI_AIG_PEND | Comportamento RAP | ZAIG | — | `objetos/zi_aig_pend.bdef.asbdef` | sim |
| ZR_AIG_AG_CAD | Comportamento RAP | ZAIG | S4HK914348 | `agentes/zr_aig_ag_cad.bdef.asbdef` | sim |
| ZR_AIG_AGENTE | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_agente.bdef.asbdef` | sim |
| ZR_AIG_CONFIG | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_config.bdef.asbdef` | sim |
| ZR_AIG_PERFIL | Comportamento RAP | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_perfil.bdef.asbdef` | sim |
| ZR_AIG_RX_CFG | Comportamento RAP | ZAIG | S4HK914263 | `raiox-s4/zr_aig_rx_cfg.bdef.asbdef` | sim |
| ZR_AIG_RX_EXC | Comportamento RAP | ZAIG | S4HK914263 | `raiox-s4/zr_aig_rx_exc.bdef.asbdef` | sim |
| ZBP_AIG_AG_CAD | Classe | ZAIG | S4HK914348 | `agentes/zbp_aig_ag_cad.clas.abap`<br>`agentes/zbp_aig_ag_cad.clas.locals_imp.abap` | sim |
| ZBP_AIG_AGENTE | Classe | ZAIG | S4HK914283 | `central-de-agentes/zbp_aig_agente.clas.abap`<br>`central-de-agentes/zbp_aig_agente.clas.locals_imp.abap` | sim |
| ZBP_AIG_CASO | Classe | ZAIG | — | `objetos/zbp_aig_caso.clas.abap`<br>`objetos/zbp_aig_caso.clas.locals_imp.abap` | não: o repositório está à frente (a classe lcl_msg com a recusa inteira, a versão certa; presa numa reserva do Speed Up) |
| ZBP_AIG_CONFIG | Classe | ZAIG | S4HK914283 | `central-de-agentes/zbp_aig_config.clas.abap`<br>`central-de-agentes/zbp_aig_config.clas.locals_imp.abap` | sim |
| ZBP_AIG_EVID | Classe | ZAIG | — | `objetos/zbp_aig_evid.clas.abap`<br>`objetos/zbp_aig_evid.clas.locals_imp.abap` | não: o repositório está à frente (a classe lcl_msg com a recusa inteira, a versão certa; presa numa reserva do Speed Up) |
| ZBP_AIG_PEND | Classe | ZAIG | — | `objetos/zbp_aig_pend.clas.abap`<br>`objetos/zbp_aig_pend.clas.locals_imp.abap` | não: o repositório está à frente (a classe lcl_msg com a recusa inteira, a versão certa; presa numa reserva do Speed Up) |
| ZBP_AIG_PERFIL | Classe | ZAIG | S4HK914283 | `central-de-agentes/zbp_aig_perfil.clas.abap`<br>`central-de-agentes/zbp_aig_perfil.clas.locals_imp.abap` | sim |
| ZBP_AIG_RX_CFG | Classe | ZAIG | S4HK914263 | `raiox-s4/zbp_aig_rx_cfg.clas.abap`<br>`raiox-s4/zbp_aig_rx_cfg.clas.locals_imp.abap` | sim |
| ZBP_AIG_RX_EXC | Classe | ZAIG | S4HK914263 | `raiox-s4/zbp_aig_rx_exc.clas.abap`<br>`raiox-s4/zbp_aig_rx_exc.clas.locals_imp.abap` | sim |
| ZCL_AIG_AG_ATACANTE | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_atacante.clas.abap` | sim |
| ZCL_AIG_AG_CERTIFICADO | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_certificado.clas.abap` | sim |
| ZCL_AIG_AG_INSTALAR | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_instalar.clas.abap` | sim |
| ZCL_AIG_AG_INVESTIGADOR | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_investigador.clas.abap` | sim |
| ZCL_AIG_AG_MOTOR | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_motor.clas.abap` | sim |
| ZCL_AIG_AG_PROVA | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_prova.clas.abap` | sim |
| ZCL_AIG_AG_PROVA_HTTP | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ag_prova_http.clas.abap` | sim |
| ZCL_AIG_AGT_TESTE | Classe | ZAIG | S4HK914263 | `central-de-agentes/zcl_aig_agt_teste.clas.abap` | sim |
| ZCL_AIG_APPS_INDICE | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_apps_indice.clas.abap` | sim |
| ZCL_AIG_AUDITORIA | Classe | ZAIG | S4HK914348 | `auditoria/zcl_aig_auditoria.clas.abap` | sim |
| ZCL_AIG_BADI_INSTALAR | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_badi_instalar.clas.abap` | não: o repositório está à frente (a apagar (decisão de 25/11), presa no Speed Up) |
| ZCL_AIG_BLOQUEIO | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_bloqueio.clas.abap` | sim |
| ZCL_AIG_CACHE_SERVICOS | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_cache_servicos.clas.abap` | sim |
| ZCL_AIG_CAT_ATAQUE | Classe | ZAIG | S4HK914348 | `categorias/zcl_aig_cat_ataque.clas.abap` | sim |
| ZCL_AIG_CAT_INSTALAR | Classe | ZAIG | S4HK914348 | `categorias/zcl_aig_cat_instalar.clas.abap` | sim |
| ZCL_AIG_CAT_PROVA | Classe | ZAIG | S4HK914348 | `categorias/zcl_aig_cat_prova.clas.abap` | sim |
| ZCL_AIG_CATALOGO | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_catalogo.clas.abap` | sim |
| ZCL_AIG_CATEGORIA | Classe | ZAIG | S4HK914348 | `categorias/zcl_aig_categoria.clas.abap`<br>`categorias/zcl_aig_categoria.clas.testclasses.abap` | sim |
| ZCL_AIG_FERRAMENTAS | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_ferramentas.clas.abap` | não: o repositório está à frente (a S_DEVELOP por objeto (item 4), presa no Speed Up) |
| ZCL_AIG_FLP_AREA | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_area.clas.abap` | sim |
| ZCL_AIG_FLP_CATALOGO | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_catalogo.clas.abap` | sim |
| ZCL_AIG_FLP_IAS | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_flp_ias.clas.abap` | sim |
| ZCL_AIG_FLP_INSTALAR | Classe | ZAIG | S4HK914263 | `central-de-agentes/zcl_aig_flp_instalar.clas.abap` | sim (a cópia antiga em raiox-s4 saiu (fonte única)) |
| ZCL_AIG_FLP_PAGINA | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_pagina.clas.abap` | sim |
| ZCL_AIG_FLP_PROVA | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_flp_prova.clas.abap` | sim |
| ZCL_AIG_FLP_QUATRO | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_quatro.clas.abap` | sim |
| ZCL_AIG_FLP_TITULOS | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_titulos.clas.abap` | sim |
| ZCL_AIG_FLP_TRES | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_flp_tres.clas.abap` | sim |
| ZCL_AIG_FUNCAO | Classe | ZAIG | S4HK914348 | `categorias/zcl_aig_funcao.clas.abap` | sim |
| ZCL_AIG_GR_API | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_gr_api.clas.abap` | sim |
| ZCL_AIG_GR_HTTP | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_gr_http.clas.abap` | sim |
| ZCL_AIG_GR_INSTALAR | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_gr_instalar.clas.abap` | sim |
| ZCL_AIG_GR_PORQUE | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_gr_porque.clas.abap` | sim |
| ZCL_AIG_IA_ANTHROPIC | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ia_anthropic.clas.abap` | sim |
| ZCL_AIG_IA_SAPHUB | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_ia_saphub.clas.abap` | sim |
| ZCL_AIG_INSTALAR | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_instalar.clas.abap` | sim |
| ZCL_AIG_INV_ANOMALIA | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_anomalia.clas.abap` | sim |
| ZCL_AIG_INV_FLP | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_flp.clas.abap` | sim |
| ZCL_AIG_INV_HTTP | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_http.clas.abap` | sim |
| ZCL_AIG_INV_INSTALAR | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_instalar.clas.abap` | sim |
| ZCL_AIG_INV_PROVA | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_prova.clas.abap` | sim |
| ZCL_AIG_INV_PUBLICAR | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_publicar.clas.abap` | sim |
| ZCL_AIG_INV_TEMA | Classe | ZAIG | S4HK914348 | `investigacao/zcl_aig_inv_tema.clas.abap` | não: o repositório está à frente (as regras L no caso, presa no Speed Up) |
| ZCL_AIG_KPI_AGREGAR | Classe | ZAIG | S4HK914348 | `visao-geral/zcl_aig_kpi_agregar.clas.abap` | sim |
| ZCL_AIG_KPI_INSTALAR | Classe | ZAIG | S4HK914348 | `visao-geral/zcl_aig_kpi_instalar.clas.abap` | sim |
| ZCL_AIG_LICENCA | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_licenca.clas.abap` | sim |
| ZCL_AIG_MCP_HTTP | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_mcp_http.clas.abap` | sim |
| ZCL_AIG_MON_API | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_api.clas.abap` | sim |
| ZCL_AIG_MON_ATIVIDADE | Classe | ZAIG | S4HK914348 | `agentes/zcl_aig_mon_atividade.clas.abap` | sim |
| ZCL_AIG_MON_FLP | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_flp.clas.abap` | sim |
| ZCL_AIG_MON_HTTP | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_http.clas.abap` | sim |
| ZCL_AIG_MON_INSTALAR | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_instalar.clas.abap` | sim |
| ZCL_AIG_MON_PORQUE | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_porque.clas.abap` | sim |
| ZCL_AIG_MON_PUBLICAR | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_mon_publicar.clas.abap` | sim |
| ZCL_AIG_OBJ_CALC | Classe | ZAIG | — | `objetos/zcl_aig_obj_calc.clas.abap` | sim |
| ZCL_AIG_OBJ_DADOS | Classe | ZAIG | — | `objetos/zcl_aig_obj_dados.clas.abap` | sim |
| ZCL_AIG_OBJ_INSTALAR | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_instalar.clas.abap` | sim, gravado agora (faltava; substituída pela ZCL_AIG_OBJ_JOB; a apagar com o OK do Renato) |
| ZCL_AIG_OBJ_JOB | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_job.clas.abap` | sim |
| ZCL_AIG_OBJ_LOG | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_log.clas.abap` | sim |
| ZCL_AIG_OBJ_LOGTAB | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_logtab.clas.abap` | sim, gravado agora (faltava; substituída pela ZCL_AIG_OBJ_LOG; a apagar com o OK do Renato) |
| ZCL_AIG_OBJ_PROVA | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_prova.clas.abap` | sim |
| ZCL_AIG_OBJ_PROVA2 | Classe | ZAIG | — | `objetos/zcl_aig_obj_prova2.clas.abap` | sim |
| ZCL_AIG_OBJ_PROVA3 | Classe | ZAIG | — | `objetos/zcl_aig_obj_prova3.clas.abap` | sim |
| ZCL_AIG_OBJ_PUBLICAR | Classe | ZAIG | — | `objetos/zcl_aig_obj_publicar.clas.abap` | sim |
| ZCL_AIG_OBJ_VIGIA | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_obj_vigia.clas.abap` | sim |
| ZCL_AIG_OBJETOS | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_objetos.clas.abap` | sim |
| ZCL_AIG_OBJETOS_TESTE | Classe | ZAIG | S4HK914348 | `objetos/zcl_aig_objetos_teste.clas.abap` | sim |
| ZCL_AIG_PAPEL_APAGAR_ANTIGO | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_papel_apagar_antigo.clas.abap` | sim |
| ZCL_AIG_PAPEL_AUT | Classe | ZAIG | S4HK914263 | `central-de-agentes/zcl_aig_papel_aut.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_PAPEL_GOVERNANCA | Classe | ZAIG | S4HK914348 | `monitor/zcl_aig_papel_governanca.clas.abap` | sim |
| ZCL_AIG_PAPEL_MENU | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_papel_menu.clas.abap` | sim |
| ZCL_AIG_PAPEL_TESTE | Classe | ZAIG | S4HK914263 | `central-de-agentes/zcl_aig_papel_teste.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_POL_INSTALAR | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_pol_instalar.clas.abap` | sim |
| ZCL_AIG_POL_VE | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_pol_ve.clas.abap` | sim |
| ZCL_AIG_POLITICA | Classe | ZAIG | S4HK914348 | `guardrails/zcl_aig_politica.clas.abap` | sim |
| ZCL_AIG_PORTA | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_porta.clas.abap`<br>`central-de-agentes/zcl_aig_porta.clas.testclasses.abap` | não: o repositório está à frente (o comentário P07/P12, preso no Speed Up; os IDs P (item 1), preso no Speed Up) |
| ZCL_AIG_PROVA | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova.clas.abap` | sim |
| ZCL_AIG_PROVA_API | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova_api.clas.abap` | sim |
| ZCL_AIG_PROVA_AVISO | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova_aviso.clas.abap` | sim |
| ZCL_AIG_PROVA_BLOQ | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova_bloq.clas.abap` | sim |
| ZCL_AIG_PROVA_DEV | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova_dev.clas.abap` | sim |
| ZCL_AIG_PROVA_V2 | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_prova_v2.clas.abap` | sim |
| ZCL_AIG_PUBLICAR | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_publicar.clas.abap` | sim |
| ZCL_AIG_REGRA_EMPRESA | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_empresa.clas.abap` | sim |
| ZCL_AIG_REGRA_EXEMPLO | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_exemplo.clas.abap` | sim |
| ZCL_AIG_REGRA_FUNCAO | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_regra_funcao.clas.abap` | sim |
| ZCL_AIG_REGRA_P01 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p01.clas.abap` | sim |
| ZCL_AIG_REGRA_P02 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p02.clas.abap` | sim |
| ZCL_AIG_REGRA_P03 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p03.clas.abap` | sim |
| ZCL_AIG_REGRA_P04 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p04.clas.abap` | sim |
| ZCL_AIG_REGRA_P05 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p05.clas.abap` | sim |
| ZCL_AIG_REGRA_P06 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p06.clas.abap` | sim |
| ZCL_AIG_REGRA_P07 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p07.clas.abap` | sim |
| ZCL_AIG_REGRA_P08 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p08.clas.abap` | sim |
| ZCL_AIG_REGRA_P09 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p09.clas.abap` | sim |
| ZCL_AIG_REGRA_P10 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p10.clas.abap` | sim |
| ZCL_AIG_REGRA_P11 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p11.clas.abap` | sim |
| ZCL_AIG_REGRA_P12 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p12.clas.abap` | sim |
| ZCL_AIG_REGRA_P16 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p16.clas.abap` | sim |
| ZCL_AIG_REGRA_P17 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p17.clas.abap` | sim |
| ZCL_AIG_REGRA_P18 | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_aig_regra_p18.clas.abap` | sim |
| ZCL_AIG_REGRA_PRODUTO | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_regra_produto.clas.abap` | sim |
| ZCL_AIG_REGRAS | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_regras.clas.abap` | sim |
| ZCL_AIG_RG_API | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_api.clas.abap` | não: o repositório está à frente (a regra por código na tela, presa no Speed Up) |
| ZCL_AIG_RG_CONTEXTO | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_contexto.clas.abap` | sim |
| ZCL_AIG_RG_CONTEXTO_FALSO | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_rg_contexto_falso.clas.abap` | sim |
| ZCL_AIG_RG_FLP_VER | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_flp_ver.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_RG_HTTP | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_http.clas.abap` | sim |
| ZCL_AIG_RG_INSTALAR | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_instalar.clas.abap` | sim |
| ZCL_AIG_RG_LIMPAR_R | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_limpar_r.clas.abap` | sim |
| ZCL_AIG_RG_PROVA | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_prova.clas.abap` | sim |
| ZCL_AIG_RG_PROVA_CLIENTE | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_prova_cliente.clas.abap` | sim |
| ZCL_AIG_RG_PROVA_R20 | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_prova_r20.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_RG_PROVA_SIMULAR | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_prova_simular.clas.abap` | sim |
| ZCL_AIG_RG_PUBLICAR | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_publicar.clas.abap` | sim |
| ZCL_AIG_RG_SONDA | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_sonda.clas.abap` | sim |
| ZCL_AIG_RG_TIRAR_R20 | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_tirar_r20.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_RG_UNICO_ATQ | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_unico_atq.clas.abap` | sim |
| ZCL_AIG_RG_UNICO_PROVA | Classe | ZAIG | S4HK914348 | `regras/zcl_aig_rg_unico_prova.clas.abap` | sim |
| ZCL_AIG_RX_COLETA | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_rx_coleta.clas.abap` | sim |
| ZCL_AIG_RX_HANA | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_rx_hana.clas.abap` | sim |
| ZCL_AIG_RX_MOTOR | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_rx_motor.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_RX_PROVA | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_rx_prova.clas.abap` | sim |
| ZCL_AIG_RX_PROVA_APP | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_rx_prova_app.clas.abap` | sim |
| ZCL_AIG_RX_PROVA_VIGIA | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_rx_prova_vigia.clas.abap` | sim |
| ZCL_AIG_RX_QUERY | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_rx_query.clas.abap` | sim |
| ZCL_AIG_RX_REGRAS | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_rx_regras.clas.abap` | sim |
| ZCL_AIG_RX_VIGIA | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_rx_vigia.clas.abap`<br>`raiox-s4/zcl_aig_rx_vigia.clas.testclasses.abap` | sim |
| ZCL_AIG_SEM_RIEVO | Classe | ZAIG | S4HK914348 | `raiox-s4/zcl_aig_sem_rievo.clas.abap` | sim |
| ZCL_AIG_TESTE_AUTORIZ | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_autoriz.clas.abap` | sim |
| ZCL_AIG_TESTE_BADI | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_badi.clas.abap` | sim |
| ZCL_AIG_TESTE_DEFEITOS | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_defeitos.clas.abap` | sim |
| ZCL_AIG_TESTE_DOCUMENTOS | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_documentos.clas.abap` | sim |
| ZCL_AIG_TESTE_GR_API | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_gr_api.clas.abap` | sim |
| ZCL_AIG_TESTE_INVEST | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_invest.clas.abap` | sim |
| ZCL_AIG_TESTE_MONITOR | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_monitor.clas.abap` | sim |
| ZCL_AIG_TESTE_PAINEL | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_painel.clas.abap` | sim |
| ZCL_AIG_TESTE_PORTA | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_porta.clas.abap` | sim |
| ZCL_AIG_TESTE_REGRAS | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_regras.clas.abap` | sim |
| ZCL_AIG_TESTE_REGRAS_L | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_regras_l.clas.abap` | não: o repositório está à frente (os 41 testes das regras L, presa no Speed Up) |
| ZCL_AIG_TESTE_RG_API | Classe | ZAIG | S4HK914348 | `testes/zcl_aig_teste_rg_api.clas.abap` | sim |
| ZCL_AIG_UI5_INDICE | Classe | ZAIG | S4HK914348 | `central-de-agentes/zcl_aig_ui5_indice.clas.abap` | não: o repositório está à frente (os seis apps, presa no Speed Up) |
| ZCL_AIG_USR_TESTE | Classe | ZAIG | S4HK914263 | `raiox-s4/zcl_aig_usr_teste.clas.abap` | sim, gravado agora (diferente) |
| ZCL_AIG_USUARIO_TESTE | Classe | ZAIG | S4HK914263 | `central-de-agentes/zcl_aig_usuario_teste.clas.abap` | sim, gravado agora (faltava) |
| ZCL_AIG_VIRTUAL | Classe | ZAIG | S4HK914283 | `central-de-agentes/zcl_aig_virtual.clas.abap` | sim |
| ZCL_AIG_VISAO_FLP | Classe | ZAIG | S4HK914348 | `visao-geral/zcl_aig_visao_flp.clas.abap` | sim |
| ZCL_AIG_VISAO_INDICE | Classe | ZAIG | S4HK914348 | `visao-geral/zcl_aig_visao_indice.clas.abap` | sim |
| ZCL_AIG_VISAO_PUBLICAR | Classe | ZAIG | S4HK914348 | `visao-geral/zcl_aig_visao_publicar.clas.abap` | sim |
| ZCL_CLI_RG_PEDIDO_FDS | Classe | ZAIG | S4HK914348 | `regras/classes/zcl_cli_rg_pedido_fds.clas.abap` | sim |
| ZAIG_CENTRAL | Regra de acesso CDS | ZAIG | S4HK914283 | `central-de-agentes/zaig_central.dcls.asdcls` | sim |
| ZAIG_INVEST | Regra de acesso CDS | ZAIG | S4HK914348 | `investigacao/zaig_invest.dcls.asdcls` | sim |
| ZAIG_OBJETOS | Regra de acesso CDS | ZAIG | — | `objetos/zaig_objetos.dcls.asdcls` | sim |
| ZAIG_RX | Regra de acesso CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx.dcls.asdcls` | sim |
| ZAIG_VISAO | Regra de acesso CDS | ZAIG | S4HK914348 | `visao-geral/zaig_visao.dcls.asdcls` | sim |
| ZC_AIG_RX_ACHADOS | Regra de acesso CDS | ZAIG | S4HK914348 | `raiox-s4/zc_aig_rx_achados.dcls.asdcls` | sim |
| ZI_AIG_RX_ACHADOS | Regra de acesso CDS | ZAIG | S4HK914348 | `raiox-s4/zi_aig_rx_achados.dcls.asdcls` | sim |
| ZA_AIG_FECHAR_CASO | CDS | ZAIG | — | `objetos/za_aig_fechar_caso.ddls.asddls` | sim |
| ZA_AIG_SIMULAR | CDS | ZAIG | S4HK914348 | `guardrails/za_aig_simular.ddls.asddls` | sim |
| ZA_AIG_TEXTO | CDS | ZAIG | — | `objetos/za_aig_texto.ddls.asddls` | sim |
| ZA_AIG_TROCAR_IA | CDS | ZAIG | S4HK914348 | `agentes/za_aig_trocar_ia.ddls.asddls` | sim |
| ZAIG_RX_C_CASO | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_c_caso.ddls.asddls` | sim |
| ZAIG_RX_C_REGISTRO | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_c_registro.ddls.asddls` | sim |
| ZAIG_RX_C_SAUDE | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_c_saude.ddls.asddls` | sim |
| ZAIG_RX_I_ACHN | CDS | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_i_achn.ddls.asddls` | sim |
| ZAIG_RX_I_CASO | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_i_caso.ddls.asddls` | sim |
| ZAIG_RX_I_EXCV | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_i_excv.ddls.asddls` | sim |
| ZAIG_RX_I_GRAV_VH | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_i_grav_vh.ddls.asddls` | sim |
| ZAIG_RX_I_MODO_VH | CDS | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_i_modo_vh.ddls.asddls` | sim |
| ZC_AIG_AG_CAD | CDS | ZAIG | S4HK914348 | `agentes/zc_aig_ag_cad.ddls.asddls` | sim |
| ZC_AIG_AG_EXEC | CDS | ZAIG | S4HK914348 | `agentes/zc_aig_ag_exec.ddls.asddls` | sim |
| ZC_AIG_AG_FILA | CDS | ZAIG | S4HK914348 | `agentes/zc_aig_ag_fila.ddls.asddls` | sim |
| ZC_AIG_AG_PASSO | CDS | ZAIG | S4HK914348 | `agentes/zc_aig_ag_passo.ddls.asddls` | sim |
| ZC_AIG_AG_PERIODO | CDS | ZAIG | S4HK914348 | `central-de-agentes/zc_aig_ag_periodo.ddls.asddls` | sim |
| ZC_AIG_AG_RELAT | CDS | ZAIG | S4HK914348 | `agentes/zc_aig_ag_relat.ddls.asddls` | sim |
| ZC_AIG_AGENTE | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_agente.ddls.asddls` | sim |
| ZC_AIG_CHAMADA | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_chamada.ddls.asddls` | sim |
| ZC_AIG_CONFIG | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_config.ddls.asddls` | sim |
| ZC_AIG_CONFORMIDADE | CDS | ZAIG | S4HK914348 | `guardrails/zc_aig_conformidade.ddls.asddls` | sim |
| ZC_AIG_CONTROLE | CDS | ZAIG | — | `objetos/zc_aig_controle.ddls.asddls` | sim |
| ZC_AIG_FERRAM | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_ferram.ddls.asddls` | sim |
| ZC_AIG_FORA | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_fora.ddls.asddls` | sim |
| ZC_AIG_INV_EVID | CDS | ZAIG | S4HK914348 | `investigacao/zc_aig_inv_evid.ddls.asddls` | sim |
| ZC_AIG_INV_SUJ | CDS | ZAIG | S4HK914348 | `investigacao/zc_aig_inv_suj.ddls.asddls` | sim |
| ZC_AIG_INV_TRAB | CDS | ZAIG | S4HK914348 | `investigacao/zc_aig_inv_trab.ddls.asddls` | sim |
| ZC_AIG_KPI_AGENTE | CDS | ZAIG | S4HK914348 | `visao-geral/zc_aig_kpi_agente.ddls.asddls` | sim |
| ZC_AIG_KPI_DIA | CDS | ZAIG | S4HK914348 | `visao-geral/zc_aig_kpi_dia.ddls.asddls` | sim |
| ZC_AIG_KPI_SERIE | CDS | ZAIG | S4HK914348 | `visao-geral/zc_aig_kpi_serie.ddls.asddls` | sim |
| ZC_AIG_PERFIL | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_perfil.ddls.asddls` | sim |
| ZC_AIG_PERMIS | CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_permis.ddls.asddls` | sim |
| ZC_AIG_RISCO | CDS | ZAIG | — | `objetos/zc_aig_risco.ddls.asddls` | sim |
| ZC_AIG_RX_ACHADOS | CDS | ZAIG | S4HK914348 | `raiox-s4/zc_aig_rx_achados.ddls.asddls` | sim |
| ZC_AIG_RX_CFG | CDS | ZAIG | S4HK914263 | `raiox-s4/zc_aig_rx_cfg.ddls.asddls` | sim |
| ZC_AIG_RX_EXC | CDS | ZAIG | S4HK914263 | `raiox-s4/zc_aig_rx_exc.ddls.asddls` | sim |
| ZI_AIG_AG_PER_U | CDS | ZAIG | S4HK914348 | `central-de-agentes/zi_aig_ag_per_u.ddls.asddls` | sim |
| ZI_AIG_ATIVIDADE | CDS | ZAIG | S4HK914348 | `agentes/zi_aig_atividade.ddls.asddls` | sim |
| ZI_AIG_CASO | CDS | ZAIG | — | `objetos/zi_aig_caso.ddls.asddls` | sim |
| ZI_AIG_CONF_DIA | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_conf_dia.ddls.asddls` | sim |
| ZI_AIG_CONF_MAX | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_conf_max.ddls.asddls` | sim |
| ZI_AIG_CONF_MOT | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_conf_mot.ddls.asddls` | sim |
| ZI_AIG_CONF_TOP | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_conf_top.ddls.asddls` | sim |
| ZI_AIG_CONF_ULT | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_conf_ult.ddls.asddls` | sim |
| ZI_AIG_CONTROLE | CDS | ZAIG | — | `objetos/zi_aig_controle.ddls.asddls` | sim |
| ZI_AIG_CPF_VH | CDS | ZAIG | S4HK914348 | `guardrails/zi_aig_cpf_vh.ddls.asddls` | sim |
| ZI_AIG_EVID | CDS | ZAIG | — | `objetos/zi_aig_evid.ddls.asddls` | sim |
| ZI_AIG_EXCECAO | CDS | ZAIG | — | `objetos/zi_aig_excecao.ddls.asddls` | sim |
| ZI_AIG_IA_VH | CDS | ZAIG | S4HK914348 | `agentes/zi_aig_ia_vh.ddls.asddls` | sim |
| ZI_AIG_IDENTIDADE | CDS | ZAIG | — | `objetos/zi_aig_identidade.ddls.asddls` | sim |
| ZI_AIG_MODELO_VH | CDS | ZAIG | S4HK914348 | `agentes/zi_aig_modelo_vh.ddls.asddls` | sim |
| ZI_AIG_MODO_VH | CDS | ZAIG | S4HK914283 | `central-de-agentes/zi_aig_modo_vh.ddls.asddls` | sim |
| ZI_AIG_PEND | CDS | ZAIG | — | `objetos/zi_aig_pend.ddls.asddls` | sim |
| ZI_AIG_REGRA | CDS | ZAIG | — | `objetos/zi_aig_regra.ddls.asddls` | sim |
| ZI_AIG_RISCO | CDS | ZAIG | — | `objetos/zi_aig_risco.ddls.asddls` | sim |
| ZI_AIG_RX_ACHADO | CDS | ZAIG | S4HK914348 | `raiox-s4/zi_aig_rx_achado.ddls.asddls` | sim |
| ZI_AIG_RX_ACHADOS | CDS | ZAIG | S4HK914348 | `raiox-s4/zi_aig_rx_achados.ddls.asddls` | sim |
| ZI_AIG_RX_DOSSIE | CDS | ZAIG | S4HK914348 | `raiox-s4/zi_aig_rx_dossie.ddls.asddls` | sim |
| ZR_AIG_AG_CAD | CDS | ZAIG | S4HK914348 | `agentes/zr_aig_ag_cad.ddls.asddls` | sim |
| ZR_AIG_AGENTE | CDS | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_agente.ddls.asddls` | sim |
| ZR_AIG_CONFIG | CDS | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_config.ddls.asddls` | sim |
| ZR_AIG_PERFIL | CDS | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_perfil.ddls.asddls` | sim |
| ZR_AIG_PERMIS | CDS | ZAIG | S4HK914283 | `central-de-agentes/zr_aig_permis.ddls.asddls` | sim |
| ZR_AIG_RX_CFG | CDS | ZAIG | S4HK914263 | `raiox-s4/zr_aig_rx_cfg.ddls.asddls` | sim |
| ZR_AIG_RX_EXC | CDS | ZAIG | S4HK914263 | `raiox-s4/zr_aig_rx_exc.ddls.asddls` | sim |
| ZC_AIG_AGENTE | Anotação de tela CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_agente.ddlx.asddlxs` | sim |
| ZC_AIG_CONFIG | Anotação de tela CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_config.ddlx.asddlxs` | sim |
| ZC_AIG_PERFIL | Anotação de tela CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_perfil.ddlx.asddlxs` | sim |
| ZC_AIG_PERMIS | Anotação de tela CDS | ZAIG | S4HK914283 | `central-de-agentes/zc_aig_permis.ddlx.asddlxs` | sim |
| ZC_AIG_RX_ACHADOS | Anotação de tela CDS | ZAIG | S4HK914348 | `raiox-s4/zc_aig_rx_achados.ddlx.asddlxs` | sim |
| ZIF_AIG_AGENTE | Interface | ZAIG | S4HK914348 | `agentes/zif_aig_agente.intf.abap` | sim |
| ZIF_AIG_IA | Interface | ZAIG | S4HK914348 | `agentes/zif_aig_ia.intf.abap` | sim |
| ZIF_AIG_REGRA | Interface | ZAIG | S4HK914348 | `regras/zif_aig_regra.intf.abap` | sim |
| ZIF_AIG_RG_CONTEXTO | Interface | ZAIG | S4HK914348 | `regras/zif_aig_rg_contexto.intf.abap` | sim |
| ZAIG_AG_ATACANTE | Programa | ZAIG | S4HK914348 | `agentes/zaig_ag_atacante.prog.abap` | sim |
| ZAIG_AG_CONTA | Programa | ZAIG | S4HK914348 | `agentes/zaig_ag_conta.prog.abap` | sim |
| ZAIG_AG_MOTOR | Programa | ZAIG | S4HK914348 | `agentes/zaig_ag_motor.prog.abap` | sim |
| ZAIG_CENTRAL_RONDA | Programa | ZAIG | S4HK914283 | `central-de-agentes/zaig_central_ronda.prog.abap` | sim |
| ZAIG_INV_ANOMALIA | Programa | ZAIG | S4HK914348 | `investigacao/zaig_inv_anomalia.prog.abap` | sim |
| ZAIG_KPI_AGREGAR | Programa | ZAIG | S4HK914348 | `visao-geral/zaig_kpi_agregar.prog.abap` | sim |
| ZAIG_LICENCA_JOB | Programa | ZAIG | S4HK914348 | `raiox-s4/zaig_licenca_job.prog.abap` | sim |
| ZAIG_LIMPEZA | Programa | ZAIG | S4HK914348 | `objetos/zaig_limpeza.prog.abap` | sim |
| ZAIG_MON_AQUECER | Programa | ZAIG | S4HK914348 | `monitor/zaig_mon_aquecer.prog.abap` | sim |
| ZAIG_RX_COLETA | Programa | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_coleta.prog.abap` | sim |
| ZAIG_RX_MOTOR | Programa | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_motor.prog.abap` | sim |
| ZAIG_RX_TESTE | Programa | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_teste.prog.abap` | sim |
| ZUI_AIG_CENTRAL | Definição de serviço | ZAIG | S4HK914283 | `central-de-agentes/zui_aig_central.srvd.srvdsrv` | sim |
| ZUI_AIG_INVEST | Definição de serviço | ZAIG | S4HK914348 | `investigacao/zui_aig_invest.srvd.srvdsrv` | sim |
| ZUI_AIG_MONITOR | Definição de serviço | ZAIG | S4HK914348 | `raiox-s4/zui_aig_monitor.srvd.srvdsrv` | sim |
| ZUI_AIG_OBJETOS | Definição de serviço | ZAIG | — | `objetos/zui_aig_objetos.srvd.srvdsrv` | sim |
| ZUI_AIG_VISAO | Definição de serviço | ZAIG | S4HK914348 | `visao-geral/zui_aig_visao.srvd.srvdsrv` | sim |
| ZAIG_AG_CAD | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_cad.tabl.asddls` | sim |
| ZAIG_AG_CHAVE | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_chave.tabl.asddls` | sim |
| ZAIG_AG_EXEC | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_exec.tabl.asddls` | sim |
| ZAIG_AG_FILA | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_fila.tabl.asddls` | sim |
| ZAIG_AG_PASSO | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_passo.tabl.asddls` | sim |
| ZAIG_AG_RELAT | Tabela | ZAIG | S4HK914348 | `agentes/zaig_ag_relat.tabl.asddls` | sim |
| ZAIG_AGENTE | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_agente.tabl.asddls` | sim |
| ZAIG_AGENTE_D | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_agente_d.tabl.asddls` | sim |
| ZAIG_CASO | Tabela | ZAIG | S4HK914348 | `objetos/zaig_caso.tabl.asddls` | sim |
| ZAIG_CASO_ACH | Tabela | ZAIG | S4HK914348 | `objetos/zaig_caso_ach.tabl.asddls` | sim |
| ZAIG_CAT_CACHE | Tabela | ZAIG | S4HK914348 | `categorias/zaig_cat_cache.tabl.asddls` | sim |
| ZAIG_CAT_CRIT | Tabela | ZAIG | S4HK914348 | `categorias/zaig_cat_crit.tabl.asddls` | sim |
| ZAIG_CAT_EXC | Tabela | ZAIG | S4HK914348 | `categorias/zaig_cat_exc.tabl.asddls` | sim |
| ZAIG_CATEG | Tabela | ZAIG | S4HK914348 | `categorias/zaig_categ.tabl.asddls` | sim |
| ZAIG_CH_ACHADO | Tabela | ZAIG | S4HK914348 | `objetos/zaig_ch_achado.tabl.asddls` | sim |
| ZAIG_CH_FATO | Tabela | ZAIG | S4HK914348 | `objetos/zaig_ch_fato.tabl.asddls` | sim |
| ZAIG_CHAMADA | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_chamada.tabl.asddls` | sim |
| ZAIG_CONFIG | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_config.tabl.asddls` | sim |
| ZAIG_CONFIG_D | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_config_d.tabl.asddls` | sim |
| ZAIG_CONTROLE | Tabela | ZAIG | S4HK914348 | `objetos/zaig_controle.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_CTRL_NORMA | Tabela | ZAIG | S4HK914348 | `objetos/zaig_ctrl_norma.tabl.asddls` | sim |
| ZAIG_CTRL_REGRA | Tabela | ZAIG | S4HK914348 | `objetos/zaig_ctrl_regra.tabl.asddls` | sim |
| ZAIG_EVID | Tabela | ZAIG | S4HK914348 | `objetos/zaig_evid.tabl.asddls` | sim |
| ZAIG_FERRAM | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_ferram.tabl.asddls` | sim |
| ZAIG_FORA | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_fora.tabl.asddls` | sim |
| ZAIG_FUNCAO | Tabela | ZAIG | S4HK914348 | `categorias/zaig_funcao.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_INV_EVID | Tabela | ZAIG | S4HK914348 | `investigacao/zaig_inv_evid.tabl.asddls` | sim |
| ZAIG_INV_TRAB | Tabela | ZAIG | S4HK914348 | `investigacao/zaig_inv_trab.tabl.asddls` | sim |
| ZAIG_KPI_DIA | Tabela | ZAIG | S4HK914348 | `visao-geral/zaig_kpi_dia.tabl.asddls` | sim |
| ZAIG_LICENCA | Tabela | ZAIG | S4HK914348 | `raiox-s4/zaig_licenca.tabl.asddls` | sim |
| ZAIG_MODELO_RG | Tabela | ZAIG | S4HK914348 | `regras/zaig_modelo_rg.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_MON_ATIV | Tabela | ZAIG | S4HK914348 | `monitor/zaig_mon_ativ.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_PEND | Tabela | ZAIG | S4HK914348 | `objetos/zaig_pend.tabl.asddls` | sim |
| ZAIG_PERF_FUN | Tabela | ZAIG | S4HK914348 | `categorias/zaig_perf_fun.tabl.asddls` | sim |
| ZAIG_PERFIL | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_perfil.tabl.asddls` | sim |
| ZAIG_PERFIL_D | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_perfil_d.tabl.asddls` | sim |
| ZAIG_PERMIS | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_permis.tabl.asddls` | sim |
| ZAIG_PERMIS_D | Tabela | ZAIG | S4HK914283 | `central-de-agentes/zaig_permis_d.tabl.asddls` | sim |
| ZAIG_REGRA | Tabela | ZAIG | S4HK914348 | `regras/zaig_regra.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_BLOQ | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_bloq.tabl.asddls` | sim, gravado agora (faltava) |
| ZAIG_RG_DEPARA | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_depara.tabl.asddls` | sim |
| ZAIG_RG_EMP | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_emp.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_EST | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_est.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_EXC | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_exc.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_LOG | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_log.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_MODELO | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_modelo.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_NBLOQ | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_nbloq.tabl.asddls` | sim, gravado agora (faltava) |
| ZAIG_RG_PAR | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_par.tabl.asddls` | sim (só espaço de alinhamento) |
| ZAIG_RG_RISCO | Tabela | ZAIG | S4HK914348 | `regras/zaig_rg_risco.tabl.asddls` | sim |
| ZAIG_RISCO_CTRL | Tabela | ZAIG | S4HK914348 | `objetos/zaig_risco_ctrl.tabl.asddls` | sim |
| ZAIG_RISCOS | Tabela | ZAIG | S4HK914348 | `objetos/zaig_riscos.tabl.asddls` | sim |
| ZAIG_RX_ACESSO | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_acesso.tabl.asddls` | sim |
| ZAIG_RX_ACHADO | Tabela | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_achado.tabl.asddls` | sim |
| ZAIG_RX_AVISO | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_aviso.tabl.asddls` | sim |
| ZAIG_RX_CFG | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_cfg.tabl.asddls` | sim |
| ZAIG_RX_CFG_D | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_cfg_d.tabl.asddls` | sim |
| ZAIG_RX_EXC | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_exc.tabl.asddls` | sim |
| ZAIG_RX_EXC_D | Tabela | ZAIG | S4HK914263 | `raiox-s4/zaig_rx_exc_d.tabl.asddls` | sim |
| ZAIG_RX_PERFIL | Tabela | ZAIG | S4HK914348 | `raiox-s4/zaig_rx_perfil.tabl.asddls` | sim |

## O pacote ZRIEVO_RAIOX: o primeiro Raio-X, a migrar para ZAIG

| Objeto | Tipo | Pacote | Ordem | No repositório | Igual ao SAP |
|---|---|---|---|---|---|
| ZCL_RIEVO_RAIOX | Classe | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zcl_rievo_raiox.clas.abap` | sim, gravado agora (diferente) |
| ZCL_RIEVO_RAIOX_COLETA | Classe | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zcl_rievo_raiox_coleta.clas.abap` | sim |
| ZCL_RIEVO_RAIOX_HANA | Classe | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zcl_rievo_raiox_hana.clas.abap` | sim |
| ZCL_RIEVO_RAIOX_LICENCA | Classe | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zcl_rievo_raiox_licenca.clas.abap` | sim |
| ZCL_RIEVO_RAIOX_QUERY | Classe | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zcl_rievo_raiox_query.clas.abap` | sim |
| ZC_RIEVO_RAIOX_ACHADOS | Regra de acesso CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zc_rievo_raiox_achados.dcls.asdcls` | sim |
| ZI_RIEVO_RAIOX_ACHADOS | Regra de acesso CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zi_rievo_raiox_achados.dcls.asdcls` | sim |
| ZC_RIEVO_RAIOX_ACHADOS | CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zc_rievo_raiox_achados.ddls.asddls` | sim |
| ZI_RIEVO_RAIOX_ACHADOS | CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zi_rievo_raiox_achados.ddls.asddls` | sim |
| ZI_RIEVO_RAIOX_DOSSIE | CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zi_rievo_raiox_dossie.ddls.asddls` | sim |
| ZC_RIEVO_RAIOX_ACHADOS | Anotação de tela CDS | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zc_rievo_raiox_achados.ddlx.asddlxs` | sim |
| ZRIEVO_RAIOX | Programa | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_raiox.prog.abap` | sim |
| ZRIEVO_RAIOX_COLETA | Programa | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_raiox_coleta.prog.abap` | sim |
| ZRIEVO_RAIOX_LICENCA | Programa | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_raiox_licenca.prog.abap` | sim |
| ZRIEVO_RAIOX_TESTE | Programa | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_raiox_teste.prog.abap` | sim |
| ZUI_RIEVO_RAIOX_ANALISE | Definição de serviço | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zui_rievo_raiox_analise.srvd.srvdsrv` | sim |
| ZRIEVO_ACHADO | Tabela | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_achado.tabl.asddls` | sim (só espaço de alinhamento) |
| ZRIEVO_LICENCA | Tabela | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_licenca.tabl.asddls` | sim |
| ZRIEVO_PERFIL | Tabela | ZRIEVO_RAIOX | S4HK914263 | `raiox-s4/zrievo_perfil.tabl.asddls` | sim (só espaço de alinhamento) |

## Os apps (BSP do repositório UI5)

| App | Pacote | No repositório | Igual ao SAP | Como se recria |
|---|---|---|---|---|
| ZAIG_CENTRAL | ZAIG | `central-de-agentes/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZAIG_GUARDRAILS | ZAIG | `guardrails/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZAIG_INVEST | ZAIG | `investigacao/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZAIG_MONITOR | ZAIG | `monitor/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZAIG_REGRAS | ZAIG | `regras/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZAIG_VISAO | ZAIG | `visao-geral/app/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |
| ZRIEVO_RAIOXA | ZRIEVO_RAIOX | `raiox-s4/app-analise/webapp` | sim (o plano de deploy dá 0 mudanças) | `node app/preload.js` e o deploy pelo Speed Up (`sap.ui5.app.deploy`), como no README do app |

## Os objetos sem fonte em texto

Estes objetos não têm um fonte para guardar. A configuração deles está descrita abaixo, com a classe ou o passo que os recria noutro SAP.

### As publicações OData V4 (service binding) (5)

`ZUI_AIG_CENTRAL_O4` (ZAIG), `ZUI_AIG_INVEST_O4` (ZAIG), `ZUI_AIG_MONITOR_O4` (ZAIG), `ZUI_AIG_VISAO_O4` (ZAIG), `ZUI_RIEVO_RAIOX_ANALISE_O4` (ZRIEVO_RAIOX)

Uma por serviço (`ZUI_AIG_*_O4`, OData V4, sobre a definição de serviço do mesmo nome sem `_O4`). Recria: criar o binding OData V4 - UI no ADT e publicar pelas classes `ZCL_AIG_PUBLICAR`, `ZCL_AIG_VISAO_PUBLICAR`, `ZCL_AIG_INV_PUBLICAR`, `ZCL_AIG_MON_PUBLICAR`, `ZCL_AIG_RG_PUBLICAR` e `ZCL_AIG_OBJ_PUBLICAR` (o grupo no backend e no Gateway, sem as telas V4_ADMIN).

### Os grupos de serviço OData V4 (Gateway) (6)

`ZUI_AIG_CENTRAL_O4` (ZAIG), `ZUI_AIG_INVEST_O4` (ZAIG), `ZUI_AIG_MONITOR_O4` (ZAIG), `ZUI_AIG_OBJETOS_O4` (ZAIG), `ZUI_AIG_VISAO_O4` (ZAIG), `ZUI_RIEVO_RAIOX_ANALISE_O4` (ZRIEVO_RAIOX)

Criados pelas mesmas classes `*_PUBLICAR`, no system alias LOCAL.

### Os valores de autorização (SU22) dos serviços (5)

`29A0B66508B5BBFE744EC015554D5DHT` (ZAIG), `348427789F4DA7DC1B079538888DD8HT` (ZAIG), `45AB567EC00DA703EF0F74891E6852HT` (ZAIG), `77035977D39D565DE9B82BCF0C6FDBHT` (ZAIG), `9CAC9CECBCCBA2998B21CB4D3A9FB0HT` (ZAIG)

Gerados pelo SAP ao publicar cada binding. Nada a recriar à mão.

### As pastas MIME dos apps (6)

`0201022D00011FD1B99DCAD08E11C000` (ZAIG), `0201022D00011FD1BA895445A1D00000` (ZAIG), `0201022D00011FD1BA956094790BC000` (ZAIG), `0201022D00011FD1BA9571C16B9F8000` (ZAIG), `0201022D00011FD1BA960AD375C0E000` (ZAIG), `0201022D00011FD1BA9D654AA166C000` (ZAIG)

Geradas pelo deploy de cada BSP. Nada a recriar à mão.

### Os objetos de estrutura das CDS (69)

`ZAIG_RX_C_CASO` (ZAIG), `ZAIG_RX_C_REGISTRO` (ZAIG), `ZAIG_RX_C_SAUDE` (ZAIG), `ZAIG_RX_I_ACHN` (ZAIG), `ZAIG_RX_I_CASO` (ZAIG), `ZAIG_RX_I_EXCV` (ZAIG), `ZAIG_RX_I_GRAV_VH` (ZAIG), `ZAIG_RX_I_MODO_VH` (ZAIG), `ZA_AIG_FECHAR_CASO` (ZAIG), `ZA_AIG_SIMULAR` (ZAIG), `ZA_AIG_TEXTO` (ZAIG), `ZA_AIG_TROCAR_IA` (ZAIG), `ZC_AIG_AGENTE` (ZAIG), `ZC_AIG_AG_CAD` (ZAIG), `ZC_AIG_AG_EXEC` (ZAIG), `ZC_AIG_AG_FILA` (ZAIG), `ZC_AIG_AG_PASSO` (ZAIG), `ZC_AIG_AG_PERIODO` (ZAIG), `ZC_AIG_AG_RELAT` (ZAIG), `ZC_AIG_CHAMADA` (ZAIG), `ZC_AIG_CONFIG` (ZAIG), `ZC_AIG_CONFORMIDADE` (ZAIG), `ZC_AIG_CONTROLE` (ZAIG), `ZC_AIG_FERRAM` (ZAIG), `ZC_AIG_FORA` (ZAIG), `ZC_AIG_INV_EVID` (ZAIG), `ZC_AIG_INV_SUJ` (ZAIG), `ZC_AIG_INV_TRAB` (ZAIG), `ZC_AIG_KPI_AGENTE` (ZAIG), `ZC_AIG_KPI_DIA` (ZAIG), `ZC_AIG_KPI_SERIE` (ZAIG), `ZC_AIG_PERFIL` (ZAIG), `ZC_AIG_PERMIS` (ZAIG), `ZC_AIG_RISCO` (ZAIG), `ZC_AIG_RX_ACHADOS` (ZAIG), `ZC_AIG_RX_CFG` (ZAIG), `ZC_AIG_RX_EXC` (ZAIG), `ZI_AIG_AG_PER_U` (ZAIG), `ZI_AIG_ATIVIDADE` (ZAIG), `ZI_AIG_CASO` (ZAIG), `ZI_AIG_CONF_DIA` (ZAIG), `ZI_AIG_CONF_MAX` (ZAIG), `ZI_AIG_CONF_MOT` (ZAIG), `ZI_AIG_CONF_TOP` (ZAIG), `ZI_AIG_CONF_ULT` (ZAIG), `ZI_AIG_CONTROLE` (ZAIG), `ZI_AIG_CPF_VH` (ZAIG), `ZI_AIG_EVID` (ZAIG), `ZI_AIG_EXCECAO` (ZAIG), `ZI_AIG_IA_VH` (ZAIG), `ZI_AIG_IDENTIDADE` (ZAIG), `ZI_AIG_MODELO_VH` (ZAIG), `ZI_AIG_MODO_VH` (ZAIG), `ZI_AIG_PEND` (ZAIG), `ZI_AIG_REGRA` (ZAIG), `ZI_AIG_RISCO` (ZAIG), `ZI_AIG_RX_ACHADO` (ZAIG), `ZI_AIG_RX_ACHADOS` (ZAIG), `ZI_AIG_RX_DOSSIE` (ZAIG), `ZR_AIG_AGENTE` (ZAIG), `ZR_AIG_AG_CAD` (ZAIG), `ZR_AIG_CONFIG` (ZAIG), `ZR_AIG_PERFIL` (ZAIG), `ZR_AIG_PERMIS` (ZAIG), `ZR_AIG_RX_CFG` (ZAIG), `ZR_AIG_RX_EXC` (ZAIG), `ZC_RIEVO_RAIOX_ACHADOS` (ZRIEVO_RAIOX), `ZI_RIEVO_RAIOX_ACHADOS` (ZRIEVO_RAIOX), `ZI_RIEVO_RAIOX_DOSSIE` (ZRIEVO_RAIOX)

Gerados pelo SAP ao ativar cada CDS (DDLS) acima.

### Os serviços ICF (20)

`GUARDRAILS 049R6E55X77H8TNTOO4NJ20W0` (ZAIG), `INVESTIGACAO 049R6E55X77H8TNTOO4NJ20W0` (ZAIG), `MCP 049R6E55X77H8TNTOO4NJ20W0` (ZAIG), `MONITOR 049R6E55X77H8TNTOO4NJ20W0` (ZAIG), `REGRAS 049R6E55X77H8TNTOO4NJ20W0` (ZAIG), `ZAIG EEPI2GLFNOLHN7IW9R54I61RZ` (ZAIG), `ZAIG_CENTRAL 4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_CENTRAL 907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZAIG_GUARDRAILS4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_GUARDRAILS907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZAIG_INVEST 4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_INVEST 907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZAIG_MONITOR 4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_MONITOR 907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZAIG_REGRAS 4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_REGRAS 907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZAIG_VISAO 4SYHDG1LJB52DAKB11MPN5S07` (ZAIG), `ZAIG_VISAO 907RM5PM0WS1BRG2HAYGJYC1N` (ZAIG), `ZRIEVO_RAIOXA 4SYHDG1LJB52DAKB11MPN5S07` (ZRIEVO_RAIOX), `ZRIEVO_RAIOXA 907RM5PM0WS1BRG2HAYGJYC1N` (ZRIEVO_RAIOX)

Os nós `/sap/bc/ui5_ui5/sap/zaig_*` nascem com o deploy de cada BSP. Os nós `/sap/bc/zaig/` (`mcp`, `guardrails`, `investigacao`, `monitor` e `regras`) apontam para os handlers `ZCL_AIG_MCP_HTTP`, `ZCL_AIG_GR_HTTP`, `ZCL_AIG_INV_HTTP`, `ZCL_AIG_MON_HTTP` e `ZCL_AIG_RG_HTTP`, e são criados pelas classes de instalação de cada pasta (`ZCL_AIG_INSTALAR`, `ZCL_AIG_GR_INSTALAR`, `ZCL_AIG_INV_INSTALAR`, `ZCL_AIG_MON_INSTALAR` e `ZCL_AIG_RG_INSTALAR`).

### Os pacotes (2)

`ZAIG` (ZAIG), `ZRIEVO_RAIOX` (ZRIEVO_RAIOX)

`ZAIG`: transportável (camada ZS4H). `ZRIEVO_RAIOX`: o primeiro Raio-X, que migra para ZAIG ("RIEVO nunca em nome").

### O launchpad, os papéis e os jobs (configuração, não objeto de repositório)

- **O catálogo e a página:** `ZAIG_GOVERNANCA`, com os tiles de cada app. A página/espaço `ZAIG_GOVERNANCA` é recriada por `ZCL_AIG_FLP_CATALOGO`, `ZCL_AIG_FLP_AREA`, `ZCL_AIG_FLP_PAGINA`, `ZCL_AIG_FLP_QUATRO`, `ZCL_AIG_FLP_TITULOS`, `ZCL_AIG_FLP_IAS` e os `*_FLP` de cada app, pela API `PAGE_BUILDER_CUST`.
- **O papel:** `ZAIG_GOVERNANCA` (só menu: o espaço e o catálogo). É criado pela `PRGN_RFC_CREATE_ACTIVITY_GROUP`, recebe o menu pela `PRGN_SAVE_ROLE_MENU` e é atribuído pela `BAPI_USER_ACTGROUPS_ASSIGN`: `ZCL_AIG_PAPEL_GOVERNANCA` e `ZCL_AIG_PAPEL_MENU`. O papel `ZAIG_MCP_CONSULTA` é o do usuário técnico da IA de teste.
- **Os jobs:** `ZAIG_LIMPEZA` (a retenção, padrão de 365 dias, na `ZAIG_CONFIG`), `ZAIG_RX_COLETA` (o Raio-X, de hora em hora), `ZAIG_LICENCA_JOB`, `ZAIG_KPI_AGREGAR`, `ZAIG_MON_AQUECER`, `ZAIG_INV_ANOMALIA` e `ZAIG_AG_ATACANTE` (o robô de madrugada, modo NOITE). Cada programa está na tabela de programas acima; o agendamento é feito pela classe de instalação de cada pasta ou na SM36.
- **Os dados de configuração:** em `tecnico/dados/`, em JSON, uma pasta por assunto: as regras e o estado, as categorias e as funções, os perfis e os acessos, os agentes, o Raio-X, a configuração e os controles e riscos. Ficam fora: os dados de chamada e de log, a chave da IA (`ZAIG_AG_CHAVE`) e a licença (`ZAIG_LICENCA`).


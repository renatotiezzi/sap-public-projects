# Central de Agentes: o fonte

Entregável: A004

O desenho, a prova e o que falta estão em [docs/CENTRAL_DE_AGENTES.md](../../docs/CENTRAL_DE_AGENTES.md). Esta pasta guarda o fonte do que roda no S/4 de teste (pacote `ZAIG`; ordens `S4HK914283` e `S4HK914348`).

## O que tem aqui

| Parte | Arquivos | O que faz |
|---|---|---|
| A porta MCP | `zcl_aig_mcp_http`, `zcl_aig_porta` (e os testes), `zcl_aig_ferramentas`, `zcl_aig_bloqueio` | O servidor MCP dentro do SAP: reconhece o agente pelo usuário, confere a política e grava cada chamada em `ZAIG_CHAMADA` |
| O cadastro | `zaig_agente*`, `zr_/zc_aig_agente*`, `zbp_aig_agente`, `zcl_aig_virtual` | O agente de fora (draft RAP) e os campos calculados da ficha: o endereço, o arquivo MCP, a política em frases e os atalhos |
| As políticas | `zaig_perfil*`, `zaig_permis*`, `zr_/zc_aig_perfil*`, `zc_aig_permis*`, `zaig_config*` | As regras que a porta aplica (o app é o Guardrails MCP, em `tecnico/guardrails`) |
| O que a porta registra | `zaig_chamada`, `zaig_fora`, `zc_aig_chamada`, `zc_aig_fora` | As chamadas, permitidas e barradas, e as entradas por fora da porta |
| A conformidade da ficha | `zi_aig_ag_per_u`, `zc_aig_ag_periodo` | Cada agente nos últimos 7 e 30 dias |
| O serviço | `zui_aig_central.srvd`, `zaig_central.dcls` | O `ZUI_AIG_CENTRAL` (OData V4), que serve a Central, e o acesso (S_ADMI_FCD AUDD) |
| O app | `app/webapp`, `app/preload.js` | A Central 3.0 em UI5: os cartões, a ficha 360 (`view/Main.view.xml`) e o assistente (`view/NovoAgente.fragment.xml`) |
| O launchpad | `zcl_aig_flp_catalogo`, `zcl_aig_flp_area`, `zcl_aig_flp_pagina`, `zcl_aig_flp_instalar` | O catálogo, o espaço e a página "Governança de IA" |
| Os caches | `zcl_aig_apps_indice`, `zcl_aig_cache_servicos` | O índice UI5 dos apps da área e o cache do ICM, depois de cada deploy |

Os agentes do produto (o motor e o objeto RAP com "Trocar a IA" e "Testar conexão") estão em `tecnico/agentes`.

## Como publicar o app

1. `node app/preload.js` gera o `app/webapp/Component-preload.js` a partir da fonte. O preload nunca é editado à mão.
2. O deploy do `app/webapp` no BSP `ZAIG_CENTRAL` é feito pelo Speed Up (`sap.ui5.app.plan` e `sap.ui5.app.deploy`).
3. Rode a `ZCL_AIG_APPS_INDICE` (o índice UI5) e a `ZCL_AIG_CACHE_SERVICOS` (o cache do ICM). Sem as duas, o navegador abre o app com o manifest ou o `$metadata` antigos.

# Os oito objetos (A025)

O código da [EF dos oito objetos](../../funcional/EF_OS_OITO_OBJETOS.md): Identidade, Regra, Controle, Risco, Caso, Pendência, Exceção e Evidência, com uma tabela por conceito, o fato de cada chamada sem titular, a retenção pelo job e o alerta de quem mexe no registro por fora. Tudo no pacote `ZAIG` do S/4 de teste, nas ordens `S4HK914348` (e `S4HK914283` para as tabelas que já estavam nela).

## As peças

| Peça | O que é |
|---|---|
| `zaig_*.tabl.asddls` | As 11 tabelas novas (`ZAIG_CONTROLE`, `ZAIG_CTRL_REGRA`, `ZAIG_CTRL_NORMA`, `ZAIG_RISCOS`, `ZAIG_RISCO_CTRL`, `ZAIG_CASO`, `ZAIG_CASO_ACH`, `ZAIG_PEND`, `ZAIG_EVID`, `ZAIG_CH_FATO`, `ZAIG_CH_ACHADO`). Os campos novos da `ZAIG_AGENTE`, da `ZAIG_CHAMADA`, da `ZAIG_RG_EXC` e da `ZAIG_CONFIG` ficam nas pastas delas |
| `zcl_aig_objetos` | O dono dos objetos: o fato e o achado de cada chamada, o caso por soma de pontos em 24 horas, a pendência, a evidência só inclusão, a saúde do controle, o residual do risco, os estados calculados e a retenção. O núcleo puro está nos métodos `CALC_*` |
| `zcl_aig_objetos_teste` | A ABAP Unit por objeto (13 testes) |
| `zaig_limpeza` e `zcl_aig_obj_job` | O job da retenção e o agendamento (todo dia às 02:00) |
| `zcl_aig_obj_log` | Liga o log de tabela (DD09L) nas quatro tabelas do registro e lê o `rec/client` |
| `zcl_aig_obj_vigia` | A L19 do Raio-X: o registro mexido por fora, a gravação desligada, o log limpo e o RSTBPDEL, pelo log de tabela do SAP. A coleta do Raio-X (`ZCL_AIG_RX_COLETA`) a chama a cada hora |
| `zi_aig_*`, `zc_aig_controle`, `zc_aig_risco` | Um CDS de interface por objeto; o controle e o risco com a saúde e o residual calculados (`zcl_aig_obj_calc`) |
| `zi_aig_caso`, `zi_aig_pend`, `zi_aig_evid` (`.bdef`) e `zbp_aig_*` | Os BOs RAP com as mudanças de estado como actions, e a validação dentro |
| `zaig_objetos.dcls` | Ver pede S_ADMI_FCD AUDD; mudar (as actions) pede AUDA |
| `zui_aig_objetos.srvd` e `zcl_aig_obj_publicar` | O OData V4 `ZUI_AIG_OBJETOS_O4`, publicado por ABAP |
| `zcl_aig_obj_prova`, `zcl_aig_obj_prova2`, `zcl_aig_obj_prova3` | As provas no S/4 (F9): o ciclo com chamadas reais pela porta (CA02, CA03, CA04, CA08), o dicionário, o job, a saúde, a evidência e o log de tabela (CA05, CA06, CA07, CA09, CA12) e as actions RAP por EML |

## Como o fato chega aqui

A porta grava a `ZAIG_CHAMADA` e chama o motor (`ZCL_AIG_REGRAS=>REGISTRAR`); no fim dele, um gancho dinâmico chama `ZCL_AIG_OBJETOS=>REGISTRAR_CHAMADA`. Enquanto a porta está presa na reserva do Speed Up, o mesmo gancho grava o humano (o dono da IA) logo depois da inclusão. Quando a porta soltar, o dono entra no INSERT dela, e o gancho deixa de alterar a chamada.

## Rodar de novo

As três provas rodam de novo sem efeito colateral fora dos dados de prova (a IA PROVA-OBJETOS, os controles CPROVA01 a 03, o risco RPROVA01). O job da prova é o `ZAIG_LIMPEZA_PROVA`; o de verdade é o `ZAIG_LIMPEZA`.

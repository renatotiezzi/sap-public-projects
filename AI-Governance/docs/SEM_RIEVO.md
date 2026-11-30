# Sem RIEVO nos nomes do produto

Entregável: A013

Versão 1.0 · 25/11/2026

RIEVO é só o ambiente de teste (o S/4 de treinamento) e não pode estar em nome nenhum do produto. O que levava RIEVO veio do primeiro Raio-X, de 16/11. Este é o inventário: o objeto antigo, o novo nome ZAIG e o estado. Tudo o que é novo está no pacote `ZAIG`, na ordem `S4HK914348`. Os objetos antigos **ficam no sistema até o OK do Renato** (apagar objeto pede a aprovação dele no Speed Up).

## O que o usuário vê (feito e conferido na tela em 25/11)

| Antigo | Novo | Tipo | Estado |
|---|---|---|---|
| Papel `ZRIEVO_RAIOX_FLP` | `ZAIG_GOVERNANCA` ("Governança de IA") | Papel (PFCG) | **Feito.** Só menu: o espaço e o catálogo `ZAIG_GOVERNANCA`. Atribuído ao RXTIEZZI, e o antigo saiu dele (`ZCL_AIG_PAPEL_GOVERNANCA`). O antigo fica a apagar, depois do OK. |
| Catálogo `X-SAP-UI2-CATALOGPAGE:ZRIEVO_RAIOX` | `X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA` | Catálogo do launchpad | **Feito** (`ZCL_AIG_FLP_CATALOGO`). O antigo fica a apagar, depois do OK. |
| App `ZRIEVO_RAIOXA` (id `rievo.raiox.analise`) | `ZAIG_MONITOR` (id `aig.monitor`, versão 3.0.0) | App UI5 (BSP) | **Feito.** Fonte em `tecnico/monitor/app`. O antigo fica a apagar, depois do OK. |
| Serviço `ZUI_RIEVO_RAIOX_ANALISE` e o binding `ZUI_RIEVO_RAIOX_ANALISE_O4` | `ZUI_AIG_MONITOR` e `ZUI_AIG_MONITOR_O4` | SRVD e SRVB (OData V4), publicado pela `ZCL_AIG_MON_PUBLICAR` | **Feito.** O antigo fica a apagar, depois do OK. |
| Intent `RievoRaioX-analyze` | `AigMonitor-analyze` | Atalho | **Feito.** O antigo segue no catálogo novo, abrindo o app novo, só para os links salvos. |
| Link da Visão geral para o Monitor | `#AigMonitor-analyze` | App `ZAIG_VISAO` 1.0.1 | **Feito.** O Guardrails e as Investigações não tinham link. |
| Rótulos "RIEVO Raio-X" e "Achados do Raio-X" | "Monitor MCP" e "Achados" | Textos das CDS | **Feito.** |

## O que roda por trás (feito)

| Antigo | Novo | Tipo | Estado |
|---|---|---|---|
| `ZRIEVO_ACHADO` | `ZAIG_RX_ACHADO` | Tabela | Feito; os dados copiados (4.490 linhas). |
| `ZRIEVO_PERFIL` | `ZAIG_RX_PERFIL` | Tabela | Feito; os dados copiados (41.742 linhas). |
| `ZRIEVO_LICENCA` | `ZAIG_LICENCA` | Tabela | Feito; a licença instalada copiada. |
| `ZCL_RIEVO_RAIOX` | `ZCL_AIG_RX_REGRAS` | Classe (o motor das regras) | Feito. O nome `ZCL_AIG_RX_MOTOR` ficou preso no Speed Up (escrita sem reconciliação) e é uma casca vazia, a apagar. |
| `ZCL_RIEVO_RAIOX_COLETA` | `ZCL_AIG_RX_COLETA` | Classe | Feito. |
| `ZCL_RIEVO_RAIOX_QUERY` | `ZCL_AIG_RX_QUERY` | Classe | Feito. |
| `ZCL_RIEVO_RAIOX_HANA` | `ZCL_AIG_RX_HANA` | Classe | Feito. |
| `ZCL_RIEVO_RAIOX_LICENCA` | `ZCL_AIG_LICENCA` | Classe | Feito. Aceita as chaves `AIG-GOV\|v1` e as já emitidas, no formato antigo `RIEVO-RAIOX\|v1`. |
| `ZRIEVO_RAIOX` | `ZAIG_RX_MOTOR` | Programa | Feito. |
| `ZRIEVO_RAIOX_COLETA` | `ZAIG_RX_COLETA` | Programa | Feito. |
| `ZRIEVO_RAIOX_LICENCA` | `ZAIG_LICENCA_JOB` | Programa | Feito. |
| `ZRIEVO_RAIOX_TESTE` | `ZAIG_RX_TESTE` | Programa (testes) | Feito; chama o serviço V4 novo. |
| `ZI_RIEVO_RAIOX_ACHADOS`, `ZC_RIEVO_RAIOX_ACHADOS` | `ZI_AIG_RX_ACHADOS`, `ZC_AIG_RX_ACHADOS` | CDS, DCL e DDLX | Feito. |
| `ZI_RIEVO_RAIOX_DOSSIE`, `ZI_RIEVO_RAIOX_ACHADO` | `ZI_AIG_RX_DOSSIE`, `ZI_AIG_RX_ACHADO` | CDS (custom entity) | Feito. |
| Job `ZRIEVO_RAIOX_COLETA` (de hora em hora) | `ZAIG_RX_COLETA` | Job | Feito: o antigo foi desagendado e o novo agendado, junto com a carga `ZAIG_RX_PERFIL_INI`. |
| Alvos `ZRIEVO_*` no perfil INVESTIGADOR da porta | `ZAIG_RX_*` | Dados da `ZAIG_PERMIS` | Feito (`ZCL_AIG_SEM_RIEVO`). |
| As classes ZAIG que liam os nomes antigos | O nome novo | Fonte | Feito: `ZCL_AIG_RX_VIGIA` (com os testes), `ZCL_AIG_PORTA`, `ZCL_AIG_BLOQUEIO`, `ZCL_AIG_MON_ATIVIDADE`, `ZCL_AIG_INV_TEMA`, `ZCL_AIG_INV_ANOMALIA`, `ZCL_AIG_KPI_AGREGAR`, `ZCL_AIG_AG_INVESTIGADOR`, `ZCL_AIG_AG_INSTALAR`, `ZCL_AIG_AG_PROVA`, `ZCL_AIG_PROVA_V2`, `ZCL_AIG_RX_PROVA`, `ZCL_AIG_RX_PROVA_APP`, `ZCL_AIG_RX_PROVA_VIGIA`, e as CDS `ZAIG_RX_I_CASO`, `ZAIG_RX_C_CASO`, `ZAIG_RX_C_SAUDE` e `ZAIG_RX_C_REGISTRO`. |

## O que fica com RIEVO, e por quê

- **A licença do S/4 de teste:**
  - a marca `RIEVO-LAB-0001` é a identidade da licença deste ambiente, que é dado e não nome do produto;
  - o certificado que assina as chaves tem `O=RIEVO`. Trocar o certificado depende de definir **a empresa dona do produto**, que é decisão do Renato e segue pendente. Quando ela existir, emite-se a chave nova `AIG-GOV|v1` com o certificado novo.
- **As classes que instalaram o launchpad** (`ZCL_AIG_FLP_INSTALAR`, `ZCL_AIG_FLP_AREA`, `ZCL_AIG_FLP_PAGINA`, `ZCL_AIG_FLP_CATALOGO`, `ZCL_AIG_VISAO_FLP` e `ZCL_AIG_INV_FLP`) citam o catálogo e o papel antigos de onde migraram. São história: não rodar de novo depois que o antigo for apagado.
- **Os objetos `ZPI_VRIEVO_*`** (IDoc e tabelas no `$TMP`) não são do produto. São de outra pessoa no ambiente de teste e ficam fora deste inventário.

## A apagar, depois do OK do Renato (na ordem)

1. O app `ZRIEVO_RAIOXA` e o `ZRIEVO_RAIOX` ($TMP), com os nós SICF deles.
2. Os bindings `ZUI_RIEVO_RAIOX_ANALISE_O4`, `ZUI_RIEVO_RAIOX_O4` e `ZUI_RIEVO_RAIOX_O2` (com o serviço V2 registrado: IWSV, IWSG, IWOM, IWMO, OA2S) e as SRVD `ZUI_RIEVO_RAIOX_ANALISE` e `ZUI_RIEVO_RAIOX`.
3. As CDS `ZC_RIEVO_RAIOX_ACHADOS` (com o DCL e o DDLX), `ZI_RIEVO_RAIOX_ACHADOS` (com o DCL), `ZI_RIEVO_RAIOX_DOSSIE` e `ZI_RIEVO_RAIOX_ACHADO`.
4. As classes `ZCL_RIEVO_RAIOX_QUERY`, `ZCL_RIEVO_RAIOX_COLETA`, `ZCL_RIEVO_RAIOX`, `ZCL_RIEVO_RAIOX_HANA`, `ZCL_RIEVO_RAIOX_LICENCA` e as do `$TMP`: `ZCL_RIEVO_RAIOX_GERAR_CDS`, `ZCL_RIEVO_RAIOX_ATAQUE`, `ZCL_RIEVO_RAIOX_ATQ_SPRAY`, `ZCL_RIEVO_LIMPA_SPOOL`, `ZCL_RIEVO_EMPACOTAR` e `ZCL_RIEVO_LICENCA_SONDA`. Mais a casca `ZCL_AIG_RX_MOTOR`.
5. Os programas `ZRIEVO_RAIOX`, `ZRIEVO_RAIOX_COLETA`, `ZRIEVO_RAIOX_LICENCA`, `ZRIEVO_RAIOX_TESTE` e `ZRIEVO_RAIOX_SONDA` ($TMP).
6. As tabelas `ZRIEVO_ACHADO`, `ZRIEVO_PERFIL` e `ZRIEVO_LICENCA`, depois de conferir que nada mais lê delas.
7. O catálogo `ZRIEVO_RAIOX`, o papel `ZRIEVO_RAIOX_FLP` e o pacote `ZRIEVO_RAIOX`.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | O inventário, a migração do que o usuário vê e do que roda por trás, o que fica e por quê, e a ordem para apagar |

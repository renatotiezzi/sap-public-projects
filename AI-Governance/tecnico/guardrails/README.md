# Guardrails MCP: as políticas e a conformidade

Entregável: A013 (a F2 do [plano da nota 9](../../docs/PLANO_NOTA_9.md))

O app `ZAIG_GUARDRAILS` (`#AigGuardrails-manage`) responde a duas perguntas: o que cada IA pode fazer no SAP, e quem ficou fora disso. A **política é o perfil da porta** (`ZAIG_PERFIL` + `ZAIG_PERMIS`). Não existe outra tabela de política: o lugar é um só, e a porta lê dali.

## A versão 3.0 (25/11/2026)

Na 3.0, o app virou UI5 freestyle com cartões, no padrão da Visão geral:
- a política aparece em blocos, com o porquê;
- a nova política se cria pelo assistente de 8 passos;
- quem está fora aparece em cartões;
- o simulador mostra a resposta grande e colorida;
- o bloqueio se escolhe em cartões.

O desenho das telas, o porquê de cada regra e o passo a passo para configurar estão em [docs/IAS_E_AGENTES.md](../../docs/IAS_E_AGENTES.md). Desde a 5.0 (25/11/2026), o app é "IAs e agentes": as IAs conectadas e os agentes do produto em duas abas; as regras de governança saíram para o app Regras, e a política virou o acesso de cada IA.

- **Backend:** `ZCL_AIG_GR_PORQUE` (os textos), `ZCL_AIG_GR_API` (o JSON), `ZCL_AIG_GR_HTTP` (o SICF `/sap/bc/zaig/guardrails`) e `ZCL_AIG_GR_INSTALAR`.
- **App:** `app/webapp`, com o `Component-preload.js` gerado por `node app/preload.js`.
- **Deploy:** `sap.ui5.app.plan` e `sap.ui5.app.deploy` da pasta `app/webapp`, depois a `ZCL_AIG_GR_INSTALAR`.

**Prova na tela (25/11, Chrome do Alienware):**
- o início com os 6 cartões;
- a política Consulta aberta, com os blocos e o porquê;
- a política `COPILOT-DE-VENDAS-CA` criada do zero pelo assistente, no modelo Consulta, com a VBAK incluída e o horário comercial; antes de salvar, o teste barrou a USR02;
- o simulador barrando a USR02 para o `CLAUDE-CODE-TESTE`, com o aviso de tabela sensível;
- os agentes fora em cartões;
- o bloqueio em cartões.

O que segue abaixo é a 2.0 (as tabelas e as regras da porta valem igual).

## As abas (2.0)

| Aba | O que mostra | De onde vem |
|---|---|---|
| Políticas | Cada política em frases ("Ler tabela: T001; até 100 linhas…", "Só nos sistemas DEV,QAS", "CPF e CNPJ: escondidos"). A política aberta mostra as regras gerais, o que ela libera ferramenta por ferramenta e os agentes com ela. Cria e edita pela tela (rascunho). | `ZC_AIG_PERFIL` (elemento virtual `Regras`), `ZC_AIG_PERMIS` (`Frase`), `ZCL_AIG_POL_VE`, `ZCL_AIG_POLITICA` |
| Fora da política | Só os agentes com violação, por dia | `ZC_AIG_CONFORMIDADE`, variante `Fora` |
| Conformidade | Cada agente em cada dia: dentro ou fora, as violações, a regra mais quebrada, a última violação; ao abrir, cada chamada barrada | `ZC_AIG_CONFORMIDADE` e `ZI_AIG_CONF_*` sobre `ZAIG_CHAMADA` |
| Simulador | Escolhe o agente, informa a ferramenta, a tabela e os campos, e a porta responde se a chamada passaria e qual regra barraria, sem rodar nada e sem registrar | a ação `simular` do agente (`ZA_AIG_SIMULAR`), `ZCL_AIG_PORTA=>simular` |
| Ferramentas, Configuração | O catálogo e o bloqueio de quem entra por fora | como antes |

## As regras gerais da política (25/11/2026)

Campos novos em `ZAIG_PERFIL`, e a porta (`ZCL_AIG_PORTA`, método `regras`) confere cada um:

| Regra | Campo | O código da recusa em `ZAIG_CHAMADA` |
|---|---|---|
| Chamadas por dia, somando as ferramentas | `LIMITE_DIA` | `LIMITE_DIA_ESTOURADO` |
| Sistemas permitidos (DEV, QAS, PRD; vazio = todos). O papel do sistema vem da variável `ZAIG_SISTEMA` da STVARV ou da categoria do mandante na T000 | `SISTEMAS` | `SISTEMA_NAO_PERMITIDO` |
| Horário da política inteira | `HORA_DE`, `HORA_ATE` | `FORA_DO_HORARIO` |
| CPF e CNPJ válidos em qualquer campo da resposta: `M` esconde (a chamada passa, o registro diz `CPF_CNPJ_MASCARADO`), `B` barra | `CPF_CNPJ` | `CPF_CNPJ_NA_RESPOSTA` |

Os 4 perfis do produto ganharam as regras pela `ZCL_AIG_POL_INSTALAR` (roda de novo sem estragar).

## A prova (25/11/2026)

- [x] ABAP Unit da porta: 17 de 17 (os 11 de antes e os 6 novos: sistema, limite por dia, CPF escondido, CNPJ barrado, horário da política, simulador).
- [x] Uma política criada pela tela: `SO-DEV` ("Só no DEV, com CPF barrado"), com a linha de `sap_ler_tabela` em T001.
- [x] Tráfego real pelo MCP com o agente `CLAUDE-CODE-TESTE`: T001, KNA1 e LFA1 passaram; USR02 e BSEG foram barradas. Na aba "Fora da política", o agente aparece em 25/11 com 2 violações, e a regra é "Pediu tabela ou objeto fora da lista".
- [x] O simulador, com `CLAUDE-CODE-TESTE`, `sap_ler_tabela` e `USR02`, responde "Seria barrada. Regra: Pediu uma tabela ou objeto fora da lista da política…".

## Os objetos

`ZCL_AIG_POLITICA`, `ZCL_AIG_POL_VE`, `ZCL_AIG_POL_INSTALAR`, `ZI_AIG_CPF_VH`, `ZA_AIG_SIMULAR`, `ZI_AIG_CONF_DIA`, `ZI_AIG_CONF_MOT`, `ZI_AIG_CONF_MAX`, `ZI_AIG_CONF_TOP`, `ZI_AIG_CONF_ULT`, `ZC_AIG_CONFORMIDADE` (ordem S4HK914348). As mudanças da porta, do perfil e do agente estão em `../central-de-agentes/` (ordem S4HK914283).

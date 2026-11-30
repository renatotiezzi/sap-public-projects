# Painel: está tudo bem? (antiga Visão geral)

Entregável: A013

O primeiro dos [três apps](../../docs/TRES_APPS.md) da área "Governança de IA". Ele responde à pergunta do gerente de TI: **está tudo bem?** Desde 25/11/2026 junta a Visão geral e o essencial do Monitor MCP (o Monitor sai do launchpad, mas o serviço dele continua por trás).

**No launchpad:** `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigVisao-display`.

## O que tem

- **No topo:**
  - o período: Hoje, 7 dias, 30 dias ou um dia escolhido;
  - a frase do estado, gerada dos dados. Exemplo de 25/11: "4 IAs passaram da regra hoje; a mais grave, IA curiosa, pediu salário de funcionário (tabela PA0008)". A mais grave é a IA cujo pedido barrado toca a tabela mais sensível (senha, salário, pagamento, conta bancária). Sem nada fora da regra, a frase fica verde: "Tudo em ordem hoje".
- **Quatro cartões**, cada um com a diferença para o período anterior de mesmo tamanho. Clicar abre a lista que explica o número, com a conta escrita:
  - **IAs fora da regra** (de quantas ativas): abre as IAs em cartões, com o motivo principal;
  - **Ações fora da regra (%)**: abre as barradas e as entradas por fora, e diz quantas barradas por falta de licença ficaram de fora;
  - **Chamadas**: abre as chamadas pela porta;
  - **Casos graves** (de quantos casos do Raio-X): abre os casos graves, cada um com o relato.
- **Um gráfico:** por hora quando o período é um dia, por dia nos outros. Mostra permitidas, barradas e casos. Clicar num ponto abre a lista.
- **As IAs no período:** cada IA ativa com o selo "Dentro da regra" ou "Passou da regra N×" e o motivo principal.
- **"O que aconteceu":**
  - a linha do tempo do Monitor: as barradas, as entradas por fora e os achados graves;
  - os casos em cartões, dos mais graves para os menos, com o que a pessoa ou a IA fez e o porquê;
  - cada caso abre **o relato do dia**: as atividades, os achados com o porquê e o que olhar, as chamadas, o parecer do Investigador e o dossiê cru só no botão do fim.
- **As saídas:** o nome de uma IA abre três opções: a ficha em Regras e agentes (`#AigGuardrails-manage?agente=<id>`), a Investigação (`#AigInvestigacao-display?sujeito=<id>`) e as ações dela no período. O caso também tem "Investigar".

## As contas

Seguem o dicionário único de [TRES_APPS.md](../../docs/TRES_APPS.md):

- **Chamadas** = `tools/call` mais o aperto de mão que a porta barrou (permitidas, barradas e com erro), com as sem agente.
- **Ações fora da regra (%)** = (barradas + entradas por fora − barradas por falta de licença) ÷ (chamadas + entradas por fora − barradas por falta de licença).
- **IAs fora da regra:** IAs cadastradas com pelo menos uma barrada ou entrada por fora no período.
- **Casos graves:** casos do Raio-X (um usuário num dia) com gravidade alta ou crítica.
- **Chamada sem agente** (barrada antes de identificar o agente): conta para a IA cadastrada com aquele usuário SAP quando ela é a única dele; se não, fica com o usuário. A barrada por falta de licença fica no grupo "(sem licença)".

**De onde vêm os números.** Os cartões e o gráfico vêm da `ZAIG_KPI_DIA`, que o job `ZAIG_KPI_HORA` recalcula de hora em hora. A linha do tempo e os casos vêm do Monitor, lidos na hora. Quando o Raio-X achou caso depois da última atualização, a seção "O que aconteceu" avisa a diferença ("Lidos agora: 39 casos. Os números de cima contam 36…") em vez de mostrar dois números sem explicar.

**A conferência de 25/11/2026** (com a [`ZCL_AIG_AUDITORIA`](../auditoria/zcl_aig_auditoria.clas.abap) e o log bruto, ver [AUDITORIA_DOS_NUMEROS.md](../../docs/AUDITORIA_DOS_NUMEROS.md)), na tela, no Chrome:

| Período | Na tela | Esperado |
|---|---|---|
| Hoje | 22 permitidas, 18 barradas (40 chamadas), 36 casos, 16 graves, 4 IAs fora | 22, 18, 36, 16 |
| 7 dias | 116 chamadas, 73 barradas, 5 de 7 IAs fora, 54,7% (52 de 95 ações), 130 graves de 308 casos | 116, 73, 5 de 7, 54,7%, 130 de 308 |

As capturas estão em [`docs/evidencias/2026-11-25-tres-apps/painel-*.png`](../../docs/evidencias/2026-11-25-tres-apps/).

## Os objetos (pacote ZAIG, ordem S4HK914348)

| Objeto | O que é |
|---|---|
| `ZAIG_KPI_DIA` | Os números por dia × hora × tipo × agente × motivo |
| `ZCL_AIG_KPI_AGREGAR` | O recálculo a partir de `ZAIG_CHAMADA`, `ZAIG_FORA` e `ZAIG_RX_I_CASO` |
| `ZAIG_KPI_AGREGAR` | O programa dos jobs. `ZAIG_KPI_HORA` roda de hora em hora com 2 dias; `ZAIG_KPI_DIA` roda às 00:30 com 35 dias |
| `ZCL_AIG_KPI_INSTALAR` | Recalcula 35 dias e agenda os jobs que faltam |
| `ZC_AIG_KPI_DIA`, `ZC_AIG_KPI_AGENTE`, `ZC_AIG_KPI_SERIE` | As CDS (os números, os agentes ativos e a série por dia) |
| `ZAIG_VISAO` (DCLS) | Mostra os dados só a quem tem S_ADMI_FCD AUDD, a mesma regra do Monitor e da Central |
| `ZUI_AIG_VISAO`, `ZUI_AIG_VISAO_O4` | O serviço OData V4 (`/sap/opu/odata4/sap/zui_aig_visao_o4/srvd/sap/zui_aig_visao/0001/`) |
| `ZCL_AIG_VISAO_PUBLICAR` | Publica o serviço no Gateway |
| `ZAIG_VISAO` (app UI5) | O app Painel (`aig.visao`), em UI5 freestyle com sap.viz. Lê também o serviço SICF do Monitor, `/sap/bc/zaig/monitor` (`resumo`, `chamadas`, `caso`, `frase`, `dossie`), da pasta [`../monitor`](../monitor/README.md) |
| `ZCL_AIG_VISAO_FLP` | Cria o atalho `AigVisao-display` e o tile no catálogo do produto |
| `ZCL_AIG_VISAO_INDICE` | Recalcula o índice UI5 depois do deploy |

**O deploy do app:** rode `node app/preload.js`, que gera o `Component-preload.js` a partir da fonte. Depois faça o `sap.ui5.app.plan` e o `sap.ui5.app.deploy` da pasta `app/webapp` e rode a `ZCL_AIG_VISAO_INDICE`.

**Por que UI5 freestyle, e não Fiori elements:** a página analítica do Fiori elements V4 pede uma CDS analítica para cada gráfico e não tem o filtro "um dia, 7, 30 ou intervalo" com a comparação ao período anterior. O volume (dia × hora × agente × motivo) é pequeno o bastante para somar no navegador.

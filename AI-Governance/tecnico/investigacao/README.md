# Investigações: o que cada IA e cada pessoa está construindo

Entregável: A013 (a F3 e a F4 do [plano da nota 9](../../docs/PLANO_NOTA_9.md))

Mostra, para cada agente de IA da Central e para cada usuário SAP, **o que ele está construindo**, com as evidências que o próprio SAP já registrou. Também diz quando o uso passou do normal.

## Como funciona

| Camada | O que faz | Onde |
|---|---|---|
| A regra fixa (sem IA) | Junta 7 dias de rastro e grava um tema por linha, cada um com as evidências e a origem: as ordens de transporte (o texto da ordem é o tema; os objetos, os pacotes e o chamado citado no texto são as evidências); os objetos abertos pelo Eclipse fora das ordens, agrupados por pacote; as transações do SAP GUI; as tabelas lidas (log de auditoria e porta MCP); as chamadas pela porta MCP; os casos do Raio-X | `ZCL_AIG_INV_TEMA` → `ZAIG_INV_TRAB` e `ZAIG_INV_EVID` |
| O Investigador (IA) | Recebe esses temas no pedido, dá nome de negócio ao trabalho (o projeto, a funcionalidade, o chamado), diz a confiança e o risco de cada tema e cita as evidências. O motor grava esses temas com a origem `IA` e o parecer em `ZAIG_AG_RELAT` | `ZCL_AIG_AG_INVESTIGADOR`, `ZCL_AIG_AG_MOTOR` |
| O gatilho de uso anormal | De hora em hora, compara as chamadas MCP de cada agente e os achados do Raio-X de cada usuário nas últimas 24 horas com a média dos 14 dias anteriores. Dispara quando o volume passa de 3 vezes a média e do mínimo (30 chamadas ou 20 achados), ou quando a porta barrou o agente em tabela sensível 2 vezes ou mais em 24 horas (a lista do Guardrails, `ZCL_AIG_GR_PORQUE=>sensivel`; F6, 25/11). As chamadas contam pela regra única: `tools/call`, e o aperto de mão do MCP só quando barrado. Põe o sujeito na fila do Investigador (uma vez por dia) e roda a regra fixa na hora, com o alerta (origem `ALERTA`) | `ZCL_AIG_INV_ANOMALIA`, programa e job `ZAIG_INV_ANOMALIA` |
| O app | "O que essa IA está fazendo?": quem investigar, a frase do topo, a foto com o botão de atualizar, o que pede atenção, os dias e os temas como cartões (abaixo) | app `ZAIG_INVEST`, serviço `ZUI_AIG_INVEST` e `/sap/bc/zaig/investigacao` |

O ITSM entra depois, pelo campo `ticket` do `ZAIG_INV_TRAB`, que fica vazio por enquanto. Hoje o chamado só aparece quando o texto da ordem o cita, e esse valor vai para `ticket_achado`.

## O app refeito: "O que essa IA está fazendo?" (25/11/2026)

### Por que o app antigo era ruim

Conferido no Chrome em 25/11, antes de refazer ([a tela antiga](../../docs/evidencias/2026-11-25-tres-apps/investigacao-0-antes.png)):

1. **Não dizia o que a IA está fazendo.** Faltava a frase de negócio: o topo trazia sete números e um quadro vazio do parecer da IA, que ainda não existe.
2. **Os números não seguiam o dicionário.** Mostrava 91 chamadas para RXTIEZZI, porque contava `initialize` e `tools/list`; o certo é 80. Também somava as tabelas tema por tema.
3. **A evidência era uma tabela crua**, com colunas técnicas ("E071 S4HK914348", "Vezes") e 140 linhas abertas no meio da tela.
4. **A lista não ajudava a escolher.** Todos apareciam como "Risco Alto", com os números cortados e sem dizer quem é a IA nem o dono.
5. **Não havia "o que pede atenção" com o porquê**, nem a data da foto. O botão de recarregar só relia a mesma foto, e as IAs sem investigação não apareciam.

### O que a tela mostra agora

| Parte | O que mostra | De onde vem |
|---|---|---|
| **Quem investigar** | As IAs e as pessoas com atividade nos últimos 7 dias, do mais arriscado para o menos: o risco, quem é, o dono, chamadas, barradas, objetos, tabelas sensíveis e o uso acima do normal. A IA que tem chamadas mas ainda não tem foto entra com "ainda sem investigação" | `GET /sap/bc/zaig/investigacao/quem` |
| **A frase do topo** | O que parece estar construindo, por regra fixa. A ordem com mais objetos vira "Está montando “texto da ordem”: N objetos na ordem X"; sem ordem, entra o pacote do projeto; sem os dois, "Está consultando dados do SAP pela porta MCP". Depois vêm as áreas das tabelas sensíveis (usuários e acessos, clientes e fornecedores, lançamentos contábeis, RH, segurança) e as barradas | os temas da foto e `GET /dias` |
| **A foto** | "Foto de 25/11/2026 às 14:20 · cobre de 19/11 a 25/11" e o botão **Atualizar a investigação** (para quem ainda não tem foto, **Investigar agora**). O botão roda a `ZCL_AIG_INV_TEMA=>investigar` e leva cerca de 1 minuto para uma pessoa movimentada | `POST /atualizar` |
| **Os números** | Chamadas, Barradas, Tabelas lidas (com as sensíveis) e Objetos tocados (com as ordens e os pacotes). Usam o dicionário de [TRES_APPS.md](../../docs/TRES_APPS.md) | os temas e `GET /dias` |
| **O que pede atenção** | Cada cartão traz o porquê em uma frase: o uso acima do normal, as barradas por motivo, as tabelas sensíveis (com o nome da tabela e o motivo do Guardrails), as chamadas fora do horário (antes das 7h, depois das 20h ou no fim de semana), os objetos locais sem ordem, a transação sensível, as ordens sem chamado e os dias que o Raio-X marcou | os temas, `GET /dias`, `ZCL_AIG_GR_PORQUE=>sensivel` |
| **Os dias** | O gráfico das chamadas por dia (permitidas e barradas) e a linha do tempo, do dia mais recente para o mais antigo. Cada dia diz o que leu (com o nome da tabela em português), em que ordens criou ou mudou objetos, o horário em que trabalhou no SAP, o que foi barrado (por motivo) e o caso do Raio-X | `GET /dias` |
| **No que trabalhou** | Os temas como cartões: o título de negócio, uma linha de resumo (por exemplo, "145 objetos criados ou mudados: 52 classes, 22 views CDS…"), os selos (as tabelas sensíveis em vermelho) e "De onde veio". O botão "Ver as evidências" abre a lista agrupada, cada item com a origem | OData `Trabalhos` e `Evidencias` |

Não há coluna de tabela nem texto técnico solto: o código do motivo vira frase ("tabela fora da lista da regra") e a origem vira "a ordem de transporte no SAP", "o log de auditoria do SAP" ou "o registro da porta MCP".

### Abrir direto num sujeito (o formato para o Painel e o "Regras e agentes")

| Para abrir | Hash do launchpad |
|---|---|
| Uma IA da Central | `#AigInvestigacao-display?agente=PROVA-CURIOSA` |
| Uma pessoa (usuário SAP) | `#AigInvestigacao-display?usuario=RXTIEZZI` |

- O valor é o ID da IA (`ZAIG_AGENTE-AGENTE_ID`) ou o usuário SAP, em qualquer caixa.
- O `?sujeito=X` antigo continua valendo e procura nos dois tipos.
- Uma IA sem atividade na semana abre assim mesmo, com o botão "Investigar agora".

### O serviço `/sap/bc/zaig/investigacao` (`ZCL_AIG_INV_HTTP`)

- **`GET quem`:** quem teve atividade em 7 dias, já ordenado pelo risco.
- **`GET dias?tipo=AGENTE|USUARIO&sujeito=X`:** os dias da foto, com as chamadas pela regra única, as ordens pela data da E070, os casos do Raio-X e a frase do dia que o Monitor já calculou (`ZAIG_MON_ATIV`, sem recalcular o dossiê). Também traz as tabelas da foto, com o nome em português (DD02T) e o porquê de serem sensíveis.
- **`POST atualizar?tipo=&sujeito=`:** tira a foto de novo. Só aceita o pedido com o cabeçalho `X-Requested-With`, que o app manda.
- **A autorização:** as três rotas pedem `S_ADMI_FCD = AUDD`, a mesma regra das views.
- **A instalação:** o nó SICF é criado pela `ZCL_AIG_INV_INSTALAR`, que também recalcula o índice UI5. Pode rodar de novo.

### A prova (25/11/2026)

- [x] Os números conferidos contra o log bruto (`ZAIG_CHAMADA`, `E070`, `E071`), um a um:

  | Sujeito | Chamadas | Tabelas | Na tela |
  |---|---|---|---|
  | PROVA-CURIOSA | 18 (9 barradas) | 8 (6 sensíveis) | 18, 9, 8 |
  | CLAUDE-CODE-TESTE | 8 | 5 | 8 |
  | AGENTE-TESTE | 41 | 6 | 41 |
  | RXTIEZZI | 80 (41 barradas) | 94 na foto nova (eram 86 na de 09:57) | 80, 41, 94 |

- [x] As ordens de RXTIEZZI: S4HK914263 com 60 objetos e S4HK914283 com 62.
  - A S4HK914348 tem 145 na foto das 14:20, e a E071 da ordem com as tarefas dá os mesmos 145.
  - Eram 140 na foto da manhã e 141 depois da auditoria. Entraram depois a `ZCL_AIG_INV_HTTP`, a `ZCL_AIG_INV_INSTALAR`, o nó SICF e um objeto de outra frente.
- [x] O botão "Atualizar a investigação" regerou RXTIEZZI pela tela em cerca de 1 minuto.
- [x] A tela conferida no Chrome:
  - [PROVA-CURIOSA aberta por `?agente=`](../../docs/evidencias/2026-11-25-tres-apps/investigacao-1-prova-curiosa-topo.png);
  - [as evidências de um tema](../../docs/evidencias/2026-11-25-tres-apps/investigacao-2-evidencias.png);
  - [RXTIEZZI: o topo](../../docs/evidencias/2026-11-25-tres-apps/investigacao-3-rxtiezzi-topo.png), [os dias](../../docs/evidencias/2026-11-25-tres-apps/investigacao-4-rxtiezzi-dias.png) e [os temas](../../docs/evidencias/2026-11-25-tres-apps/investigacao-5-rxtiezzi-temas.png).
- [ ] O que fica de fora:
  - A IA sem foto aparece na lista, mas a investigação dela só existe depois do clique em "Investigar agora".
  - A pessoa só aparece quando já foi investigada: a lista não procura sozinha usuários novos no log de auditoria.

## Os objetos (pacote ZAIG, ordem S4HK914348)

| Objeto | O que é |
|---|---|
| `zaig_inv_trab.tabl.asddls`, `zaig_inv_evid.tabl.asddls` | Os temas e as evidências |
| `zcl_aig_inv_tema.clas.abap` | A regra fixa. Rodá-la pelo Eclipse investiga de novo todos os sujeitos |
| `zcl_aig_inv_anomalia.clas.abap`, `zaig_inv_anomalia.prog.abap` | O gatilho de uso anormal e o programa do job. Rodar a classe agenda o job |
| `zc_aig_inv_trab`, `zc_aig_inv_evid`, `zc_aig_inv_suj` (`.ddls.asddls`), `zaig_invest.dcls.asdcls` | As views. Só quem tem `S_ADMI_FCD = AUDD` as vê, igual ao dossiê |
| `zui_aig_invest.srvd.srvdsrv` e o binding `ZUI_AIG_INVEST_O4` | O serviço OData V4. Também expõe as chamadas, os pareceres e as atividades do dia |
| `zcl_aig_inv_publicar.clas.abap` | Publica o serviço V4 pelo ABAP, como faz a `ZCL_AIG_PUBLICAR` |
| `zcl_aig_inv_http.clas.abap`, `zcl_aig_inv_instalar.clas.abap` | O serviço `/sap/bc/zaig/investigacao` (quem, os dias e o botão de atualizar) e o instalador do nó SICF |
| `zcl_aig_inv_flp.clas.abap` | O atalho e o tile "Investigações" no catálogo, e o índice UI5 |
| `zcl_aig_inv_prova.clas.abap` | A prova sem IA: o chamado no texto, o sujeito de um pedido e a gravação dos trabalhos da IA |
| `app/webapp`, `app/preload.js` | O app UI5 (`aig.investigacao`, `#AigInvestigacao-display`). O `Component-preload.js` sai do `node app/preload.js`, nunca é editado à mão |

## Os endereços (S/4 de teste)

| O quê | Endereço |
|---|---|
| O app no launchpad | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigInvestigacao-display |
| Abrir direto numa IA | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigInvestigacao-display?agente=PROVA-CURIOSA |
| Abrir direto numa pessoa | https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigInvestigacao-display?usuario=RXTIEZZI |
| O serviço | https://ndc-s4hana.opus-idc.com.br:8100/sap/opu/odata4/sap/zui_aig_invest_o4/srvd/sap/zui_aig_invest/0001/Sujeitos?sap-client=250 |

## A prova (25/11/2026)

- [x] A regra fixa rodou para MVFLEMOS, RXTIEZZI, CLAUDE-CODE-TESTE e AGENTE-TESTE.
  - MVFLEMOS: 8 temas, entre eles a ordem "STR - ABAP MCP SERVER", os pacotes SAFPAPI e $ZFLAVIO (Moovi), a leitura de TADIR e FPLAYOUTT e a SE38.
  - RXTIEZZI: 14 temas, entre eles as ordens "AI Governance: o motor dos agentes (A013)" e "Central de Agentes", a SU01 (transação sensível) e a leitura da USR02.
- [x] `ZCL_AIG_INV_PROVA`: 3 de 3. `ZCL_AIG_AG_PROVA` (o motor) segue 7 de 7 depois da mudança no Investigador e no motor.
- [x] O job `ZAIG_INV_ANOMALIA` está agendado de hora em hora. Na primeira rodada achou CLAUDE-CODE-TESTE (110 chamadas em 24 horas, contra uma média de 0) e RXTIEZZI (38 achados, contra uma média de 8,5), e pôs os dois na fila do Investigador.
- [x] O app abre pelo launchpad. Foi refeito no mesmo dia: veja "O app refeito" acima.
- [ ] O parecer e os temas da IA: esperam a conta de IA, que o cliente cadastra no programa `ZAIG_AG_CONTA`.

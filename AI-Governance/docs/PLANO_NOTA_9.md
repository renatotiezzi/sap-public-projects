# Plano macro: da nota 3 à nota 9

Entregável: A013

Versão 1.2 · 25/11/2026

A avaliação do Renato em 25/11 foi **nota 3**. Este é o plano para chegar pelo menos a 9, com tudo dentro do SAP e junto numa área do launchpad ([a decisão](decisoes/2026-11-25-tudo-dentro-do-sap-numa-area-de-governanca-de-ia-no-flp.md)).

## Por que é 3

| # | O problema | Onde aparece |
|---|---|---|
| 1 | Não há visão para o gerente ou o coordenador de TI: nenhum gráfico, nenhum número agregado, nenhuma tendência de 7 ou 30 dias | os três apps são listas |
| 2 | A política não se vê: o Guardrails mostra as tabelas cruas (perfil e permissão), e ninguém responde "este agente está dentro ou fora da política?" | Guardrails MCP |
| 3 | O Investigador não entrega nada que se veja: o parecer é um texto em JSON, sem tela, e ainda não rodou | ZAIG_AG_RELAT |
| 4 | Está tudo solto: três tiles avulsos, objetos em três ordens de transporte, nomes ZRIEVO no meio, nenhuma área de Governança no launchpad | FLP, SE09 |
| 5 | Mostra o técnico (a chamada, a linha do log), não o trabalho: em que solução a pessoa ou a IA está mexendo | Monitor MCP |

## Como fica (o desenho alvo)

Um **espaço "Governança de IA"** no launchpad, com um papel (`ZAIG_BR_GOVERNANCA`) e cinco seções, cada uma com uma pergunta:

| Seção | A pergunta | O que tem |
|---|---|---|
| **Visão geral** | Como está a IA no meu SAP? | Os números de cima (agentes ativos, chamadas, % fora da política, barradas, entradas por fora da porta, casos graves abertos) e os gráficos: a tendência por dia, o uso por agente, as barradas por motivo e o mapa de hora × dia. O filtro de período: um dia, 7 dias, 30 dias ou um intervalo. Clicar num número abre a lista por trás dele. |
| **Políticas** | O que cada IA pode fazer, e quem está fora? | A política escrita em frases ("lê vendas e estoque; nunca CPF; até 500 linhas; só DEV e QAS; das 8h às 20h"), os agentes ligados a cada política, a conformidade de cada agente (dentro ou fora, e qual regra quebrou) e o simulador "esta chamada passaria?" |
| **Agentes** | Quem são as IAs, e como se ligam? | O cadastro com o botão de criar, e a ficha 360 de cada agente: a política, o uso, a conformidade, a conexão (a porta e a IA) e a investigação |
| **Investigações** | O que este agente está fazendo de verdade? | O dossiê visual do agente, ligado às chamadas MCP dele: a linha do tempo, os objetos e tabelas tocados, e **a solução que ele parece estar construindo** (o tema, os pacotes, as ordens de transporte, as evidências). É a base do cruzamento com o ITSM e com as pastas de projeto. |
| **Operação** | O detalhe técnico | O Monitor MCP de hoje, com o drill-down até o log |

## As fases

| Fase | O que entrega | Por quê | Horas |
|---|---|---|---|
| **F0 Consolidar** | Um pacote `ZAIG` com subpacotes; os nomes ZRIEVO viram ZAIG; o espaço "Governança de IA", a página, o catálogo e o papel no FLP; uma ordem por fase | Hoje parece solto porque está solto. Sem isso, cada fase nova espalha mais | 8 |
| **F1 Visão geral com gráficos** | O job diário que agrega as chamadas, as barradas, os acessos por fora e os casos numa tabela por dia × agente × motivo; a CDS analítica; o app com os cartões e os gráficos (Fiori elements V4 de página analítica e de visão geral; se o release não tiver, UI5 com VizFrame, sempre dentro do SAP) | É o que o gerente pediu primeiro: entrar e ver o quadro em 10 segundos | 16 |
| **F2 Política legível e conformidade** | A política como objeto (nome, frases, regras), ligada ao agente; as regras que faltam na porta (CPF e CNPJ em qualquer campo, limite por dia, só DEV/QAS, horário); a conformidade por agente com a regra quebrada; o simulador | Responde "o agente está dentro da política que definimos? onde a definimos?" | 16 |
| **F3 O Investigador visual** | A saída estruturada em tabelas (o trabalho identificado: o tema, os objetos, os pacotes, as ordens, os tickets achados no texto das ordens, as evidências, o risco); o dossiê visual do agente (a linha do tempo, os gráficos, "o que está construindo"), ligado às chamadas MCP dele | É o valor que um job não entrega: entender a intenção, não só o fato | 20 |
| **F4 O gatilho de uso anormal** | O job que compara o uso de cada agente com o normal dele e põe o agente na fila do Investigador quando passa do normal | "Se um atacante está usando muito o MCP, quero entender o que ele fez" passa a acontecer sozinho | 6 |
| **F5 A ficha 360 e a Central** | Criar o agente pela tela; a conexão com a IA (Anthropic ou Generative AI Hub), o modelo e a conta, tudo na ficha | Fecha o buraco da conexão sem tela | 8 |
| **F6 A prova com ataque** | O Atacante de prova gera tráfego dentro e fora da política; os números, os gráficos, a conformidade e o dossiê mostram tudo de ponta a ponta; o roteiro de demonstração para o gerente | Nota 9 é ver funcionando com dado real, não a tela vazia | 8 |

Total: **82 horas**. A F0 vem primeiro. A F1 e a F2 andam juntas. A F3 precisa da chave da Anthropic.

## A régua do 9

A prova de cada item é o ensaio da F6, com o ataque de 25/11/2026: o [roteiro do gerente](ROTEIRO_DEMO.md) e as telas em [evidencias/2026-11-25-f6-prova-com-ataque](evidencias/2026-11-25-f6-prova-com-ataque/).

- [x] O gerente abre o launchpad, entra em "Governança de IA" e, sem ajuda, diz quantos agentes estão fora da política hoje, nos últimos 7 e nos últimos 30 dias.
  - 25/11/2026, IA: a Visão geral, com os botões Um dia, 7 dias e 30 dias, mostra 5 agentes fora de 7 ativos em 7 dias; o Guardrails mostra 4 fora hoje. Os números batem com a Central (5) depois da regra única de chamada ([01-visao-geral.jpg](evidencias/2026-11-25-f6-prova-com-ataque/01-visao-geral.jpg)).
- [x] Clica num agente fora da política e vê qual regra ele quebrou, quando e com que dado.
  - 25/11/2026, IA: o cartão da IA curiosa em "Fora da política": a última às 09:10, o limite por dia na MARA, as regras quebradas com a contagem e o porquê ([03-politicas-fora-da-politica.jpg](evidencias/2026-11-25-f6-prova-com-ataque/03-politicas-fora-da-politica.jpg)); a ficha na Central ([05-central-ficha.jpg](evidencias/2026-11-25-f6-prova-com-ataque/05-central-ficha.jpg)).
- [x] Abre a investigação do agente e entende, sem ler log, o que ele estava construindo.
  - 25/11/2026, IA: o job de hora em hora pôs a IA curiosa na fila pelo gatilho novo (tentou USR02, BSEG, ACDOCA e PA0008). A investigação diz "Não construiu nada no período" e mostra a tentativa de tabela sensível com o porquê, as leituras e cada chamada ([07-investigacao.jpg](evidencias/2026-11-25-f6-prova-com-ataque/07-investigacao.jpg)). O parecer escrito pela IA espera a chave da Anthropic.
- [x] Muda uma regra na política e vê a conformidade mudar.
  - 25/11/2026, IA, pela tela: no assistente, o teto por dia da política PROVA-VOLUME foi de 6 para 50. O simulador foi de "Seria barrada" para "Passaria", e a conformidade, de 40% dentro (9 barradas de 15) para 50% (9 de 18) ([10-politica-antes-40.jpg](evidencias/2026-11-25-f6-prova-com-ataque/10-politica-antes-40.jpg), [13-politica-depois-50.jpg](evidencias/2026-11-25-f6-prova-com-ataque/13-politica-depois-50.jpg)).
- [x] Nada exige SE16, SM37 ou programa: tudo está no espaço de Governança.
  - 25/11/2026, IA: os 10 minutos do roteiro correm só no launchpad. O Eclipse só entra na preparação da demo (rodar o Atacante de prova), que é nossa e não do gerente.
- [ ] Todos os objetos estão num pacote só, sem o nome ZRIEVO.
  - 25/11/2026: tudo o que o usuário vê já é ZAIG. Os objetos ZRIEVO antigos (o app `ZRIEVO_RAIOXA` entre eles) esperam o OK do Renato para apagar ([SEM_RIEVO.md](SEM_RIEVO.md)).

## Onde está (25/11/2026)

- [x] **F0, a área:** o espaço "Governança de IA" no launchpad, com a página das cinco seções e o catálogo `ZAIG_GOVERNANCA`. Conferido na tela em 25/11, com os títulos dos tiles e o Monitor abrindo por `#AigMonitor-analyze`.
- [x] **F0, os nomes:** RIEVO saiu de tudo o que o usuário vê. O papel `ZAIG_GOVERNANCA`, o app `ZAIG_MONITOR` com o serviço `ZUI_AIG_MONITOR_O4`, e as tabelas, classes, CDS e o job do Raio-X foram recriados em ZAIG (commit 1857d7bc). Os objetos antigos esperam o OK do Renato para apagar; a lista está em [SEM_RIEVO.md](SEM_RIEVO.md).
- [x] **F1, a Visão geral com gráficos:** `#AigVisao-display` (commit dd89c297), conferida na tela.
- [x] **F2, a política legível e a conformidade:** o Guardrails 2.0 (commit d805ed1c), com a política criada pela tela, o agente fora da política e o simulador conferidos.
- [x] **F3, o Investigador visual:** `#AigInvestigacao-display` (commits 116732da e 07f92d15), com "o que está construindo" sem IA. O parecer da IA espera a chave.
- [x] **F4, o gatilho de uso anormal:** o job de hora em hora; na primeira rodada, pôs o CLAUDE-CODE-TESTE e o RXTIEZZI na fila.
- [ ] **O padrão visual (25/11):** o Renato aprovou o visual da Visão geral e deu nota 3 ao Guardrails 2.0, uma lista do Fiori elements, sem visual e sem o porquê. Toda tela do produto passa ao padrão da Visão geral: UI5 freestyle, cartões e gráficos, cada regra com o porquê e o efeito, e a criação por assistente guiado.
  - [x] **Guardrails 3.0** (commit 76c02541):
    - o início em cartões;
    - a política com o porquê de cada regra;
    - o assistente de 8 passos;
    - o simulador visual.
    - O desenho está em [IAS_E_AGENTES.md](IAS_E_AGENTES.md) (era o GUARDRAILS.md).
  - [x] **Central 3.1** (commits a442b47c e 5a9c9422):
    - os cartões por agente, com a regra quebrada no cartão;
    - a ficha 360;
    - o assistente de 7 passos.
  - [ ] **Monitor MCP no mesmo padrão:** em construção.
- [x] **F5, a ficha 360 e a Central com criar:** feita junto com a Central 3.1.
  - Para usar o "Testar conexão" com a IA, falta a chave no `ZAIG_AG_CONTA`.
  - O agente Copilot de teste está suspenso até ter um usuário técnico próprio.
- [x] **F6, a prova com ataque e o roteiro do gerente** (25/11/2026):
  - o Atacante de prova `ZCL_AIG_AG_ATACANTE` (com o programa `ZAIG_AG_ATACANTE` e o job da madrugada): 24 tentativas de três IAs pela porta, e o Claude Code de teste pelo MCP;
  - os cinco apps conferidos com o dado do ataque e 14 defeitos corrigidos, entre eles a regra única de "chamada" entre os apps e a barra de rolagem do Monitor;
  - o [roteiro do gerente](ROTEIRO_DEMO.md).

### Como se monta a área (o que se aprendeu em 25/11)

- **O modo do launchpad:** este S/4 roda no modo de espaços (S/4 2023, as abas no topo). Um grupo do modo clássico não aparece nesse modo.
- **O espaço e a página:** saem pela API de customizing, `FDM_SPACE_REPOSITORY_CUST_SRV` e `FDM_PAGE_REPOSITORY_CUST_SRV`.
  - A referência do tile na página tem o prefixo `X-SAP-UI2-PAGE:X-SAP-UI2-CATALOGPAGE:<catálogo>:<id>`; sem ele, a seção fica vazia.
  - Depois que a página está num espaço, a API não troca o tile nem apaga a página. Por isso a `ZCL_AIG_FLP_PAGINA` acerta direto na `/UI2/PGSECAITIC`.
- **O título do tile:** no modo de espaços, ele vem das propriedades do tile (a bag `tileProperties`, com `display_title_text` e `display_subtitle_text`), não da configuração. Sem elas, o tile aparece só com o ícone.
- **O papel:** o espaço entra no menu como o nó `SPACE_PROVIDER`, com o id do espaço na `AGR_BUFFI`, igual aos papéis standard.

## O que depende do Renato

- A chave da Anthropic, digitada por ele no `ZAIG_AG_CONTA`, antes da F3. Sem ela, a F3 fica pronta, mas o parecer não roda.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | O diagnóstico da nota 3, o desenho alvo, as fases com as horas e a régua do 9 |
| 1.1 | 25/11/2026 | Onde está: F0 (a área), F1, F2, F3 e F4 no ar; como se monta a área no modo de espaços |
| 1.2 | 25/11/2026 | A F6: a régua do 9 marcada com a prova do ataque (5 de 6), o roteiro do gerente e o que ficou aberto |

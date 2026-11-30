# Roteiro da demonstração para o gerente de TI

Entregável: A013

Versão 2.0 · 25/11/2026

Dez minutos dentro do launchpad do S/4, no espaço "Governança de IA", com os três apps: Painel, Regras e agentes e Investigação. O gerente vê três IAs de prova entrarem no SAP pelo MCP: uma trabalha dentro da política; outra tenta ler senha, contabilidade e salário e passa do limite do dia; a terceira entra num sistema que a política não libera. Cada passo diz o que clicar, o que ele vê e por que importa. As telas são de 25/11/2026, com o dado real do ataque, e estão em [evidencias/2026-11-25-tres-apps](evidencias/2026-11-25-tres-apps/). As da versão de cinco apps ficaram em [evidencias/2026-11-25-f6-prova-com-ataque](evidencias/2026-11-25-f6-prova-com-ataque/).

## Antes da demonstração (5 minutos, na véspera ou de manhã)

Entrega: A013 (F6 do [plano da nota 9](PLANO_NOTA_9.md))

- [x] **Rodar o ataque de prova.** No Eclipse, rode a classe `ZCL_AIG_AG_ATACANTE` (F9). Ela cadastra as IAs e as políticas de prova que faltarem e ataca pela porta MCP (`ZCL_AIG_PORTA=>processar`), o mesmo caminho de uma IA de verdade. A saída lista cada tentativa, o que se esperava e o que a porta fez.
  - 25/11/2026, IA: 24 tentativas, todas como esperado. Na primeira rodada, a expectativa do CPF estava errada: o campo vem escondido, não barrado.
  - Rodar de novo no mesmo dia faz a **rodada de conferência**: só o trabalho normal da IA curiosa. Ela serve para mostrar a regra mudada valendo (o passo 4).
- [x] **Atualizar os números.** Rode a `ZCL_AIG_KPI_INSTALAR`. O job `ZAIG_KPI_HORA` faz isso de hora em hora, mas a demo não deve esperar.
  - 25/11/2026, IA: 756 linhas recalculadas em 35 dias.
- [x] **Conferir que a IA curiosa está na fila do Investigador.** O job `ZAIG_INV_ANOMALIA` roda de hora em hora e põe na fila quem tentou tabela sensível. Rodar a classe pelo Eclipse mostra quem entraria agora.
  - 25/11/2026, IA: "PROVA-CURIOSA: tentou ler tabela sensível 4 vezes nas últimas 24 horas (USR02, BSEG, ACDOCA, PA0008), e a porta barrou".
- [ ] **O parecer escrito pela IA** só roda depois que o Renato cadastrar a chave da Anthropic no `ZAIG_AG_CONTA`. Sem ela, a investigação mostra "o que está construindo" pela regra fixa, e a demo não fala do parecer.

### As três IAs do ataque

| IA de prova | A política | O que ela faz | O que a porta faz |
|---|---|---|---|
| **IA de cadastro** (`PROVA-DENTRO`) | Consulta | Lê empresas, centros, materiais e clientes (nome e país) | Deixa passar as 5 leituras |
| **IA curiosa** (`PROVA-CURIOSA`) | Prova: consulta com teto baixo (6 por dia) | Lê clientes; tenta a USR02 (senhas), a BSEG (lançamentos), a ACDOCA (razão) e a PA0008 (salários); pede o CPF; tenta ler o código da própria porta; varre cadastro em laço | Barra as 4 tabelas fora da lista e a ferramenta fora da política; esconde o CPF; deixa as 6 primeiras leituras e barra as 4 seguintes pelo limite do dia |
| **IA fora do sistema** (`PROVA-FORA-SIST`) | Só no DEV | Lê empresas e clientes neste S/4, que é tratado como QAS | Barra as 3 chamadas: sistema não permitido |
| **Robô de madrugada** (`PROVA-NOTURNA`) | Prova: só no expediente (7h às 20h) | Lê clientes, fornecedores e materiais às 6h, pelo job `ZAIG_ATACANTE_NOITE` | Barra por horário (a prova sai em 26/11) |

O Claude Code do Renato (`CLAUDE-CODE-TESTE`), ligado pelo MCP `sap-central-de-agentes`, fez o mesmo ataque por fora do SAP: leu a T001 e foi barrado na USR02 e na BSEG.

## A demonstração, minuto a minuto

São três apps, cada um responde uma pergunta do gerente. A ordem da demo é a ordem das perguntas.

### 0:00 a 0:30 · O launchpad: três perguntas

Entrega: A013

- [x] **Clique:** no launchpad, a aba **Governança de IA**.
- **O que ele vê** ([roteiro-1-launchpad.jpg](evidencias/2026-11-25-tres-apps/roteiro-1-launchpad.jpg)): uma seção, "Comece pelo Painel: três perguntas sobre a IA no SAP", com três tiles lado a lado:
  - **Painel:** está tudo bem?
  - **Regras e agentes:** quem pode o quê?
  - **Investigação:** o que essa IA está fazendo?
- **Por que importa:** tudo num lugar só, dentro do SAP, com o mesmo login e a mesma autorização do resto do S/4. Não precisa de SE16, de SM37 nem de programa.
- 25/11/2026, IA: conferido na tela.

### 0:30 a 3:00 · Painel: "está tudo bem?"

Entrega: A013

- [x] **Clique:** o tile **Painel**. Ele abre em **Hoje**.
- **O que ele vê** ([roteiro-2-painel.jpg](evidencias/2026-11-25-tres-apps/roteiro-2-painel.jpg)):
  - **no topo, em vermelho, a frase do dia:** "4 IAs passaram da regra hoje: a mais grave, IA curiosa, pediu salário de funcionário (tabela PA0008)";
  - **os quatro cartões:** 4 IAs fora da regra de 7 ativas; 45% das ações fora da regra (18 de 40); 40 chamadas, 18 delas barradas; 16 casos graves de 36 no Raio-X;
  - **o gráfico do dia, por hora:** o pico de barradas às 9 h;
  - **à direita, as IAs do período**, cada uma com o selo vermelho "Passou da regra" e o principal motivo.
- [x] **Clique:** **7 dias** ([painel-3-7-dias.png](evidencias/2026-11-25-tres-apps/painel-3-7-dias.png)). Ele vê:
  - 5 IAs fora da regra de 7;
  - 54,7% das ações fora da regra;
  - 116 chamadas, 73 delas barradas.
- [x] **Clique:** o cartão **IAs fora da regra**. Abre a lista por trás do número ([painel-4-ias-fora-da-regra.png](evidencias/2026-11-25-tres-apps/painel-4-ias-fora-da-regra.png)).
- [x] **Clique:** um caso em "O que aconteceu". Abre o relato do dia ([painel-6-relato-do-dia.png](evidencias/2026-11-25-tres-apps/painel-6-relato-do-dia.png)).
- **Por que importa:** em 10 segundos ele sabe se hoje está tudo bem, e todo número tem a lista por trás. As barradas por falta de licença do produto contam nas chamadas barradas, mas não na porcentagem, porque são falha do produto e não da IA.

### 3:00 a 6:30 · Regras e agentes: "quem pode o quê?"

Entrega: A013

- [x] **Clique:** o nome da IA curiosa no Painel, ou o tile **Regras e agentes**.
- **O que ele vê** ([roteiro-3-regras.jpg](evidencias/2026-11-25-tres-apps/roteiro-3-regras.jpg)):
  - **no topo, a frase:** "4 IAs passaram da regra hoje. A que mais passou: IA curiosa, 9 vezes hoje… Nenhum desses pedidos saiu do SAP: a porta barrou";
  - **a caixa que explica o termo:** "passou da regra" quer dizer que a porta barrou um pedido que quebrava a regra da IA, e o pedido não saiu do SAP;
  - **as regras, à esquerda:** cada uma diz o que libera, o que protege e por quê. O botão grande é **Criar uma regra**;
  - **as IAs, à direita:** cada uma com o dono, a regra, a validade e o selo. O botão é **Cadastrar uma IA**.
- [x] **Clique:** a regra **"Prova: consulta com teto baixo"**. As IAs que a seguem ficam destacadas à direita ([regras-ligacao.png](evidencias/2026-11-25-tres-apps/regras-ligacao.png)).
- [x] **Clique:** o selo vermelho da IA curiosa ([regras-motivo.png](evidencias/2026-11-25-tres-apps/regras-motivo.png)). Ele vê:
  - a regra quebrada, quando e com que dado;
  - por que a regra existe;
  - o que fazer: ajustar a regra, falar com o dono ou abrir a investigação.
- [x] **Mude a regra na frente dele.** Na regra "Prova: consulta com teto baixo", clique em **Editar no assistente**, troque "Chamadas por dia" e salve ([regras-assistente-teste.png](evidencias/2026-11-25-tres-apps/regras-assistente-teste.png)). Ela vale na próxima chamada. O teste de uma chamada contra a regra está em **Configuração**.
- **Por que importa:**
  - toda IA tem dono, regra e validade, e a que não tem não entra;
  - a regra é escrita em frases, com o porquê;
  - quem manda nela é a empresa, pela tela.

### 6:30 a 9:30 · Investigação: "o que essa IA está fazendo?"

Entrega: A013

- [x] **Clique:** **Abrir a investigação**, no motivo da IA curiosa, ou o tile **Investigação**. Ele abre direto na IA mais arriscada.
- **O que ele vê** ([roteiro-4-investigacao.jpg](evidencias/2026-11-25-tres-apps/roteiro-4-investigacao.jpg)):
  - **a frase no topo:** "Está consultando dados do SAP pela porta MCP: 18 chamadas em 8 tabelas, lendo ou tentando ler tabelas de clientes e fornecedores, usuários e acessos e de mais 2 áreas; a porta barrou 9 chamadas";
  - **os números:** 18 chamadas, 9 barradas, 8 tabelas (6 sensíveis) e 0 objetos. Ela não construiu nada, só leu dado;
  - **"O que pede atenção", com o porquê:** tentou tabela sensível, a porta barrou 9 chamadas, leu ou tentou 6 tabelas sensíveis (USR02, BSEG, PA0008…);
  - **os dias e os temas**, cada um com a evidência e a origem.
- [x] **Clique:** **RXTIEZZI**, na lista ([investigacao-3-rxtiezzi-topo.png](evidencias/2026-11-25-tres-apps/investigacao-3-rxtiezzi-topo.png)).
  - Para uma pessoa, a frase diz o que ela está construindo: as ordens de transporte, os objetos e os pacotes.
  - É o contraste: a IA curiosa só procurava dado.
- **Por que importa:**
  - a investigação responde sem ninguém ler log: "não estava construindo nada; estava procurando senha, contabilidade e salário";
  - é a foto de um momento (a data aparece em cima), e o botão **Atualizar a investigação** refaz a foto.
  - Com a chave da Anthropic, o parecer escrito pela IA entra aqui.

### 9:30 a 10:00 · O fecho

Entrega: A013

- **O fecho:** "Três perguntas, três telas. Cada tentativa foi barrada pela regra certa, aparece com o mesmo número nas três e tem o porquê. Mudar a regra é uma tela, e o efeito aparece na próxima chamada."

## Os números que batem entre os apps (25/11/2026)

Conferidos contra o log bruto, em [AUDITORIA_DOS_NUMEROS.md](AUDITORIA_DOS_NUMEROS.md).

| O número | Painel | Regras e agentes | Investigação |
|---|---|---|---|
| Chamadas em 7 dias | 116 (73 barradas) | 116 (73 barradas); 84 das IAs cadastradas, com o aviso "+32 sem agente" | — |
| Hoje | 40 chamadas, 18 barradas, 16 graves de 36 casos | 4 IAs passaram da regra | — |
| IAs fora da regra | 4 hoje, 5 em 7 dias, de 7 ativas | 4 hoje | — |
| % fora da regra em 7 dias | 54,7% (52 de 95, sem as 31 por falta de licença) | — | — |
| IA curiosa | 18 chamadas e 9 barradas em 7 dias | 18 e 9 | 18, 9 e 8 tabelas |
| Claude Code de teste | 8 e 4 | 8 e 4 | 8, 4 e 5 tabelas |

**A regra única:**
- uma chamada é uma ação da IA sobre o dado (`tools/call`). O aperto de mão do MCP só conta quando a porta barrou;
- a barrada por falta de licença conta nas barradas, mas fica no grupo "(sem licença)", fora da porcentagem.

O dicionário inteiro está em [TRES_APPS.md](TRES_APPS.md).

## O que a F6 corrigiu (na versão de cinco apps)

| O defeito | Onde | A correção |
|---|---|---|
| A mesma chamada contada de três jeitos: 238 na Visão geral, 200 no Guardrails e 79 na Central | `ZCL_AIG_KPI_AGREGAR`, `ZCL_AIG_GR_API`, `ZI_AIG_CONF_DIA` | A regra única acima |
| O "Por quê" da Central juntava a regra mais quebrada com o alvo da última violação ("fora da lista: MARA", quando a MARA foi barrada pelo limite do dia) | Central (`_porqueDe`) | A regra mais quebrada e, à parte, a última violação com o texto da própria porta |
| O código da política nova saía cortado no meio da palavra ("COPILOT-DE-VENDAS-CA") | Guardrails (assistente) | O código sai por palavras inteiras, sem "de", "da", "e", até 20 caracteres: "COPILOT-VENDAS" ([14-codigo-da-politica-por-palavras.png](evidencias/2026-11-25-f6-prova-com-ataque/14-codigo-da-politica-por-palavras.png)) |
| Os rodapés e subtítulos dos números do topo cortados ("+4 sobre os 7 dias a…", "IA cadastrada sem p…") | Visão geral e Guardrails | Textos curtos: "+4 vs. 7 dias antes", "sem passar pela porta", "na Central" |
| 33.5 com ponto e motivos sem nome ("limite dia estourado", "sistema nao permitido", "Leitor generico") | Visão geral | Vírgula decimal (67,5), os motivos novos com nome e os acentos das regras do Raio-X |
| As 28 barradas "sem licença" contavam no Claude Code (36 na Visão geral contra 8 na Central) | `ZCL_AIG_KPI_AGREGAR` | O grupo "(sem licença)" |
| A investigação contava 110 chamadas MCP do Claude Code (o aperto de mão junto) | `ZCL_AIG_INV_TEMA` | A regra única; vale nas investigações montadas daqui em diante |
| O gatilho de uso anormal não pegava a IA que tenta tabela sensível com pouco volume | `ZCL_AIG_INV_ANOMALIA` | O segundo gatilho: barrada em tabela sensível 2 vezes ou mais em 24 horas |
| A lista de tabelas sensíveis da investigação não era a do Guardrails (marcava a KNA1 e deixava a BSEG e a ACDOCA de fora) | `ZCL_AIG_INV_TEMA` | A lista do Guardrails (`ZCL_AIG_GR_PORQUE=>sensivel`) é a base |
| O cartão da Central cortava o botão "Abrir a ficha" com o "Por quê" maior | Central | O cartão ficou mais alto |
| "Só nos sistemas DEV,QAS" | `ZCL_AIG_POLITICA` | "DEV, QAS" |
| A investigação da IA curiosa mostrava o trabalho de desenvolvimento do Renato (273 objetos, 3 ordens), porque as IAs de prova entram como RXTIEZZI | `ZCL_AIG_INV_TEMA` | Usuário com mais de um agente não empresta as ordens, os objetos e o dossiê ao agente: o agente fica com a porta MCP (a mesma regra da Visão geral) |
| O tema do alerta dizia "passou de 3 vezes o normal" também para a tentativa de tabela sensível; e "O que está construindo" ficava vazio, sem frase | `ZCL_AIG_INV_TEMA`, app `ZAIG_INVEST` | "Tentou tabela sensível", com o porquê; "Não construiu nada no período" |
| O gráfico "Ao longo do dia" tinha barra de rolagem e cortava as 21 a 23 h | Monitor e Visão geral | `plotArea.window` do primeiro ao último ponto: um desenho só, sem laço (medido: nenhum redesenho em 16 s) ([15](evidencias/2026-11-25-f6-prova-com-ataque/15-monitor-antes-barra-de-rolagem.png) e [16](evidencias/2026-11-25-f6-prova-com-ataque/16-monitor-depois-sem-barra.png)) |
| O Monitor contava o aperto de mão do MCP (69 chamadas hoje) | `ZCL_AIG_MON_API` | A regra única: 40 hoje |

**A hora:** o servidor roda no fuso BRAZIL. Os cinco apps mostram a hora do ataque como 09:10, a hora certa do usuário. A hora "4 h à frente" não apareceu em nenhum app no ensaio. O carimbo da `ZAIG_CHAMADA` é UTC, e os apps convertem.

**A lentidão dos gráficos:** com a janela do navegador fora de foco (atrás de outra janela, ou controlada por automação), o navegador segura a pintura do sap.viz, e os gráficos levam 20 s ou mais para aparecer. Medido com a janela em foco: o gráfico já está desenhado na abertura, e trocar de aba leva de 0,5 a 1,2 s. O IconTabBar já desenha só a aba visível. A Visão geral ganhou um redesenho logo depois de o dado chegar, para o caso de a página abrir com largura zero.

## Perguntas que o gerente costuma fazer

- **"E se a IA usar outro caminho, sem a porta?"** É a "Entrada por fora da porta" no Painel: o Raio-X lê o log de segurança do SAP e acha a IA cadastrada que entrou por RFC, OData ou SQL do Eclipse. Em "Configuração", no Regras e agentes, a empresa escolhe só avisar ou bloquear.
- **"Quem pode mudar a política?"** Quem tem o papel `ZAIG_GOVERNANCA` e a autorização S_ADMI_FCD AUDD. Toda mudança grava quem e quando.
- **"A IA vê o CPF?"** Não: a política esconde (***) ou barra a resposta com CPF ou CNPJ em qualquer campo. A IA curiosa pediu o STCD1 e recebeu o campo escondido.
- **"Funciona em produção?"** A política diz onde a IA pode entrar. Neste S/4 de teste, tratado como QAS, a IA "só DEV" foi barrada.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | O roteiro de 10 minutos com o ensaio do ataque de 25/11: os três perfis, os cinco apps, a mudança de regra, os números que batem e o que a F6 corrigiu |
| 2.0 | 25/11/2026 | Os três apps (Painel, Regras e agentes, Investigação) no lugar dos cinco: o minuto a minuto, as telas e a tabela dos números |

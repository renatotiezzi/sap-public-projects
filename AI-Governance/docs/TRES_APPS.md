# Três apps, um por pergunta

A área "Governança de IA" no launchpad passa de cinco apps para três. Cada app responde a uma pergunta do gerente de TI. A decisão está em [2026-11-25, três apps](decisoes/2026-11-25-a-area-de-governanca-de-ia-vira-tres-apps-um-por-pergunta.md).

## Por que mudar

Em 25/11 o Renato olhou a área e não entendeu:

- **O agrupamento.** Eram cinco seções com um tile cada: um menu esticado, sem dizer por onde começar.
- **A Central de Agentes.** Era informação demais por cartão.
- **O Guardrails.** Não estava claro onde se cria a política nem o que quer dizer "fora da política".
- **A Investigação.** Ele achou "muito ruim".
- **A repetição.** A Central e o Guardrails mostravam os mesmos cartões de "fora da política", com textos diferentes.
- **O mesmo número com dois valores.** A Central dizia 84 chamadas em 7 dias e o Guardrails, 116.

## Os três apps

| App | A pergunta | O que junta | O app no SAP |
|---|---|---|---|
| **Painel** | Está tudo bem? | A Visão geral e o Monitor: os números, os gráficos, o que aconteceu hoje e os casos | `ZAIG_VISAO` (`#AigVisao-display`), refeito |
| **Regras e agentes** | Quem pode o quê? | O Guardrails e a Central: as políticas, as IAs e quem passou da regra | `ZAIG_GUARDRAILS` (`#AigGuardrails-manage`), refeito |
| **Investigação** | O que essa IA está fazendo? | A investigação de uma IA (ou de um usuário) por vez | `ZAIG_INVEST` (`#AigInvestigacao-display`), refeito |

O Monitor e a Central continuam existindo por trás, porque o Painel e o "Regras e agentes" usam os serviços deles. Eles só saem do launchpad.

### Painel: está tudo bem?

- **No topo:** o período (Hoje, 7 dias, 30 dias ou um dia escolhido) e, numa frase, o estado. Por exemplo: "4 IAs passaram da regra hoje; a mais grave pediu dado de pagamento".
- **Quatro cartões:** IAs fora da regra, % das ações fora da regra, chamadas e casos graves. Cada cartão abre a lista que explica o número.
- **Um gráfico:** por hora quando o período é um dia, por dia nos outros. Mostra permitidas, barradas e casos.
- **"O que aconteceu":** a linha do tempo do Monitor e os casos. Cada caso abre o relato do dia.
- **As saídas:** o nome de uma IA leva ao "Regras e agentes" (a ficha) e à Investigação.

### Regras e agentes: quem pode o quê?

A tela tem duas colunas, sem abas para o principal.

- **À esquerda, as regras (políticas):**
  - cada uma num cartão, com o que libera, o que protege e o porquê, em português de negócio;
  - o botão grande **"Criar uma regra"** fica no alto da coluna, e não escondido num canto. Ele abre o assistente com o simulador.
- **À direita, as IAs (agentes):**
  - cada uma num cartão curto: nome, dono, a regra que segue e a validade;
  - um selo: verde ("dentro da regra") ou vermelho ("passou da regra 4×").
  - O botão **"Cadastrar uma IA"** fica no alto da coluna.
- **A ligação entre as colunas:** clicar numa regra destaca as IAs que a seguem.
- **O selo vermelho abre o motivo:**
  - a regra que a IA quebrou, quando e com que dado;
  - por que a regra existe;
  - o que fazer: ajustar a regra, falar com o dono ou abrir a investigação.
- **Os nomes:** "fora da política" passa a ser "passou da regra" na tela, e cada vez que aparece vem com a frase do que significa.
- **Ferramentas e bloqueio** (o modo de bloqueio, a simulação, as ferramentas do MCP) ficam num link "Configuração" discreto, porque é coisa de quem instala.

### Investigação: o que essa IA está fazendo?

- **Escolher quem:** uma lista curta das IAs e dos usuários com atividade, do mais arriscado para o menos.
- **Para o escolhido:**
  - **uma frase no topo** dizendo o que ele parece estar construindo. Por exemplo: "Está montando o motor de agentes do AI Governance: 140 objetos na ordem S4HK914348, lendo tabelas de usuário";
  - **a linha do tempo dos dias:** o que ele leu, o que criou ou mudou, o que foi barrado;
  - **os temas como cartões**, com a evidência por trás de cada um: a ordem, os objetos, as tabelas, as chamadas;
  - **o que pede atenção**, com o porquê: tabela sensível, fora do horário, objeto local sem ordem.
- **O que não entra:** texto técnico cru e colunas de tabela.

## As regras que valem para os três

- **Um dicionário de números só.** Todo número com o mesmo nome dá o mesmo valor nos três apps:

  | Nome na tela | Como se conta |
  |---|---|
  | Chamadas | `tools/call` mais o aperto de mão que a porta barrou. Inclui as sem agente |
  | Chamadas das IAs cadastradas | As mesmas, só das IAs da Central. Quando aparece, diz quantas ficaram de fora: "+32 sem agente" |
  | Barradas | Chamadas que a porta recusou, as por falta de licença incluídas |
  | Ações fora da regra (%) | Barradas mais entradas por fora, **sem** as barradas por falta de licença, sobre as ações do período |
  | IAs fora da regra | IAs cadastradas com pelo menos uma barrada ou entrada por fora no período |
  | Casos graves | Casos do Raio-X com gravidade alta ou crítica |

- **O visual** segue o padrão da Visão geral: UI5 freestyle, cartões, gráficos, o porquê de cada regra e os assistentes guiados. Não há lista crua.
- **A prova antes de entregar:**
  - os números de cada app conferidos com a [`ZCL_AIG_AUDITORIA`](../tecnico/auditoria/zcl_aig_auditoria.clas.abap) e com o log bruto, como em [AUDITORIA_DOS_NUMEROS.md](AUDITORIA_DOS_NUMEROS.md);
  - a tela conferida no Chrome, com a captura.

## Onde está

Entregável: A013

- [x] O Painel (Visão geral com o Monitor): 25/11/2026, IA, commit f031c89e, conferido na tela
- [x] Regras e agentes (o Guardrails com a Central): 25/11/2026, IA, commit a2acb16e, criar regra e cadastrar IA de ponta a ponta
- [x] A Investigação refeita: 25/11/2026, IA, commit b40259da, abre por ?agente= ou ?usuario=
- [x] O launchpad numa seção só, "Comece pelo Painel: três perguntas sobre a IA no SAP", com os três tiles lado a lado: 25/11/2026, IA, pela ZCL_AIG_FLP_TRES (a Central e o Monitor saíram do launchpad e seguem no catálogo)
- [x] Os três apps conferidos na tela e os números contra o log: 25/11/2026, IA. Painel hoje 4 IAs, 45% (18 de 40), 40 chamadas, 16 graves de 36; Regras 8 regras, 7 IAs, 116 e 73 em 7 dias, 4 hoje; Investigação PROVA-CURIOSA 18, 9 e 8 tabelas

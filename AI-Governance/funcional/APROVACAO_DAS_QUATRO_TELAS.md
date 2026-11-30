# Aprovação das quatro telas: como está, como vai ser e por quê

Versão 2.16 · 27/11/2026
Entregável: A008
Quem escreve: Funcional e arquitetura. Quem aprova: Renato. Quem constrói depois do OK: AI Governance DEV.

Este é o documento que você aprova. Para cada app, ele mostra:
- **como está hoje**, elemento por elemento, na ordem em que aparece no print real, com a fonte do dado;
- **como vai ficar**, elemento por elemento, com a fonte do dado e o controle UI5;
- **o que entra e o que sai**, com o motivo e a origem do motivo;
- **o que passa a funcionar melhor**;
- do que depende, o aceite e as perguntas que só você responde.

Nada é construído antes do seu OK. Cada app tem a própria caixa de aprovação: dá para aprovar um app e segurar outro.

---

## 0. O resumo das quatro telas

| App hoje | App depois | A pergunta | Quanto muda | Visual ou funcionalidade? |
|---|---|---|---|---|
| Painel | **Torre de Controle** | Estou bem? | De 9 elementos para 7: 6 ficam (4 mudam de forma), 1 entra ("Pedem você") e 3 saem para o Raio-X ("Os casos", "O que aconteceu", "Mostrar mais casos") | Visual, mais **1 funcionalidade nova**: "Pedem você", que lê o Caso e a Pendência |
| Regras | **Guardrails** | O que vale? | Os 10 elementos ficam e entra 1 (o painel lateral da regra). Dentro deles, saem 2 dos 6 números, a lista de códigos dos modelos e 5 das 10 informações do cartão, que vão para o painel lateral | Visual e texto do catálogo, mais **2 novas**: "Pedem atenção" e a calibração da P02 |
| IAs e agentes | **IA & Agentes** | O que existe e quem entra? | Ficam 8 dos 9 elementos e entra 1 (o painel lateral da IA). Saem a linha cinza, o número "Chamadas em 7 dias" e o aviso repetido dentro de cada cartão | Visual, mais **3 novas**: "Pedem você", "pode contra fez" e o pedido do usuário técnico em lote |
| Investigação | **Raio-X** | O que aconteceu? | Os 7 elementos ficam e entram 2 (o caminho; anterior e próximo). Dentro deles, o código e a tabela saem do texto e vão para "Ver detalhe técnico" | Visual, mais **3 novas**: "o normal dela", o caminho e o nível pelos pontos do Caso. Os botões de fechar usam a ação que já existe |

**O que é igual nas quatro:**
- **Nenhum gráfico, número com ícone ou cartão rico sai.** É a decisão [a tela continua rica](../docs/decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md).
- **Sai só o excesso:**
  - o que se repete (na mesma tela ou em outra);
  - o código técnico no texto (ID de regra, nome de tabela, nome de função);
  - o vermelho quando a porta barrou: barrar é o controle funcionando, não um incêndio.
- **A cor passa a dizer bom ou ruim**, e não subiu ou desceu. Hoje "Chamadas −339" aparece com seta vermelha.
- **O nome do app** segue a decisão [os apps ganham nomes de peso](../docs/decisoes/2026-11-25-os-apps-ganham-nomes-de-peso.md). O subtítulo de cada app é a pergunta dele.
- **O escopo é a primeira versão de cada app**: as quatro telas que já existem, arrumadas e ligadas aos oito objetos. O que o mapa pede além disso aparece em "Fica para depois", em cada app, para você ver o que não entra agora.

### A legenda dos tipos

| Tipo | Quer dizer | Quem constrói |
|---|---|---|
| **[fica]** | O elemento continua como está | Ninguém |
| **[forma]** | Muda só o visual (cor, posição, controle), com o mesmo dado | A tela |
| **[texto]** | Muda a frase: na tela ou no dado do catálogo | A tela ou o conteúdo |
| **[novo]** | Funcionalidade nova: dado ou cálculo que a tela ainda não tem | O back end e a tela |
| **[sai]** | Deixa a tela; o documento diz para onde vai | A tela |

### De onde vêm os motivos

Cada "por quê" cita uma destas fontes. Nenhum é gosto.

| Sigla | A fonte |
|---|---|
| **DEC** | Uma decisão sua, em `docs/decisoes/` |
| **PESQ** | A pesquisa de UX, em [UX_ESTUDO_RIQUEZA](UX_ESTUDO_RIQUEZA.md): complexidade em U invertido (Reinecke, Tuch), confiança pela aparência (Fogg), poluição é desorganização (Rosenholtz) |
| **RÉGUA** | A régua do Roadmap, em [UX_PRINCIPIOS](../docs/UX_PRINCIPIOS.md) (E1 a E18 e a ficha C0 a C17) |
| **REF** | Os 10 gestos de "rico e calmo", em [UX_REFERENCIAS_VISUAIS](../docs/UX_REFERENCIAS_VISUAIS.md) (Overview Page da SAP, Signavio, Agent 365) |
| **MEDIDA** | O que eu medi no print ou no S/4 |

Os prints de hoje estão em [docs/evidencias/2026-11-26-telas-as-is](../docs/evidencias/2026-11-26-telas-as-is/), tirados do launchpad da RIEVO (mandante 250) em 26/11/2026.

---

## 1. Painel → Torre de Controle

**A pergunta:** estou bem? **Para quem:** diretoria, CISO, DPO e gerente de SAP. **Abrir e entender em 5 segundos.**

### 1.1 Como está hoje (print `painel.jpg`)

| # | O que se vê | Controle hoje | De onde vem o dado |
|---|---|---|---|
| 1 | Título "Painel: está tudo bem?" e uma linha de explicação com a hora | Título da página | Fixo, mais a hora do último cálculo |
| 2 | Período: Hoje, 7 dias, 30 dias, Um dia | `SegmentedButton` | A tela |
| 3 | **Faixa vermelha:** "1 IA passou da regra hoje; a mais grave, Robô de madrugada (prova: fora do horário), pediu cadastro de cliente (tabela KNA1)", e embaixo a linha "3 chamada(s) pela porta · 3 barrada(s) · 100% das ações fora da regra · 6 caso(s) grave(s) de 13 no Raio-X · 7 IA(s) ativa(s)" | Bloco com ícone de erro | A frase é calculada em `ZCL_AIG_MON_API`, rota `resumo`, sobre `ZAIG_CHAMADA`, `ZAIG_FORA` e `ZI_AIG_RX_ACHADOS` |
| 4 | **4 números:** IAs fora da regra **1** (de 7 ativas, −4); Ações fora da regra **100%** (3 de 3, +43,6 pt, seta vermelha para cima); Chamadas **3** (3 barradas, −339, seta vermelha para baixo); Casos graves **6** (de 13 casos do Raio-X, −19) | `GenericTile` com `NumericContent`; o clique abre um diálogo | OData V4 `zui_aig_visao_o4`, entidade `Kpi`: `ZC_AIG_KPI_DIA` → `ZAIG_KPI_DIA`, gravada pelo `ZCL_AIG_KPI_AGREGAR` a partir de `ZAIG_CHAMADA`, `ZAIG_FORA`, `ZAIG_RX_I_CASO` e `ZAIG_RX_ACHADO` |
| 5 | Gráfico "Ao longo do dia, por hora": permitidas, barradas e casos | `VizFrame` de linhas | O mesmo `Kpi`, por hora |
| 6 | "As IAs no período": cartões com o selo vermelho "Passou da regra 3×" ou cinza "Sem uso no período", **com rolagem dentro da página** | Lista com rolagem própria | Entidade `Agentes`: `ZC_AIG_KPI_AGENTE` → `ZAIG_AGENTE` |
| 7 | (abaixo da dobra) "O que aconteceu": a linha do tempo do dia | Lista | Rota `resumo`: `ZAIG_CHAMADA`, `ZAIG_FORA`, `ZI_AIG_RX_ACHADOS` |
| 8 | (abaixo da dobra) "Os casos": cartões dos casos do Raio-X | Cartões | `ZAIG_RX_I_CASO`, `ZAIG_AG_RELAT`; a frase grava em `ZAIG_MON_ATIV` |
| 9 | (abaixo da dobra) "Mostrar mais casos" | Botão | O mesmo |

**Os problemas que o print mostra:**
- **A tela toda grita vermelho num dia em que o controle funcionou.** As 3 chamadas foram barradas, nenhum dado saiu, e mesmo assim aparecem a faixa vermelha, o "100%" em vermelho e a seta vermelha. (MEDIDA no print)
- **"−339 chamadas" vem com seta vermelha.** Cair o volume não é ruim; a cor segue a direção da seta, e não o sentido. (MEDIDA)
- **"(tabela KNA1)" está na frase principal.** A diretoria não lê nome de tabela. (RÉGUA: zero código na tela)
- **A linha de baixo da faixa repete os 4 números** que estão logo abaixo. (MEDIDA)
- **"Casos graves" lê o caso antigo do Raio-X (`ZAIG_RX_I_CASO`),** e não o Caso dos oito objetos (`ZAIG_CASO`). Nenhum app lê hoje o Caso, a Pendência ou a Evidência. (MEDIDA no código)
- **Hoje existem dois "casos" que não batem.** A tela diz "6 casos graves de 13". O Caso novo, que soma os pontos da porta (`ZAIG_CH_ACHADO`) e do log (`ZAIG_RX_ACHADO`), tem 9 casos no S/4, **todos fechados** nas provas: 1 crítico e 8 médios (`evi_b4a6a8d0…`). Se a Torre passar a ler o Caso novo, o número de hoje cai de 6 para 0. Isso é certo pela decisão [o Raio-X abre o caso por soma de pontos](../docs/decisoes/2026-11-25-o-raio-x-abre-o-caso-por-soma-de-pontos-numa-janela-de-24-ho.md), mas você precisa saber antes de ver a tela (pergunta 7). (MEDIDA no S/4)
- **A lista das IAs tem rolagem dentro da página:** o usuário não sabe que há mais IAs. (MEDIDA)
- **"Os casos" e "O que aconteceu" repetem o que o Raio-X mostra,** e o Painel fica com 10 blocos para uma pergunta só. (MEDIDA: varredura do XML, seção 3 da [análise](UX_ANALISE_DAS_TELAS.md))

### 1.2 Como vai ser

| # | Elemento | Como fica | Controle UI5 | De onde vem o dado | Tipo |
|---|---|---|---|---|---|
| 1 | Título | "Torre de Controle", com o subtítulo "Estou bem?" | Título da página | Fixo | [texto] |
| 2 | Período | Hoje, 7 dias, 30 dias, Um dia: igual a hoje | `SegmentedButton` | A tela | [fica] |
| 3 | **A frase do dia** | Mesma frase e mesmo ícone, sem nome de tabela ("pediu o cadastro de clientes"), sem a linha que repete os números. **A cor segue uma regra:** azul (informação) quando a porta barrou e nada pede ninguém; laranja quando há caso ou pendência aberta; vermelho só com caso crítico aberto | `MessageStrip` (ou o bloco de hoje com a cor pela regra) | Rota `resumo`, como hoje. A cor passa a olhar `ZAIG_CASO` (gravidade, estado) e `ZAIG_PEND` (estado) | [forma] [texto] |
| 4 | **4 números** | Os mesmos 4, cada um com o número grande, a linha que diz o que é, a variação em número ("−4 desde ontem") e um **micrográfico das 24 horas** embaixo. A cor da variação diz se é bom ou ruim: "IAs fora da regra −4" é verde, nunca vermelho. O filete de cor aparece só no número anormal. Clicar filtra a tela, sem diálogo. "Casos graves" passa a ser **"Casos abertos"**, lido do Caso novo | `GenericTile` + `NumericContent` (hoje), mais `LineMicroChart` (`sap.suite.ui.microchart`) | `Kpi`, como hoje. "Casos abertos" sai de `ZAIG_CASO` pelo serviço `ZUI_AIG_OBJETOS_O4` (entidade `Caso`) | [forma] e [novo] só no 4º número |
| 5 | **"Pedem você"** | Até 3 itens. Cada um tem um ícone, uma frase de negócio ("Robô de madrugada: caso aberto há 3 h, 14 pontos"), o valor à direita e um botão. O botão do caso abre o Raio-X naquela IA. O botão da pendência abre um painel lateral com os botões que a Pendência já tem: **iniciar, corrigir, fechar**. Sem nada pendente: uma linha "Nada pede você agora" com ícone, sem caixa vazia | `List` + `CustomListItem`; painel lateral `FlexibleColumnLayout`; vazio com `IllustratedMessage` pequeno | `ZUI_AIG_OBJETOS_O4`: `Caso` (estado Novo ou Em análise) e `Pendencia` (estado aberta), ordem pela gravidade e pelo prazo | [novo] |
| 6 | Gráfico por hora | Igual a hoje, com o ponto clicável. **A barrada em cor neutra** (azul ou cinza), e o caso em laranja | `VizFrame` | `Kpi`, como hoje | [forma] |
| 7 | **As IAs no período** | Até 5 cartões e "5 de 9 · ver todas", **sem rolagem interna**. O selo diz o estado em uma palavra: Barrada (neutro), Alerta (laranja), Caso aberto (vermelho), Sem uso (cinza). A IA que já está em "Pedem você" aparece aqui só com a faixa de estado, sem repetir a frase | Lista sem altura fixa; `ObjectStatus` | `Agentes`, como hoje, mais o estado do `Caso` da IA | [forma] |

### 1.3 O que entra

| Entra | Por quê | Fonte do motivo |
|---|---|---|
| **"Pedem você"** (até 3 itens com botão) | A pergunta "estou bem?" pede saber o que depende de mim. Hoje a resposta está espalhada em "Os casos" e no Raio-X. O Caso e a Pendência já existem e foram provados (EF dos oito objetos, CA05 a CA12), mas nenhuma tela os lê | REF (o esqueleto do Agent 365: ícone, frase, valor, botão); RÉGUA E1 (a primeira tela responde a pergunta) |
| **O micrográfico de 24 h** em cada número | Mostra se o número é um pico ou o normal, sem abrir nada | PESQ (atributo pré-atentivo, Few); REF (o `NumericHeader` com micrográfico da Overview Page) |
| **A regra da cor** (bom ou ruim, e não subiu ou desceu) | Hoje o vermelho aparece com o controle funcionando. Vermelho em excesso ensina a ignorar o vermelho | PESQ (Few, armadilhas de dashboard); REF (o contraexemplo da Cloudflare); DEC [tela rica sem excesso](../docs/decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md) |

### 1.4 O que sai

| Sai | Por quê | Para onde vai |
|---|---|---|
| A linha embaixo da faixa que repete os números | Repetição: os mesmos números estão um palmo abaixo | Os 4 números |
| "(tabela KNA1)" e qualquer nome técnico na frase | Zero código na tela; a diretoria não lê tabela | O detalhe do caso no Raio-X |
| **"Os casos"** (os cartões abaixo da dobra) e "Mostrar mais casos" | Repetem o Raio-X e leem o caso antigo (`ZAIG_RX_I_CASO`). O que pede ação vira "Pedem você" | "Pedem você" (os 3 primeiros) e o Raio-X (todos) |
| **"O que aconteceu"** (a linha do tempo) | Repete o gráfico por hora e "Os dias" do Raio-X. A Torre responde "estou bem?", e o "o que aconteceu" é a pergunta do Raio-X | O Raio-X, "Os dias" |
| O diálogo que abre ao clicar no número | Clicar no número passa a filtrar a própria tela, sem janela por cima | — |

### 1.5 O que passa a funcionar melhor

| Antes | Depois |
|---|---|
| Num dia bom (tudo barrado) a tela inteira fica vermelha, e o diretor acha que houve incidente | A faixa fica azul: "A porta barrou 3 pedidos; nada saiu do SAP". O vermelho só aparece quando há caso crítico aberto |
| Para saber o que fazer, a pessoa rola até "Os casos", que lê o caso antigo, e depois abre o Raio-X | "Pedem você" mostra os 3 itens com botão na primeira tela, lidos do Caso e da Pendência novos |
| "−339 chamadas" com seta vermelha | "−339 desde ontem" em cinza, porque menos volume não é problema |
| A lista das IAs esconde as outras numa rolagem interna | "5 de 9 · ver todas" |
| 10 blocos | 5 blocos na primeira tela: a frase, os números, "Pedem você", o gráfico e as IAs |

### 1.6 Fica para depois (o mapa)

A nota única de 0 a 100, a prontidão por norma, as cinco coisas que mais baixam a nota e a visão por papel ([ROADMAP](../docs/ROADMAP.md), Torre de Controle). "Pedem você" é o primeiro passo das "cinco coisas": quando a nota existir, a lista ganha o ganho de pontos de cada item.

---

## 2. Regras → Guardrails

**A pergunta:** o que vale? **Para quem:** segurança, gerente de SAP e DPO.

### 2.1 Como está hoje (prints `regras-topo.jpg` e `regras-cartoes.jpg`)

| # | O que se vê | Controle hoje | De onde vem o dado |
|---|---|---|---|
| 1 | Título "Regras: o catálogo único, na porta, no log e por fora", e a linha "Um ID por regra: P na porta MCP, L no log do SAP, F para a IA por fora. Sistema QAS · atualizado em… · RXTIEZZI" | Título | Fixo |
| 2 | Botões "Criar uma regra" e "Atualizar" | `Button` | — |
| 3 | **Faixa laranja:** "31 de 40 regras ligadas, num catálogo só: na porta, no log e por fora", e embaixo "145 chamadas barradas e 117 que passaram com alerta; no log, 2101 achados do Raio-X; por fora da porta, 9" | Bloco com ícone | ICF `/sap/bc/zaig/regras/` (`ZCL_AIG_RG_API`), rota `catalogo` |
| 4 | Abas: Regras (31), Funções de IA (13), Categorias de dado (10) | `IconTabBar` | Rotas `catalogo` e `categorias` |
| 5 | **6 números:** Regras ligadas **31** de 40; Barradas na porta **×145**; Riscos na porta **117**; Achados no log **2101**; IA por fora da porta **9**; Em breve **3** | `GenericTile` | Rota `catalogo`: `ZAIG_REGRA`, `ZAIG_RG_EST`, `ZAIG_CHAMADA`, `ZAIG_FORA`, `ZAIG_RX_I_ACHN` |
| 6 | Gráfico "Quebras na porta por dia (7 dias)": barradas em vermelho e alertas em laranja, empilhados | `VizFrame` de colunas empilhadas | Rota `catalogo` |
| 7 | **Os modelos:** 4 cartões (Essencial "Ativo" 18 de 18; LGPD 22 de 24; Financeiro SOX 21 de 25; Desenvolvimento com IA 23 de 27), **cada um com a lista de códigos** "P01 · P02 · P04 · …" e o botão Ativar ou Desativar | Cartões | `ZAIG_RG_MODELO`, `ZAIG_MODELO_RG`; POST `modelo` |
| 8 | Filtros "Tudo / P p… / L log / F fo…" e "Todas / Ligadas / Quebradas" | `SegmentedButton` | A tela |
| 9 | Grupo "P · A IA na porta: 19 regras, 10 ligadas, 262 quebras em 7 dias", e dentro os temas (Identidade, Onde…) | Cabeçalho de grupo | Rota `catalogo` |
| 10 | **O cartão da regra**, com cerca de **10 informações**: o ID em destaque (P01); o título; "Ligada · de fábrica: ligada · antes R01 da governança"; o interruptor SIM/NÃO; o seletor Alertar/Barrar aberto; a frase do efeito; a caixa amarela "Por que existe" com a norma; "Como a porta confere: …"; **os PARÂMETROS abertos**, com campo e "Gravar os parâmetros"; "Quebrada 116 vezes em 7 dias (1 barradas)" em vermelho ou "Nenhuma quebra em 7 dias"; o link "Exceção" e a exceção (PROVA-OBJETOS vencida); "Última mudança: RXTIEZZI em 25/11/2026 15:00 · nos modelos ESSENCIAL, LGPD, SOX, DEV_IA". A borda de cima tem a cor do efeito | Cartão | Rota `catalogo`. POST `ligar` e `efeito` → `ZAIG_RG_EST` e `ZAIG_RG_LOG`; POST `parametros` → `ZAIG_RG_EST`; POST `excecao` → `ZAIG_RG_EXC` |

**Os problemas que o print mostra:**
- **Cerca de 390 informações num rolar só:** 39 cartões de cerca de 10 informações cada. (MEDIDA)
- **A mesma frase aparece 19 vezes**, nas regras L01 a L18: "Lida pelo Raio-X no Security Audit Log e na estatística do SAP, de hora em hora". (MEDIDA no catálogo do S/4, `evi_b11d7f1e…`)
- **Código e nome técnico no texto:**
  - "antes R01 da governança";
  - "nos modelos ESSENCIAL, LGPD, SOX, DEV_IA";
  - a F01 cita "L03, L04, L08 a L11…";
  - a L06 cita `RSAU*`;
  - a L11 cita `RFC_READ_TABLE`;
  - a L19 cita `ZAIG_EVID` e `DBTABLOG`, e está sem acento. (MEDIDA)
- **Os parâmetros e o seletor de efeito ficam abertos em todo cartão.** São ajustes que se mexem uma vez por mês, mostrados como se fossem do dia a dia. (RÉGUA: ajuste no detalhe)
- **"Quebrada 116 vezes" na P02 é ruído de calibração:** cada chamada de quem compartilha usuário conta de novo. A tela não conserta isso; o motor conserta. (MEDIDA)
- **"2101 achados no log" é um número sobre o qual ninguém age nesta tela.** (MEDIDA)
- **A barrada aparece em vermelho no gráfico**, e barrar é o controle funcionando. (PESQ, REF)

### 2.2 Como vai ser

| # | Elemento | Como fica | Controle UI5 | De onde vem o dado | Tipo |
|---|---|---|---|---|---|
| 1 | Título | "Guardrails", com o subtítulo "O que vale?". Sai a explicação de P, L e F | Título | Fixo | [texto] |
| 2 | Botões | "Criar uma regra" (o assistente de hoje) e "Ativar um modelo" | `Button` | — | [fica] [texto] |
| 3 | **A frase** | "31 de 40 regras ligadas. Nesta semana a porta barrou 145 chamadas e 117 passaram com alerta." Em azul; laranja só se alguma regra pede atenção | `MessageStrip` | Rota `catalogo` | [forma] [texto] |
| 4 | Abas | Regras, Funções de IA, Categorias de dado: como hoje | `IconTabBar` | Como hoje | [fica] |
| 5 | **4 números** | **Ligadas** 31 de 40, com o micrográfico de valor contra total. **Barradas** 145, com a coluna dos 7 dias em cor neutra. **Com alerta** 117. **Pedem atenção** N | `GenericTile` + `HarveyBallMicroChart` (Ligadas) e `ColumnMicroChart` (Barradas) | Rota `catalogo`. "Pedem atenção" é um cálculo novo (abaixo) | [forma]; [novo] em "Pedem atenção" |
| 6 | Gráfico de 7 dias | Fica, com a barrada em cor neutra e o alerta em laranja | `VizFrame` | Como hoje | [forma] |
| 7 | **Os modelos** | 4 cartões iguais, cada um com ícone, nome, o micrográfico "18 de 18 ligadas", uma frase, o estado e o botão. **Sem a lista de códigos** | Cartão + `HarveyBallMicroChart` | Como hoje | [forma] |
| 8 | Filtros | "Na porta / No log / Por fora", escrito por extenso, e "Pedem atenção / Ligadas / Todas", abrindo em **"Pedem atenção"** | `SegmentedButton` | A tela | [forma] [texto] |
| 9 | **Os temas** | Identidade, Onde, Dado, Volume, Log. Cada cabeçalho com ícone, "8 de 9 ligadas" no micrográfico e "1 pede atenção" | Cabeçalho + `HarveyBallMicroChart` | Rota `catalogo` | [forma] |
| 10 | **O cartão da regra, em 5 partes** | (1) o ícone da função e o título de negócio; (2) o interruptor junto com o estado, "● Ligada · Barra"; (3) o sinal da semana, com a coluna de 7 dias e o número em cor neutra; (4) "Por que existe" em uma linha, com a norma em cinza; (5) o menu "…" com "Exceção" e "Ajustes". **O ID (P01) fica pequeno e em cinza no fim do título**, para quem procura pelo código. A borda de cima segue o estado: barra, alerta ou desligada | Cartão + `Switch` + `ColumnMicroChart` + `MenuButton` | Rota `catalogo` | [forma] [texto] |
| 11 | **O painel lateral da regra** | Abre ao clicar no cartão ou em "Ajustes". Tem o efeito (Alertar, Barrar), os parâmetros com "Gravar", "Como a porta confere", "de fábrica", "antes R01", os modelos que usam a regra, a última mudança e as exceções | `FlexibleColumnLayout` (duas colunas) | As mesmas rotas POST de hoje: `efeito`, `parametros`, `excecao` | [forma] |
| 12 | **O texto do catálogo** | Uma frase para o usuário e uma frase técnica, **em campos separados**. A tela mostra só a primeira. Sai a frase repetida das L01 a L18, os códigos dentro do texto e os nomes de tabela; a L19 ganha os acentos | — | `ZAIG_REGRA` (os textos) e o `DESCREVER` de cada classe de regra | [texto] (conteúdo) |
| 13 | **A calibração da P02** | O usuário compartilhado conta **uma vez por IA por dia**, e não a cada chamada | — | A classe da regra P02 | [novo] (motor) |

**"Pede atenção", a definição proposta** (você aprova na seção 2.8). Uma regra pede atenção quando:
- ela está ligada em **Alertar** e quebrou na semana sem que nenhum caso tenha sido aberto (o alerta passou e ninguém olhou); **ou**
- ela tem uma **exceção vencida**, como a PROVA-OBJETOS de hoje; **ou**
- ela está **ligada num modelo ativo e desligada à mão**.

Tudo isso já está nas tabelas: `ZAIG_RG_EST`, `ZAIG_RG_EXC`, `ZAIG_CH_ACHADO` e `ZAIG_CASO_ACH`.

### 2.3 O que entra

| Entra | Por quê | Fonte do motivo |
|---|---|---|
| **"Pedem atenção"**: o número, o filtro e o selo no tema | A pergunta da tela é "o que vale?", e a ação é "o que eu preciso olhar?". Hoje a resposta é rolar 39 cartões | RÉGUA E1; REF (contadores que filtram, gesto 3) |
| **O painel lateral da regra** | Os ajustes saem do cartão, mas continuam a um clique. Nada some | PESQ (Kalyuga: o especialista acha o detalhe, o novato não se perde); REF (painel lateral, gesto 5); DEC [menos complexidade, não menos valor](../docs/decisoes/2026-11-26-menos-complexidade-nao-menos-valor-so-se-corta-o-que-nao-ger.md) |
| **O micrográfico de valor contra total** ("8 de 9") | Mostra de relance quanto de cada tema ou modelo está ligado, e mantém a tela rica | REF (`HarveyBallMicroChart`); DEC tela rica |
| **A calibração da P02** | "Quebrada 116 vezes" ensina a ignorar a regra. Com a calibração, o número vira o número de IAs com usuário compartilhado | MEDIDA; [análise](UX_ANALISE_DAS_TELAS.md), seção 4.4 |

### 2.4 O que sai

| Sai | Por quê | Para onde vai |
|---|---|---|
| A explicação de P, L e F no título | O usuário pensa pelo tema ("Identidade"), e não pela letra | Os filtros por extenso |
| O número "2101 achados no log" | Ninguém age sobre ele nesta tela | O Raio-X, onde o achado vira caso |
| "Em breve 3" como número | Um número sem ação no topo | Uma linha no fim da lista: "3 regras em breve" |
| A lista de códigos nos modelos | Código não diz nada; o "18 de 18" diz | O painel lateral do modelo |
| Do cartão: os parâmetros e o seletor de efeito abertos, "Como a porta confere", "de fábrica…", "antes R01…", "nos modelos…" | 10 informações viram 5. Nada se perde | O painel lateral da regra |
| A frase repetida 19 vezes, os códigos e os nomes de tabela no texto | Ruído e código na tela | A frase técnica, no painel lateral |
| "Nenhuma quebra em 7 dias" escrito em cada cartão | Com o sinal da semana (a coluna de 7 dias), o zero se vê sem frase | O micrográfico |

### 2.5 O que passa a funcionar melhor

| Antes | Depois |
|---|---|
| Para achar a regra que precisa de mim, rolo 39 cartões de 10 informações | A tela abre em "Pedem atenção", com as N regras que precisam de alguém |
| Os ajustes ficam abertos em todo cartão, e um clique errado muda a regra | Os ajustes ficam no painel lateral, com "Gravar" |
| A P02 diz "116 quebras", e eu aprendo a ignorá-la | A P02 conta as IAs com usuário compartilhado |
| A frase das L01 a L18 se repete 19 vezes | Cada regra tem a sua frase de negócio |
| A barrada aparece em vermelho, como se fosse incêndio | A barrada é neutra; o vermelho fica para o que passou e precisa de alguém |

### 2.6 Fica para depois (o mapa)

O modo observar, simular no histórico, a saúde do controle em três cores e a versão com volta atrás ([EF do motor de regras](EF_MOTOR_DE_REGRAS.md): RF01 a RF13; a tela de CA04 e CA06 está pendente). Esta tela já reserva o lugar: o estado "Observar" entra no interruptor quando o motor tiver o modo observar.

---

## 3. IAs e agentes → IA & Agentes

**A pergunta:** o que existe e quem entra? **Para quem:** o gerente de SAP, o dono de cada IA e o CISO.

### 3.1 Como está hoje (print `ias.jpg`)

| # | O que se vê | Controle hoje | De onde vem o dado |
|---|---|---|---|
| 1 | Título "IAs e agentes: quem entra no SAP e quem trabalha para a governança", com duas perguntas, e uma explicação de 3 linhas | Título | Fixo |
| 2 | Botões "Atualizar" e "Configuração" | `Button` | Configuração: POST `config` → `ZAIG_CONFIG` |
| 3 | **Frase em negrito de 2 linhas:** "1 IA passou de uma regra hoje. A que mais passou: Robô de madrugada…, 3 vezes hoje… A porta barrou: nada saiu do SAP. Dos 6 agentes do produto, 0 funcionando: 100 casos esperando o Investigador." | Texto | ICF `/sap/bc/zaig/guardrails/`, rota `resumo` |
| 4 | **5 números:** IAs ativas **7** de 9; Chamadas em 7 dias **421** (251 barradas); Passaram de uma regra **1** de 7 (em vermelho); Usuário de pessoa **7**; Agentes do produto **0 de 6** (100 casos esperando) | `GenericTile` | Rota `resumo`: `ZAIG_AGENTE`, `ZAIG_CHAMADA`, `ZAIG_FORA`, `USR02`, `ZAIG_AG_CAD`, `ZAIG_AG_EXEC`, `ZAIG_AG_FILA` |
| 5 | Abas: IAs conectadas (9), Agentes do produto (6) | `IconTabBar` | Rota `resumo` |
| 6 | Subtítulo da seção com explicação e o botão "Conectar uma IA" | Título + `Button` | OData V4 `zui_aig_central_o4`: POST `Agentes` + `Activate` |
| 7 | **Faixa amarela:** "7 IAs usam o usuário de uma pessoa… Cada IA precisa de um usuário técnico só dela (regra P02)" | `MessageStrip` (Warning) | Rota `resumo` |
| 8 | Linha cinza: "Chamadas das IAs cadastradas em 7 dias: 389 (+32 sem agente…)" | Texto | Rota `resumo` |
| 9 | **Cartões de IA**, cada um com: o ícone; o nome; o selo "IA de prova"; o ID; o selo **vermelho** "Passou de uma regra 3× em 7 dias"; "Mais vezes: …"; dono; usuário técnico; validade; e **a mesma caixa amarela do usuário compartilhado repetida dentro de cada cartão** | Cartão | Rota `resumo`; ficha com as ações RAP `suspender`, `reativar`, `Edit` e `Activate`; POST `salvar` → `ZAIG_PERFIL` e `ZAIG_PERMIS` |

**Os problemas que o print mostra:**
- **O aviso do usuário compartilhado aparece 1 vez no topo e mais 1 vez em cada cartão**, 8 vezes na primeira tela. (MEDIDA)
- **"Chamadas em 7 dias 421" repete a Torre de Controle**, e a linha cinza "389 (+32…)" repete o mesmo número de outro jeito. (MEDIDA)
- **"Passou de uma regra" fica vermelho quando a porta barrou.** (MEDIDA; mesmo ponto da Torre)
- **O título faz duas perguntas,** e a frase do topo ocupa 2 linhas em negrito. (RÉGUA: uma pergunta por app)
- **O cartão diz o que a IA quebrou, mas não diz o quanto do acesso ela usa.** O "pode" está na ficha e o "fez" está em `ZAIG_CHAMADA`, mas os dois nunca aparecem juntos. (MEDIDA)

### 3.2 Como vai ser

| # | Elemento | Como fica | Controle UI5 | De onde vem o dado | Tipo |
|---|---|---|---|---|---|
| 1 | Título | "IA & Agentes", com o subtítulo "O que existe e quem entra?" | Título | Fixo | [texto] |
| 2 | Botões | "Conectar uma IA" no cabeçalho e "Configuração" | `Button` | Como hoje | [forma] |
| 3 | **A frase** | Uma linha: "7 IAs ativas; 1 pede você. Os agentes do produto estão parados: 100 casos esperando." | `MessageStrip` | Rota `resumo` | [texto] |
| 4 | **4 números que filtram** | **IAs ativas** 7 de 9; **Pedem você** (IAs com caso ou pendência aberta); **Usuário de pessoa** 7; **Agentes do produto** 0 de 6. Clicar filtra os cartões | `GenericTile` | Rota `resumo`. "Pedem você" sai de `ZAIG_CASO` e `ZAIG_PEND` por IA (`ZUI_AIG_OBJETOS_O4`) | [forma]; [novo] em "Pedem você" |
| 5 | **O aviso do usuário compartilhado, uma vez** | A faixa amarela fica, **com uma ação em lote:** "Pedir os usuários técnicos" | `MessageStrip` + `Button` | Rota `resumo`. A ação abre uma Pendência por IA (`ZAIG_PEND`), com o dono da IA e o passo "pedir ao Basis o usuário técnico", que é o caminho manual decidido | [forma]; [novo] na ação |
| 6 | Abas com contagem | Conexões de IA (9) e Nossos agentes (6) | `IconTabBar` | Como hoje | [fica] [texto] |
| 7 | **O cartão de IA** | O avatar com o ícone do tipo; o nome; o dono; a faixa de estado em uma palavra (Ativa, Barrada, Alerta, Caso aberto, Suspensa, Vencida); **por onde entra** ("pela porta" ou "por fora"); a validade. A barrada fica neutra, nunca vermelha | Cartão + `Avatar` + `ObjectStatus` | Rota `resumo`; "por fora" vem de `ZAIG_FORA` (F01) | [forma] |
| 8 | **"Pode contra fez" no cartão** | **Nesta versão:** "usou 2 de 2 ferramentas · 11 tabelas diferentes em 7 dias", com a barra das ferramentas. **O "de quantas tabelas pode"** só entra quando o produto ler a autorização SAP do usuário técnico (pergunta 6) | `BulletMicroChart` | "Pode": as ferramentas do perfil em `ZAIG_PERMIS`. "Fez": as ferramentas e as tabelas distintas (`ALVO`) da IA em `ZAIG_CHAMADA`, 7 dias. **Conferido no S/4:** o campo `ALVOS` da `ZAIG_PERMIS` está vazio nas 14 linhas, ou seja, o perfil libera a ferramenta para qualquer tabela que as regras deixem, e a ficha não guarda uma lista de tabelas para contar (`evi_e009ed36…`) | [novo] (cálculo com dados que já existem) |
| 9 | **O painel lateral da IA** | Abre ao clicar no cartão. Mostra o acesso inteiro, "Mais vezes", o usuário técnico, as ações suspender e reativar, e editar | `FlexibleColumnLayout` | A ficha de hoje e as ações RAP de hoje | [forma] |

### 3.3 O que entra

| Entra | Por quê | Fonte do motivo |
|---|---|---|
| **"Pode contra fez"** no cartão | É o começo do menor privilégio: a IA que pode muito e usa pouco é a próxima conversa com o dono. Nesta versão a conta é por ferramenta, com as tabelas usadas ao lado. A conta por tabela pede ler a autorização SAP do usuário técnico (`S_TABU_DIS`, `S_TABU_NAM`), que é como o mapa manda ("o pode sai da autorização real do SAP") | ROADMAP (IA & Agentes, "Pode fazer contra o que fez"); REF (micrográfico de valor contra total); MEDIDA (`ALVOS` vazio) |
| **"Pedir os usuários técnicos" em lote** | O aviso existe há dias e ninguém age, porque não há botão. A ação vira pendência com dono e prazo, e o produto acompanha | DEC [conexão de IA, as 9 recomendações](../docs/decisoes/2026-11-25-conexao-de-ia-modelos-e-agentes-as-9-recomendacoes-valem-com.md) (pedido manual ao Basis); EF dos oito objetos (Pendência) |
| **"Pedem você"** como número | É o mesmo conceito da Torre, filtrado por IA: uma conta, duas lentes | [TEMOS_X_MAPA](TEMOS_X_MAPA.md) ("um motor e várias lentes") |

### 3.4 O que sai

| Sai | Por quê | Para onde vai |
|---|---|---|
| A caixa amarela repetida dentro de cada cartão | Repetição: o mesmo aviso 8 vezes | A faixa única do topo, com a ação |
| "Chamadas em 7 dias 421" e a linha cinza "389 (+32…)" | Repetem a Torre de Controle | A Torre (o número) e o painel lateral da IA (o volume dela) |
| A segunda pergunta do título e a explicação de 3 linhas | Uma pergunta por app | — |

### 3.5 O que passa a funcionar melhor

| Antes | Depois |
|---|---|
| O aviso do usuário compartilhado aparece 8 vezes e não tem ação | Aparece 1 vez, e um botão abre as pendências com dono |
| Não sei quanto do acesso cada IA usa | O cartão diz "usou 2 de 2 ferramentas · 11 tabelas diferentes"; com a pergunta 6 aprovada, "11 de 40 tabelas que pode" |
| "Passou de uma regra" fica vermelho quando a porta barrou | A barrada é neutra; o vermelho é o caso aberto |
| Abro a ficha para saber se a IA entra pela porta ou por fora | O cartão diz "pela porta" ou "por fora" |

### 3.6 Fica para depois (o mapa)

As descobertas com "adotar ou bloquear", a nota de confiança, os terceiros, os sistemas em cartões, para onde vai o dado e quanto a IA custa em licença ([ROADMAP](../docs/ROADMAP.md), IA & Agentes). A licença fica fora por decisão sua.

---

## 4. Investigação → Raio-X

**A pergunta:** o que aconteceu? **Para quem:** o analista de segurança e o gerente de SAP.

### 4.1 Como está hoje (print `investigacao.jpg`)

| # | O que se vê | Controle hoje | De onde vem o dado |
|---|---|---|---|
| 1 | Título "Investigação: o que essa IA está fazendo?" e uma linha de explicação | Título | Fixo |
| 2 | **"Quem investigar"**: a lista de sujeitos (RXTIEZZI "Crítico", e PROVA-CURIOSA, PROVA-DENTRO, CLAUDE-CODE-TESTE, GAB, MVFALVES e PROVA-OBJETOS, todos "Alto"), com as contagens em cada linha. Abre sozinha no mais arriscado | `List` com selo | ICF `/sap/bc/zaig/investigacao/`, rota `quem`: `ZAIG_INV_TRAB`, `ZAIG_INV_EVID`, `ZAIG_CHAMADA`, `ZAIG_AGENTE` |
| 3 | **O cabeçalho do sujeito, em fundo vermelho:** nome, selo "Alto", tipo e dono, "Foto de 26/11 às 00:44 · cobre de 20/11 a 26/11", o botão "Atualizar a investigação" e **a frase:** "Está consultando dados do SAP pela porta MCP: 188 chamadas em 10 tabelas, lendo ou tentando ler tabelas de usuários e acessos, clientes e fornecedores e de mais 2 áreas; a porta barrou 138 chamadas." Mais "Entra no SAP com o usuário RXTIEZZI" | Bloco | OData V4 `zui_aig_invest_o4`: `Trabalhos` (`ZAIG_INV_TRAB`). O botão faz POST `atualizar` → `ZCL_AIG_INV_TEMA=>investigar`, que apaga e grava de novo `ZAIG_INV_TRAB` e `ZAIG_INV_EVID` |
| 4 | **4 números:** Chamadas **188** (52 fora do horário); Barradas **138**; Tabelas lidas **10** (6 sensíveis); Objetos tocados **0** | `GenericTile` | `Trabalhos` e `Evidencias` |
| 5 | **"O que pede atenção":** 4 cartões. "Uso acima do normal em 26/11"; "A porta barrou 138 chamadas", com **"P08 Senha… (43), P16 Teto… (24), P10…, P18…, P08…"**; "Leu ou tentou ler 6 tabelas sensíveis", com **"USR02 (…), LFA1 (…), BSEG (…), PA0008 (…) e KNA1"**; "52 chamadas fora do horário". Cada um tem "Por que importa" | Cartões com ícone e borda | `Trabalhos` com Origem = ALERTA; o "uso acima do normal" vem de `ZCL_AIG_INV_ANOMALIA` |
| 6 | "Os dias": o gráfico das chamadas por dia e a linha do tempo | `VizFrame` + lista | Rota `dias` |
| 7 | "No que trabalhou": os cartões dos temas | Cartões | `Trabalhos` |

**Os problemas que o print mostra:**
- **Códigos de regra e nomes de tabela dentro dos cartões**, no texto principal: "P08, P16, P10, P18", "USR02, LFA1, BSEG, PA0008, KNA1". (MEDIDA; RÉGUA)
- **7 de 8 sujeitos estão em "Alto"**, e o selo deixa de separar. A lista vem do trabalho do Investigador, e não do Caso por pontos, que já existe e foi calibrado na EF (limiar 10). (MEDIDA no print e no código)
- **O cabeçalho vermelho para quem foi barrado.** (MEDIDA; mesmo ponto das outras telas)
- **Os 4 números não dizem se é muito ou pouco para aquela IA.** O produto já calcula a média de 14 dias de cada sujeito no gatilho de uso anormal (`ZCL_AIG_INV_ANOMALIA`), mas a tela não mostra. (MEDIDA no código)
- **Os cartões não têm botão:** o analista lê e não tem o que fazer. A ação `fechar` do Caso (esperado, falso positivo, tratado, virou pendência, escalado) existe, foi provada e não aparece em tela nenhuma. (MEDIDA no código: `ZI_AIG_CASO`, ação `fechar`, parâmetro `ZA_AIG_FECHAR_CASO`)

### 4.2 Como vai ser

| # | Elemento | Como fica | Controle UI5 | De onde vem o dado | Tipo |
|---|---|---|---|---|---|
| 1 | Título | "Raio-X", com o subtítulo "O que aconteceu?" | Título | Fixo | [texto] |
| 2 | **"Quem investigar"** | A mesma lista, com o ponto de cor e uma palavra (Crítico, Alto, Médio, Normal). **O nível sai dos pontos do Caso**: só fica em Alto quem tem caso aberto acima do limiar | `List` + `ObjectStatus` | Rota `quem`, como hoje, mais `ZAIG_CASO` (pontos, gravidade, estado) por sujeito | [forma]; [novo]: a fonte do nível |
| 3 | **O cabeçalho do sujeito** | A mesma frase, que é a melhor das quatro telas. A cor segue a regra da Torre: neutro quando foi barrado, laranja ou vermelho pelo caso | Bloco | Como hoje | [fica] [forma] |
| 4 | **4 números com "o normal dela"** | Os mesmos 4. Acima de cada número, em cinza, o normal da própria IA: "normal: 12 por dia" | `GenericTile` + texto cinza | **A mesma média de 14 dias** que o gatilho de uso anormal já calcula (`ZCL_AIG_INV_ANOMALIA`), estendida de chamadas para barradas, tabelas e objetos | [novo] |
| 5 | **O caminho** | Uma linha de 4 nós com ícone: **pessoa → IA → o que a IA pediu (ferramenta e tabela) → dado sensível**. Só o nó que importa leva cor, e cada nó tem uma frase curta ("RXTIEZZI", "PROVA-CURIOSA", "leu o mestre de fornecedores", "conta bancária") | `HBox` de cartões pequenos com `Icon`. O `NetworkGraph` seria pesado para 4 nós | `ZAIG_CHAMADA`: os campos `HUMANO` e `USUARIO`, `AGENTE_ID`, `FERRAMENTA`, `ALVO` (a tabela) e `CATEGORIA` (o dado sensível), conferidos na definição da tabela. A porta grava a ferramenta e a tabela, e não a transação SAP | [novo] (dados que já existem) |
| 6 | **"O que pede atenção"** | Até 4 cartões iguais, cada um com ícone, frase de negócio e número ("Tentou ler senhas e credenciais 43 vezes"). **O código e a tabela vão para "Ver detalhe técnico"**, que abre embaixo. Cada cartão ganha dois botões: **"É esperado"** e **"Virar pendência"** | Cartão + `Panel` expansível + `Button` | `Trabalhos` (como hoje). Os botões chamam a ação `fechar` do Caso: "É esperado" com a classificação E e a nota; "Virar pendência" com a classificação P, o dono e o prazo, e a pendência nasce no save (provado em `ZCL_AIG_OBJ_PROVA3`) | [texto] [forma]; os botões usam a ação que já existe |
| 7 | Anterior e próximo | Botões para ir à próxima IA da lista sem voltar | `Button` | A lista | [forma] |
| 8 | "Os dias" e "No que trabalhou" | Como hoje. Recebem também a linha do tempo que sai da Torre | `VizFrame` + lista + cartões | Como hoje | [fica] |

### 4.3 O que entra

| Entra | Por quê | Fonte do motivo |
|---|---|---|
| **"O normal dela"** acima de cada número | "188 chamadas" não diz nada sozinho; "188, e o normal é 12" diz. É a **mesma média** que o gatilho usa, então a tela e o alerta falam a mesma conta | ROADMAP (Raio-X, "uso anormal medido contra o próprio normal"); REF (o estilo do Signavio) |
| **O caminho** pessoa → IA → pedido → dado | É a pergunta do analista: quem, por meio de quê, chegou a quê. Os 4 dados já estão gravados | REF (o caminho com o nó colorido); [análise](UX_ANALISE_DAS_TELAS.md), 7.4 |
| **Os botões "É esperado" e "Virar pendência"** | Hoje o analista lê e não fecha nada; o Caso tem a ação pronta e provada. O motivo de fechamento volta à regra como medida de alarme falso | EF dos oito objetos (CA07, CA08); ROADMAP (Raio-X, "fechamento em um clique") |
| **O nível pelos pontos do Caso** | 7 de 8 em "Alto" é o mesmo que nenhum. O caso por pontos foi decidido e calibrado | DEC [o Raio-X abre o caso por soma de pontos](../docs/decisoes/2026-11-25-o-raio-x-abre-o-caso-por-soma-de-pontos-numa-janela-de-24-ho.md) |

### 4.4 O que sai

| Sai | Por quê | Para onde vai |
|---|---|---|
| Os códigos de regra e os nomes de tabela no texto principal dos cartões | Zero código na tela | "Ver detalhe técnico", no próprio cartão: o analista técnico continua vendo |

### 4.5 O que passa a funcionar melhor

| Antes | Depois |
|---|---|
| 7 de 8 sujeitos em "Alto": não sei por onde começar | Só fica em Alto quem tem caso acima do limiar |
| "188 chamadas": não sei se é muito | "188, e o normal dela é 12 por dia" |
| Leio "USR02, LFA1, BSEG" e preciso saber SAP para entender | Leio "usuários e senhas, fornecedores, lançamentos"; o código fica a um clique |
| Leio o cartão e não tenho o que fazer | Fecho como esperado ou abro a pendência com dono e prazo, ali mesmo |
| Monto de cabeça quem usou qual IA para chegar a qual dado | Vejo o caminho em 4 nós |

### 4.6 Fica para depois (o mapa)

Juntar este app com o Raio-X antigo (o app Fiori elements) numa linha do tempo só, a linha do tempo da produção, o nome protegido no caso, "Pergunte ao Investigador" e mandar o caso à central de segurança ([ROADMAP](../docs/ROADMAP.md), Raio-X). O Investigador está parado (0 de 6 agentes funcionando) até a chave da IA ser cadastrada, que é um passo seu.

---

## 5. Do que depende

| # | Dependência | Quem faz | Situação em 26/11/2026 |
|---|---|---|---|
| D1 | **Publicar o serviço dos oito objetos** (`ZUI_AIG_OBJETOS_O4`) e provar o `$metadata` respondendo 200. Ele alimenta "Pedem você" (Torre e IA & Agentes), "Casos abertos", o nível do Raio-X e os botões de fechar | DEV | O SRVD `ZUI_AIG_OBJETOS` e o grupo `ZUI_AIG_OBJETOS_O4` existem no pacote ZAIG (`evi_798c9aa7…`). **A publicação não está confirmada** |
| D2 | **Liberar a reserva do Speed Up** sobre `ZCL_AIG_RG_API` e `ZCL_AIG_PORTA`: o Guardrails mexe na rota `catalogo` ("pede atenção" e os dois campos de texto) | DEV, com o Speed Up | Travada (itens 1, 4, 6 e 10 da [auditoria](../docs/AUDITORIA_DE_PRODUTO.md)) |
| D3 | **A calibração:** a P02 uma vez por IA por dia, e o nível do Raio-X pelos pontos do Caso | DEV | A EF dos objetos já tem os pontos (1, 3, 5, 10) e o limiar 10; falta a P02 |
| D4 | **O texto do catálogo:** uma frase para o usuário e uma técnica, e as L01 a L19 reescritas | DEV (os campos) e Funcional (o texto) | Feito em 26/11: o texto de [TEXTO_DAS_REGRAS.md](TEXTO_DAS_REGRAS.md) está na `ZAIG_RG_TXV2`, que só a V2 lê, e a `ZAIG_REGRA` não foi tocada (conferido no S/4, `evi_50472262…`). Falta o A2 na tela |
| D5 | A biblioteca de micrográficos (`sap.suite.ui.microchart`) no manifesto dos quatro apps | DEV | Padrão no S/4 2023; falta pôr no manifesto |
| D6 | O dado real: hoje o uso é só de prova | — | Os números do aceite são medidos nas IAs de prova da RIEVO. Para provar "Pedem você" e os botões de fechar, é preciso **uma rodada do atacante que abra casos**: hoje os 9 estão fechados |

A ordem que proponho para o DEV: **D1 → Raio-X → Torre → IA & Agentes → D2 → Guardrails.** O Raio-X vem primeiro porque é o único em que tudo o que é novo usa ações que já existem e foram provadas. O Guardrails vem por último porque depende da reserva.

## 6. Como eu aceito (por app, no S/4, com print)

| # | Critério | Como eu confiro |
|---|---|---|
| A1 | **Nada rico sai.** Todo gráfico, número com ícone e cartão do print de hoje continua na tela ou está na coluna "para onde vai" | Print antes e depois, lado a lado; é a C0 da régua, eliminatória |
| A2 | **Zero código no texto principal**: nenhum ID de regra, nome de tabela ou nome de função fora do detalhe técnico | Leio a tela inteira |
| A3 | **O vermelho só com caso crítico aberto.** Com tudo barrado e sem caso, nenhum vermelho | Rodo a IA de prova que é barrada e confiro a tela |
| A4 | **O número da tela bate com o S/4**: "Pedem você" = casos abertos + pendências abertas; "Casos abertos"; "Pedem atenção"; "usou N de M" | Leio `ZAIG_CASO`, `ZAIG_PEND`, `ZAIG_PERMIS` e `ZAIG_CHAMADA` pelo Speed Up e comparo |
| A5 | **Os botões gravam de verdade**: "É esperado" fecha o caso com E; "Virar pendência" cria a pendência com dono e prazo; o lote cria uma pendência por IA | Clico na tela e leio as tabelas depois |
| A6 | **Nenhuma rolagem dentro da página** e, no máximo, 5 blocos na primeira tela (1366 × 768) | Print |
| A7 | **A nota de UX na régua do Roadmap** é 8 ou mais em cada tela | A ficha C0 a C17, preenchida por mim e conferida pelo Roadmap |
| A8 | **Pronto para produto:** P1 a P9 do §9.2, sem nenhum "Bloqueia". Vale para a versão que vai para o merge | Leio o código e o S/4 e preencho o §9.2 |
| A9 | **Intuitivo:** a nota de intuição (I1 a I9, [INTUICAO_E_PRODUTO_DOS_APPS](INTUICAO_E_PRODUTO_DOS_APPS.md) §3) é 8 ou mais em cada tela | Meço no print da primeira tela |

## 7. O que só você responde

1. **Torre:** "Os casos" e "O que aconteceu" saem da Torre e passam a morar só no Raio-X?
2. **Guardrails:** o ID da regra (P01) fica pequeno e em cinza no fim do título, em vez de sumir?
3. **Guardrails:** a definição de "pede atenção" da seção 2.2 vale?
4. **IA & Agentes:** "Pedir os usuários técnicos" abre uma pendência por IA para o dono pedir ao Basis?
5. **Raio-X:** "o normal dela" é a média de 14 dias, a mesma do gatilho? A análise 1.4 falava em mediana de 7 dias; troquei para usar uma conta só.
6. **IA & Agentes:** o "pode" por tabela, lido da autorização SAP do usuário técnico (`S_TABU_DIS`, `S_TABU_NAM`), entra nesta versão (back end novo, complexidade média) ou fica para depois? Sem ele, o cartão mostra o pode por ferramenta e as tabelas usadas.
7. **Torre e Raio-X:** o caso passa a ser só o Caso novo (`ZAIG_CASO`), e o caso antigo do Raio-X (`ZAIG_RX_I_CASO`) vira um achado que soma pontos? É o que a decisão do caso por pontos diz. Na tela, hoje, "6 casos graves" vira "0 casos abertos", porque os 9 casos novos foram fechados nas provas.

## 8. A aprovação

Marque uma caixa por app. "Com ajuste" vira uma linha aqui, e eu mando ao DEV com a mudança.

| App | Aprovo | Aprovo com ajuste | Não aprovo | O ajuste |
|---|---|---|---|---|
| Torre de Controle | [x] 26/11/2026, Renato, no chat | [ ] | [ ] | constrói como V2 |
| Guardrails | [x] 26/11/2026, Renato, no chat | [ ] | [ ] | constrói como V2 |
| IA & Agentes | [x] 26/11/2026, Renato, no chat | [ ] | [ ] | constrói como V2 |
| Raio-X | [x] 26/11/2026, Renato, no chat | [ ] | [ ] | constrói como V2 |

**Aprovado para construir em 26/11/2026:** "segue com o plano e manda o DEV fazer... só é importante ir gerando versões". A V1 fica no ar, intacta. A V2 nasce ao lado, com tiles próprios na mesma página `ZAIG_GOVERNANCA`. A comparação V1 × V2 decide o que fica de cada uma, e o merge vem no fim ([a decisão](../docs/decisoes/2026-11-26-as-telas-mudam-por-versao-a-v1-fica-a-v2-nasce-ao-lado.md)).

**As respostas do §7 com que a V2 é construída** (as recomendadas; ajustam-se na comparação):

| # | Resposta |
|---|---|
| 1 | Sim: os casos e o que aconteceu moram só no Raio-X. A Torre mostra o número e leva para lá. |
| 2 | Sim: o ID fica pequeno e em cinza no fim do título. |
| 3 | Sim: vale a definição da 2.2. |
| 4 | Sim: uma pendência por IA. |
| 5 | Sim: a média de 14 dias, uma conta só. |
| 6 | Fica para depois. A V2 mostra o pode por ferramenta e as tabelas usadas. |
| 7 | Sim: o caso é só o `ZAIG_CASO`, e o caso antigo vira achado que soma pontos. |

Depois do OK de um app, eu escrevo a EF de tela dele (este documento mais os critérios A1 a A7 detalhados), e o DEV constrói. Eu confiro no S/4 e dou a nota.

## 9. A conferência da V2: a tela e o produto (refeita em 27/11/2026)

A primeira conferência (26/11) olhou só a tela, pelos prints. O Renato pediu para refazer: "garanta que está desenhado para ser um produto real". Esta conferência olha também o que faz a V2 rodar no SAP de um cliente, e não só no nosso laboratório. As fontes:
- a leitura do código da V2 (`tecnico/v2`), com arquivo e linha;
- o S/4 da RIEVO, pelo Speed Up: `TOBJ` (`evi_670429bd…`), `AGR_DEFINE` (`evi_cf6540b4…`) e `TADIR`;
- os prints de [docs/evidencias/2026-11-26-telas-v2](../docs/evidencias/2026-11-26-telas-v2/).

**O veredito:** a V2 acertou o desenho da tela, mas ainda não é produto. Ela é o protótipo navegável do to be, com dado real, e roda no S/4 da RIEVO. Ainda não instala nem aguenta o SAP de um cliente: o launchpad nasce de classe rodada à mão, o "ver" e o "mudar" usam uma autorização genérica, a conta é feita no navegador e o texto é fixo em português.

### 9.1 A tela (a régua de UX, C0 a C17)

| App | Nota da tela | O que ainda pesa na tela |
|---|---|---|
| Raio-X | 9,0 | "Os dias" é uma parede de texto, e a descrição crua do SAP ("utilização parte do núcleo", "universal Journal Entry Line Items") aparece no meio da frase. O ajuste de 27/11 trocou só "O caminho" e "Dados lidos" |
| Torre de Controle | 9,0 | — |
| IA & Agentes | 8,5 | O aviso do usuário compartilhado cita "(as IAs de prova e o Investigador)", frase do laboratório |
| Guardrails | 8,5 | O parâmetro da P02 é um campo de texto livre "B,S", com a legenda "B = sistema…": no produto, são três caixas de marcar com o nome. O efeito diz "vira um risco no Painel", e o nome agora é caso, na Torre |

### 9.2 O produto (a régua nova, P1 a P9)

| # | O que um produto real exige | Hoje na V2 | Veredito | Torre de Controle | Guardrails | IA & Agentes | Raio-X |
|---|---|---|---|---|---|---|---|
| P1 | **Quem pode o quê.** Um objeto de autorização próprio, com ver, analisar e fechar caso, criar pendência e configurar regra separados, e três papéis modelo (quem olha, quem investiga, quem configura) | Não há objeto `ZAIG*` (`TOBJ` vazio). Ver usa o `S_ADMI_FCD` AUDD e mudar usa o AUDA, que é a administração do registro de auditoria do SAP. Para fechar um caso, o analista precisaria de poder sobre o Security Audit Log: nenhum time de segurança dá isso. Há um papel só, o `ZAIG_GOVERNANCA` **Depois:** 27/11, pelo SAP GUI com o OK do Renato: o objeto `ZAIG_GOV` (campo `ZAIG_ACAO`: VER, CASO, PEND e CONF) e os papéis `ZAIG_GOV_OLHA`, `_INVESTIGA` e `_CONFIGURA`, sem usuário (`evi_31bf2338…`, `evi_1270be88…`, `evi_7d8c651c…`). As rotas conferem o `ZAIG_GOV` primeiro e aceitam o `S_ADMI_FCD` de antes como transição. A PEND nas ações do RAP também entrou (`ZBP_AIG_PEND`, `evi_238a5d2c…`). Falta: atribuir os papéis (decisão do Renato) e tirar a transição depois. | Lacuna (em transição) | Lacuna | Lacuna | Lacuna | Lacuna |
| P2 | **Instala por transporte.** Catálogo, página, tile e papel pelo conteúdo padrão do launchpad, numa ordem; a configuração (os textos das regras) como customizing que viaja | O tile nasce de classes de console (`ZCL_AIG_FLP_V2`, `ZCL_AIG_FLP_GR2`) que gravam direto nas tabelas `/UI2/*`. O texto das regras entra por programa (`ZCL_AIG_RG_TXV2`) numa tabela de dados que não viaja | **Bloqueia** | Bloqueia | Bloqueia | Bloqueia | Bloqueia |
| P3 | **Aguenta o volume de um cliente.** 50 IAs, 1 milhão de chamadas por mês e 2 anos de histórico: a conta é feita no banco (CDS, `GROUP BY`), e todo `SELECT` tem período | A Torre pede até 200 mil linhas de KPI e 5.000 casos e soma no navegador (`torre/Main.controller.js:131`). A IA & Agentes traz as chamadas de 7 dias linha a linha e as percorre de novo para cada IA (`zcl_aig_ia2:57,87`). O Guardrails lê os achados sem período **Depois:** 27/11 (item 3): a conta é feita no banco, por CDS com período (`ZI_AIG_V2_KPI_DIA`, `_HORA`), `evi_1b11cb75…`. A Torre não pede mais 200 mil linhas. Sobram `Agentes` e `Pendencia` abertas com `$top=5000` no navegador: são listas, não somas. | OK | OK | OK | OK | OK |
| P4 | **Um número, uma conta.** "Casos abertos", o KPI do dia, a categoria sensível e o uso anormal saem de um lugar só, e as quatro telas leem dele | "Casos abertos" é contado em três lugares. A Torre tem uma lista própria de tabelas sensíveis no JavaScript, quando ela já existe na `ZAIG_CATEG`. O "normal dela" reescreve a conta da `ZCL_AIG_INV_ANOMALIA` **Depois:** 27/11: "casos abertos" mora só na `ZI_AIG_V2_CASO_ABERTO`; a lista de tabelas sensíveis saiu do JavaScript (`ZAIG_CATEG`); o normal usa a janela da `ZCL_AIG_INV_ANOMALIA`. Sobra, de propósito até o merge, o texto das regras em duas tabelas (Guardrails). | Lacuna (só o texto das regras, até o merge) | OK | Lacuna | OK | OK |
| P5 | **Fala a língua do usuário.** Português e inglês, com todo texto no i18n ou numa classe de mensagens; a descrição de tabela no idioma do logon; o texto das regras com chave de idioma | A Torre tem 3 chaves de i18n, e há mais de 300 textos fixos nos controllers e no ABAP. A `ZAIG_RG_TXV2` não tem idioma **Depois:** 27/11 (item 7): as quatro telas em pt e en (Torre 159 chaves, Raio-X 374, IA & Agentes 458, Guardrails 293), com número e data pelo formatador do idioma. As frases do ABAP passam pela `ZCL_AIG_TXT`, em pt e en pelo `sy-langu` (`evi_e6634535…`). As sobras saíram no mesmo dia: a IA & Agentes compara código, e os textos do Guardrails passam pelo formatador do idioma. Falta só o texto das regras com idioma (`ZAIG_REGRA_T`), preso no Speed Up. | Lacuna | OK | Lacuna | OK | OK |
| P6 | **Dia 1 e erro.** Num cliente recém-instalado, sem IA e sem histórico, cada tela explica e guia: "Conecte a primeira IA", "Ative o modelo Essencial". Se o serviço cai, a tela diz "não consegui ler", nunca zero | Nenhum `IllustratedMessage` nas quatro telas. Rota caída vira zero, "Normal" ou "0 pedem atenção": a tela mente que está tudo bem **Depois:** 27/11 (item 1): o "Não consegui ler" com "Tentar de novo", o "—" no lugar do zero e o estado vazio do dia 1 estão no ar nas quatro telas. Falta conferir na tela, o que espera o login; o Guardrails foi conferido só no teste local. | Lacuna | Lacuna | Lacuna | Lacuna | Lacuna |
| P7 | **Sem o laboratório no código.** Nenhum RXTIEZZI, "o Renato", "laboratório" ou IA de prova no código e no i18n | Está no aviso da IA & Agentes (`:278`), no i18n ("Quem faz: o Renato"), no Raio-X ("falha do laboratório") e na prova da `ZCL_AIG_RX2` **Depois:** 27/11 (item 5): saíram o "Quem faz: o Renato", a IA fixa da simulação, o "falha do laboratório" e o sujeito fixo da classe. A busca por RXTIEZZI, Renato, laboratório e PROVA- no código das quatro telas só acha comentário. As classes de prova e o OPA ficam, porque são teste. | OK | OK | OK | OK | OK |
| P8 | **O ciclo fecha na tela.** Caso → análise → classificação (esperado, falso positivo, tratado, pendência, escalar) → pendência → evidência → validar. Toda escrita passa pelo objeto de negócio (RAP), com quem e quando, sem duplicar | O caso fecha só com E e P; F, T e S não têm botão. Validar e reprovar a evidência não tem tela. "Pedir os usuários técnicos" grava direto na `ZAIG_PEND`, sem bloqueio, e dois cliques podem duplicar **Depois:** 27/11 (item 4): o Raio-X fecha com F, T e S (S é escalar, como no motor), sempre com motivo. A evidência da pendência se valida ou reprova na Torre, e o motor recusa quem a coletou. "Pedir os usuários técnicos" passa pela ação do RAP, trava a IA e não duplica (o defeito era a origem com 15 letras num campo de 1): 7 pendências, 0 duplicadas, `evi_5c99a212…`. Falta: só a evidência de pendência pede uma pessoa (veja abaixo). | Lacuna | Lacuna | OK | OK | OK |
| P9 | **Testado.** ABAP Unit nas classes novas e OPA nas quatro telas, com o caso vazio e o caso de erro | Não há ABAP Unit na `ZCL_AIG_RX2`, na `ZCL_AIG_IA2` e na `ZCL_AIG_RG2`. Torre e Guardrails não têm OPA. Raio-X e IA & Agentes têm 2 cenários cada, só com o caminho feliz | Lacuna | Lacuna | Lacuna | Lacuna | Lacuna |
| P10 | **Funciona de verdade.** O que a tela mostra roda de fato no SAP. Nenhum bloco é só desenho, e o que está parado diz por quê | A aba "Nossos agentes" mostra 6 agentes e uma fila, mas nenhum agente executou: a `ZAIG_AG_EXEC` tem 0 linhas e a `ZAIG_AG_CHAVE` tem 0, sem conta de IA (`evi_637aca5d…`, `evi_c1f5c103…`). O job `ZAIG_AG_MOTOR` roda a cada 5 minutos sem fazer nada, e a fila tem 135 pedidos parados. Cinco dos seis agentes não têm código (`evi_58b77b2c…`). Quando houver execução, o agente vai rodar no usuário de quem escalonou o job, hoje uma pessoa, que é a P02 | **Bloqueia** (só na IA & Agentes) | OK | OK | Bloqueia | OK |

**A evidência que pede uma pessoa** (27/11): das 51 evidências do S/4 (`evi_8aba4cd0…`), só as 11 de pendência fechada (`PENDENCIA`) são prova feita por uma pessoa e pedem quem valide. As 19 fotos do caso e as 7 da limpeza diária são coletadas pelo próprio sistema. Elas não entram em "Pedem você" (a `v2/pedem` traz só as 11, `evi_6f0d3b52…`). A lista de todas as evidências, com a marca do que o sistema coletou, é do app Evidências ("Consigo provar?", do catálogo), que está no radar e não entra nas quatro telas. Senão, a fila de quem decide enche de item que ninguém precisa olhar.

**O P10 nasceu em 27/11**, da pergunta do Renato: "estamos implementando coisa porque é bonita, mas nem funciona?". Para a aba de agentes, a resposta é sim. Ela tem duas saídas:
- ligar o Investigador de verdade: a conta de IA, que é passo do Renato, e um usuário técnico próprio para o agente;
- ou a aba mostra só o que existe, com "Parado: falta a conta de IA", e os cinco agentes sem código saem da tela até existirem.

**Por app:** cada célula diz se o critério bloqueia aquele app. Em 27/11, depois dos itens 1 e 3, a Torre e o Raio-X têm 3 bloqueios (P1, P2 e P5), e o Guardrails e a IA & Agentes têm 2 (P1 e P2).

**A nota de produto:** Torre 5,5 (era 4) · Raio-X 6 (era 5) · IA & Agentes 6,5 (era 5) · Guardrails 6,5 (era 5), em 27/11, depois do zero falso e da conta no banco. É a nota de "instala e roda num cliente", e não a da tela. A Torre fica abaixo das outras por fazer a conta no navegador e quase não ter i18n.

### 9.3 O que fica para o radar, fora da V2

- **O aviso fora da tela:** o caso crítico que abre às 3h da manhã precisa chegar a alguém (e-mail ou Teams), e não esperar que alguém abra o app.
- **Vários sistemas:** decidido em 27/11. É uma instalação por sistema, que sobe por request (veja o 9.5).
- **A visão central dos ambientes:** o Renato quer, mas como um monitor próprio, um app novo, e não dentro das quatro telas. [A ESCLARECER: o desenho do monitor de ambientes (onde ele roda, como lê os sistemas e o que mostra), em discussão desde 27/11.]

### 9.5 Como o produto sobe e como a configuração viaja

[A decisão de 27/11](../docs/decisoes/2026-11-27-o-produto-se-instala-em-cada-sistema-e-sobe-por-request-como.md) é que o produto se instala em cada sistema (DEV, QAS e PRD) e sobe por request, como todo o SAP: o código por request de workbench e a configuração por request de customizing. Ajustar direto no ambiente continua possível. A visão central dos três sistemas fica num monitor próprio, em discussão (9.3).

**As três camadas do dado** (a classificação é minha, e as tabelas são as de [tecnico/dados](../tecnico/dados/README.md)):

| Camada | O que é | As tabelas | Como viaja |
|---|---|---|---|
| **De fábrica** | O que o produto traz pronto e o cliente não muda: o catálogo de regras e o texto delas, os modelos, as funções de IA, as ferramentas, as categorias padrão, os controles, as normas e os riscos | `ZAIG_REGRA`, a tabela de texto das regras com idioma, `ZAIG_RG_PAR` (a definição do parâmetro), `ZAIG_RG_MODELO`, `ZAIG_MODELO_RG`, `ZAIG_RG_DEPARA`, `ZAIG_FERRAM`, `ZAIG_CONTROLE`, `ZAIG_CTRL_NORMA`, `ZAIG_CTRL_REGRA`, `ZAIG_RISCOS`, `ZAIG_RISCO_CTRL`. **Mistas:** `ZAIG_FUNCAO`, `ZAIG_CATEG` e `ZAIG_CAT_CRIT` têm a linha de fábrica e a que o cliente cria na mesma tabela (a `ZAIG_FUNCAO` já tem o campo `FABRICA`) | Junto do produto, na request de workbench da instalação (classe de entrega S). Uma versão nova do produto traz o conteúdo novo. As mistas ficam em classe E: a linha de fábrica vai com o produto e não se muda, e a do cliente vai na request de customizing, numa faixa de chave reservada a ele, como o SAP faz com o namespace do cliente |
| **Configuração do cliente** | O que o cliente decide: a regra ligada ou não, o efeito, os parâmetros, o modelo ativo, a categoria e a função que ele cria, os perfis de acesso, o modo do bloqueio, o limiar e a retenção, a configuração do Raio-X | `ZAIG_RG_EST` (com o valor do parâmetro), `ZAIG_RG_EMP`, `ZAIG_RG_NBLOQ`, `ZAIG_CAT_EXC`, `ZAIG_PERFIL`, `ZAIG_PERMIS`, `ZAIG_PERF_FUN`, `ZAIG_CONFIG`, `ZAIG_RX_CFG` e `ZAIG_AG_CAD` (os agentes do produto: ligado, agenda, modelo e teto; o atacante recusa rodar no PRD pela própria trava) | Na request de customizing, que a tela grava (veja abaixo). O cliente configura no DEV e sobe para o QAS e o PRD |
| **Dado do sistema** | O que é de cada ambiente e nunca viaja: as IAs conectadas àquele sistema e a chave delas, as exceções (cada uma com IA e validade), o registro das chamadas, os achados, os casos, as pendências, as evidências e a licença | `ZAIG_AGENTE`, `ZAIG_AG_CHAVE`, `ZAIG_RG_EXC`, `ZAIG_RX_EXC`, `ZAIG_CHAMADA` e afins, `ZAIG_CASO`, `ZAIG_PEND`, `ZAIG_EVID`, `ZAIG_LICENCA`, e o que o sistema grava ao rodar: `ZAIG_RG_BLOQ`, `ZAIG_RG_RISCO`, `ZAIG_RG_LOG`, `ZAIG_RX_ACESSO`, `ZAIG_RX_AVISO`, `ZAIG_RX_PERFIL`, `ZAIG_MON_ATIV`, `ZAIG_CAT_CACHE` e os rascunhos `*_D` | Não viaja. Cada sistema tem o seu |

**Quando a pessoa muda uma configuração na tela,** o app segue o que o mandante permite (a `SCC4`), como faz o SAP standard:

| O mandante | O que a tela faz ao gravar |
|---|---|
| Mudança com gravação automática (o DEV, normalmente) | Abre o diálogo da request, como no tile do Fiori: **criar uma request nova** (com a descrição sugerida, por exemplo "AI Governance: P02 em Barrar") ou **incluir numa existente** do usuário. Só grava depois de escolher a request |
| Mudança sem gravação automática | Grava direto no ambiente e avisa: "Gravado só neste sistema, sem request". O registro de quem mudou continua (`ZAIG_RG_LOG`) |
| Mudança não permitida (o PRD, normalmente) | A tela fica só de leitura nesses campos e diz: "Este sistema não aceita mudança de configuração. Ajuste no DEV e suba por request." |

**A conferência do desenho do DEV (27/11, `tecnico/v2/README.md`, "O item 6"):**
- **Aceito:** a `ZCL_AIG_CUST` num lugar só (o modo pela `T000`, as requests do usuário, a nova e o registro na `E071K` antes do commit). Aceito também o mesmo diálogo nas três telas, a CTS clássica em vez da Business Configuration (as telas são freestyle) e a tabela de texto nova com idioma, em vez de mudar a chave da `ZAIG_RG_TXV2`. Aceito a instalação pelas transações standard do launchpad e pela `SJOBREPO`, e a ordem de (a) a (f).
- **Decidido nas divergências:**
  - a `ZAIG_RG_PAR` é de fábrica;
  - a `ZAIG_AG_CAD` é configuração e fica em C, porque guarda como o cliente quer os agentes do produto;
  - as tabelas que faltavam são dado;
  - a `ZAIG_FUNCAO`, a `ZAIG_CATEG` e a `ZAIG_CAT_CRIT` são mistas, em classe E.
- **O que faltava no desenho:**
  - quem não tem autorização de transporte (`S_TRANSPRT`) vê no diálogo "Você não pode criar request: peça ao Basis", em vez de um erro;
  - o diálogo só abre para quem pode configurar.
- **A conferência das etapas (a) e (b) (27/11):**
  - O modo sem request (LIVRE) está provado no 250, com "Gravado só neste sistema, sem request." (`evi_61b35c21…`).
  - O diálogo e o modo fechado estão provados no teste local.
  - O diálogo fica no Guardrails e na IA & Agentes. O Raio-X não grava configuração.
  - **Duas correções:**
    1. **A chave vai para a request antes de gravar, e não depois.** Hoje, se a request falha, a mudança já está gravada e fica fora da request: o DEV e o PRD passam a divergir sem ninguém saber. Registrar a chave primeiro não toca a API da V1. Se a gravação falhar depois, a request só leva uma chave sem mudança, o que não faz mal.
    2. **O "ativo" do modelo sai da `ZAIG_RG_MODELO`**, que é de fábrica, e vai para uma tabela de configuração. A tabela de fábrica não guarda decisão do cliente.
- **A conferência da etapa (c) e das duas correções (27/11):**
  - **O que confere:**
    - as 28 tabelas estão na `DD02L` com a classe do desenho (`evi_dfd25eed…`);
    - o "ativo" está na `ZAIG_MODELO_EST`, em C;
    - a chave vai para a request antes de gravar.
  - **O que segue aberto:**
    - o defeito d03, "o modelo não liga a regra sem linha de estado", agora é prioridade, porque é o dia 1 do cliente;
    - a `TRESC` das tabelas mistas;
    - a diferença entre a `ZCL_AIG_RG_API` do repositório e a do S/4, que a fonte única não aceita.
- **Resolvido no mesmo dia:**
  - a `ZCL_AIG_RG_API` é a mesma no repositório e no S/4, e o motor de regras por código (A014) passou a ativar (`evi_b02a64ca…`; atacante 24/24, `evi_26ab4981…`);
  - o d03 está corrigido: ativar o modelo cria a linha de estado que falta, já na request (`evi_e7d58b51…`).
- **A faixa do cliente nas tabelas mistas:**
  - na `ZAIG_FUNCAO` e na `ZAIG_CATEG`, o ID que o cliente cria começa com Z, e a `TRESC` reserva "Z*";
  - a `ZAIG_CAT_CRIT` não aceita prefixo na chave. O critério do cliente vai para uma tabela própria, a `ZAIG_CAT_CRIT_C`, em C, e a `ZAIG_CAT_CRIT` volta a ser só de fábrica. Quando os dois têm a mesma chave, vale a do cliente;
  - a entrada na `TRESC` se faz no SAP GUI, junto com o P1 e o launchpad.
- **O SAP GUI liberado (27/11):** o Renato respondeu "Sim, libera" à pergunta "Libero o SAP GUI para o DEV fazer autorização, faixa do cliente e launchpad?". Entram o P1 (o domínio, o objeto e os 3 papéis), a `TRESC` e o launchpad pelo caminho padrão. Ficam de fora atribuir papel a usuário e mudar a `SCC4` do 250.

**Vale para as quatro telas:** o Guardrails (ligar, efeito, parâmetros, modelos), a IA & Agentes (os perfis de acesso e a configuração) e o Raio-X (a configuração). Os casos, as pendências, as evidências e as exceções são dado do sistema e gravam sem request.

**O aceite (entra no P2):**
- no DEV, mudar o efeito de uma regra pede a request e grava a chave da linha nela, o que se confere na `E071K`;
- a request, transportada para o QAS, leva a mudança;
- no mandante fechado, o campo fica só de leitura, com a frase;
- a instalação limpa num mandante novo (o produto e o conteúdo de fábrica, por request) sobe sem rodar nenhuma classe à mão.

### 9.4 A ordem para virar produto

A ordem vale para a V2, que é a versão que segue. A V1 não muda.

1. **P6, o zero falso:** "não consegui ler" e o estado vazio que guia, nas quatro telas. Vem primeiro porque é o defeito que engana.
2. **P1, a autorização:** o objeto `ZAIG_GOV`, a verificação em cada rota e ação, e os três papéis modelo.
3. **P3 e P4, a conta no banco e num lugar só:** uma camada CDS para casos abertos, o KPI do dia, a categoria e o uso anormal, com período. A Torre deixa de somar no navegador.
4. **P8, o ciclo:** as classificações F, T e S no Raio-X, a tela da evidência, e "Pedir os usuários técnicos" pelo RAP, com chave única.
5. **P7, o laboratório fora do código.**
6. **P2, a instalação e a request:** o launchpad e os papéis pelo conteúdo padrão e por transporte; as três camadas do 9.5; a tela que grava a configuração na request, nova ou existente, conforme a `SCC4`; a `ZAIG_RG_TXV2` como conteúdo de fábrica com idioma.
7. **P5, o idioma:** português e inglês.
8. **P9, os testes:** ABAP Unit e OPA, com o caso vazio e o de erro.

Os ajustes de tela do 9.1 vão junto do item 1.

**O que ainda falta da conferência de tela:** o A5 (os botões gravam). Ele espera o login no Chrome e usa os 3 casos abertos.

---

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | A primeira versão: as quatro telas elemento por elemento (como está, com a fonte do dado; como vai ser, com a fonte e o controle UI5), o que entra e o que sai com o motivo e a origem, o que passa a funcionar melhor, as dependências, o aceite, as cinco perguntas e a caixa de aprovação por app |
| 1.1 | 26/11/2026 | Aprovado para construir como V2 ao lado da V1; as respostas do §7 com que a V2 é feita |
| 1.2 | 26/11/2026 | A conferência da V2 pelos prints: a nota de cada app e os ajustes que vão ao DEV; o A5 espera o login |
| 1.3 | 26/11/2026 | Os 8 ajustes da V2 conferidos; as notas sobem para 9,0, 9,0, 8,5 e 8,5 |
| 2.0 | 27/11/2026 | A conferência refeita com o olhar de produto: a régua P1 a P9, a nota de produto ao lado da nota de tela, a ordem para virar produto e o critério A8 |
| 2.1 | 27/11/2026 | A régua P1 a P9 com o veredito por app |
| 2.2 | 27/11/2026 | O 9.5: uma instalação por sistema, que sobe por request; as três camadas do dado; a tela grava a configuração na request, nova ou existente, conforme o mandante |
| 2.3 | 27/11/2026 | A visão central dos ambientes deixa de ser "não" e vira um monitor próprio, em discussão |
| 2.4 | 27/11/2026 | Os itens 1 (P6) e 3 (P3 e P4) conferidos: a conta no banco, um lugar só para os casos abertos; a nota de produto sobe |
| 2.5 | 27/11/2026 | O item 4 (P8) conferido; S é escalar; só a evidência de pendência pede validação de uma pessoa |
| 2.6 | 27/11/2026 | O item 5 (P7) conferido; a lista de evidências é do app Evidências, no radar |
| 2.7 | 27/11/2026 | O desenho do item 6 conferido: as camadas com a classe de entrega, as tabelas mistas em E, a `ZAIG_AG_CAD` como configuração e a autorização de transporte no diálogo |
| 2.8 | 27/11/2026 | As etapas (a) e (b) do item 6 conferidas; a chave na request antes de gravar; o ativo do modelo fora da tabela de fábrica |
| 2.9 | 27/11/2026 | O critério A9, a intuição de 8 ou mais |
| 2.10 | 27/11/2026 | A etapa (c) do item 6 conferida; o d03 vira prioridade; a RG_API do repositório tem de ser igual à do S/4 |
| 2.11 | 27/11/2026 | RG_API e d03 resolvidos; a faixa do cliente nas tabelas mistas (Z e a ZAIG_CAT_CRIT_C) |
| 2.12 | 27/11/2026 | O SAP GUI liberado para o P1, a TRESC e o launchpad |
| 2.13 | 27/11/2026 | O P1 conferido: o objeto ZAIG_GOV e os três papéis no S/4, em transição; deixa de bloquear |
| 2.14 | 27/11/2026 | O item 7 (o idioma) e a PEND no RAP conferidos; o P5 deixa de bloquear |
| 2.15 | 27/11/2026 | As sobras do idioma feitas; a IA & Agentes com P5 OK |
| 2.16 | 27/11/2026 | O P10, funciona de verdade: a aba de agentes não tem nenhuma execução |

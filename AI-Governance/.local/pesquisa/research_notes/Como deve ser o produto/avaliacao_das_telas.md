# Avaliação das telas atuais do AI Governance for SAP: valor, dor e complexidade a tirar (sem cortar valor)

Avaliação feita em 26/11/2026 sobre o que existe hoje no launchpad do S/4 da RIEVO (QAS): os prints de `docs/evidencias/2026-11-25-*`, os dois prints que o dono mandou (o assistente "Criar uma regra" e a lista de regras) e o código UI5 de `tecnico/` (views XML, controllers e i18n). A régua do dono: **"o cliente não pede menos, pede menos complexidade; cortar só o que não gera valor"**. Por isso cada recomendação abaixo diz para onde vai cada coisa (fica na superfície, vai a um clique, junta com outra), e quase nada é cortado.

Legenda das fontes: **[GUIA]** diretriz oficial (NN/g, SAP Fiori); **[PESQUISA]** estudo; **[FORNECEDOR]** dado de quem vende; **[EVIDÊNCIA]** print ou código do próprio produto; **[CONTAGEM]** contagem minha, feita no print ou no código (pode variar com os dados do dia); **[MEDIDA DA REVISORA, S/4]** medida da revisora funcional no S/4 e no XML, em [UX_ANALISE_DAS_TELAS.md](<../../../../funcional/UX_ANALISE_DAS_TELAS.md>) (versão 1.1, preliminar).

Cada recomendação é marcada pelo tipo de correção, porque a revisora mostrou que parte da poluição não é de tela: **[LAYOUT]** muda a tela (o que fica na superfície, o que vai a um clique, a cor, o agrupamento); **[CONTEÚDO]** muda o texto que vem do dado (o catálogo `ZAIG_REGRA`, as frases do Raio-X), sem tocar na tela; **[CALIBRAÇÃO]** muda o motor (pontos, limiar, quando um caso abre), e nenhum layout resolve.

**Duas contagens, a mesma conclusão.** A minha contagem olhou a view principal de cada app e os prints; a da revisora somou todas as views de cada app. Onde diferem, vale a dela para o total do app: IAs e agentes tem **46 botões, 26 campos e 19 diálogos** em 6 views (eu contei 30 botões só na `Main.view.xml`); Regras tem **39 cartões de cerca de 10 informações** (eu estimei ~40 × 12, contando o ID e o estado como partes). O score de limpeza dela (0 a 10): Investigação 7, Raio-X 6, Painel 5, Monitor 4, Central de Agentes 4, Regras 3, IAs e agentes 3; o conjunto 4,6 [MEDIDA DA REVISORA, S/4]. As páginas do SAP Design System recusaram a leitura direta (HTTP 403) nesta sessão; o texto delas vem do resumo da busca e está marcado "(secundário)".

Princípios usados (cada um com a fonte, para não repetir em cada tela):

| Sigla | Princípio | Fonte |
|---|---|---|
| H1 | Visibilidade do estado do sistema | [NN/g, 10 heurísticas](https://www.nngroup.com/articles/ten-usability-heuristics/) |
| H4 | Consistência e padrões: "o usuário não deveria ter de se perguntar se palavras, situações ou ações diferentes significam a mesma coisa" | [NN/g, 10 heurísticas](https://www.nngroup.com/articles/ten-usability-heuristics/) |
| H6 | Reconhecer em vez de lembrar: "minimizar a carga de memória tornando visíveis elementos, ações e opções" | [NN/g, 10 heurísticas](https://www.nngroup.com/articles/ten-usability-heuristics/) |
| H8 | Design estético e minimalista: "a interface não deve conter informação irrelevante ou raramente necessária" | [NN/g, 10 heurísticas](https://www.nngroup.com/articles/ten-usability-heuristics/) |
| CL | Carga cognitiva: a carga extrínseca (o que gasta atenção sem ajudar a entender) se corta; a desordem visual é a primeira dica | [NN/g, Minimize Cognitive Load](https://www.nngroup.com/articles/minimize-cognitive-load/) |
| MT | Memória de trabalho de cerca de 4 blocos | [Cowan 2001](https://memory.psych.missouri.edu/assets/doc/articles/2001/cowan-bbs-2001.pdf) [PESQUISA] |
| PD | Revelação progressiva: o avançado ou raro vai para uma camada secundária; fica mais fácil e menos propenso a erro; o acesso ao avançado deve ser visível | [NN/g, Progressive Disclosure](https://www.nngroup.com/articles/progressive-disclosure/) |
| VH | Hierarquia visual: o layout conduz o olho na ordem de importância por escala, contraste/cor e agrupamento; não depender só da cor | [NN/g, Visual Hierarchy](https://www.nngroup.com/articles/visual-hierarchy-ux-definition/) |
| FP | Padrão F: as primeiras linhas recebem mais olhar; pôr o essencial no começo de títulos e itens; sem pistas fortes, o leitor pula blocos inteiros | [NN/g, F-Shaped Pattern](https://www.nngroup.com/articles/f-shaped-pattern-reading-web-content/) |
| IS | Faro da informação: a estimativa do usuário do valor de um destino a partir do rótulo que ele vê | [NN/g, Information Scent](https://www.nngroup.com/articles/information-scent/) |
| CA | Cartão: curto, um ponto de entrada para o detalhe, não o detalhe inteiro; a borda agrupa o conteúdo | [NN/g, Cards](https://www.nngroup.com/articles/cards-component/); SAP Fiori: o cartão como entrada, "prévia da informação mais pertinente" (secundário) [SAP, Cards](https://www.sap.com/design-system/fiori-design-web/v1-142/ui-elements/cards/usage) |
| OVP | Na página de visão geral, "cada cartão deve trazer valor e não repetir informação de outro cartão"; conteúdo focado no dado mais importante da tarefa (secundário) | [SAP, Overview Page Card](https://www.sap.com/design-system/fiori-design-web/v1-96/page-types/floorplans/overview-page-ovp/overview-page-card/usage) |
| SC | Cor semântica (positivo, crítico, negativo, informação) só quando transmite o estado para o qual foi definida; nunca como decoração; sempre com texto (secundário) | [SAP, Using Semantic Colors](https://www.sap.com/design-system/fiori-design-web/v1-139/foundations/best-practices/ui-elements/how-to-use-semantic-colors) |
| FB | Barra de filtros: só um subconjunto visível, o resto em "Adaptar filtros"; variantes escondem o que raramente muda | [SAP, Filter Bar](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/filter-bar/usage) |
| OP | Página de objeto com cabeçalho dinâmico; "key information" no cabeçalho para os indicadores essenciais; seções para o resto (secundário) | [SAP, Object Page](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page/usage); [SAP, Page Header](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/page-layouts/page-header/usage) |
| WZ | Assistente: para criar objeto ou tarefa longa/pouco familiar; de 3 a 8 passos; modal quando ligado à página de origem; passo opcional marcado como opcional (secundário) | [SAP, Wizard](https://www.sap.com/design-system/fiori-design-web/v1-142/ui-elements/wizard/usage) |
| TG | O interruptor aplica na hora, sem "Gravar"; não misturar controles de efeito imediato com os que pedem botão de comando | [NN/g, Toggle Switch](https://www.nngroup.com/articles/toggle-switch-guidelines/) |
| DB | Painel = a informação mais importante numa tela só, vista num relance; 4 a 6 indicadores no topo é recomendação de praticante | [InformationWeek sobre Stephen Few](https://www.informationweek.com/government/dashboard-confusion-2) [PESQUISA, secundária]; [Domo](https://www.domo.com/learn/article/dashboard-design-examples-best-practices) [FORNECEDOR] |
| AF | Aviso frequente e sem consequência ensina a ignorar (o aviso do Chrome atravessado 70,2% das vezes) | [USENIX, Akhawe & Felt 2013](https://www.usenix.org/conference/usenixsecurity13/technical-sessions/presentation/akhawe) [PESQUISA] |
| 113 | Fiori: 1 usuário, 1 cenário, 3 telas (versão antiga da diretriz) | [SAP Help](https://help.sap.com/saphelp_fiorierpx1_100/helpdata/en/2c/2c7252752e9f11e10000000a441470/content.htm) |

---

## Tela 0. O launchpad: o grupo "Governança de IA"

### Takeaway
O ponto de entrada já está certo no essencial: três blocos, um título que diz por onde começar ("Comece pelo Painel: três perguntas sobre a IA no SAP"), e cada bloco com uma pergunta como subtítulo. O que falta é que a pergunta caiba no bloco e que a quarta app que existe (Regras) não fique escondida.

### Cited Findings
- [EVIDÊNCIA] O grupo mostra três blocos: Painel ("Está tudo bem? Núm..."), IAs e agentes ("As IAs conectadas a..."), Investigação ("O que cada IA está f..."); os subtítulos aparecem cortados com reticências — [print do launchpad](<../../../../docs/evidencias/2026-11-25-ias-e-agentes/14-launchpad-tile.jpg>)
- [EVIDÊNCIA] O app Regras existe e é usado pelo dono (os dois prints dele), mas não aparece entre os três blocos do grupo no print mais recente; no print anterior o bloco do meio era "Regras e agentes" — [roteiro-1-launchpad](<../../../../docs/evidencias/2026-11-25-tres-apps/roteiro-1-launchpad.jpg>)
- [GUIA] Faro da informação: o rótulo é o que o usuário usa para estimar o valor do destino — [NN/g, IS](https://www.nngroup.com/articles/information-scent/)

### Inferences
1. **Pergunta e usuário:** "Por onde começo?" para o gerente de SAP, o CISO e o auditor. Dor 1 (que IA entra) e a porta para as outras.
2. **Valor:** sim. Três blocos cabem na memória (MT) e repetem o 1-1-3 do Fiori.
3. **Inventário:** 1 título + 3 blocos = 4 elementos. Nada compete.
4. **Problemas:** o subtítulo cortado tira o faro (IS): "Está tudo bem? Núm..." perde a promessa; a Regras sem bloco obriga a lembrar o caminho (H6).
5. **Recomendação:** subtítulos de até ~25 caracteres que caibam ("Está tudo bem?", "Quem entra e o que pode", "O que essa IA fez?"); decidir se Regras é bloco próprio ("O que vale para toda IA") ou se entra a partir do Painel e da ficha da IA. Com quatro blocos o grupo continua dentro de 4 blocos. Se a tela "A prova" (do auditor) nascer, ela é o quinto bloco no papel do auditor, não no do gerente.
6. **Do assistente:** o mesmo gesto de "uma pergunta por bloco" que faz o passo 1 do assistente funcionar.

### Gaps
- Não vi o launchpad por papel (auditor, DPO); não sei se cada papel vê só os seus blocos.

---

## Tela 1. Painel ("Painel: está tudo bem?", app `visao-geral`)

### Takeaway
Responde à pergunta certa e abre com a melhor coisa do produto: uma frase de negócio ("4 IAs passaram da regra hoje; a mais grave, IA curiosa, pediu salário de funcionário (tabela PA0008)"). Mas, logo abaixo, a mesma informação aparece três vezes (a frase, a subfrase com cinco números e os quatro indicadores), e a parte "O que aconteceu" traz códigos de regra e nomes de função técnica que são detalhe de analista. Falta o que a pesquisa de dores pede no topo: a nota única e até três ações.

### Cited Findings
- [EVIDÊNCIA] Topo: título + subtítulo com carimbo de hora; seletor de período com 4 opções (Hoje, 7 dias, 30 dias, Um dia); a faixa vermelha com a frase e a subfrase "40 chamada(s) pela porta, 18 barrada(s) · 45% das ações fora da regra · 16 caso(s) grave(s) de 36 no Raio-X · 7 IA(s) ativa(s)"; quatro indicadores (IAs fora da regra 4, Ações fora da regra 45%, Chamadas 40, Casos graves 16), cada um com a comparação "vs. o dia antes"; gráfico por hora com 3 séries; lista "As IAs no período" com caixas vermelhas "Passou da regra 9×" — [painel-1-hoje](<../../../../docs/evidencias/2026-11-25-tres-apps/painel-1-hoje.png>)
- [EVIDÊNCIA] Mais abaixo, "O que aconteceu": a linha do tempo (cada item com data, selo "PORTA MCP", texto e "O agente está suspenso") e "Os casos (6 de 53)", cada cartão com o usuário, gravidade, horário, a linha de códigos ("L15 Código ou comando do sistema executado por RFC (20×)", "L17 Fora do normal do usuário (novo ou volume) (14.788×) · L10 SQL livre..."), a caixa "O que fez" com nomes técnicos ("*RFC_SRV_COLLECTOR*", "ZPAGE_BUILDER_CUST_0001"), a caixa colorida "Por que chamou atenção" e dois botões — [painel-casos-com-id-L](<../../../../docs/evidencias/2026-11-25-catalogo-unico/04-painel-casos-com-id-L.jpg>)
- [EVIDÊNCIA] O código da view tem 8 GenericTile/NumericContent, 2 gráficos, 4 opções de período, 9 botões e 18 blocos `aigCartao` — `tecnico/visao-geral/app/webapp/view/Main.view.xml` [CONTAGEM]
- [EVIDÊNCIA] A versão anterior ("Visão geral da IA no SAP") tinha 6 indicadores, 2 gráficos grandes e mais dois blocos ("Por que ficou fora da política", "Quando a IA age") — [01-visao-geral](<../../../../docs/evidencias/2026-11-25-f6-prova-com-ataque/01-visao-geral.jpg>). A versão atual já cortou para 4: a direção está certa.
- [GUIA] Painel numa tela, num relance (DB); cartões não repetem o que outro já mostra (OVP); 4 blocos (MT).
- [PESQUISA] O padrão Secure Score: um número e ações ordenadas por impacto — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions); o alvo das três telas e da nota 0 a 100 está em `docs/DORES_E_RESPOSTA_MINIMA.md`, seções 3 e 4.

### Inferences
1. **Pergunta e usuário:** "Está tudo bem, e o que eu faço hoje?" para o gerente de SAP, o CISO e o DPO. Dores 1, 3 e 4.
2. **Valor:** **parcial**. A frase do topo responde "está tudo bem?" melhor que qualquer número (é a "língua do usuário" da seção 4 das dores). Mas a tela não diz **o que fazer**: não há ações com botão, só "Investigar" e "Abrir o relato do dia" por caso. E "O que aconteceu" é trabalho de analista, não de gerente.
3. **Inventário [CONTAGEM, print de hoje]:** acima da dobra, cerca de **14 elementos** competem: título, subtítulo, 4 botões de período, faixa (frase + subfrase com 5 números), 4 indicadores (cada um com 4 textos), gráfico com legenda de 3 séries, lista com 3+ IAs e barra de rolagem interna. No total da página: cerca de 30 blocos, mais os 6 cartões de caso (cada um com ~8 partes) e a linha do tempo com rolagem própria. **A mesma contagem (40 chamadas, 18 barradas, 16 casos graves, 4 IAs) aparece duas vezes** acima da dobra (subfrase e indicadores).
4. **Problemas concretos:**
   - Redundância (OVP, H8): a subfrase da faixa repete os 4 indicadores; um dos dois sai.
   - Três rolagens na mesma tela (a página, a lista "As IAs no período" e a linha do tempo): o olho não sabe onde termina a tela (DB: o primeiro erro de painel é passar de uma tela).
   - Códigos de regra (L15, L17, L10) e nomes técnicos (RFC_SRV_COLLECTOR, ZPAGE_BUILDER_CUST_0001) na superfície contrariam o princípio "zero código de regra na tela" da seção 4 das dores e H6 (o gerente precisa lembrar o que é L17).
   - Vermelho em quase tudo (faixa, indicadores, caixas "Passou da regra", bolinhas da linha do tempo): quando tudo é negativo nada se destaca (SC, AF).
   - "Barradas" em vermelho: a chamada barrada é a porta **funcionando**. Pintar de negativo o acerto do controle inverte o sentido da cor (SC). O negativo é a IA que insiste, não a barrada.
   - Falta a nota e as ações (Secure Score): a tela mostra o que aconteceu, mas não ordena o que fazer.
5. **Redesenho que mantém todo o valor:**
   - **Superfície (4 blocos):** (a) a frase de hoje, que já existe, mais a nota de 0 a 100 com a seta contra 30 dias quando ela existir; (b) até **3 ações** com botão ("A IA curiosa pediu salário 9 vezes: suspender ou dar exceção até a data?"); (c) uma faixa de 3 ou 4 indicadores **sem** a subfrase repetida; (d) o link "a prova" (o pacote do período).
   - **A um clique:** o gráfico por hora (abre no clique do indicador "Chamadas"), a lista de IAs (vira o app IAs e agentes filtrado), a linha do tempo e os casos (viram o app Investigação filtrado por "graves hoje").
   - **Nos casos, quando aparecerem:** o título vira a frase de negócio ("Um usuário de pessoa executou comando do sistema por RFC 20 vezes"); os códigos L.. e os nomes de função vão para "Ver o detalhe técnico", que o código já tem (`casoVerDetalheTecnico`).
   - **Padrão (default):** período "Hoje"; "Um dia" vai para dentro do seletor de data (é raro).
   - **Cor:** vermelho só para a ação que pede alguém; contagens em neutro; "barradas" em neutro ou informativo.
   - **Separado por tipo de correção:** **[LAYOUT]** os 4 blocos, a subfrase repetida fora, uma rolagem só, a cor; **[CONTEÚDO]** os títulos de caso em frase de negócio e os códigos L.. e nomes de função no detalhe técnico (o texto vem do Raio-X, não da view); **[CALIBRAÇÃO]** os "53 casos" e os "16 casos graves" não são lidos enquanto a P02 ("usuário compartilhado", 3 pontos) disparar em toda chamada: na prova de 25/11, o RXTIEZZI somou **371 pontos em 24 horas contra um limiar de 10** [MEDIDA DA REVISORA, S/4]. Uma IA que usa o usuário de outra abre um caso a cada 4 chamadas. Isso é um problema de valor (o mesmo fato vira dezenas de casos) e de ruído (AF), e só se resolve no motor: o usuário compartilhado é **um** achado por IA (uma ação: "dar a ela um usuário técnico"), não um ponto por chamada; os pontos e o limiar viram critério de aceite medido num dia de uso, como a revisora propõe.
6. **Do assistente:** a frase pronta no fim ("Como a regra fica") é o mesmo recurso da frase do topo do Painel: o produto diz em português o que os números significam. Esse é o ativo a proteger.

### Gaps
- Não há nota única implementada para avaliar; a recomendação segue a seção 3 das dores.
- Não testei o Painel no papel do CISO ou do DPO; não sei se o conteúdo muda por papel.

---

## Tela 2. IAs e agentes (lista, ficha e "Conectar uma IA"; app `guardrails`)

### Takeaway
É a tela de maior valor de negócio (responde a dor 1, "que IA entra e com que usuário", e a dor 2, "o que ela pode"), e a ficha da IA é o melhor exemplo de simplicidade do produto (três cartões e uma barra de ações). A lista, porém, repete em cada cartão um aviso amarelo idêntico que já está na faixa do topo, e cada cartão mostra cerca de 14 partes, quando o cartão deveria ser a porta para a ficha (CA).

### Cited Findings
- [EVIDÊNCIA] Topo: título de duas ideias ("quem entra no SAP e quem trabalha para a governança"), subtítulo de duas linhas, frase em negrito de duas linhas, 5 indicadores (IAs ativas 7, Chamadas em 7 dias 116, Passaram de uma regra 4, Usuário de pessoa 6, Agentes do produto 0 de 6), 2 abas, título de seção com descrição, botão "Conectar uma IA", faixa amarela ("6 IAs usam o usuário de uma pessoa ou um usuário compartilhado...") e uma linha de nota — [01-ias-conectadas-topo](<../../../../docs/evidencias/2026-11-25-ias-e-agentes/01-ias-conectadas-topo.jpg>)
- [EVIDÊNCIA] Cada cartão de IA: ícone, nome, selo do tipo, ID técnico, selo vermelho "Passou de uma regra 9× em 7 dias", frase do motivo e da última vez, Dono, Usuário técnico, Validade, **caixa amarela "Usa o usuário de uma pessoa (RXTIEZZI)... Dê a ela um usuário técnico só dela"**, caixa "O acesso" (título, Pode, Onde, Quanto), linha de 7 dias, botões "A ficha" e "Investigar". A caixa amarela é a mesma em 5 dos 8 cartões visíveis — [02-ias-conectadas-cartoes](<../../../../docs/evidencias/2026-11-25-ias-e-agentes/02-ias-conectadas-cartoes.jpg>) [CONTAGEM]
- [EVIDÊNCIA] A ficha: um cabeçalho (nome, tipo, usuário SAP, dono, 2 selos), três cartões ("O acesso", "A validade", "O uso nos últimos 7 dias"), uma faixa informativa e 5 ações no topo (Editar, Ajustar o acesso, Suspender, Desconectar, Investigar) — [11-conectada-ficha](<../../../../docs/evidencias/2026-11-25-ias-e-agentes/11-conectada-ficha.jpg>)
- [EVIDÊNCIA] "Conectar uma IA" é um assistente de 5 passos com cartões de escolha (Claude Code, Copilot, Robô ou script, Outro cliente MCP), cada um com ícone, nome, uma frase e "É esta" — [06-conectar-tipo](<../../../../docs/evidencias/2026-11-25-ias-e-agentes/06-conectar-tipo.jpg>)
- [EVIDÊNCIA] A view tem 30 botões, 13 MessageStrip, 8 abas e 43 blocos `aigCartao`; a "Configuração" (ferramentas da porta, modo de bloqueio, simulação) fica atrás de um link no topo, com o texto "coisa de quem instala" — `tecnico/guardrails/app/webapp/view/Main.view.xml` e `i18n_pt.properties` (`cabFerramentasPortaModo`) [CONTAGEM]
- [GUIA] Cartão = ponto de entrada curto (CA); página de objeto com o essencial no cabeçalho (OP); aviso repetido ensina a ignorar (AF).

### Inferences
1. **Pergunta e usuário:** "Que IA entra no meu SAP, com que usuário, e o que ela pode?" para o gerente de SAP e o dono de cada IA. Dores 1 e 2.
2. **Valor:** **sim**. O aviso do usuário compartilhado ("no log não se sabe quem fez o quê, a pessoa ou qual IA") é exatamente a dor 1 dita na língua do gerente. O "Pode / Onde / Quanto" é o "pode" do "pode contra fez".
3. **Inventário [CONTAGEM]:** acima da dobra, cerca de **20 elementos** (título, subtítulo de 2 linhas, frase de 2 linhas, 5 indicadores, 2 abas, título e descrição da seção, botão, faixa, nota, e o começo de 4 cartões). Cada cartão: **cerca de 14 partes**; com 8 IAs, ~110 partes na lista. A ficha: **4 blocos + 5 ações** (está no alvo).
4. **Problemas concretos:**
   - A caixa amarela do usuário compartilhado aparece 5 vezes com o mesmo texto, além da faixa do topo (H8, OVP, AF): a sexta leitura do mesmo aviso já não é lida.
   - O cartão mostra o acesso inteiro (lista de tabelas "T001, T001W, T005T e mais 5"): é detalhe da ficha, não do cartão (CA, PD).
   - Três textos explicativos empilhados antes da lista (subtítulo, frase em negrito, descrição da seção) dizem coisas parecidas (H8, FP: o olho lê a primeira linha e pula o resto).
   - O título junta duas perguntas ("quem entra" e "quem trabalha para a governança"); os agentes do produto em aba separada estão certos, mas o indicador "Agentes do produto 0 de 6" no topo mistura o estado do produto com o estado das IAs do cliente.
   - O selo vermelho "Passou de uma regra 9×" e a caixa amarela no mesmo cartão disputam o primeiro olhar: duas cores semânticas fortes por cartão (VH, SC).
5. **Redesenho que mantém todo o valor:**
   - **O aviso vira um selo e uma ação:** no cartão, um selo curto "Usuário de pessoa" (crítico); a explicação longa fica uma vez, na faixa do topo, com o botão "Corrigir as 6" (que abre o passo "usuário técnico" do assistente de conectar); na ficha, a explicação completa.
   - **Cartão com 5 coisas** (a tabela das dores pede "5 colunas visíveis"): o nome e o tipo; o dono; o estado em uma palavra (Dentro do combinado, Passou de uma regra, Suspensa, Sem uso, Vence em 28 dias); o "pode contra fez" em uma linha ("Consulta: usou 4 de 12 tabelas"); e a ação principal. "O acesso" detalhado, o usuário técnico, a validade e a linha de 7 dias vão para a ficha, que já mostra tudo isso bem.
   - **Ordem padrão:** primeiro as que pedem alguém (usuário de pessoa, passou de regra, vence logo), depois as em ordem; um filtro "Pedem atenção / Todas".
   - **Topo:** um título ("IAs e agentes"), a frase de hoje, 3 indicadores (IAs ativas, Pedem atenção, Usuário de pessoa); "Agentes do produto" vai para a aba dele.
   - **Alternativa Fiori padrão:** lista (tabela responsiva) com as 5 colunas e a ficha como página de objeto, ou o layout de colunas flexíveis (lista à esquerda, ficha à direita), que mantém o contexto.
   - **[LAYOUT] A configuração sai da frente:** a revisora contou **46 botões, 26 campos e 19 diálogos** nas 6 views do app e deu score 3 de 10: "é a tela de configuração, e ela está na frente" [MEDIDA DA REVISORA, S/4]. A lista e a ficha são operação; conectar, ajustar o acesso, a "Configuração" da porta (modo de bloqueio, simulação, teste de chamada) são ajuste. Os assistentes ficam como estão (são o padrão bom), mas abrem de uma ação, não convivem com a lista.
   - **[CALIBRAÇÃO]** o aviso do usuário compartilhado é o mesmo fato que a P02 pontua em cada chamada (ver Tela 1): aqui ele aparece certo, como um aviso por IA; no motor, deveria ser igual (um achado por IA, não um caso a cada 4 chamadas).
6. **Do assistente:** "Conectar uma IA" já usa o padrão do "Criar uma regra" (cartões de escolha com ícone, nome e uma frase; um passo por pergunta) e deve ser mantido como está. A ficha também já é a "segunda camada" certa: o trabalho é tirar do cartão o que a ficha já tem.

### Gaps
- Não vi a aba "Agentes do produto" nem a "Configuração" em uso; a contagem dos 30 botões inclui diálogos.
- Não sei quantas IAs um cliente real terá; com 50 IAs, o cartão de 14 partes vira rolagem longa, e a tabela passa a ser a forma certa.

---

## Tela 3. Regras, aba "Regras" (a lista: o print 4 do dono)

### Takeaway
É a tela com mais valor guardado e mais complexidade exposta. Cada uma das ~40 regras é um cartão com cerca de 12 partes (16 com parâmetros), todas visíveis, com cinco ou mais cores; acima das regras ainda vêm 6 indicadores, um gráfico, 4 cartões de modelo e dois seletores. O dono descreveu exatamente o que a teoria prevê: "coisas demais disputando a atenção, e você rola e aparece mais". Nada disso precisa sair do produto: precisa sair da superfície.

### Cited Findings
- [EVIDÊNCIA] Topo da página: título "Regras: o catálogo único, na porta, no log e por fora", subtítulo com "P na porta MCP, L no log do SAP, F para a IA por fora", 2 ações, faixa laranja com a frase e a subfrase de 4 números, 3 abas com contagem, **6 indicadores** (Regras ligadas 30, Barradas na porta 87, Riscos na porta 60, Achados no log 2278, IA por fora da porta 10, Em breve 3) e o gráfico "Quebras na porta por dia"; depois "OS MODELOS" com 4 cartões (Essencial, LGPD, SOX, Desenvolvimento com IA), cada um listando os IDs das regras ("P01 · P02 · P04 · P06 · P07 · P08 · P10 · P16 · P18 · F01 · L00 · L01 · L02 · L05 · L06 · L12 · L15 · L17"); depois "AS REGRAS" com dois seletores (Tudo / P / L / F e Todas / Ligadas / Quebradas) e o grupo "P · A IA na porta" — [01-regras-catalogo-unico-topo](<../../../../docs/evidencias/2026-11-25-catalogo-unico/01-regras-catalogo-unico-topo.jpg>)
- [EVIDÊNCIA] Cada cartão de regra (print 4 do dono, regras P06 a P11): o ID em selo, o título, a linha "Ligada · de fábrica: ligada · antes R06 da governança", o interruptor SIM/NÃO, o selo "Função: Ler credencial", o seletor de efeito (Barrar / Alertar / Esconder), a frase do efeito ("A porta recusa a chamada, e o pedido não sai do SAP."), a caixa rosa "Por que existe" com a frase e a norma ("ISO 27001 A.5.17", "LGPD art. 6º (necessidade)", "SOX"), o texto "Como a porta confere: ...", o link vermelho "Quebrada 44 vezes em 7 dias" ou azul "Nenhuma quebra em 7 dias", o botão "Exceção" e a linha "Última mudança: RXTIEZZI em 25/11/2026 15:20 · nos modelos ESSENCIAL, LGPD, SOX, DEV_IA". A P11 soma "PARÂMETROS", o rótulo, o campo (500) e "Gravar os parâmetros" — print do dono `images/4.webp`
- [EVIDÊNCIA] O código monta o cartão com até 14 blocos: topo (ID, título, linha de estado, interruptor), gravidade, função, condição, efeito (seletor ou selo), explicação do efeito, "Por que existe" (título, texto, referência), "Como ... confere", parâmetros (rótulo, campo, ajuda, botão), rodapé (quebras, Exceção, exceções vigentes, Última mudança, Apagar) — `tecnico/regras/app/webapp/controller/Main.controller.js`, função `_cartao` (linhas 201-325)
- [EVIDÊNCIA] A caixa "Por que existe" é amarela por padrão (`#fff8d6`, borda `#e9b300`) e rosa com borda vermelha (`#ffeaf4`, borda `#d20a0a`) quando o grupo da regra é "vermelho" (DADO, FORA, L_DADO, L_CONTA) — `tecnico/regras/app/webapp/css/style.css` linhas 29-30 e `COR_GRUPO` no controller (linha 42). No print do dono, as seis caixas visíveis estão rosa.
- [EVIDÊNCIA] O interruptor grava na hora (`_gravar("ligar")`), o seletor de efeito grava na hora (`_gravar("efeito")`), mas os parâmetros pedem "Gravar os parâmetros" — mesmo controller, linhas 219-283.
- [GUIA] H8, CL, MT, PD, CA, SC, FB (acima); TG: não misturar controles de efeito imediato com os que pedem botão.
- [MEDIDA DA REVISORA, S/4] Parte da poluição é **conteúdo**, não layout: o "Como ... confere" é a coluna `ZAIG_REGRA-COMO` do catálogo. A frase "Lida pelo Raio-X no Security Audit Log e na estatística do SAP, de hora em hora" se repete em **19 regras** (L01 a L18); a F01 cita "as regras L03, L04, L08 a L11, L13 a L16 e L18"; a L06 cita `RSAU*` e `SRAL*`, a L11 cita `RFC_READ_TABLE`, a L19 cita `ZAIG_EVID`, `ZAIG_CHAMADA`, `ZAIG_CH_FATO`, `ZAIG_CH_ACHADO` e `DBTABLOG`; a L19 está sem acento ("Alguem", "Le", "alteracao", "evidencias"). Na contagem do XML, Regras tem 28 botões, 18 campos e filtros, 10 diálogos, 3 abas e 39 cartões — [UX_ANALISE_DAS_TELAS.md, seção 3](<../../../../funcional/UX_ANALISE_DAS_TELAS.md>)
- [PESQUISA] Sobrecarga de escolha cresce quando a tarefa é difícil e a preferência é incerta, o caso de quem olha regras de governança — [Kellogg, Chernev et al. 2015](https://www.kellogg.northwestern.edu/faculty/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual); menos de 5% mudam configurações — [UIE](https://archive.uie.com/brainsparks/2011/09/14/do-users-change-their-settings/) (ambos já em `Dores reais da IA no SAP/ux_menos_e_mais.md`)

### Inferences
1. **Pergunta e usuário:** "O que vale para toda IA no meu SAP, e alguma regra está sendo quebrada?" para o gerente de SAP e o responsável de segurança; o auditor pergunta "por que essa regra existe e quem mudou". Dores 2, 3 e 4 (o limite do estrago).
2. **Valor:** **sim, alto, mas soterrado**. O "Por que existe" com a norma é ouro para o auditor e para o vendedor; o "Quebrada 44 vezes" é o melhor sinal da tela; o interruptor e o efeito são o controle real. O problema não é o que está lá, é que tudo está no mesmo nível.
3. **Inventário [CONTAGEM]:**
   - Acima da dobra (print do topo): cerca de **30 elementos** competindo: título, subtítulo, 2 ações, faixa (frase + subfrase), 3 abas, 6 indicadores (cada um com 4 textos), o gráfico com legenda, o título dos modelos e a descrição, 4 cartões de modelo (cada um com ~7 partes, incluindo 18 a 27 IDs de regra), 2 seletores com 7 opções e o título do grupo. A primeira regra só aparece depois de rolar.
   - Na lista (print 4): 6 cartões por tela, **12 partes por cartão (16 com parâmetros)**, ou seja ~75 a 80 coisas por tela, e **pelo menos 6 cores** no mesmo cartão (azul do ID, azul do interruptor, azul da função, cinza/azul do seletor, rosa e vermelho da caixa, azul da norma, vermelho ou azul da quebra, borda vermelha no topo da P10).
   - No total: ~40 regras × ~12 = **cerca de 480 partes** numa página só, sem paginação.
4. **Problemas concretos:**
   - **Detalhe de auditor na superfície (PD, H8):** "Como a porta confere", "Última mudança ... nos modelos ESSENCIAL, LGPD, SOX, DEV_IA", "antes R06 da governança" (histórico da migração do ID) e "de fábrica: ligada" respondem a perguntas que o gerente faz uma vez por trimestre; ocupam 3 das 12 linhas de cada cartão.
   - **"Por que existe" rosa em todo cartão (SC, VH):** a caixa usa a cor negativa do Fiori (borda `#d20a0a`) para uma explicação, não para um erro. Seis caixas rosa por tela viram o fundo da página; o olho deixa de ver o vermelho que importa ("Quebrada 44 vezes"). E a regra desligada (P09) tem a mesma caixa rosa da ligada: a cor não diz estado nenhum.
   - **Três controles que gravam de jeitos diferentes no mesmo cartão (TG, H4):** o interruptor e o efeito gravam na hora, o parâmetro pede "Gravar os parâmetros". O usuário não sabe se mudou algo de verdade. E o seletor de efeito exposto em 40 cartões é um convite à mudança acidental numa regra de segurança.
   - **Códigos no lugar de palavras (H6, dores seção 4):** P/L/F no título da página, nos seletores ("P · Na...", "L · No l...", "F · Por ..." aparecem cortados), nos modelos (a lista "P01 · P02 · ..." que ninguém decifra) e no ID de cada cartão. O próprio ROADMAP pede "zero código de regra na tela".
   - **Agrupamento pela arquitetura, não pela pergunta do usuário (IS):** "P · A IA na porta / L · no log / F · por fora" é onde a regra roda, que é a pergunta do engenheiro. O gerente pergunta "o que está protegido?" (o dado, a produção, o volume, o usuário).
   - **Os indicadores repetem o Painel (OVP):** "Barradas na porta 87", "Riscos na porta 60", "Achados no log 2278" são números de "o que aconteceu", o trabalho do Painel e da Investigação; aqui empurram as regras para baixo. "Achados no log 2278" em laranja é um número que nenhum gerente consegue agir.
   - **Os modelos no meio do caminho:** são valiosos (um clique liga um pacote, como o "Essencial" da seção 3 das dores), mas ocupam a dobra toda e repetem a lista de IDs das regras.
   - **Sem fim visível (DB, MT):** "você rola e aparece mais" é literal: não há paginação, contagem por grupo recolhida nem "mostrar mais".
5. **Redesenho que mantém todo o valor** (nada é cortado; cada coisa ganha um lugar):
   - **Superfície de cada regra = 4 coisas**, numa linha de tabela ou num cartão baixo: (a) o nome de negócio ("Senha, credencial e segredo nunca saem"), com a função como ícone; (b) o estado (interruptor); (c) o efeito como **texto** ("Barra", "Alerta", "Esconde"), sem seletor; (d) o sinal: "44 vezes em 7 dias" só quando > 0, e nada quando é zero (silêncio quando está tudo bem, seção 4 das dores). O ID vai em cinza pequeno ou só na busca.
   - **A um clique (painel lateral ou página de objeto da regra, OP):** o seletor de efeito, o "Por que existe" com a norma, o "Como a porta confere", os parâmetros (com o recomendado), as exceções, a lista das quebras e o rastro de quem mudou (o diálogo `dlgQuebras` já existe), os modelos em que a regra está, o "de fábrica" e o "antes R06", e "Apagar". No painel lateral (layout de colunas flexíveis do Fiori), a lista continua visível à esquerda: o gerente não perde o lugar.
   - **O "Por que existe" fica a meio clique:** um ícone "?" ou a primeira linha do porquê como subtítulo cinza ("O vazamento mais caro e mais visível"), sem caixa colorida. Na página da regra, a caixa volta, em neutro ou informativo (azul claro), nunca na cor negativa.
   - **Agrupar pela pergunta do usuário** (o que a regra protege): Dado sensível; Produção e escrita; Volume e horário; Quem entra (usuário, cadastro, validade); Regras da empresa. "Porta / Log / Por fora" vira um filtro em "Adaptar filtros" (FB), não a estrutura.
   - **Padrões (defaults):** filtro inicial "Pedem atenção" (quebradas em 7 dias, desligadas que o modelo ativo recomenda ligar, exceções vencidas); grupos recolhidos com a contagem ("Dado sensível · 8 regras · 3 com quebras"); "Todas" a um clique.
   - **Topo:** um título curto ("Regras"), a frase de estado que já existe ("31 de 40 ligadas; 3 pedem você"), e **sem** os 6 indicadores e o gráfico (vão para o Painel, que é onde "o que aconteceu" mora). Se um número ficar, que seja um: "Pedem atenção: 3".
   - **Modelos numa linha:** "Modelo ativo: Essencial (18 regras) · Ver os modelos", com os 4 cartões numa aba ou num diálogo; no cartão do modelo, "18 regras" é um link, não a lista de IDs.
   - **Um jeito de gravar:** tudo na lista grava na hora (só o interruptor); tudo o que pede "Gravar" (efeito, parâmetros, exceção) mora na página da regra, com um botão só (TG).
   - **Cor:** vermelho só para o que pede alguém (a quebra recente, a exceção vencida); a quebra em si é o controle funcionando, então o número pode ser neutro com um selo "pede atenção" só quando a mesma IA insiste.
   - **Separado por tipo de correção:**
     - **[LAYOUT]** o cartão de 4 coisas, o painel lateral, o agrupamento pelo que protege, o filtro "Pedem atenção", o topo sem indicadores, os modelos numa linha, um jeito de gravar, o mapa de cor (todos os itens acima).
     - **[CONTEÚDO]** no catálogo `ZAIG_REGRA`, separar duas frases por regra: a **frase do usuário** (o que a regra faz, em negócio, sem código) e a **frase técnica** (tabelas, funções, RSAU*, RFC_READ_TABLE, DBTABLOG), que só aparece no detalhe técnico; tirar a frase repetida nas 19 regras L (vira o subtítulo do grupo, uma vez: "Conferidas no log do SAP, de hora em hora"); trocar na F01 a lista "L03, L04, L08 a L11..." por "as regras de leitura do log"; corrigir os acentos da L19. Isso também precisa da mudança no DESCREVER de cada classe de regra (a revisora aponta), para a regra nova nascer com as duas frases. É a correção mais barata e tira texto de toda tela que mostra regra (Regras, Investigação, Painel), antes de qualquer layout.
     - **[CALIBRAÇÃO]** nenhuma específica da lista; o "Quebrada N vezes" só fica útil quando o número não é inflado por regra mal calibrada (ver a P02 na Tela 1 e na Tela 6).
6. **Do assistente:** reusar na lista o que o passo 1 faz: cartão com **3 partes** (ícone, nome de negócio, uma frase), a função como a unidade que o usuário reconhece, e a decisão única visível (lá, a caixinha; aqui, o interruptor). O resto entra como os passos 2 a 4: depois, e só para quem quer.

### Gaps
- Não medi o tempo que um gerente leva para achar "qual regra protege salário" hoje e no redesenho; a recomendação é heurística, sem teste com usuário.
- Não sei se a borda vermelha no topo de alguns cartões (P10 no print) marca gravidade ou quebra; o código usa `data-estado`/`data-efeito`, e não li o CSS inteiro.
- O agrupamento por "o que protege" precisa ser conferido contra os 40 IDs (algumas regras cabem em dois grupos).

---

## Tela 4. Regras, "Criar uma regra" (o assistente: o print 3 do dono)

### Takeaway
O dono chamou de sensacional, e a teoria explica por quê: uma pergunta por passo, escolhas prontas com nome de negócio (reconhecer em vez de lembrar), cartões iguais com só três partes, cor neutra, e a frase pronta no fim antes de gravar. É o modelo a copiar nas outras telas.

### Cited Findings
- [EVIDÊNCIA] O assistente tem 4 passos com o nome de perguntas ("O que a IA faz", "Quando vale", "O que acontece", "Nome e porquê"); o passo 1 mostra uma frase de instrução, o selo "Nenhuma escolhida" e 13 cartões de função ("Ler dado de RH", "Ler pagamento e dado bancário", "Ler contábil", "Ler credencial", "Ler dado pessoal", "Ler cadastro mestre", "Ler comercial", "Ler configuração", "Ler código", "Ler técnico do sistema", "Ver a estrutura das tabelas", "Exportar volume"...), cada um com ícone, nome, caixinha e uma frase; "Criar e ligar" fica desabilitado até a escolha — print do dono `images/3.png`
- [EVIDÊNCIA] Escolher duas funções vira "combinação perigosa", explicada como a segregação de funções do GRC numa frase; o passo 2 diz que "contexto vazio vale" para tudo (padrão seguro); o passo 4 mostra "Como a regra fica" (a frase) e o que ela teria pegado (`v>/a/pegou`) antes de gravar — `tecnico/regras/app/webapp/view/Main.view.xml`, linhas 328-404
- [GUIA] Assistente para criar objeto, de 3 a 8 passos, modal quando ligado à página (WZ); H6; CA; PD; H1.
- [PESQUISA] Começar por um núcleo limitado melhora o desempenho depois até no avançado — [NN/g, Training Wheels](https://www.nngroup.com/articles/training-wheels-user-interface/)

### Inferences
**O que fez o assistente funcionar (a replicar):**
1. **Uma pergunta por tela, escrita como o usuário pergunta** ("O que a IA faz"), e a barra de passos mostrando onde ele está (H1, WZ: 4 passos, dentro dos 3 a 8).
2. **Reconhecer em vez de lembrar (H6):** o usuário não digita tabela nem código; escolhe "Ler dado de RH", e o produto sabe que isso é PA0008, as views e os CDS por cima.
3. **Cartões iguais e curtos (CA, CL):** 3 partes por cartão (ícone + nome, caixinha, uma frase). Contra as 12 do cartão de regra.
4. **Uma decisão por tela:** no passo 1, só "qual função". Efeito, horário, sistema e nome vêm depois (PD).
5. **Padrões que dispensam decidir:** o contexto vazio vale para tudo; o efeito tem duas opções; o passo 2 é opcional na prática (WZ: marcar como opcional).
6. **Cor calma:** azul só na seleção; nenhum vermelho; nada disputa com a escolha (SC, VH).
7. **A prova antes do compromisso:** a frase "Como a regra fica" e o "teria pegado" antes de "Criar e ligar" dão confiança sem exigir que o usuário entenda o motor (H1; é a revelação progressiva aplicada à confiança).
8. **Um conceito de GRC explicado em uma frase** (a combinação perigosa como a segregação de funções): fala a língua do comprador sem trazer o processo do GRC.
9. **O botão principal só acende quando dá para concluir:** o erro é evitado, não corrigido.

**O que ainda pode melhorar no próprio assistente (pequeno):** o passo 2 junta 4 controles (IA, sistema, horário com 2 atalhos, volume); marcar o passo como "Opcional" (WZ) e mostrar os padrões em uma frase ("Vale para toda IA, em todo sistema, a qualquer hora") com "Mudar" reduz o passo a uma decisão. Os 13 cartões não cabem sem rolar no diálogo; agrupar em "Dado de negócio" e "Técnico" (ou mostrar os 9 mais usados primeiro) mantém tudo e tira a rolagem.

### Gaps
- Não vi os passos 2, 3 e 4 em print nesta avaliação, só no código; a análise deles é pela view.

---

## Tela 5. Regras, abas "Funções de IA" e "Categorias de dado"

### Takeaway
São a fundação que faz o assistente funcionar (a função "Ler dado de RH" junta categorias; a categoria vem do que o SAP já sabe de cada tabela). A busca "Em que categoria cai...?" é uma prova de confiança excelente para o auditor e para o Basis. Mas são telas de administrador e de auditor, não de uso diário, e hoje aparecem como abas do mesmo nível da lista de regras.

### Cited Findings
- [EVIDÊNCIA] A aba "Categorias de dado" abre com título, uma frase longa sobre critérios (grupo de autorização, componente do pacote, domínio dos campos, tabela base do CDS), a busca, e o resultado para LFBK: a categoria, "Como o SAP decidiu (do critério mais forte para o mais fraco)" com 3 critérios e pesos (70, 50, 40), "Pelo primeiro critério que casa, seria Contábil...", "O que isso muda" (quem lê, regras que pegam, acessos que liberam) e "Não está certo? Gravar uma exceção"; abaixo, a linha "64 critérios · 0 exceções da empresa · 13 objetos já classificados" e os 10 cartões de categoria — [01-categorias-em-que-categoria-cai-LFBK](<../../../../docs/evidencias/2026-11-25-categorias/01-categorias-em-que-categoria-cai-LFBK.jpg>)
- [EVIDÊNCIA] Cada cartão de função tem ícone, nome, origem (do produto ou da empresa), descrição, "Sobre o dado" com chips de categoria, "Com" (ferramentas), "Nas regras", "No acesso", "Chamadas em 7 dias" e "Apagar"; cada cartão de categoria tem nome, chamadas e barradas, selo "Sensível", descrição, os critérios (nome, valor, porquê), as exceções e o rodapé com funções, regras e pedidos — `tecnico/regras/app/webapp/view/Main.view.xml`, linhas 157-279
- [GUIA] PD: o avançado e raro vai para a segunda camada; FB e "Ajustes escondidos" com no máximo 5 escolhas (`docs/DORES_E_RESPOSTA_MINIMA.md`, seção 3).

### Inferences
1. **Pergunta e usuário:** "Por que o produto acha que LFBK é dado bancário, e posso corrigir?" para o Basis, o auditor e o administrador. Dores 2 e 3 (a prova do critério).
2. **Valor:** **sim, para poucos usuários e poucas vezes**. É o que torna o produto auditável ("não é caixa-preta"), e o "Não está certo? Gravar uma exceção" é o desenho certo (a empresa só corrige a exceção).
3. **Inventário [CONTAGEM]:** função ~9 partes por cartão × 13; categoria ~10 partes × 10; a busca mostra ~12 linhas por resultado.
4. **Problemas:** abas no mesmo nível das regras dizem ao gerente que ele precisa entender funções e categorias para usar regras (IS: o rótulo promete trabalho, não resposta); a contagem "(13)" e "(10)" nas abas compete com "Regras (31)"; os pesos 70/50/40 e "pelo primeiro critério que casa, seria Contábil" são detalhe de quem audita o classificador.
5. **Redesenho que mantém todo o valor:** tirar as duas abas da barra principal e pôr num menu "Como o produto classifica" (ou no Ajustes do administrador); a busca "Em que categoria cai...?" pode virar uma ação também na página da regra ("Quais tabelas esta regra pega?") e no detalhe da quebra ("Por que LFBK foi barrada?"), onde a pergunta nasce; no resultado da busca, a primeira linha basta ("LFBK é Pagamento e dado bancário, pelo domínio BANKK"), com "Ver como o SAP decidiu" abrindo os critérios e pesos.
6. **Do assistente:** as funções já são os cartões do passo 1; a aba "Funções" só precisa existir para quem cria função nova ("Criar uma função" pode morar no próprio assistente, como último cartão "Outra função...").

### Gaps
- Não sei quantos clientes vão discordar do classificador; se forem muitos, a busca sobe de camada.

---

## Tela 6. Investigação ("Investigação: o que essa IA está fazendo?")

### Takeaway
A frase do topo é a melhor resposta do produto inteiro ("Está montando 'AI Governance: o motor dos agentes (A013)': 145 objetos na ordem S4HK914348... a porta barrou 41 chamadas"): ela responde "o que essa IA está fazendo?" sem um número a decifrar. O resto da tela é rico e útil para o analista, mas tudo é vermelho ou rosa, e o cartão "A porta barrou" vira um parágrafo de 12 motivos.

### Cited Findings
- [EVIDÊNCIA] Coluna da esquerda "Quem investigar" com IAs e pessoas (cada item com nome, tipo, dono, 2 linhas de números e o selo Alto/Médio, quase todos com fundo rosa e "Alto"); à direita, a caixa rosa com o sujeito, a frase-resposta, as ordens de transporte; 4 indicadores (Chamadas 80, Barradas 41, Tabelas lidas 94, Objetos tocados 275); "O que pede atenção" com 6+ cartões, cada um com título, texto e "Por que importa" em itálico — [investigacao-3-rxtiezzi-topo](<../../../../docs/evidencias/2026-11-25-tres-apps/investigacao-3-rxtiezzi-topo.png>)
- [EVIDÊNCIA] O cartão "A porta barrou 86 chamadas" lista os motivos num parágrafo: "P06 Senha, credencial e segredo nunca saem (29), P10 Lançamento contábil só com liberação (14), P16 Teto de chamadas por dia e por hora (12), P18 Quem insiste é suspenso (10), P08 ... (7), tabela fora da lista da regra (4), ferramenta que a regra não libera (4), passou do limite do dia (4) e P20 ..." — [07-investigacao-barradas-com-id-P](<../../../../docs/evidencias/2026-11-25-catalogo-unico/07-investigacao-barradas-com-id-P.jpg>)
- [EVIDÊNCIA] A view tem 4 indicadores, 2 gráficos, 6 títulos e só 2 botões — `tecnico/investigacao/app/webapp/view/Main.view.xml` [CONTAGEM]
- [GUIA] Padrão lista-detalhe do Fiori (a lista à esquerda mantém o contexto); NN/g: posição e comprimento são os atributos que melhor representam quantidade — [NN/g, Dashboards preattentive](https://www.nngroup.com/articles/dashboards-preattentive/); SC; AF.

### Inferences
1. **Pergunta e usuário:** "O que essa IA (ou pessoa) está fazendo, e devo me preocupar?" para o analista de segurança e o gerente de SAP. Dores 3 e 4, e a 7 (as ordens de transporte que a IA mexeu).
2. **Valor:** **sim**. A frase do topo, as ordens de transporte e "3 objetos locais sem ordem de transporte" respondem perguntas que nenhum log do SAP responde sozinho.
3. **Inventário [CONTAGEM]:** acima da dobra, ~20 elementos: a lista com ~7 itens visíveis (cada um com 4 linhas), a caixa do topo, 4 indicadores, o título "O que pede atenção" e 4 cartões. Total: + "Os dias" (gráfico), evidências e temas.
4. **Problemas:**
   - **Quase tudo vermelho (SC, AF):** a caixa do topo é rosa, 7 de 8 sujeitos da lista estão "Alto" com fundo rosa, os cartões "pede atenção" têm borda vermelha. Se tudo é alto, o "Alto" não ordena nada; e "uso acima do normal" aparece para quase todo mundo.
   - **O parágrafo de motivos (MT, NN/g preattentive):** 9 a 12 motivos com código e contagem numa frase só; o olho não compara 29 com 14 num texto corrido.
   - **Códigos de regra (P06, P10, P20)** misturados com frases ("tabela fora da lista da regra") no mesmo parágrafo (H4, H6).
   - **"Por que importa" em itálico cinza** no pé de cada cartão é a única coisa que o gerente precisa, e é a menos visível (VH, FP).
5. **Redesenho que mantém todo o valor:**
   - **Superfície:** a frase do topo (já está ótima) em fundo neutro, com a cor só no selo de gravidade; os 4 indicadores ficam (são do sujeito, não repetem o Painel).
   - **"A porta barrou":** os 3 maiores motivos como barras curtas com o nome de negócio ("Senha e credencial · 29"), e "mais 9 motivos" a um clique; o código da regra só no detalhe.
   - **Cartões "O que pede atenção":** a primeira linha é o "por que importa" em linguagem de negócio, e o fato técnico vem embaixo (FP: o começo leva o olhar); no máximo 3 visíveis, o resto em "Ver mais".
   - **Lista "Quem investigar":** ordenada como está (o mais arriscado primeiro), mas com cor só no selo; 2 linhas por item (nome e a frase de 1 linha); e um "Mostrar os de risco baixo" no fim.
   - **[CALIBRAÇÃO] O "Alto" de quase todos:** se 7 de 8 são altos, o limiar do Raio-X está baixo para este sistema. Parte disso tem causa medida: a P02 soma 3 pontos em cada chamada de quem compartilha usuário, e o RXTIEZZI chegou a 371 pontos em 24 horas contra um limiar de 10 [MEDIDA DA REVISORA, S/4]. Com isso, o "Alto" deixa de ordenar a lista. É do motor, não da tela (AF).
   - **[CONTEÚDO]** o parágrafo de motivos e o "Por que importa" vêm do texto das regras e do Raio-X: com a frase do usuário separada da técnica no catálogo, o código da regra sai do parágrafo sem mexer na view.
6. **Do assistente:** a frase pronta do topo é o mesmo recurso do "Como a regra fica"; e o "uma decisão por tela" vira "uma pergunta por bloco": cada cartão de atenção deveria terminar num botão (Suspender, Dar exceção, Abrir a ordem), como o assistente termina em "Criar e ligar".

### Gaps
- Não vi as seções "Os dias", evidências e temas em detalhe; a contagem total é pela view.
- Os 7 "Alto" de 8 podem ser efeito do laboratório (atacantes de prova); num cliente real a distribuição pode ser outra.

---

## Tela 7. Monitor MCP e a Visão geral antiga (legado)

### Takeaway
O Monitor MCP mostra cartões de caso iguais aos de "Os casos" do Painel (mesmo usuário, mesmas linhas de código L.., mesma caixa "Por que chamou atenção"), e ainda é alcançável pelos links do topo. É a mesma informação em dois apps.

### Cited Findings
- [EVIDÊNCIA] O Monitor MCP mostra "25/11/2026 · 56 caso(s), 21 grave(s)" e uma grade de cartões de caso (MVROLIVEIRAD, MVAFREITAS, ME05046...), cada um com a linha de códigos ("L17 Fora do normal do usuário (novo ou volume) (1.632x) · L10 SQL livre..."), a caixa "O que fez" com nomes técnicos e a caixa laranja "Por que chamou atenção" com o mesmo texto repetido em todos ("Um usuário que de repente faz muito mais do que costuma...") e "Abrir o caso"; os links do topo levam a "Visão geral" e "Guardrails" — [06-monitor-casos-com-id-L](<../../../../docs/evidencias/2026-11-25-catalogo-unico/06-monitor-casos-com-id-L.jpg>)
- [EVIDÊNCIA] O Painel atual tem a mesma seção "Os casos (6 de 53)" — [04-painel-casos-com-id-L](<../../../../docs/evidencias/2026-11-25-catalogo-unico/04-painel-casos-com-id-L.jpg>)
- [EVIDÊNCIA] A view do Monitor tem 6 abas, 6 gráficos, 12 opções de seletor e 24 blocos `aigCartao`; o título do app ainda é "Monitor MCP" — `tecnico/monitor/app/webapp/view/Main.view.xml`, `i18n.properties` [CONTAGEM]
- [GUIA] OVP: cartão que repete outro não traz valor; H4.

### Inferences
1. **Pergunta e usuário:** "Que casos o Raio-X abriu hoje?" para o analista. Dor 3.
2. **Valor:** **parcial**: o conteúdo tem valor, mas já está no Painel e na Investigação.
3. **Inventário:** cada cartão ~8 partes; a caixa "Por que chamou atenção" idêntica em 4 de 4 cartões visíveis [CONTAGEM].
4. **Problemas:** duplicação entre apps (H4); o mesmo "por que" repetido em todo cartão (AF); nomes de app de engenharia ("Monitor MCP", "Guardrails") nos links, quando o launchpad já fala "Painel" e "IAs e agentes" (H4, IS).
5. **Redesenho:** juntar os casos numa lista só (dentro da Investigação, com o filtro "Graves de hoje", que é onde o Painel aponta); o "por que" repetido vira o título do grupo ("Fora do normal do usuário: 4 pessoas") em vez de 4 caixas iguais; o Monitor sai dos links do usuário (fica para o suporte, se ainda servir) e os links do topo usam os nomes do launchpad.
6. **Do assistente:** agrupar o que é igual, como o passo 1 agrupa tabelas em funções.

### Gaps
- Não sei se algum usuário ainda entra pelo Monitor; a decisão de retirá-lo do caminho é do dono.

---

## Entre as telas: consistência, vocabulário e cor

### Takeaway
Cada app inventou o seu jeito de dizer a mesma coisa: a caixa do "por quê" tem cinco cores diferentes em cinco apps, o mesmo evento tem pelo menos seis nomes, e o vermelho marca tanto o problema quanto o controle funcionando. Unificar isso tira carga sem tirar uma funcionalidade.

### Cited Findings
- [EVIDÊNCIA] A classe `.aigPorque` (o bloco do "por quê") tem um estilo por app: em Regras, amarelo `#fff8d6` com borda `#e9b300`, e rosa `#ffeaf4` com borda vermelha `#d20a0a` para os grupos "vermelhos"; em IAs e agentes (`guardrails`), azul `#e1f4ff` com borda `#0070f2`; no Monitor, laranja `#fff3e6`, ou rosa, amarelo ou cinza conforme `data-cor`; na Investigação, texto cinza itálico; na Central de Agentes, texto vermelho — `tecnico/*/app/webapp/css/style.css` (grep de `.aigPorque`)
- [EVIDÊNCIA] O mesmo fato com nomes diferentes [CONTAGEM nos prints]: "passou da regra" (Painel), "fora da regra" (Painel), "fora da política" (Visão geral antiga), "passou de uma regra" (IAs e agentes), "quebrada N vezes" e "quebras" (Regras), "barradas" (todos), "riscos na porta" e "alertas" (Regras), "achados" (Regras, aba L), "casos" (Painel, Monitor); e o "por quê" se chama "Por que existe" (Regras), "Por que chamou atenção" (Painel, Monitor) e "Por que importa" (Investigação).
- [EVIDÊNCIA] Os nomes dos apps no código e nos links: "Painel" (antes "Visão geral"), "IAs e agentes" (o app técnico se chama `guardrails`), "Central de Agentes", "Monitor MCP", "Regras", "RIEVO Raio-X" — `tecnico/*/app/webapp/i18n/i18n.properties` (`appTitle`); os links do topo do Monitor ainda dizem "Visão geral" e "Guardrails".
- [EVIDÊNCIA] Os códigos de regra (P06, L17, F01, "antes R06") aparecem no Painel, na Investigação, no Monitor e em Regras; o `ROADMAP`/`DORES` pede "zero código de regra na tela" e a frase "a IA do João leu 4.000 CPFs no QAS", nunca "a regra L07 disparou" — `docs/DORES_E_RESPOSTA_MINIMA.md`, seção 4
- [GUIA] H4 (consistência), SC (cor semântica só com significado, sempre com texto), VH (não depender só de cor), AF.

### Inferences
- **Uma palavra por conceito (glossário de tela):** sugestão de 5 palavras para o usuário: **barrada** (a porta disse não: o controle funcionou), **alerta** (passou, mas ficou registrado), **escondido** (o campo saiu mascarado), **caso** (o Raio-X achou no log algo a olhar), **pede você** (a única coisa que exige ação). "Quebra", "achado", "risco na porta", "fora da política" e "passou da regra" se resolvem nessas cinco. O vocabulário do GRC (controle, risco, exceção) fica na segunda camada, como a seção 5 das dores já sugere.
- **Uma caixa do "por quê" para o produto inteiro:** mesmo nome ("Por que importa"), mesmo estilo neutro (fundo cinza claro ou nenhum fundo, título em negrito), e **sempre a um clique na lista** e visível só no detalhe. A cor sai da caixa e fica no selo de estado, que é o que muda.
- **Mapa de cor (SC):** vermelho = **pede alguém agora** (IA que insiste, usuário compartilhado sem dono, exceção vencida, regra recomendada desligada); laranja = **olhar esta semana**; azul = informação e seleção; verde = só o "ativo/ligado" que precisa ser visto (e a SAP sugere toast, não verde, para "concluído"); **contagens em neutro**. A barrada é a vitória do controle: neutro, ou um ícone de escudo, não vermelho.
- **Códigos só no detalhe e na busca:** o ID da regra é útil para o auditor e para o suporte, então fica (em cinza pequeno na página da regra e aceito na busca), mas sai de títulos, seletores, cartões de modelo e frases.
- **Títulos curtos, a pergunta no subtítulo (FP):** "Regras" em vez de "Regras: o catálogo único, na porta, no log e por fora"; "IAs e agentes" em vez de duas perguntas no título. A primeira linha é a que se lê.
- **Um modelo de cartão por tipo de coisa:** IA, regra, caso e função com o mesmo esqueleto (ícone + nome, estado, uma linha de sinal, uma ação), como os cartões do assistente. Hoje são 4 esqueletos diferentes.
- **De onde vem a poluição (três origens, três consertos):** a revisora mostrou com medida que a tela carregada tem três causas que se somam [MEDIDA DA REVISORA, S/4]: **(a) layout** — cada tela nasceu sozinha e mostra tudo o que sabe, sem primeira e segunda camada; **(b) conteúdo** — o texto técnico vem do dado (`ZAIG_REGRA-COMO` escrito para quem constrói), então a tela mais bem desenhada ainda mostraria "RFC_READ_TABLE"; **(c) calibração** — o motor abre caso demais (a P02), então a lista mais limpa ainda teria dezenas de casos iguais. Corrigir só o layout deixa (b) e (c) visíveis; por isso as recomendações acima vêm marcadas pelo tipo.
- **Um padrão de gravar (TG):** o que está na lista grava na hora (o interruptor); o que pede reflexão (efeito, parâmetro, exceção, acesso) mora no detalhe, com um botão "Gravar".

### Gaps
- Não testei contraste de cor nem o tema escuro; a recomendação de cor é pela diretriz, não por medição.
- O glossário de 5 palavras é sugestão; precisa da decisão do dono (vira arquivo em `docs/decisoes/` se aceito).

---

## As 10 correções de maior impacto (ordenadas)

### Takeaway
As dez abaixo tiram a maior parte da carga com a menor perda de valor: quase todas movem coisas para a segunda camada, unificam palavras e cores, ou cortam repetição. Nenhuma corta funcionalidade. Ordem por impacto (quantas telas e quantos usuários melhoram, e quanto da reclamação do dono resolvem); a complexidade vai como baixa, média ou alta, sem horas.

### Cited Findings
- As evidências e os princípios de cada item estão nas telas acima; cada linha cita a seção.

### Inferences
| # | Tipo | Correção | Onde | Por que (princípio) | O valor fica onde | Complexidade |
|---|---|---|---|---|---|---|
| 1 | [LAYOUT] | **Cartão de regra com 4 coisas** (nome, interruptor, efeito em texto, quebras só se > 0); o resto num painel lateral ou página da regra | Regras (Tela 3) | H8, PD, CA, MT; resolve a queixa literal do dono | Por que existe, norma, como confere, parâmetros, exceções, rastro, modelos: a um clique | Média |
| 2 | [CONTEÚDO] | **Duas frases por regra no catálogo** (a do usuário e a técnica, em campos separados, também no DESCREVER de cada classe); tirar a frase repetida das 19 regras L, os códigos da F01, os nomes de tabela e função da L06, L11 e L19, e corrigir os acentos da L19 | `ZAIG_REGRA` e as classes de regra; aparece em Regras, Investigação e Painel | H6, H8, princípio "zero código" das dores; medida da revisora | A frase técnica fica inteira, no detalhe técnico | Baixa (é dado), média com o DESCREVER |
| 3 | [CALIBRAÇÃO] | **Usuário compartilhado vira um achado por IA, não 3 pontos por chamada**; pontos e limiar medidos num dia de uso como critério de aceite (RXTIEZZI: 371 pontos em 24 h contra limiar 10) | Motor do Raio-X (P02); aparece no Painel, Investigação e Monitor | AF; meta de ~1 aviso imediato por pessoa por semana (inferência das dores) | O fato continua visível: um aviso por IA, com a ação "dar um usuário técnico" | Média |
| 4 | [LAYOUT] | **Agrupar as regras pelo que protegem**, recolhidas, com o filtro inicial "Pedem atenção" | Regras (Tela 3) | IS, FB, padrão seguro | Porta/Log/Por fora vira filtro; "Todas" a um clique | Média |
| 5 | [LAYOUT] | **Tirar os 6 indicadores e o gráfico do topo de Regras** e encolher os modelos a uma linha "Modelo ativo: Essencial · Ver os modelos" | Regras (Tela 3) | OVP, DB; a primeira regra sobe para a dobra | Os números ficam no Painel; os modelos numa aba/diálogo | Baixa |
| 6 | [LAYOUT] | **Mapa de cor único e uma caixa do "por quê" neutra em todo o produto:** vermelho = pede alguém; contagem neutra; barrada não é vermelha; a explicação sem cor negativa, só no detalhe | Todas | SC, AF, H4, VH | Nenhum dado muda; muda o que salta aos olhos | Baixa |
| 7 | [CONTEÚDO] | **Glossário de 5 palavras** (barrada, alerta, escondido, caso, pede você) aplicado aos textos, i18n e catálogo | Todas | H4 | Os mesmos números, com o mesmo nome | Baixa (é texto), média para revisar tudo |
| 8 | [LAYOUT] | **No Painel, trocar a repetição por ação:** sai a subfrase que repete os indicadores; entram até 3 ações com botão (e a nota quando existir) | Painel (Tela 1) | OVP, Secure Score, MT | Casos e linha do tempo a um clique, na Investigação | Média (as ações dependem do motor) |
| 9 | [LAYOUT] | **IAs e agentes: a operação na frente, a configuração atrás;** cartão de IA com 5 coisas; o aviso do usuário compartilhado uma vez, com "Corrigir as 6" | IAs e agentes (Tela 2) | AF, CA, H8; 46 botões, 26 campos, 19 diálogos (revisora) | O acesso, a validade e o uso na ficha, que já é boa; os assistentes como estão | Média |
| 10 | [LAYOUT] | **Juntar os casos num lugar só** (Investigação com filtro), tirar o Monitor do caminho do usuário, e mover "Funções" e "Categorias" para "Como o produto classifica" | Monitor, Painel, Regras (Telas 5 e 7) | H4, OVP, PD | Tudo continua existindo, num lugar só e na camada certa | Média |

Os códigos de regra e os nomes técnicos fora da superfície (que era um item à parte) se resolvem por dois deles juntos: o 2 (o texto do catálogo) e o 1/8 (o detalhe técnico a um clique na tela). **A ordem de fazer pode diferir da ordem de impacto:** o 2 e o 3 não dependem de tela nenhuma, e sem eles o redesenho do layout mostra um texto ainda técnico e uma lista de casos ainda inflada. A sugestão é começar por eles.

**O que replicar do assistente em todas (a regra por trás das dez):** uma pergunta por tela; escolhas prontas com nome de negócio; cartões iguais de 3 a 5 partes; uma decisão visível por vez; o padrão seguro já escolhido; a frase pronta antes do compromisso; cor só na seleção e no que pede alguém.

### Gaps
- A ordem é por julgamento heurístico, sem teste com usuário nem telemetria de uso (o produto ainda não tem uso real, segundo o mapa); o primeiro cliente deveria confirmar 1, 2 e 8 com um teste de tarefa ("ache a regra que protege salário e desligue-a para o robô X até sexta").
- As fontes do SAP Design System foram lidas por resumo de busca (HTTP 403 na leitura direta); o texto exato pode mudar com a versão.
- Não avaliei acessibilidade (leitor de tela, teclado) nem o tema escuro.
- A medida da revisora é preliminar (versão 1.1) e diz que será refeita sobre a régua desta avaliação; os números dela (39 cartões, 46 botões, 371 pontos) foram usados como ela os mediu, sem eu conferir no S/4. Ela cita um futuro `docs/UX_PRINCIPIOS.md` como a régua; esta nota é insumo para ele.

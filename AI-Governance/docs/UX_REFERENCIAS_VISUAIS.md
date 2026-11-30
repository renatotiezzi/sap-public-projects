# As referências visuais: rico e calmo ao mesmo tempo

Entregável: A008

Versão 1.1 · 26/11/2026

**A pergunta.** Quais telas de produtos de segurança, governança e da própria SAP conseguem ser **ricas** (gráfico, número com ícone e tendência, cartão, cor de estado, frase de negócio no topo) e **calmas** (sem repetição, sem código técnico, sem o mesmo aviso em todo cartão, sem rolagem dentro da página) ao mesmo tempo? E o que exatamente cada uma faz para chegar lá? A resposta segue a decisão do dono: **a tela continua rica; tira-se o excesso, não os elementos visuais** ([a decisão](decisoes/2026-11-26-a-tela-continua-rica-tira-o-excesso-nao-os-elementos-visuais.md)). É a base visual do to be por tela, junto com [a régua](UX_PRINCIPIOS.md) (o E18 e o C0 eliminatório) e com [o estudo de riqueza da revisão](../funcional/UX_ESTUDO_RIQUEZA.md), que traz a ciência de por que a tela pobre também perde.

**Como ler.** **[Guia]**: documentação oficial (SAP Design System, UI5 SDK, Microsoft Learn, help dos produtos). **[Fornecedor]**: página de produto, blog ou imagem de marketing. **[Voz do usuário]**: avaliação de quem usa. **[Inferência]**: leitura nossa da imagem ou do texto. **"Vi"** quer dizer que a captura foi aberta e olhada nesta pesquisa; **"só texto"**, que a página descreve a tela mas a imagem não foi vista. O `sap.com/design-system` recusa a leitura automática (HTTP 403); as páginas foram lidas no navegador. Os detalhes de cada referência, com todas as URLs, estão nas notas: [os pares de segurança](../.local/pesquisa/research_notes/Referencias%20visuais/pares_de_seguranca.md) e [o Fiori e os painéis](../.local/pesquisa/research_notes/Referencias%20visuais/fiori_e_paineis.md).

---

## 1. Em uma página: os dez gestos de quem é rico e calmo

Nenhuma das telas boas é pobre. Todas têm números grandes, gráficos, ícones e cor. O que as acalma é um conjunto pequeno de gestos que se repete de um fornecedor para outro:

| # | O gesto | Quem faz (vi a captura) | O que tira de excesso sem tirar riqueza | Princípio da régua |
|---|---|---|---|---|
| 1 | **Um número herói por cartão**, com uma linha que diz o que ele significa | Agent 365, Secure Score, Signavio | O mesmo número em dois lugares | E1, E12 |
| 2 | **A cor é pequena e só de estado**: filete ao lado do número, ponto, faixa lateral, chip de tendência; o cartão fica neutro | Secure Score (filete de 3 px), Agent 365 (ponto), Cloud ALM (faixa à esquerda), Linear (ponto e uma palavra) | O cartão inteiro pintado; o vermelho em tudo | E6 |
| 3 | **Todo número é um link para a lista já filtrada** | Agent 365 ("one-click filter"), Compliance Manager (só texto), Drata | O número que é beco sem saída | E12 |
| 4 | **Os 3 primeiros e "ver todos"**; o cartão nunca rola por dentro | Agent 365 ("Top actions for you"), Secure Score (8 linhas), Purview (2 recomendações); o Fiori limita a 5 itens com "5 de 40" | A lista com rolagem própria | E1, E3 |
| 5 | **O detalhe abre num painel lateral**, com anterior e próximo, sem trocar de página | Defender XDR, Agent 365 (Risk details), Drata | O cartão que carrega o detalhe inteiro | E3 |
| 6 | **Agrupar o que tem a mesma causa ou a mesma correção** | Wiz (264 achados numa issue só; a combinação tóxica), Agent 365 (risco em Alto, Médio e Baixo, em grupos que fecham) | O mesmo aviso em N cartões | E10 |
| 7 | **O resolvido some ou encolhe** | Purview (a recomendação concluída sai), Drata (o framework em 0% não aparece), Cloudflare (o insight intencional é arquivado) | O cartão "tudo certo" gritando igual ao problema | E9 |
| 8 | **O mesmo esqueleto em todo cartão**, e um destaque por vez | Agent 365 (título, número, frase, top 3, um botão); o nosso assistente (13 cartões iguais) | Os 9 tipos visuais misturados no cartão de regra | E17 |
| 9 | **A riqueza vem do ícone e do micrográfico, não do texto** | Vanta (anel de progresso do tamanho de um ícone), Wiz (nó com ícone), Agent 365 (avatar do agente) | O parágrafo técnico no cartão | E3, E8, E18 |
| 10 | **Uma frase de negócio no topo e o período escrito uma vez** | Agent 365 ("Last 30 days"), Cloudflare ("Last 24 hours"), My Home do S/4 (a faixa da saudação) | O período e a explicação repetidos por cartão | E2 |

**A regra do Fiori que resume a lista** [Guia]: na Overview Page, "cada cartão precisa agregar valor ao usuário, e não só repetir informação já oferecida em outro cartão" ([SAP, Overview Page](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page)). Ela vale como critério de aceite de toda tela de entrada: **nada se repete; nada rico sai.**

---

## 2. O modelo de casa: o assistente "Criar uma regra"

O dono chamou o assistente de sensacional, e a revisão o percorreu no S/4 nos 4 passos, sem gravar ([os prints](evidencias/2026-11-26-telas-as-is/): `assistente-1-o-que-a-ia-faz.jpg` a `assistente-4-como-a-regra-fica.jpg`). O que ele faz, nas palavras da análise da revisão [Evidência]:

1. **Mostra 13 cartões ao mesmo tempo e é calmo.** O que acalma é a uniformidade: o mesmo esqueleto (ícone, nome de negócio, uma frase, a seleção), o mesmo tamanho, o mesmo peso e nenhuma cor competindo. O único destaque é a borda azul da seleção. O cartão de regra de hoje mistura cerca de 9 tipos visuais. **O problema é a heterogeneidade, não a densidade** (E17).
2. **Reconhece em vez de fazer lembrar:** escolhe-se num cartão, nunca se digita tabela.
3. **Fala a língua do comprador** ("como a segregação de funções do GRC").
4. **O vazio vale sempre**, e há atalhos prontos ("Fora do expediente (20h às 7h)", "O dia todo").
5. **"Como a regra fica" é o elemento mais rico:** a frase pronta e "nos últimos 7 dias teria pego 11 chamadas de 1 IA", com exemplos reais. Liga a tela ao motor e prova antes de agir.
6. **O botão principal só acende quando dá para concluir.**

Os pares confirmam o mesmo desenho: o Agent 365 tem cartões de esqueleto idêntico, e o Purview simula a política antes de impor (ver as notas). **O to be de cada tela copia o assistente:** cartões iguais, um destaque por vez, o "teria pego" como prova.

---

## 3. Tela por tela: o que olhar e o que copiar

Cada tela traz o print de hoje ([as telas as is](evidencias/2026-11-26-telas-as-is/README.md)), a riqueza que fica, as referências e os controles UI5 que já entregam a riqueza sem desenvolvimento próprio. O que é excesso e o que é riqueza, elemento por elemento, sobre cada print, está na análise da revisão ([UX_ANALISE_DAS_TELAS](../funcional/UX_ANALISE_DAS_TELAS.md)).

### 3.1 Painel ("está tudo bem?")

- **Hoje** (`painel.jpg`): a frase do dia em faixa rosa com ícone de alerta, 4 números com ícone e tendência, o gráfico por hora clicável, a lista das IAs com rolagem própria. **Fica:** a frase, os 4 números, o gráfico, os cartões das IAs com a cor de estado. **Sai:** a segunda linha da frase que repete os números, a rolagem dentro da lista, o rosa de erro na frase quando o dia não pede ação.
- **As referências:**
  - **Agent 365, visão geral** (vi; [a imagem](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent365-overview-agents-at-risk-card.png)) [Guia]: uma faixa de 4 números grandes, cada um com uma linha que explica e um botão; abaixo, "Top actions for you" em 4 cartões de mesmo esqueleto: **número herói, uma frase, os 3 itens principais com o valor à direita, um botão**. A cor aparece só no chip de tendência. **Copiar o cartão de ação**: "IAs que passaram da regra: 1 · Robô de madrugada pediu cadastro de cliente · Ver".
  - **Secure Score** (vi; [a imagem](https://learn.microsoft.com/en-us/defender-xdr/media/secure-score-home-page.png)) [Guia]: a nota em percentual com a linha do histórico embaixo, barras por categoria, a comparação com organizações parecidas. **Copiar o filete de cor ao lado do número** e a comparação ("você contra o esperado").
  - **My Home do S/4** (vi; [a página](https://www.sap.com/design-system/fiori-design-web/v1-148/discover/sap-products/sap-s4hana-only/s4hana-product-home-page-my-home)) [Guia]: a saudação numa faixa própria no topo, a linha de números com micrográfico e os cartões com gráfico abaixo. **É o desenho do nosso Painel**, dentro do próprio S/4.
  - **Overview Page** (vi o "Procurement Overview"; [a página](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page)) [Guia]: cartão de número com alvo, desvio e rosca; cartão de tabela com valor em cor semântica; cartão de lista com barra de progresso.
- **Os controles UI5** [Guia, conferidos no SDK 1.154]: `sap.f.DynamicPage` com a frase no `DynamicPageHeader` (recolhe ao rolar); os 4 números como `sap.f.Card` com `sap.f.cards.NumericHeader`, que já traz **número, tendência, cor de estado, até 2 indicadores extras ("meta", "ontem") e um `LineMicroChart` de 24 horas**; o gráfico por hora em `VizFrame` (até 4 linhas, mesma unidade); as IAs em `sap.m.List` com a faixa lateral `highlight` e o `ObjectStatus`, até 5 itens com "5 de N".
- **Riqueza que acrescenta** [Inferência]: o micrográfico de 24 horas dentro de cada número e a comparação com o dia anterior em número absoluto, não em percentual (ver os contraexemplos).

### 3.2 Regras (o catálogo)

- **Hoje** (`regras-topo.jpg`, `regras-cartoes.jpg`): 6 números e o gráfico, 4 cartões de modelo, depois cerca de 40 cartões agrupados por tema (Identidade, Onde...), cada um com borda de cor no topo, interruptor, chips de efeito, caixa amarela "Por que existe" com a norma, parâmetros, "Quebrada 116 vezes em 7 dias" em vermelho, chip de exceção, última mudança. **Fica:** o cartão, a borda de cor de estado, o ícone do tema, o interruptor, o "Por que existe" com a norma (no detalhe ou numa linha), o sinal de quebras. **Sai:** os 9 tipos visuais no mesmo cartão, o texto técnico ("Como a porta confere"), o "de fábrica · antes R02", os parâmetros na superfície, o vermelho no número de quebras.
- **As referências:**
  - **Vanta, Frameworks** (vi as duas capturas pela [página](https://help.vanta.com/en/articles/11345369-framework-details-page)) [Guia]: ao lado de cada percentual, **um anel de progresso do tamanho de um ícone**; chip de estado; o mais urgente no topo; as categorias numa coluna à esquerda; as ações raras no menu "…". **Copiar o anel no cabeçalho de cada tema** ("8 de 9 ligadas") e o urgente no topo.
  - **Purview DSPM for AI** (vi; [a imagem](https://learn.microsoft.com/en-us/purview/media/example-dspm.png)) [Guia]: o cartão tem **uma frase de ação como título, um mini gráfico e um botão**, e a recomendação concluída sai da visão geral. **Copiar a frase como título** e a regra em dia que não grita.
  - **Wiz, Posture Issues** (vi pela [página](https://www.wiz.io/blog/introducing-posture-issues-transform-security-findings-into-actionable-outcomes)) [Fornecedor]: muitos achados com a mesma correção viram **um só**. **Copiar**: quando duas regras falham na mesma IA, isso aparece uma vez.
  - **Cloudflare** ([AI Gateway](https://developers.cloudflare.com/changelog/post/2026-02-19-ai-dashboard-experience-improvements/), vi a faixa de métricas) [Guia]: 4 números numa só caixa com divisórias e o período no título; o insight que é intencional se **arquiva**. **Copiar o "arquivar porque é intencional"** como o gesto de exceção da regra.
- **Os controles UI5** [Guia]: `sap.f.GridContainer` com `sap.f.Card` por regra, o mesmo esqueleto em todos; `RadialMicroChart` ou `HarveyBallMicroChart` para "ligadas de um total" no cabeçalho do tema; `ObjectStatus` só para a exceção; um micrográfico de coluna de 7 dias no sinal de quebras; os temas como grupos que fecham (ou `IconTabBar` com contagem); o detalhe no layout de colunas flexíveis (`sap.f.FlexibleColumnLayout`).

### 3.3 IAs e agentes (o inventário)

- **Hoje** (`ias.jpg`): a frase, 5 números, as abas, o aviso do usuário compartilhado, os cartões de IA com o acesso inteiro e o mesmo aviso amarelo em vários cartões. **Fica:** a frase, os números com ícone, as abas, os cartões com ícone e cor de estado, o aviso do usuário compartilhado (uma vez). **Sai:** o aviso repetido em cada cartão, a lista inteira de tabelas no cartão, a configuração da porta no meio da operação.
- **As referências:**
  - **Agent 365, Registry e painel de risco** (vi; [a lista](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent-registry.png), [o painel](https://learn.microsoft.com/en-us/microsoft-agent-365/admin/media/agents/agent-risk-details-pane.png), [o mapa](https://learn.microsoft.com/en-us/microsoft-365/media/agents/agent-map.png)) [Guia]: 4 contadores no topo que **filtram com um clique**; o ícone colorido de cada agente dá a riqueza; a coluna "Risks" mostra só a contagem e abre o **painel lateral** com Alto, Médio e Baixo em grupos que fecham, cada sinal com a fonte; a alternância **lista normal e compacta**; o mapa em bolhas por plataforma. **Copiar o contador que filtra e o risco no painel lateral.**
  - **SAP AI Agent Hub** (vi a imagem de marketing; [a página](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html)) [Fornecedor]: abas Dashboards, Inventory e Reports; cartões com contagens e **uma rosca por cartão**; o funil Descoberta → Inventário → Verificado. É o vizinho direto: o cliente que o tiver vai comparar.
  - **Cloud ALM Health Monitoring** (vi, prints de 2021; [a página](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/health-monitoring.html)) [Fornecedor]: **a faixa fina de cor à esquerda** da linha, e o que está bem diz só "Available".
- **Os controles UI5** [Guia]: `IconTabBar` com contagem nas abas; cartões ou `sap.m.List` com `highlight`; `BulletMicroChart` para o "pode contra fez" (nesta versão por ferramenta, "usou 2 de 5 ferramentas"; por tabela só lendo a autorização SAP do usuário técnico, a pergunta 6 da [aprovação das telas](../funcional/APROVACAO_DAS_QUATRO_TELAS.md)), só com cores semânticas; o aviso uma vez numa `MessageStrip` com a ação em lote.

### 3.4 Investigação (uma IA por vez)

- **Hoje** (`investigacao.jpg`): a lista de sujeitos à esquerda, a frase do topo, 4 números, "o que pede atenção". É a tela mais limpa (7 de 10 para a revisão). **Fica:** tudo isso. **Sai:** o vermelho ou rosa em 7 de 8 sujeitos (é calibração do motor, a P02), os códigos L.. no texto.
- **As referências:**
  - **Defender XDR, incidente** (vi; [o painel lateral](https://learn.microsoft.com/en-us/defender-xdr/media/investigate-incidents/incident-side-panel.png), [o resumo](https://learn.microsoft.com/en-us/defender-xdr/media/investigate-incidents/incident-summary.png)) [Guia]: o resumo em **4 cartões** (o que aconteceu, quem foi tocado, a linha do tempo, a evidência), as propriedades à direita, a severidade em 3 barrinhas, e na fila o painel lateral com **anterior e próximo** para passar de um caso ao outro sem abrir a página. **Copiar os 4 cartões e o anterior e próximo entre IAs.**
  - **Wiz, Security Graph** (vi pela [página](https://www.wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk)) [Fornecedor]: o risco como **um caminho em linha de nós com ícone**, em que só o nó que importa leva cor e cada camada ganha uma frase curta. **Para nós: pessoa → IA → o que ela pediu (a ferramenta e a tabela) → dado sensível**, com a frase de negócio em cada passo. É o elemento rico novo de maior valor para a Investigação [Inferência].
  - **Signavio Process Intelligence** (vi a imagem de marketing; [a página](https://www.sap.com/products/business-transformation-management/process-mining.html)) [Fornecedor]: cada número grande colorido pelo alvo, com **a meta em cinza pequeno acima**. **Copiar para os 4 números.**
  - **Linear** (vi; [a página](https://linear.app/docs/initiative-and-project-updates)) [Fornecedor]: o estado é **um ponto de cor e uma palavra**; o resto é frase normal.
- **Os controles UI5** [Guia]: `DynamicPage` ou `ObjectPageLayout` com os 4 números como facets de valor-chave ou de micrográfico; um filtro visual `InteractiveBarChart` de 3 barras acima da lista ("os motivos que mais pedem atenção"), que **só filtra**; "o que pede atenção" com até 5 itens; `IllustratedMessage` com `SimpleCheckMark` em tamanho pequeno quando nada pede atenção, mantendo os números do período (E9).

---

## 4. Os contraexemplos: rico, mas barulhento

| O que | Onde (vi) | Por que não | O certo |
|---|---|---|---|
| Faixa vermelha em quase todo cartão | Cloud ALM Integration Monitoring, 2022 [Fornecedor] | É o "mesmo aviso em todo cartão" | A cor só no cartão que pede ação |
| Variação percentual sobre base pequena ("↗2167%") | Drata [Guia: a própria documentação admite] | O número assusta e não informa | A variação em número absoluto ("+12 desde ontem") |
| Seta vermelha para toda queda, inclusive custo e erros | Cloudflare [Inferência sobre o print] | Cair pode ser bom | A cor da tendência segue "bom ou ruim", não "subiu ou desceu" |
| Painel que o usuário monta sozinho | Snyk (só texto) [Guia] | Transfere a curadoria ao usuário | A tela opinativa, que já responde "está tudo bem?" |
| Oito widgets numa tela | Drata [Guia] | Passa dos grupos que o olho segura | Até 4 grupos, cada um rico (E1) |
| Mensagem com contagem técnica ("'Critical': 2, 'Warning': 0…") | Cloud ALM Health [Fornecedor] | Texto de máquina na tela do gerente | A frase de negócio e o número no lugar dele |
| Fundo de faixa saturado e tile todo vermelho | Datadog executive [Fornecedor] | Cor de área grande disputa com tudo | Pintar o número, não o fundo (Grafana, "color mode: value") |

---

## 5. Os limites que o Fiori já dá

Os limites abaixo são do guia oficial (Fiori for Web v1.148) e servem como medida pronta para o to be [Guia]:

| Elemento | Limite | Controle |
|---|---|---|
| Overview Page | Pelo menos 3 cartões, de tipos diferentes; nenhum repete outro; nada de tile; layout fixo até 5 colunas | `sap.ovp` ou `sap.f.GridContainer` |
| Cartão analítico | Até 4 pontos e 2 séries; linha com até 4 linhas, mesma unidade; rosca com até 4 fatias | `sap.f.Card` + `NumericHeader` + `VizFrame` |
| Cabeçalho numérico | Até 2 indicadores extras; tendência, estado e micrográfico no próprio controle | `sap.f.cards.NumericHeader` |
| Cartão de lista | Até 5 itens padrão ou 3 estendidos, com "5 de 40"; quem quer tudo vai ao app | `sap.m.List`, `ObjectListItem` |
| Cartão de tabela | Até 3 colunas por 3 linhas | `sap.m.Table` |
| Micrográfico | Até 320 × 94 px; não interativo; o bullet e o de coluna só em cores semânticas; o de linha recomenda uma linha | `sap.suite.ui.microchart.*` |
| Gráfico interativo | Só para filtrar, nunca só para mostrar | `InteractiveBarChart`, `InteractiveDonutChart` |
| Página analítica (ALP) | Até 3 números no título | Fiori elements ALP |
| Facet de formulário | Até 5 pares rótulo-valor | `sap.uxap` |
| Cor semântica | Só quando tem significado; nunca decoração; sempre com texto; o ícone reforça o texto, não traz informação nova | `ValueState`, `ObjectStatus`, `highlight` |
| Estado vazio | Ilustração com título e descrição, nunca ilustração sem mensagem | `sap.m.IllustratedMessage` |
| My Home | Até 10 cartões de insights; os números numa linha | — |

Uma leitura nossa [Inferência]: **quase toda a riqueza que o dono quer já vem pronta no UI5**, sem desenvolvimento próprio: o número com tendência, cor e micrográfico (`NumericHeader`), a faixa de estado (`highlight`), o anel e o harvey (`RadialMicroChart`, `HarveyBallMicroChart`), o "tudo certo" ilustrado (`IllustratedMessage`). O to be não precisa de componente novo; precisa de disciplina no uso.

---

## 6. Lacunas

- Não vimos: a tela do console da CrowdStrike, o Compliance Manager e o Security Insights da Cloudflare (só texto), o Snyk (só texto), Joule e SAP Build home, SAP Analytics Cloud, Stripe e Apple Health. A documentação da Wiz exige login; as capturas dela vieram do blog.
- Os prints do Cloud ALM são de 2021 e 2022; o visual atual pode ser outro.
- As imagens da Vanta e da Drata têm endereço que expira; ficou só a página.
- Nenhuma referência foi testada com um gerente de SAP; as cópias propostas são hipótese até o teste com usuário da [régua](UX_PRINCIPIOS.md) (seção 4).

---

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 26/11/2026 | As referências visuais: os dez gestos, o modelo de casa (o assistente), as referências por tela com os controles UI5, os contraexemplos e os limites do Fiori |
| 1.1 | 26/11/2026 | O "pode contra fez" fica por ferramenta nesta versão (a `ZAIG_PERMIS.ALVOS` está vazia no S/4); o caminho do risco usa o que a porta grava |

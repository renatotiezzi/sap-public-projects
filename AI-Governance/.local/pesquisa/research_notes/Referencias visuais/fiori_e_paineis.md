# Referências visuais: Fiori e painéis ricos e calmos

Pesquisa de 26/11/2026. Pergunta: que referências mostram telas **ricas** (gráfico, número com ícone e tendência, cartão, cor de estado, frase de negócio no topo) e **calmas** (sem repetição, sem código técnico, sem o mesmo aviso em todo cartão, sem rolagem dentro da página), dentro do que o SAP UI5/Fiori permite construir?

Legenda: **[Guia]** = diretriz oficial (SAP Design System, UI5 SDK); **[Fornecedor]** = material do fabricante (página de produto, help, blog); **[Voz do usuário]** = relato de quem usa; **[Inferência]** = conclusão minha a partir das fontes.
"Vi o print" = abri a imagem no navegador nesta pesquisa. Versão das diretrizes lida: **SAP Fiori for Web v1.148** (o site redireciona v1-142 para v1-148). UI5 conferido no SDK: **1.154.0**.

Observação de método: o `www.sap.com/design-system` devolve **403 para busca automática (WebFetch)**; as páginas foram lidas no navegador embutido. As páginas de Health Monitoring do SAP Learning deram 404.

---

## 1. Diretrizes SAP Fiori (o que dá para construir)

### 1.1 Overview Page (OVP) — o "está tudo bem?" de um papel
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page
- Print (vi): https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page/media_10987990b7b041e44a914b702aa39e51da4b32342.png — "Procurement Overview": cartão de KPI com número grande (50.74 M) + alvo e desvio + donut; cartão de tabela com valores em cor semântica; cartão de lista com barra de progresso; cartão de despesas com 21.83 K e colunas real x orçamento.
- O que é **[Guia]**: página por papel, feita de cartões, sobre o layout de Dynamic Page (título + filtro opcional). Implementada com SAP Fiori elements.
- Quando usar **[Guia]**: visão de entrada de um domínio/papel; informação de pelo menos dois apps; formatos diferentes (gráfico, lista, tabela) na mesma página; **pelo menos 3 cartões, e não todos do mesmo tipo**.
- Quando não usar **[Guia]**: só para lançar apps (use o launchpad); um objeto só ou menos de 3 cartões (use Object Page).
- Limites e regras **[Guia]**:
  - "Each card must bring added value to the user, and not just repeat information already offered on another card." (contra a repetição)
  - Só cartões na página; "Never add tiles."
  - Layout fixo: até **5 colunas** de cartões (letterboxing). Layout redimensionável: colunas ilimitadas; largura em passos de 20 rem; colunas por largura de janela: 656–975 px = 2; 976–1359 = 3; 1360–1679 = 4; 1680–1999 = 5.
  - Top tips: decidir conscientemente o número de cartões; destacar o importante com cor semântica e cartões maiores; mistura equilibrada de tipos; ordem deliberada ("bigger cards and cards at the top" são lidos como mais importantes); agrupar temas parecidos; texto acionável em voz ativa; consistência semântica ("Urgent" sempre com cor).
  - Integration cards **não** podem ser consumidos pela OVP (nota da própria página).
- Controle UI5: Fiori elements `sap.ovp` (OVP). Em freestyle: `sap.f.GridContainer` + `sap.f.Card` / `sap.ui.integration.widgets.Card`.
- Modela: **Painel** (inteiro).
- Copiar: a regra "cada cartão agrega valor, não repete outro" vira critério de aceite do Painel.

### 1.2 Cartões da OVP (anatomia e tipos)
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page-ovp/overview-page-card/usage
- **[Guia]** Cabeçalho obrigatório (título de 1–2 palavras = "ponto de vista" do cartão; subtítulo opcional, 1 linha), conteúdo obrigatório, rodapé só no quick view. Contador "5 of 40" à direita, some quando tudo cabe. Cabeçalho inteiro é clicável e leva ao app de origem. Datas relativas ("Today"), números curtos ("1K"). Intervalo de atualização: "the shorter the refresh interval, the more disruptive it is". **View switch** (select dentro do cartão) reduz o número de cartões parecidos e "avoid repeating information".
- Tipos: Analytical, List, Bar Chart List, Link List, Table, Stack | Quick View, Custom (custom só se nenhum padrão serve).

| Cartão | URL | Limite que a diretriz dá | Controle UI5 |
|---|---|---|---|
| Analytical card | https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/analytical-card | Largura 20 ou 25 rem; layout fixo: **até 4 pontos de dados e até 2 séries**; linha: **no máx. 4 linhas** e mesma unidade; donut: **no máx. 4 fatias** (resto em "Other"); coluna: 2 séries e 4 categorias; sem rodapé. Cabeçalho KPI: seta de tendência (opcional), valor KPI em cor semântica (obrigatório), alvo e desvio (obrigatórios), "não repetir o título do gráfico" no subtítulo. | OVP: `sap.ovp`; freestyle: `sap.f.Card` + `sap.f.cards.NumericHeader` + `sap.viz.ui5.controls.VizFrame` |
| List card | https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page-ovp/cards/overview-page-list-cards | Layout fixo: **no máx. 5 itens padrão ou 3 estendidos**; um só tipo de item por cartão; valor à direita em cor semântica. Bar chart list: usa comparison micro chart. Link list: no máx. 6 links. | `sap.m.ObjectListItem` / `sap.m.StandardListItem` |
| Table card | https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page-ovp/cards/overview-page-table-card | **No máx. 3 colunas x 3 linhas**, 3 linhas de texto por linha; data points com cor semântica. | `sap.m.Table` |
| Stack / Quick view | https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/overview-page-ovp/cards/overview-page-stack-card-quick-view-card | Object stream com **até 20 cartões**; o cartão de pilha não mostra conteúdo, só título, contagem e "20 of 42"; ações só no quick view. | OVP; freestyle: `sap.f.Card` em `sap.m.Carousel`/diálogo |

- Modela: **Painel** (cartões), **IAs e agentes** (list card com valor semântico à direita), **Investigação** ("o que pede atenção" como list card de no máx. 5 itens).
- Copiar: o limite de 5 itens por lista e o contador "5 de 40" que leva à lista completa, em vez de rolar dentro do cartão.

### 1.3 Integration Cards (`sap.ui.integration.widgets.Card`)
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/cards — Card Explorer: https://ui5.sap.com/test-resources/sap/ui/integration/demokit/cardExplorer/index.html (respondeu 200).
- **[Guia]** Cabeçalho default ou **numeric header**: título, subtítulo com unidade, valor numérico (KPI), **até 2 indicadores adicionais** ligados ao KPI, detalhe abaixo do número (ex.: período). Tipos: List, Analytical, Table, Object, Timeline, Calendar, Component. Top tips: focar no conteúdo mais relevante; "Avoid unnecessary white space on the card"; sem branding próprio.
- **[Guia/SDK]** `sap.f.cards.NumericHeader` (UI5 1.154) tem as propriedades `number`, `scale`, `trend`, `state`, `details`, `detailsState`, `statusText`, ícone (`iconSrc`), e as agregações `sideIndicators` e **`microChart`** — dá para fazer o "número + ícone + tendência + mini gráfico" do KPI num controle padrão.
- Modela: **Painel** (os 4 KPIs) e **Investigação** (os 4 números).
- Copiar: os 4 KPIs do Painel como `sap.f.Card` com `NumericHeader` (número, `trend`, `state`, `sideIndicators` = "meta" e "ontem", `microChart` = linha de 24 h).

### 1.4 Dynamic Page header e KPI no título
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/page-layouts/dynamic-page-layout
- **[Guia]** Título com "key information / KPI" no meio, à esquerda; "KPI tags are only used within the analytical list page and worklist floorplans". Conteúdo do cabeçalho (`sap.f.DynamicPageHeader`) recolhe ao rolar (snap on scroll), pode ser fixado (pin); sem pin no celular ou quando o cabeçalho ocupa **mais de 60% da tela**. Não usar a dynamic page para pouca informação.
- Controle: `sap.f.DynamicPage`, `sap.f.DynamicPageTitle`, `sap.f.DynamicPageHeader`.
- Modela: **Painel** (a frase de negócio do topo no `DynamicPageHeader`) e **Investigação**.
- Copiar: a frase do topo + os KPIs no cabeçalho que recolhe ao rolar; a página rola uma vez só, nunca dentro de cartão.

### 1.5 Object Page header com KPIs (facets)
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page (seção Header Content)
- **[Guia]** Facets em linha, flutuando à esquerda, quebram de linha se não cabem. Tipos: Form (no máx. **5 pares rótulo-valor** por grupo), Plain text, Image, **Key value** ("highlight important data or KPIs": título + número grande; ícone ao lado do status só como reforço do texto, "not to add more information"), **Micro chart** (título, subtítulo, micro chart, rodapé com unidade; aceita bullet, column, line, comparison, delta, harvey ball, radial), Progress indicator, Rating. Sem limite numérico de facets escrito na página **[Guia]**; a regra é caber sem truncar.
- Controle: `sap.uxap.ObjectPageLayout` + `sap.uxap.ObjectPageDynamicHeaderTitle`; `sap.uxap.HeaderFacetPattern` / `sap.m.ObjectNumber`, `sap.m.ObjectStatus`.
- Modela: **Investigação** (cabeçalho da IA com os 4 números) e o detalhe de uma **IA**.
- Copiar: "ícone só como reforço do texto, não informação nova" (contra o excesso de ícones).

### 1.6 Micro charts (`sap.suite.ui.microchart.*`)
- Visão geral: https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/micro-chart
- **[Guia]** Para "tracking at a glance", não interativo; não usar para análise interativa nem dados extensos. Escolha por relação: ranking = comparison; comparação com alvo = bullet; tendência = line/area; valores = column; parte do todo = harvey ball (valor x total) ou **radial (um percentual)**; desvio = delta. "Never truncate numeric labels... hide it." Sem dados em célula de tabela: deixar a célula vazia.
- Por tipo **[Guia]** (todos com tamanho máx. 320 x 94 px, mín. 64 x 18 px):
  - Bullet (https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/bullet-micro-chart): real como barra, alvo como marcador; **só cores semânticas** no real.
  - Radial (…/radial-micro-chart): um valor percentual; para valor não percentual use progress indicator.
  - Harvey ball (…/harvey-ball-micro-chart): fatia x total, cor semântica por limiar ou paleta qualitativa.
  - Column (…/column-micro-chart): "strongly recommend" só cores semânticas; qualitativa = uma cor por gráfico; rótulos de início e fim.
  - Line (…/line-micro-chart): até 3 linhas, **recomenda 1**; com uma linha, cor semântica (verde acima, vermelho abaixo do limiar); focus points para destacar valores.
  - Interactive donut/bar/line (…/interactive-donut-chart etc.): **só para filtro visual na ALP** — "Do not use ... if you want to visualize data without using it for filtering"; barra com no máx. 3 valores, linha com 6 pontos, donut com 2 + "Other".
- Modela: **Painel** (linha de 24 h no KPI), **Regras** (radial/harvey de "regras ativas x total" por tema), **IAs e agentes** (bullet de uso x limite por IA).
- Copiar: no Painel, não usar `InteractiveDonutChart` para mostrar (é só filtro); para "parte do todo" usar `RadialMicroChart`/`HarveyBallMicroChart`.

### 1.7 Analytical List Page e filtro visual
- ALP: https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/analytical-list-page
- Visual filter bar: https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/visual-filter-bar
- **[Guia]** ALP serve para achar causa raiz por drilldown e agir no transacional; KPI tags no título: **no máx. 3 KPIs**, cada tag = rótulo, valor em cor semântica com escala, linha de criticidade da mesma cor; clicar abre o KPI card (alvo, desvio, evolução). KPIs não funcionam em tela menor que L. Filtro visual: gráficos de barra (3 barras), linha (6 pontos de tempo), donut (até 3 fatias). Resumo do filtro recolhido mostra até 5 filtros.
- Controle: Fiori elements ALP; freestyle: `sap.suite.ui.microchart.InteractiveBarChart` / `InteractiveLineChart` / `InteractiveDonutChart` num `sap.m.HeaderContainer`.
- Modela: **Investigação** (filtro visual por assunto/período acima da lista).
- Copiar: na Investigação, um filtro visual de 3 barras ("assuntos que mais pedem atenção") que filtra a lista abaixo, em vez de mais um cartão com o mesmo número.

### 1.8 Cores semânticas
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/ui-elements/how-to-use-semantic-colors (Morning Horizon: …/foundations/visual/colors/morning-horizon)
- **[Guia]** Cinco estados: neutral, positive (good), critical (warning), negative (error), information. "Only use a semantic color if you need to convey the meaning". Não usar para decoração. Cores de indústria (Indication01–10) só com convenção do setor e **sempre com texto**; só tabelas e object status suportam; não misturar as duas paletas; "overall color" segue uma hierarquia única.
- Controle: `sap.ui.core.ValueState`, `sap.m.ObjectStatus` (`state`, `inverted`, `icon`), `sap.m.ListItemBase.highlight` (faixa colorida na lateral do item, aceita MessageType ou Indication01–10 — conferido no SDK).
- Modela: todas as telas.
- Copiar: verde só onde o verde é a notícia; o "tudo bem" fica neutro e a cor sobra para o que pede atenção **[Inferência]**.

### 1.9 Estado vazio: Illustrated Message
- URL: https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message
- **[Guia]** Ilustração + título + descrição (obrigatórios) + ação opcional; tamanhos L, M, S, XS e Base (XS para tiles, cartões e células; S para cartões). Não usar como decoração; nunca ilustração sem mensagem; mensagem orientada a solução; "avoids cryptic error codes". Tamanho fixo só quando há vários vazios na página, para evitar rolagem.
- **[Guia/SDK]** `sap.m.IllustratedMessageType` (UI5 1.154) inclui `SuccessScreen`, `SuccessCheckMark`, `SuccessHighFive`, `SimpleCheckMark`, `NoTasks`, `NoData`, `NoEntries`, `NoSearchResults`, `NoFilterResults`, `NoChartData`.
- Modela: **Investigação** ("nada pede atenção") e **Painel** (cartão sem dados).
- Copiar: "Nada pede atenção agora" com `SimpleCheckMark` em tamanho XS dentro do cartão, em vez de um cartão vazio ou de um aviso repetido.

### 1.10 Densidade e My Home
- My Home (S/4HANA Cloud Public Edition): https://www.sap.com/design-system/fiori-design-web/v1-148/discover/sap-products/sap-s4hana-only/s4hana-product-home-page-my-home
- Print (vi): https://www.sap.com/design-system/fiori-design-web/v1-148/discover/sap-products/sap-s4hana-only/media_1ba528d1e1774eb9a37c79445d5d0659657009c98.png — faixa azul com saudação ("Hi Alex, great to see you again"), To Dos em cartões, News, Pages, Apps, Insights Tiles (KPI com micro chart, numa linha) e Insights Cards (gráficos).
- **[Guia]** Pages: no máx. 8; **Insights Cards: no máx. 10**; Insights Tiles: todas numa linha; Recently Used: até 30.
- **[Guia]** Densidade: interactive charts suportam cozy e compact; a OVP redimensionável alerta para espaço vazio; cartões de integração: "Avoid unnecessary white space". Não achei página própria de "card density" na v1.148 (as URLs testadas deram 404).
- Modela: **Painel** (banner com frase + linha de KPIs + cartões).
- Copiar: a frase do topo numa faixa própria (banner), separada dos cartões, como o My Home faz.

---

## 2. Produtos SAP que parecem ricos e calmos

### 2.1 SAP Cloud ALM — Health Monitoring
- URL: https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/health-monitoring.html
- Prints (vi, de 2021):
  - Overview: https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/health-monitoring/_jcr_content/sectionContainer/par/section_copy/par-section/row/item0/carousel_77641135_co/carouselItems_par/carouselitem/media_panel/image.v2adaptto.full_size.png — lista de serviços, cada linha com **faixa de cor à esquerda**, "Health 50 % / 81 % / 100 %" colorido e uma mensagem ("[Critical] 16 metrics in status…").
  - Detalhe: …/carouselitem_1650314901/media_panel/image.v2adaptto.full_size.png — tiles por métrica com faixa lateral de estado, harvey/radial pequeno, barras Ok/Warning/Error; o que está bem diz só "Available".
- Rico **[Fornecedor]**: saúde geral calculada pelo número de métricas em warning/critical; tiles por componente; histórico por métrica.
- Calmo **[Inferência]**: a cor fica numa faixa fina, não no cartão inteiro; o que está bem é texto curto. Contra: a mensagem repete contagens técnicas ("'Critical': 2, 'Warning': 0…") — isso é o excesso que queremos tirar.
- Modela: **IAs e agentes** (lista com faixa de estado) e **Investigação** (tiles por métrica).
- Copiar: `ListItemBase.highlight` (a faixa lateral) no lugar do aviso repetido em cada cartão.

### 2.2 SAP Cloud ALM — Integration & Exception Monitoring
- URL: https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/integration-monitoring.html
- Print (vi, 2022): …/integration-monitoring/_jcr_content/sectionContainer/par/section/par-section/carousel/carouselItems_par/carouselitem/media_panel/image.v2adaptto.full_size.png — cartões por sistema com tabela "Categoria / Count / Trend" (seta colorida), barra empilhada vermelho/laranja/verde de mensagens, exceções em vermelho, rodapé Quality/Alerts.
- **[Inferência]** Rico, mas não calmo: faixa vermelha em quase todo cartão (o "mesmo aviso em todo cartão"). Serve de **contraexemplo**.
- Copiar: só a seta de tendência ao lado da contagem.

### 2.3 SAP Signavio Process Intelligence
- URL: https://www.sap.com/products/business-transformation-management/process-mining.html
- Print (vi, imagem de marketing): https://www.sap.com/dam/application/shared/photos/misc/process-mining-process-mining-and-analysis-product-visualization.jpg/_jcr_content/renditions/original.adapt.1370_772.false.false.false.false.jpg/1777300732691.jpg — "Process Overview + Conformance Check": fluxo do processo à esquerda; à direita, widgets de KPI com título, "20 % Target" em cinza pequeno e **um número grande colorido pelo alvo** (15.26 % verde, 23.73 % vermelho).
- Calmo **[Inferência]**: um número por widget, o alvo em letra pequena cinza, a cor só no número.
- Modela: **Investigação** (os 4 números com alvo).
- Copiar: "número grande + alvo em cinza logo acima" = `NumericHeader` com `details` = "Meta: 20 %".

### 2.4 SAP AI Agent Hub (vizinho direto do AI Governance)
- URL: https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html
- Print (vi, composição de marketing): https://www.sap.com/dam/application/shared/graphics/bai-agent-hub-features-thumbnail-iv.png/_jcr_content/renditions/original.adapt.-1_1120.false.false.false.false.png/1777678160993.png — abas Dashboards / Inventory / Reports; cartões "AI Agent Discovery Items Status" (Review Needed, Linked 144, Rejected 27 + donut) e "Verification" (Verified 33, Invalid 10 + donut); "Session Health" (donut Success/Warning/Error); "AI Pipeline" (Discovery Inbox → Inventory → …).
- **[Fornecedor]** "vendor-agnostic command center" para descobrir, inventariar, governar e avaliar agentes, LLMs e MCP servers; registry, observação de telemetria ligada a resultado de negócio, verificação.
- Modela: **IAs e agentes** e **Painel**.
- Copiar: o funil "Descoberta → Inventário → Verificado" como linha de números com um único donut por cartão.

### 2.5 SAP S/4HANA My Home — ver 1.10 (print visto).

### 2.6 SAP Analytics Cloud (stories)
- URLs: https://learning.sap.com/courses/designing-stories-in-sap-analytics-cloud/exploring-best-practice-for-performance_b3ed4d28-5e83-4f37-b927-b7ecfccb1378 ; https://blogs.sap.com/2020/11/05/data-visualization-best-practices-in-dashboard-design-using-sap-analytics-cloud/
- **[Fornecedor]** Numeric point = indicador com um valor primário, cor por limiar. **[Voz do usuário]** (blog de membro, 2020): "regra dos 5 segundos" para o essencial.
- **Não vi print** (a página de produto https://www.sap.com/products/data-cloud/cloud-analytics.html só mostrou miniatura de vídeo).

### 2.7 Joule / SAP Build home
- **Não pesquisado a fundo nesta rodada; nenhum print visto.** Lacuna.

---

## 3. Painéis de referência fora da SAP (técnicas)

| Fonte | URL | Print | Técnica rica | Técnica calma | Tela | Copiar |
|---|---|---|---|---|---|---|
| Grafana, boas práticas **[Fornecedor]** | https://grafana.com/docs/grafana/latest/visualizations/dashboards/build-dashboards/best-practices/ | Não vi (imagens: https://grafana.com/static/img/docs/best-practices/drill-down-example.png) | Drilldown por hierarquia; RED/USE | "A dashboard should tell a story or answer a question"; mostrar só os servidores com problema; cor com limiar; evitar gráfico empilhado; não atualizar mais rápido que o dado muda | Painel | Cada cartão responde a uma pergunta escrita no título |
| Grafana, Stat panel **[Fornecedor]** | https://grafana.com/docs/grafana/latest/panels-visualizations/visualizations/stat/ | Não | Valor + sparkline de área atrás | Color mode "Value" (só o número) x "Background" (cartão inteiro); sparkline some se o painel é pequeno | Painel | Colorir o número, não o fundo do cartão |
| Datadog, executive dashboards **[Fornecedor]** | https://www.datadoghq.com/blog/datadog-executive-dashboards/ | Vi: https://web-assets.dd-static.net/42588/1776293847-datadog-executive-dashboards-executive-dashboard.png | Query value com sparkline e delta "vs previous hour"; grupos recolhíveis | Overview no topo; grupos recolhíveis; título como pergunta; notas com o limiar de "healthy". Contra: faixas de seção saturadas e um tile todo vermelho — rico mas barulhento **[Inferência]** | Painel | Delta x período anterior abaixo do número |
| Stripe Dashboard **[Fornecedor]** | https://docs.stripe.com/dashboard/basics ; https://support.stripe.com/questions/dashboard-home-page-charts-for-business-insights | Não vi | Home com widgets de gráficos; período e período de comparação escolhíveis | Usuário escolhe e reordena widgets; avisos importantes (disputas) no topo da home | Painel | Um seletor de "comparar com" único para a página, não um por cartão |
| Linear, project/initiative updates **[Fornecedor]** | https://linear.app/docs/initiative-and-project-updates | Vi: https://webassets.linear.app/images/ornj730p/production/3a1609dc34b766530571d44ac4a2da30f825ae4d-3598x2700.png | Saúde "On track / At risk / Off track" + texto da atualização | Um ponto de cor + 1 palavra; o resto é frase normal; atualização atrasada vira contorno tracejado/cinza, não alarme | Investigação, IAs | Estado em 1 palavra + frase de negócio, sem código |
| Apple Health, Summary **[Fornecedor]** | https://support.apple.com/104997 | Não vi | Highlights (frase + gráfico pequeno), Trends | "Highlights show your Health over time"; tocar abre o detalhe | Painel, Investigação | A frase do topo como "highlight": uma frase + um gráfico pequeno que a prova |

---

## 4. Por tela: controles UI5 e limites a respeitar **[Inferência a partir do Guia]**

| Tela | Controles | Limites que a diretriz dá |
|---|---|---|
| Painel | `sap.f.DynamicPage` (frase no `DynamicPageHeader`); 4 × `sap.f.Card` com `sap.f.cards.NumericHeader` (`number`, `trend`, `state`, `sideIndicators` ≤ 2, `microChart` = `LineMicroChart`); `sap.viz.ui5.controls.VizFrame` (linha por hora); lista de IAs em `sap.f.Card` com `sap.m.List` + `highlight` + `ObjectStatus`; `sap.f.GridContainer` | ≥ 3 cartões de tipos diferentes; nenhum repete outro; linha com ≤ 4 linhas e mesma unidade; lista ≤ 5 itens (fixo) com contador "5 de N"; KPI com alvo/desvio |
| Regras | `sap.f.GridContainer` de `sap.f.Card` por tema; `RadialMicroChart`/`HarveyBallMicroChart` (ativas x total); `ObjectStatus` só para exceção; `IconTabBar` ou `sap.m.SegmentedButton` para tema | Cor semântica só com significado; ícone só reforça texto; view switch em vez de cartões duplicados |
| IAs e agentes | `sap.m.IconTabBar` (abas com contagem); cartões ou `sap.m.List` com `highlight` (faixa de estado); `BulletMicroChart` (uso x limite) | Bullet só com cores semânticas; tamanho máx. 320×94 px; sem rolagem dentro do cartão |
| Investigação | `sap.uxap.ObjectPageLayout` ou `DynamicPage`; 4 key value / micro chart facets no cabeçalho; filtro visual `InteractiveBarChart` (3 barras) acima da lista; "o que pede atenção" como lista ≤ 5 itens; `sap.m.IllustratedMessage` (`SimpleCheckMark`, XS/S) quando nada pede atenção | Form facet ≤ 5 pares; KPI tags ≤ 3 (se usar o padrão ALP); interactive charts só para filtrar |

---

## 5. Lacunas
- Joule / SAP Build home e SAC: sem print visto.
- Prints do Cloud ALM são de 2021–2022 (tema escuro antigo); o visual atual pode ser outro.
- Não achei na v1.148 uma página própria de densidade de cartões; o que há está dentro das páginas de OVP e cards.

# O Fiori e o texto: onde as diretrizes da SAP ajudam ou atrapalham a intuição

Pesquisa de 27/11/2026, sobre as SAP Fiori Design Guidelines (sap.com/design-system, versões 1.142 a 1.154), o SAP Community e os blogs da SAP. A pergunta: o que a SAP diz sobre "ver e entender sem texto explicando", para os quatro apps UI5 freestyle do AI Governance.

**Como ler as fontes.** As páginas marcadas **[lida]** foram abertas e lidas por inteiro. As marcadas **[busca]** só foram vistas pelo trecho do buscador: as páginas de UX Writing (beta), de IA e Joule e de XAI pedem login no SAP ID, e não entrei com credencial. O conteúdo dessas páginas não foi conferido na íntegra.

## Resumo (5 linhas)

1. A SAP é a favor da tela sem explicação. A melhor mensagem é a que não precisa aparecer. O label não é texto de ajuda. O tooltip não serve para explicar. O SAP Companion não deve ser muleta de app mal desenhado. O subtítulo do tile não é para explicação.
2. A explicação, quando é necessária, sai da tela. Ela vai para o SAP Companion (uma camada por cima, aberta no "?" do launchpad) ou para a revelação progressiva: o popover, a seção e o "Mostrar mais".
3. A SAP puxa para mais texto em três pontos. A cor nunca vem sozinha: o status precisa de texto, ícone ou label. Todo campo tem label. O estado vazio tem título e descrição obrigatórios, até 3 frases.
4. O KPI do Fiori já é visual: o número grande com a cor semântica, a seta, a meta e o desvio, e o micro chart. Mas o cartão analítico exige subtítulo, ordenação, meta e desvio. São textos curtos, e eles são obrigatórios.
5. A crítica dos praticantes não é sobre o texto. É sobre os cliques e o genérico: as object pages longas, o app dividido em vários apps, e o Fiori elements que dá sempre a mesma "opção A".

---

## 1. O texto na tela e o microcopy

**Tom, tamanho e voz**
- O guia de UI text do Fiori é só convenção (caixa, pontuação, escolha de palavras) e não é exaustivo. Ele se apoia nas diretrizes gerais de escrita da SAP e foi escrito em inglês dos EUA. [[lida · UI Text Guidelines v1.154](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- O texto curto (label, título, value help) usa Title Case. A mensagem e a explicação usam sentence case. [[lida · UI Text Guidelines](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- O "por favor" é usado com parcimônia, e o "successfully" não se usa na mensagem de sucesso. O detalhe técnico vai para o texto longo, nunca para o curto. [[lida · UI Text Guidelines, seção Messages](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- A confirmação que o usuário vê com frequência usa a forma curta, fácil de varrer ("Approve order 12345?" no lugar de "Do you really want to…"). O Yes/No é evitado porque obriga a ler a frase inteira. [[lida · UI Text Guidelines, Message Box](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- O busy state é gráfico, não texto. O "Loading…" só entra quando o texto é inevitável. [[lida · UI Text Guidelines, Ellipsis](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- O guia novo de UX Writing (beta, para todos os produtos SAP) traz o princípio de que a melhor mensagem é a que não existe, porque o produto evita o problema antes. [[busca · UX Writing Guidelines – Basics v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/ux-writing/ux-writing-guidelines/basics)]

**O texto de instrução na página**
- O subtítulo do tile não serve para explicação ou dica, só para diferenciar apps parecidos. O motivo dado: a explicação costuma ser redundante e é cortada nas traduções. [[lida · UI Text Guidelines, Application names](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)] [[lida · Tile v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/tile/usage)]
- O label não é texto de ajuda: ele tem de ser curto, significativo e descritivo. O label longo não se resolve com quebra de linha. O placeholder não substitui o label, salvo em campo de busca. [[lida · Label v1.154](https://www.sap.com/design-system/fiori-design-web/v1-154/ui-elements/label/usage)]
- O "No data" padrão do UI5 deve virar um texto específico do objeto ("No matching products found"), com uma dica só quando o usuário precisa mudar um filtro para ver dados. [[lida · UI Text Guidelines, "No Data" texts](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)]
- Não achei regra explícita do tipo "não ponha parágrafo de instrução no topo da página". O que existe são as proibições por componente (tile, label, tooltip, Companion). Ver "O que não achei".

**O MessageStrip (Information/Hint)**
- Serve para a mensagem da página ou de uma seção, o status de um objeto ou um aviso. Não serve dentro de outro componente (célula, item de lista), nem para pedir decisão (para isso há o diálogo), nem para erro de campo (para isso há o value state). [[lida · Message Strip v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/message-strip/usage)]
- A diretriz pede usar a faixa com parcimônia, perto do conteúdo, com texto simples e conciso. Ela tem sempre um value state: Negative, Critical, Positive ou Information. O Information é a "informação ou orientação que não é crítica". [[lida · Message Strip](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/message-strip/usage)]
- Implicação para nós: uma faixa Information fixa, explicando para que serve a tela, cabe na letra da regra ("orientação"), mas vai contra o "com parcimônia". A diretriz não proíbe, e também não recomenda. (Inferência minha, não está escrita.)

**O tooltip**
- O tooltip existe só para o elemento sem label: o botão só de ícone, o ícone com número, a área de mapa. Ele é obrigatório no botão só de ícone. [[lida · Using Tooltips v1.154](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)]
- Não se usa tooltip para oferecer explicação ou ajuda: para isso, a diretriz manda usar o SAP Companion. Também não se usa no lugar do label, em elemento estático, nem com texto redundante. [[lida · Using Tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)]
- O tooltip não aparece no toque, então nunca leva informação crítica. O tooltip padrão do ícone traz o nome técnico do ícone e deve ser sobrescrito. [[lida · Using Tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips)]

**O "Help" e a "Explanation"**
- O "Help" do Fiori é o SAP Companion, no menu do usuário do launchpad (ver o tema 5). [[lida · SAP Companion v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- A "explicação" que a SAP padroniza é a da IA (Explainable AI). O nível 1 é obrigatório: um indicador de que a IA produziu o conteúdo. O nível 2 (o porquê) abre num popover ou numa expansão inline. O nível 3 (o como) fica para o usuário avançado. A explicação, portanto, é sob demanda, e não fica fixa na tela. [[busca · XAI Overview v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-overview)] [[busca · XAI Building Explanations v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-building-explanations)]
- Não achei um componente chamado "Explanation" na barra de ferramentas do Fiori. **Não confirmado.**

## 2. O estado vazio

- O estado vazio tem três tipos: sem dados (o primeiro uso), ação do usuário (sem resultado de busca ou filtro, ou a tarefa concluída) e erro (permissão, configuração, sistema). [[lida · Empty States v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)]
- A mensagem é obrigatória. O título diz o motivo, de preferência numa linha. A descrição dá o contexto e o que fazer, em até 3 linhas. A ilustração e a chamada para ação são opcionais. [[lida · Empty States](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)]
- A chamada para ação só entra quando há um próximo passo claro e o usuário tem permissão para ele, como botão secundário ou link. O botão primário não se usa no estado vazio. [[lida · Empty States](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)]
- A ilustração não se usa em elemento menor que um card médio (tile, toast, message strip): ali vão só o título e a frase. Deve-se evitar vários estados vazios ilustrados na mesma tela. [[lida · Empty States](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/best-practices/global-patterns/designing-for-empty-states)]
- A anatomia da Illustrated Message: a ilustração (altamente recomendada), o título (obrigatório, sem ponto final), a descrição (obrigatória, até 3 frases) e a chamada para ação (opcional, de preferência botão). A ilustração não precisa de tooltip nem de texto alternativo. [[lida · Illustrated Message v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message/usage)]
- Os tamanhos atuais são L, M, S e XS, mais o Base (sem ilustração). O L serve para a tabela e a tela inteira, o M para o diálogo, o S para o card e o XS para o tile, o card pequeno e a célula. O padrão adapta o tamanho ao contêiner. O tamanho fixo é para a página com vários vazios. [[lida · Illustrated Message](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message/usage)]
- Os nomes antigos eram Scene, Dialog, Spot, Dot e Base. [[busca · Illustrated Message v1.96](https://www.sap.com/design-system/fiori-design-web/v1-96/ui-elements/illustrated-message/usage)]
- Cada ilustração tem um caso de uso fixo, listado na Use Case Library. Não se escolhe pela figura, nem se usa como decoração. Nunca há ilustração sem mensagem. [[lida · Illustrated Message](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message/usage)]
- Implicação: o estado vazio é o lugar onde o Fiori **exige** texto, mas um texto curto e orientado à solução. A ilustração reduz a leitura, mas nunca a substitui.

## 3. O Object Status e a semântica de cor

- O Fiori tem cinco cores semânticas: Regular (neutro), Good (positivo), Warning (crítico), Bad (erro) e Information (destaque). A cor só se usa quando carrega o significado do seu estado, nunca como decoração. [[lida · Semantic and Industry-Specific Colors v1.142](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors)]
- Além da cor, é obrigatório um texto, como um object status: toda cor precisa de texto descritivo por acessibilidade. A frase está na seção das cores por setor (indication colors). [[lida · Semantic Colors](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors)]
- O Object Status é um texto curto colorido. A SAP recomenda a versão só texto, com o ícone opcional (positivo, crítico e negativo têm ícone padrão; o neutro não tem). O significado precisa ser entendido por quem é daltônico, com o status junto de um label, ícone, unidade ou atributo. [[lida · Object Display Components v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/object-display-elements/usage)]
- No Object Number, a cor semântica nunca indica o estado sozinha. O número invertido (em destaque) deve ser poupado: no máximo dois por página. [[lida · Object Display Components](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/object-display-elements/usage)]
- O Information é para chamar atenção para um controle, por exemplo a recomendação inteligente. Não se usa em modo de exibição. Cada elemento tem um único value state. [[busca · Value States v1.142](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/interaction/states/interaction-foundations-value-states)]
- No Fiori elements, a criticality vai de 0 a 3 (neutro, negativo, crítico, positivo) e aplica a cor e o ícone juntos, para a cor não ser o único sinal. [[busca · blog SAP, Fiori elements status icons and semantic colors, 2017](https://blogs.sap.com/2017/08/09/fiori-elements-status-icons-and-semantic-colors)]
- **O que isso implica.** O Fiori pede, sim, o rótulo de texto junto da cor. Mas o rótulo é o próprio status ("Aprovado", "Em risco"), em uma ou duas palavras, e não uma frase explicando a cor. Para a nossa regra de "intuitivo sem texto", o status com texto curto e ícone é o padrão, e não conta contra. O que conta contra é a legenda ou a frase "verde significa…". O que a SAP diz da legenda é que as cores por setor não têm significado fixo e que cada app deve comunicar o significado de cada cor. Já a cor semântica tem o mesmo significado em todo contexto, então dispensa legenda. [[lida · Semantic Colors](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors)]

## 4. O Analytical Card e o KPI

**O cabeçalho numérico**
- O cartão analítico tem um cabeçalho padrão ou um cabeçalho KPI, mais a área do gráfico. No cabeçalho KPI, o título e o subtítulo são obrigatórios (o subtítulo termina com a unidade). A seta de tendência é opcional. O valor do KPI é obrigatório e usa cor semântica. O "value selection info" é opcional. A ordenação é obrigatória. A meta e o desvio são obrigatórios, relativos ou absolutos. [[lida · Analytical Card v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/analytical-card/usage)]
- O cartão analítico é só da Overview Page (Fiori elements). O cartão fixo leva até 4 pontos e 2 séries. [[lida · Analytical Card](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/analytical-card/usage)]
- No sistema de cards web (o caminho do freestyle), o Numeric Header traz o KPI (que pode ter cor semântica), um label opcional de uma linha, até dois indicadores laterais e um micro chart opcional (XS, S ou M). A SAP recomenda o cabeçalho principal antes do numérico. [[lida · Card Header v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/web-card-system/card-header/usage)]
- O tile KPI mostra dígitos grandes, a seta de desvio, o negativo, o fator de escala e a cor semântica. O tile com conteúdo numérico não exibe subtítulo nem rodapé. O tile KPI não leva ícone. O bullet chart mostra o valor contra a meta e as faixas (ruim, satisfatório, bom). [[lida · Tile v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/tile/usage)]
- O micro chart de área mostra a tendência com o real, a meta e as faixas de limiar. O bullet mostra o real contra a meta (e a previsão). O rótulo numérico nunca é truncado: se não couber, some. [[lida · Micro Chart v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/micro-chart/usage)]

**O "Fiori for KPI": a cor da tendência e o limiar**
- No line micro chart com limiar diferente de zero, o título do tile ou do header facet deve dizer o valor do limiar (exemplo: "Values above/below 50"). [[busca · Line Micro Chart v1.71](https://www.sap.com/design-system/fiori-design-web/v1-71/ui-elements/line-micro-chart/usage)]
- No SAP Smart Business, a direção de melhoria decide a cor: maximizar (pede Warning Low e Critical Low), minimizar (Warning High e Critical High) ou alvo (meta mais as faixas). O tile fica verde, amarelo ou vermelho conforme o limiar. [[busca · SAP Help, Smart Business](https://help.sap.com/saphelp_ssb/helpdata/en/0b/1c805554edb75de10000000a423f68/content.htm)]
- No Fiori elements, o `@UI.DataPoint` calcula a criticality pela direção de melhoria e pelos limiares baixo e alto. [[busca · blog SAP, KPIs with data points and criticality, 2018](https://blogs.sap.com/2018/01/22/create-kpis-with-data-points-and-criticality-calculation-in-a-sap-fiori-overview-page)]
- Os limiares e as cores semânticas só se usam quando têm significado para o usuário. [[busca · resumo do buscador sobre o Tile e os micro charts; frase não localizada numa página específica](https://www.sap.com/design-system/fiori-design-web/v1-71/ui-elements/tile/usage)]
- Implicação: o KPI do Fiori já resolve a intuição pela forma (número, cor, seta, faixa). O texto que sobra (subtítulo com unidade, meta, desvio) é **dado**, e não explicação. A regra que mais ajuda: o limiar aparece no título, e não numa nota.

## 5. O SAP Companion e o Web Assistant

- O SAP Companion (antes Web Assistant) é a ajuda contextual em **camada por cima** do app. Ele tem a ajuda de contexto (hotspots, balões, carrossel) e os tours guiados. Abre pelo "Help" no menu do usuário do launchpad. [[lida · SAP Companion v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- O uso previsto é o significado do campo no contexto, a consequência de um ajuste, como o valor é calculado, os passos do processo e as boas práticas. [[lida · SAP Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- O uso vetado é o elemento que se explica sozinho, e o Companion como "muleta" (crutch) para documentar as falhas do app. A diretriz manda simplificar a experiência antes de documentar a complexidade. [[lida · SAP Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- Ele funciona no desktop e no tablet, não no smartphone. [[lida · SAP Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- O conteúdo é criado num CMS e ligado ao app pela meta informação da aplicação. Fica fora do código do app. [[lida · SAP Companion, trecho interno publicado](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)]
- No S/4HANA on-premise, ele não vem ligado: o cliente liga. Há três cenários: o conteúdo SAP, o estendido e o só do cliente. O conteúdo próprio depende de licença do SAP Enable Now, e o Enable Now on-premise precisa do Manager em HANA. [[busca · SAP Learning, Configuring In-App Help](https://learning.sap.com/courses/sap-fiori-system-administration-1/configuring-in-app-help)] [[busca · blog SAP, Demystifying SAP Companion / Enable Now](https://blogs.sap.com/t5/human-capital-management-blogs-by-sap/demystifying-common-questions-a-quick-dive-into-sap-companion-sap-enable/ba-p/13644847)]
- **É um caminho para tirar o texto da tela?** Sim, e é o caminho que a própria SAP indica: o tooltip manda a explicação para o Companion. Mas há duas condições. Primeiro, a SAP diz para simplificar antes. Segundo, no S/4 do cliente, o Companion com conteúdo nosso custa licença de Enable Now e configuração, e não sei se o cliente a tem (**não confirmado** para o S/4 da RIEVO). A alternativa sem licença, dentro do padrão, é a revelação progressiva no próprio app (o popover sob demanda), que a object page recomenda. [[lida · Object Page v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page/usage)]

## 6. O que o Fiori 3, o Horizon e a IA/Joule mudaram

- **Fiori 3 (2018–2019).** Levou o design a todos os produtos SAP, com as metas de ser consistente, inteligente e integrado, o tema Quartz Light e os conceitos proativos ("situations") na experiência. [[busca · blog SAP, SAP Fiori: how it started and where it's going, 2019](https://blogs.sap.com/2019/09/24/sap-fiori-how-it-started-and-where-its-going/)]
- **Horizon (desde 2021–2022).** Trouxe a paleta nova e os cantos arredondados, com uma forma mais "amigável", e as variantes Morning, Evening e High Contrast. [[busca · blog SAP, Horizon now generally available, 2022](https://blogs.sap.com/2022/05/24/sap-fiori-evolution-horizon-now-generally-available-in-ui-technologies-and-some-products/)]
- Não achei uma fonte da SAP dizendo que o Horizon mudou a densidade ou a quantidade de texto. **Não confirmado.**
- **A densidade continua sendo do dispositivo, não do tema.** O cozy é para o toque, e o compact é para mouse e teclado, mostrando mais informação. O launchpad usa o compact no desktop. Os dois nunca se misturam na mesma página. [[busca · Content Density v1.151](https://www.sap.com/design-system/fiori-design-web/v1-151/foundations/visual/cozy-compact)]
- **IA e Joule: mais rótulo, menos tela.**
  - Todo conteúdo em que a IA contribuiu leva o AI notice visível e explícito, com termos como "previsto" ou "estimado". Isso é texto obrigatório, mas curto e de confiança, não de instrução. [[busca · AI Notice Base Concept v1.139](https://www.sap.com/design-system/fiori-design-web/v1-139/foundations/best-practices/global-patterns/ai-notice-base-concept)]
  - O nível 1 de explicação da IA é obrigatório, e o resto fica sob demanda (ver o tema 1). [[busca · XAI Overview](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-overview)]
  - O guia de texto para IA estende o guia de UI text, sem substituí-lo. Escrever para o agente é escrever claro. [[busca · AI Integration v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/ux-writing/ux-writing-guidelines/ai-integration)]
- **A direção estratégica.** A SAP Design (19/08/2025) diz que cliques por tarefa e tempo de tela dizem pouco agora. A pergunta que vale é se o sistema reduziu a carga mental e se o usuário entende por que veio a sugestão. Ela diz também que mais dashboards não são a resposta: o sistema deve destacar o que importa e suprimir o ruído. [[lida · SAP Design, Rethinking UX for the Age of Intelligent Software](https://www.sap.com/design/stories-resources/rethinking-ux-for-the-age-of-intelligent-software)]
- A arquitetura AI-native da SAP descreve a passagem da navegação por apps para a intenção declarada, com a experiência montada em volta (Joule Work). [[busca · SAP Architecture Center, User Experience Layer](https://architecture.learning.sap.com/docs/ai-native-north-star-architecture/user-experience-layer)]

## 7. A crítica: onde o Fiori puxa para mais texto ou mais cliques

**Mais texto, pela regra**
- O label é obrigatório: todo campo de formulário tem label, e o grupo usa um label combinado mais texto invisível. [[lida · Label v1.154](https://www.sap.com/design-system/fiori-design-web/v1-154/ui-elements/label/usage)]
- A cor nunca vem sozinha (ver o tema 3).
- O estado vazio tem título e descrição obrigatórios (ver o tema 2).
- O cabeçalho KPI do cartão analítico tem subtítulo, ordenação, meta e desvio obrigatórios (ver o tema 4).
- O AI notice é obrigatório (ver o tema 6).
- Ressalva: em todos esses casos o texto é curto, e a SAP limita o tamanho dele (uma linha, até 3 frases, "label não é texto de ajuda").

**Mais cliques, pela estrutura**
- A object page navega por âncoras ou abas, carrega seção por seção e esconde itens atrás do "Show More". A tabela longa vira prévia de 10 a 20 itens com "Show All (x)" para outra página. [[lida · Object Page v1.148](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page/usage)]
- A própria SAP avisa para não usar a object page como contêiner universal de massas de informação, e recomenda a revelação progressiva. [[lida · Object Page](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page/usage)]
- Os praticantes dizem que o Fiori melhora a orientação, mas custa velocidade:
  - a tela mais simples nem sempre é a mais rápida;
  - rolar substitui varrer a lista densa;
  - a transação ampla vira um roteiro por vários apps;
  - o app fora do catálogo simplesmente não aparece, e o usuário não sabe se falta acesso ou função.

  [[busca e leitura do resumo · HEFLO, SAP Fiori for power users](https://www.heflo.com/blog/sap-fiori-for-power-users)]
- Um membro do SAP Community (2016) elogia o "no máximo 3 cliques" do launchpad, mas pergunta se a SAP simplificou demais. Ele diz que gráficos e cores não servem a quem pensa em fatos e números, e que digitar às vezes é mais rápido que clicar. [[lida · SAP Community, Is Fiori a growing flower or wilting weed?](https://community.sap.com/t5/technology-blog-posts-by-members/is-fiori-a-growing-flower-or-wilting-weed/ba-p/13180890)]

**O Fiori elements genérico**
- Um membro do SAP Community (2021) lista as perdas do Fiori elements:
  - os stakeholders passam a achar que desenhar a UI é trivial, e não se reserva tempo para validar a experiência;
  - a UI fica presa às anotações do back-end;
  - os templates seguem fluxos parecidos, e é difícil mostrar uma "opção B" realmente diferente;
  - para público amplo ou usuário de alto perfil, ele recomenda freestyle com design thinking.

  [[lida · SAP Community, Rapid Application Development with Fiori Elements – considerations](https://community.sap.com/t5/technology-blog-posts-by-members/rapid-application-development-with-fiori-elements-considerations-for-using/ba-p/13503094)]
- Um blog da SAP (2021) diz que muitas extensões de Fiori elements são criadas sem necessidade e que algumas quebram a consistência da experiência. [[busca · blog SAP, Best practices for extending SAP Fiori elements apps](https://blogs.sap.com/2021/02/11/best-practices-for-extending-sap-fiori-elements-apps-with-custom-controls-and-logic/)]

---

## Tabela: o Fiori e a intuição

| O que o Fiori dá para a intuição | O que puxa contra | O controle UI5 |
|---|---|---|
| A explicação sai da tela, por regra: o tooltip não explica, o subtítulo do tile não explica, o Companion não é muleta. [lida · [Tooltips](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/best-practices/ui-elements/using-tooltips), [Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)] | O botão só de ícone obriga tooltip, e o tooltip não aparece no toque. | `tooltip` em `sap.m.Button`; `sap.ui.core.InvisibleText` para o label invisível |
| A ajuda contextual numa camada por cima, aberta pelo "?". [lida · [Companion](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/writing-and-wording/web-assistant)] | No on-premise ela é opcional, e o conteúdo próprio pede Enable Now (licença) e não funciona no celular. | SAP Companion no launchpad (não é controle do app) |
| A cor semântica com significado fixo, sem legenda; o ícone padrão por estado. [lida · [Semantic Colors](https://www.sap.com/design-system/fiori-design-web/v1-142/foundations/best-practices/ui-elements/how-to-use-semantic-colors)] | A cor nunca vem sozinha: o status sempre com texto ou ícone, e no máximo 2 números invertidos por página. | `sap.m.ObjectStatus` (`text`, `state`, `icon`, `inverted`), `sap.m.ObjectNumber` [lida · [Object Display](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/object-display-elements/usage)] |
| O KPI visual: o número grande, a cor, a seta, a meta, o desvio e o micro chart. [lida · [Card Header](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/web-card-system/card-header/usage), [Tile](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/tile/usage)] | O cabeçalho KPI do cartão analítico tem subtítulo, ordenação, meta e desvio obrigatórios; o limiar diferente de zero vai escrito no título. | `sap.f.cards.NumericHeader` (`number`, `unitOfMeasurement`, `scale`, `trend`, `state`, `details`, `sideIndicators`) [lida · [API](https://ui5.sap.com/#/api/sap.f.cards.NumericHeader)]; `sap.m.GenericTile` e `sap.m.NumericContent`; `sap.suite.ui.microchart` (Bullet, Area, Line) |
| O estado vazio ilustrado, que adapta o tamanho ao contêiner. [lida · [Illustrated Message](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/illustrated-message/usage)] | O título e a descrição são obrigatórios (até 3 frases); não há ilustração em elemento menor que um card médio; o vazio não leva botão primário. | `sap.m.IllustratedMessage` (tamanho Base/XS/S/M/L; tipo pela Use Case Library) |
| O busy state gráfico, não texto. [lida · [UI Text](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)] | — | `busy` / `sap.m.BusyIndicator` (nome do controle não conferido nesta pesquisa) |
| A mensagem só quando importa, perto do conteúdo, com parcimônia. [lida · [Message Strip](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/message-strip/usage)] | O value state Information legitima a "orientação" fixa no topo, e a tentação de faixa explicativa. | `sap.m.MessageStrip` (`type`, `showIcon`, `showCloseButton`) (propriedades não conferidas) |
| A revelação progressiva: o essencial primeiro, o resto sob demanda. [lida · [Object Page](https://www.sap.com/design-system/fiori-design-web/v1-148/page-types/floorplans/object-page/usage)] | A object page longa, as âncoras, o "Show More" e o "Show All" mandam para outra página: mais cliques. | `sap.uxap.ObjectPageLayout` (`useIconTabBar`), `sap.f.DynamicPage`, `sap.m.Popover` / `ResponsivePopover` |
| A explicação da IA em três níveis, com só o nível 1 fixo. [busca · [XAI](https://www.sap.com/design-system/fiori-design-web/v1-148/foundations/ai-and-joule-design/guidelines/explainable-ai-overview)] | O AI notice é obrigatório em todo conteúdo com IA: texto a mais, mas de confiança. | Não confirmado qual controle UI5 implementa o AI notice |
| O label curto e o título de app pelo verbo do trabalho ("Approve…", "Manage…"). [lida · [Label](https://www.sap.com/design-system/fiori-design-web/v1-154/ui-elements/label/usage), [UI Text](https://www.sap.com/design-system/fiori-design-web/v1-154/foundations/writing-and-wording/ux-writing/ui-text-guidelines-for-sap-fiori)] | Todo campo tem label, e o placeholder não o substitui (salvo na busca). | `sap.m.Label` (`required`, `wrapping`), `labelFor` |

## O que não achei

- **Uma regra geral contra o parágrafo de instrução no topo da página.** A SAP proíbe a explicação por componente (tile, tooltip, label, Companion) e pede simplificar antes de documentar, mas não achei a frase "não ponha texto de instrução na página". Não confirmado.
- **O texto completo do guia novo de UX Writing (tom e voz, tamanho)** e das páginas de IA e Joule (AI UI Text, AI Notice, XAI, Designing for Generative AI). Elas pedem login no SAP ID. Só vi o trecho do buscador, e as afirmações dessas páginas estão marcadas [busca].
- **Um componente "Explanation" na barra de ferramentas.** Não achei. A explicação que a SAP padroniza é a da IA (XAI).
- **Se o Horizon mudou a densidade ou a quantidade de texto.** Achei só a paleta, as formas e as variantes. A densidade segue o cozy/compact por dispositivo.
- **Uma regra atual do Fiori web sobre a cor da seta de tendência** (por exemplo, a seta para cima ser verde ou vermelha conforme a direção de melhoria). Achei só a lógica do Smart Business e do DataPoint (direção mais limiares decide a cor), e não uma página atual de design que a ilustre.
- **Um limite numérico de seções na object page.** A diretriz pede revelação progressiva e não usar a página como contêiner universal, mas não dá número.
- **Se o S/4 da RIEVO tem o SAP Companion ligado e licença de Enable Now** para conteúdo próprio. Não confirmado; decide se o caminho do tema 5 é viável.
- **Um estudo quantitativo de cliques ou tempo, Fiori contra SAP GUI.** A crítica achada é de praticantes e anedótica.
- **As propriedades exatas de `sap.m.MessageStrip`, `sap.m.ObjectStatus`, `sap.m.IllustratedMessage` e `sap.m.GenericTile`** na API do UI5. Só conferi a do `sap.f.cards.NumericHeader`; as outras vêm dos nomes citados nas páginas de diretriz ou do conhecimento geral, sem conferência nesta pesquisa.

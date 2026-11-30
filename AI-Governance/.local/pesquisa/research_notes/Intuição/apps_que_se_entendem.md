# Apps que se entendem só de olhar: o que a tela faz

Pesquisa de 27/11/2026, feita na web. Cada afirmação traz a fonte. O que não achei com fonte está marcado como "não confirmado". Onde a fonte é o próprio fornecedor, o texto avisa.

## Resumo

1. Os apps que se entendem sem texto fazem a tela responder primeiro a uma pergunta só: a resposta vem num número ou estado grande (ETA, saldo, valor, score), e todo o resto fica atrás, no verso, na folha ou no clique.
2. A cor fica reservada para o estado, sobre uma base cinza e neutra, e cada cor quer dizer a mesma coisa no produto inteiro (verde, laranja e vermelho no trânsito, nos limites e na severidade).
3. Nenhum número aparece sozinho: vem com o período anterior, a tendência (sparkline), a meta ou o "precisa de atenção", e vem com a hora da última atualização ou se movendo ao vivo.
4. A lista é uma fila na ordem do que fazer (o mais urgente ou crítico no topo), não um inventário, e há uma ação principal num lugar fixo, com o rótulo que responde ao estado.
5. O estado vazio, o erro e o carregando são telas diferentes, e o vazio diz por que está vazio e qual o próximo passo. Os textos têm limite explícito: toast com menos de quatro palavras, descrição com menos de 14.

---

## 1. Consumo

### Apple Wallet

**O que a empresa diz (Human Interface Guidelines)**
- A frente do passe fica limpa. A informação essencial (a data do evento, o saldo) vai no cabeçalho, que aparece até com o passe recolhido, e o detalhe pouco usado vai para a folha de informações adicionais [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O passe tem uma hierarquia fixa de campos: o campo primário mostra "a informação mais importante de que as pessoas precisam", e os secundários e auxiliares mostram o que é útil, mas menos crítico [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O número de campos é limitado pelo sistema. O passe genérico aceita até três campos de cabeçalho, um primário e até quatro secundários e auxiliares somados [[resumo da documentação Wallet Passes](https://developer.apple.com/documentation/walletpasses/passfields)].
- O passe se reconhece pela imagem, não pela leitura: a regra é usar a cor da marca, imagens, ícones e fundo de arte cheia para que ele seja reconhecido de relance [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O passe aparece sozinho quando é preciso. Com a hora e o lugar em que é relevante, o sistema mostra um atalho na tela de bloqueio (por exemplo, o cartão da academia ao entrar na academia) e, no ingresso, pode abrir uma Live Activity [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O estado se atualiza sozinho: o cartão de embarque muda com o atraso e com a troca de portão. O aviso de mudança interrompe a pessoa, então serve só para informação crítica no tempo. Nunca se usa para marketing [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O Wallet esconde os passes vencidos para não lotar a tela, com um botão para revê-los [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- No acompanhamento de pedidos, o estado é um vocabulário fechado: Pedido feito, Em processamento, Pronto para retirada, Saiu para entrega, Entregue, Problema, Cancelado [[Apple HIG – Wallet, Order tracking](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- O estado vazio existe desde o primeiro segundo: logo após o pedido, ele já aparece com o que se sabe e uma frase como "Check back later for full order details" [[Apple HIG – Wallet, Order tracking](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- Regra de texto: "In general, keep text brief", porque a pessoa lê de relance e o sistema corta o texto longo [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- Para o estado Problema ou Cancelado, a regra é dizer por que e o que a pessoa pode fazer [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].

**Análise de terceiros**
- Não confirmado: não achei estudo da NN/g, da Baymard nem da Mobbin sobre o Wallet.

**Na tela principal**
- Palavras de explicação: nenhuma prevista pelo desenho. Os campos são rótulo e valor, e o detalhe mora na folha [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)]. A contagem real de palavras não foi feita (não confirmado).
- Cor: identifica a marca do passe, não o estado [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].
- Ação principal: quase não há botão. O passe aparece sozinho na hora certa, e o pedido vira "Adicionar ao Wallet" com um toque [[Apple HIG – Wallet](https://developer.apple.com/design/human-interface-guidelines/wallet)].

### Google Maps

**O que a empresa diz**
- As cores do trânsito são um código fixo: verde é sem atraso, laranja é trânsito médio, vermelho é atraso, e quanto mais escuro o vermelho, mais lento [[Google Maps Help – camadas e trânsito](https://support.google.com/maps/answer/3092439?hl=en)].
- Cada tipo de lugar ganhou cor e ícone próprios (restaurante e café em laranja, por exemplo), e cada modo destaca o que importa a ele: posto de gasolina na navegação, estação de trem no transporte público [[Google Blog – Google Maps gets a new look](https://blog.google/products/maps/google-maps-gets-new-look/)].
- Os designers simplificaram a paleta porque uma cor para cada detalhe (eram quatro cores para floresta) apagava o que importa: estradas, texto e fronteiras [[Google Design – Exploring color in Google Maps](https://design.google/library/exploring-color-google-maps)].

**Análise de terceiros**
- A cor do ETA repete o código do trânsito: verde é sem atraso, laranja é trânsito leve, vermelho é congestionado e bordô é o pior nível [[BGR – cor do ETA](https://bgr.com/2222643/google-maps-eta-time-color-meaning-explained/)].
- Em 2025, o resumo da rota passou a mostrar o ETA colorido maior, alinhado à esquerda [[Android Central](https://www.androidcentral.com/apps-software/google-maps/google-maps-is-giving-your-eta-screen-a-glow-up-on-android)].
- O ponto azul mostra a incerteza sem texto. O feixe azul à frente é mais largo quando a bússola está menos precisa, e o círculo claro em volta é maior quando a posição é menos exata [[GeoAwesome](https://geoawesome.com/google-maps-get-redesign-of-the-blue-dot-showing-your-position/)].
- As "glanceable directions" levam a próxima curva e o ETA ao vivo para a tela de bloqueio e para o resumo da rota, e refazem a rota sozinhas quando a pessoa sai do caminho [[MacRumors](https://www.macrumors.com/2024/02/28/google-maps-rolls-out-glanceable-directions/)] [[9to5Google](https://9to5google.com/2024/02/27/google-maps-glanceable-directions-2)].
- Uma crítica: o ponto e a linha da rota tinham cor e peso parecidos demais, e isso dificultava achar a própria posição dirigindo [[Core77](https://www.core77.com/posts/24048/an-ios-google-maps-design-fail-24048)].

**Na tela principal**
- Cor: o estado mora na própria linha da rua e no ETA, sem legenda na tela [[Google Maps Help](https://support.google.com/maps/answer/3092439?hl=en)].
- Comparação: o ETA colorido compara o tempo com o normal da via. A cor resume "pior ou melhor que o normal" [[BGR](https://bgr.com/2222643/google-maps-eta-time-color-meaning-explained/)].
- Estado vazio e contagem de palavras: não confirmado.

### Uber

**O que a empresa diz**
- O redesenho de 2023 simplificou a tela inicial para pedir corrida "with fewer taps". Ao tocar em "Where to?", aparecem os lugares salvos e as sugestões de destino e de tipo de corrida, tiradas do histórico [[Uber Newsroom](https://www.uber.com/us/en/newsroom/were-redesigning-the-uber-app-just-for-you/)].
- A Live Activity põe na tela de bloqueio o veículo, a previsão de chegada e o estado da viagem, sem abrir o app [[Uber Newsroom](https://www.uber.com/us/en/newsroom/were-redesigning-the-uber-app-just-for-you/)].

**Análise de terceiros**
- O mapa ao vivo é um mapeamento natural: quando o motorista vira, o ícone vira, e quando o trânsito piora, o ETA se ajusta. A confiança vem de cinco sinais visuais (foto, nota, modelo, placa e o carrinho no mapa) [[Pratt IxD – Design Critique: Uber](https://ixd.prattsi.org/2026/02/design-critique-uber-ride-for-passengers-end/)]. É uma crítica de estudante, ou seja, análise e não evidência.
- O princípio por trás é o da NN/g, a visibilidade do estado do sistema: "A lack of information often equates to a lack of control" [[NN/g – Visibility of System Status](https://www.nngroup.com/articles/visibility-system-status/)].
- Um contraponto: o ETA da Uber erra por GPS e por eventos de trânsito, e a empresa estima a posição do carro por dead reckoning [[Engadget](https://www.engadget.com/2018-02-01-uber-s-battle-to-get-your-car-to-arrive-on-time.html)]. Pesquisadores relataram que alguns carros do mapa seriam efeito visual, o que a Uber negou. A cópia que achei está num domínio de staging, então não confirmado.

**Na tela principal**
- Ação principal: um campo só, "Where to?", no lugar da busca [[Uber Newsroom](https://www.uber.com/us/en/newsroom/were-redesigning-the-uber-app-just-for-you/)].
- Estado vazio, cores de estado e contagem de palavras: não confirmado.

---

## 2. B2B e dashboard

### Linear

**O que a empresa diz**
- O software tem opinião: "one really good way of doing things", um processo padrão para ninguém perder tempo ajustando o processo [[Figma Blog – The Linear method](https://www.figma.com/blog/the-linear-method-opinionated-software/)].
- No refresh mais recente, o princípio é "Don't compete for attention you haven't earned". A navegação lateral ficou alguns níveis mais apagada, para a área de trabalho ter a prioridade [[Linear – Behind the latest design refresh](https://linear.app/now/behind-the-latest-design-refresh)].
- O outro princípio é "Structure should be felt not seen". Eles tiraram ícones em excesso e fundos coloridos dos ícones de equipe e suavizaram bordas e divisórias, mantendo a densidade sem poluir [[Linear – Behind the latest design refresh](https://linear.app/now/behind-the-latest-design-refresh)].
- As ações (compartilhar, copiar link, abrir PR) ficam em lugares previsíveis no cabeçalho [[Linear – Behind the latest design refresh](https://linear.app/now/behind-the-latest-design-refresh)].
- O redesenho de 2024 limitou o azul de destaque, por uma aparência "more neutral and timeless", e reduziu o tema a três variáveis: base, destaque e contraste [[Linear – How we redesigned the Linear UI](https://linear.app/now/how-we-redesigned-the-linear-ui)].
- A saúde do projeto tem três valores: On track, At risk, Off track. Quando a atualização atrasa, o ícone avisa, e o projeto atrasado há muito tempo fica cinza [[Linear Docs – Project updates](https://linear.app/docs/project-updates)].
- A atualização de projeto é curta "quase como um tweet", com um indicador de saúde como sinal de alto nível, e aparece onde é relevante: na página do projeto e no roadmap [[Linear – How we built project updates](https://linear.app/blog/how-we-built-project-updates)].
- O menu de comandos abre perto do elemento que o chamou e prioriza os grupos do que está em foco [[Linear Changelog – contextual command menu](https://linear.app/changelog/2019-10-07-contextual-command-menu)].

**Análise de terceiros**
- A paleta é dominada pelo cinza (texto e ícones em 40 a 60% de opacidade), com cor cheia só no status, na prioridade e no que é clicável. Cada linha da lista traz título, status, prioridade e responsável [[925 Studios – Linear Design Breakdown](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)].
- As ações aparecem ao passar o mouse e os metadados expandem no clique (revelação progressiva) [[925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)].
- Uma crítica: o onboarding deixa o usuário num workspace em branco [[925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)].

**Na tela principal**
- Cor: só o status e a prioridade têm cor [[925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)]. O desenho oficial de cada ícone de status (Backlog, Todo, In Progress, Done) não está nas fontes: não confirmado.
- Estado vazio: fraco, segundo a crítica acima. A contagem de palavras não foi feita (não confirmado).

### Stripe Dashboard

**O que a empresa diz**
- A Home dá análises e gráficos do negócio e mostra os avisos importantes, como contestações não resolvidas ou verificações de identidade. É personalizável por widgets [[Stripe Docs – Dashboard basics](https://docs.stripe.com/dashboard/basics)].
- O padrão da Home é o valor atual em destaque acima do gráfico: "so users get the answer before checking the trend" [[Stripe Docs – Chart layout](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)].
- O gráfico se escolhe pela pergunta do usuário: "Está subindo ou descendo?" pede linha, "Quanto em cada categoria?" pede barra, "Qual a divisão?" pede medidor, e "Qual a tendência rápida?" pede sparkline ao lado do número [[Stripe Docs – Chart layout](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)].
- O carregando, o erro, o vazio e o preenchido ocupam a mesma altura, para nada pular quando o dado chega [[Stripe Docs – Chart layout](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)].
- No estado vazio, o título diz o que falta ("No customers yet.") e o botão responde a ele ("Add customer"), num jogo de pergunta e resposta. A descrição tem menos de 14 palavras. Com filtro ativo, o vazio diz "nada bate com o filtro" e nunca oferece criar o primeiro [[Stripe Docs – Empty state](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)].
- O vazio de uma seção tem borda tracejada e texto pequeno, centralizado, que não domina a página. É o mesmo padrão usado em todo o Dashboard [[Stripe Docs – Empty state](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)].
- Os botões de ação ficam no cabeçalho, sempre visíveis, com a ação primária primeiro [[Stripe Docs – Action buttons](https://docs.stripe.com/stripe-apps/patterns/action-buttons.md)].
- O toast tem menos de quatro palavras numa linha (até 30 caracteres) e some sozinho. O banner é persistente e sempre pede uma ação [[Stripe Docs – Communicating state](https://docs.stripe.com/stripe-apps/patterns/communicating-state.md)].
- O badge foi redesenhado com fundo colorido para cada cor se distinguir, e o texto e os ícones têm contraste legível garantido em todo o Dashboard (4,5:1) [[Stripe Blog – Accessible color systems](https://stripe.com/blog/accessible-color-systems)].
- A personalização de cor é limitada de propósito, para manter a consistência e o contraste [[Stripe Docs – Design your app](https://docs.stripe.com/stripe-apps/design)].

**Análise de terceiros**
- Na Home há poucos números grandes (volume bruto, volume líquido, novos clientes, pagamentos), cada um com uma sparkline monocromática e o período anterior em texto menor. A cor fica só para o estado: verde é sucesso, vermelho é falha, amarelo é pendente [[925 Studios – Stripe Dashboard Design Breakdown](https://www.925studios.co/blog/stripe-dashboard-design-breakdown)]. Atenção: o mesmo artigo diz que não há widgets personalizáveis, o que contradiz a documentação oficial, então pode estar desatualizado.
- Na conta nova, as métricas aparecem zeradas e as sparklines planas, sem desculpa. Há um destaque "Make your first test payment" e um checklist de ativação na lateral [[925 Studios](https://www.925studios.co/blog/stripe-dashboard-design-breakdown)].

**Na tela principal**
- Comparação: o número vem com a sparkline e o período anterior [[925 Studios](https://www.925studios.co/blog/stripe-dashboard-design-breakdown)] [[Stripe Docs – Chart layout](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)].
- Ação principal: no cabeçalho [[Stripe Docs – Action buttons](https://docs.stripe.com/stripe-apps/patterns/action-buttons.md)].
- Contagem de palavras: não confirmado.

### Vercel

**O que a empresa diz**
- No redesenho do dashboard, o ícone da aba do navegador mostra o estado do deploy (na fila, construindo, erro, pronto), e dá para saber sem olhar para a página [[Vercel Blog – Dashboard redesign](https://vercel.com/blog/dashboard-redesign)].
- A lista de projetos mostra a captura de tela do último deploy de produção, para reconhecer o projeto pela imagem [[Vercel Blog – Dashboard redesign](https://vercel.com/blog/dashboard-redesign)].
- A página do projeto destaca duas coisas: o deploy de produção ativo e a lista de previews [[Vercel Blog – Dashboard redesign](https://vercel.com/blog/dashboard-redesign)].
- O Status Dot do Geist tem um conjunto fechado de estados (QUEUED, BUILDING, READY, ERROR, CANCELED, DELETED), e cada um tem título e rótulo próprios para não depender só da cor [[Vercel Geist – Status Dot](https://vercel.com/geist/status-dot)].
- O cinza é o padrão para texto, ícone e borda, e cada escala de cor tem dez passos com papel fixo (fundo, borda, texto) [[Vercel Geist – Colors](https://vercel.com/geist/colors)].
- No tema de terminal do Geist, vermelho é falha, verde é sucesso, âmbar é aviso e azul é informação, todos com contraste de pelo menos 4,5:1 [[resumo de busca da página Geist Terminal](https://vercel.com/geist/terminal)]. Não abri a página inteira: confirmar.

**Análise de terceiros**
- Não confirmado: não achei análise independente sólida do dashboard da Vercel.

**Na tela principal**
- Ação principal: "push to deploy", em que o deploy nasce do Git e não de um botão [[Vercel Blog – Dashboard redesign](https://vercel.com/blog/dashboard-redesign)].
- Estado vazio e contagem de palavras: não confirmado.

### Datadog

**O que a empresa diz**
- O widget de valor (query value) usa fundo verde, amarelo ou vermelho para dizer se o número está na faixa esperada [[Datadog Docs – Query Value](https://docs.datadoghq.com/dashboards/widgets/query_value/)].
- O indicador de mudança compara o valor atual com o período anterior, em percentual, absoluto ou ambos. O autor define se subir é bom, ruim ou neutro, e isso decide a cor da seta [[Datadog Docs – Query Value](https://docs.datadoghq.com/dashboards/widgets/query_value/)].
- Atrás do número entra uma série temporal de fundo, que mostra de onde ele veio [[Datadog Docs – Query Value](https://docs.datadoghq.com/dashboards/widgets/query_value/)].
- Nos dashboards, o grupo "Overview" vai no topo, com poucas métricas principais e um resumo de monitores, e os streams vão no fim. O widget de valor nunca fica com o fundo vazio, sempre tem a série atrás. A cor serve para mostrar relação, não estilo. O título do gráfico começa pela informação mais importante [[Datadog Docs – Create an integration dashboard](https://docs.datadoghq.com/developers/integrations/create-an-integration-dashboard)].
- O monitor tem quatro estados: Alert, Warn, No Data, OK [[Datadog Docs – Monitor status](https://docs.datadoghq.com/monitors/status/)].
- O design system DRUIDS se apoia na consistência ("Dependable and repeatable UX patterns"), no contexto sempre à mão e em não deixar a pessoa num beco sem saída [[Datadog Engineering – DRUIDS](https://datadoghq.com/blog/engineering/druids-the-design-system-that-powers-datadog)].

**Análise de terceiros**
- O widget de valor serve para ver as métricas muito importantes de relance, sem ruído [[RapDev – dashboards no Datadog](https://www.rapdev.io/blog/creating-compelling-and-strategic-dashboards-in-datadog)]. É um parceiro, não independente.

**Na tela principal**
- Cor: limites verde, amarelo e vermelho no número, e a seta colorida pelo "subir é bom ou ruim" [[Datadog Docs – Query Value](https://docs.datadoghq.com/dashboards/widgets/query_value/)].
- A cor exata de cada estado de monitor não está nas fontes: não confirmado.

---

## 3. Segurança e governança

### Wiz (o security graph e as toxic combinations)

**O que a empresa diz** (tudo é material do fornecedor)
- Uma toxic combination é uma soma de riscos pequenos que, encadeados, abrem um caminho de alto impacto até um ativo crítico. A issue crítica tem duas marcas: probabilidade muito alta de ser comprometida e impacto grande no negócio [[Wiz Blog – The anatomy of a Toxic Combination](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk)].
- O efeito declarado é transformar "tens of thousands of vulnerabilities" em "tens of critical attack paths" [[Wiz Blog – The anatomy of a Toxic Combination](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk)].
- A promessa da tela é uma "simple and intuitive graph visualization that anyone can understand without cloud or AI security expertise", e "a single list of prioritized issues" [[Wiz – página G2/produto](https://www.wiz.io/br-pm-wiz-b)].
- "Everyone speaks the same 'graph language'", e o grafo mostra até onde o risco se espalha (o raio de impacto) [[Wiz – Security Graph](https://wiz.io/lp/wiz-security-graph)].
- O exemplo canônico do caminho é uma VM com IP público e uma vulnerabilidade alta, ligada a uma identidade com permissão demais [[Wiz Academy – Attack path analysis](https://wiz.io/academy/attack-path-analysis)].
- O CTO Ami Luttwak contou que investiram muito "in making a very nice UI with a graph" e sugeriu que isso talvez já não seja tão importante [[Upstarts Media – entrevista](https://www.upstartsmedia.com/p/interview-wiz-cofounder-ai-startups-google)]. Trecho atrás de paywall, então o contexto completo é não confirmado.

**Análise de terceiros**
- Usuários no AWS Marketplace dizem que o Security Graph torna "much easier to understand" quais problemas importam, que o caminho de ataque mostra "the whole attack path chain" e que os grafos ajudam ao mandar o alerta para o dono [[AWS Marketplace – avaliações do Wiz](https://aws.amazon.com/marketplace/reviews/reviews-list/prodview-ibgbkrqusncsm?page=4)].
- Contraponto, na mesma página: há quem diga que o Wiz "can sometimes feel overwhelming" pelo volume de informação, e que a tela é lenta e o dashboard rígido [[AWS Marketplace – avaliações do Wiz](https://aws.amazon.com/marketplace/reviews/reviews-list/prodview-ibgbkrqusncsm?page=4)].
- Um relatório independente, feito só com material público, descreve o caminho de ataque como fluxo linear (da esquerda para a direita), com nós clicáveis que trazem tipo, fator de risco e papel na cadeia. Descreve também a severidade em contexto: um CVSS médio com exposição pública vira Crítico. E a issue é a "unidade de ação" comum [[A. Ledlie – Wiz.io Security Explainability UX](https://aledlie.vercel.app/reports/wiz-io-security-explainability-ux)].
- Para comparar, o grafo do Microsoft Defender, que é do mesmo tipo, marca o ativo crítico com uma coroa dourada e um halo, a vulnerabilidade com um inseto vermelho e a aresta "exposto à internet" com ícone próprio. O nó abre um painel lateral [[Microsoft Learn – Graph icons](https://learn.microsoft.com/en-us/defender-xdr/understand-graph-icons)]. Não é o Wiz.

**Na tela principal**
- Os ícones, as cores e as marcas de "crown jewel" no grafo do Wiz não estão nas fontes públicas: não confirmado.
- Ação principal: abrir a issue e remediar por Jira, Slack ou PR [[A. Ledlie](https://aledlie.vercel.app/reports/wiz-io-security-explainability-ux)] [[Wiz Blog – ASPM parte 2](https://wiz.io/blog/aspm-ai-era-pt-2-prioritize-appsec-risk)].

### CrowdStrike Falcon

**O que a empresa diz** (material do fornecedor)
- O CrowdScore é um número único, um nível de ameaça "estilo DEFCON" da organização (a figura mostra 96), que "updates in real time" [[CrowdStrike Blog – CrowdScore](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)].
- Os alertas são agrupados em incidentes e mostrados com "the most critical threats first". A empresa relata uma fila 98% menor, número do próprio fornecedor [[CrowdStrike Blog – CrowdScore](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)].
- O Incident Workbench mostra as relações entre os elementos do ataque e "a dynamic timeline showing how the attack evolved over time" [[CrowdStrike Blog – CrowdScore](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)].
- A gestão de casos traz um grafo visual da atividade do ataque, das relações entre ativos e do contexto da ameaça, "for quick incident assessment" [[CrowdStrike – Incident management](https://www.crowdstrike.com/platform/next-gen-siem/incident-management)].
- O console novo, de 2025, é "persona-aware": cada perfil tem a sua área de trabalho, com filtro por equipe e por unidade, e corrige sem trocar de ferramenta [[CrowdStrike Blog – New user experience](https://www.crowdstrike.com/en-us/blog/crowdstrike-transforms-falcon-ux-charlotte-ai)].
- A escala de severidade seria azul (informação), amarelo (baixa), laranja (média), vermelho (alta) e rosa (crítica), com a árvore de processos como vista padrão e um "+" verde no nó que expande. Isso vem do resumo de busca da transcrição do vídeo [[CrowdStrike – Activity App Walkthrough](https://crowdstrike.com/resources/videos/activity-app-walkthrough)]. A página aberta não mostrou a transcrição, então não confirmado na leitura direta.

**Análise de terceiros**
- Não confirmado: não achei análise independente de UX do Falcon.

**Na tela principal**
- Número: um score grande, mas a fonte não diz se vem com tendência [[CrowdStrike Blog – CrowdScore](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)].
- Estado vazio e contagem de palavras: não confirmado.

### Vanta

**O que a empresa diz**
- Na Home, a seção Priority tasks responde a "What do I have to do today to remain compliant?", com as tarefas vencidas ou perto do prazo, filtráveis por norma e urgência [[Vanta – New look, customer-based redesign](https://www.vanta.com/resources/vantas-new-look-a-customer-based-redesign)].
- A navegação passou para uma barra lateral com Home e Tests no topo, e cada componente da Home se clica para investigar [[Vanta – New look](https://www.vanta.com/resources/vantas-new-look-a-customer-based-redesign)].
- O Compliance Progress mostra de relance até três normas em andamento, com um botão para todas. Os cards de Monitoring mostram o progresso e o que precisa de atenção, com a divisão por categoria ao passar o mouse [[Vanta Help – Home Page](https://help.vanta.com/hc/en-us/articles/7238685176468-Home-Page)].
- A página Tests põe "the most urgent tests to work on to the top". Cada teste tem dono, prazo (SLA) por categoria e o caminho da correção, em "How to remediate" e numa tarefa no Jira [[Vanta Help – The Tests page](https://help.vanta.com/en/articles/11345374-the-tests-page)].
- As imagens do produto mostram o número com o estado e o frescor juntos: "20% OK and 39 needing attention" e "last refreshed 3 minutes ago" [[Vanta – Automated compliance](https://www.vanta.com/lp/automated-compliance)].

**Análise de terceiros**
- Usuários no G2: dá para ver na hora o que passa, o que falha e o que precisa de atenção [[G2 – avaliações do Vanta](https://g2.com/products/vanta/reviews?page=3)]. Outro usuário pede que a Home mostre de cara o nível de conformidade por norma [[G2 – avaliação](https://www.g2.com/survey_responses/vanta-review-4513526)]. Os dois trechos vieram do resumo de busca: confirmar na página.

**Na tela principal**
- Comparação: o percentual de testes OK e a contagem do que precisa de atenção [[Vanta – Automated compliance](https://www.vanta.com/lp/automated-compliance)]. A forma exata do progresso (anel ou barra) é não confirmado.
- Ação principal: a tarefa do dia, no topo [[Vanta – New look](https://www.vanta.com/resources/vantas-new-look-a-customer-based-redesign)].
- Cor de cada estado e estado vazio: não confirmado.

---

## 4. Síntese: os gestos que se repetem

1. **Uma resposta grande primeiro, o resto atrás.** Cada tela responde a uma pergunta com um número ou estado grande, e o detalhe vai para o verso, a folha ou o clique.
   Usam: Wallet (campo primário e verso) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)], Google Maps (ETA maior) [[Android Central](https://www.androidcentral.com/apps-software/google-maps/google-maps-is-giving-your-eta-screen-a-glow-up-on-android)], Stripe (valor acima do gráfico) [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)], Datadog (query value e Overview no topo) [[Datadog Docs](https://docs.datadoghq.com/developers/integrations/create-an-integration-dashboard)], CrowdStrike (CrowdScore) [[CrowdStrike Blog](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)].

2. **Cor só para o estado, sobre uma base neutra.** A tela é cinza, e a cor aparece só onde há algo a dizer.
   Usam: Linear (cinza, cor só no status e na prioridade) [[925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)] [[Linear](https://linear.app/now/how-we-redesigned-the-linear-ui)], Stripe [[925 Studios](https://www.925studios.co/blog/stripe-dashboard-design-breakdown)], Vercel Geist (cinza como padrão) [[Geist Colors](https://vercel.com/geist/colors)], Datadog (cor para relação, não para estilo) [[Datadog Docs](https://docs.datadoghq.com/developers/integrations/create-an-integration-dashboard)], Google Maps (menos cores para o importante aparecer) [[Google Design](https://design.google/library/exploring-color-google-maps)].

3. **Uma escala de cor fixa, com o mesmo sentido em todo lugar.** Verde, amarelo ou laranja e vermelho, com um passo mais escuro para o pior.
   Usam: Google Maps (trânsito e ETA) [[Google Maps Help](https://support.google.com/maps/answer/3092439?hl=en)], Datadog (limites) [[Datadog Docs](https://docs.datadoghq.com/dashboards/widgets/query_value/)], Linear (On track, At risk, Off track) [[Linear Docs](https://linear.app/docs/project-updates)], CrowdStrike (escala de severidade, não confirmado na leitura direta) [[CrowdStrike](https://crowdstrike.com/resources/videos/activity-app-walkthrough)].

4. **Um vocabulário fechado de estados, e não só cor.** Poucos estados com nome, ícone e rótulo próprios, legíveis também por quem não distingue cores.
   Usam: Vercel (Status Dot e o ícone da aba) [[Geist Status Dot](https://vercel.com/geist/status-dot)] [[Vercel Blog](https://vercel.com/blog/dashboard-redesign)], Wallet (estados do pedido) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)], Datadog (Alert, Warn, No Data, OK) [[Datadog Docs](https://docs.datadoghq.com/monitors/status/)], Stripe (badge com fundo e contraste garantido) [[Stripe Blog](https://stripe.com/blog/accessible-color-systems)].

5. **Número nunca sozinho.** O número vem com o período anterior, a tendência, a meta ou o "precisa de atenção", e a seta já diz se subir é bom.
   Usam: Stripe (sparkline e período anterior) [[925 Studios](https://www.925studios.co/blog/stripe-dashboard-design-breakdown)] [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)], Datadog (indicador de mudança e série de fundo) [[Datadog Docs](https://docs.datadoghq.com/dashboards/widgets/query_value/)], Vanta ("20% OK and 39 needing attention") [[Vanta](https://www.vanta.com/lp/automated-compliance)], Google Maps (ETA colorido contra o normal) [[BGR](https://bgr.com/2222643/google-maps-eta-time-color-meaning-explained/)].

6. **Ao vivo e com o frescor à vista.** O estado se move ou diz há quanto tempo foi lido, e a confiança vem de ver o sistema trabalhando.
   Usam: Uber (o carrinho se move e o ETA se ajusta) [[Pratt IxD](https://ixd.prattsi.org/2026/02/design-critique-uber-ride-for-passengers-end/)], Wallet (o portão muda sozinho) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)], Vanta ("last refreshed 3 minutes ago") [[Vanta](https://www.vanta.com/lp/automated-compliance)], CrowdStrike (score em tempo real) [[CrowdStrike Blog](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)], e o princípio geral [[NN/g](https://www.nngroup.com/articles/visibility-system-status/)].

7. **A lista é uma fila do que fazer, não um inventário.** O mais urgente ou crítico vem no topo, e milhares de achados viram dezenas de casos.
   Usam: Vanta (os testes mais urgentes no topo, Priority tasks) [[Vanta Help](https://help.vanta.com/en/articles/11345374-the-tests-page)] [[Vanta](https://www.vanta.com/resources/vantas-new-look-a-customer-based-redesign)], Wiz (uma lista única priorizada) [[Wiz](https://www.wiz.io/br-pm-wiz-b)], CrowdStrike (alertas viram incidentes, os críticos primeiro) [[CrowdStrike Blog](https://www.crowdstrike.com/blog/crowdscore-dramatically-reduces-alert-fatigue/)], Stripe (contestações não resolvidas na Home) [[Stripe Docs](https://docs.stripe.com/dashboard/basics)].

8. **A relação desenhada, não explicada.** O caminho ou o grafo mostra o encadeamento da origem até o que importa, com ícone de tipo e marca no ativo crítico, e o detalhe abre num painel lateral.
   Usam: Wiz (Security Graph e caminho de ataque) [[Wiz](https://wiz.io/lp/wiz-security-graph)] [[A. Ledlie](https://aledlie.vercel.app/reports/wiz-io-security-explainability-ux)], CrowdStrike (grafo e linha do tempo do incidente) [[CrowdStrike](https://www.crowdstrike.com/platform/next-gen-siem/incident-management)], Microsoft Defender para comparar (coroa e halo) [[Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/understand-graph-icons)], Google Maps (a linha da rota colorida pelo trânsito) [[Google Maps Help](https://support.google.com/maps/answer/3092439?hl=en)].

9. **Uma ação principal, num lugar fixo, com o rótulo que responde ao estado.**
   Usam: Uber ("Where to?" como a única entrada) [[Uber Newsroom](https://www.uber.com/us/en/newsroom/were-redesigning-the-uber-app-just-for-you/)], Stripe (ações no cabeçalho, a primária primeiro, e o "No customers yet." respondido por "Add customer") [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/action-buttons.md)] [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)], Linear (ações em lugares previsíveis no cabeçalho) [[Linear](https://linear.app/now/behind-the-latest-design-refresh)].

10. **O estado vazio diz por quê e qual o próximo passo, e é diferente do erro e do carregando.**
    Usam: Stripe (a ordem carregando, erro, vazio, conteúdo, todos na mesma altura) [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)] [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/chart-layout.md)], Wallet ("Check back later…" logo após o pedido) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)]. O Linear é o contraexemplo: o workspace começa em branco [[925 Studios](https://www.925studios.co/blog/linear-design-breakdown-saas-ui-2026)].

11. **Aparecer na hora e no lugar certos, e interromper só pelo que é crítico.**
    Usam: Wallet (tela de bloqueio por hora e lugar, aviso só para o que é crítico no tempo) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)], Uber e Google Maps (Live Activities com o ETA) [[Uber Newsroom](https://www.uber.com/us/en/newsroom/were-redesigning-the-uber-app-just-for-you/)] [[MacRumors](https://www.macrumors.com/2024/02/28/google-maps-rolls-out-glanceable-directions/)], Linear (a atualização mora na página do projeto) [[Linear](https://linear.app/blog/how-we-built-project-updates)], Stripe (o toast some sozinho, o banner só quando pede ação) [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/communicating-state.md)].

12. **Limite de texto como regra, e a navegação recua.** A regra escrita põe teto no texto, tira ícones, bordas e cor do chrome e reconhece a coisa pela imagem.
    Usam: Stripe (toast com menos de quatro palavras, descrição com menos de 14) [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/communicating-state.md)] [[Stripe Docs](https://docs.stripe.com/stripe-apps/patterns/empty-state.md)], Wallet ("keep text brief", reconhecer pela marca) [[Apple HIG](https://developer.apple.com/design/human-interface-guidelines/wallet)], Linear (navegação apagada, menos ícones e bordas) [[Linear](https://linear.app/now/behind-the-latest-design-refresh)], Vercel (a captura de tela do deploy identifica o projeto) [[Vercel Blog](https://vercel.com/blog/dashboard-redesign)].

**Contrapontos que valem para nós**
- O grafo sozinho não basta. Usuários do Wiz acham o volume esmagador [[AWS Marketplace](https://aws.amazon.com/marketplace/reviews/reviews-list/prodview-ibgbkrqusncsm?page=4)], e o próprio CTO relativiza o valor do grafo [[Upstarts Media](https://www.upstartsmedia.com/p/interview-wiz-cofounder-ai-startups-google)]. O que torna o grafo entendível é a fila priorizada que vem junto (gesto 7).
- O "ao vivo" tem que ser verdadeiro: o mapa da Uber foi questionado por mostrar estimativas como se fossem posições reais [[Engadget](https://www.engadget.com/2018-02-01-uber-s-battle-to-get-your-car-to-arrive-on-time.html)].

---

## O que não achei

- **Wiz:** a descrição visual oficial do grafo (cor dos nós, ícone de "crown jewel", destaque da exposição à internet) e qualquer fala de designer do Wiz. A documentação do produto é fechada, e uma análise de UX que apareceu na busca (sv0-docs) exige login.
- **CrowdStrike:** fala do time de design, a documentação pública da escala de cores (só um resumo de busca da transcrição do vídeo) e qualquer análise independente de UX.
- **NN/g e Baymard:** nenhum estudo de caso específico sobre estes dez apps. Só o princípio geral da visibilidade do estado do sistema.
- **Mobbin:** não acessei (exige conta), então não há contagem de telas nem de palavras por ela.
- **Contagem de palavras na tela principal:** não fiz em nenhum app, porque não abri as telas. Os únicos números são os limites escritos (Stripe: toast com menos de quatro palavras, descrição com menos de 14; Wallet: "keep text brief").
- **Stripe Sessions:** não achei palestra sobre o desenho do Dashboard.
- **Linear:** o desenho oficial dos ícones de status (Backlog, Todo, In Progress, Done) e o texto do Linear Method sobre interface (a página só tem os títulos).
- **Vercel:** a cor oficial de cada estado de deploy e o estado vazio. O tema de terminal do Geist só foi visto pelo resumo de busca.
- **Datadog:** a cor oficial de cada estado de monitor.
- **Uber:** uma fala oficial de design sobre o mapa ao vivo do passageiro e o estado vazio da Home.
- **Vanta:** se o progresso é anel ou barra, a cor de cada estado e o estado vazio.
- **Apple Wallet:** análise de terceiros.

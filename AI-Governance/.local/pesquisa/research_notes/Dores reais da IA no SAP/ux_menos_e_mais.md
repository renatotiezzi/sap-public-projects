# UX de produtos de governança, compliance e segurança: "menos é mais" com evidência (para o AI Governance for SAP)

Legenda usada em cada item:
- **[PESQUISA]**: estudo acadêmico, experimento de campo ou meta-análise.
- **[DADO DE FORNECEDOR]**: levantamento ou telemetria de uma empresa que vende solução para o problema (viés comercial).
- **[GUIA]**: diretriz oficial de design (SAP, NN/g, CISA).
- **[OPINIÃO]**: avaliação de usuário (G2, Capterra, Gartner Peer Insights), blog ou praticante.

Pesquisa feita em 26/11/2026, pela busca web. Onde o texto primário não foi lido (só resumo da busca), está marcado como "(secundário)".

---

## Pergunta 1: Quanto parâmetro, configuração e informação numa tela é demais? (há números?)

### Takeaway
Não existe um número mágico validado de "campos por tela"; o que a ciência sustenta é que a memória de trabalho segura cerca de 4 blocos (Cowan), que o tempo de decisão cresce com o número de opções (Hick), que menos de 5% dos usuários mudam configurações (Spool) e que a sobrecarga de escolha é real quando a tarefa é difícil e a preferência é incerta (Chernev 2015), exatamente o caso de um gestor diante de regras de governança. Na prática: uma tela de "olhar" com 4 a 6 indicadores, 1 número-síntese, e configuração quase zero porque o padrão é o que 95% vão usar para sempre.

### Cited Findings

**Memória de trabalho (Miller → Cowan)**
- [PESQUISA] Cowan (2001) reavalia o "7±2" de Miller: o 7 era mais estimativa e recurso retórico; o limite central da memória de curto prazo é de **cerca de 4 blocos (chunks)**. Behav Brain Sci 24(1):87-114 — [Cowan 2001, PDF](https://memory.psych.missouri.edu/assets/doc/articles/2001/cowan-bbs-2001.pdf); [PubMed](https://pubmed.ncbi.nlm.nih.gov/11515286/)
- [PESQUISA] Trabalho posterior de Cowan fala em **3 a 5 blocos** em adultos; há quem ainda defenda ~7, então o número é debatido e depende do que se conta como bloco — [Cowan, PMC2864034](https://pmc.ncbi.nlm.nih.gov/articles/PMC2864034); [Modelling WM capacity: four, seven, or depends?, PMC11259112](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC11259112/)

**Lei de Hick**
- [GUIA] NN/g: quanto mais escolhas se apresentam, mais tempo o usuário leva para decidir; combinada a outras técnicas (agrupamento), listas longas continuam usáveis — [NN/g, Hick's Law: Designing Long Menu Lists](https://www.nngroup.com/videos/hicks-law-long-menus/)
- [PESQUISA] O crescimento é **logarítmico** (dobrar as opções não dobra o tempo), porque as pessoas subdividem as opções em categorias — [Wikipedia, Hick's law](https://en.wikipedia.org/wiki/Hick%27s_law)
- [PESQUISA, contraponto] Um artigo acadêmico argumenta que a Lei de Hick é aplicada pelo HCI a situações para as quais não foi feita e que princípios "menos é melhor" **não se justificam pela Lei de Hick** em si; usuários varrem a tela de forma não linear — [core.ac.uk, crítica à Lei de Hick](https://core.ac.uk/download/362232415.pdf); [IxDF, Hick-Hyman Law](https://ixdf.org/literature/article/the-hick-hyman-law-an-argument-against-complexity-in-user-interface-design)

**Sobrecarga de escolha (choice overload)**
- [PESQUISA] Estudo das geleias (Iyengar & Lepper): **30%** de quem viu 6 geleias comprou, contra **3%** de quem viu 24 — [BPS Research Digest](https://www.bps.org.uk/research-digest/less-always-more-testing-limits-choice-paradox); [Scheibehenne et al. 2010, PDF](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf)
- [PESQUISA, contraponto] Meta-análise de Scheibehenne, Greifeneder & Todd (2010): 63 condições de 50 experimentos (N=5.036), **efeito médio praticamente zero**, mas com grande variância; estudos antigos e publicados mostram efeitos maiores (viés de publicação) — [Scheibehenne 2010, PDF](https://abcwest.cogs.indiana.edu/pmwiki/pdf/scheibehenne.options.2010.pdf)
- [PESQUISA] Meta-análise de Chernev, Böckenholt & Goodman (2015, J. Consumer Psychology 25(2):333-358): 99 observações (N=7.202); com moderadores, **o efeito é significativo**. Os quatro moderadores que **aumentam** a sobrecarga: complexidade do conjunto de escolhas, **dificuldade da tarefa**, **incerteza de preferência** e objetivo de minimizar esforço — [Kellogg, resumo do artigo](https://www.kellogg.northwestern.edu/faculty/research/detail/2015/when-product-assortment-leads-to-choice-overload-a-conceptual); [Kellogg Insight](https://insight.kellogg.northwestern.edu/article/what-predicts-consumer-choice-overload)

**Configurações e padrões (defaults)**
- [PESQUISA leve / prática] Jared Spool (UIE, 2011): pediu a centenas de pessoas o arquivo de configurações do MS Word; **menos de 5% tinham mudado qualquer configuração**; a exceção eram programadores e designers. Amostra pequena, autosselecionada, era antiga do PC — [UIE, Do users change their settings?](https://archive.uie.com/brainsparks/2011/09/14/do-users-change-their-settings/)
- [PESQUISA] Johnson & Goldstein, "Do Defaults Save Lives?" (Science 302:1338-39, 2003): países europeus com doação de órgãos por padrão (opt-out) têm consentimento quase total; nos opt-in o consentimento é **cerca de 5 vezes menor** (o "5 vezes" é de fonte secundária) — [Columbia Business School](https://business.columbia.edu/press-release/cbs-press-releases/opt-out-best-plan-donors); [AMA Journal of Ethics](https://journalofethics.ama-assn.org/article/does-how-we-ask-organs-determine-whether-people-decide-donate/2005-09); [Behavioral Policy, PDF](https://behavioralpolicy.org/wp-content/uploads/2020/01/Does-changing-defaults-save-lives_-Effectd-of-presumed-consent-organ-donation-policies.pdf)

**Dashboards: uma tela, num relance**
- [GUIA/especialista] Stephen Few (2004): dashboard é "a exibição visual da informação mais importante para atingir um ou mais objetivos, consolidada e organizada **numa única tela** para ser monitorada **num relance**"; por causa dos limites da memória de curto prazo, evitar rolagem e troca de telas. O 1º dos seus 13 erros é **exceder os limites de uma tela**; outros: contexto insuficiente, detalhe/precisão excessivos, medida inadequada (secundário) — [InformationWeek, Dashboard Confusion](https://www.informationweek.com/government/dashboard-confusion-2); [Few, Common Pitfalls, PDF via Berkeley](https://blogs.ischool.berkeley.edu/i247s13/files/2013/02/WhyMostDashboardsFail.pdf)
- [OPINIÃO] Crítica: a "tela única" é discutível no mundo mobile e uma página não garante visão num relance — [The Data School](https://www.thedataschool.co.uk/anh-vu/are-you-making-these-13-dashboard-design-mistakes/)
- [GUIA] NN/g: atributos pré-atentivos (comprimento, área, ângulo, posição 2D, cor) são percebidos sem atenção plena; **posição 2D e comprimento** são os que melhor representam quantidade (área e ângulo comparam mal: evitar pizza/donut para comparar) — [NN/g, Dashboards: preattentive](https://www.nngroup.com/articles/dashboards-preattentive/)
- [OPINIÃO de praticante] Guias de terceiros recomendam **4 a 6 KPIs** na visão de topo e o resto por revelação progressiva; não é número de pesquisa — [Domo, dashboard best practices](https://www.domo.com/learn/article/dashboard-design-examples-best-practices)

**Uso real de funcionalidades (a regra 80/20)**
- [DADO DE FORNECEDOR] Pendo 2019 (615 assinaturas com mais de 1 ano): **80% das funcionalidades raramente ou nunca são usadas**; "funcionalidade" = elemento marcado (tag) pelo cliente. Pendo estimou US$ 29,5 bi de P&D de nuvem gasto nisso — [Pendo, 2019 Feature Adoption Report](https://www.pendo.io/resources/the-2019-feature-adoption-report/); [Pendo, press release](https://prnewswire.com/news-releases/pendo-data-suggests-29-5-billion-in-global-cloud-rd-investment-squandered-when-software-features-go-unused-300789477.html)
- [DADO DE FORNECEDOR] Pendo: a adoção mediana de uma funcionalidade é **6,4%**; em outro post, 80% dos cliques vinham de **12%** das funcionalidades — [Pendo blog](https://www.pendo.io/pendo-blog/five-ways-to-increase-feature-adoption-rates/); [Mind the Product, 20% feature usage](https://www.mindtheproduct.com/overcoming-the-20-feature-usage-challenge/)
- [DADO FRACO] Standish Group (Jim Johnson, XP 2002): **45% nunca usadas, 19% raramente** (64% somadas). Mike Cohn mostra que veio de **apenas 4 aplicações internas**, sem produto comercial; não generalizar — [Mountain Goat Software, Are 64% of features really rarely or never used?](https://mountaingoatsoftware.com/blog/are-64-of-features-really-rarely-or-never-used)

**Filtros no Fiori**
- [GUIA] SAP Fiori, filter bar: normalmente **só um subconjunto dos filtros fica visível**; o resto vai para o diálogo "Adapt Filters"; escolher o controle de entrada mais simples; mostrar a contagem de filtros ativos ocultos; a barra recolhida resume até **5 filtros** aplicados e põe reticências; grupos adicionais começam recolhidos; variantes pré-definidas escondem filtros que raramente mudam — [SAP Fiori, Filter Bar usage v1-139](https://www.sap.com/design-system/fiori-design-web/v1-139/ui-elements/filter-bar/usage); [v1-148](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/filter-bar/usage)

### Inferences
- Para o AI Governance: a tela de entrada do gestor/CISO/DPO deve caber em **~4 blocos de informação** (por exemplo: 1 número-síntese, 1 tendência, 1 lista de no máximo 3 a 5 ações, 1 prova para o auditor). Isso é coerente com Cowan, Few e a regra de 4 a 6 KPIs, sem que nenhum deles prove um número exato de campos.
- Como menos de 5% mudam configurações, **cada parâmetro exposto é, para 95% dos clientes, uma decisão que o produto tomou por eles**. O padrão precisa ser o comportamento seguro e auditável (ver Pergunta 2). Parâmetro que só serve a 1 cliente vira variante/BAdI, não campo na tela.
- Governança de IA é o cenário onde Chernev prevê mais sobrecarga: tarefa difícil, preferência incerta (o gestor não sabe "qual regra quer"). Oferecer catálogo de 40 regras para escolher tende a gerar adiamento (choice deferral), não adoção. Melhor: regras recomendadas já ligadas, com "por quê".
- A meta-análise de 2010 (efeito ~zero) é argumento para não exagerar o "menos é mais" como lei; o argumento forte não é o número de opções em si, é o **custo de decisão sob incerteza**.
- Para filtros Fiori: list report com 15 filtros visíveis contraria a própria diretriz da SAP; o caminho guiado é 2 a 4 filtros visíveis + variantes nomeadas pelo trabalho ("Pendentes de mim", "Risco alto este mês").

### Gaps
- Não achei pesquisa com número máximo validado de campos/configurações por tela; os "4-6 KPIs" são recomendação de praticante.
- O texto primário de Few (Perceptual Edge) e o artigo da Science de Johnson & Goldstein não foram lidos nesta sessão (só resumos).
- Teoria da carga cognitiva de Sweller (1988, "Cognitive load during problem solving", Cognitive Science 12(2)) é a base canônica para carga intrínseca/extrínseca, mas não foi buscada nesta sessão; citar só após conferir.
- Não verifiquei dado específico de "% de configurações nunca mudadas" em softwares corporativos/SAP; o dado do Word é antigo.

---

## Pergunta 2: Que princípios e padrões fazem um produto de governança parecer simples e ainda confiável para auditores?

### Takeaway
O que a evidência de segurança mostra é que volume mata confiança: os SOCs ignoram entre ~35% e ~63% dos alertas (dados de fornecedores), e um aviso mal desenhado é clicado e ignorado 70% das vezes (Chrome, 2013). Os produtos elogiados (Wiz, Microsoft Secure Score, Vanta/Drata) ganham com o mesmo padrão: correlacionar muito sinal em poucos itens críticos, ordenar por impacto, ligar por padrão e manter a prova (evidência, trilha) a um clique, não na tela principal. Simplicidade para o gestor e profundidade para o auditor convivem por revelação progressiva.

### Cited Findings

**Fadiga de alertas (números de SOC)**
- [DADO DE FORNECEDOR] Vectra: SOCs **ignoram 62%** dos alertas; média de 3.832 alertas/dia; estudo posterior (1.450 profissionais) fala em **63% sem tratamento** e 2.992 alertas/dia em 2025 (Vectra vende triagem com IA) — [The Hacker News, State of AI in SOC 2025](https://thehackernews.com/2025/09/the-state-of-ai-in-soc-2025-insights.html); [Techzine](https://www.techzine.eu/news/security/138672/ai-does-not-save-soc-teams-from-the-signal-to-noise-malaise)
- [DADO DE FORNECEDOR] Prophet Security 2025 (~300 líderes): **40% dos alertas nunca são investigados**; 60% das equipes tiveram incidente ligado a alerta ignorado — [SecurityInfoWatch](https://www.securityinfowatch.com/ai/article/55315748/prophet-security-report-highlights-urgent-need-for-ai-in-socs)
- [DADO DE FORNECEDOR] IDC/FireEye 2020: **35%** dos analistas admitem ignorar alertas para lidar com o volume; **45%** dos alertas são falsos positivos — [Cybersecurity Dive](https://www.cybersecuritydive.com/news/security-alert-analyst-SOC-idc-fireeye/595111/)
- [DADO DE FORNECEDOR] Imperva 2018: **56%** dos profissionais de TI já ignoraram um alerta por experiência anterior com falso positivo; 27% recebem mais de 1 milhão de alertas/dia — [Imperva](https://www.imperva.com/blog/2018/05/27-percent-of-it-professionals-receive-more-than-1-million-security-alerts-daily/)
- [DADO DE FORNECEDOR] Splunk 2025: 54% (Reino Unido) dizem que alertas falsos desmoralizam a equipe; **13% global** suprimem/ignoram alertas de propósito — [Computer Weekly](https://www.computerweekly.com/news/366637587/Three-quarters-of-UK-IT-teams-beset-by-outages-due-to-missing-alerts)
- Nota: as definições de "ignorado" variam (descartado, nunca investigado, suprimido por política); os números não são comparáveis entre si.

**Pesquisa de avisos de segurança (USENIX)**
- [PESQUISA] Akhawe & Felt, "Alice in Warningland" (USENIX Security 2013), 25.405.944 exibições de aviso: usuários **atravessaram o aviso SSL do Chrome 70,2%** das vezes, contra **cerca de 1/3 no Firefox**; os autores concluem que **o desenho do aviso** muda muito o comportamento e que avisos frequentes e inválidos geram fadiga (estudo parcialmente financiado pelo Google) — [USENIX](https://www.usenix.org/conference/usenixsecurity13/technical-sessions/presentation/akhawe); [Google Research, PDF](https://research.google.com/pubs/archive/41323.pdf)
- [PESQUISA] Google testou 6 avisos SSL redesenhados no Chrome 29 (130.754 exibições) para reduzir a taxa de clique — [Experimenting At Scale With Google Chrome's SSL Warning](https://research.google.com/pubs/pub41927.html)

**"Painel único" (single pane of glass) como mito**
- [OPINIÃO] Dark Reading: o painel único dá visibilidade a montanhas de dados, mas **aumenta o campo** que o analista precisa vigiar — [Dark Reading, A Single 'Pain' Of Glass?](https://www.darkreading.com/cyber-risk/a-single-pain-of-glass-)
- [OPINIÃO/fornecedor] Visibilidade sozinha não melhora a detecção — [LevelBlue](https://www.levelblue.com/blogs/levelblue-blog/more-security-tools-rarely-mean-faster-detection); o gargalo do SOC é a decisão, não ver mais dados — [Torq](https://torq.io/?p=15610); o painel único talvez nem exista — [Netskope](https://netskope.com/blog/can-a-single-pane-of-glass-ever-be-discovered-for-cybersecurity)
- Não achei pesquisa independente que teste a promessa do "painel único"; as críticas são de comentaristas e fornecedores concorrentes.

**Padrões dos produtos elogiados**
- [DADO DE FORNECEDOR] Wiz: "toxic combination" = recurso com alta probabilidade de ser comprometido **e** alto impacto se comprometido; só isso vira "Issue crítica". O grafo junta riscos pequenos que isolados não importam — [Wiz, The anatomy of a Toxic Combination of Risk](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk)
- [DADO DE FORNECEDOR] Wiz: exemplo em que uma varredura tradicional marcou **171** máquinas mal configuradas e a correlação reduziu a **17** expostas e exploráveis (**−90%** de ruído); achados sem caminho de ataque viram "Posture Issues", rastreados à parte; duplicados agrupados num representante — [Wiz for CSPM](https://www.wiz.io/blog/wiz-for-cspm-a-modern-approach-to-cloud-security)
- [GUIA] Microsoft Secure Score: **um número**; ações de melhoria **ordenadas por impacto na nota por padrão**; cada ação vale **10 pontos ou menos**, a maioria binária (feito/não feito), algumas com crédito parcial pelo percentual coberto — [Microsoft Learn, Secure Score improvement actions](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions); [Microsoft Learn, Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)
- [GUIA] Comunidade Microsoft recomenda começar pelas ações de **baixa complexidade** para ganhar adesão — [Tech Community, operationalize Secure Score](https://techcommunity.microsoft.com/t5/security-compliance-and-identity/how-to-operationalize-microsoft-secure-score-in-your/ba-p/1168429)
- [OPINIÃO] G2: Drata **Ease of Use 9,1** e Vanta **8,9** (cerca de 1.000 e 2.000 avaliações); facilidade de uso é o principal "pró" dos dois; queixa recorrente do Drata: onboarding — [G2, Drata vs Vanta](https://www.g2.com/compare/vanta-vs-drata); [G2, Vanta reviews](https://www.g2.com/products/vanta/reviews)

**Os odiados: GRC tradicional**
- [OPINIÃO] SAP Access Control no Capterra (32 avaliações, facilidade 4,1): difícil de configurar, difícil para o usuário final aprender, interface datada; no G2 (31 avaliações) a implantação inicial é complexa e demorada — [Capterra, SAP Access Control](https://www.capterra.com/p/81249/GRC-Access-Control/reviews/); [G2, SAP Access Control](https://www.g2.com/products/sap-access-control/reviews)
- [OPINIÃO] SAP Risk Management no G2: interface complexa que exige treino significativo — [G2, SAP Risk Management](https://g2.com/products/sap-risk-management/reviews)
- [OPINIÃO] Gartner Peer Insights (GRC): "interface desatualizada e administração pesada" — [Gartner, GRC solutions](https://external.pi.gpi.aws.gartner.com/reviews/product/grc-solutions)
- [OPINIÃO] Archer: curva de aprendizado por "muitos drop-downs e botões que levam a vários lugares"; Capterra facilidade **3,8**; Gartner **4,0** (171 notas) vs ServiceNow GRC **4,4** (86); ServiceNow IRM: "não intuitivo, difícil de implantar" — [G2, Archer](https://www.g2.com/products/rsa-archer/reviews); [Capterra, Archer](https://www.capterra.com/p/176996/RSA-Archer/reviews/); [Gartner, Archer vs ServiceNow](https://www.gartner.com/reviews/market/integrated-risk-management/compare/product/archer-599678057-vs-servicenow-governance-risk-and-compliance-grc); [G2, ServiceNow IRM](https://www.g2.com/products/55255/reviews)
- [OPINIÃO] Soterion (ferramenta de acesso SAP de terceiro) é elogiado pela interface amigável — [G2, Soterion](https://g2.com/products/soterion/reviews)

**Seguro por padrão como UX**
- [GUIA] CISA/NSA/FBI e parceiros (2023, atualizado em out/2023): "secure by design" inclui "secure by default"; o produto sai com a segurança ligada, sem custo extra, e o **ônus sai do cliente e vai para o fabricante** — [CISA/IC3, Secure by Design, PDF](https://ic3.gov/CSA/2023/231016-2.pdf); [CISA alert out/2023](https://cisa.gov/news-events/alerts/2023/10/16/cisa-nsa-fbi-and-international-partners-release-updated-secure-design-guidance); [Cloudflare, leitura do guia](https://blog.cloudflare.com/secure-by-default-understanding-new-cisa-guide/)
- [OPINIÃO/secundário] Exemplos práticos citados: eliminar senha padrão, **dar logs de auditoria ao cliente sem custo** — [BlackBerry](https://blackberry.com/us/en/solutions/endpoint-security/zero-trust-security/secure-by-design)

**Revelação progressiva**
- [GUIA/PESQUISA] NN/g: revelação progressiva adia funções avançadas ou raras para uma tela secundária, deixando o produto mais fácil de aprender e **menos propenso a erro**; o difícil é acertar a divisão entre o inicial e o secundário; o acesso ao avançado deve ser visível e simples — [NN/g, Progressive Disclosure](https://www.nngroup.com/articles/progressive-disclosure/)
- [PESQUISA] NN/g, "training wheels": quem começou limitado a um conjunto central de funções **se saiu melhor depois nas funções avançadas** — [NN/g, Training Wheels UI](https://www.nngroup.com/articles/training-wheels-user-interface/)

### Inferences
- **Padrão "poucas issues críticas" (Wiz) aplicado ao SAP:** o AI Governance não deve listar todo uso de IA nem todo desvio; deve correlacionar (dado sensível + usuário com acesso amplo + IA externa sem contrato, por exemplo) e mostrar só a combinação perigosa. Meta inferida: a tela inicial com **3 a 5 itens**, cada um com "por que importa" e "o que fazer".
- **Padrão "um número + ações por impacto" (Secure Score):** uma nota de postura de IA no SAP, com cada ação valendo pontos e ordenada pelo ganho. É o formato que o gestor entende e o diretor repete na reunião.
- **Aviso só quando vale:** os 70% do Chrome e os 35 a 63% dos SOCs mostram que o alerta que se repete sem consequência treina o usuário a ignorar. Regra inferida: todo alerta precisa ser acionável e raro; o resto vai para um relatório periódico, não para notificação.
- **Confiança do auditor não vem da tela cheia, vem da prova a um clique:** cada número da tela principal deve abrir a evidência (quem, quando, qual regra, qual objeto SAP, trilha imutável). Simplicidade na superfície, profundidade na camada 2: revelação progressiva aplicada à auditoria. O log de auditoria vem ligado e não se desliga (secure by default).
- **Contra o GRC odiado:** as queixas de SAP GRC/Archer/ServiceNow se repetem em três eixos: implantação pesada, muitos caminhos/botões, treino necessário. O diferencial vendável é o oposto mensurável: ligar e ver valor no mesmo dia, sem treino.
- Não prometer "painel único"; prometer "a decisão de hoje".

### Gaps
- Todos os números de fadiga de alerta são de fornecedores; não achei estudo acadêmico independente com % de alertas ignorados em SOC.
- Outros artigos SOUPS sobre avisos e usabilidade de segurança (por exemplo, a linha de pesquisa de Felt, Reeder et al. sobre avisos do Chrome; Bravo-Lyons et al.) não foram lidos nesta sessão.
- Não achei pesquisa sobre como auditores avaliam a confiança em dashboards simplificados; a inferência de "prova a um clique" é opinião de design.
- Linear (benchmark de design), Stripe Radar, 1Password e Apple não foram pesquisados nesta sessão por limite de chamadas; não há citação para eles aqui.
- Não achei estudo específico sobre por que dashboards de SIEM/GRC falham além das críticas de praticantes e das avaliações de usuário.

---

## Pergunta 3: O que seria "exceder expectativas" (encantar) para um gestor SAP, e como decidir o que NÃO construir?

### Takeaway
No Fiori, a própria SAP define simplicidade como "1 usuário, 1 cenário, 3 telas" e papel (role-based) como princípio; ferramentas de GRC SAP são criticadas exatamente por implantação longa e treino. Encantar, para o gestor SAP, é ver valor no primeiro dia sem configurar, dentro do Launchpad que ele já usa, com uma resposta clara ("está tudo bem? o que faço?") e prova pronta para a auditoria. Para decidir o que não construir, os dados de uso (80% das funcionalidades raras ou nunca usadas, mediana de adoção 6,4%, ambos de fornecedor) justificam começar pelo trabalho a fazer de cada papel e cortar o resto.

### Cited Findings

**SAP Fiori: simples e por papel**
- [GUIA] Os cinco princípios do Fiori: **role-based, adaptive, simple, coherent, delightful** — [SAP Design System, Design Principles](https://www.sap.com/design-system/fiori-design-web/v1-96/discover/sap-design-system/vision-and-mission/design-principles)
- [GUIA, versão antiga] Modelo **1-1-3: 1 usuário, 1 cenário (caso de uso), 3 telas**; o Fiori decompõe aplicações complexas em experiências por tarefa, com uma entrada central por usuário — [SAP Help, Fiori (versão antiga)](https://help.sap.com/saphelp_fiorierpx1_100/helpdata/en/2c/2c7252752e9f11e10000000a441470/content.htm); [Tutorialspoint, SAP Fiori](https://www.tutorialspoint.com/sap_fiori/sap_fiori_introduction.htm). Nota: as páginas atuais do SAP Design System descrevem "simple" sem repetir o 1-1-3.
- [GUIA] Boas práticas de apps Fiori no S/4HANA — [SAP, Best Practices for Designing SAP Fiori Apps](https://www.sap.com/design-system/fiori-design-web/v1-142/discover/sap-products/sap-s4hana-only/best-practices-for-designing-sap-fiori-apps)
- [GUIA] Filter bar: poucos filtros visíveis, resto em "Adapt Filters", variantes para esconder o que raramente muda (ver Pergunta 1) — [SAP Fiori, Filter Bar](https://www.sap.com/design-system/fiori-design-web/v1-148/ui-elements/filter-bar/usage)

**O que o gestor SAP odeia hoje (avaliações)**
- [OPINIÃO] SAP Access Control: "difícil de configurar e difícil para o usuário final aprender a usar direito", interface datada — [Capterra](https://www.capterra.com/p/81249/GRC-Access-Control/reviews/)
- [OPINIÃO] SAP Risk Management: interface complexa que exige treino significativo para novos usuários — [G2](https://g2.com/products/sap-risk-management/reviews)

**Quanto se constrói à toa (para justificar cortar)**
- [DADO DE FORNECEDOR] 80% das funcionalidades raramente ou nunca usadas (Pendo, 615 assinaturas) — [Pendo 2019](https://www.pendo.io/resources/the-2019-feature-adoption-report/)
- [DADO DE FORNECEDOR] Adoção mediana por funcionalidade 6,4% — [Pendo blog](https://www.pendo.io/pendo-blog/five-ways-to-increase-feature-adoption-rates/)
- [DADO FRACO] 45% nunca + 19% raramente (Standish, 4 apps internos; não generalizar) — [Mountain Goat Software](https://mountaingoatsoftware.com/blog/are-64-of-features-really-rarely-or-never-used)
- [PESQUISA] Começar com um conjunto central limitado melhora o desempenho posterior até nas funções avançadas (training wheels) — [NN/g](https://www.nngroup.com/articles/training-wheels-user-interface/)

**Padrões de "encantamento" com evidência indireta**
- [GUIA] Microsoft recomenda começar pelas ações de baixa complexidade para ganhar adesão (vitória rápida) — [Tech Community](https://techcommunity.microsoft.com/t5/security-compliance-and-identity/how-to-operationalize-microsoft-secure-score-in-your/ba-p/1168429)
- [OPINIÃO] Vanta e Drata: facilidade de uso e automação (coleta automática de evidência) são os pontos mais elogiados; onboarding é a queixa — [G2, Drata vs Vanta](https://www.g2.com/compare/vanta-vs-drata)
- [GUIA] CISA: o fabricante assume o ônus da segurança; o cliente não deveria precisar de guia de endurecimento para ficar seguro — [Cloudflare sobre o guia CISA](https://blog.cloudflare.com/secure-by-default-understanding-new-cisa-guide/)

### Inferences
- **"Exceder expectativas" para o gestor SAP (opinião fundamentada nos achados):**
  1. **Valor no dia 1 sem configurar:** instalou, já mostra o primeiro achado real do S/4 dele (contraste direto com "implantação complexa e demorada" do SAP GRC). Métrica sugerida: tempo até o primeiro achado (time-to-value) em minutos, não semanas.
  2. **Uma resposta, não um painel:** "Sua postura de IA: 72/100; 3 coisas para fazer esta semana" (padrão Secure Score), cada uma com impacto em pontos.
  3. **Dentro do que ele já usa:** tile no Fiori Launchpad, por papel (gestor, CISO, DPO veem coisas diferentes: 1-1-3), sem nova ferramenta.
  4. **Pronto para o auditor sem trabalho extra:** cada item com evidência e trilha a um clique; exportação da prova (o encanto do Vanta/Drata é a evidência automática).
  5. **Silêncio quando está tudo bem:** poucos alertas, raros e acionáveis; nada de notificação que se repete.
- **Kano aplicado (inferência; modelo não lido nesta sessão):** básicos = trilha de auditoria, controle de acesso, dado não sai do SAP (ausência causa rejeição, presença não encanta); desempenho = rapidez, cobertura; encantadores = o achado correlacionado que ele não sabia ("este usuário com acesso a folha de pagamento mandou dado para IA externa") e o relatório de auditoria que sai pronto.
- **Como decidir o que NÃO construir:** para cada funcionalidade proposta, perguntar (a) qual trabalho de qual papel ela resolve (JTBD), (b) quantos clientes precisam dela, (c) se pode ser padrão em vez de opção, (d) se cabe na camada 2 (revelação progressiva) em vez da tela inicial. Com adoção mediana de 6,4% por funcionalidade, a hipótese nula para qualquer funcionalidade nova é "não será usada".
- Configuração por cliente que existe só para um caso: BAdI/variante, fora da tela.

### Gaps
- Jobs To Be Done, modelo de Kano (Kano 1984) e opportunity solution tree (Teresa Torres, Product Talk) não foram lidos nesta sessão; as aplicações acima são inferência, citar as fontes canônicas só após conferir.
- Não achei crítica publicada e específica a apps Fiori elements sobrecarregados de filtros (só a diretriz oficial que recomenda o contrário); valeria buscar no SAP Community.
- Não achei dado de "time-to-value" de ferramentas de GRC SAP (semanas/meses de implantação) com número; só as queixas qualitativas.
- Não achei pesquisa com gestores SAP, CISOs ou DPOs sobre o que os encanta; a lista de "exceder expectativas" é opinião derivada.

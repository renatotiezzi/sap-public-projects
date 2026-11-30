# Mercado de cibersegurança SAP (vulnerabilidade, patch, detecção de ameaça, postura): o que um produto dentro do S/4 pode fazer diferente

Notas de pesquisa de 25/11/2026. Fontes: sites e comunicados dos fornecedores, Microsoft Learn, SAPinsider, relatórios da Onapsis, G2/Gartner e notícias. Muitos números vêm de fornecedores, que medem a própria base de clientes; isso vai indicado em cada item. Algumas páginas recusaram a leitura automática (securitybridge.com respondeu 403, e o PDF do SAPinsider é só imagem). Nesses casos o dado veio de comunicados ou de reportagens que os citam, e o texto diz isso.

## 1. Fornecedores: o que cada um faz, como aparece na tela, preço e lacunas

### Takeaway
O mercado se divide em três grupos. O primeiro são as plataformas completas de segurança SAP: SecurityBridge (roda dentro do SAP), Onapsis (appliance ou nuvem externa, a maior em pesquisa de ameaças), Pathlock CAC e Layer Seven. O segundo são as ferramentas de operação ou de autorização com um módulo de segurança: Avantra (aplicação de notas), Xiting (autorizações), Protect4S (scanner). O terceiro são os SIEMs que só recebem os logs: Microsoft Sentinel for SAP, SAP ETD e Splunk. Em 2026, todos entraram na IA: um assistente em linguagem natural, um gateway MCP para os agentes consultarem a inteligência do fornecedor e a análise de código com IA. Nenhum material público mostra algum deles governando o agente de IA que já age dentro do SAP do cliente. Preço público é raro: só o Sentinel publica um (US$ 2 por hora por SID de produção), e uma página da Pathlock fala em "a partir de US$ 30 mil por ano".

### Cited Findings

**SecurityBridge**
- Capacidades no perfil de parceiro SAP: detecção de ameaças em tempo real e monitoramento de vulnerabilidades, integração com SIEM, gestão de incidente e resposta, monitoramento de segurança e conformidade, segurança de código, segurança de interface e gestão de patches — [SAP Partner profile](https://www.sap.com/partners/profile/securitybridge)
- Segundo a página da SAP, a plataforma "reside dentro do ambiente SAP", sem hardware adicional. É o principal diferencial dela frente à Onapsis — [SAP Store (LatAm)](https://www.sap.com/latinamerica/products/artificial-intelligence/partners/securitybridge-gmbh-securitybridge-platform-for-cybersecurity-and-compliance.html)
- O conteúdo pronto funciona sem infraestrutura externa (página do produto, citada pela busca; a leitura direta deu 403) — [SecurityBridge platform overview](https://securitybridge.com/products/platform-overview/)
- Coloca checagens de segurança no ATC (ABAP Test Cockpit) e no fluxo de transporte (TMS) — [SAP Store — Code Vulnerability Analyzer da SecurityBridge](https://www.sap.com/norway/products/technology-platform/partners/securitybridge-gmbh-code-vulnerability-analyzer.html)
- Lançou um Code Vulnerability Analyzer com IA — [DRJ](https://drj.com/industry_news/securitybridge-unveils-ai-powered-code-vulnerability-analyzer-to-strengthen-sap-security/)
- DLP: a página de parceiro SAP aponta um "Data Loss Prevention for SAP – Solution Brief". O conteúdo do brief não foi lido — [SAP Partner profile](https://www.sap.com/partners/profile/securitybridge)
- AI Security Companion: anunciado em dez/2025, com GA prevista para o 1º tri de 2026 e incluído na assinatura padrão sem custo adicional. É treinado na base de conhecimento SAP da empresa — [Channel Insider](https://www.channelinsider.com/security/tools-and-platforms/securitybridge-ai-security-companion-sap/); [DBTA](https://www.dbta.com/Editorial/News-Flashes/SecurityBridge-Debuts-AI-Security-Companion-for-SAP-172840.aspx)
- Desde abr/2026 o Companion age como agente e conduz o fluxo inteiro: interpreta a pergunta, busca os dados e escolhe o formato da saída. Um texto de mai/2026 de um cofundador diz que o agente de IA não deve virar superusuário nem pular a aprovação, e descreve uma fila em que uma pessoa nomeada aprova a ação do agente com escopo e janela de tempo. Isso parece conceito, não produto lançado (via busca; a página não foi lida) — [SecurityBridge — AI powered SAP security from code to SOC](https://securitybridge.com/ai-powered-sap-security-from-code-to-soc/)
- Mais de 7.500 sistemas SAP protegidos no mundo (comunicado em português) — [Business Wire PT](https://www.businesswire.com/news/home/20250513818682/pt)
- Em 2025 comprou a CyberSafe (MFA e SSO para SAP) — [406 Ventures](https://www.406ventures.com/?p=1580)
- No G2, os usuários acham a SecurityBridge mais fácil de usar e configurar que a Onapsis, mas preferem negociar com a Onapsis — [G2 compare](https://www.g2.com/compare/securitybridge-platform-vs-the-onapsis-platform)

**CRIS (Cybersecurity Resilience Index for SAP), da SecurityBridge, mar/2026**
- Lançado em 17/03/2026. Cobre 8 áreas de responsabilidade (AoRs), com mais de 550 checagens, sobre dados anônimos da base de clientes, e é atualizado a cada seis meses — [Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking)
- Notas por área: controles de aplicação 40% (a mais baixa), sistema operacional 100%, autorizações 68%, proteção de dados 65% — [SAPinsider](https://sapinsider.org/blogs/sap-security-maturity-benchmarking-cris/); [e3mag](https://e3mag.com/en/sap-security-on-the-test-bench/)
- O Basis aparece como a camada mais fraca, com 58% das checagens conformes nos sistemas "endurecidos". Isso conflita com a leitura "aplicação 40% = a mais baixa"; os dois números parecem vir de recortes diferentes — [SecurityBrief](https://securitybrief.news/story/sap-basis-emerges-as-weakest-link-in-new-cris-index)
- Cliente novo começa tipicamente entre 30% e 40% — [Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking)
- Ressalva: é benchmark do fornecedor sobre os próprios clientes, uma amostra autosselecionada — [SAPinsider](https://sapinsider.org/blogs/sap-security-maturity-benchmarking-cris/)

**Onapsis (Assess, Defend, Control, Research Labs)**
- O Onapsis Research Labs diz ter descoberto e ajudado a corrigir mais de 1.000 zero-days em SAP — [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)
- Papéis dos produtos: o Assess varre e prioriza o patch, e o Defend monitora em tempo real, com regras prontas para os exploits do SAPMAP — [SAPinsider — SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)
- Onapsis Agentic Gateway (17/03/2026): um MCP Gateway que deixa agentes aprovados (Copilot, Claude, Gemini, ChatGPT e agentes próprios) consultarem a inteligência da Onapsis. Inclui fluxos em linguagem natural (ex.: "liste as vulnerabilidades críticas abertas no S/4 principal"), raciocínio com contexto, privacidade dos metadados SAP e a visão "Shields-Up", que cruza um zero-day novo com a paisagem do cliente. Era prévia no SAPinsider e na RSA 2026, sem data de GA nem preço — [Business Wire via FinancialContent](https://www.financialcontent.com/article/bizwire-2026-3-17-onapsis-unveils-industry-first-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows)
- A priorização no guia de 2026 pergunta se a ameaça está ativa (explorabilidade) e qual é o impacto no negócio — [Onapsis — Threat Intelligence program 2026](https://onapsis.com/blog/building-sap-threat-intelligence-program-2026/)
- Parceria com a SAP em pesquisa desde 2009, ampliada para resposta a incidente — [Onapsis](https://onapsis.com/?p=19127)

**Pathlock (Cybersecurity Application Controls, CAC)**
- O CAC cobre gestão de vulnerabilidade, varredura de código, detecção de ameaça em tempo real, controle de transporte e perfil da aplicação. Junta controles preventivos (mascaramento de dado, acesso dinâmico) e detectivos — [Pathlock CAC](https://pathlock.com/products/cybersecurity-application-controls/); [Help Net Security](https://www.helpnetsecurity.com/2025/06/06/pathlock-sap-cybersecurity/)
- Detecção: mais de 70 fontes de log e mais de 1.500 assinaturas. A Pathlock diz que o tempo de detecção e remediação cai 80% (número do fornecedor) — [Pathlock — Threat Detection](https://pathlock.com/products/sap-threat-detection-tool-for-enterprise/)
- Em fev/2026 integrou a detecção ao Microsoft Sentinel for SAP (S/4, RISE PCE, ECC) — [ERP Today](https://erp.today/pathlock-sap-threat-detection-microsoft-sentinel-siem/)
- Preço: uma página da Pathlock fala em "a partir de US$ 30.000 por ano" para a solução do ciclo completo. O número veio pelo resumo da busca e a página não foi lida — [Pathlock — Threat Detection](https://pathlock.com/products/sap-threat-detection-tool-for-enterprise/)
- Tem página em português (`/pt/`), sinal de presença ou interesse no Brasil — [Pathlock PT](https://pathlock.com/pt/products/sap-threat-detection-tool-for-enterprise/)

**Avantra (notas de segurança e patch)**
- Cruza as notas publicadas com o inventário dos sistemas e diz quais se aplicam. Isso vale para SAP Notes, HotNews, kernel e patch de SO, "em muitos casos", não em todos. Depois faz a triagem automática, notifica com um relatório de impacto e aplica o patch por workflow, "muitas vezes sem intervenção manual" — [Avantra — Patching & Security](https://www.avantra.com/platform/patching-security/)
- Na tela: um painel "SAP Security & Auditing" lista as HotNews com nota, título do CVE, componente e CVSS, e a maioria aparece como prioridade "Very high" — [Avantra — Patching & Security](https://www.avantra.com/platform/patching-security/)
- IA: AIOps, análise de causa raiz com IA, Avantra AIR e "Bring your own AI (MCP)". Não há IA própria descrita para a priorização de notas. O preço não é público (página de pacotes e demo) — [Avantra — Patching & Security](https://www.avantra.com/platform/patching-security/)
- Gartner Peer Insights: 4,1 em 8 avaliações — [Gartner](https://www.gartner.com/reviews/market/sap-security-software/compare/product/avantra-388674590-vs-cybersecurity-extension-for-sap)

**Layer Seven Security (Cybersecurity Extension for SAP)**
- Mais de 5.000 checagens de vulnerabilidade. Oferece workarounds para muitas HotNews e notas de alta prioridade quando o patch oficial não pode ser aplicado (patch virtual) — [SAPinsider — Buyer's guide](https://sapinsider.org/articles/buyers-guide-for-sap-cybersecurity-solutions/)
- A edição para NetWeaver dispensa a plataforma de ALM (o Solution Manager) — [SAPinsider](https://sapinsider.org/map/layer-seven-launches-new-edition-of-cybersecurity-extension-for-sap/)
- Foi eleita solução de proteção do ano em 2025, entre outros motivos pelo "preço transparente", mas o número não aparece — [SAPinsider](https://sapinsider.org/map/layer-seven-securitys-cybersecurity-extension-for-sap-named-top-protection-solution-for-2025). O G2 diz que não há preço publicado — [G2](https://www.g2.com/products/layer-seven/pricing)
- Gartner: 4,3 em 6 avaliações — [Gartner](https://www.gartner.com/reviews/market/sap-security-software/compare/product/avantra-388674590-vs-cybersecurity-extension-for-sap)

**Protect4S (ERP Security B.V.)**
- Ciclo em três etapas: varre os sistemas conectados e pontua as vulnerabilidades, depois dá a orientação SAP de cada achado. A detecção de ameaças é o segundo pilar, e um Code Scanner estava em desenvolvimento. A varredura inicial dá, em média, CVSS 6,0 por achado. O fornecedor diz ter reportado mais de 100 vulnerabilidades SAP novas — [e3mag](https://e3mag.com/en/protect4s-the-monthly-sap-patch-day-loses-its-terror/)

**Xiting**
- O XAMS é foco em autorização: desenho de papéis, montagem automática e análise de licença; o SAP Security Check usa o XAMS para varrer o sistema — [SAP Store — XAMS](https://www.sap.com/sk/products/financial-management/partners/xiting-ag-xiting-authorizations-management-suite-extended.html); [SAPinsider — Security Check](https://sapinsider.org/vs_resources/sap-security-check)
- Em 2025 lançou a Xiting Security Platform (XSP), em nuvem e por assinatura — [Accessnewswire](https://www.accessnewswire.com/newsroom/en/computers-technology-and-internet/xiting-launches-new-security-platform-xsp-1025962)
- Gartner: 4,8 em 4 avaliações (amostra minúscula) — [Gartner](https://www.gartner.com/reviews/market/sap-security-software/compare/product/xiting-authorizations-management-suite-xams-vs-cybersecurity-extension-for-sap)

**RedRays**
- O ABAP Code Scanner com IA tem edições Web e Cloud (BTP) comerciais e um CLI open source que lê fonte ABAP exportada fora do sistema — [OWASP — Web Edition](https://owasp.org/abap-code-scanner/web-edition.html); [OWASP — BTP Edition](https://owasp.org/abap-code-scanner/btp-edition.html)
- Sem preço público no G2. Está no AWS Marketplace, com a cobrança feita direto com o fornecedor — [G2](https://www.g2.com/products/redrays-security-platform/pricing); [AWS Marketplace](https://aws.amazon.com/marketplace/pp/prodview-x6xpidzbfquie)

**Microsoft Sentinel solution for SAP**
- Monitora a lógica de negócio, a aplicação, o banco e o SO. Lê o Security Audit Log, os documentos de mudança (CDHDR/CDPOS) e o mestre de usuários com papéis e autorizações. Também lê o audit log do HANA e o SAP LogServ (no RISE: Cloud Connector, AS Java, Web Dispatcher, SO, rede) — [Microsoft Learn — SAP applications overview](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-applications-overview)
- Detecções: uso de usuário privilegiado ou de emergência, desligar o audit log, função sensível, ICF nova exposta à internet, RFC direto em tabela sensível, download em massa, força bruta. Também acompanha os parâmetros de segurança e a saúde do sistema — [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-applications-overview)
- Arquitetura: o conector "agentless" usa o SAP Integration Suite (Cloud Integration) como middleware, mais o Cloud Connector; não pede VM nem contêiner na paisagem. Há uma solução separada para o BTP, pela API do audit log — [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-applications-overview); [Microsoft Learn — solution overview](https://learn.microsoft.com/en-us/azure/sentinel/sap/solution-overview)
- Na tela: workbooks, analytics rules, playbooks (SOAR) e incidentes no Sentinel/Defender XDR, com o Security Copilot ajudando na investigação — [Microsoft Learn — solution overview](https://learn.microsoft.com/en-us/azure/sentinel/sap/solution-overview)
- Preço: instalar é grátis. Fora do ISOC, cobra US$ 2/hora por SID de produção ativo, e o sistema de status desconhecido conta como produção. Com a mudança de preço anunciada para o ISOC, a taxa por sistema some. A ingestão é cobrada à parte, pelo volume — [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-applications-overview); [Tech Community — Run agentless SAP connector cost-efficiently](https://techcommunity.microsoft.com/blog/microsoftsentinelblog/run-agentless-sap-connector-cost-efficiently/4464781)
- A página cita o ataque de cadeia de suprimentos ao SAP CAP em abr/2026 (um worm em componentes de desenvolvimento, chegando ao BTP) — [Microsoft Learn — solution overview](https://learn.microsoft.com/en-us/azure/sentinel/sap/solution-overview)

**SAP Enterprise Threat Detection (ETD) e Focused Run**
- O ETD é o SIEM da própria SAP. O log collector reúne os eventos, que são enriquecidos, normalizados, pseudonimizados e correlacionados na nuvem. Para o S/4HANA Cloud não precisa de collector — [SAP — ETD](https://www.sap.com/india/products/financial-management/enterprise-threat-detection.html)
- O serviço gerenciado tem mais de 45 casos de ataque prontos e alerta 24x7 com investigação priorizada (deck SAP de 2023) — [SAP User Groups — ETD cloud edition](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/230720_etd_cloud_edition_and_managed_service.pdf); [Descrição do serviço, v3 2024](https://assets.cdn.sap.com/agreements/product-policy/css/service-specifications/sap-enterprise-threat-detection-cloud-edition-alert-monitoring-service-description-english-v3-2024.pdf)
- As páginas regionais se contradizem: algumas mostram tenant de teste e demo, e uma diz que a edição cloud é exclusiva para parceiros — [SAP — ETD](https://www.sap.com/central-asia-caucasus/products/financial-management/enterprise-threat-detection.html)
- O Focused Run aparece no portfólio de segurança como forma de "identificar e remediar vulnerabilidades no ABAP" (deck de 2022). Não achei como ele se integra ao ETD — [SAP User Groups 2022](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220421_overview_of_sap_security_products_and_services.pdf)

### Inferences
- A SecurityBridge é o concorrente mais próximo do desenho "dentro do S/4, sem appliance". O diferencial do AI Governance não pode ser só "nativo": tem de ser o que a SecurityBridge não liga, isto é, o agente de IA, o uso real do componente e o dado pessoal (LGPD) que ele toca.
- O "MCP Gateway" da Onapsis é um MCP de leitura da inteligência dela para os agentes do cliente. Não é um gateway que governa o que os agentes fazem no S/4. Os nomes se parecem, os papéis são opostos, e isso precisa ficar claro na mensagem de produto.
- Sentinel e ETD dependem de levar o log para fora (Integration Suite, nuvem). O cliente que não quer tirar log do SAP, ou não tem Integration Suite, fica sem cobertura. Um produto dentro do SAP pode ser a fonte enriquecida que alimenta esses SIEMs, em vez de concorrer com eles.

### Gaps
- Não consegui ler as páginas de produto da SecurityBridge (403). Ficaram sem confirmação: a arquitetura exata (add-on ABAP), as telas do "Interface Traffic Monitor" e do DLP e o preço.
- Telas da Onapsis (Assess/Defend/Control), da Layer Seven e da Protect4S: não achei descrição pública confiável, só a lista de recursos.
- Splunk para SAP: não pesquisado nesta rodada (o app/add-on da SAP para Splunk, os parceiros). Fica em aberto.
- Não achei em fonte indexada nenhuma aquisição da Protect4S, que o pedido sugeria.

## 2. Priorização dos patches mensais e tempo para aplicar

### Takeaway
A janela entre a nota e a exploração caiu de uma mediana de 489 dias (2021) para 1 a 3 dias (2025–2026), segundo a Onapsis. Enquanto isso, a mediana para aplicar o patch crítico subiu de 32 para 43 dias. Os fornecedores priorizam por CVSS, explorabilidade ativa, exposição à internet e componente instalado. Onde não dá para aplicar, oferecem o patch virtual (workaround ou monitoração compensatória). Não achei estatística pública e independente de "dias para aplicar HotNews" em paisagens SAP.

### Cited Findings
- Mediana da nota à exploração pública ou PoC: 489 dias em 2021, 1 a 3 dias em 2025–2026. Nos CVEs SAP com exploração verificada desde abr/2025, ela veio entre 0,3 e 24 dias depois da divulgação (relatório Onapsis × Recorded Future, 29/10/2026) — [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)
- A SAP previa cerca de 220 Security Notes em 2026, um recorde. A Onapsis diz que o ciclo trimestral de patch ficou "obsoleto" — [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)
- Mediana para aplicar o patch de vulnerabilidade crítica: de 32 para 43 dias (+34%). A empresa mediana leva 43 dias para aplicar o patch SAP. A exploração de vulnerabilidade responde por 31% das brechas, e a exploração em massa vem em até cinco dias. O Storm-1175 explorou o NetWeaver em menos de 24 h e instalou o ransomware Medusa (leitura da Onapsis sobre o Verizon DBIR 2026) — [Onapsis — DBIR 2026](https://onapsis.com/blog/2026-verizon-dbir-sap-netweaver-manufacturing-retail/)
- A pesquisa do SAPinsider de 2026 (abr–jun/2026) diz que acompanhar notas e patches segue entre os maiores desafios, e que boa parte da comunidade pode não conseguir aplicar o patch crítico por algum tempo. A edição de 2025 apontava duas causas principais do atraso: agendar o downtime e validar se a nota foi aplicada certo (via resumo da busca; o PDF é só imagem e não deu para ler) — [SAPinsider Benchmark 2026 (PDF)](https://sapinsider.org/wp-content/uploads/2026/07/0726-SAPinsider-Benchmark-Research-Report-Cybersecurity-Threats-Detailed-Findings.pdf); [SAPinsider — Patch Day risk analysis](https://sapinsider.org/articles/sap-security-patch-day-risk-analysis/)
- Critérios da Onapsis: a explorabilidade ("a ameaça está ativa?") e o impacto no negócio. HotNews e High Priority entram em cadência de emergência, e os sistemas de menor prioridade recebem controle compensatório virtual. Onde o patch imediato é impossível, a monitoração em tempo real é o controle compensatório para tentativa de zero-day e transporte ABAP não autorizado — [Onapsis — programa 2026](https://onapsis.com/blog/building-sap-threat-intelligence-program-2026/); [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)
- Ordem recomendada: avaliar (inclusive o não produtivo), aplicar primeiro nos sistemas expostos à internet, reduzir a alcançabilidade e monitorar a camada de aplicação — [SAPinsider — SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)
- Exposição como critério: o post da Zscaler sobre o Patch Day de nov/2026 (quatro falhas CVSS 10,0) diz que a falha crítica é usada como arma em dias, às vezes antes do patch, e que a exposição decide a urgência — [Zscaler](https://www.zscaler.com/de/blogs/product-insights/sap-november-2026-patch-day-four-cvss-10-0-flaws-and-why-exposure-matters)
- Componente instalado como critério: a Avantra cruza a nota com o inventário real, e a tela mostra CVSS e componente — [Avantra](https://www.avantra.com/platform/patching-security/)
- Patch virtual e workaround: a Layer Seven dá workarounds para HotNews e High Priority quando o patch não pode entrar — [SAPinsider — Buyer's guide](https://sapinsider.org/articles/buyers-guide-for-sap-cybersecurity-solutions/)
- Casos recentes que pressionam a priorização: OVERPASS (CVE-2026-44756, CVSS 10, no EPP, remoto e sem autenticação, set/2026) — [Onapsis — OVERPASS](https://onapsis.com/blog/sap-overpass-remediation/); S4GET (CVE-2026-58240, no Message Server) — [CERT-EU 2026-011](https://cert.europa.eu/publications/security-advisories/2026-011/); ICM2Shell e PROXYGATE (nov/2026, CVSS 10, no ICM/Web Dispatcher, na borda da rede) — [GBHackers](https://gbhackers.com/critical-sap-proxygate-and-icm2shell-vulnerabilities/)
- O exploit do OVERPASS que os mantenedores do SAPMAP diziam reter estava nos commits do repositório: todo clone já o tem, e a defesa deve tratá-lo como público — [SAPinsider — SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)

### Inferences
- Com a exploração chegando antes do patch (1–3 dias contra 43), o valor está no que fazer nos 40 dias do meio: dizer se o componente vulnerável é usado de verdade (as estatísticas de workload mostram transação, RFC e serviço chamados), se está exposto e qual controle compensatório ligar já (bloquear o ICF, o RFC, o usuário). Um produto que já lê o SAL e o workload por hora consegue isso sem appliance.
- "Validar se a nota foi aplicada certo" é uma dor citada. Ler a SNOTE/CWBNT e as versões dentro do sistema e mostrar "aplicada e efetiva" é diferencial barato.

### Gaps
- Não achei número independente (fora de fornecedor) de dias para aplicar HotNews, nem o recorte para Brasil ou América Latina.
- O conteúdo numérico do PDF do SAPinsider 2026 (percentuais, perfil dos respondentes, região) não foi lido; é preciso OCR.

## 3. O ângulo da IA: agente e MCP como nova superfície de ataque, e a IA na triagem

### Takeaway
O fato mais forte de 2026 é o SAPMAP: um kit open source de exploração SAP, publicado em 15/09/2026, com um servidor MCP de mais de 30 ferramentas. Ele expõe o "AutoPwn" e um PoC de ransomware (RanSAPware) para um agente LLM executar a cadeia inteira de ataque. Os fornecedores usam IA em três frentes: assistente em linguagem natural (SecurityBridge Companion), gateway MCP para a inteligência (Onapsis) e varredura de código com IA (SecurityBridge, RedRays). Não achei produto que governe e audite o agente de IA agindo dentro do S/4 nem que ligue o caminho do agente a uma vulnerabilidade. Também não achei CVE público de prompt injection em Joule ou num servidor MCP ABAP; o risco está documentado em modelos e em orientação.

### Cited Findings
- SAPMAP: open source (GPL 3.0), comparado a BloodHound e Metasploit. Mapeia SAP on-premise e BTP e traça caminhos de ataque entre fronteiras de confiança. O "AutoPwn" encadeia SCAN→EXPLOIT→ENRICH→PROPAGATE. São 10 exploits pré-autenticação e 8 pós-autenticação. Os módulos incluem o RanSAPware (lista de tabelas de alto impacto), a criação de usuário direto no banco (USR02/UST04/USRBF2 via SAPXPG, contornando IdM, GRC e SoD) e a propagação por TMS (transporte malicioso, como um worm). Publicado em 15/09; o alerta da Onapsis é de 21/10/2026 — [SAPinsider — Onapsis advisory SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)
- O SAPMAP traz um servidor MCP com mais de 30 ferramentas e recursos, com AutoPwn e RanSAPware como tools que o agente chama. Foi feito "explicitamente para operação autônoma, dirigida por IA, da cadeia completa de exploração SAP". A Onapsis ainda não viu exploração ativa com ele, mas lembra que PoC público já virou campanha em dias ou semanas — [SAPinsider — SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)
- O atacante usa IA para analisar o binário do patch, escrever o exploit e varrer o ERP exposto em massa em horas. A Onapsis cita o worm Mini Shai-Hulud (CVE-2026-45321) na cadeia de CI/CD — [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)
- A arquitetura de referência da SAP para MCP de terceiros diz que o servidor MCP nunca deve repassar o token de quem chama direto à API de baixo, porque isso cria superfície explorável — [SAP Architecture Center — Third-Party MCP Access](https://architecture.learning.sap.com/docs/ref-arch/137800)
- Os servidores MCP da própria SAP (CAP, UI5) têm política de segurança publicada no GitHub — [cap-js/mcp-server security](https://github.com/cap-js/mcp-server/security/policy); [UI5/mcp-server security](https://github.com/UI5/mcp-server/security/policy)
- Um servidor MCP SAP da comunidade separa por ambiente: o perfil só-leitura alcança DEV e QAS, e PRD ou o sem marcação é negado (fail-closed). Mostra que o mercado de MCP SAP "de terceiros" cresce sem padrão — [LobeHub — sap-mcp-server](https://lobehub.com/mcp/hugoconsulting-sap-mcp-server)
- Falha "por desenho" no MCP (STDIO local), relatada pela OX Security: o comando roda mesmo que o processo não suba, um risco de cadeia de suprimentos de IA — [SecurityWeek](https://www.securityweek.com/by-design-flaw-in-mcp-could-enable-widespread-ai-supply-chain-attacks/)
- Prompt injection em agente SAP: o modelo "lethal trifecta" (conteúdo não confiável, dado privado e saída externa na mesma sessão) aplicado ao Joule — [Adversa — SAP Joule](https://airq.adversa.ai/agent/sap-joule). A SAP cita o Prompt Registry do Generative AI Hub, o filtro de entrada e saída no AI Core e o controle de identidade como mitigação — [SAP Community — Mitigating GenAI risks](https://community.sap.com/t5/technology-blog-posts-by-sap/mitigating-security-risks-in-generative-ai-using-sap-s-ai-stack/ba-p/14260900)
- O SAP AI Core teve vulnerabilidades que permitiam tomar o serviço e acessar dado de cliente — [SecurityWeek](https://www.securityweek.com/sap-ai-core-vulnerabilities-allowed-service-takeover-customer-data-access/amp/)
- A SAP oferece um "Enterprise AI Gateway" (servidores MCP para agentes) no Integration Suite: governança do lado do BTP, não dentro do S/4 — [SAP — Enterprise AI Gateway](https://www.sap.com/hungary/products/technology-platform/integration-suite/enterprise-ai-gateway.html)
- IA nos fornecedores: SecurityBridge Companion e Code Vulnerability Analyzer com IA — [Channel Insider](https://www.channelinsider.com/security/tools-and-platforms/securitybridge-ai-security-companion-sap/); [DRJ](https://drj.com/industry_news/securitybridge-unveils-ai-powered-code-vulnerability-analyzer-to-strengthen-sap-security/). Onapsis Agentic Gateway — [FinancialContent/Business Wire](https://www.financialcontent.com/article/bizwire-2026-3-17-onapsis-unveils-industry-first-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows). Avantra com "Bring your own AI (MCP)" — [Avantra](https://www.avantra.com/platform/patching-security/). Security Copilot no Sentinel for SAP — [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/solution-overview)
- A Onapsis também tem um artigo sobre os perigos da IA na segurança SAP (exploit e risco no código gerado por IA) — [Onapsis — AI threats](https://onapsis.com/blog/the-dangers-of-ai-in-sap-security/)

### Inferences
- O SAPMAP fecha o argumento do produto: o atacante já tem um MCP que fala com o SAP. O AI Governance, que governa o MCP legítimo e detecta a IA entrando fora do gateway, pode posicionar a cibersegurança como "o mesmo motor que separa o agente autorizado do agente atacante". O sinal do SAPMAP no SAL e no workload (SAPXPG, RFC em USR02, transporte fora da janela, varredura de serviço) é detectável lá dentro.
- Nenhum fornecedor mostra o cruzamento "este agente, por esta ferramenta MCP, alcança esta função RFC ou este serviço, que está numa nota HotNews não aplicada". É o "caminho de ataque do agente", um BloodHound defensivo para agentes, e seria inédito.
- O token repassado (a regra da SAP) e o perfil por ambiente (o MCP da comunidade) viram checagens de postura do próprio gateway: um item do placar "agente com privilégio de superusuário" e um "agente alcança PRD sem aprovação".

### Gaps
- Nenhum CVE público de prompt injection em Joule ou em servidor MCP ABAP foi achado. O risco é modelado, não incidente reportado.
- Não achei métrica de mercado sobre quantos clientes SAP já expõem um servidor MCP ao S/4.
- Não confirmei o "RedRays MCP" que o pedido citava. A RedRays aparece ligada ao scanner ABAP, não a MCP.

## 4. Brasil: presença, incidentes e compradores

### Takeaway
As informações públicas sobre o mercado de segurança SAP no Brasil são pobres. Os fornecedores globais aparecem por páginas da SAP para a América Latina, comunicados em português e páginas `/pt/` (SecurityBridge, Pathlock), sem lista de clientes brasileiros. Os incidentes SAP no Brasil aparecem pouco nas notícias, e o caso mais claro é a Ativy Digital (hospedagem SAP, ransomware em 2023). O contexto geral é de muito ransomware no país.

### Cited Findings
- A SecurityBridge está na SAP Store para a América Latina e soltou comunicado em português (mais de 7.500 sistemas no mundo) — [SAP Store LatAm](https://www.sap.com/latinamerica/products/artificial-intelligence/partners/securitybridge-gmbh-securitybridge-platform-for-cybersecurity-and-compliance.html); [Business Wire PT](https://www.businesswire.com/news/home/20250513818682/pt)
- A Onapsis também tem comunicado em português — [Business Wire PT](https://www.businesswire.com/news/home/20250723089072/pt)
- A Pathlock tem a página de detecção de ameaças em português — [Pathlock PT](https://pathlock.com/pt/products/sap-threat-detection-tool-for-enterprise/)
- A Ativy Digital, que hospeda sistemas SAP, sofreu ransomware em 2023 — [Baguete](https://www.baguete.com.br/noticias/ativy-digital-sofre-ataque-de-ransomware)
- A TOTVS (ERP concorrente) confirmou ataque do BlackByte, sem dado sensível comprometido segundo a empresa; a data não aparece no trecho lido — [DCD Brasil](https://www.datacenterdynamics.com/br/opini%C3%B5es/ataque-a-totvs-reforca-a-necessidade-de-se-repensar-a-estrategia-de-ciberseguranca-explica-especialista/)
- Panorama de ransomware no Brasil em 2025 (ESET), com a contagem de casos pelo Ransomware.Live (92 até a data do levantamento, segundo o resumo da busca) — [WeLiveSecurity](https://www.welivesecurity.com/pt/ransomware/ransomware-brasil-2025-evolucao-ameaca/)
- A imprensa brasileira cobriu as falhas críticas da SAP (CVE-2025-42944, set/2025) e a exploração ativa do CVE-2025-31324 — [Olhar Digital](https://olhardigital.com.br/2025/09/09/seguranca/sap-alerta-para-falhas-criticas-em-seus-sistemas-que-sao-usados-no-mundo-todo/); [SOC Prime PT](https://socprime.com/pt/blog/critical-sap-vulnerabilities-are-under-active-exploitation-in-ongoing-attacks-worldwide/)
- O GSI da Presidência publica orientação de segurança, como a OSIC 14/23 (não lida) — [gov.br — GSI OSIC](https://www.gov.br/gsi/pt-br/seguranca-da-informacao-e-cibernetica/osic/OSIC14.23.pdf)
- Mercado de acesso: um acesso SAP de alto privilégio é vendido entre US$ 500 e US$ 30.000, cerca de 23 vezes o acesso corporativo comum (~US$ 1.300). O exfiltrado marcado "SAP" aparece em 11 vítimas do Qilin em 40 dias no início de 2026 (sem recorte Brasil) — [Onapsis — Days to Zero](https://onapsis.com/blog/days-to-zero-sap-threat-report-2026/)

### Inferences
- Comprador típico: lá fora as plataformas vendem ao CISO e ao SOC (Sentinel, ETD, Onapsis Defend), e as ferramentas de patch e postura ao chefe de Basis (Avantra, Layer Seven). O CRIS diz que o Basis é a camada mais fraca, o que o põe como dono da dor. No Brasil, onde o time SAP é enxuto e o SOC muitas vezes terceirizado, a tela em português dentro do SAP serve aos dois: o Basis age, e o CISO lê o placar. Isso é inferência; não há fonte de perfil de comprador brasileiro.
- LGPD: ligar a vulnerabilidade ao dado pessoal que ela expõe dá ao DPO e ao jurídico uma razão para comprar que os fornecedores estrangeiros não exploram.

### Gaps
- Não há lista pública de clientes brasileiros de Onapsis, SecurityBridge, Pathlock ou Layer Seven, nem de parceiros locais, nem a participação de mercado no Brasil.
- Não achei incidente SAP brasileiro de 2025–2026 com nome e detalhe técnico em fonte confiável.
- Não achei pesquisa sobre quem compra segurança SAP no Brasil (CISO, Basis ou DPO).

## 5. Lacunas que nenhum fornecedor cobre bem (a oportunidade do produto dentro do S/4)

### Takeaway
Pelo material público, o mercado fica parado em três pontos. Prioriza a nota por CVSS, explorabilidade e componente instalado, mas não pelo uso real nem pelo dado pessoal que o componente toca. Trata a IA como assistente ou como canal da inteligência, não como ator a governar e a pôr no caminho de ataque. E mostra a postura em inglês, por appliance, nuvem ou SIEM externo, com a SecurityBridge como exceção parcial (nativa, mas sem a camada de agente e de LGPD).

### Cited Findings
- A Avantra decide a aplicabilidade pelo componente instalado "em muitos casos" e não fala em uso real (transação, RFC e serviço chamados) — [Avantra](https://www.avantra.com/platform/patching-security/)
- A Onapsis prioriza por ameaça ativa e impacto no negócio e cruza o zero-day com a paisagem ("Shields-Up"), mas o material não fala em uso nem em dado pessoal — [Onapsis — programa 2026](https://onapsis.com/blog/building-sap-threat-intelligence-program-2026/); [FinancialContent/Business Wire](https://www.financialcontent.com/article/bizwire-2026-3-17-onapsis-unveils-industry-first-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows)
- No CRIS, a proteção de dados fica em 65% e os controles de aplicação em 40%: o dado e a lógica de negócio são os pontos mais fracos medidos — [SAPinsider — CRIS](https://sapinsider.org/blogs/sap-security-maturity-benchmarking-cris/)
- Sentinel e ETD levam o log para fora (Integration Suite e Cloud Connector, ou nuvem SAP, com pseudonimização) — [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-applications-overview); [SAP — ETD](https://www.sap.com/india/products/financial-management/enterprise-threat-detection.html)
- O SAPMAP já automatiza o caminho de ataque por MCP, e nenhum fornecedor descreve o caminho do agente legítimo cruzado com a vulnerabilidade — [SAPinsider — SAPMAP](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)
- A SecurityBridge descreve a aprovação com escopo e janela para a ação do agente como princípio, não como produto confirmado — [SecurityBridge](https://securitybridge.com/ai-powered-sap-security-from-code-to-soc/)
- Validar se a nota foi aplicada certo e agendar o downtime são as causas do atraso — [SAPinsider — Patch Day risk analysis](https://sapinsider.org/articles/sap-security-patch-day-risk-analysis/)

### Inferences (o que o AI Governance pode fazer diferente)
1. **Nota × uso real.** Cruzar a nota (componente e objeto corrigido) com as estatísticas de workload por hora (o objeto foi chamado nos últimos 30 dias? por quem? de fora?). Uma HotNews num componente que ninguém usa pede só desligar, sem patch; a nota num serviço quente exposto pede o patch de emergência. Nenhum fornecedor mostra isso publicamente.
2. **Nota × dado pessoal (LGPD).** Ligar o objeto vulnerável às tabelas e campos com dado pessoal (CPF, CNPJ, telefone, que o produto já classifica) e mostrar "esta falha expõe X mil registros de CPF". Dá uma prioridade que o DPO entende.
3. **Caminho de ataque do agente.** Para cada agente no gateway MCP: as ferramentas, os RFCs e serviços que alcança, as notas abertas nesse caminho e o privilégio efetivo. É o equivalente defensivo do AutoPwn do SAPMAP. A "IA fora do gateway" vira um achado de ataque, não só de conformidade.
4. **Assinaturas do SAPMAP no SAL e no workload.** Uso de SAPXPG, RFC escrevendo em USR02/UST04, transporte fora da janela, varredura de ICF, criação de usuário fora do IdM, tudo dentro do sistema, sem levar o log para fora. Em paralelo, a exportação para Sentinel/ETD para quem tem SOC.
5. **Patch virtual nativo.** Quando o patch não entra (os 43 dias), ligar o controle compensatório dentro do SAP: travar o serviço ICF, a autorização S_RFC, o usuário e a rota do agente no gateway, com aprovação e evidência no cofre.
6. **Prova de "aplicada e efetiva".** Ler a SNOTE/CWBNT e o kernel e mostrar, por sistema, a nota aplicada, a pendente e a aplicada mas com os parâmetros errados.
7. **Placar de postura em português dentro do FLP.** Um índice próprio por área, como o CRIS faz em 8 áreas, com a IA explicando em português, sem appliance e sem tirar dado do SAP.

### Gaps
- Pode ser que algum fornecedor (SecurityBridge, Onapsis Control) já cruze a nota com o uso real em telas não públicas. Só a demo confirma.
- Não validei se as estatísticas de workload do S/4 (ST03N/SWNC) identificam o objeto corrigido por uma nota com granularidade suficiente (função, classe, serviço ICF). Precisa de teste técnico no S/4 da RIEVO.

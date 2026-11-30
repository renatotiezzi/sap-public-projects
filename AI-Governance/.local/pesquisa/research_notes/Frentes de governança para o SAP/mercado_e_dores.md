# Mercado de segurança, governança, compliance e dados de teste para SAP, e as dores dos gestores SAP (para o "AI Governance for SAP")

Pesquisa feita em 25/11/2026. A maioria das fontes é de fornecedor (press release, blog, página de produto): o que elas dizem é afirmação do fornecedor, não verificação independente. As datas vão junto de cada achado.

## 1. Fornecedores: o que cobrem, o que não cobrem, preço, IA e agentes (MCP), LGPD e "dado real fora de PRD"

### Takeaway
Em 2026 todos os grandes (Onapsis, SecurityBridge, Pathlock, SAP) puseram IA no produto. Quase sempre a IA é um assistente ou uma porta MCP que entrega os dados do próprio fornecedor a um LLM. O único que diz governar agentes de IA como identidade é a Pathlock Nexus (06/2026), e mesmo ela fala em SoD e descoberta de identidades não humanas, sem citar MCP. Não achei nenhum produto que confira a LGPD artigo por artigo, nem um que audite de forma contínua, dentro do S/4, se há dado pessoal real em DEV ou QAS. O mascaramento existe (EPI-USE, Libelle, Pathlock, Qlik Gold Client), mas é ferramenta de refresh e cópia, não de verificação.

### Cited Findings

**Onapsis (Platform, Defend, Assess, Control)**
- 17/03/2026: a Onapsis lançou o "Agentic Gateway", uma interface padronizada sobre o Model Context Protocol (MCP) pela qual agentes de IA aprovados pela empresa (Microsoft Copilot, Anthropic Claude, Google Gemini, ChatGPT e agentes próprios) consultam a inteligência de ameaças da Onapsis. O exemplo é pedir a lista das vulnerabilidades críticas abertas num S/4HANA e um rascunho do plano de correção. — [Onapsis press release](https://onapsis.com/press-releases/onapsis-unveils-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows/)
- O mesmo release descreve o Gateway como uma forma de *expor* os dados e as funções da Onapsis aos agentes. Ele não descreve controle do comportamento do agente dentro do SAP (política de acesso, permissão ou auditoria das ações do agente). Diz só que "SAP metadata stays private", sem detalhar como. — [Onapsis press release](https://onapsis.com/press-releases/onapsis-unveils-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows/)
- 08/2026: o Onapsis Assess passou a se integrar ao CrowdStrike Falcon Exposure Management, depois da integração anterior do Onapsis Defend com o Falcon Next-Gen SIEM. — [Onapsis blog](https://onapsis.com/blog/onapsis-and-crowdstrike-expand-partnership-to-secure-sap-in-the-agentic-ai-era/)
- 09/2025: lançada a integração do Onapsis Defend com o Microsoft Sentinel Solution for SAP. O preço é sob consulta, pelos representantes de vendas ou integradores autorizados. — [Onapsis press release Microsoft](https://onapsis.com/press-releases/onapsis-partners-with-microsoft-to-boost-enterprise-defense-with-end-to-end-sap-security-monitoring/)
- A Onapsis vende com a SAP o "SAP Incident Response by Onapsis", comprável pela SAP Store ou pelo executivo de contas SAP, e tem a designação Premium Certified SAP Endorsed App. — [Onapsis blog parceria SAP](https://onapsis.com/blog/sap-and-onapsis-partnership-for-cybersecurity-detection-and-response/); [Yespress](https://yespress.io/onapsis)
- A Onapsis Research Labs publicou um alerta sobre o SAPMAP, kit de exploração de SAP de código aberto que traz um servidor MCP com mais de 30 ferramentas, o que deixa as funções de ataque chamáveis direto por agentes LLM. — [Onapsis SAPMAP](https://onapsis.com/blog/sapmap/)
- A Onapsis atribui a si a divulgação de uma falha RCE sem autenticação no kernel SAP, CVE-2026-44756 ("OVERPASS"), corrigida pela SAP Note 3747649. Vi isso só no resumo da busca e não li o texto primário. — [Onapsis blog AI vulnerability surge](https://onapsis.com/blog/ai-driven-vulnerability-surge-sap/)

**SecurityBridge**
- 04 ou 05/12/2025: anunciado o "AI Companion", um consultor virtual de segurança SAP dentro da plataforma, que responde em linguagem natural sobre boas práticas, compliance e ameaças. Vem incluído na assinatura padrão, sem custo extra, com disponibilidade geral (GA) prevista para o 1º trimestre de 2026. — [SecurityBridge press](https://securitybridge.com/press/securitybridge-unveils-first-of-its-kind-ai-security-companion-for-sap/); [Channel Insider](https://www.channelinsider.com/security/tools-and-platforms/securitybridge-ai-security-companion-sap/)
- Pelo blog da própria SecurityBridge, o papel do Companion é "explicar e recomendar", não executar mudanças no SAP. A empresa diz trabalhar em capacidades agênticas controladas, com ações definidas, reversíveis e de escopo limitado. Ela também tem um modelo "Bring Your Own AI": o cliente liga o próprio LLM, e a SecurityBridge fornece um servidor MCP e skills sobre os dados de segurança SAP. — [SecurityBridge blog AI Companion](https://securitybridge.com/blog/securitybridge-ai-companion-sap-security/); [SecurityBridge 2026](https://securitybridge.com/blog/how-sap-cybersecurity-has-changed-in-2026/)
- 09/2026: evento em Frankfurt com a Accenture sobre agentes de IA e times de segurança SAP. A tese defendida é que agentes que agem no SAP precisam dos mesmos controles de identidade dos usuários humanos. Isso está no discurso da empresa. Não achei produto lançado que faça isso. — [SecurityBridge 2026](https://securitybridge.com/blog/how-sap-cybersecurity-has-changed-in-2026/)
- 23/07/2025: a SecurityBridge comprou a britânica CyberSafe (SSO, MFA e autenticação sem senha para SAP, os produtos TrustBroker), com todo o capital social. O valor não foi divulgado. — [Channel E2E](https://www.channele2e.com/news/securitybridge-expands-sap-identity-security-with-cybersafe-acquisition); [Gateley](https://gateleyplc.com/insight/deals/advising-securitybridge-on-the-acquisition-of-cybersafe/)
- A empresa diz proteger mais de 8.000 sistemas SAP no mundo (release em português da Business Wire). — [Business Wire PT](https://www.businesswire.com/news/home/20250723089072/pt)
- 29/06/2026: webinar sobre Microsoft Sentinel mais SecurityBridge, com o Security Copilot na investigação. — [SecurityBridge evento](https://securitybridge.com/events/reimagining-sap-security-ai-driven-protection-with-microsoft-sentinel-for-sap-securitybridge-apac-broadcast/)

**Pathlock (com Appsian e Security Weaver)**
- 01/06/2026: lançou a "Pathlock Nexus", plataforma "AI-native" para governar acesso, controles, identidade e segurança em SAP, Oracle, Workday e mais de 150 aplicações, com o motor de IA "Pathlock IQ". Os módulos são: SoD fino para identidades humanas e **não humanas**, gestão de acesso emergencial, monitoramento contínuo de controles, quantificação financeira do risco, Dynamic Access Control (ABAC com mascaramento), **Non-Human Identity Governance** (descobre e governa agentes de IA, bots e contas de serviço), detecção de ameaças (mais de 70 fontes de log e mais de 1.500 assinaturas) e gestão de vulnerabilidades (mais de 4.000 checagens). O release cita agentes de IA que criam fornecedores, aprovam faturas e liberam pagamentos. MCP não aparece. — [PR Newswire Pathlock](https://www.prnewswire.com/news-releases/pathlock-reinforces-its-leadership-in-erp-security-and-controls-for-the-ai-era-302786498.html)
- O mascaramento dinâmico (Dynamic Data Masking / Dynamic Access Control) mascara campos sensíveis do SAP por atributo e contexto, e cobre também o scrambling de ambientes não produtivos. — [Pathlock Dynamic Access Control](https://pathlock.com/products/dynamic-access-control/)
- Há duas implantações: Pathlock Cloud (SaaS gerenciado) e Pathlock Native, que roda direto na pilha ABAP do SAP. O site tem versão em português. — [Pathlock PT SAP ERP](https://pathlock.com/pt/applications/sap-erp/)
- Os preços são públicos para o pacote de cibersegurança SAP: "Essential" a partir de US$ 7.500 por ano (gestão de vulnerabilidades e varredura de código, com checagens limitadas e sem remediação) e o pacote de ciclo completo a partir de US$ 30.000 por ano. A FitGap cita um "Professional" a partir de US$ 15.000 por ano. Uma listagem do G-Cloud do Reino Unido traz £3.000 a £10.000 por instância por mês para o CCM for SAP. O SAP Access Violation Management by Pathlock, revendido pela SAP, tem preço sob consulta, vendido em blocos de conexões e recursos por ano. — [Pathlock cybersecurity (ES)](https://pathlock.com/products/es/cybersecurity-application-controls/); [FitGap](https://us.fitgap.com/products/012765/pathlock); [SmartSuite](https://www.smartsuite.com/blog/pathlock-pricing); [SAP AVM by Pathlock](https://www.sap.com/mena/products/financial-management/access-violation-management.html)
- Analistas: a KuppingerCole pôs a Pathlock como Overall Leader em Business Application Risk Management e em SAP Access Control and Security (citado no release). — [PR Newswire Pathlock](https://www.prnewswire.com/news-releases/pathlock-reinforces-its-leadership-in-erp-security-and-controls-for-the-ai-era-302786498.html)

**SAP (GRC Access Control, Process Control, ETD, Cloud IAG, Joule)**
- A manutenção principal do SAP Access Control 12.0 termina em 31/12/2027, com manutenção estendida paga até 2030. A SAP usa o termo "End of Mainstream Maintenance", não "End of Life". — [SAPinsider](https://sapinsider.org/articles/sap-access-control-12-0-mainstream-maintenance-ends-in-2027-extend-upgrade-or-replace?hs-embed-af=t); [IBsolution](https://www.ibsolution.com/academy/blog_en/cyber-security/sap-identity-and-access-management/maintenance-for-sap-access-control-expires-in-2027-what-comes-next)
- O sucessor on-premise seria o "SAP GRC for HANA 2026" (GA planejado para o 3º trimestre de 2026), com manutenção principal até 2040 e estendida até 2043. Isso vem só de blog secundário, sem confirmação oficial da SAP. O Cloud IAG não substitui o Access Control 1 para 1, e as duas linhas seguem em paralelo até pelo menos 2029. — [Techbrainz GRC for HANA](https://techbrainz.com/blog/sap-grc-ac-for-hana-complete-guide); [Techbrainz AC vs IAG](https://techbrainz.com/blog/sap-access-control-vs-cloud-iag)
- O SAP Identity Management (IDM) também sai da manutenção em 2027, com estendida até 2030. — [Secusys](https://secusys.de/en/blog/sap-idm-replacement/)
- SAP ETD, cloud edition: preço "upon request", e o checkout exige um serviço de cibersegurança. A única fonte de roadmap que achei é um documento no Scribd, não verificado, com detecção de anomalias e integrações com SIEM para 2025/26 a 2026/27. — [SAP Support ETD](https://support.sap.com/en/product/onboarding-resource-center/enterprise-threat-detection.html); [Scribd ETD](https://www.scribd.com/document/984045355/Mitigating-Cyber-Risks-in-SAP-Landscape-with-SAP-Enterprise-Threat-Detection)
- Joule Agents (o brief de compliance de 06/2026): cada agente roda sob uma identidade própria, provisionada e gerida centralmente pela SAP. As ações vão para a mesma auditoria das ações humanas, e o agente não passa do escopo de autorização do usuário que delegou. — [SAP Joule Agents Compliance Brief](https://www.sap.com/documents/2026/06/526001c1-567f-0010-bca6-c68f7e60039b.html)
- Na arquitetura de referência da SAP, as identidades de agente ficam no SAP Cloud Identity Services, ao lado das humanas. — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/140bdb)
- 27/10/2026: o Agent Gateway (A2A) deixa agentes de terceiros interagirem com os agentes SAP por uma ACL que define quais agentes SAP cada consumidor pode chamar. O registro sozinho não dá acesso. — [SAP Architecture news](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability)
- O Joule herda o modelo de autorização do ERP: a checagem roda no backend, e o que o ERP recusa continua recusado. — [SAPinsider Joule](https://sapinsider.org/blogs/sap-joule-inherits-customers-erp-security-model)
- SAP Connect 2026: o "Access Governance and Security Assistant" tem GA planejado para o 1º trimestre de 2027, e o "Governance Assistant" para o 4º trimestre de 2026. — [SAP Connect 2026 guide](https://www.sap.com/topics/events/connect/innovation-news-guide-2026)
- O ABAP MCP server oficial da SAP (Eclipse e VS Code) está em GA desde o 2º trimestre de 2026, para ligar ferramentas de IA de terceiros ao sistema ABAP, a partir da release 7.31, em nuvem e on-premise. Não achei a orientação de segurança da SAP para ele. Um SDK comunitário avisa que não vem nenhum objeto de autorização padrão. — [Techzine](https://www.techzine.eu/blogs/analytics/136034/sap-opens-platform-with-mcp-ai-agents-can-communicate-with-sap); [Futurum](https://futurumgroup.com/?p=94455); [Glama ABAP MCP SDK](https://glama.ai/mcp/servers/ymrixg8bv9)

**Xiting (XAMS)**
- 08/2026: XAMS SP21 e XCW SP7 recertificados pela SAP, e o XCW recebeu pela primeira vez a SAP Clean Core Certification. A IA do SP21 é só um assistente no portal do cliente, que responde dúvidas do produto, mais o "License Trace" para avaliar licenças. — [Xiting certificação](https://xiting.com/en/news/sap-certification-for-xams-and-xcw/); [Xiting SP21](https://xiting.com/en/news/product-news-xams-service-pack-21/)
- O produto separado "Lynera" tem rule-set e risco com IA, parte no roadmap para o fim de 2026. — [Xiting Lynera](https://xiting.com/en/lynera/)
- 27/08/2026: parceria com a XL2 by Audi & Capgemini. — [Xiting](https://xiting.com/en/)

**Avantra, Basis Technologies (ActiveControl), Rev-Trac, Panaya**
- A Avantra foi comprada em 09/2024 pela Resurgence Technology Partners e passou por uma remodelagem em 2025 (produto, go-to-market e back-office). Antes disso, ela comprou a propriedade intelectual da FogLogic. — [SAPinsider Avantra](https://sapinsider.org/blogs/avantras-next-chapter-rebuilding-for-the-long-run-with-purpose-precision-and-people/); [Avantra FogLogic](https://www.avantra.com/news/avantra-acquires-foglogic-ip-to-accelerate-growth-and-product-innovations)
- A Basis Technologies (ActiveControl, ActiveDiscover) orquestra mudanças seguras em S/4HANA e BTP, on-premise, nuvem ou híbrido. O Rev-Trac automatiza transporte, aprovação e release. A Panaya foca em change intelligence, análise de impacto e testes. — [SAP partner Basis](https://www.sap.com/italy/products/erp/partners/basis-technologies-international-activecontrol.html); [SAPinsider Basis](https://sapinsider.org/vendor-showcase/basis-technologies/)

**Dados de teste e mascaramento: EPI-USE, Libelle, SAP TDMS, Qlik Gold Client, Maya, Delphix**
- EPI-USE Data Sync Manager (DSM): suíte com Object Sync, Object Extractor e **Data Secure**, que embaralha dado sensível em ambiente não produtivo com mais de 1.300 regras de mascaramento prontas. É certificado para S/4HANA e S/4HANA Cloud e funciona com RISE. O material de 2026 fala de GDPR e CCPA, não de LGPD. — [EPI-USE DSM fact file](https://www.epiuselabs.com/fact-file/data-sync-manager); [EPI-USE 2026 masking](https://www.epiuselabs.com/data-security/secure-sap-system-refresh-with-masking-in-2026)
- A EPI-USE tem ainda o "Test Data Management for RISE with SAP", com uma edição de mascaramento para o S/4HANA Cloud Private Edition, listado no site da SAP. — [SAP partner EPI-USE TDM RISE](https://www.sap.com/uk/products/erp/partners/epiuse-limited-cloud-tdm.html)
- Libelle DataMasking: anonimiza dado pessoal em SAP e fora do SAP, com mais de 40 algoritmos e uma base de referência de valores de destino. Não há preço público. — [SAPinsider resumo Libelle (PDF)](https://sapinsider.org/wp-content/uploads/2025/04/Summary-Libelle-DataMasking-EN.pdf); [Azure Marketplace Libelle](https://azuremarketplace.microsoft.com/en-us/marketplace/apps/libelleag.ldm_july_2021)
- SAP TDMS: monta sistemas não produtivos com dado real de PRD, com preço pelo tamanho da base produtiva. Não achei aviso de fim de manutenção nem sucessor. Para anonimização estática, a SAP Press cita LT/DMIS, TDMS, EPI-USE DSM e Libelle. — [Computerwoche](https://www.computerwoche.de/article/2634216/neues-sap-tool-erleichtert-aufbau-von-testsystemen.html); [SAP Press](https://blog.sap-press.com/anonymization-strategies-in-sap)
- Maya Data Privacy (AppSafe), listado pela SAP, anonimiza cópias de produção do S/4HANA e do ECC. — [SAP partner Maya AppSafe](https://www.sap.com/norway/products/data-cloud/partners/maya-data-privacy-limited-appsafe-data-scrambling-and-anonymization-for-sap-s4hana-production-copies.html)
- O SAPinsider registra que clientes SAP estão investindo em mascaramento de terceiros para segurança e compliance. — [SAPinsider masking](https://sapinsider.org/blogs/why-sap-customers-are-investing-in-third-party-data-masking-tools-to-accelerate-data-security-and-compliance/)

**Integração com SIEM**
- 24/11/2026: a RHONDOS concluiu a compra do PowerConnect for SAP, que estava com a SoftwareOne. O produto envia o security audit log e a atividade de usuários SAP para SIEMs. — [GlobeNewswire via Manila Times](https://www.manilatimes.net/2026/11/25/tmt-newswire/globenewswire/rhondos-completes-acquisition-of-powerconnect-for-sap-solutions/2477511)

### Inferences
- A IA do mercado em 2026 se divide em três tipos: (a) **assistente sobre os dados do fornecedor** (SecurityBridge Companion, Xiting, Pathlock IQ); (b) **MCP que expõe o produto ao LLM do cliente** (Onapsis Agentic Gateway, SecurityBridge BYO-AI); (c) **governança de identidade não humana** (Pathlock Nexus NHI; SAP com identidade de agente no CIS e ACL no Agent Gateway). Não achei ninguém que fique **no caminho** entre um agente MCP de terceiro (Claude, Copilot, ou o próprio ABAP MCP server da SAP) e o S/4, decidindo cada chamada (ferramenta, tabela, campo, ambiente) e registrando tudo no S/4. Esse é o espaço do "AI Governance for SAP".
- O ABAP MCP server da SAP está em GA (2º tri/2026) sem orientação pública de autorização própria, e kits ofensivos já trazem MCP (o SAPMAP). Isso cria demanda imediata por uma porta governada dentro do S/4.
- O modelo da SAP ("o agente não passa da autorização do usuário") resolve o teto, mas não o *uso*: um agente com o perfil de um consultor pode ler a tabela inteira de clientes em segundos. A regra por finalidade e por volume, e o mascaramento na resposta ao LLM, não aparecem em nenhum fornecedor.
- O mascaramento (EPI-USE, Libelle, Pathlock, Qlik Gold Client) age na hora da cópia. Nenhum fornecedor vende a **varredura contínua** que prova que o QAS hoje não tem CPF ou nome real, com a evidência por artigo da LGPD (6º, 46, 48).
- O fim da manutenção do GRC AC 12.0 e do IDM em 2027 abre uma janela de decisão em 2026 e 2027 nos clientes on-premise.

### Gaps
- Não confirmei a descrição atual de cada módulo da Onapsis (Assess, Defend, Control, Platform) numa fonte de 2026. O release de 03/2026 cita só a "Onapsis Platform".
- Não achei preço público de Onapsis, SecurityBridge, Xiting, EPI-USE, Libelle, Avantra, Basis, Rev-Trac, Panaya nem do SAP GRC.
- Não pesquisei a fundo o SAP Cloud ALM (segurança e compliance) nem o Delphix para SAP.
- O roadmap oficial do SAP ETD e o "SAP GRC for HANA 2026" não foram confirmados em fonte da SAP.
- Nenhuma fonte mostrou um produto que confira a LGPD artigo por artigo dentro do SAP. A ausência vem da busca, não de uma prova de que não existe.

## 2. Brasil: parceiros locais, ofertas de LGPD para SAP e preços

### Takeaway
O mercado brasileiro de segurança SAP é de consultoria e revenda de produto estrangeiro. Pathlock e Qlik Gold Client aparecem localizados, e a maioria das consultorias LGPD é genérica, sem SAP. Não achei produto brasileiro de LGPD para SAP nem preço local publicado. A ANPD virou agência reguladora em 2026 e acelerou os processos.

### Cited Findings
- A Pathlock tem site e material em português. O parceiro listado no resultado é a alemã IBS Schreiber, não uma empresa brasileira. — [Pathlock PT](https://pathlock.com/pt/); [Pathlock parceiros](https://pathlock.com/pt/our-partners/partner-catalog/ibs-schreiber/)
- A Mindtek (Brasil) publica um caso de mascaramento em SAP não produtivo com o Qlik Gold Client (mascaramento dinâmico e estático), ligado à LGPD. — [Mindtek](https://www.mindtek.com.br/2024/02/mascaramento-de-dados-em-ambientes-sap/)
- O IBSEC trata de segurança SAP e GRC ligada à LGPD, mas não aponta produto nem parceiro. — [IBSEC](https://ibsec.com.br/seguranca-em-sap-desafios-e-grc-estrategico/)
- As consultorias LGPD genéricas (Macher, LGPDSolution, 3Structure, Gate7, GRC Solutions) não citam SAP nem mascaramento em QAS. A Macher vende uma "consultoria inicial LGPD" de 5 horas. — [Macher](https://www.machertecnologia.com.br/consultoria-inicial-lgpd-privacidade-protecao-dados/); [GRC Solutions](https://grcsolutions.com.br/)
- A DFS Pro tem programa de parceria para consultorias SAP, voltado a tributação. — [DFS Pro](https://www.dfspro.com.br/en/partner-program-sap-consultancies)
- ANPD: até o início de 2026, pelo menos nove processos sancionadores concluídos, a maioria contra o setor público (advertência e publicização). Uma multa citada foi de R$ 14.400. Segundo uma única fonte, não confirmada, a ANPD virou agência reguladora pela Lei 15.352/2026 e abriu 19 processos só em junho de 2026. — [Turivius](https://turivius.com/portal/multas-da-lgpd/); [Barbieri Advogados](https://barbieriadvogados.com/multa-lgpd)
- 07/2026: a ANPD abriu processo por um ataque que expôs dados de cerca de 500 mil pacientes, apurando medidas de segurança insuficientes e falha na comunicação aos titulares. — [Canaltech](https://canaltech.com.br/seguranca/ataque-que-sequestrou-dados-de-500-mil-pacientes-no-brasil-entra-na-mira-da-anpd/); [Legismap](https://legismap.com.br/conteudos/artigos-e-noticias/anpd-instaura-processo-de-sancao-contra-os-por-falha-na-protecao-de-dados-de-500-mil-pacientes)
- A ANPD concluiu o processo contra a Prefeitura de Feira de Santana pela exposição de dados de saúde de 1.241 pessoas. — [Cescon Barrieu](https://cesconbarrieu.com.br/anpd-conclui-processo-contra-prefeitura-de-feira-de-santana-por-exposicao-de-dados-de-saude-de-1-241-pessoas/)
- Na página oficial da ANPD: havendo risco ou dano relevante, o controlador tem de comunicar o incidente aos titulares. — [ANPD incidente](https://www.gov.br/anpd/pt-br/assuntos/incidente-de-seguranca)

### Inferences
- O espaço local está vazio para um produto que (a) fale LGPD por artigo, em português, com evidência pronta para o DPO e a ANPD, e (b) rode dentro do S/4 do cliente, sem SaaS fora do país. A Pathlock Native roda no ABAP, mas é estrangeira e fala SOX.
- A ANPD mais ativa (agência reguladora, processos de incidente) aumenta o valor da evidência auditável. É uma dor de compliance, e o orçamento vem de DPO e auditoria, não só de TI.

### Gaps
- Não achei a presença confirmada no Brasil (escritório ou parceiro) de Onapsis, SecurityBridge, Xiting, EPI-USE, Libelle nem Avantra.
- Não achei preço em reais de nenhuma oferta de LGPD para SAP.
- Não achei os grandes integradores brasileiros (por exemplo, as Big Four locais) com pacote de LGPD para SAP publicado. A busca foi limitada.

## 3. Dores com dados: pesquisas (SAPinsider, DSAG, ASUG, Onapsis), ataques reais e dado de produção em teste

### Takeaway
Três dores têm número. (1) A IA entra no ERP mais rápido que os controles: 86% integram ou vão integrar IA ao ERP, 70,6% confiam pouco ou nada na IA para proteger dado crítico, e controle de acesso é a 1ª prioridade (61,8%). (2) O SAP é alvo ativo: o CVE-2025-31324 deixou centenas de sistemas com webshell (581 numa lista de atacante), e 2025 teve o recorde de patches críticos da SAP. (3) Dado sensível em não produção cresce e vaza: 54% a 60% das empresas sofreram violação ou roubo em não produção, e 84% permitem exceções de compliance ali.

### Cited Findings

**IA e ERP: as pesquisas de 2025 e 2026**
- Onapsis "State of AI, Security and ERP" (30/07/2026; 204 líderes de cibersegurança dos EUA, empresas com mais de 1.000 funcionários, pesquisa de 06/2026):
  - 70,6% confiam pouco ou nada na IA para proteger dado crítico;
  - cerca de 22% sofreram incidente com IA usada por atacantes contra plataformas críticas no último ano, e mais 15,2% suspeitam;
  - mais de 86% integraram ou vão integrar IA ao código do ERP;
  - cerca de 69% não confiam que as defesas atuais detectam ataque com IA;
  - controle de acesso foi a 1ª prioridade para aumentar a confiança na IA no ERP (61,8%);
  - 54% põem a responsabilidade no líder de cibersegurança, e cerca de 47% esperam que o fornecedor do ERP embuta a segurança.

  — [SAPinsider](https://sapinsider.org/articles/the-state-of-ai-and-erp-security-2026-threat-research?hs-embed-af=t); [eSecurityPlanet](https://www.esecurityplanet.com/artificial-intelligence/enterprise-erp-ai-adoption-outpaces-security-readiness/); [SecurityBrief](https://securitybrief.news/story/ai-security-gap-grows-in-erp-systems-onapsis-warns); [406 Ventures](https://www.406ventures.com/news/onapsis-study-finds-bad-actors-exploited-nearly-one-in-four-organizations-critical-business-platforms-in-past-twelve-months-leveraging-ai/)
- Outra fonte dá 58% de IA já implantada no ERP. A diferença para os 86% está na pergunta, que mede coisas diferentes. — [eSecurityPlanet](https://www.esecurityplanet.com/artificial-intelligence/enterprise-erp-ai-adoption-outpaces-security-readiness/)
- SAPinsider "Cybersecurity Threats and Challenges to SAP Systems 2026": 2025 teve o maior número de patches de alto impacto ou críticos já lançados pela SAP. A IA torna mais urgente proteger o dado SAP, e o patching segue como dificuldade crônica. GRC no uso de IA com dado operacional do ERP aparece como preocupação. — [SAPinsider 2026](https://sapinsider.org/research-reports/cybersecurity-threats-and-challenges-to-sap-systems-2026/?hs-embed-af=t)
- SAPinsider, maio de 2025: a preocupação com as conexões a outros sistemas e aplicações, que no ano anterior estava em 10º de 14, subiu muito, ligada à expansão da nuvem e ao preparo para a IA. — [SAPinsider 2025 (PDF)](https://sapinsider.org/wp-content/uploads/2025/05/SAPinsider-Benchmark-Research-Cybersecurity-Threats-and-Challenges-to-SAP-Systems.pdf)
- SAPinsider, outubro de 2025 ("Cloud and AI Security for SAP"): as organizações precisam planejar como vão governar a segurança da nuvem e da IA no SAP. — [SAPinsider Cloud and AI (PDF)](https://sapinsider.org/wp-content/uploads/2025/10/SAPinsider-Benchmark-Research-Report-Cloud-and-AI-Security-for-SAP-Oct-2025.pdf)
- SAPinsider 2026: a cibersegurança e o risco caíram para o fim da agenda executiva de 2026, com uma lacuna de habilidade em segurança de 23%. — [SAPinsider blindspot](https://sapinsider.org/articles/sap-cybersecurity-ai-blindspot-2026/)
- DSAG Investitionsreport 2026: 43% já têm casos de uso de IA realizados e 51% não. Das empresas com IA em produção, 77% usam solução externa e só 3% usam a SAP. As travas citadas são licenciamento complexo, paisagens heterogêneas e sistemas on-premise customizados. A DSAG põe governança e segurança como condição da IA. — [IT-Matchmaker](https://news.it-matchmaker.com/dsag-mehr-budget-mehr-s-4hana-bei-ki-setzt-mehrheit-nicht-auf-sap/); [all-about-security](https://www.all-about-security.de/dsag-investitionsreport-2026-sap-bleibt-gefragt-budgets-wachsen-langsamer/); [DSAG Technologietage](https://impulsant.dsag.de/formate/pressemeldung/dsag-technologietage-2026/)
- SAPinsider, novembro de 2026: o Patch Day trouxe quatro falhas de severidade máxima sem autenticação. — [SAPinsider Nov 2026](https://sapinsider.org/articles/sap-security-patch-day-november-2026-shared-infrastructure/)

**CVE-2025-31324 (Visual Composer, NetWeaver)**
- A Onapsis viu reconhecimento e exploração ativa desde o início de janeiro até o fim de maio de 2025, com webshells persistentes em "centenas" de sistemas no mundo. Ela trata o CVE junto com o CVE-2025-42999. — [Onapsis](https://onapsis.com/blog/active-exploitation-of-sap-vulnerability-cve-2025-31324/)
- A EclecticIQ (05/2025) achou num servidor dos atacantes o arquivo "CVE-2025-31324-results.txt", com 581 instâncias NetWeaver comprometidas com webshell, atribuídas a grupos ligados à China e voltadas a infraestrutura crítica. A lista de alvos tinha 1.800 domínios (ou 800, conforme o veículo). — [EclecticIQ](https://blog.eclecticiq.com/china-nexus-nation-state-actors-exploit-sap-netweaver-cve-2025-31324-to-target-critical-infrastructures); [The Hacker News](https://thehackernews.com/2025/05/china-linked-apts-exploit-sap-cve-2025.html)
- Grupos de ransomware também exploraram as falhas do NetWeaver. — [SecurityWeek](https://www.securityweek.com/ransomware-groups-chinese-apts-exploit-recent-sap-netweaver-flaws/)
- A Orca confirmou exploração em 4 ambientes de clientes. A correção é a SAP Note 3594142. — [Orca](https://orca.security/resources/blog/sap-netweaver-cve-2025-31324-vulnerability-exploit/)

**Dado real fora de produção (pesquisas)**
- Perforce/Delphix 2024 (1ª edição, 250 executivos seniores): 54% sofreram violação ou roubo de dados em ambiente não produtivo, e 74% aumentaram o volume de dado sensível em não produção. — [Perforce press 2024](https://www.perforce.com/press-releases/delphix-state-data-compliance-and-security-report-reveals); [IT Brief](https://itbrief.co.nz/story/report-reveals-data-security-risks-in-non-production-environments)
- Perforce 2025 (30/09/2025): 60% sofreram violação ou roubo em ambientes de desenvolvimento, IA e analytics, 11 pontos a mais que no ano anterior. 84% ainda permitem exceções de compliance em não produção, 91% acham que dado sensível deveria poder entrar no treino de IA, 78% se preocupam muito com o roubo do dado de treino, e 86% vão investir em privacidade para IA em 1 a 2 anos. — [Perforce press 2025](https://www.perforce.com/press-releases/2025-data-compliance-security-report)
- Perforce 2026 (3ª edição): 57% veem o volume de dado sensível em não produção crescer, 43% já tiveram falha de auditoria, 34% sofreram violação, e 84% mantêm exceções de compliance. — [Perforce 2026](https://www.perforce.com/resources/pdx/state-of-data-compliance-and-security-report); [CIO Dive](https://www.ciodive.com/spons/why-non-production-data-is-becoming-enterprises-biggest-compliance-blind-s/820808/)
- A Perforce (fornecedor) diz que a não produção é até 80% da superfície de ataque. É afirmação de fornecedor, sem pesquisa por trás. — [Perforce blog](https://www.perforce.com/blog/pdx/non-production-environment-risks)
- Thales Data Threat Report 2024, citado pela Redgate: 71% usam backup completo ou subconjunto de produção em desenvolvimento e teste. Na Redgate 2024: 47% usam dado sintético, 43% backup completo de produção e 28% subconjunto. — [Redgate 2024](https://www.red-gate.com/solutions/state-of-database-landscape/2024/security-and-testing/)
- Help Net Security (2022, 1.000 desenvolvedores): 29% usam dado real sem proteção em teste, e 50% usam dado desidentificado ou sintético. — [Help Net Security](https://www.helpnetsecurity.com/2022/07/29/real-customer-data-testing-environments/)
- Ponemon e Compuware (2008, mais de 800 profissionais): 69% usavam dado real em teste. Ponemon e Micro Focus: 80% usam dado real, e 71% não têm política adequada ou não sabem. — [Campus Technology](https://campustechnology.com/articles/2008/02/use-of-live-customer-data-in-application-testing-still-widespread.aspx?Page=2&p=1); [Dark Reading](https://www.darkreading.com/risk/risky-use-of-real-data-in-application-development-and-testing-widespread)

**Incidentes com ambiente de teste**
- Universidade de Copenhague: um ambiente de teste mal configurado expôs a cópia de um conjunto de cerca de 525 mil pessoas, com CPR (o ID nacional) cifrado e o meio de decifrar junto. É roundup secundário da PKWARE. — [PKWARE 2026](https://www.pkware.com/blog/2026-data-breaches)
- Singapore Land Authority: cerca de 70 mil registros expostos por um ambiente de teste operado pela IBM, fora da produção. A fonte é secundária e pouco conhecida. — [Wasteland](https://wasteland.me/intel/singapore-land-authority-ibm-breach)
- A Pathlock analisa a violação da HealthEquity como lição de segurança de dados SAP. — [Pathlock HealthEquity](https://pathlock.com/three-critical-sap-data-security-lessons/)

### Inferences
- A dor nº 1 dita pelos líderes em 2026 é **controle de acesso para a IA no ERP** (61,8%), com desconfiança alta (70,6%) e adoção ainda maior (86%). O "AI Governance for SAP" responde direto a essa combinação.
- "Dado real em QAS" é dor crônica e medida (54% a 60% de violação em não produção, 84% de exceções), e a IA agrava, porque o agente de desenvolvimento lê o QAS. Há aqui um gancho de produto: o agente não lê dado pessoal real fora de PRD, e o produto prova isso.
- A DSAG mostra que 77% usam IA de fora da SAP. A governança tem de ser agnóstica ao LLM e ficar no S/4, onde o dado mora.

### Gaps
- Não achei número da Mandiant sobre o CVE-2025-31324.
- Não achei a ASUG Pulse 2026 com recorte de segurança e IA.
- Não achei pesquisa específica de SAP sobre o uso de dado de produção em QAS. Os números são de TI em geral.
- Não achei números do K2view nem do Gartner sobre dado de produção em teste.
- Os incidentes em ambiente de teste vêm de fontes secundárias, sem a comunicação primária do órgão ou da empresa.

## 4. Aquisições e investimentos 2024–2026 (para onde o mercado vai)

### Takeaway
Os movimentos vão para identidade e autenticação (SecurityBridge e CyberSafe), observabilidade e SIEM (RHONDOS e PowerConnect) e operação (Avantra comprada por PE). A SAP compra dado e IA (Reltio, TechWolf), não segurança. Não achei rodada de investimento de 2025 ou 2026 nos fornecedores SAP-nativos citados.

### Cited Findings
- 23/07/2025: a SecurityBridge comprou a CyberSafe (SSO, MFA e autenticação sem senha para SAP). — [Channel E2E](https://www.channele2e.com/news/securitybridge-expands-sap-identity-security-with-cybersafe-acquisition)
- 24/11/2026: a RHONDOS concluiu a compra do PowerConnect for SAP da SoftwareOne (logs de segurança SAP para SIEM). — [Manila Times / GlobeNewswire](https://www.manilatimes.net/2026/11/25/tmt-newswire/globenewswire/rhondos-completes-acquisition-of-powerconnect-for-sap-solutions/2477511)
- 09/2024: a Avantra foi comprada pela Resurgence Technology Partners. — [SAPinsider Avantra](https://sapinsider.org/blogs/avantras-next-chapter-rebuilding-for-the-long-run-with-purpose-precision-and-people/)
- 03/2026: a SAP anunciou a compra da Reltio (MDM, para deixar dado SAP e não SAP pronto para IA). Em 10 e 11/2026, anunciou e concluiu a da TechWolf. — [SAP News Reltio](https://news.sap.com/2026/03/sap-to-acquire-reltio/); [SAP News TechWolf](https://news.sap.com/2026/11/sap-completes-acquisition-of-techwolf/)
- 06/2026: a Pathlock reposicionou a plataforma como "AI-native" (Nexus), com governança de identidade não humana. Foi um movimento de produto, sem aquisição citada. — [PR Newswire Pathlock](https://www.prnewswire.com/news-releases/pathlock-reinforces-its-leadership-in-erp-security-and-controls-for-the-ai-era-302786498.html)
- A 406 Ventures, investidora da Onapsis, divulga os estudos dela. — [406 Ventures](https://www.406ventures.com/news/onapsis-study-finds-bad-actors-exploited-nearly-one-in-four-organizations-critical-business-platforms-in-past-twelve-months-leveraging-ai/)

### Inferences
- A consolidação caminha para uma plataforma única (identidade, vulnerabilidade, SIEM e GRC). O que ainda não tem dono é a camada de **governança do agente de IA dentro do S/4**, que a SAP só cobre para os agentes dela (Joule e o Agent Gateway) e com roadmap para 2027 (o Access Governance and Security Assistant).
- Um produto que nasce nessa camada pode virar alvo de aquisição de Pathlock, SecurityBridge ou Onapsis, que já estão no discurso de "agentic AI" sem a porta governada dentro do ERP.

### Gaps
- Não confirmei as aquisições antigas da Pathlock (Appsian, Security Weaver e outras) numa fonte desta pesquisa.
- Não achei rodadas de investimento nem valuations de 2025 ou 2026 de Onapsis, SecurityBridge, Pathlock, Xiting, EPI-USE nem Libelle.
- Não achei movimento de propriedade de Panaya, Rev-Trac nem Basis Technologies em 2025 ou 2026. Pode ser limite da busca.

## 5. Algum fornecedor governa agentes de IA e MCP no SAP? Algum confere a LGPD por artigo ou "dado pessoal real fora de PRD"?

### Takeaway
Ninguém, do jeito que o "AI Governance for SAP" propõe. A Pathlock governa identidades não humanas (SoD, descoberta). A SAP governa os agentes Joule e o acesso A2A pela ACL. Onapsis e SecurityBridge usam MCP para *servir* o produto deles ao LLM. A SAP pôs em GA o próprio ABAP MCP server sem um modelo de autorização público, e kits de ataque já vêm com MCP. Não achei ninguém com conferência de LGPD artigo por artigo, nem varredura contínua de dado real em DEV ou QAS.

### Cited Findings
- Pathlock Nexus: "Non-Human Identity Governance" descobre e governa agentes de IA, bots e contas de serviço, e o SoD vale para identidades humanas e não humanas. Não cita MCP. — [PR Newswire Pathlock](https://www.prnewswire.com/news-releases/pathlock-reinforces-its-leadership-in-erp-security-and-controls-for-the-ai-era-302786498.html)
- Onapsis Agentic Gateway: MCP para os agentes consultarem a Onapsis, sem controle descrito das ações do agente no SAP. — [Onapsis press release](https://onapsis.com/press-releases/onapsis-unveils-capabilities-to-unlock-agentic-ai-sap-cybersecurity-workflows/)
- SecurityBridge: o MCP e as skills dão ao LLM do cliente acesso aos dados de segurança, e o Companion "explica e recomenda", sem executar. — [SecurityBridge blog](https://securitybridge.com/blog/securitybridge-ai-companion-sap-security/)
- SAP: identidade por agente Joule, teto na autorização do usuário que delega, auditoria comum, e ACL no Agent Gateway para agentes de terceiros, só para chamar agentes SAP. — [SAP Joule Compliance Brief](https://www.sap.com/documents/2026/06/526001c1-567f-0010-bca6-c68f7e60039b.html); [SAP A2A Agent Gateway](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability)
- O ABAP MCP server da SAP está em GA desde o 2º trimestre de 2026, e o modelo de autorização dele não foi achado. Em servidores MCP comunitários, o que pode ser chamado é o que o usuário de serviço do OAuth autoriza. — [Techzine](https://www.techzine.eu/blogs/analytics/136034/sap-opens-platform-with-mcp-ai-agents-can-communicate-with-sap); [Glama](https://glama.ai/mcp/servers/ymrixg8bv9)
- O SAPMAP é um kit de ataque com servidor MCP de mais de 30 ferramentas. — [Onapsis SAPMAP](https://onapsis.com/blog/sapmap/)
- Nas fontes de mascaramento achadas (EPI-USE: GDPR e CCPA; Mindtek com Qlik: LGPD de forma genérica), a lei aparece como motivação, não como conferência por artigo. — [EPI-USE 2026](https://www.epiuselabs.com/data-security/secure-sap-system-refresh-with-masking-in-2026); [Mindtek](https://www.mindtek.com.br/2024/02/mascaramento-de-dados-em-ambientes-sap/)
- A EPI-USE chama a não produção de "maior ponto cego" da privacidade de dados de teste no SAP, mas a resposta dela é mascarar na cópia. — [EPI-USE blind spot](https://www.epiuselabs.com/data-security/test-data-privacy-in-sap-why-non-production-is-your-biggest-blind-spot)

### Inferences
- As lacunas candidatas para o "AI Governance for SAP", pelo que as fontes mostram e deixam de mostrar:
  1. **Uma porta governada para qualquer agente e MCP no S/4**: política por ferramenta, objeto, campo, ambiente e volume, com o registro no S/4. A SAP só cobre os agentes dela, e os fornecedores só se expõem por MCP.
  2. **Mascaramento na resposta ao LLM**, por finalidade, em vez de só na cópia do sistema.
  3. **Varredura contínua de "dado pessoal real em DEV e QAS"** com a evidência, complementar ao EPI-USE e ao Libelle, que agem só no refresh.
  4. **A LGPD por artigo**, em português, com o relatório para o DPO e a ANPD. Não achei concorrente.
  5. **Roda dentro do S/4** (sem SaaS), um argumento para soberania de dado. O precedente é a Pathlock Native, no ABAP.
- O risco competitivo está no roadmap da SAP (o Access Governance and Security Assistant, GA no 1º tri/2027) e na Pathlock Nexus, que pode estender a NHI para MCP.

### Gaps
- Não li a documentação técnica do Onapsis Control nem da Pathlock NHI para confirmar se interceptam chamadas de agente em tempo real.
- Não achei o modelo de autorização e auditoria oficial do ABAP MCP server da SAP.

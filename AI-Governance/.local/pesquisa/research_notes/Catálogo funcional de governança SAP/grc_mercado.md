# Funcionalidades das plataformas de GRC/IRM e de compliance contínua (o que elas FAZEM pelo usuário), para inspirar o AI Governance for SAP

> Pesquisa feita em 25/11/2026. Fontes: na maioria páginas e comunicados dos próprios fornecedores (marketing, sem verificação independente), documentação oficial (ServiceNow, Hyperproof, Drata) e agregadores de avaliações (G2, Gartner Peer Insights). Os números de fornecedor (horas poupadas, % de automação) são alegações deles. Onde as fontes se contradizem, está anotado.

## 1. Catálogo funcional dos GRC enterprise (ServiceNow IRM, Archer, MetricStream, AuditBoard/Optro, Workiva, Hyperproof, LogicGate)

### Takeaway
Os GRC enterprise giram em torno de cinco objetos: o **controle** (com saúde e testes), o **risco** (pontuado probabilidade x impacto, inerente, residual e alvo, num heat map), o **achado/issue** (com dono e prazo), a **exceção** (temporária, com expiração e aprovação) e a **evidência**. Em 2025-2026 todos colocaram agentes de IA em cima desse "sistema de registro", sempre com humano no circuito e trilha de auditoria. O que mais se destaca: o "control health" de 3 níveis da Hyperproof, o heat map com o movimento inerente → residual → alvo da ServiceNow, e o "Compliant with Exception" com expiração da ServiceNow.

### Cited Findings

**ServiceNow IRM: risco e heat map**
- **Risk heatmap workbench** (quem usa: gestor de risco / 2ª linha): mostra o movimento do risco de inerente para residual e para o alvo, avalia a efetividade dos controles e a tendência ao longo de até 5 avaliações. — [ServiceNow Docs: Risk heatmap workbench](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/CV3C2b29DZ_HTLPtciJCmA)
- Os heat maps se configuram por **metodologia de avaliação de risco (RAM)**, com widgets prontos para a avaliação inerente e a residual; os eixos vêm das configurações de risco inerente e residual, e o heat map vai a um dashboard para acompanhar a postura de risco da RAM. — [ServiceNow Docs: Configure risk heatmaps](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/1v2rVx4prFqAVF3bzLdE6w)
- **Pontuação**: o risco inerente = impacto x probabilidade; o residual pode sair de uma matriz, da subtração da nota do controle sobre a nota inerente, ou das respostas a fatores (Advanced Risk Assessment). — [ServiceNow Docs: Advanced Risk Assessment](https://www.servicenow.com/docs/r/zurich/governance-risk-compliance/advanced-risk-assessment.html)
- As cores do heat map se ajustam nos critérios qualitativos da RAM; risco de alto impacto e muito provável cai na zona vermelha. — [ServiceNow Community](https://www.servicenow.com/community/grc-forum/inherent-and-residual-score-to-match-standard-heatmap-on-risk/m-p/2371970)

**ServiceNow IRM: política, compliance, indicadores e exceções**
- **Exceção de política** é temporária: aprovada, o controle aparece como **"Compliant with Exception"** até a exceção expirar; sem solução até a data, o solicitante pede **extensão**, que passa de novo por aprovação. — [ServiceNow Community: Policy exceptions and issue management](https://www.servicenow.com/community/grc-forum/policy-exceptions-and-issue-management/m-p/3226114)
- **Indicadores de controle** (monitoramento contínuo): para indicadores manuais, não se geram tarefas se o controle está isento por exceção de política. — [ServiceNow Docs: Manage control indicators](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/HuXpHpZcE_iXdnE7odbWTg)
- As notas de versão do Policy and Compliance citam o mesmo comportamento (sem tarefa de indicador manual no período de exceção), limites padrão impostos no servidor e telas de revisão do aprovador para exceções. — [ServiceNow: GRC Policy and Compliance Management release notes](https://www.servicenow.com/docs/r/store-release-notes/store-grc-rn-policy-compliance-mgmt.html)
- A duração padrão da exceção e o número de extensões permitidas ficam nas propriedades do Policy and Compliance. — [ServiceNow Community: GRC Policy Exceptions](https://www.servicenow.com/community/new-customers-policy-risk-forum/grc-policy-exceptions-in-servicenow-grc/td-p/3504277)
- **Atestação**: um issue aberto por atestação reprovada fica aberto até uma atestação seguinte passar ou alguém fechá-lo à mão (discussão da comunidade, não documentação oficial). — [ServiceNow Community: My control is exempt](https://www.servicenow.com/community/grc-forum/my-control-is-exempt-should-an-isssue-be-created/td-p/3402556/page/2)

**Hyperproof: saúde do controle, crosswalk, coleta de prova**
- **Control health** com verificações padrão: teste aprovado, controle implementado, atualizado ("freshness"), pelo menos uma prova ligada e nenhum issue ligado vencido. — [Hyperproof: Control health](https://intercom.help/hyperproofio/en/articles/14304902-control-health)
- Três níveis: **Critical** (teste ineficaz e implementação incompleta), **At Risk** (sem prova ou com issue vencido), **Healthy** (o resto). Personalizar as regras de saúde é add-on pago. — [Hyperproof Docs: Control health](https://docs.hyperproof.io/cm/en/getting-started/turning-on-program-health/control-health)
- Controles com escopo são avaliados por escopo (cada um tem de provar teste efetivo, implementação, frescor e prova); existe um caso documentado de controle principal "saudável" com controles de escopo não saudáveis. — [Hyperproof: main control healthy when scope controls unhealthy](https://intercom.help/hyperproofio/en/articles/12894821-a-main-control-shows-as-healthy-when-the-related-scope-assigned-controls-are-unhealthy)
- **Crosswalks** baseados no Secure Controls Framework (SCF), mapeando requisitos comuns entre CCPA, GDPR, ISO 27701, COBIT, NIST 800-53, FedRAMP; requisitos do mesmo tópico viram "related requirements"; a vista de crosswalk na aba Controls mostra Nome, Health, Control ID, Domain, Description e Program. — [Hyperproof: Crosswalks](https://intercom.help/hyperproofio/en/articles/14304819-hyperproof-crosswalks); [Hyperproof Docs: Crosswalk overview](https://docs.hyperproof.io/cm/en/getting-started/crosswalk-feature-overview)
- **Hypersyncs**: conectores que extraem evidência automaticamente numa cadência ou assim que há prova nova; o teste só se configura no controle onde a prova foi coletada. — [Hyperproof: Automated control testing](https://intercom.help/hyperproofio/en/articles/14303770-automated-control-testing)

**LogicGate Risk Cloud**
- **Risk Cloud Quantify**: quantificação financeira do risco pelo modelo Open FAIR com simulação de Monte Carlo; atribui valor financeiro ao risco cibernético. — [LogicGate: Platform features](https://www.logicgate.com/platform/features/); [LogicGate: Quantify](https://www.logicgate.com/news/logicgate-announces-risk-cloud-quantify-enabling-platform-users-with-the-power-of-risk-quantification/)
- Plataforma no-code sobre banco de grafos, registro de risco compartilhado, repositório central de controles, relatórios em toda a plataforma. — [LogicGate: Risk Cloud](https://leads.logicgate.com/platform/)
- Em 2025, levou a gestão de risco às unidades de negócio (cada área com o seu pedaço do programa). — [Help Net Security, 28/05/2025](https://www.helpnetsecurity.com/2025/05/28/logicgate-risk-cloud/)

**AuditBoard → Optro (rebatizada em março de 2026)**
- **Accelerate** (out/2025): IA para equipes de GRC, com um Audit Agent para acelerar teste e documentação de controles. — [CPA Practice Advisor, 22/10/2025](https://www.cpapracticeadvisor.com/2025/10/22/auditboard-launches-ai-accelerate-for-grc-teams/171504/)
- Lançamento de 14/10/2026 (Optro): **Autonomous Testing** (motor de teste agêntico estendido do SOX para auditoria operacional, todos os tipos de controle, cobertura de população inteira pelo Optro Analytics); **Agentic Stakeholder Management** (ajuda quem prepara a evidência a entender o pedido e corrigir lacunas antes de enviar); **Agentic Risk Assessment Scoring** (recomenda notas de risco iniciais com a evidência de apoio); **Agentic Compliance** (escopo de framework, coleta de evidência e avaliação de controle contínuos; o time é dono de toda atestação); **Agentic TPRM**; **Agentic AI Governance** (intake que pré-preenche o registro do sistema de IA a partir da documentação; avaliador de evidência que marca controles já satisfeitos; AI Discovery previsto para 2027). Agentes trabalham dentro de guardrails e apetite de risco definidos pelo time; toda ação, decisão e trilha de evidência fica registrada e citada. — [TechNode Global (Optro)](https://technode.global/?p=995269)
- Caso citado pelo fornecedor: a auditoria interna do Reddit automatizou 175 controles (mais de 40% do escopo SOX) em três meses, com 60% menos tempo de teste por controle. — [TechNode Global (Optro)](https://technode.global/?p=995269)
- Avaliações de usuário mencionam a implantação conjunta dos módulos CrossComply e ITRM para um programa grande de compliance. — [Capterra: AuditBoard/SOXHUB reviews](https://www.capterra.ca/reviews/148230/soxhub)

**Workiva**
- Março/2026: GRC refeito com IA para auditoria, risco e controles, como componentes conectados aos relatórios financeiros, de sustentabilidade e regulatórios; **dashboards de saúde do controle** que sinalizam issues quando os dados mudam; IA para gerar controles, achar padrões de issues e analisar a amostra de evidência. — [Business Wire, 09/03/2026](https://www.businesswire.com/news/home/20260309252794/en/From-Data-Silos-to-Executive-Clarity-Workiva-Reimagines-GRC-With-AI-Powered-Platform-for-Audit-Risk-and-Controls/)
- Agentes de GRC para gestão de política, relatório de auditoria, teste automatizado e remediação (Amplify 2026). — [Verdantix](https://www.verdantix.com/insights/blog/trusted-ai--financial-grade-sustainability-and-robust-risk-management--key-takeaways-from-workiva-amplify-2026)
- No SOX, a coleta de evidência, a certificação e a revisão do auditor ficam num ambiente rastreado e auditável. — [Deloitte (PDF)](https://www.deloitte.com/content/dam/assets-zone3/us/en/docs/alliances/2026/workiva-platform-modernization-v3.pdf)

**Archer (Evolv)**
- Set/2026: **Evolv Foundation** e **Evolv Workplace**, uma "força de trabalho digital governada" dentro do sistema de registro de GRC (riscos, controles, regulações, auditorias, terceiros, evidência, workflows); agentes planejados para risco de IA, terceiros, mudança de política e auditoria, com datas-alvo de jul a set/2026 (não confirmei quais já saíram). — [Archer: Evolv Workplace](https://www.archerirm.com/ai-operator); [Archer: Evolv](https://archerirm.com/evolv)
- **Evolv Compliance**: horizon scanning regulatório com IA, com triagem e roteamento; produto que converte regulação e política interna em controles de runtime que bloqueiam prompts de IA não conformes. — [FinTech Global](https://fintech.global/?p=259024)
- Nov/2025: monitoramento contínuo de controles (CCM) para garantia de controles de TI quase em tempo real. — [Business Wire, 19/11/2025](https://www.businesswire.com/news/home/20251119843721/en)
- Set/2025: Evolv Risk (risco operacional, de TI, de terceiros e corporativo numa plataforma) e Evolv Intelligence. — [Business Wire, 16/09/2025](https://www.businesswire.com/news/home/20250916892124/en/Archer-Expands-AI-Powered-Archer-Evolv-Portfolio-with-Archer-Evolv-Risk-and-Archer-Evolv-Intelligence)

**MetricStream**
- Assistentes e agentes "context-aware" embutidos nos produtos de risco, compliance, auditoria, cyber e terceiros, cobrindo também mudança regulatória e continuidade de negócio. — [MetricStream AI for GRC](https://www.metricstream.com/metricstream-ai-for-grc.htm)
- Agentes que executam tarefas de GRC com humano no circuito; orquestração de agentes; agentes administrativos da plataforma (Admin, Support, QA, Upgrade). — [MetricStream: GRC Summit 2026](https://www.metricstream.com/pressnews/metricstream-us-grc-summit-2026-ai-in-grc.html); [MetricStream: tendências 2026](https://www.metricstream.com/blog/top-grc-trends-agentic-ai-enterprise-cyber-grc-2026.html)

**Posição de mercado**
- Gartner Magic Quadrant 2025 para GRC Tools, Assurance Leaders (27/10/2025): IBM, Diligent, AuditBoard e LogicGate anunciaram posição de Líder; Archer está no relatório (posição não confirmada); não confirmei ServiceNow nem MetricStream. — [Gartner](https://www.gartner.com/en/documents/7111830); [AuditBoard](https://auditboard.com/blog/auditboard-named-a-leader-in-the-2025-gartner-magic-quadrant-for-governance-risk-and-compliance-tools-assurance-leaders); [LogicGate](https://www.logicgate.com/news/logicgate-named-a-leader-in-the-grc-market-by-the-gartner-magic-quadrant-for-grc-tools-assurance-leaders/); [Diligent](https://www.diligent.com/resources/blog/2025-gartner-magic-quadrant-diligent-a-leader)
- MetricStream: GRC Product of the Year (Operational Risk Management), Risk.net, jul/2026; líder na Chartis RiskTech100 2027. — [Las Vegas Sun / Business Wire, 14/07/2026](https://lasvegassun.com/news/2026/jul/14/metricstream-named-risknet-grc-product-of-the-year/); [MetricStream](https://www.metricstream.com/pressnews/metricstream-leader-chartis-risktech100-2027.html)

### Inferences
- O padrão comum de tela é **um objeto com estado colorido + lista acionável**: controle (Healthy / At Risk / Critical), risco (célula do heat map), issue (no prazo / vencido), exceção (vigente / expirando / expirada). O AI Governance for SAP pode adotar os mesmos quatro objetos com o mesmo vocabulário: o comprador de governança já os conhece.
- A regra de saúde da Hyperproof (testado + implementado + fresco + com prova + sem issue vencido) é a mais fácil de explicar e de calcular dentro do S/4: cada critério vira um campo verificável numa tabela Z.
- O "Compliant with Exception" com expiração e extensão reaprovada (ServiceNow) é o melhor modelo para o caso SAP de "usuário com SAP_ALL temporário" ou "agente com permissão extra por 7 dias".
- O heat map com a seta inerente → residual → alvo (ServiceNow) conta a história "o controle reduziu o risco", que é o argumento de valor do produto.

### Gaps
- Não achei documentação oficial da ServiceNow que junte num só lugar expiração de exceção, resultado de atestação e indicadores; a parte de atestação está baseada em fórum.
- Não achei descrição oficial de KRIs (key risk indicators) em dashboard da ServiceNow nem do heat map da LogicGate.
- Não confirmei as posições de ServiceNow, MetricStream e Archer no MQ de 2025 nem a Forrester Wave GRC mais recente.
- Não achei funcionalidades de IA de 2026 específicas do CrossComply/SOXHUB além do lançamento agêntico da Optro.

## 2. Compliance contínua automatizada (Vanta, Drata, Secureframe, Sprinto)

### Takeaway
Essas ferramentas trocam a planilha de controles por **testes automáticos que rodam de hora em hora contra os sistemas conectados**, cada um dizendo "passa/falha" com o passo de correção. O mesmo controle conta para vários frameworks, a prontidão vira um **percentual por framework**, e a postura é mostrada para fora numa **Trust Center** pública e para o auditor num **portal**. É esse o modelo mais próximo do que o AI Governance for SAP quer ser.

### Cited Findings

**Vanta**
- **Testes automáticos** monitoram os controles em tempo real e mostram quais passam ou falham; rodam de hora em hora, coletam evidência de auditoria e dão os passos para corrigir. A contagem de testes varia entre páginas (1.200+ vs 1.400+). — [Vanta Capabilities](https://vanta.com/features); [Vanta: Automated compliance](https://vanta.com/products/automated-compliance)
- Controles prontos mapeados a vários frameworks; controles próprios podem ser mapeados a vários frameworks (a página não usa a palavra "crosswalk"). — [Vanta Capabilities](https://vanta.com/features)
- **Políticas** prontas ou próprias, com leitura e aceite automatizados pelos funcionários. — [Vanta Capabilities](https://vanta.com/features)
- **Gestão de pessoas**: treinamento de segurança, onboarding e offboarding com tarefas prontas ou próprias. — [Vanta Capabilities](https://vanta.com/features)
- **Risco de fornecedor**: revisões automatizadas, descoberta de shadow IT, rubrica de risco, workflows de revisão. **Gestão de risco**: biblioteca de cenários de risco, workflows, controles e tarefas ligados, relatórios. — [Vanta Capabilities](https://vanta.com/features)
- **Trust Center**: página pública ou link privado com a prova em tempo real da postura, NDA em um clique; pode mostrar evidência contínua dos controles ativos; o visitante pergunta e a IA responde com base nos documentos da própria Trust Center; o acesso a documentos restritos se automatiza pela integração com CRM e contratos. A Snowflake declara 2.000+ horas/ano poupadas (número do fornecedor). — [Vanta Capabilities](https://vanta.com/features); [Vanta: Trust reports](https://www.vanta.com/products/trust-reports)
- **Portal do auditor**: o auditor entra, vê o status da auditoria, revisa e comenta a evidência e colabora. — [Vanta Capabilities](https://vanta.com/features)
- **Questionários**: IA e biblioteca de respostas preenchem questionários de segurança; o fornecedor alega 80%+ das respostas automatizadas com até 95% de aceite. — [Vanta Capabilities](https://vanta.com/features); [Help Net Security, 11/06/2025](https://www.helpnetsecurity.com/2025/06/11/vanta-ai-agent/)
- Integrações: 300+ numa parte da página e 400+ em outra (conflito). — [Vanta Capabilities](https://vanta.com/features)
- **Vanta AI Agent** (jun/2025, beta privado, GA prevista para julho): lê as políticas enviadas, extrai título e SLAs, compara com os controles existentes e propõe o mapeamento com a justificativa de cada decisão; gera o resumo das mudanças para a revisão anual; aponta divergência entre o SLA da política e o configurado. — [Help Net Security](https://www.helpnetsecurity.com/2025/06/11/vanta-ai-agent/); [Vanta: Introducing the AI Agent](https://www.vanta.com/resources/introducing-the-all-new-vanta-ai-agent)
- A IA também gera código para corrigir teste que falha, conforme o plano. — [Vanta Pricing](https://www.vanta.com/pricing)

**Drata**
- **Dashboard de prontidão**: cada framework mostra o % de controles prontos e quantos faltam, com a variação em relação ao período anterior; só contam controles em escopo, mapeados e acompanhados; frameworks com 0% não aparecem; um requisito só fica pronto quando todos os controles mapeados estão prontos. — [Drata Help: Dashboard overview](https://help.drata.com/en/articles/13259515-dashboard-overview); [Drata Help: Framework readiness](https://help.drata.com/en/articles/13765790-framework-readiness)
- **Control Readiness Progress Tracker**: % por controle dos itens prontos (evidência, monitoramento, políticas, aprovações); hoje não muda o cálculo do framework. — [Drata Updates](https://drata.com/updates/control-readiness-progress-tracker-visualize-control-readiness-progress-to-prioritize-audit-preparation)
- Monitoramento contínuo e remediação guiada como "Compliance Autopilot"; Q1/2026 trouxe mais visibilidade da saúde do controle e remediação mais rápida. — [Drata](https://drata.com/); [Drata: Product updates Q1 2026](https://drata.com/blog/product-updates-2026-q1)
- Agentes: o de **Vendor Risk Management** (ago/2025, o primeiro de uma série) e um agente de relatório que analisa a atividade recente dos controles, aponta os testes que mais falham e recomenda os próximos passos. — [Drata, 05/08/2025](https://drata.com/about/news/drata-reveals-breakthrough-ai-agent-to-redefine-vendor-risk-management); [Drata blog](https://drata.com/blog/building-future-autonomous-trust)

**Secureframe**
- **Comply AI for Remediation**: gera correções em infraestrutura como código para AWS, Azure e GCP, para copiar e aplicar; objetivo declarado é subir a taxa de testes que passam. — [Secureframe AI](https://secureframe.com/features/ai)
- **Validação de evidência com IA**. — [Secureframe Newsroom](https://secureframe.com/newsroom/ai-evidence-validation)
- **Dashboard de prontidão** por framework e uma nota agregada entre vários frameworks; o auditor entra na Secureframe e recebe a evidência sem pedir nem marcar reunião (fonte é o próprio fornecedor). — [Secureframe: webinar recap](https://secureframe.com/blog/webinar-recap-jan-12)

**Sprinto**
- **Checks por entidade** (cada usuário, máquina, recurso), regras estritas e sem limite de entidades monitoradas. — [Sprinto Features](https://sprinto.com/features/)
- Dashboard de monitoramento com um cabeçalho em tempo real: total de checks ativos e quantos passam; checks por template, próprios ou em lote por CSV. — [Sprinto Docs: Monitoring](https://docs.sprinto.com/monitoring/overview)
- Escalonamento em níveis com passos de ação claros, avisos por e-mail e Slack. — [Sprinto: Continuous monitoring](https://sprinto.com/products/continuous-monitoring/)
- **People compliance**: requisitos de onboarding atribuídos automaticamente, offboarding disparado no prazo, evidência pronta para auditoria; o IdP (Okta, Google Workspace, Office 365) sincroniza as contas. — [Sprinto: People Ops](https://sprinto.com/features/people-ops/)
- Nov/2025: agentes que acham problemas nos monitores e checks e recomendam ou executam a correção. — [Sprinto: product updates nov/2025](https://sprinto.com/es/blog/sprinto-product-updates-november-2025/)
- A Sprinto diz que seu dashboard se destaca pela clareza ao mostrar controles que falham e os passos de remediação (página escrita pela própria Sprinto, enviesada). — [Sprinto vs Secureframe](https://sprinto.com/blog/sprinto-vs-secureframe/)

### Inferences
- A tradução direta para o SAP: cada **teste** é uma consulta ABAP (ex.: "nenhum usuário de diálogo com SAP_ALL", "nenhum agente com S_DEVELOP em PRD", "todo agente com dono e revisão nos últimos 90 dias"), roda num job, grava passa/falha por entidade e o passo de correção. O "check por entidade" da Sprinto é o nível certo: o usuário, o agente, a role.
- O **% de prontidão por framework** (Drata) com "requisito só pronto quando todos os controles estão prontos" é a fórmula honesta para a nota por norma (LGPD, SOX, ISO 42001, EU AI Act).
- A **remediação gerada** (Secureframe gera IaC; Vanta gera código) tem o equivalente SAP: a correção proposta como transação/ação (bloquear o usuário, tirar a role, expirar o acesso), sempre com aprovação humana.
- A Trust Center e o portal do auditor mostram que a evidência tem dois públicos externos; no SAP, o "portal do auditor" pode ser uma role de leitura no FLP com a evidência congelada por período.

### Gaps
- Não achei documentação da Drata sobre exceções/aceite de risco com expiração.
- Não achei "readiness score" com esse nome na Sprinto.
- Não achei teste independente lado a lado dos portais de auditor.

## 3. Governança de IA e de agentes nos GRC (2025-2026)

### Takeaway
Em 2026 todos os grandes ganharam um módulo de governança de IA com a mesma espinha: **descobrir** (inventário de modelos, agentes, servidores MCP, inclusive shadow AI) → **classificar** no intake (Alto/Médio/Baixo) → **governar** com conteúdo regulatório pronto (EU AI Act, ISO 42001, NIST AI RMF) → **monitorar e bloquear em runtime** (política antes da ação, desvio de papel, injeção de prompt) → **provar** com trilha à prova de adulteração. ServiceNow (AI Control Tower) e Drata (AI Agent Governance) são os mais completos; o diferencial deles é o bloqueio antes da ação, não o dashboard depois.

### Cited Findings

**ServiceNow AI Control Tower**
- Cobre cinco áreas: descobrir, observar, governar, proteger e medir; começou como dashboard de governança e virou central de comando de ativos de IA, inclusive fora da ServiceNow. — [ServiceNow Newsroom, 2026](https://newsroom.servicenow.com/press-releases/details/2026/ServiceNow-expands-AI-Control-Tower-to-discover-observe-govern-secure-and-measure-AI-deployed-across-any-system-in-the-enterprise/); [The Register, 05/05/2026](https://theregister.com/2026/05/05/servicenow_clears_agents_for_landing/)
- **Inventário de ativos de IA**: servidores MCP são tipo de ativo governado; o steward pode exigir aprovação antes de o servidor ser usado nos construtores de agentes. — [ServiceNow Community: What's new June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- **Managed / Unmanaged**: só o ativo Managed recebe workflow de governança, avaliação de risco, medição de valor e monitoramento; só o AI Steward muda o estado; o Product Owner só vê os Managed. **Regras automáticas** movem ativos para Managed sob demanda ou agendadas (até 10 regras, 5 ativas, 3 prontas). — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- **Formulário de intake** com perguntas de risco que geram a classificação Alto/Médio/Baixo; o que é sinalizado vai ao AI Steward antes do onboarding. **Denúncia anônima** de uso indevido de IA. Workflows de ciclo de vida: mudança, offboarding governado, campo "Use & Purpose". — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- **Conteúdo de compliance pronto** (jun/2026): pacotes com regulação, citações, objetivos de controle e declarações de risco para California AI Act, Colorado AI Act e EU AI Act; controles mapeados entre frameworks, inclusive NIST AI RMF; ISO 42001 ainda em revisão jurídica. Papéis: Risk & Compliance Analyst, AI Steward. — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- **Aba Security & Privacy**: Agentic Threat Monitoring detecta agente fora do papel autorizado, inclusive injeção de prompt; triagem da saída para vazamento de PII e XSS/SQL injection/RCE; Security Policy Violation Detection varre as saídas do LLM e marca conteúdo nocivo e jailbreak, cada achado com evidência e raciocínio. — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- Descoberta por Service Graph Connectors (Databricks, Snowflake, Hugging Face, Salesforce; AWS e Azure com credencial no nível do tenant); publicar o agente no diretório do Microsoft Agent 365 a partir do registro do ativo. — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- Observabilidade de cada chamada de LLM (Traceloop, comprada em março/2026) e mapa de acessos em tempo real (Veza Access Graph) no Autonomous Security & Risk. — [Constellation Research](https://www.constellationr.com/insights/news/servicenow-knowledge-2026-ai-control-tower-action-fabric-autonomous-workforce-and)
- Disponibilidade conflita: rolante desde abril/2026 (press release), GA no release de junho/2026 (comunidade), Innovation Lab em maio e GA em agosto (outra cobertura). — [ServiceNow Investor](https://investor.servicenow.com/news/news-details/2026/ServiceNow-expands-AI-Control-Tower-to-discover-observe-govern-secure-and-measure-AI-deployed-across-any-system-in-the-enterprise/default.aspx); [SiliconANGLE](https://siliconangle.com/2026/05/05/servicenow-bids-become-control-tower-enterprise-ai/)

**Drata AI Agent Governance** (Limited Availability, 04/08/2026; primeiro com Anthropic, OpenAI/Vertex/Bedrock em desenvolvimento)
- Três camadas: **Drata Sensor** no dispositivo (IA de desktop, navegador e modelos locais); **MCP Proxy** por onde passam as chamadas de ferramenta, avaliando cada pedido contra a política; **Telemetria** que reduz e mascara a atividade antes do feed de evidência à prova de adulteração. — [Drata News, 04/08/2026](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents)
- Inventário vivo de agentes (inclusive shadow); log de toda ação; **nota de confiança por agente**; alerta de **desvio de comportamento**. — [Drata News](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents)
- **Política em português claro compilada em regra executável**, aplicada em linha (a ação que viola é bloqueada antes de executar); **simulação** da política contra até um ano de tráfego histórico antes de ligar; ação recomendada vai para aprovação manual ou, se autorizado, é aplicada sozinha. — [Drata News](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents)
- Usa a mesma lógica de controles, evidência e monitoramento contínuo do compliance; alinhamento a EU AI Act, AIUC-1, ISO 42001. — [Drata News](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents); [Drata: AIUC-1](https://drata.com/blog/introducing-aiuc-1)

**Vanta AI Governance**
- Inventário de ferramentas, agentes, modelos e servidores MCP com dono, caso de uso e dados/sistemas acessíveis (Trust Graph); **avaliação de impacto de IA** antes de aprovar, reavaliada em cadência, com riscos ligados ao registro de risco; controles já existentes (SOC 2, ISO 27001) contam onde se sobrepõem. — [Vanta AI Governance](https://www.vanta.com/products/ai-governance)
- Telas mostradas: dashboard de inventário de agentes com status de aprovação e exposição de risco, painel de **Guardrails** (regras e modos), trilha de aprovações e decisões de acesso, painel de maturidade; "Agentic Trust Controls": 65 controles abertos em 12 domínios. A FAQ diz que inventário e guardrails estão "coming soon" como produto pago separado (conflito interno da página). — [Vanta AI Governance](https://www.vanta.com/products/ai-governance)

**Outros**
- Optro: Agentic AI Governance (intake pré-preenchido, avaliador de evidência, AI Discovery em 2027). — [TechNode Global](https://technode.global/?p=995269)
- Archer: controles de runtime que bloqueiam prompts de IA não conformes, gerados a partir de regulação e política. — [FinTech Global](https://fintech.global/?p=259024)

### Inferences
- O AI Governance for SAP tem uma vantagem estrutural que nenhum desses tem: está **dentro do S/4**, onde a ação do agente vira transação, objeto de autorização e documento. O equivalente ao "MCP Proxy" da Drata é a porta de entrada do agente no SAP (o serviço/BAdI por onde ele chama), com a política avaliada ali antes do commit.
- "Managed vs Unmanaged" (ServiceNow) resolve o problema de ruído: o agente descoberto (usuário técnico/RFC que se comporta como IA) entra como Unmanaged e só recebe governança completa quando o steward o adota.
- A **simulação de política contra o histórico** (Drata) é a ideia mais forte para o SAP: rodar a regra nova contra o log de chamadas dos últimos meses e mostrar "esta regra teria bloqueado X ações de Y agentes" antes de ligar.
- A "nota de confiança por agente" e o "desvio de comportamento" são o par certo para o cartão do agente na tela.

### Gaps
- Nenhuma fonte descreve telas de observabilidade/valor do AI Control Tower pelo nome.
- Não confirmei quais agentes do Archer Evolv Workplace já estão GA.
- Não achei nenhum desses produtos governando agentes dentro do SAP S/4 (nem integração nativa com o log de autorização do SAP).

## 4. Os conceitos, explicados de forma simples (glossário funcional)

### Takeaway
O vocabulário do comprador de governança é pequeno e estável: controle, teste, evidência, framework, crosswalk, risco, exceção, issue, atestação, política. Os produtos amados mostram cada um como um objeto com estado e dono, e somam tudo numa nota.

### Cited Findings
- **Biblioteca de controles / framework comum de controles + crosswalk**: um controle escrito uma vez, mapeado a requisitos de vários frameworks; a Hyperproof usa o Secure Controls Framework como base e chama os requisitos mapeados de "related requirements". — [Hyperproof: Crosswalks](https://intercom.help/hyperproofio/en/articles/14304819-hyperproof-crosswalks); [Vanta Capabilities](https://vanta.com/features)
- **Teste de controle (passa/falha)**: verificação automática, de hora em hora, contra o sistema conectado. — [Vanta: Automated compliance](https://vanta.com/products/automated-compliance)
- **Evidência**: o artefato que prova o controle (documento, extração); coletada por conector numa cadência. — [Hyperproof: Automated control testing](https://intercom.help/hyperproofio/en/articles/14303770-automated-control-testing)
- **Saúde do controle**: testado + implementado + atualizado + com prova + sem issue vencido → Healthy / At Risk / Critical. — [Hyperproof Docs: Control health](https://docs.hyperproof.io/cm/en/getting-started/turning-on-program-health/control-health)
- **Registro de risco e pontuação**: inerente = impacto x probabilidade; residual = depois dos controles; alvo = onde se quer chegar; o **heat map** cruza os dois eixos em cores. — [ServiceNow Docs: Advanced Risk Assessment](https://www.servicenow.com/docs/r/zurich/governance-risk-compliance/advanced-risk-assessment.html); [ServiceNow Docs: Risk heatmap workbench](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/CV3C2b29DZ_HTLPtciJCmA)
- **Quantificação financeira** (FAIR + Monte Carlo): o risco em dinheiro. — [LogicGate: Platform features](https://www.logicgate.com/platform/features/)
- **Exceção com expiração**: aceite temporário aprovado; o controle fica "Compliant with Exception" até a data; extensão reaprovada; duração padrão e número de extensões configuráveis. — [ServiceNow Community](https://www.servicenow.com/community/grc-forum/policy-exceptions-and-issue-management/m-p/3226114); [ServiceNow Community: GRC Policy Exceptions](https://www.servicenow.com/community/new-customers-policy-risk-forum/grc-policy-exceptions-in-servicenow-grc/td-p/3504277)
- **Issue / remediação com prazo**: o issue vencido derruba a saúde do controle para At Risk. — [Hyperproof Docs: Control health](https://docs.hyperproof.io/cm/en/getting-started/turning-on-program-health/control-health)
- **Atestação/certificação**: o dono declara que o controle opera; reprovada, abre issue. — [ServiceNow Community](https://www.servicenow.com/community/grc-forum/my-control-is-exempt-should-an-isssue-be-created/td-p/3402556/page/2); [Deloitte (Workiva, certificação no SOX)](https://www.deloitte.com/content/dam/assets-zone3/us/en/docs/alliances/2026/workiva-platform-modernization-v3.pdf)
- **Ciclo de vida de política e aceite**: política publicada, lida e aceita pelo funcionário de forma automatizada; revisão anual com resumo de mudanças. — [Vanta Capabilities](https://vanta.com/features); [Help Net Security](https://www.helpnetsecurity.com/2025/06/11/vanta-ai-agent/)
- **Prontidão para auditoria / nota de postura e tendência**: % de controles prontos por framework, com a variação sobre o período anterior. — [Drata Help: Dashboard overview](https://help.drata.com/en/articles/13259515-dashboard-overview)

### Inferences
- KRI (indicador-chave de risco) não ficou documentado nas fontes; pela lógica dos indicadores de controle da ServiceNow, é uma métrica com limite que, ao passar do limite, abre tarefa/issue. No SAP: "nº de chamadas negadas de um agente por dia", "nº de usuários com acesso crítico".
- Relatório ao board: nenhuma fonte descreve a tela; a inferência é que ele é a soma da nota de postura + tendência + top riscos do heat map + issues vencidos.

### Gaps
- Não achei fonte primária descrevendo KRIs, campanhas de atestação em massa nem relatório de board como tela, em nenhum dos produtos pesquisados.

## 5. O que faz a UX dos melhores ser amada (avaliações)

### Takeaway
Nas avaliações, o elogio recorrente é **o dashboard que mostra o status sem sobrecarregar** e a automação que tira a coleta manual; a crítica recorrente aos GRC enterprise é **rigidez, cliques demais e implantação cara**. A lição é: poucos números na primeira tela, cada falha com o próximo passo, e funcionar no dia um.

### Cited Findings
- G2: revisores dizem que o dashboard da Vanta ajuda a acompanhar o status de compliance "sem sobrecarregar"; queixa: busca difícil quando não se sabe onde está a coisa. Facilidade de uso ~8,9 (Vanta) vs ~9,1 (Drata); Vanta com ~2.000 avaliações, Drata ~1.000 (números variam entre páginas do G2). — [G2: Vanta vs Drata](https://www.g2.com/compare/vanta-vs-drata)
- G2: o dashboard unificado da Drata é útil para acompanhar tarefas de SOC 2, mas para alguns é menos direto. — [G2: Drata reviews](https://www.g2.com/products/drata/reviews)
- Gartner Peer Insights, ServiceNow GRC: rígido para adaptar um framework próprio, tarefas comuns com cliques demais; um revisor (out/2024) não achou documentação de instalação/configuração. Notas variam entre 3,8 e 4,4 conforme o mercado/filtro. — [Gartner Peer Insights: likes/dislikes](https://www.gartner.com/reviews/market/governance-risk-and-compliance-tools-assurance-leaders/vendor/servicenow/product/servicenow-governance-risk-and-compliance-grc/likes-dislikes)
- Agregador: implantação complexa e cara da ServiceNow IRM, lógica condicional exige serviços profissionais, partes de UI legadas. — [rfp.wiki: ServiceNow IRM](https://www.rfp.wiki/legal-compliance/governance-risk-compliance-tools/servicenow-irm)
- Drata esconde do dashboard os frameworks com 0%, para a primeira tela não começar vermelha. — [Drata Help: Dashboard overview](https://help.drata.com/en/articles/13259515-dashboard-overview)
- Remediação guiada: Drata ("Compliance Autopilot", monitoramento + remediação guiada); Vanta (passos claros para corrigir cada teste); Sprinto (escalonamento com passos de ação). — [Drata](https://drata.com/); [Vanta](https://vanta.com/products/automated-compliance); [Sprinto](https://sprinto.com/products/continuous-monitoring/)

### Inferences
- "A nota única" funciona quando é decomponível em um clique: nota → framework → requisito → controle → teste que falhou → passo de correção. A Drata já faz os três primeiros níveis; o AI Governance for SAP pode ir até a entidade (o usuário, o agente) e a ação de correção.
- O contraste Vanta/Drata x ServiceNow mostra que, para o comprador de mid-market e para o primeiro contato, o conteúdo pronto (testes e controles prontos) pesa mais que a configurabilidade. Um produto dentro do S/4 que já sobe por transporte com os testes prontos ataca exatamente a crítica de "implantação cara".

### Gaps
- Não li avaliações completas de Hyperproof, LogicGate, Archer e MetricStream; o quadro de UX acima é de Vanta, Drata e ServiceNow.

## 6. Quem faz cada coisa melhor e o que pegar para o AI Governance for SAP

### Takeaway
Para cada função há um "melhor da classe" claro; somados, formam o desenho de um produto de governança de IA dentro do SAP: inventário com Managed/Unmanaged (ServiceNow), política simulada no histórico e bloqueio antes da ação (Drata), saúde do controle em 3 níveis (Hyperproof), checks por entidade (Sprinto), % de prontidão por norma (Drata), exceção com expiração (ServiceNow), heat map inerente → residual (ServiceNow), remediação gerada (Secureframe/Vanta), portal do auditor e Trust Center (Vanta), agentes com trilha citada (Optro).

### Cited Findings
- Inventário de IA com aprovação de servidor MCP e Managed/Unmanaged — ServiceNow. — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)
- Política em linguagem natural → regra executável, simulação em um ano de histórico, bloqueio inline, nota de confiança por agente — Drata. — [Drata News](https://drata.com/about/news/drata-extends-trust-management-platform-to-continuously-monitor-and-govern-ai-agents)
- Saúde do controle em 3 níveis com regra explicável — Hyperproof. — [Hyperproof Docs](https://docs.hyperproof.io/cm/en/getting-started/turning-on-program-health/control-health)
- Checks por entidade sem limite e cabeçalho "ativos / passando" — Sprinto. — [Sprinto Docs](https://docs.sprinto.com/monitoring/overview)
- % de prontidão por framework com variação no período — Drata. — [Drata Help](https://help.drata.com/en/articles/13259515-dashboard-overview)
- Exceção temporária "Compliant with Exception" com extensão reaprovada — ServiceNow. — [ServiceNow Community](https://www.servicenow.com/community/grc-forum/policy-exceptions-and-issue-management/m-p/3226114)
- Heat map com inerente → residual → alvo e tendência de até 5 avaliações — ServiceNow. — [ServiceNow Docs](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/CV3C2b29DZ_HTLPtciJCmA)
- Risco em dinheiro (FAIR) — LogicGate. — [LogicGate](https://www.logicgate.com/platform/features/)
- Correção gerada para o teste que falha — Secureframe (IaC) e Vanta (código). — [Secureframe AI](https://secureframe.com/features/ai); [Vanta Pricing](https://www.vanta.com/pricing)
- Trust Center pública com IA respondendo e portal do auditor — Vanta. — [Vanta Capabilities](https://vanta.com/features)
- Agentes com guardrails do time e toda ação registrada e citada; nota de risco recomendada com a evidência — Optro. — [TechNode Global](https://technode.global/?p=995269)
- Conteúdo regulatório pronto (regulação, citação, objetivo de controle, declaração de risco) — ServiceNow para EU AI Act e leis estaduais dos EUA. — [ServiceNow Community: June 2026](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445)

### Inferences
- Telas que o AI Governance for SAP pode ter, derivadas do mercado: (1) **Postura**: a nota única com tendência e o % por norma (LGPD, SOX ITGC, ISO 42001, EU AI Act); (2) **Inventário de agentes e usuários**: cartão com dono, finalidade, estado Managed/Unmanaged, nota de confiança, desvio; (3) **Controles**: lista com Healthy/At Risk/Critical e o teste por trás; (4) **Achados**: cada falha por entidade, com prazo (SLA) e a correção proposta; (5) **Exceções**: vigentes, expirando, expiradas; (6) **Risco**: heat map inerente → residual; (7) **Políticas**: a regra, a simulação no histórico, o modo (observar / bloquear); (8) **Auditor**: leitura da evidência por período.
- O conteúdo pronto que nenhum deles tem é o SAP: os testes de autorização (SAP_ALL, S_DEVELOP em PRD, SoD), as transações críticas e o log do agente no S/4. É aí que o produto se diferencia.
- Ressalva: essas inferências são do pesquisador, não das fontes.

### Gaps
- Não pesquisei o SAP GRC Access Control / Process Control nem o SAP Cloud IAG (concorrentes diretos no SAP); recomendo uma pesquisa à parte.
- A maior parte das funcionalidades vem de material de fornecedor; não houve demonstração nem teste prático.

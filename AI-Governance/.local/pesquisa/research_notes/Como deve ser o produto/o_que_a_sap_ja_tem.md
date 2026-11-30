# O que a SAP já registra e oferece (S/4, CPI, HANA Cloud, BTP) e o gerente não consegue ler

Pesquisa de 26/11/2026. Fontes: páginas públicas da SAP (help, support, learning, architecture, news, community, user groups) e algumas secundárias, marcadas como tal. Muitas KBAs da SAP só mostram a prévia sem login. Nesses casos o achado vem do título ou do trecho e está marcado "(prévia da KBA)". Três páginas devolveram 403 (a do produto AI Agent Hub, o brief de compliance dos Joule Agents e o blog da SAL API do S/4 Cloud). Delas só uso o que veio no trecho da busca.

Convenção: **[INFERÊNCIA]** marca a conclusão minha, sem fonte que a afirme. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]** marca o fato técnico do ABAP/Basis que é padrão conhecido, mas cuja página não abri nesta rodada. O redator deve tratá-lo como a verificar antes de publicar.

---

## 1. O que cada fonte registra, onde mora, quem usa hoje, por que o gerente não lê, que pergunta simples responderia e como ler pelo produto

### Takeaway
A SAP já registra quase tudo o que um gerente precisa para governança, IA e cibersegurança: quem fez o quê (Security Audit Log, o log de auditoria do BTP, o audit log do CPI e o AUDIT_LOG do HANA), quem pode o quê (SUIM, role collections, papéis do HANA), o que está mal configurado (EWA Security, CSA do Cloud ALM, as recomendações de segurança do BTP), o que vai quebrar (certificados do CPI vencendo) e o que a IA consome (tokens e capacity units). Mas cada registro está numa tela técnica diferente, com retenção curta (CPI 30 dias, BTP 90 dias por padrão), acesso por papel técnico e nenhuma tradução para a linguagem do negócio. O espaço do produto é ler essas fontes (ABAP no S/4 e as APIs OData/REST no BTP, no CPI e no HANA) e responder perguntas simples. Não é criar mais um registro.

### Cited Findings

#### 1.1 S/4HANA / ECC

**Security Audit Log (SM19/SM20, RSAU_CONFIG/RSAU_READ_LOG; app Fiori "Display Security Audit Log")**
- O que registra e quem usa: o SAL e o Read Access Log ficam com o administrador e o especialista de privacidade. O RAL rastreia quem acessou dado sensível (dado pessoal de empregado, dado financeiro) — [SAP Press: logs para proteger o S/4HANA](https://blog.sap-press.com/why-you-need-to-use-logs-to-secure-your-sap-s4hana-system); [SAP user group, soluções de cibersegurança e proteção de dados](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/210415_sap_solutions_for_cyber_security_and_data_protection.pdf)
- O cliente do S/4HANA Cloud tem acesso aos logs de aplicação e de gestão de acesso, como o Security Audit Log e o Read Access Log — [SAP Press](https://blog.sap-press.com/why-you-need-to-use-logs-to-secure-your-sap-s4hana-system)
- O app Fiori "Display Security Audit Log" (ID **F4204A**, não F3427) mostra os eventos de segurança do sistema, "o que pode ser necessário numa auditoria". Usuários o usam no lugar do SM20 — [SAP Community, F4204A no S/4HANA Public Cloud](https://groups.community.sap.com:443/t5/technology-q-a/display-security-audit-log-app-f4204a-s4hana-public-cloud/qaq-p/13683370)
- Limitação relatada no Public Cloud: o app mostra a aplicação como "S000" e o texto como "System Menu", qualquer que seja o app Fiori executado. Mostra só a transação, não o app Fiori — [SAP Community, F4204A](https://groups.community.sap.com:443/t5/technology-q-a/display-security-audit-log-app-f4204a-s4hana-public-cloud/qaq-p/13683370)
- A SAP tem KBAs sobre como registrar no SAL o lançamento de apps Fiori, porque o SM20 não mostra com clareza o nome do app — [KBA 3547114 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3547114); [KBA 3645513 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3645513)
- Há uma API do SAL para o S/4HANA Cloud, pensada para alimentar um SIEM (blog oficial; o 403 impediu ler os detalhes) — [SAP blog: a SAL API do S/4HANA Cloud](https://blogs.sap.com/2021/08/17/the-sal-api-for-sap-s-4hana-cloud-and-how-you-can-use-it/)
- A SAP apresentou ao DSAG/ASUG o "passado, presente e futuro" do SAL (2025) — [SAP user group, SAL past present and future](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250522_security_audit_log_past_present_and_future_01.pdf). Configuração recomendada — [SAP Community: configuração recomendada do SAL (SM19/RSAU)](https://community.sap.com/t5/application-development-blog-posts/analysis-and-recommended-settings-of-the-security-audit-log-sm19-rsau/bc-p/13662182/highlight/true)
- Por que o gerente não lê: o evento vem como código de mensagem (AU1, AU2, BU4…), por terminal e usuário técnico. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]**
- Como ler: on-premise e Private Cloud, no ABAP, pela leitura do SAL (FM/classe de leitura do RSAU_READ_LOG). No Public Cloud, pela SAL API. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]** para o nome exato da FM/classe.
- Pergunta simples: "Alguém usou um usuário de emergência (SAP*, DDIC, firefighter) ou mudou um sistema em produção nesta semana?"

**Workload (STAD, ST03N)**
- Registra, por usuário, a transação, o programa, o tempo, o destino RFC e o volume. Quem usa é o Basis, para desempenho. O gerente não usa porque é uma tela de desempenho, com retenção curta. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]**
- Ângulo de IA **[INFERÊNCIA]**: é a única fonte que mostra o que um usuário técnico de integração ou de agente (RFC/HTTP) realmente executou, mesmo sem o SAL ligado.
- Pergunta simples: "O que o usuário do agente de IA executou de fato, e quanto?"

**SUIM (autorizações críticas, RSUSR008_009_NEW), documentos de mudança de usuário (RSUSR100N)**
- Registra quem tem combinações críticas (SAP_ALL, S_DEVELOP em PRD, S_TABU_DIS…) e quem mudou um usuário, um papel ou um perfil. Quem usa: o time de segurança e o auditor. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]**
- Pergunta simples: "Quantas pessoas podem fazer tudo em produção, e quem ganhou um acesso crítico este mês?"

**Destinos RFC/HTTP (SM59, tabela RFCDES), opções de mudança (SCC4/T000, SE06), transportes (STMS, E070/E071)**
- O SM59 guarda o destino com o usuário e a senha gravados (o risco de movimento lateral). O SCC4/SE06 diz se produção está aberta a mudança. O E070 diz o que entrou em produção e quem liberou. Quem usa: o Basis. **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]**
- Pergunta simples: "Produção está aberta a mudança agora? Que destinos guardam uma senha de usuário com poder? O que foi transportado sem passar pelo QAS?"

**EarlyWatch Alert, capítulo de segurança, e System Recommendations**
- O EWA tem o cartão "Security Status" e alertas da categoria Security no EWA Workspace, que exigem uma autorização especial do S-user ("Display Security Alerts in SAP EarlyWatch Alert Workspace") — [SAP Support: EarlyWatch Alert](https://support.sap.com/ewa); [SAP Support: Workspace App](https://support.sap.com/content/s4m/help/support/diagtab/workspace.html)
- O capítulo de segurança do EWA foi tema de workshops da SAP — [SAP user group, EWA Security](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/200721_sap_earlywatch_alert_security.pdf); [workshop EWA Security 2022](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220302_sap_early_watch_alert_security_workshop.pdf)
- Se o EWA é suportado no Cloud ALM é tema de uma KBA — [KBA 3391480 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3391480)
- Por que o gerente não lê: o relatório fica no SAP for Me, atrás de uma autorização de S-user, num PDF técnico.
- Pergunta simples: "Que notas de segurança (Patch Day) faltam em produção, e quais são as críticas?"

**Read Access Logging (SRALMANAGER) e ILM**
- O RAL registra quem leu um dado sensível. É monitorado pelo administrador e pelo especialista de privacidade — [SAP user group 210415](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/210415_sap_solutions_for_cyber_security_and_data_protection.pdf)
- O ILM (retenção e bloqueio de dado pessoal): não achei fonte nesta rodada. Vai para as lacunas.

**Situation Handling**: não pesquisado nesta rodada (vai para as lacunas).

**SAP Cloud ALM: Configuration & Security Analysis (CSA), Health e Integration Monitoring**
- O CSA detecta e registra as mudanças técnicas comuns num sistema gerenciado: coleta a configuração, envia e compara com o snapshot anterior. Hoje a página cita só sistemas ABAP — [SAP Support: CSA](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis.html)
- Desde outubro de 2025 existe o tile "Configuration & Security Analysis - Validation", com políticas de validação; o antigo armazenamento virou "CSA – Data Stores" — [SAP Support: CSA](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis.html)
- Pré-requisito no ABAP on-prem e Private Cloud: a tarefa "Configuration Monitoring" ativa na /n/SDF/ALM_SETUP. O CCDB tem housekeeping com retenção em dias — [SAP Support: CSA Setup](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis/csa-setup.html)
- A SAP mira a prontidão do CSA para substituir o ConfigVal do Solution Manager até o fim de 2026, com alertas e notificações e uma nova tela inicial planejados — [SAP user group, futuro do Cloud ALM Security (março 2025)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf) (roteiro, não fato entregue)
- O Cloud ALM for Operations tem APIs de Analytics, RAW Data, Landscape e Events — [SAP user group, Cloud ALM para o BTP (fev 2025)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250225_sap_cloud_alm_for_sap_btp.pdf)
- Por que o gerente não lê **[INFERÊNCIA]**: o CSA é uma ferramenta de especialista (escrever a política, comparar o snapshot) e exige montar o Cloud ALM e o agente em cada sistema.

#### 1.2 SAP Cloud Integration (CPI) / Integration Suite

**Message Processing Log (MPL) e Trace**
- O MPL fica 30 dias e depois é apagado — [documento da SAP no API Hub](https://api.sap.com/odata/1.0/catalog.svc/Files('471aec08616d46edbed833cad6f87b80')/$value)
- O nível Trace grava o conteúdo da mensagem em cada passo. Volta ao nível anterior depois de 10 minutos por padrão (pode ser estendido) — [KBA 2582913 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/2582913); [SAP blog: ligar o trace](https://groups.community.sap.com:443/t5/technology-blogs-by-sap/cloud-integration-enabling-trace-for-message-processing/ba-p/13362484)
- O payload do trace some depois de cerca de 1 hora (blogs antigos; confirmar no tenant) — [SAP blog, nível de log por mensagem (2020)](https://blogs.sap.com/2020/12/29/setting-an-mpl-log-level-at-a-message-level-in-sap-cpi/); [FAQ de trace](https://community.sap.com/t5/technology-blogs-by-sap/faq-using-tracing-in-sap-cloud-platform-integration/bc-p/13211971)
- A SAP recomenda o nível "Info" (padrão) em produção — [SAP blog: nível de log](https://blogs.sap.com/2017/06/22/cloud-integration-setting-the-log-level-for-message-processing/)
- Ângulo de privacidade **[INFERÊNCIA]**: um iFlow em Trace ou Debug em produção expõe dado pessoal no monitor a quem tem o papel de monitoramento. A fonte não fala de LGPD/GDPR.
- Como ler: a API OData pública do CPI (MessageProcessingLogs; o nível de log do iFlow vem no runtime). O Speed Up já lê o MPL (`sap.cpi.messages.list`).

**Keystore e Security Material (certificados vencendo, credenciais)**
- `https://<tmn>/api/v1/KeystoreEntries` devolve cada alias com a validade. A comunidade monta um iFlow que avisa os certificados com menos de 30 dias, cruzando KeystoreEntries com CertificateResources — [SAP blog: aviso de entradas do keystore vencendo](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-cloud-integration-automated-notification-of-keystore-entries-reaching/ba-p/13349791); [SAP Community: certificados vencendo](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-members/sap-cpi-determining-expiring-certificates-dynamically-updating-and-sent/ba-p/13781244)
- O monitor de keystore destaca o expirado e pode avisar o administrador do tenant — [SAP blog: monitor de keystore](https://blogs.sap.com/2017/06/19/cloud-integration-keystore-monitor-now-available-for-tenant-administrator)
- Um certificado vencido derruba a mensagem em produção — [KBA 2683479 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/2683479)
- Referência da API: Security Content API, Keystore_Entry — [SAP API Hub](https://api.sap.com/api/SecurityContent/resource/Keystore_Entry)
- Limitação relatada: o certificado da service key talvez não apareça na API — [SAP Community](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-members/sap-cpi-determining-expiring-certificates-dynamically-updating-and-sent/ba-p/13781244)
- Pergunta simples: "Que integração vai parar nos próximos 30 dias por certificado vencido?"

**Audit log do tenant**
- O audit log do CPI fica 30 dias no banco e o log de sistema 7 dias; depois é apagado sozinho — [SAP Press: access logs no CPI](https://blog.sap-press.com/what-are-access-logs-in-sap-cloud-platform-integration); [KBA 2802942 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/2802942)
- Ler exige o papel AuditLog.Read e há uma API pública para lê-lo (blog de 2017, a confirmar) — [SAP blog: audit log no monitor web](https://blogs.sap.com/2017/08/21/cloud-integration-audit-log-in-web-ui-monitor/)
- Há dúvida registrada numa KBA se as atividades do APIM e do CPI entram no audit log do BTP — [KBA 3562105 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3562105)
- Pergunta simples: "Quem mudou ou implantou um iFlow em produção, quem trocou uma credencial?"

**Access policies**: não achei fonte nesta rodada (lacuna).

**MCP Gateway / API Management (Integration Suite)**
- A SAP põe o MCP Gateway como a camada de governança das ferramentas MCP: autenticação, autorização, limite de taxa, proteção de payload, "monitoramento completo e rastreabilidade". Junta ferramentas de APIs SAP e não SAP, iFlows, fontes de dados e servidores MCP externos num ponto de entrada só. A SAP recomenda que agentes de terceiros e agentes custom do BTP passem por ele. Federar servidores MCP de terceiros está no roteiro — [Developers SAP: tutorial MCP Gateway](https://developers.sap.com/tutorials/btp-integration-suite-mcp-gateway.md); [SAP: MCP Servers for AI agents](https://www.sap.com/norway/products/technology-platform/integration-suite/agentic-ai.html); [SAP Architecture Center: A2A e MCP](https://architecture.learning.sap.com/docs/ref-arch/76ec36); [evento SAP 13/10/2026: governar agentes com o MCP Gateway](https://www.sap.com/germany/events/2026-10-13-online-govern-your-ai-agents-at-enterprise-scale-with-mcp-gateway.html)
- Visão crítica (uma opinião só): o gateway "só pega uma API e a expõe como um servidor MCP hospedado" — [Medium, Mario de Felipe](https://medium.com/@mario.defelipe/sap-has-two-mcps-one-you-cant-use-one-you-shouldn-t-445ce6e409b9)
- O API Management tem políticas e analytics — [SAP: API Management](https://www.sap.com/canada/products/technology-platform/integration-suite/api-management.html). O audit log do APIM se lê pela Audit Log Retrieval API, na global account e na subconta — [KBA 3419922 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3419922)
- Pergunta simples: "Que agentes chamam o SAP por MCP, que ferramentas usam, e quantas chamadas foram negadas?"

**Event Mesh**: não pesquisado nesta rodada (lacuna).

#### 1.3 SAP HANA Cloud

- O AUDIT_LOG é uma view pública do sistema, lida por SELECT, que exige AUDIT OPERATOR, AUDIT READ ou AUDIT ADMIN — [SAP Learning: auditoria no HANA Cloud](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550)
- Armadilha: o AUDIT_LOG pode vir vazio com a política ligada e válida (o trail TABLE) — [KBA 3757018 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3757018). E o AUDIT_LOG guarda dado de uma política que já não está mais em AUDIT_POLICIES — [KBA 3451281 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3451281)
- O HANA Cloud tem mascaramento dinâmico, retenção de auditoria, um assistente de política de auditoria, anonimização em tempo real (k-anonimato, l-diversidade, privacidade diferencial) — [SAP user group: segurança do HANA Cloud (2023)](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/230615_sap_security_june_examine_the_security_perspectives_of_hana_cloud.pdf)
- A view de anonimização nasce com `CREATE VIEW ... WITH ANONYMIZATION`, e o efeito se mede por GET_ANONYMIZATION_VIEW_STATISTICS — [Developers SAP: anonimização no HANA Cloud](https://developers.sap.com/tutorials/hana-cloud-data-anonymization-6.html); [SAP blog: anonimização](https://blogs.sap.com/t5/technology-blogs-by-sap/spotlight-data-anonymization-in-sap-hana-cloud/ba-p/13476090)
- Usuários e papéis: as views do sistema (USERS, GRANTED_ROLES, GRANTED_PRIVILEGES) **[CONHECIMENTO TÉCNICO, SEM URL NESTA PESQUISA]**
- Como ler pelo produto: SQL de leitura com um usuário técnico com AUDIT READ (o Speed Up já tem `sap.hana.sql.read`).
- Pergunta simples: "Quem leu ou mudou uma tabela sensível no HANA, e há dado pessoal sem máscara?"

#### 1.4 SAP BTP

**SAP Audit Log Service e Audit Log Viewer**
- Retenção: o padrão é 90 dias; há KBAs sobre passar de 90 dias, sobre estender no plano não premium (arquivar e exportar) e sobre mudar a retenção custom depois de configurada — [KBA 3430822 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3430822); [KBA 3297615 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3297615); [SAPinsider](https://sapinsider.org/map/unify-sap-btp-audit-logs-security-monitoring/) (o padrão de 90 dias e os 31 dias dos eventos do Cloud Foundry vêm da fonte secundária)
- No começo de 2026 a SAP pôs um Audit Log Viewer por subconta e um para a global account inteira no cockpit — [SAPinsider](https://sapinsider.org/map/unify-sap-btp-audit-logs-security-monitoring/) (secundária)
- O Viewer mostra no máximo 500 linhas na tela — [SAP Community, Audit Log Viewer](https://answers.sap.com/t5/technology-q-a/sap-btp-cf-audit-log-viewer-query/qaq-p/13656417)
- A Audit Log Retrieval API e o Viewer podem dar resultados diferentes para o mesmo filtro (UTC contra hora local) — [KBA 3520561 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3520561)
- Uma CLI da SAP baixa os logs pela REST API — [SAP blog: CLI dos audit logs](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-business-technology-platform-audit-logs-command-line-interface-cli-to/ba-p/13556631)
- Pergunta simples: "Quem virou administrador de uma subconta, quem mudou a confiança (trust) ou uma destination nesta semana?"

**Recomendações de segurança do BTP, role collections, trust, admins**
- A SAP publica um conjunto de recomendações de segurança do BTP, com os campos "Last Update" e "Index" para a revisão periódica — [SAP Learning: recomendações de segurança do BTP](https://learning.sap.com/courses/architecting-security-for-sap-business-technology-platform/leveraging-sap-btp-security-recommendations); [SAP Design System: recomendações de segurança dos serviços do BTP](https://www.sap.com/design-system/btp/writing-guidelines/deliverables/more/security-recommendations-for-sap-btp-services)
- Os serviços do BTP enviam ao Cloud ALM a configuração de segurança pré-validada, guardada no CCDB do cliente — [SAP user group: configuração segura dos serviços do BTP (jun 2025)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250626_secure_configuration_for_your_sap_btp_services.pdf); [secure configuration monitoring (2024)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/240523_secure_configuration_monitoring_of_sap_cloud_services.pdf)
- Um deck da SAP de julho de 2026 lista o que vigiar na subconta (logins, mudança de permissão, mudança de trust, assinaturas), o MFA no console admin, a integração no cockpit planejada para o 2º trimestre de 2026 e o monitoramento no Cloud ALM para o 4º trimestre de 2026 (roteiro) — [SAP user group: segurança do BTP (jul 2026)](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/260702_sap_btp_security_overview_best_practices_for_secure_development.pdf)
- O menu Security pode faltar no Feature Set A. No Feature Set B, o Subaccount Administrator e o Subaccount Viewer dão acesso — [KBA 2741353 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/2741353)
- Cada subconta opera de forma independente — [SAP Learning: global account e subcontas](https://learning.sap.com/courses/architecting-security-for-sap-business-technology-platform/explaining-global-accounts-and-subaccounts)

**Destinations com credenciais, Credential Store, Alert Notification, Cloud Identity Services**: o IAS não deu nada específico (retenção, API do log de mudança) — vai para as lacunas. Destinations, Credential Store e Alert Notification não foram pesquisados nesta rodada.

**SAP AI Core / Generative AI Hub (uso e custo)**
- O uso do GenAI Hub se mede em tokens e vira capacity units do BTP por fatores por modelo; o token de saída custa mais (fonte secundária) — [Inclusion Cloud: model routing](https://inclusioncloud.com/insights/blog/sap-model-routing-for-enterprise-ai/)
- Uma thread de 2024 diz que o GenAI Hub exige o plano Extended do AI Core e é cobrado em capacity units (datado) — [SAP Community: metering do GenAI no BTP](https://groups.community.sap.com/t5/technology-q-a/metering-of-sap-btp-genai-offerings/qaq-p/13627422)
- O cockpit do BTP tem "Costs and Usage" na global account, no diretório e na subconta. O SAP for Me acompanha as AI Units (Joule e IA premium) (fontes secundárias) — [Medium, inclusion.cloud](https://medium.com/@inclusion.cloud/dont-let-joule-spending-run-wild-how-to-control-ai-units-f8a0f4f95f21); [Inclusion Cloud: qual ferramenta](https://inclusioncloud.com/?p=53215)
- A própria SAP, sobre o seu uso interno: o total gasto não mostrava que times, cargas ou padrões geravam o custo nem se o uso dava resultado. As causas do gasto desproporcional eram a concentração em poucos usuários pesados e agentes automáticos, o modelo errado para a tarefa e a proliferação de ferramentas. Os controles foram o teto de tokens, o roteamento de modelo e a racionalização de ferramentas, que contiveram um risco "de três dígitos de milhões de dólares" — [SAP News, set 2026](https://news.sap.com/2026/09/finance-challenge-managing-ai-token-spend/)
- Pergunta simples: "Quanto a IA custou este mês, por área e por agente, e quem passou do teto?"

**SAP AI Agent Hub (SAP LeanIX)**
- É o inventário central de agentes de IA, LLMs e servidores MCP (SAP, custom e de terceiros), com descoberta automática e ligação aos apps, processos e dados no LeanIX. O agente entra no inventário e cumpre os critérios de governança antes de ir a produção. Quem não passa na verificação fica pendente — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jkg4j2); [LeanIX: AI Agent Hub](https://www.leanix.net/en/ai-agent-hub); [LeanIX: lançamento](https://www.leanix.net/en/blog/sap-leanix-announces-launch-of-ai-agent-hub-and-key-industry-partnerships)
- Conflito: o recap do TechEd 2025 diz que ele não executa nem orquestra (só visibilidade e controle); a arquitetura atribui a aplicação em tempo de execução ao SAP Agent Gateway — [SAP Community: recap TechEd 2025](https://community.sap.com/t5/technology-blog-posts-by-sap/recap-sap-teched-2025-discover-manage-and-control-all-your-ai-agents/ba-p/14268291); [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Comunicação bidirecional com agentes de terceiros e self-hosted pelo Agent Gateway "ainda não suportada"; o Claude Code (preview) aparece entre os agentes locais — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Preço: 5 agentes contam como 1 aplicação na cota do LeanIX APM — [LeanIX: AI Agent Hub com APM](https://www.leanix.net/en/sap-ai-agent-hub-with-sap-leanix-application-portfolio-management)
- O AI Governance Assistant (EU AI Act e NIST) está em preview — [forkast.news](https://forkast.news/?p=130826) (secundária)
- Pesquisa do próprio LeanIX: menos da metade das empresas vê um inventário dos seus agentes — [LeanIX](https://www.leanix.net/en/blog/sap-leanix-announces-launch-of-ai-agent-hub-and-key-industry-partnerships) (dado do fornecedor)

#### 1.5 O ângulo de IA por camada (que rastro os agentes deixam)
- **Joule Agents**: o brief de compliance da SAP diz que os Joule Agents ficam registrados na mesma infraestrutura de auditoria que rastreia o humano, não sob uma conta de sistema genérica, e não agem além da autorização do humano por quem agem — [SAP Joule Agents Compliance Brief (jun 2026)](https://www.sap.com/sweden/documents/2026/06/526001c1-567f-0010-bca6-c68f7e60039b.html) (só o trecho da busca; a página deu 403 e não li quais quatro perguntas o rastro responde)
- **HCM Audit Agent** (SuccessFactors, não S/4): consulta pelo Joule o change audit, o general audit e o read access log, e devolve evidência para baixar. Só no programa Early Adoption Care — [SAP: HCM Audit Agent](https://www.sap.com/products/technology-platform/hcm-audit-agent.html). É o precedente da própria SAP para "perguntar à IA sobre o log".
- **S/4**: o agente que chama o S/4 por RFC/OData deixa rastro no SAL (o login, a chamada RFC), no STAD (o que executou) e no log do Gateway **[INFERÊNCIA]**. Se age pelo usuário humano (principal propagation, como diz o brief do Joule), o rastro sai no nome do humano, e separar "foi a IA" exige outro sinal **[INFERÊNCIA]**.
- **CPI / MCP Gateway**: a rastreabilidade das chamadas MCP é prometida pelo gateway ([Developers SAP](https://developers.sap.com/tutorials/btp-integration-suite-mcp-gateway.md)). Onde esse rastro mora (o analytics do APIM, o audit log do BTP) não está confirmado.
- **HANA Cloud**: um agente que usa SQL (RAG, o vector engine) aparece no AUDIT_LOG se houver política para o usuário técnico **[INFERÊNCIA]**.
- **BTP**: o uso do GenAI Hub aparece em Costs and Usage (custo) e o AI Agent Hub dá o inventário. A chamada por prompt (quem perguntou o quê) não achei como registro padrão do AI Core (lacuna).

### Inferences
- **[INFERÊNCIA]** O denominador comum de todas as fontes: o registro existe, mas (a) a retenção é curta (o trace do CPI 1 h, o MPL e o audit log do CPI 30 dias, o BTP 90 dias), (b) a leitura exige um papel técnico (AuditLog.Read, AUDIT READ, a autorização do S-user para o EWA Security, o Subaccount Viewer), (c) a saída é um código técnico (o ID de mensagem do SAL, o alias do keystore) e (d) cada camada tem a sua tela. Logo o produto entrega valor ao **guardar a foto diária** (vencer a retenção), **traduzir** e **juntar camadas**, sem mudar o SAP.
- **[INFERÊNCIA]** A SAP já está ocupando o "inventário de agentes" (AI Agent Hub) e o "gateway de MCP" (Integration Suite). O produto não deve competir com eles: deve **ler o que existe e responder ao gerente**, e onde o cliente não tem esses produtos (pagos, LeanIX), oferecer a resposta mínima a partir do SAL/STAD/SM59.
- **[INFERÊNCIA]** O CSA do Cloud ALM é o concorrente mais direto do "o que está mal configurado", mas é uma ferramenta de especialista, depende de setup e foi pensado para o Basis. O produto pode **consumir** o resultado do CSA (pela API do Cloud ALM) em vez de refazer as checagens, quando o cliente o tiver.
- **[INFERÊNCIA]** O caso da própria SAP com os tokens (o total não diz quem gasta) é a mesma dor do gerente: a visão "custo da IA por área e por agente" tem a prova de valor da própria SAP.

### Gaps
- ILM, Situation Handling, Event Mesh, as access policies do CPI, as destinations do BTP com credencial, o Credential Store e o Alert Notification: não pesquisados nesta rodada.
- Os logs do IAS (Cloud Identity Services): não achei retenção nem API de log de mudança.
- O nome exato do app Fiori "Monitor Users" e de outros apps de segurança do S/4 (além do F4204A): não verificado.
- A lista de eventos do Audit Log Service do BTP e a retenção oficial (o padrão de 90 dias vem de uma fonte secundária e dos títulos das KBAs).
- Se o AI Core registra o prompt ou o chamador por requisição (auditoria de IA): não achei.
- Onde fica o rastro das chamadas no MCP Gateway (o analytics do APIM? o audit log?): não confirmado.
- As quatro perguntas que o rastro de auditoria do Joule responde (o brief deu 403).
- O SUIM, o RFCDES, o T000, o E070, o STAD e as FMs de leitura do SAL: conhecimento técnico padrão, sem a URL aberta nesta rodada. O redator deve tratá-los como "a verificar" ou citar a documentação ao publicar.

---

## 2. As 10 a 15 visões simples mais valiosas (a pergunta, a fonte, como ler)

### Takeaway
Quatorze visões, todas de leitura, respondem às perguntas do gerente com o que o SAP já grava. As sete do S/4 podem ser construídas já por ABAP; as do CPI, por OData com uma service key; a do HANA, por SQL; e as do BTP, por REST com um OAuth client. As de IA (o rastro do agente, o custo, o inventário) dependem de cruzar camadas e são o diferencial.

### Cited Findings
(A fonte de cada visão está citada na seção 1; aqui só os casos em que a forma de ler tem fonte direta.)
- A leitura do keystore do CPI por `/api/v1/KeystoreEntries` — [SAP blog](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-cloud-integration-automated-notification-of-keystore-entries-reaching/ba-p/13349791)
- A leitura do audit log do HANA por SELECT no AUDIT_LOG com AUDIT READ — [SAP Learning](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550)
- A leitura do audit log do BTP pela Audit Log Retrieval API — [KBA 3419922 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3419922); [SAP blog CLI](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-business-technology-platform-audit-logs-command-line-interface-cli-to/ba-p/13556631)
- A SAL API do S/4 Public Cloud — [SAP blog](https://blogs.sap.com/2021/08/17/the-sal-api-for-sap-s-4hana-cloud-and-how-you-can-use-it/)
- As APIs do Cloud ALM (Analytics, RAW Data, Landscape, Events) — [SAP user group](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250225_sap_cloud_alm_for_sap_btp.pdf)

### Inferences
**[INFERÊNCIA]** A lista e a ordem são a minha síntese, a partir das fontes da seção 1.

| # | Visão simples (a pergunta do gerente) | Camada | Fonte que o SAP já tem | Como o produto lê | Facilidade |
|---|---|---|---|---|---|
| 1 | Produção está aberta a mudança agora? Desde quando, e quem abriu? | S/4 | SCC4/T000, SE06, SAL (eventos de mudança de cliente) | ABAP (SELECT no T000 + leitura do SAL) | Alta |
| 2 | Quem pode fazer tudo em produção (SAP_ALL, debug com mudança, S_TABU_DIS amplo)? Subiu ou desceu este mês? | S/4 | SUIM, documentos de mudança de usuário | ABAP (as tabelas de usuário e de perfil, a foto diária) | Alta |
| 3 | Algum usuário de emergência ou padrão (SAP*, DDIC, firefighter) foi usado? | S/4 | SAL | ABAP (o leitor do SAL); Public Cloud: a SAL API | Média (depende do SAL ligado com os filtros certos) |
| 4 | Que destinos guardam senha de um usuário com poder (risco de movimento lateral)? | S/4 | SM59 (RFCDES) cruzado com o SUIM | ABAP | Alta |
| 5 | O que entrou em produção sem passar pelo QAS, ou fora da janela? | S/4 | STMS/E070/E071 | ABAP | Alta |
| 6 | Que notas de segurança críticas faltam? | S/4 | EWA Security / System Recommendations | O EWA pelo SAP for Me (sem API aberta confirmada) ou o Cloud ALM | Baixa (depende do acesso do S-user ou do Cloud ALM) |
| 7 | O que o usuário técnico do agente de IA executou de fato? | S/4 (IA) | STAD + SAL do usuário técnico | ABAP | Média |
| 8 | Que integração vai parar nos próximos 30 dias por certificado vencido? | CPI | KeystoreEntries | OData com a service key | Alta |
| 9 | Algum iFlow de produção está em Trace/Debug (expondo dado pessoal)? | CPI | O nível de log do iFlow, o MPL | OData com a service key | Alta |
| 10 | Quem mudou, implantou ou trocou uma credencial no CPI de produção (antes de sumir em 30 dias)? | CPI | O audit log do tenant | A API do audit log (a confirmar) | Média |
| 11 | Quem leu ou mudou uma tabela sensível no HANA, e há dado pessoal sem máscara? | HANA Cloud | AUDIT_LOG, AUDIT_POLICIES, as views de usuário e papel | SQL com AUDIT READ | Média (depende de a política existir) |
| 12 | Quem virou administrador, mudou o trust ou uma destination no BTP esta semana? | BTP | Audit Log Service | Audit Log Retrieval API (OAuth) | Média |
| 13 | Quanto a IA custou este mês, por subconta, por modelo e por agente? | BTP (IA) | Costs and Usage, a medição do AI Core | A API de uso do BTP (não confirmada nesta pesquisa) | Baixa a média |
| 14 | Que agentes e servidores MCP existem e quais chamam o SAP? | BTP/CPI (IA) | AI Agent Hub (LeanIX), MCP Gateway, as destinations | A API do LeanIX (paga) ou dedução a partir do SAL/STAD/destinations | Baixa |

Princípio comum **[INFERÊNCIA]**: cada visão mostra uma frase, um número com a tendência (a foto diária guardada pelo produto) e a lista curta das exceções com o nome escrito, nunca o código técnico do SAP.

### Gaps
- A API para ler Costs and Usage do BTP e a medição do AI Core por chamador: não confirmada.
- O EWA Security por API (fora do SAP for Me): não confirmado.
- A API exata e atual do audit log do CPI: só o blog de 2017.

---

## 3. A ordem realista para expandir: S/4, CPI, HANA Cloud, BTP (por valor e por facilidade)

### Takeaway
A ordem realista segue a facilidade de acesso, e o valor acompanha: **S/4** (já temos ABAP, as fontes são locais e permanentes); **CPI** (as APIs OData são públicas e o Speed Up já as lê; certificado vencendo e trace em produção são de valor imediato e fácil de provar); **BTP** (o audit log, as recomendações de segurança e o custo da IA, que exigem o OAuth client por subconta e têm retenção de 90 dias); **HANA Cloud** por último (só vale onde o cliente o tem, e depende de política de auditoria configurada). O ângulo de IA atravessa todas e ganha força no BTP (o custo, o inventário de agentes, o MCP Gateway).

### Cited Findings
- O Speed Up deste espaço já tem as capacidades de leitura `sap.cpi.messages.list`, `sap.cpi.runtime.status`, `sap.hana.sql.read`, `sap.btp.subaccount.identify` e `sap.calm.projects.list` (a ficha do servidor MCP `speedup` nesta sessão; é fonte interna, não URL pública).
- A retenção curta do CPI (o MPL e o audit log 30 dias) — [documento da SAP no API Hub](https://api.sap.com/odata/1.0/catalog.svc/Files('471aec08616d46edbed833cad6f87b80')/$value); [SAP Press](https://blog.sap-press.com/what-are-access-logs-in-sap-cloud-platform-integration)
- O BTP pede o papel na subconta, e cada subconta é independente — [KBA 2741353 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/2741353); [SAP Learning](https://learning.sap.com/courses/architecting-security-for-sap-business-technology-platform/explaining-global-accounts-and-subaccounts)
- O monitoramento das recomendações de segurança do BTP no cockpit e no Cloud ALM está no roteiro da SAP para 2026 — [SAP user group jul 2026](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/260702_sap_btp_security_overview_best_practices_for_secure_development.pdf)
- O HANA exige o privilégio AUDIT READ e a política configurada, e o AUDIT_LOG pode vir vazio mesmo com a política ligada — [SAP Learning](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550); [KBA 3757018 (prévia)](https://userapps.support.sap.com/sap/support/knowledge/en/3757018)

### Inferences
- **[INFERÊNCIA] Passo 1, S/4 (agora):** as visões 1 a 5 e a 7, só por ABAP, sem dependência externa. Faltam o EWA e as notas, que dependem do Cloud ALM ou do SAP for Me e ficam para depois.
- **[INFERÊNCIA] Passo 2, CPI:** as visões 8, 9 e 10. Basta uma service key de leitura do tenant (o papel de monitoramento e o AuditLog.Read). É a expansão mais barata, e a retenção de 30 dias torna a "foto diária" do produto valiosa por si só. A ponte natural: o produto já vê no S/4 os destinos para o CPI (SM59).
- **[INFERÊNCIA] Passo 3, BTP:** as visões 12, 13 e 14. Exige um OAuth client por subconta e a retenção é de 90 dias. Aqui mora a maior parte do ângulo de IA (o GenAI Hub, o AI Agent Hub, o MCP Gateway), mas também a sobreposição com produtos da SAP (o AI Agent Hub, o Cloud ALM). O produto deve ler e traduzir, não competir.
- **[INFERÊNCIA] Passo 4, HANA Cloud:** a visão 11. Valor alto para dado pessoal, mas depende de o cliente ter o HANA Cloud e uma política de auditoria. Se a política não existe, a visão útil vira "o HANA não audita nada": a recomendação, não o log.
- **[INFERÊNCIA]** A inversão possível: num cliente com muito BTP e IA (o Joule, o GenAI Hub), o custo da IA (visão 13) pode valer mais cedo que o CPI. A ordem pelo valor depende do cliente; a ordem pela facilidade não muda.

### Gaps
- Não achei a API oficial e atual para ler a medição do AI Core e o Costs and Usage do BTP por subconta e por modelo, o que pode empurrar a visão 13 para depois.
- Não achei como o AI Agent Hub expõe o inventário por API, nem o preço fora da cota do LeanIX APM.
- Não validei no S/4 da RIEVO quais destas fontes estão ligadas (por exemplo, o SAL com os filtros e o STAD com a retenção). É o próximo passo de prova, não de pesquisa.

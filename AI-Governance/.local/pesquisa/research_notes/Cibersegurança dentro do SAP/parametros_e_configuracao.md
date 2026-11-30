# Configuração de segurança do SAP ABAP (S/4HANA e ECC): parâmetros, áreas de hardening e baselines oficiais

> Pesquisa de 25/11/2026 para o app de cibersegurança do "AI Governance for SAP" (instalado no S/4 do cliente, lê a configuração e mostra a postura ao gestor).
> Convenção: o que tem URL foi lido nesta pesquisa (página aberta ou resumo da busca, indicado quando for só o resumo). O que está marcado **[inferência técnica]** é conhecimento de domínio NÃO conferido nesta pesquisa: serve para desenhar, mas cada item precisa ser confirmado na KBA 2253549 (o Security Baseline Template) antes de virar regra do produto.
> Limite honesto: a KBA 2253549 e o próprio Template (o Excel/PDF com os valores) ficam atrás do login do SAP for Me; não li o conteúdo integral dele. Os valores "seguros" abaixo vêm do EWA, da documentação de parâmetros e de blogs da comunidade SAP, não da tabela do Template.

## 1. Quais são os baselines oficiais e o que cada um verifica

### Takeaway
O baseline "oficial" é o **SAP Security Baseline Template** (KBA 2253549, versão 2.6 em 2026, ~214 controles em três níveis: Critical/Standard/Extended), que é alimentado pelo capítulo de segurança do **EarlyWatch Alert** (nota 863362) e pelo **Security Optimization Service**; a automação dele migra do **ConfigVal (Solution Manager)** para o **Configuration & Security Analysis (CSA) do SAP Cloud ALM**, com prontidão prometida para o fim de 2026. O DSAG e o ISACA Alemanha publicam guias de auditoria (checklists), não baselines técnicos executáveis; não achei um benchmark do CIS para SAP ABAP.

### Cited Findings
**SAP Security Baseline Template (KBA 2253549)**
- A KBA 2253549 é o SAP Security Baseline Template: explica o que é um "SAP Security Baseline" e como usar o template para criar o baseline próprio da empresa; o texto completo exige login no SAP for Me — [SAP KBA 2253549](https://userapps.support.sap.com/sap/support/knowledge/en/2253549)
- A versão 2.6 é a vigente em 2026 (artigo da Onapsis publicado em 17/02/2026, atualizado em 30/03/2026, cita a KBA 2253549 descrevendo a v2.6) — [Onapsis: Implementing SAP Security Baseline v2.6](https://onapsis.com/?p=35581)
- Na v2.6 a política correspondente da Onapsis cobre 69 controles Critical, 92 Standard e 53 Extended (214 no total), e 27 pontos de controle são de tecnologias que a plataforma Onapsis não cobre — [Onapsis](https://onapsis.com/?p=35581)
- A SAP afirma que os requisitos do baseline "must be fulfilled by all SAP systems regardless of any risk assessments" (mínimo para todo sistema, independentemente de análise de risco) e recomenda que a empresa estenda o baseline com políticas próprias — [Onapsis](https://onapsis.com/?p=35581)
- Fontes do conteúdo do baseline: (1) recomendações dos serviços de segurança — o capítulo de segurança do EarlyWatch Alert (nota 863362) e o SAP Security Optimization Service; (2) documentação — guias de segurança de produto, whitepapers e SAP Security Notes — [Onapsis](https://onapsis.com/?p=35581)
- A v2.5 foi publicada em 08/04/2024 e a anterior era de dezembro de 2022 (segundo o resumo da busca; a página bloqueou a leitura direta com 403) — [SecurityBridge](https://securitybridge.com/?p=25727)
- O template é estruturado sobre o SAP Security Operations Map e vem pré-preenchido com valores de boas práticas (resumo da busca de um slide de webinar da SAP) — [SAP Enterprise Support – Security Value Maps (webinar 20/04/2023)](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/230420_the_sap_enterprise_support_security_value_maps_interpretation.pdf)

**Configuration Validation (ConfigVal, Solution Manager) → Configuration & Security Analysis (CSA, Cloud ALM)**
- A SAP declara: "We aim to deliver product readiness for your transition from SAP Solution Manager ConfigVal to SAP Cloud ALM Configuration and Security Analysis by End of 2026"; roteiro: 2025 desenho e PoC, 2026 recursos-chave e uso piloto, 2027 transição, suporte à migração e uso produtivo — [SAP, Hendrik Mueller, "Future and next steps of SAP Cloud ALM CSA", 20/03/2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- O fluxo de uso típico desenhado pela SAP: o EWA dá a visão geral ("Overview"), o Security Optimization Service dá o detalhe; o Security Baseline Template + a política de segurança da empresa formam o "Company's SAP Security Baseline", que vira a "representação técnica das regras" automatizada no Configuration Validation (Solution Manager), no CSA (Cloud ALM) ou no Focused Run, com painel gerencial — mesmo documento, slide 14 — [SAP CSA 2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- Em abril de 2025, o CSA coletava dados **uma vez por dia** ("Daily Data Collection") de sistemas ABAP e serviços de nuvem; a coleta de sistemas HANA e Java aparecia marcada com X (ainda não) — [SAP CSA 2025, slide 5](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- Config stores ABAP visíveis no CSA (abril/2025): ABAP_COMP_LEVEL (nível dos componentes), ABAP_CVA_LICENSE (status do Code Vulnerability Analyzer), ABAP_INSTANCE_PAHI (parâmetros de instância), ABAP_INSTANCES, ABAP_NOTES, ABAP_PACKAGES, ABAP_SACF_INFO (checks de autorização por cenário), ABAP_SECSTORE_INFO (status da chave de criptografia do Secure Storage), ABAP_SLDW_INFO (whitelists genéricas), ABAP_SOA_CONSUMER_PROXY / ABAP_SOA_SERVICES_ENDPOINT (SOAMANAGER), ABAP_STARTAUTHCHECK (USOBAUTHINACTIVE), ABAP_TRANSPORTS — [SAP CSA 2025, slide 6](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- A página oficial de conteúdo do CSA lista, para AS ABAP (Business Suite 7, NetWeaver AS ABAP 7.40+, S/4HANA, S/4HANA Cloud Private Edition), stores como "Instance parameter", "RFC destinations type 'G'" (e tipos 'H', 'L', 'T', '3'), "SAP Kernel", "Standard users", "User with SAP_ALL profile" e "Security policy"; para serviços de nuvem os registros trazem SECREC_STATUS = COMPLIANT/NONCOMPLIANT e SECREC_INDEX (ID da recomendação) — [SAP Support: CSA content](https://support.sap.com/ja/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis/csa-content.html)
- Prévia de laboratório do CSA mostra, por sistema, "Compliance %" e contagem de métricas por severidade (ex.: um S/4HANA com 93%, "133 metrics: Critical 2, Warning 5, Okay 124"), alertas e "Oldest Red Metric"; o painel de segurança aparece como "2026 !?" (não comprometido) — [SAP CSA 2025, slides 16–19](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- A SAP desenha três personas para o CSA: Security Officer, Technical Administrator e **General Manager** ("responsável pela operação estável, segura e em conformidade") — [SAP CSA 2025, slide 15](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- O Focused Run tem a sua própria lista de config stores do CCDB (Configuration and Change Database) — [SAP Focused Run: available CCDB config stores](https://support.sap.com/ja/alm/sap-focused-run/expert-portal/configuration-and-security-analytics/available-ccdb-config-stores.html) (só o título na busca; não li a lista)
- O repositório de relatórios ABAP da SAP para os serviços de segurança (EWA, SOS, System Recommendations, Configuration Validation, dashboard) está arquivado e só leitura — [GitHub SAP-samples/security-services-tools](https://github.com/SAP-samples/security-services-tools)

**EarlyWatch Alert (EWA) — capítulo de segurança**
- O capítulo de segurança do EWA cobre seis áreas no ABAP: (1) SAP Security Notes de ABAP e kernel (amarelo se falta nota de segurança, vermelho se falta HotNews; relatório RSECNOTE); (2) senhas padrão dos usuários standard SAP*, DDIC, SAPCPIC, EARLYWATCH, TMSADM (RSUSR003); (3) controle do SAP* automático (login/no_automatic_user_sapstar); (4) política de senha; (5) segurança do gateway e do message server; (6) usuários com autorização crítica. A nota geral é a pior nota de qualquer check — [stechies: Security checks in SAP EarlyWatch Alert](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- O EWA não faz uma análise de segurança completa do sistema (afirmação de artigo comunitário de 2018, resumida pela busca) — [stechies](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- O EWA Workspace acrescentou checks, como "Audit Log is not active or written to an unsecure audit trail target", e exibir o cartão de segurança exige a autorização de S-user "Display Security Alerts in SAP EarlyWatch Alert Workspace" (resumo da busca) — [SAP Community: Displaying security alerts in the EWA Workspace](https://groups.community.sap.com:443/t5/technology-blogs-by-sap/displaying-security-alerts-in-the-sap-earlywatch-alert-workspace/bc-p/13404076)
- Workshop da SAP lista como autorizações críticas no EWA: SAP_ALL, Debug/Replace, "Change all tables", e, no HANA, usuários com o privilégio DATA ADMIN (resumo da busca) — [SAP EWA Security Workshop 02/03/2022](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220302_sap_early_watch_alert_security_workshop.pdf)

**Security Optimization Service (SOS)**
- O SOS é a análise profunda: autorizações críticas em detalhe, parâmetros de configuração relevantes, usuários críticos, configuração do gateway e senhas padrão (resumo da busca) — [SAP Help: Security Optimization](https://help.sap.com/saphelp_snc700_ehp01/helpdata/en/bf/0ce27599ef45f5871e108f3ecbe6f9/content.htm); guia: [SAP Security Optimization Guide (SolMan 7.2)](https://help.sap.com/doc/d8da69fe121747ae9c641beba04681ba/7.2.14/en-US/SecOptGuide.pdf)

**DSAG e outros guias de auditoria**
- O grupo de trabalho "Audit Roadmap" da DSAG compilou checklists para auditores cobrindo o sistema base e os módulos FI, CO, MM e SD do ERP 6.0; cobre integridade do sistema, concessão de autorizações e administração de usuários; não é juridicamente vinculante — [Computerwoche: DSAG veröffentlicht Leitfaden für ERP-Audit](https://www.computerwoche.de/article/2604853/dsag-veroeffentlicht-leitfaden-fuer-erp-audit.html)
- Existe um guia DSAG separado de proteção de dados (ERP 6.0) para encarregados de dados — [CIO.de: Leitfaden für SAP-Anwender](https://www.cio.de/article/3663883/leitfaden-fuer-sap-anwender.html)
- O ISACA Alemanha publicou em 03/2025 uma matriz de auditoria de S/4HANA (integridade de banco, segurança, controles internos) — [ISACA Germany Prüfmatrix SAP 2025](https://www.isaca.de/images/Publikationen/Positionspapier/ISACA_Germany_Pruefmatrix_SAP_2025.pdf)

### Inferences
- Para o produto, o Security Baseline Template é a régua certa de "o que verificar": é o que a SAP chama de mínimo obrigatório, é o que o CSA e o ConfigVal automatizam e é o que os fornecedores (Onapsis, SecurityBridge) espelham. Os três níveis (Critical/Standard/Extended) dão naturalmente a severidade do achado no painel do gestor.
- O CSA ainda é "piloto" em 2026 e coleta diariamente fora do sistema (no Cloud ALM). Um app que roda **dentro** do S/4 pode ler em tempo real e cobrir o que o CSA não coleta (HANA e Java estavam fora em 2025), sem depender de Cloud ALM — é o espaço do produto.
- DSAG/ISACA servem para mapear o achado técnico ao controle de auditoria (o que o auditor vai pedir), não como fonte de valores.

### Gaps
- Não li o conteúdo do Template (lista de controles e valores da v2.6) — exige login SAP for Me na KBA 2253549. É a principal pendência antes de fixar as regras.
- Não achei a data exata de publicação da v2.6 nem o que mudou da v2.5 para a v2.6.
- Não confirmei a versão atual do Prüfleitfaden da DSAG (nem se há edição específica para S/4HANA); o site da DSAG não apareceu na busca.
- Não achei benchmark do CIS para SAP NetWeaver/ABAP; não há indício de que exista.
- Não confirmei se o CSA de fato atingiu a prontidão prometida (fim de 2026) nem se já coleta HANA.

## 2. Catálogo de verificações por área (o que é, valor seguro, risco, baseline, como ler)

### Takeaway
As áreas com fonte nesta pesquisa (senha/logon, usuários padrão, gateway, message server, autorizações críticas, Security Audit Log, notas de segurança) são exatamente as do EWA e formam o "núcleo" do baseline; as demais (ICF, SNC/TLS, RAL, rec/client, SCC4/SE06, scripting, UCON, VSI, SM49/SM69, S_PATH/SPTH, clickjacking, ICM, HANA) estão no catálogo como inferência técnica, a confirmar no Template.

### Cited Findings
**A. Senha e logon (login/\*)** — baseline: EWA e Template
- `login/min_password_lng`: o EWA dá vermelho abaixo de 6 e amarelo abaixo de 8; se vermelho/amarelo, revisa também `login/min_password_digits`, `login/min_password_letters`, `login/min_password_lowercase`, `login/min_password_uppercase`, `login/min_password_specials`; pede ao menos três categorias de caracteres — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- Validade da senha inicial: `login/password_max_idle_initial` e `login/password_max_reset_valid`; o EWA dá vermelho se a senha inicial não expira e amarelo se a validade passa de 14 dias — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- Blog da comunidade SAP recomenda `login/min_password_lng` = 8 com ao menos um caractere de cada categoria, e `login/password_downwards_compatibility` = 0 como passo final, depois que os usuários com hash antigo trocarem a senha — [SAP Community: Securing SAP NetWeaver AS ABAP against password attacks (2018)](https://blogs.sap.com/2018/02/14/securing-sap-netweaver-as-abap-systems-against-password-attacks/)
- O padrão de `login/password_downwards_compatibility` é 1, e pô-lo em 0 faz o sistema gravar só hashes que kernels antigos não leem — [SAP Help: parâmetros de login](https://help.sap.com/saphelp_nwes72/helpdata/en/4a/c3f18f8c352470e10000000a42189c/content.htm); [SAP Help (NW Mobile 7.1)](https://help.sap.com/saphelp_nwmobile71/helpdata/en/22/41c43ac23cef2fe10000000a114084/content.htm)
- O padrão documentado de `login/min_password_lng` varia por release (6, faixa 3–40, numa página da SAP) — [SAP Help](https://help.sap.com/saphelp_em92/helpdata/en/4a/c3f18f8c352470e10000000a42189c/content.htm)
- Risco: o check de senha é a defesa contra ataque de força bruta e quebra de hash (tema do blog) — [SAP Community 2018](https://blogs.sap.com/2018/02/14/securing-sap-netweaver-as-abap-systems-against-password-attacks/)

**B. Usuários padrão e senhas padrão** — baseline: EWA e Template
- Usuários checados: SAP*, DDIC, SAPCPIC, EARLYWATCH, TMSADM; relatório RSUSR003 — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- Vermelho: SAP* ausente em algum mandante **e** `login/no_automatic_user_sapstar` = 0 em algum servidor, ou senha padrão de SAP* ou DDIC inalterada em algum mandante. Amarelo: SAP* ausente com o parâmetro = 1 em todos os servidores, ou senha padrão de SAPCPIC, EARLYWATCH ou TMSADM inalterada, ou TMSADM existir fora do mandante 000 — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- `login/no_automatic_user_sapstar`: amarelo se = 0 em algum servidor (nota 68048); padrão 1, o que exige ativação explícita do SAP* de emergência — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/); [SAP Help](https://help.sap.com/saphelp_nw73/helpdata/EN/4a/c3f18f8c352470e10000000a42189c/content.htm)
- Risco: com o parâmetro em 0 e o SAP* apagado do mandante, qualquer um entra como SAP* com a senha padrão do kernel [inferência técnica sobre o mecanismo; o EWA classifica a combinação como vermelho, conforme a fonte acima].

**C. Gateway RFC (reginfo, secinfo, gw/acl_mode, gw/reg_no_conn_info)** — baseline: EWA, Template, CISA
- O EWA verifica `gw/reg_no_conn_info`, `gw/acl_mode`, `gw/sec_info`, `gw/reg_info` (notas 1444282, 1480644, 1425765), nota máxima amarela — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- O EWA marca quando a ACL do gateway (reg_info/sec_info) não existe ou contém entradas triviais (resumo da busca) — [stechies](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- `gw/acl_mode` define o comportamento do gateway quando o arquivo de ACL (gw/sec_info ou gw/reg_info) não existe; com `gw/acl_mode = 1` (ou um bit de `gw/reg_no_conn_info`) e sem ACL própria, valem as regras padrão — [SAP Help: gw/acl_mode](https://help.sap.com/saphelp_nw73/helpdata/en/e2/16d0427a2440fc8bfc25e786b8e11c/content.htm); [SAP Community: RFC Gateway security part 5](https://blogs.sap.com/2021/02/03/rfc-gateway-security-part-5-acls-and-the-rfc-gateway-security/)
- A reginfo controla programas externos registrados; a secinfo controla programas externos iniciados; há uma regra implícita "deny all" codificada, desligada por `gw/sim_mode` — por isso `gw/sim_mode = 1` em produção é configuração insegura, assim como `gw/acl_mode = 0` sem reginfo — [SAP Community: RFC Gateway security part 2 – reginfo](https://community.sap.com/t5/technology-blog-posts-by-members/rfc-gateway-security-part-2-reginfo-acl/ba-p/13480332); [part 5](https://blogs.sap.com/2021/02/03/rfc-gateway-security-part-5-acls-and-the-rfc-gateway-security/)
- Risco (CISA AA19-122A, exploits 10KBLAZE): com ACLs do gateway mal configuradas (ex.: `gw/acl_mode = 0`) usuários anônimos executam comandos de sistema operacional; a configuração padrão da secinfo permitia que qualquer host interno executasse comandos de SO anonimamente — [CISA AA19-122A](https://www.cisa.gov/news-events/cybersecurity-advisories/aa19-122a)

**D. Message server (ms/acl_info, ms/admin_port)** — baseline: EWA, Template
- O EWA verifica `rdisp/msserv`, `rdisp/msserv_internal`, `ms/monitor`, `ms/admin_port` (nota 821875) — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- Risco: o exploit 10KBLAZE também abusava do message server mal configurado (o alerta da CISA trata gateway e message server juntos) — [CISA AA19-122A](https://www.cisa.gov/news-events/cybersecurity-advisories/aa19-122a)

**E. Autorizações críticas** — baseline: EWA, SOS, Template
- O EWA conta, por mandante (exceto 000 e 066), usuários com: SAP_ALL (amarelo se houver ao menos um; 000 e 066 incluídos), exibir todas as tabelas, iniciar todos os relatórios, debug/replace, exibir spool de outros usuários, administrar conexões RFC, resetar/alterar senhas. Fica crítico (amarelo) se mais de 75 usuários, ou mais de 10% dos usuários (mínimo 11), têm a autorização — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- O workshop da SAP inclui "Change all tables" e, no HANA, o privilégio DATA ADMIN entre as autorizações críticas (resumo da busca) — [SAP EWA Security Workshop 2022](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220302_sap_early_watch_alert_security_workshop.pdf)
- O CSA coleta "User with SAP_ALL profile" e "Standard users" como config stores — [SAP CSA content](https://support.sap.com/ja/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis/csa-content.html)

**F. Notas de segurança e kernel**
- O EWA checa notas de segurança/HotNews (RSECNOTE; nota 888889 para setup) e o nível do patch do kernel (nota 1298433), recomendando o kernel mais recente — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- O CSA coleta ABAP_NOTES, ABAP_COMP_LEVEL e "SAP Kernel" — [SAP CSA 2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf); [SAP CSA content](https://support.sap.com/ja/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis/csa-content.html)

**G. RFC destinations com credenciais / trusted RFC**
- O CSA coleta as destinations RFC tipo G, H, L, T e 3 — [SAP CSA content](https://support.sap.com/ja/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis/csa-content.html)
- O EWA conta usuários com autorização para administrar conexões RFC — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)

**H. Security Audit Log (SAL)**
- Os parâmetros de kernel configurados na SM19/RSAU_CONFIG valem dinamicamente e, uma vez gravados, sobrescrevem os parâmetros de perfil; os parâmetros de perfil antigos são `rsau/enable`, `rsau/selection_slots` (ao menos 10), `rsau/user_selection`, `rsau/integrity`; DIR_AUDIT e FN_AUDIT definem caminho e nome do arquivo (resumo da busca) — [Rackspace: Introduction to SAP Security Audit Log](https://www.rackspace.com/blog/introduction-to-sap-security-audit-log)
- O número de slots de filtro depende do release: 10, 15 (SAP_BASIS 7.40 SP 8) ou 90 (SAP_BASIS 7.50 SP 2) (resumo da busca, blog da comunidade sobre as configurações recomendadas do SAL) — [SAP Community: Analysis and recommended settings of the Security Audit Log](https://community.sap.com/t5/application-development-blog-posts/analysis-and-recommended-settings-of-the-security-audit-log-sm19-rsau/bc-p/13664092/highlight/true)
- Problema conhecido: o SAL continua ativo com `rsau/enable = 0` após reinício (porque a configuração de kernel prevalece) — [SAP KBA 3380209](https://userapps.support.sap.com/sap/support/knowledge/en/3380209)
- O EWA Workspace alerta "Audit Log is not active or written to an unsecure audit trail target" — [SAP Community: EWA Workspace security alerts](https://groups.community.sap.com:443/t5/technology-blogs-by-sap/displaying-security-alerts-in-the-sap-earlywatch-alert-workspace/bc-p/13404076)

**I. UCON (Unified Connectivity) para RFC**
- Existe o guia oficial "UCON RFC Basic Scenario – Guide to Setup and Operations" (só o título lido) — [SAP: UCON RFC Basic Scenario](https://www.sap.com/documents/2015/07/a494b08e-5b7c-0010-82c7-eda71af511fa.html)

**J. Checks de cenário e whitelists (SACF, SLDW, USOBAUTHINACTIVE, Secure Storage)**
- O CSA coleta ABAP_SACF_INFO (checks de autorização por cenário), ABAP_SLDW_INFO (whitelists genéricas), ABAP_STARTAUTHCHECK (USOBAUTHINACTIVE = checks de autorização de início desligados) e ABAP_SECSTORE_INFO (status da chave do Secure Storage) — [SAP CSA 2025, slide 6](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)

### Inferences
Catálogo complementar **[inferência técnica — conhecimento de domínio não conferido nesta pesquisa; confirmar valor e nível no Template 2253549 antes de virar regra]**. Formato: área · o que é · valor seguro · risco · como ler no sistema.

*Leitura geral de parâmetros de perfil:* o ABAP lê o valor efetivo da instância corrente com a chamada de kernel `CALL 'C_SAPGPARAM'` (a mesma do RSPARAM/RZ11); para todas as instâncias, listar os servidores (FM `TH_SERVER_LIST`) e ler cada um por RFC. O CSA coleta isso como ABAP_INSTANCE_PAHI. Parâmetros de gateway/SAL têm também valor dinâmico, que pode diferir do perfil — ler o efetivo, não o arquivo.

| Área | O que é | Valor seguro (a confirmar) | Risco se errado | Como ler |
|---|---|---|---|---|
| Senha | `login/password_hash_algorithm`, `login/password_downwards_compatibility` | algoritmo iSSHA-512; compatibilidade = 0 | hashes antigos (BCODE/PASSCODE) quebráveis offline | parâmetro; tabela USR02 campos BCODE/PASSCODE vazios e CODVN = H |
| Senha | `login/fails_to_user_lock`, `login/failed_user_auto_unlock` | ≤ 5; auto-unlock = 0 | força bruta | parâmetro |
| Senha | `login/password_expiration_time`, `login/min_password_diff`, `login/password_history_size` | conforme política (ex.: 90/180 dias, ≥3, ≥5) | senha reutilizada | parâmetro |
| Logon | `login/disable_password_logon` / `login/password_logon_usergroup` | SSO com SNC e logon por senha restrito | phishing/credencial roubada | parâmetro |
| Logon | `login/disable_cpic` | 1 se não há usuários CPIC necessários | logon CPIC legado | parâmetro |
| Logon | `rdisp/gui_auto_logout` | ≤ 3600 s | sessão aberta abandonada | parâmetro |
| Logon | `login/disable_multi_gui_login` | 1 | compartilhamento de usuário | parâmetro |
| Usuários padrão | SAP*, DDIC, EARLYWATCH, TMSADM, SAPCPIC bloqueados/sem senha padrão; SAP* existente e bloqueado em todo mandante | — | acesso total com senha pública | RSUSR003; USR02 (UFLAG), ver se a senha é a padrão só pela RSUSR003 |
| Gateway | `gw/acl_mode` = 1; reginfo/secinfo próprios sem `*` amplo; `gw/sim_mode` = 0; `gw/reg_no_conn_info` com todos os bits recomendados (ex.: 255) | — | execução remota de comando de SO (10KBLAZE) | parâmetros; conteúdo dos arquivos via SMGW (não há tabela; ler o arquivo do DIR_DATA por função de arquivo é sensível — avaliar) |
| Gateway | `gw/monitor` = 1 (só local) ; `gw/rem_start` = DISABLED ou SSH_SHELL | — | administração remota do gateway | parâmetro |
| Message server | `ms/acl_info` apontando para ACL; `ms/admin_port` = 0 se não usado; `ms/monitor` = 0; `rdisp/msserv_internal` separado do externo | — | registro de servidor falso, sequestro de logon | parâmetros |
| RFC destinations | destinations com usuário e senha gravados; trusted RFC (SMT1) de sistemas de menor segurança para produção | sem senha de usuário de diálogo; trust só de igual/maior nível | movimento lateral DEV→PRD | RFCDES (RFCOPTIONS: usuário e indicador de senha), RFCSYSACL (trust), RFCTRUST |
| Trusted RFC | autorização S_RFCACL com `*` | nunca `*` em RFC_USER/RFC_SYSID | qualquer usuário do sistema confiável vira qualquer usuário aqui | AGR_1251 / UST12 |
| ICF/HTTP | serviços SICF ativos não usados; serviços públicos (/sap/public) com usuário de logon gravado | só o necessário ativo | superfície de ataque web | ICFSERVICE + ICFSERVLOC (ativo), ICFSECPASSWD/ICF com logon data |
| SNC | `snc/enable` = 1; `snc/data_protection/min` e `/max` = 3 (privacy); `snc/accept_insecure_gui` = U ou 0; `snc/accept_insecure_rfc` = 0 | — | senha em texto claro na rede (DIAG/RFC) | parâmetros |
| TLS | `ssl/ciphersuites`, `ssl/client_ciphersuites` com TLS 1.2+ (nota 510007) | sem SSLv3/TLS1.0 | interceptação | parâmetros; STRUST para certificados vencendo |
| ICM | `icm/HTTP/logging_0`, `icm/server_port_*` sem HTTP aberto, `is/HTTP/show_detailed_errors` = FALSE, `icm/HTTP/admin_*` restrito | — | vazamento de informação, admin web exposto | parâmetros |
| Clickjacking | Framing protection ativa (whitelist na tabela HTTP_WHITELIST, entry type 30; nota 2142551) | ativa com whitelist explícita | clickjacking em Fiori/WebGUI | tabela HTTP_WHITELIST |
| Security Audit Log | SAL ativo (estático e dinâmico), filtros: todos os eventos para SAP*, DDIC, usuários de emergência/firefighter; eventos críticos para todos; `rsau/integrity` = 1; `rsau/log_peer_address` = 1 | — | sem trilha de ataque/abuso | parâmetros + configuração RSAU_CONFIG (tabela de filtros, ex. RSAUFILT — confirmar nome no release) |
| Read Access Logging | RAL ativo para campos pessoais sensíveis (LGPD) | configurações SRALMANAGER ativas no PRD | sem prova de quem leu dado pessoal | tabelas de configuração do RAL (SRAL_*) — confirmar |
| Log de tabelas | `rec/client` = ALL ou o mandante produtivo | ≠ OFF | mudança de customizing sem rastro | parâmetro; transportes com log `r3trans` `recclient` |
| Change option | SE06 "não modificável" e SCC4 do mandante produtivo "sem alterações" e sem cross-client | não modificável | código/customizing alterado direto em PRD | FM `TR_SYS_PARAMS` (global); tabela T000 campos CCCORACTIV, CCNOCLIIND, CCCATEGORY |
| Debug/replace | S_DEVELOP com OBJTYPE=DEBUG e ACTVT=02 em PRD | ninguém (só firefighter) | alteração de valores em memória sem rastro de negócio | AGR_1251 / UST12 via SUIM RSUSR002 |
| Autorizações | SAP_ALL/SAP_NEW, S_DEVELOP em PRD, S_TABU_DIS/S_TABU_NAM `*`, S_RFC `*`, S_USER_GRP com ACTVT 01/02/05 em `*`, S_PROGRAM, S_BTCH_ADM, S_ADMI_FCD | só emergência | escalada de privilégio | UST04 (perfis), AGR_USERS + AGR_1251, UST12 |
| GUI scripting | `sapgui/user_scripting` = FALSE em PRD (ou restrito por `sapgui/user_scripting_per_user`) | FALSE | automação maliciosa/robô com credencial do usuário | parâmetro |
| UCON | cenário básico RFC ativo, fase Final (logging→evaluation→final) | ativo | todos os módulos RFC chamáveis remotamente | transação UCONCOCKPIT; tabelas UCON_* — confirmar |
| Virus scan | VSI configurada (VSCAN) e perfis de upload ativos | ativo | upload de arquivo malicioso | tabelas VSCANPROFILE/VSCANGROUP — confirmar |
| Comandos de SO | SM69 com comandos customizados perigosos; S_LOG_COM; SM49 | lista mínima, sem shell genérico | execução de SO pelo SAP | tabela SXPGCOSTAB |
| Diretórios | S_PATH/S_DATASET e a tabela SPTH (nota 177702) | caminhos restritos | directory traversal, leitura de arquivos do servidor | tabela SPTH |
| Start auth check | USOBAUTHINACTIVE vazio | nenhum check de início desligado | transação executada sem S_TCODE | tabela USOBAUTHINACTIVE |
| Scenario checks | SACF e SLDW ativos em modo produtivo | ativo | APIs críticas sem checagem nova | tabelas SACF_ALERT / SLDW — confirmar |
| HANA | SYSTEM desativado; política de senha; auditoria ativa; sem DATA ADMIN; criptografia de dados/log | — | banco acessível por fora do ABAP | views M_PASSWORD_POLICY, USERS, GRANTED_PRIVILEGES, AUDIT_POLICIES (via ADBC, se o usuário ABAP tiver leitura) |

- Como o app mora dentro do S/4, as leituras de tabela e parâmetro são diretas; o que exige cuidado é ler arquivos do sistema operacional (reginfo/secinfo) e o HANA (o usuário técnico do ABAP normalmente não lê views de privilégios de outros schemas). Esses dois podem virar "lido do snapshot do SMGW/DBACOCKPIT" ou "não coberto na v1".

### Gaps
- Valores exatos do Template v2.6 para cada parâmetro (ex.: `gw/reg_no_conn_info`, `login/password_hash_algorithm`, `ssl/ciphersuites`, filtros do SAL) — não confirmados; o Template está atrás do login.
- Nenhuma fonte lida para: ICF/SICF, clickjacking (HTTP_WHITELIST), RAL, `rec/client`, SE06/SCC4, scripting, VSI, SM49/SM69, S_PATH/SPTH, SNC/TLS, ICM, HANA. Tudo isso está acima como inferência técnica.
- O blog do Frank Buchholz/comunidade com as configurações recomendadas do SAL voltou 403 na leitura direta; só o resumo da busca foi usado.
- Nomes das tabelas de configuração de UCON, RAL, SACF e filtros do SAL variam por release e não foram conferidos.

## 3. O que as ferramentas gratuitas da SAP (EWA, SOS, CSA) já checam e o que deixam de fora; frequência

### Takeaway
O EWA cobre um núcleo pequeno (notas, usuários padrão, SAP*, senha, gateway/message server, sete autorizações críticas) com notas de semáforo e limites por contagem; o SOS aprofunda, mas é serviço pontual; o CSA coleta diariamente muitos stores, mas ainda está em piloto rumo ao fim de 2026 e, em 2025, não coletava HANA nem Java. Nenhum deles cobre bem a parte "gerencial" (postura explicada ao gestor) nem, pelo que se encontrou, RAL, ICF, clickjacking, VSI ou comandos de SO.

### Cited Findings
- EWA: seis áreas — notas de segurança, senhas padrão, SAP*, política de senha, gateway/message server, autorizações críticas — com nota geral igual à pior nota; os checks de gateway e message server têm nota máxima amarela — [stechies (EWA)](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- EWA não faz análise de segurança completa (resumo da busca, artigo de 2018) — [stechies](https://www.stechies.com/security-checks-sap-earlywatch-alert/)
- EWA Workspace acrescentou o check do Audit Log e exige autorização específica do S-user para ver o cartão de segurança — [SAP Community: EWA Workspace security alerts](https://groups.community.sap.com:443/t5/technology-blogs-by-sap/displaying-security-alerts-in-the-sap-earlywatch-alert-workspace/bc-p/13404076)
- No desenho da SAP, o EWA é a visão geral e o SOS o detalhe; ambos são insumo do baseline, e a automação contínua fica com ConfigVal/CSA/Focused Run — [SAP CSA 2025, slide 14](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- CSA: coleta diária; HANA e Java fora da coleta em abril/2025; validações pré-configuradas, alertas e notificações listados como entregas de 2025; transição do ConfigVal pronta "by End of 2026" e uso produtivo em 2027 — [SAP CSA 2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- O que o EWA e o SOS usam vira o conteúdo do Template (nota 863362 = capítulo de segurança do EWA) — [Onapsis](https://onapsis.com/?p=35581)
- O Template v2.6 tem controles de tecnologias que nem a Onapsis cobre (27 pontos) — indício de que nenhuma ferramenta cobre o baseline inteiro — [Onapsis](https://onapsis.com/?p=35581)

### Inferences
- **Frequência do EWA**: é semanal por padrão [inferência técnica — não achei fonte nesta pesquisa; a página oficial do EWA é https://support.sap.com/content/s4m/help/reporting/ewa.html, não lida].
- O vão do produto: (1) explicação gerencial (por quê, risco de negócio, LGPD) em vez de semáforo técnico; (2) áreas fora do EWA (RAL, SAL detalhado, ICF, clickjacking, UCON, VSI, SM69, SPTH, SCC4/SE06, scripting); (3) leitura em tempo real dentro do próprio S/4 sem Solution Manager/Cloud ALM; (4) histórico/deriva (o CSA tem "change history", o EWA só o retrato da semana).
- O app não deve competir com o CSA na coleta pura; pode até ler o mesmo modelo de "store" (nomes ABAP_INSTANCE_PAHI etc.) para facilitar a conversa com quem já usa o CSA.

### Gaps
- Não achei a lista oficial e atual de IDs de checks do EWA (só a descrição de 2018 e o Workspace); a nota 863362 não foi lida.
- Não achei descrição atual do escopo do SOS (o guia da SAP só retornou o sumário).
- Não confirmei a frequência padrão do EWA nem do SOS (o SOS é serviço sob demanda/Enterprise Support, sem fonte aqui).

## 4. Estatísticas de achados comuns (relatórios de fornecedores)

### Takeaway
Números de configuração específicos (ex.: "% de sistemas com gateway aberto") quase não existem publicamente; o que há são índices de maturidade (SecurityBridge CRIS: 30–40% de maturidade geral), estimativas antigas e contestadas (Onapsis/10KBLAZE: até 90% de 1 milhão de sistemas) e a contagem da CISA (~900 sistemas nos EUA expostos com gateway vulnerável em 2019).

### Cited Findings
- SecurityBridge Cybersecurity Resilience Index for SAP (CRIS), 03/04/2026: "most organizations begin with overall maturity scores between 30 and 40%"; domínios entre 58 e 77%; oito áreas de responsabilidade pontuadas de 0 a 100%; mais de 550 checks; base de "thousands of SAP production systems" anonimizados — [ERP Today: SAP security maturity benchmark (CRIS)](https://erp.today/sap-security-maturity-benchmark-cris-risk-gaps/)
- CISA (2019): com ACLs do gateway mal configuradas (ex.: `gw/acl_mode = 0`) usuários anônimos executam comandos de SO; ~900 sistemas nos EUA expostos à internet nessa condição; 1.181 SAP routers expostos à internet — [CISA AA19-122A](https://www.cisa.gov/news-events/cybersecurity-advisories/aa19-122a)
- Onapsis (2019, 10KBLAZE): até 90% de ~1 milhão de sistemas SAP de 50.000 empresas poderiam estar vulneráveis por má configuração; a SAP contestou, dizendo que os problemas tinham correção havia anos (resumo da busca) — [Security Affairs: 10KBLAZE](https://securityaffairs.com/84870/hacking/10kblaze-sap-exploits.html); [ITPro: 50,000 SAP customers vulnerable due to misconfiguration](https://www.itpro.com/security/33564/50000-sap-customers-are-currently-vulnerable-to-hacks-due-to-software)
- SAPinsider/Onapsis 2025: mais de 92% das organizações consideram os dados do SAP críticos ou muito importantes; acompanhar notas e patches de segurança é o maior desafio (35%) — [Onapsis: New Report Reveals Top Cybersecurity Threats and Challenges to SAP Systems in 2025](https://onapsis.com/blog/new-report-reveals-top-cybersecurity-threats-and-challenges-to-sap-systems-in-2025/)
- SAPinsider: 92% consideram o SAP de missão crítica, mas só 34% têm postura de cibersegurança madura (resumo da busca; URL exata do artigo não confirmada) — [SAPinsider: Cybersecurity Threats and Challenges to SAP Systems 2025](https://sapinsider.org/research-reports/cybersecurity-threats-and-challenges-to-sap-systems-2025)
- RISE with SAP 2025: 55% dos pares não cumprem plenamente as obrigações de segurança, atribuído à deriva de conformidade (resumo da busca) — [SAPinsider: Securing RISE with SAP 2025](https://sapinsider.org/benchmark-report-securing-rise-with-sap-in-2025)
- Layer Seven cita estudo Ponemon: 65% dos clientes SAP sofreram violação de segurança nos sistemas SAP em 2015–16 (resumo da busca) — [Mastering SAP: Protecting SAP Systems from Cyber Attack (Layer Seven)](https://masteringsap.com/wp-content/uploads/2022/12/Protecting-SAP-Systems-from-Cyber-Attack-1.pdf)
- Existe edição 2026 do benchmark SAPinsider de ameaças (julho/2026), não lida — [SAPinsider 2026 PDF](https://sapinsider.org/wp-content/uploads/2026/07/0726-SAPinsider-Benchmark-Research-Report-Cybersecurity-Threats-and-Challenges.pdf)

### Inferences
- O número mais útil para vender a ideia ao gestor é o do CRIS (maturidade inicial 30–40% mesmo em quem priorizou segurança): mostra que a configuração padrão do mercado fica longe do baseline. As estatísticas de 2019 (CISA/Onapsis) servem para explicar o **mecanismo** do risco do gateway, não como retrato atual.
- O formato "Compliance %" + contagem por severidade (usado pelo CSA e pelo CRIS) é o padrão que o gestor já vai reconhecer.

### Gaps
- Não achei estatística pública e atual de "% de sistemas com gateway aberto", "% com SAL desligado" ou "% com usuários padrão ativos"; nem da SecurityBridge, nem da Layer Seven, nem da Onapsis.
- O relatório CRIS completo e o benchmark SAPinsider 2026 não foram lidos (só o resumo).
- Não achei números de Protect4S nem da pesquisa legada da ERPScan nesta rodada.

# Catálogo funcional da suíte SAP GRC e sucessores em nuvem (o que o produto FAZ para o usuário)

Notas de pesquisa de 25/11/2026. Fontes primárias (help.sap.com, SAP Learning, sap.com) quando acessíveis. As páginas do SAP Community, da página de produto do Joule e do SAP Connect Innovation Guide devolveram HTTP 403 ao fetch: os achados delas vêm de trechos de busca ou de quem as cita, e isso vai marcado. Muitas fontes são de consultorias concorrentes (Pathlock, ToggleNow, TechBrainz), e isso também vai marcado.

---

## 1. SAP Access Control 12 (ARA, ARM, BRM, EAM, UAR, controles mitigadores): o que cada função faz

### Takeaway
O Access Control é um ciclo fechado: um **rule set** (riscos → funções → ações/permissões) alimenta a **análise de risco**, que roda dentro do **pedido de acesso** (ARM), do **desenho de papel** (BRM), do **acesso de emergência** (EAM) e das **revisões periódicas** (UAR/SoD review). O risco que não se remove é aceito com um **controle mitigador** que tem dono, monitor e validade. Tudo passa pelo mesmo motor de workflow (MSMP) e deixa trilha de auditoria.

### Cited Findings

**1.1 Access Risk Analysis (ARA): rule set, riscos, funções, ações/permissões**
- Problema: achar conflitos de segregação de funções (SoD) e acessos críticos em sistemas SAP e não SAP, com rule sets e catálogos de risco pré-definidos e customizáveis — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Os riscos são de três tipos: **conflito SoD**, **ação crítica** e **permissão crítica** — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/); [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- Objetos: o **rule set** é o contêiner de regras sobre quais transações podem ou não ser dadas a usuários. As regras se aplicam a usuários, papéis, perfis e posições de HR — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- **Função** = tarefa de negócio que agrupa as transações (ex.: manter pedido de compra = ME21N, ME22N) e os objetos/valores de autorização exigidos. Uma função pode estar em vários riscos — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- **Ação** = a transação dentro da função. **Permissão** = objeto de autorização + valores (ex.: SU01 só é crítica com S_USER_GRP e ACTVT 01/02/05/06) — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- Um risco dispara quando cada função dele tem ao menos uma ação com a permissão. O SoD tem duas ou mais funções. A ação crítica e a permissão crítica têm uma função só, e a de permissão crítica não leva transação — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- **Geração de regras**: as combinações (2 funções × 2 transações = 4 regras) só valem depois do job GRAC_GENERATE_RULES. Sem ele, a mudança no rule set não entra na análise — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- **Regras organizacionais** filtram falsos positivos por organização. Exemplo: FB60 na empresa 1000 e FK02 na 2000 não é conflito real. Custam desempenho e devem ser ligadas só onde precisa — [SAP Press](https://blog.sap-press.com/rulesets-in-sap-access-control)
- Rule sets customizados são criados para transações Z e para contextos que o rule set global não cobre — [Scribd/ARA doc](https://www.scribd.com/document/740591794/ARA-doc) (fonte informal)
- Tabelas: GRACFUNC/GRACFUNCACT (funções), GRACSODRISK (riscos), GRACMITUSER/GRACMITROLE (mitigações). RISKTYPE 1/2/3 = SoD/ação crítica/permissão crítica — [Aglea](https://www.aglea.com/en/blog/sap-grc-access-control-tables)
- Escopo da análise: usuário, papel, grupo de usuários, processo de negócio ou ID de risco. Modos: tempo real (dentro do pedido), sob demanda, ad hoc ou batch offline — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Nível de análise: ação ou permissão. Formatos de relatório: **Summary**, **Detail** e **Management Summary** — [Aglea](https://www.aglea.com/en/blog/how-to-perform-a-risk-analysis-with-grc-access-control); [SAP Help (HR objects ARA)](https://help.sap.com/docs/SAP_ACCESS_CONTROL/5cae1bc9a72348389e91183714220e30/bf8deb4fa7b94a59e10000000a445394.html)
- **Simulação (what-if)**: simula o efeito de uma mudança de papel ou de uma concessão antes de entrar em produção — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Remediação: remover ou ajustar o acesso conflitante, ou aplicar um controle mitigador do catálogo quando o risco é necessário ao negócio. Usuários: administradores e donos de risco. Relatórios: dashboards gráficos de risco e relatório por usuário, atualizados por jobs de background — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- A manutenção fica na área "Access Rule Maintenance" (criar, editar e apagar rule sets, funções e riscos). A carga em massa usa utilitários de download/upload ainda vigentes — [resultado de busca: SAP Help GRC AC10](https://help.sap.com/saphelp_grcac10/helpdata/en/1d/74ac8d367b4948a7aa0cff4cc06667/content.htm); [KBA 2898400](https://userapps.support.sap.com/sap/support/knowledge/en/2898400) (citado pelo resumo da busca, não lido por inteiro)

**1.2 Access Request Management (ARM)**
- Problema: automatizar o ciclo do acesso (pedido → aprovação → provisionamento → desprovisionamento), com a análise de risco embutida que mostra o conflito SoD ao aprovador antes da concessão — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Autoatendimento: o usuário pede para si ou para outro pelo portal, e o workflow começa sozinho — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Workflow **MSMP (multi-stage, multi-path)**: roteia pelos aprovadores e também serve à manutenção de risco, papel, função e mitigação e às certificações — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Auto-provisionamento depois da aprovação final, inclusive a criação do usuário no IdM. Papéis: solicitante, dono do papel, gestor, compliance officer — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- O controle mitigador pode ser atribuído ao usuário no próprio pedido, antes do provisionamento — [Inprosec](https://www.inprosec.com/en/mitigating-controls-in-sap-grc/)

**1.3 Business Role Management (BRM)**
- Ciclo de vida do papel de negócio (ex.: "Accounts Payable Clerk"): definir em termos de negócio, manter autorizações, analisar risco, aprovar, gerar o papel técnico e gerir casos de teste — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Otimização: análise de redundância e excesso de acesso (menor privilégio). Revisões periódicas: **Role Reaffirmation** (o papel ainda é necessário?) e **Role Certification** (o desenho ainda está certo?) — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Trilha de auditoria de mudanças, aprovações e resultados de risco por papel. Papéis: dono do papel e aprovador de conteúdo. Relatórios: change log e violações de risco por papel — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- O controle mitigador atribuído a um papel na promoção para produção vale para todos os usuários do papel — [Inprosec](https://www.inprosec.com/en/mitigating-controls-in-sap-grc/)

**1.4 Emergency Access Management (EAM / Firefighter)**
- Problema: acesso privilegiado temporário em emergência, com **Firefighter IDs**. O dono (FF owner) aprova, o usuário faz o check-out do ID e abre a sessão no sistema-alvo. Hoje cobre também o banco HANA — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Toda ação na sessão é registrada e vai ao **FF controller** para revisão. Há notificação configurável para ação sensível — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- **Reason codes**: o administrador os cria em Super User Maintenance e os associa a sistemas. Ao abrir a sessão, o firefighter escolhe um reason code e descreve a atividade esperada — [blogs.sap.com 2019](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/)
- O controller recebe o log por **workflow**, por **e-mail** ou só por **log display**. Com workflow, o item cai na caixa dele (workflow SAP_GRAC_FIREFIGHT_LOG_REPORT), e o log é gerado **por sessão**, o que importa ao auditor — [blogs.sap.com 2019](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/)
- Limitação conhecida: sessão sem transação gera log sem t-code, que o controller não consegue revisar. KBAs de falhas: reason code ausente no logon pad ([KBA 2801398](https://userapps.support.sap.com/sap/support/knowledge/en/2801398)) e workflow de revisão que não dispara ([KBA 1839990](https://userapps.support.sap.com/sap/support/knowledge/en/1839990)) — [blogs.sap.com 2019](https://blogs.sap.com/2019/06/26/sap-grc-access-control-10.x-firefighter-id-controller-log-report-review-workflow/)
- Relatórios: uso do acesso de emergência, log de transações, análise de risco — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/); SAP Learning tem a lição "Monitoring the Emergency Access Session" — [SAP Learning](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/monitoring-the-emergency-access-session_ed466dd1-8d00-4989-aa3d-331e8bfbebe5)

**1.5 User Access Review (UAR), SoD Review e certificações**
- **UAR**: workflow MSMP em que gestores ou donos de papel certificam o acesso atribuído. Marcar para remoção dispara o desprovisionamento — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- **SoD Review**: gestores ou donos de risco certificam conflitos SoD e de ação crítica, com a decisão (manter/remover) automatizada e documentada — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- **Role Reaffirmation** e **Role Certification** são por notificação, não por workflow. A certificação dispara na data definida no papel — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Saída: registros de revisão e certificação como evidência de auditoria. O UAR também confere se os controles mitigadores seguem funcionando — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)

**1.6 Controles mitigadores**
- Campos: ID, nome, descrição. Escopo: organização, processo e subprocesso. Abas: Owners (dono que revisa periodicamente), Access Risk (riscos mitigados), Reports, Attachments/Links. No Process Control se somam Regulation, automação (automático/semi/manual), nível de evidência e propósito (preventivo/detectivo) — [Inprosec](https://www.inprosec.com/en/mitigating-controls-in-sap-grc/)
- Regra: risco não se mitiga sem controle ligado. O usuário ou papel mitigado sai da análise só para aqueles riscos — [Inprosec](https://www.inprosec.com/en/mitigating-controls-in-sap-grc/)
- Validade: campos **Valid From/Valid To** na atribuição — [SAP Help GRC 5.3](https://help.sap.com/saphelp_grcac53/helpdata/en/32/3ad99f988540faac67c8aac0eeb9a0/content.htm). O Valid From da atribuição tem de caber na validade do controle — [KBA 1934019](https://userapps.support.sap.com/sap/support/knowledge/en/1934019) (citado no resumo de busca)
- O relatório GRAC_EXPIRE_MITIGATION_CONTROL aponta controles perto de vencer (a partir do SP24) — [GRC with Raghu (Substack)](https://grcwithraghu.substack.com/p/sap-grc-access-control-beyond-mitigation) (fonte informal)
- O monitoramento gera alerta quando o controle exigido não é executado — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)
- Controles criados no Process Control podem ser usados no Access Control — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/)

### Inferences
- O vocabulário que o comprador de governança reconhece é: **risco (SoD / ação crítica / permissão crítica) → função → ação/permissão → regra**, **mitigação com dono, monitor e validade**, **pedido com análise de risco**, **firefighter com reason code e revisão do log**, **campanha de revisão**. Um "AI Governance for SAP" pode reaproveitar esse vocabulário e tratar o **agente de IA como mais uma identidade**: o agente tem papéis, cai na ARA, pede acesso, pode precisar de "firefighter" (elevação temporária com motivo), e seu log de sessão vai a um controller.
- O que pesa no ARA é o processo de geração de regras e o rule set; um produto novo pode esconder isso (o motor gera as regras sozinho a cada mudança).

### Gaps
- Não consegui ler a documentação oficial atual (help.sap.com 12.0 SP3x) de EAM: o modelo centralizado vs. descentralizado, o FF ID vs. FF role e os jobs de sincronização de log não foram confirmados em fonte.
- Os campos de "monitor" e de "approver" do controle mitigador e o job de alerta de frequência ("control monitor não executou o relatório no prazo") apareceram só em resumos de threads da comunidade (archive.sap.com) que não consegui abrir. Ficam como indício, não como fato.
- Sem fonte primária para os dashboards padrão do AC 12 (Risk Violations, Mitigation, Alerts) por nome de tela.

---

## 2. SAP Process Control: biblioteca de controles, CCM, testes, avaliações, políticas, sign-off, issues

### Takeaway
O Process Control é o **sistema de registro de controles internos**: uma hierarquia (regulação → objetivos/riscos → processo/subprocesso → controle → organização) em que **um mesmo controle atende várias regulações**. Ele testa os controles de dois jeitos, pelo **monitoramento contínuo (CCM)**, com regras de negócio sobre dados SAP, e por **testes e avaliações manuais** agendados no **Planner**. Toda falha vira **issue → plano de remediação → validação**, e o período fecha com **sign-off**, que congela os dados.

### Cited Findings
- **Biblioteca/dados mestres**: os controles ficam sob subprocessos numa hierarquia de processos, ligados a regulações, objetivos de controle e riscos. Um catálogo comum faz **um resultado de teste valer para várias regulações**. Quase todo dado mestre tem data de vigência — [Compact (KPMG), 2018](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- A hierarquia de organização é a mesma no Access Control e no Risk Management (em geral empresas por país) — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- Ordem de cadastro recomendada: regulações → objetivos e riscos → processos e controles → organizações — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- Regulações citadas como alvo: SOX, FCPA/UK Bribery Act, controles de TI, HIPAA, PCI DSS e GDPR. Um modelo único liga políticas, riscos, controles e processos — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/)
- **CCM (monitoramento contínuo de controles)**: a sequência é definir **data sources**, definir **business rules** sobre eles, atribuir as regras aos controles e agendar — [SAP Admin Guide 12.0 SP25 (PDF)](https://help.sap.com/doc/d83af7d22baa49829e464111338e9c12/12.0.25/en-US/loio60d658f576b6452eb0f943c04b354018_en.pdf) (via resumo de busca)
- Data sources: tabelas SAP, queries e relatórios, BI queries, conectores de terceiros e programas Z. As business rules aplicam filtros e critérios de deficiência para achar exceções — [SAP Admin Guide](https://help.sap.com/doc/d83af7d22baa49829e464111338e9c12/12.0.25/en-US/loio60d658f576b6452eb0f943c04b354018_en.pdf); [Tutorialspoint](https://www.tutorialspoint.com/sap_grc/sap_grc_data_sources_and_business_rules.htm)
- Tipos de teste automático: relatórios ABAP, **configurable controls** (checagem de campo vazio, de valor e de change log) e calculation views HANA. SAP via RFC, não SAP via conector ou arquivo — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- O agendador garante que o refresh do data source termine antes da regra rodar — [TechBrainz](https://techbrainz.com/blog/sap-grc-pc-ccm-guide) (fonte secundária)
- Exemplos de regra CCM: lançamento irrestrito em conta contábil, fatura ou fornecedor duplicado, mudança de dado mestre — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/)
- **Testes manuais**: o test plan define passos, tamanho da amostra e método de amostragem. O testador aprova ou reprova cada passo e dá o resultado geral. O **Manual Control Performance** reparte dono e evidência entre vários executores — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- **Avaliações por questionário**: as perguntas moram numa **Question Library** central. O administrador cria a atividade no **Planner** (ex.: "Perform Control Design", "Perform Self-Assessment"), escolhe o modelo e o gerente de controle interno ativa — [SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments)
- **Control Design Assessment**: o dono avalia o desenho como Adequate, Deficient ou Significantly Deficient, com revisão opcional. **Self-assessment**: o dono avalia a efetividade operacional antes do teste formal — [SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments)
- Fluxo: Planejar → Executar (Work Inbox) → Revisar (opcional) → Issue → Plano de remediação (opcional) → Fechamento. **Quem é dono da remediação não pode fechar o issue** (segregação embutida). Há validações e reavaliação opcionais — [SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments)
- Avaliação reprovada obriga a abrir issue, que dispara o workflow de remediação. Os issues ficam num repositório central com trilha de mudança de campo — [SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments); [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- Os questionários aceitam escala, Sim/Não/NA, opção customizada e texto livre, com comentário obrigatório e revisão pulada conforme a nota — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- **Disclosure survey**: avaliação em três níveis (organização, subprocesso, controle), planejada no Planner (período, datas, modelos). Vai online pela inbox ou offline em PDF por e-mail, com revisão em workflow — [SAPinsider](https://sapinsider.org/enhance-the-compliance-process-and-regulatory-reporting-in-your-organization-with-disclosure-survey/)
- **Análise de deficiência** (preparação do sign-off): classifica deficiências de "deficiency" até "material weakness" por tipo, impacto e probabilidade, e agrega por níveis definidos no customizing — [SAP Help (Deficiency Analysis)](https://help.sap.com/doc/e2b9d153e8b34208e10000000a174cb4/1503%20SP%206/en-US/57b9d153e8b34208e10000000a174cb4.html)
- **Sign-off**: no período definido pela regulação, o planner abre o sign-off, que **trava os dados** do período passado, e eles ficam só para auditoria. No dia a dia a conformidade se acompanha por dashboards — [SAP Help (PC Application Overview)](https://help.sap.com/docs/SUPPORT_CONTENT/grc/3362386397.html)
- O sign-off é a confirmação digital de donos, gestores e executivos de que os controles sob eles funcionam, com resultado consolidado em dashboard — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/)
- **Gestão de políticas**: criação → revisão → aprovação → distribuição (a grupos ou papéis) → atualização periódica → aposentadoria, com aceite (acknowledgment) — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/). As políticas são dado mestre central e por organização — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- **Relatórios e dashboards**: log de auditoria de dado mestre, relatórios de controle automático para o auditor, relatórios de avaliação e teste, o **planner monitor** de tarefas abertas, dashboards de entrada e side panel — [Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/). Dashboards por papel e **heatmaps** de status de controle — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/)
- Issues: dashboards de abertos, vencidos e resolvidos, com escalonamento e ações corretivas e preventivas — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/)

### Inferences
- Para um produto de IA dentro do S/4, o padrão "**data source → business rule → controle → agenda → exceção → issue → remediação → sign-off**" é o esqueleto mais familiar ao auditor. Uma "regra de negócio" pode ser uma consulta sobre o log de ações dos agentes (ex.: o agente lançou fatura acima de X sem aprovação humana).
- "Um controle, várias regulações" é o argumento comercial certo para LGPD + SOX + EU AI Act + ISO 42001: mapear cada controle de agente a vários artigos.
- A regra "o dono da remediação não fecha o próprio issue" é SoD aplicada ao processo de compliance. Vale copiar.

### Gaps
- Não achei fonte primária sobre a **hierarquia de sub-certificação** do sign-off (quem assina primeiro, como sobe).
- "Ad hoc issues" (o issue aberto fora de avaliação) não foram descritos em nenhuma fonte lida.
- Detalhes do aceite de política (attestation) e do "policy quiz" não confirmados em fonte primária.

---

## 3. SAP Risk Management: registro de riscos, KRIs, avaliação, heatmap, respostas, eventos de perda

### Takeaway
O Risk Management é o **registro corporativo de riscos** ligado às mesmas organizações e atividades do GRC. Cada risco tem drivers, impactos, avaliação (probabilidade × impacto, qualitativa ou quantitativa) e respostas. Os **KRIs** são consultas automáticas em sistemas SAP e não SAP que avisam antes do evento. O **heatmap** é a tela símbolo, e o banco de **incidentes/perdas** fecha o ciclo.

### Cited Findings
- Os riscos ficam documentados de forma central e mapeados a organizações, objetivos, atividades, drivers, impactos e respostas — [SAP Learning (KRIs)](https://learning.sap.com/courses/exploring-the-capabilities-of-sap-risk-management/identifying-key-risk-indicators-kris-)
- **KRI**: medida que olha para a frente e estima a probabilidade de um risco. Pode ser quantitativa (ex.: rotatividade) ou qualitativa. "A KRI is not a standalone metric": tem de estar ligado a um risco por um driver (causa), com níveis de gatilho e critérios de escalonamento — [SAP Learning (KRIs)](https://learning.sap.com/courses/exploring-the-capabilities-of-sap-risk-management/identifying-key-risk-indicators-kris-)
- Fontes de KRI: ERP Financials, SCM, HCM e não SAP (ex.: Commodity XL). Cada KRI tem dono de dado. Os candidatos são ranqueados pela força da ligação ao driver — [SAP Learning (KRIs)](https://learning.sap.com/courses/exploring-the-capabilities-of-sap-risk-management/identifying-key-risk-indicators-kris-)
- Monitoramento "near real-time" de KRIs implementados como consultas automáticas em sistemas SAP e não SAP. Respostas aplicadas conforme a estratégia, e o acompanhamento da efetividade delas — [SAP Risk Management (sap.com)](https://www.sap.com/products/financial-management/risk-management.html)
- **Heatmap**: matriz impacto × probabilidade com os riscos avaliados por organização, atividade e categoria. **Avaliação quantitativa**: perda mínima, máxima e média, com média ponderada, e perda esperada = perda × probabilidade. **Incidentes e perdas** num banco próprio — resumo de busca sobre [SAP Learning (Reports)](https://learning.sap.com/courses/exploring-the-capabilities-of-sap-risk-management/analyzing-reports-for-sap-risk-management) e [SAPinsider (workflow-driven risk analysis)](https://sapinsider.org/conduct-a-workflow-driven-risk-analysis-across-your-enterprise-and-tune-it-to-your-business-needs) (as frases não foram conferidas linha a linha em cada página)
- No GRC 2026: mais apps Fiori, um framework unificado de notificação, workflows de avaliação multi-etapa e multi-caminho, conteúdo pré-entregue alinhado ao **NIST**, e o Joule gerando KRIs (com data source e script sugeridos) — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)

### Inferences
- O conceito de KRI traduz-se bem para agentes: "% de ações de agente sem aprovação humana", "taxa de recusa por autorização", "volume de dados pessoais lidos por agente/dia", cada um ligado a um risco e com faixas de gatilho.
- O heatmap é a tela que o comprador espera ver na abertura do produto.

### Gaps
- Não achei a documentação 12.0 do Risk Management por objeto (risk template, risk driver, response, opportunity, loss event) em fonte primária acessível. O [KBA 3308220](https://userapps.support.sap.com/sap/support/knowledge/en/3308220) só trouxe palavras-chave.

---

## 4. SAP Audit Management: plano, auditoria, papéis de trabalho, achados, follow-up

### Takeaway
O Audit Management segue o ciclo da auditoria interna em apps Fiori por papel: **plano de auditoria → preparação (work program) → execução com papéis de trabalho → achados → planos de ação → acompanhamento até o fechamento**. O auditado vê só "My Findings".

### Cited Findings
- **Plano de auditoria**: título, período, esforço estimado e orçamento. Ao plano se atribuem riscos, dimensões, auditable items e auditorias — resumo de busca sobre [SAP Learning (Creating an Audit)](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/explaining-audit)
- **Preparação**: apps Prepare Audits (líder da auditoria), Approve Audit Preparation (gerente), My Work Packages (parceiros/auditores externos) e Review Work Packages — [SAP Learning (Work Program)](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/building-audit-work-program-preparation)
- **Papéis de trabalho**: pastas por fase (planejamento, preparação, execução, relatório), com notas, versões, referências cruzadas e edição online de alguns tipos — [SAP Learning (Working Papers)](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/using-working-paper-management)
- **Achados e planos de ação**: na execução, o auditor cria o papel de trabalho, depois o achado e depois o plano de ação — [SAP Learning (Working Papers)](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/using-working-paper-management)
- **Follow-up**: "Track Open Findings" (gerente, líder ou auditor fecha o achado), "My Findings" (o auditado acompanha o que é dele), "Display Historical Findings" (fechados e obsoletos), "Track Open Action Plans" — [SAP Learning (Processing Open Findings)](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/processing-open-findings); [Manual do usuário (Scribd)](https://www.scribd.com/document/442933367/User-Manual-SAP-AM-pdf)
- No GRC 2026: visão de cobertura de auditoria em Fiori com analytics embutido, app Fiori de **Detection Runs** (substitui a UI antiga), "My Audit Tasks" no SAP Workflow, questionários com mais tipos de pergunta e pontuação, e o **Joule resumindo o relatório de auditoria** a partir de papéis de trabalho e achados — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)

### Inferences
- "My Findings" para o auditado e "Track Open Findings" para o auditor é um par de telas simples que dá para copiar: o dono de um agente vê só os achados do agente dele.

### Gaps
- A versão das telas descritas no SAP Learning não está clara (on-premise 1.3 x versão em nuvem).

---

## 5. SAP Enterprise Threat Detection (ETD): padrões, alertas, investigações, forensic lab

### Takeaway
O ETD é o **SIEM do SAP**: junta e normaliza logs (Security Audit Log, gateway, change docs, HANA), roda **padrões de ataque** prontos e criados sem código, gera **alertas** priorizados por risco, que viram **investigações**, e oferece o **Forensic Lab** para a caça exploratória. A pseudonimização do usuário só se desfaz com autorização especial.

### Cited Findings
- Categorias de padrão: escalada de privilégio em ABAP/HANA, chamada de sistema não produtivo para produtivo, download de dado em volume ou frequência anormal (ETD 1.0 SP01, 2015) — [blogs.sap.com 2015](https://blogs.sap.com/2015/05/06/attack-detection-patterns-of-sap-enterprise-threat-detection/)
- Os padrões pré-definidos vieram do guia de auditoria de ERP da DSAG e do Anomaly Detection Lab da SAP. Ficam agrupados em **workspaces**. Exemplos: força bruta no logon, login suspeito, debug não autorizado. Os logs passam pelo HANA Smart Data Streaming para o HANA, onde estão o forensic lab, os padrões e a "log learning" — resumo de busca sobre [SAP Learning (Introducing ETD)](https://learning.sap.com/courses/exploring-the-fundamentals-of-sap-system-security/introducing-sap-enterprise-threat-detection) (a página deu 404 no fetch direto)
- Alertas priorizados por risco, padrões de detecção criados sem código, investigações de ataque e publicação dos alertas para processos externos (SIEM/SOC). Pseudonimização do usuário, desfeita com autorização especial diante de evidência de ataque. Forensics, threat hunting e detecção de anomalia — [SAP ETD (sap.com)](https://www.sap.com/products/financial-management/enterprise-threat-detection.html)

### Inferences
- Para os agentes, o modelo de ETD (padrão → alerta → investigação) é o mesmo do "agente fazendo algo anômalo" (download em massa, chamada fora do horário, escalada). A pseudonimização com quebra autorizada é um recurso que o DPO da LGPD valoriza.

### Gaps
- Não achei documentação atual do Forensic Lab (telas, gráficos, filtros) nem a lista atual de padrões ou a edição em nuvem do ETD.

---

## 6. SAP Cloud Identity Access Governance (IAG)

### Takeaway
O IAG é o Access Control "como serviço" para nuvem e híbrido, com cinco serviços: **Access Analysis, Role Design, Access Request, Access Certification e Privileged Access Management**. Traz **pontuação** de compliance e de uso efetivo do acesso e ML no desenho de papéis e na detecção de anomalias.

### Cited Findings
- Cinco serviços: Access Analysis, Role Design, Access Request, Access Certification, Privileged Access Management — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9)
- **Access Analysis**: SoD e acesso crítico on-prem e nuvem, pontuação de risco, políticas configuráveis e pré-definidas, monitoramento e teste de controle, relatórios de auditoria. Apps: **Access Analysis Overview** e o dashboard **User Access Analysis**, com o **Access Compliance score** (riscos não mitigados) e o **Access Effectiveness score** (uso real do acesso concedido) — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9)
- **Role Design**: o resultado de risco aparece dentro do papel, com ML no desenho bottom-up, reconciliação entre plataformas e checagem contra política — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9). O botão **Simulate** no app Role Design Inbox mostra o impacto de risco antes de ativar o papel — [SecurityBridge](https://securitybridge.com/blog/sap-cloud-identity-access-governance-iag-an-introduction/)
- **Access Request**: formulário de autoatendimento com orientação, busca e filtros, workflow auditável, provisionamento e desprovisionamento — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9)
- **Access Certification**: campanhas, revisões periódicas automáticas, certificação de papéis simples, compostos e de negócio, perfis e grupos SuccessFactors, e visão do progresso da revisão — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9)
- **PAM**: pedido de emergência pelo próprio usuário, aprovação e revisão, contas privilegiadas em NetWeaver on-prem, elevação temporária, rastreio de sessão com revisão em workflow e **anomalia por ML** — [SAP Learning (IAG)](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/describing-sap-cloud-identity-access-governance_e5f6b576-b011-4443-a613-d4c7175a74e9)
- Avaliação do analista: o IAG é forte em análise, desenho de papel, pedido e certificação básica. Faltam a gravação ou monitoramento completo de sessão no PAM e os recursos avançados de revisão baseada em risco — [KuppingerCole](https://www.kuppingercole.com/research/ev80418/sap-cloud-identity-access-governance)
- O IAG é para as aplicações em nuvem e o GRC 2026 para os sistemas ABAP. A única integração nativa de nuvem do GRC é o SuccessFactors, e o resto exige IAG — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)

### Inferences
- Os dois scores do IAG (**Compliance** = risco não mitigado; **Effectiveness** = acesso usado ÷ concedido) são métricas simples e prontas para o painel de agentes: "o agente usa 12% do que pode" é o argumento de menor privilégio.

### Gaps
- A página do SAP Learning "Describing SAP Identity and Access Governance" teria itens marcados como "planned" (segundo o resumo de busca), mas não confirmei quais.

---

## 7. SAP Business Integrity Screening (BIS): fraude e exceções

### Takeaway
O BIS detecta transações e parceiros suspeitos com **métodos de detecção** (regras AMDP/CDS ou modelos preditivos) combinados em **estratégias** com pesos e limiar. Roda em **massa** (detectivo) ou **online** (preventivo, por exemplo bloqueando o pagamento no F110). Os **alertas** vão a uma bancada de investigação, e as estratégias se calibram por **simulação (what-if)** sobre dados históricos.

### Cited Findings
- Cenários: prevenção de fraude, com bloqueio de pagamento suspeito no Payment Run (F110/F111) antes de ir ao banco; **sanctioned party screening** (OFAC, listas da UE, PEP, mídia adversa); triagem de parceiros e transações com fuzzy matching no HANA — [SAP Learning (BIS)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/exploring-capabilities-and-processes-of-sap-bis-solution)
- Métodos **determinísticos** (top-down, AMDP/CDS; o conteúdo padrão da SAP é desse tipo; o HRF está deprecado) ou **preditivos** (bottom-up, supervisionados ou não) — [SAP Learning (BIS)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/exploring-capabilities-and-processes-of-sap-bis-solution)
- Cada método é independente e reutilizável. A estratégia **soma as pontuações**, e acima do limiar cria um **alert item**. Um delta threshold reabre alerta fechado — [SAP Learning (Detection Methods)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/explaining-detection-methods-)
- Detecção em massa por job (FRA_MASS_DET_PP / programa FRA_MASS_DETECTION_PP) ou ad hoc pela própria estratégia. A online é um web service síncrono — [SAP Learning (Executing Detection Strategies)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/executing-detection-strategies-)
- Calibração: muda limiar, pesos e parâmetros e compara as estratégias. Salvar a simulação cria uma nova versão inativa. O "What-If Analysis" sobre dados produtivos reduz falso positivo antes do go-live — [SAP Learning (Executing)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/executing-detection-strategies-); [SAP Learning (BIS)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/exploring-capabilities-and-processes-of-sap-bis-solution)
- Alertas: rating de risco vindo da estratégia, status (Not started, In process, Completed), **investigation reason**, **alert category** (tipo de fraude) e **alert groups** (distribuição do trabalho) — [SAP Learning (Investigation)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/performing-investigation-of-issues-)
- Investigação colaborativa, resolução em um clique para alerta simples, task lists por modelo com workflow e atribuição automática. App **Investigation Overview** com os KPIs **tempo médio de tratamento do alerta** e **eficiência de cada estratégia** — [SAP Learning (BIS)](https://learning.sap.com/courses/exploring-sap-business-integrity-screening/exploring-capabilities-and-processes-of-sap-bis-solution)
- Problema conhecido: lock de alert item com mais de uma tarefa paralela na detecção em massa — [KBA 3168968](https://userapps.support.sap.com/sap/support/knowledge/en/3168968) (via resumo de busca)

### Inferences
- "Método com pontuação + estratégia com limiar + simulação antes de ativar + KPI de falso positivo" é o modelo certo para **detecção de comportamento anômalo de agente**. A detecção **online preventiva** (bloquear antes de executar) é o equivalente direto a uma "porta" que barra a ação do agente.

### Gaps
- Não confirmei os nomes atuais dos apps Fiori de alerta (fora o Investigation Overview).

---

## 8. Privacidade: Information Retrieval Framework, ILM (bloqueio e eliminação), Data Privacy Integration, UI Masking/Logging

### Takeaway
A privacidade no SAP se faz com três peças: o **IRF**, que monta o relatório "que dados pessoais temos sobre o titular e para quê", o **ILM**, que bloqueia o dado cuja finalidade acabou mas ainda tem retenção legal e depois o elimina, e o **UI Masking/Logging**, que mascara campos e registra quem viu dado sensível. Na nuvem, o **Data Privacy Integration** consulta os dados pessoais em todas as aplicações e liga cada dado a uma finalidade.

### Cited Findings
- Bloqueio x eliminação: o dado cuja finalidade acabou é eliminado. Se houver retenção, é **bloqueado** até a eliminação final e fica visível só a quem tem autorização especial (S_IRM_BL_M) — [blogs.sap.com 2018 (GDPR com ILM)](https://blogs.sap.com/2018/05/22/comply-with-gdpr-requirement-using-sap-information-lifecycle-management/); [SAP Press (deletar com ILM)](https://blog.sap-press.com/how-to-delete-data-with-sap-ilm)
- Pré-requisitos: business functions ILM e ILM_BLOCKING (SFW5), objeto de arquivamento com ILM, política de retenção viva — [KBA 2924336](https://userapps.support.sap.com/sap/support/knowledge/en/2924336) (via resumo de busca)
- O direito de acesso é o direito do titular de saber se e por que seus dados são tratados, mais a portabilidade — [SAP User Group webinar (ILM e privacidade, 2023)](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/231214_data_pivacy_and_protection_with_sap_information_lifecycle_management.pdf)
- No IRF, cada conjunto de dado pessoal se liga a uma finalidade e a uma categoria de dado. O titular pede, e o sistema devolve um **relatório de informação** — [Patente SAP 11972018](https://patents.justia.com/patent/11972018)
- **SAP Data Privacy Integration**: consulta dado pessoal em todas as aplicações assinantes e estabelece a legitimidade ao associar o dado a **finalidades de negócio** configuradas — [SAP DPI (sap.com)](https://www.sap.com/latinamerica/products/technology-platform/data-privacy-integration.html)
- **UI Masking** no GRC 2026: framework de política mais flexível, OData V4, ativação automática nos temas SAP, bloqueio estendido de WebDynpro, multilíngue, **alerta quando um campo sensível é acessado**, pseudonimização do usuário no UI log. **UI Logging**: pseudonimização, configuração central e alertas de acesso a dado sensível — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)

### Inferences
- Para a LGPD, o produto de agentes precisa de um "IRF dos agentes": quais dados pessoais cada agente leu e para qual finalidade, e do **alerta de campo sensível acessado** do UI Logging, aplicado às chamadas OData e RFC do agente.

### Gaps
- Não achei fonte primária com as telas e transações do IRF (relatório do titular, finalidades, categorias). O nome "DPRM" não foi confirmado.

---

## 9. SAP Cloud ALM: Configuration & Security Analysis (CSA)

### Takeaway
O CSA é o **monitor de configuração segura**: guarda as recomendações de segurança como **políticas**, coleta a configuração dos sistemas por API e mostra a conformidade no Cloud ALM ou num dashboard externo (template do SAC, API OData). É o sucessor do Configuration Validation e do Focused Run CSA, com baselines de centenas de checagens e as políticas de patch day.

### Cited Findings
- Três passos: documentar as recomendações, coletar dados por API e visualizar a conformidade na UI do Cloud ALM. Trata de dado estático (configuração) — [SAP Learning (Cloud ALM CSA)](https://learning.sap.com/courses/operating-with-sap-cloud-alm/configuration-and-security-analysis)
- Visualização no próprio app ou em ferramenta externa, com template do SAP Analytics Cloud — [blogs.sap.com (SAC template)](https://blogs.sap.com/t5/technology-blogs-by-sap/sap-security-configuration-dashboard-using-sap-analytics-cloud-template/ba-p/13588591)
- A API OData de analytics do CSA serve a dashboards e relatórios próprios, com o filtro ElementStatus=CURRENT para comparar a configuração atual com as recomendações — [SAP Community (CSA OData API)](https://community.sap.com/t5/technology-blog-posts-by-sap/sap-cloud-alm-odata-analytics-api-for-configuration-and-security-analysis/ba-p/13899406) (via resumo de busca, a página deu 403)
- O status de implementação de SAP Notes é validado e reportado pelo CSA padrão. System Assistant e Application Vulnerability Report podem mandar resultados ao Cloud ALM — [SAP User Group deck 2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/250320_future_next_steps_sap_cloud_alm_security.pdf)
- No Focused Run (predecessor on-prem): **Baseline Policies (250+ checks)**, políticas de patch day e políticas customizadas — resumo de busca de uma apresentação SAP; candidata: [SAP User Group deck 2022](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220519_minimize_attack_surface_of_hybrid_sap_s4hana_landscapes.pdf) (atribuição exata não confirmada)
- Há um agente SAP de "ALM Patch Day Policy Creation" — [sap.com (ALM Patch Day Policy Creation Agent)](https://www.sap.com/latinamerica/products/technology-platform/alm-patch-day-policy-creation-agent.html) (só a existência, não li o conteúdo)

### Inferences
- "Política = lista de checagens de configuração com o estado esperado, e a tela de conformidade por sistema" é o modelo para a parte de "governar o ambiente" (parâmetros de perfil, RFC, ICF, SAL ligado) do produto.

### Gaps
- Não achei descrição atual de como se escreve uma política customizada dentro do Cloud ALM.

---

## 10. Roadmap 2026: GRC on HANA (GRC 2026), Joule, Governance Assistant, Access Governance and Security Assistant

### Takeaway
O **SAP GRC 2026** ("SAP GRC for HANA 1.0") é a **mesma suíte ABAP, só HANA**, com Fiori novo, Task Center e as primeiras funções de Joule. Não é um produto novo nem o fim do GRC. Sobre ele, a SAP anunciou na Connect de out/2026 os **Joule Assistants** de governança: o **Governance Assistant** (planejado para o 4º tri de 2026, controles, compliance e risco, com um agente de teste de controle interno) e o **Access Governance and Security Assistant** (planejado para o 1º tri de 2027, acesso de **identidades humanas e de IA**). Há ainda um **AI Governance Assistant** (EU AI Act), anunciado na TechEd 2026. Até o 1º tri de 2027 não há ferramenta SAP GA que governe o acesso dos agentes.

### Cited Findings
- O GRC 2026 é re-versionamento e modernização técnica do 12.0, não substituto. Junta AC, PC, RM, Audit Management, BIS, UI Masking e UI Logging numa plataforma co-hospedada só em HANA, ainda ABAP (as customizações migram), on-prem, private cloud ou híbrido. O cliente HANA migra como um upgrade de support pack, e exige HANA Foundation 2025 ou mais novo — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)
- Datas **em conflito**: ramp-up no 2º tri de 2026 e release geral no 4º tri — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq); GA planejada para o 3º tri de 2026, com shipment restrito no Early Adoption Care — resumo de busca sobre [SAP Community (GRC for HANA 1.0 guide)](https://community.sap.com/t5/technology-blog-posts-by-members/sap-grc-for-hana-1-0-sap-grc-2026-useful-guide-of-next-gen-grc/ba-p/14311177); ramp-up em ago/2026 e shipment geral em out/2026 — resumo de busca sobre [SmartGRC](https://smartgrc.eu/blog/sap-grc-end-of-life-migration-playbook-2026-2031/)
- Manutenção **em conflito**: o mainstream do 12.0 acaba em 31/12/2027 — [TechBrainz](https://techbrainz.com/blog/sap-access-control-end-of-maintenance); o mainstream "garantido até 2040" e um prazo de migração reportadamente estendido além de 2027 — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq). A SAP afirma que o GRC "NOT end-of-life" — resumo de busca sobre [SAP Community (What's next for AC 12.0)](https://community.sap.com/t5/technology-blog-posts-by-members/what-s-next-for-sap-access-control-12-0/ba-p/14171491)
- **Access Control 2026**: Analytical List Pages e Overview Pages em Fiori, atribuição de papel em massa, reconciliação e discrepância contra os sistemas de backend, pedido e aprovação no **SAP Task Center**, risco no SuccessFactors com checagem da população-alvo, integração com Cloud Identity Services e **Microsoft Entra ID**, e **recomendação do Joule** em revisões e pedidos — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq). Também o "Role Mining 2.0", LDAP e um UX em Fiori 2.0 ou Fiori 3 (as fontes divergem) — resumo de busca sobre [TechBrainz (AC for HANA)](https://techbrainz.com/blog/sap-grc-ac-for-hana-complete-guide) e [SAP Community guide](https://community.sap.com/t5/technology-blog-posts-by-members/sap-grc-for-hana-1-0-sap-grc-2026-useful-guide-of-next-gen-grc/ba-p/14311177)
- **Process Control 2026**: apps Fiori **My Compliance Tasks** e **Manual Control Performance**, conectividade por Integration Suite (inclusive nuvem), o **Joule gerando data sources e regras**, e integração com **Regulatory Insights** (sugerir controles, gap analysis, cobertura) — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)
- Gerais: analytics mais rápido em HANA, coleta automática de evidência, primeiros recursos de IA (recomendação de revisão, anomalia) "que vão amadurecer". A primeira release deve ser conservadora — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)
- **Access Governance and Security Assistant**: "will help coordinate access to onboarding, role design, privileged access management and continuous compliance monitoring across human and AI identities". GA planejada para o **1º tri de 2027**. O Governance Assistant e o International Trade Assistant estão para o **4º tri de 2026** — resumo de busca sobre [SAP Connect 2026 Innovation News Guide](https://www.sap.com/topics/events/connect/innovation-news-guide-2026) (o fetch deu 403)
- Promessa: os assistentes "extend existing identity and GRC controls to AI directly, so agents cannot exceed defined limits or act beyond the authorizations provided by the employee who initiated the request" — resumo de busca sobre [SAP Connect 2026 Innovation News Guide](https://www.sap.com/topics/events/connect/innovation-news-guide-2026)
- **Governance Assistant**: IA agêntica para controle, compliance e risco, com monitoramento contínuo de controles e governança de compliance de terceiros, e um **Internal Control Compliance Agent** que automatiza o teste de efetividade de controle. Correlaciona comportamento entre sistemas ligando os GRC existentes e mostrando sinais de risco e controle — resumo de busca sobre [SAP AI Assistant for GRC](https://www.sap.com/use-cases/joule-assistant/grc-ai) e o Connect Guide (ambos deram 403 no fetch)
- Leitura crítica: os agentes Autonomous Suite saem a partir de out/2026, e a ferramenta de governança de acesso deles só no 1º tri de 2027. Até lá, o direito efetivo do agente é igual aos papéis do usuário, muitas vezes largos demais, e usado em velocidade de máquina. Ficam perguntas abertas: de quem é a autorização quando o agente age por evento? O SoD cobre a sessão inteira do agente? Como o agente aparece nas revisões de acesso? A trilha dá para reproduzir passo a passo? Cita também o AI Agent Hub no SAP LeanIX e a ISO/IEC 42001 — [DEV Community (ayraix)](https://dev.to/ayraix/sap-agents-are-arriving-the-tool-that-governs-their-access-comes-later-1a4p) (análise de terceiro, não SAP)
- **AI Governance Assistant** (TechEd 2026): ajuda no EU AI Act e a manter as aplicações de IA dentro de guardrails, ao lado do Joule Assistant e do SAP AI Agent Hub — [EuropaWire (TechEd 2026)](https://news.europawire.eu/sap-expands-enterprise-ai-agent-development-and-governance-at-teched-2026-reveals-new-tabular-models-and-space-deployment/eu-press-release/2026/10/27/13/57/08/184635/); ver também [SAP News (TechEd 2026)](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/) (não lido por inteiro). Uma fonte diz que ele entra em Early Adopter Care em nov/2026 (resumo de busca, fonte não identificada)

### Inferences
- A janela competitiva é concreta: **até o 1º tri de 2027** a SAP não tem GA para governar o acesso de agentes, e o que ela anunciou é um **assistente sobre o GRC existente** (exige ter o GRC/IAG). Um produto instalado no S/4 sem pré-requisito de GRC atende quem não tem GRC (o médio porte). Mas ele vai competir com a narrativa "a SAP já faz isso" a partir de 2027, então convém mapear cada função nossa ao vocabulário dela (identidade de IA, autorização herdada do solicitante, monitoramento contínuo de compliance).
- A frase "agents cannot exceed... the authorizations provided by the employee who initiated the request" define a regra padrão que o mercado vai esperar: **o agente opera dentro do cruzamento entre o papel dele e o do humano que o acionou**.

### Gaps
- Não consegui abrir as páginas da SAP (Connect Guide, GRC AI, Joule Assistants, SAP Community): as citações vêm de trechos de busca. Também não confirmei a GA do Governance Assistant, a relação entre o "Governance Assistant" e o "AI Governance Assistant", nem os pré-requisitos de licença.
- A lista oficial de mudanças do GRC 2026 (help.sap.com, Nota 3326989 citada por terceiros) não foi lida.

---

## 11. O que usuários e consultores reclamam (para um produto mais simples)

### Takeaway
As reclamações se repetem: **complexidade e custo de implementação**, **rule set que gera ruído (falsos positivos) e exige manutenção contínua**, **integração difícil e paga com não SAP**, **dashboards fracos para a diretoria**, **excesso de e-mail e de workflow**, **uso indevido do firefighter** e **controles "de fachada"**. As notas agregadas ainda são boas (Gartner 4,4/5): o produto é respeitado, mas pesado.

### Cited Findings
- Gartner Peer Insights: SAP Access Control com 4,4 estrelas em 83 avaliações, uma avaliação crítica (3,0, jul/2022) e nota melhor que rivais em facilidade de integrar e implantar — resumo de busca sobre [Gartner (IGA, SAP)](https://www.gartner.com/reviews/market/identity-governance-administration/vendor/sap) e [Gartner (alternatives)](https://www.gartner.com/reviews/product/sap-access-control/alternatives) (o texto das críticas fica atrás de login)
- G2: complexidade na configuração inicial, e "initial implementation takes some extra effort and integration with other applications is not so easy" — resumo de busca sobre [G2](https://www.g2.com/products/sap-access-control/reviews) (o fetch deu 403)
- Gartner (GRC Solutions): custo alto para organização menor, customização limitada, integração difícil com não SAP — resumo de busca sobre [Gartner GRC Solutions](https://www.gartner.com/reviews/product/grc-solutions)
- PeerSpot (dez/2020, 7/10): integra bem com SAP. "It would be good if there is an easy way to integrate SAP Access Control with other non-SAP systems". "you have to purchase plugins for it to work with other non-SAP systems" — [PeerSpot](https://www.peerspot.com/product_reviews/sap-access-control-review-124962-by-reviewer1444647)
- Ruído do rule set: "Without regular tuning of risk engines, businesses may waste valuable time on low-impact alerts". Projetos começam sem estratégia de desenho de papel. Controles mitigadores usados como "placeholder" dão falsa segurança. "Overuse of firefighter IDs can also trigger audit red flags". "Overengineering GRC systems obscures actual risk posture" — [SAPinsider (resumo de blog da ToggleNow)](https://sapinsider.org/map/sap-grc-implementations-hidden-challenges-that-undermine-roi) (visão de fornecedor)
- Sem otimização, a ARA dá falsos positivos e falsos negativos. A primeira checagem é a consistência entre Function-Action e Function-Permission — [ISACA 2021](https://www.isaca.org/resources/news-and-trends/newsletters/atisaca/2021/volume-31/five-easy-technical-tips-for-an-optimized-sap-grc-ara-report)
- A análise de risco não considera a validade dos papéis (papel vencido vira falso positivo), e usuário bloqueado ou expirado pode não mostrar violação — [blogs.sap.com 2015 (lessons learnt)](https://blogs.sap.com/2015/08/01/grc-risk-analysis-functionality-lessons-learnt/) (via resumo de busca)
- Estar na versão mais nova do GRC não garante rule set e mitigações corretos para o negócio — [SAPinsider (modernize rule set)](https://sapinsider.org/event-presentations/how-to-modernize-your-sap-access-control-rule-set-and-mitigating-control-library/)
- Atualizações do rule set da SAP não chegam às versões fora de manutenção — resumo de busca sobre uma KBA SAP (provável [KBA 2898400](https://userapps.support.sap.com/sap/support/knowledge/en/2898400), atribuição não confirmada)
- Process Control: os dashboards padrão não bastam para a alta gestão e não herdam as autorizações. Configurable controls olham só um instante. Achar duplicidade é difícil. Configurar e manter dá muito trabalho (um test plan por controle, e-mail). Excesso de notificação faz o usuário filtrar ou apagar. Apagar ou redirecionar workflow danifica a evidência — [Compact (2018)](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)
- Process Control: o "highly modular", que exige licenças extras para cenários avançados (SoD em tempo real do AC, mapa de risco do RM), conector ou middleware para não SAP, e o monitoramento em tempo real pesado (por isso o agendado) — [Pathlock PC](https://pathlock.com/blog/grc/sap-grc-process-control/) (concorrente)
- Plug-in GRCPINW obrigatório em cada sistema NetWeaver conectado, e Ariba/Concur exigem IAG ou conectores BTP — [Pathlock](https://pathlock.com/blog/sap-grc/sap-access-control/) (concorrente)
- Implementação (plano antigo de fornecedor): cerca de 100 dias, com uns 26 de configuração do Compliance Calibrator (atual ARA) e uns 20 do Access Enforcer (atual ARM) — resumo de busca sobre [whitepaper no SlideShare](https://pt.slideshare.net/AnywhereGondodzaSAPG/sap-grcaccesscontrolsolution-72664836) (antigo, não é benchmark atual)
- IAG: falta gravação completa de sessão no PAM e revisão avançada baseada em risco — [KuppingerCole](https://www.kuppingercole.com/research/ev80418/sap-cloud-identity-access-governance)
- GRC 2026: clientes fora de HANA pagam a migração para HANA, e a primeira release terá poucas melhorias — [Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)

### Inferences
- O que um produto novo pode simplificar, ligado a cada queixa:
  1. **Rule set**: entregar o conteúdo pronto e versionado, gerar as regras sozinho a cada mudança (sem o job de geração) e mostrar a taxa de falso positivo por risco.
  2. **Implementação**: instalar por transporte no próprio S/4, sem plug-in em cada sistema e sem servidor GRC separado.
  3. **Dashboards**: uma tela de diretoria (heatmap + scores Compliance/Effectiveness + tendência) já pronta, respeitando as autorizações.
  4. **Notificação**: resumo diário em vez de um e-mail por item.
  5. **Firefighter**: elevação com motivo, prazo curto e revisão obrigatória, com métrica de "uso de emergência por mês" para mostrar o abuso.
  6. **Controle de fachada**: o controle mitigador só vale com evidência de execução (o monitor rodou), e senão vira alerta.

### Gaps
- Não consegui o texto integral das críticas no Gartner e no G2 (bloqueio de login/403). Não há custo atual de licença nem duração média de projeto de GRC 12/2026 em fonte confiável.
- Não achei avaliações independentes do GRC 2026 em uso: ele acabou de sair e não há feedback de usuário publicado.

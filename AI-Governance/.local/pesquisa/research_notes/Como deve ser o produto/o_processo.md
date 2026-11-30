# O processo de governar a IA (e a segurança da IA) na empresa, de ponta a ponta — para o AI Governance for SAP

Notas de pesquisa, 26/11/2026. Regra do dono: menos complexidade, não menos valor; não virar um GRC novo.
Convenção: cada fato tem a fonte em link; o que é dedução minha está em "Inferências" ou marcado **[inferência]**; o que vem do meu conhecimento do texto e não foi relido nesta sessão está marcado **[não verificado nesta sessão]**.

## 1. Os processos de referência, cada um como um ciclo simples

### Takeaway
As cinco referências convergem para o mesmo ciclo curto: **inventariar → classificar o risco → controlar (acesso, supervisão humana) → monitorar com log → tratar incidente → revisar periodicamente → aposentar**. A ISO 42001 exige que isso vire um sistema de gestão com evidência documentada (PDCA); o NIST e a OWASP/Five Eyes dizem o que olhar; o AI Act (deployer) diz o mínimo legal da operação.

### Cited Findings

**ISO/IEC 42001 (sistema de gestão de IA, estrutura Annex SL como ISO 27001/9001)**
- Segue a estrutura de alto nível Annex SL; as cláusulas 4 a 10 são os requisitos obrigatórios para a certificação; a cláusula 8 (Operação) é a parte que mais diferencia a IA — [Splunk](https://www.splunk.com/en_us/blog/learn/iso-42001.html); [Bastion](https://bastion.tech/learn/iso42001/requirements)
- Ciclo por cláusula: 4 contexto e escopo; 5 liderança e política de IA, papéis atribuídos; 6.1.2 processo de avaliação de risco de IA, 6.1.3 tratamento de risco, 6.2 objetivos; 7 recursos, competência, conscientização, comunicação, informação documentada; 8.2 avaliação de risco "em intervalos planejados ou após mudanças significativas", 8.3 executar o plano de tratamento, 8.4 avaliação de impacto do sistema de IA sobre pessoas e sociedade; 9.1 monitorar e medir, 9.2 auditoria interna em intervalos planejados, 9.3 análise crítica pela direção em intervalos planejados; 10 melhoria contínua e ação corretiva — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- A avaliação de impacto aparece em dois lugares no sumário oficial (6.1.4 no planejamento e 8.4 na operação); as fontes secundárias divergem sobre onde ela "mora" — [Advisera](https://advisera.com/articles/iso-42001-clauses-requirements/); [sumário ISO/IEC 42001 (VDE)](https://www.vde-verlag.de/iec-normen/preview-pdf/info_isoiec42001{ed1.0}en.pdf)
- Informação documentada obrigatória (o que o auditor pede para ver): escopo (4.3), política de IA (5.2), processo e resultados da avaliação de risco (6.1.2), tratamento de risco (6.1.3), objetivos (6.2), Declaração de Aplicabilidade (Anexo A), avaliação de impacto (8.4), resultados do monitoramento (9.1), programa e resultados da auditoria interna (9.2), resultados da análise crítica (9.3), não conformidades e ações corretivas (10.2) — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- O Anexo A tem 38 controles em 9 objetivos **[não verificado nesta sessão; conhecimento do texto]** — [Splunk](https://www.splunk.com/en_us/blog/learn/iso-42001.html)

**NIST AI RMF 1.0 e o Playbook**
- Quatro funções: Govern (transversal, "infundida" nas outras três), Map, Measure, Manage — [NIST AI RMF Core](https://airc.nist.gov/airmf-resources/airmf/5-sec-core/)
- O Playbook traz ações sugeridas por subcategoria; é voluntário, "nem checklist nem conjunto de passos a seguir por inteiro"; a empresa pega "tantas ou tão poucas" sugestões quanto se apliquem — [NIST AI RMF Playbook](https://airc.nist.gov/airmf-resources/playbook); [NIST](https://www.nist.gov/itl/ai-risk-management-framework/ai-rmf-playbook)
- O AI RMF 1.0 está em revisão e o Playbook será atualizado depois — [NIST Playbook](https://airc.nist.gov/airmf-resources/playbook)
- Categorias: Govern 1–6, Map 1–5, Measure 1–4, Manage 1–4 **[não verificado nesta sessão; conhecimento do documento]** — [NIST AI 100-1](https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.100-1.pdf)

**EU AI Act — deveres do deployer (art. 26), como processo**
- §1 usar conforme as instruções do fornecedor; §2 atribuir supervisão humana a pessoas com competência, treino e autoridade; §4 dados de entrada relevantes e representativos (quando o deployer os controla); §5 monitorar a operação, informar o fornecedor, reportar riscos e incidentes graves ao fornecedor e à autoridade de fiscalização, e suspender o uso quando há risco; §6 guardar os logs gerados automaticamente que estão sob seu controle por no mínimo seis meses; §7 informar trabalhadores e seus representantes antes do uso no trabalho; §9 usar a informação do fornecedor no DPIA do GDPR; §11 informar as pessoas sujeitas a decisões de sistemas do Anexo III; §12 cooperar com as autoridades — [AI Act Service Desk, art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26)
- O Digital Omnibus sobre IA foi aprovado (Parlamento 16/06/2026, Conselho 29/06/2026) e adiou as obrigações dos sistemas de alto risco do Anexo III de 02/08/2026 para **02/12/2027**, e as do Anexo I para 02/08/2028 — [Orrick, jul/2026](https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes); [Gibson Dunn](https://www.gibsondunn.com/eu-ai-act-omnibus-agreement-postponed-high-risk-deadlines-and-other-key-changes/); [Loyens & Loeff](https://www.loyensloeff.com/insights/news--events/news/eu-ai-act-key-amendments-adopted-under-digital-omnibus-package/)
- Fontes divergem um pouco nas datas de adoção e vigência (uma diz adoção 08/07/2026 e vigência 27/07/2026) — [Freshfields](https://www.freshfields.com/en/our-thinking/blogs/technology-quotient/eu-ai-act-unpacked-34-the-final-digital-omnibus-on-ai-key-amendments-to-the-a-102nber); [Cuatrecasas](https://www.cuatrecasas.com/en/global/intellectual-property/art/council-eu-approves-digital-omnibus-ai)
- Empresas "small mid-cap" (menos de 750 empregados, faturamento até €150 mi) ganham simplificações tipo PME: modelos de documentação e gestão de qualidade proporcional — [Orrick](https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes)
- Incidente grave: relato em até 15 dias (prazos menores, 2 e 10 dias, para casos graves específicos) **[não verificado nesta sessão; conhecimento do texto]** — [art. 73](https://artificialintelligenceact.eu/article/73/)
- Já há quem aponte as lacunas de evidência típicas de deployers PME — [IAPP](https://iapp.org/news/a/eu-ai-act-deployer-evidence-gaps-smes-will-miss-before-2-aug-2026)

**OWASP — Top 10 for Agentic Applications 2026**
- Primeira lista de riscos de agentes, revisada por mais de 100 pesquisadores: ASI01 sequestro de objetivo, ASI02 uso indevido de ferramentas, ASI03 abuso de identidade e privilégio, ASI04 cadeia de suprimento, ASI05 execução de código inesperada, ASI06 envenenamento de memória/contexto, ASI07 comunicação insegura entre agentes, ASI08 falhas em cascata, ASI09 exploração da confiança humano-agente, ASI10 agentes "rogue" — [OWASP GenAI](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications/); [Auth0](https://auth0.com/blog/owasp-top-10-agentic-applications-lessons/)
- Princípio central: **least agency** — dar ao agente só a autonomia mínima para tarefas seguras e delimitadas; "least agency sem observabilidade é redução de risco às cegas" — [HUMAN Security](https://www.humansecurity.com/learn/blog/owasp-top-10-agentic-applications/); [TechRepublic](https://www.techrepublic.com/article/news-owasp-ai-agent-risk-list/)

**CISA/NSA + Five Eyes**
- "Careful Adoption of Agentic AI Services" (01/05/2026), terceira peça da série depois de "Guidelines for Secure AI System Development" (2023) e "Deploying AI Systems Securely" (2024) — [Crowell](https://www.crowell.com/en/insights/client-alerts/american-and-allied-cyber-agencies-issue-first-joint-guidance-on-securing-agentic-ai); [CyberScoop](https://cyberscoop.com/cisa-nsa-five-eyes-guidance-secure-deployment-ai-agents/)
- Cinco categorias de risco: privilégio, desenho e configuração, comportamento, estrutura, responsabilização (accountability) — [CSA Labs](https://labs.cloudsecurityalliance.org/research/csa-research-note-cisa-agentic-ai-guidance)
- Controles de alto impacto já no deployment; na operação, monitoramento e auditoria amplos, inclusive dos processos internos do agente e não só entradas e saídas — [Crowell](https://www.crowell.com/en/insights/client-alerts/american-and-allied-cyber-agencies-issue-first-joint-guidance-on-securing-agentic-ai); [Mayer Brown](https://www.mayerbrown.com/en/insights/publications/2026/06/multi-agency-guidance-on-securing-agentic-ai-systems)
- O próprio guia reconhece que os métodos de avaliação de segurança de agentes ainda estão evoluindo — [Forrester](https://www.forrester.com/blogs/five-eyes-cybersecurity-agencies-careful-agentic-ai-adoption-guidance-operationalized-by-aegis/)

**Brasil (LGPD e o que vem)**
- PL 2338/2023 aprovado no Senado e remetido à Câmara em 17/03/2025; comissão especial na Câmara; em 28/05/2026 o presidente da Câmara disse que votaria "ainda este ano" — [Congresso Nacional](https://www.congressonacional.leg.br/materias/materias-bicamerais/-/ver/pl-2338-2023); [Money Times](https://www.moneytimes.com.br/camara-vai-votar-a-ia-diz-motta-expectativa-e-apresentar-o-relatorio-no-dia-9-de-junho-gaep/)
- ANPD: tomada de subsídios sobre IA e revisão de decisões automatizadas (art. 20 da LGPD) com 124 contribuições; sem consenso sobre revisão humana obrigatória para toda decisão automatizada; revisão humana destacada para alto risco (crédito, emprego) — [Convergência Digital](https://convergenciadigital.com.br/governo/anpd-avanca-na-regulacao-de-decisoes-automatizadas-por-ia/); [Lefosse](https://lefosse.com/noticias/alerta/inteligencia-artificial-anpd-publica-nota-tecnica-sobre-decisoes-automatizadas/)
- IA virou eixo prioritário das 75 fiscalizações da ANPD em 2026–2027 — [Teletime](https://teletime.com.br/23/01/2026/anpd-define-75-fiscalizacoes-para-bienio-2026-2027-confira-prioridades/)

### Inferências
- **[inferência]** Os cinco viram um ciclo só, com sete passos: (1) inventário com dono, (2) classificação de risco e avaliação de impacto, (3) acesso mínimo e supervisão humana definida, (4) monitoramento com log retido, (5) incidente (suspender, avisar, corrigir), (6) revisão periódica (que alimenta auditoria interna e análise crítica da ISO), (7) aposentar. A ISO acrescenta só a "casca" de gestão: escopo, política, papéis, objetivos, auditoria interna, análise crítica, ação corretiva.
- **[inferência]** Para o deployer no SAP (quem usa Joule, agentes de terceiros, RPA/LLM chamando BAPI/OData), o AI Act pesa pouco fora do alto risco (RH, crédito) e só a partir de 12/2027; o que conta já em 2026 é a ISO 42001 (por exigência de clientes/auditores) e a LGPD (ANPD fiscalizando IA).

### Gaps
- Não reli o texto oficial da ISO 42001 (pago): número exato de controles do Anexo A e a redação de 6.1.4 x 8.4.
- Não confirmei o estado final do art. 4 (letramento em IA) após o Omnibus; a Orrick não cobre o ponto.
- Situação do PL 2338 depois de jun/2026 não encontrada; regulamento final do art. 20 pela ANPD não encontrado.
- Não acessei o documento primário da CISA (só análises de escritórios e da CSA).

## 2. Como os melhores produtos transformam isso num processo leve, com valor rápido

### Takeaway
O padrão vencedor é **conectar → descobrir sozinho → testar sozinho → mostrar o que falta como recomendação acionável → humano só aprova o que muda risco**. Vanta (testes contínuos), Purview (recomendação com política de um clique, em simulação), Credo (triagem que separa o baixo risco para um trilho leve), ServiceNow (playbooks que coordenam, mas "não aprovam") e SAP AI Agent Hub (descoberta + verificação que segura o agente em "pendente").

### Cited Findings
- **Vanta:** cada teste é uma checagem 24/7 de uma configuração (ex.: MFA ligado) que gera evidência "pronta para auditoria" quando passa; quanto mais integrações, mais testes automáticos — [Vanta Help](https://help.vanta.com/en/articles/11346110-maximizing-your-vanta-roi-with-integrations)
- Vanta: a ordem das integrações importa; pular as prioritárias significa "semanas fazendo à mão o que o Vanta poderia fazer" — [Vanta Help, integration journey](https://help.vanta.com/en/articles/15878233-integration-journey-what-to-connect-first-in-vanta)
- Vanta promete prontidão "em semanas" (caso ShipBob: SOC 2 + ISO 27001 em 2,5 semanas, estudo do próprio fornecedor); o G2 registra tempo médio de implementação de 2 meses — [Vanta](https://www.vanta.com/products/automated-compliance); [G2](https://www.g2.com/products/vanta/reviews)
- **Microsoft Purview DSPM for AI:** cada recomendação traz uma política pré-configurada de um clique ou passos guiados; políticas DLP criadas dali começam em **modo simulação** (registra, não bloqueia); recomendação tem três estados: Não iniciada, Descartada, Concluída; esperar 24h para ver dados — [Microsoft Learn](https://learn.microsoft.com/en-us/purview/dspm-for-ai); [Microsoft Learn, recomendações](https://learn.microsoft.com/en-us/training/modules/purview-identify-mitigate-ai-risks/dspm-ai-recommendations)
- **ServiceNow AI Control Tower:** sete etapas — demanda (intake), avaliar, construir e testar, revisão pré-deployment, monitorar, valor, aposentar; o sistema descobre o inventário por integrações, os playbooks atribuem tarefas e mostram prontidão, mas "playbooks don't approve deployment"; humanos decidem classificação de risco, aprovar/bloquear deploy, reavaliar, manter/expandir/aposentar — [ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html)
- ServiceNow: aposentadoria começa com pedido de offboarding do dono do ativo; aprovado, o ativo vai ao estágio de offboarding e o playbook gera as tarefas — [ServiceNow Docs, offboarding](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/N90Ay24bltwiYNBJLIXClQ)
- Segurança, jurídico, privacidade e dados contribuem nas avaliações mas "não são donos" das decisões do ciclo — [ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html)
- **Credo AI:** registro de casos de uso como fonte única; intake de "baixo esforço"; triagem para que o baixo risco "passe por um processo leve" e o alto risco receba atenção; status "Intake" ou "Governance" — [Credo AI blog](https://www.credo.ai/blog/what-are-ai-use-cases-and-4-reasons-why-you-need-an-ai-registry-now); [Credo AI knowledge](https://knowledge.credo.ai/april-2024)
- Credo AI GAIA (assistente): rascunha descrição e metadados a partir de documentos, sugere respostas do questionário com o raciocínio, recomenda cenários de risco e controles; o revisor aprova, edita ou rejeita — [Credo AI](https://www.credo.ai/blog/announcing-general-availability-of-govern-ai-assistant-gaia-credo-ais-ai-governance-agent)
- **SAP AI Agent Hub (LeanIX):** etapas Define, Verify, Enforce, Monitor, Optimize; automático: descoberta de agentes SAP, de terceiros, locais, servidores MCP e LLMs; fichas padronizadas (identidade, dono, capacidades, stack, status de governança); identidade do agente criada no SAP Cloud Identity Services ao registrar; pedidos passam pelo SAP Agent Gateway com políticas de acesso; telemetria ao SAP Cloud ALM — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- SAP AI Agent Hub: verificação antes da produção (classificação de risco, credencial, escopo de permissão, testes funcionais e de resiliência); quem não passa fica "pendente até ser liberado"; aposentar revoga credenciais, desliga integrações, transfere a posse e preserva o registro de auditoria — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- O Agent Hub descobre automaticamente ativos de SAP, Microsoft, Google, AWS, Databricks e ServiceNow; agentes fora disso entram pela AI Agent API; é camada de visibilidade e governança, não executa nem orquestra agentes — [SAP (DK)](https://www.sap.com/denmark/products/artificial-intelligence/ai-agent-hub.html); [SAP Community](https://community.sap.com/t5/technology-blog-posts-by-sap/recap-sap-teched-2025-discover-manage-and-control-all-your-ai-agents/ba-p/14268291)
- Pesquisa LeanIX 2026: 98% já usam ou planejam agentes; menos da metade tem visibilidade de um inventário — [SAP News, ago/2026](https://news.sap.com/2026/08/agent-sprawl-why-ai-governance-is-now-board-level-issue/)

### Inferências
- **[inferência]** O conjunto mínimo de passos que os cinco produtos têm em comum: (1) conectar a fonte, (2) inventário descoberto sozinho, (3) teste/checagem contínua que vira evidência, (4) lista de recomendações com estado, (5) um portão humano só para entrar em produção ou para risco alto, (6) aposentar com revogação automática.
- **[inferência]** O truque de valor rápido é o "modo simulação" do Purview e o "pendente" do Agent Hub: o produto liga o controle observando antes de bloquear, e o humano decide com dado na mão, não no escuro.
- **[inferência]** Para o AI Governance for SAP, o Agent Hub é concorrente e vizinho: ele governa o agente no BTP/gateway; o espaço livre é o que acontece *dentro* do S/4 (usuário técnico, RFC/OData, SAL/logs, autorização), que o Agent Hub não diz cobrir.

### Gaps
- Não achei números independentes de tempo até valor para Credo AI, ServiceNow AICT ou Agent Hub.
- Drata e o Microsoft Secure Score (relação com DSPM for AI) não foram pesquisados a fundo.
- Página da comunidade SAP deu 403; detalhes vieram do Architecture Center e da página de produto.

## 3. O ciclo de vida de um agente e o ciclo de vida de um achado

### Takeaway
Agente: **pedir/descobrir → registrar com dono → acesso mínimo → monitorar → revisar periodicamente → incidente → aposentar**. Achado: **detectar → triar → agir → provar**. Quase tudo pode ser padrão automático; o humano entra em quatro pontos: aceitar o dono, liberar para produção (só risco alto), decidir no incidente, e confirmar a revisão periódica por exceção.

### Cited Findings
- Descoberta e criação da ficha automáticas; identidade do agente criada no registro; verificação antes da produção; agente reprovado fica pendente — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- A aprovação do intake pode disparar a criação e o registro do ativo automaticamente; submeter um intake não cria nem implanta nada — [ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html)
- Acesso mínimo: least agency (OWASP) e "least privilege enforcement" como mitigação — [OWASP GenAI](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications/); [HUMAN Security](https://www.humansecurity.com/learn/blog/owasp-top-10-agentic-applications/)
- Monitoramento: o deployer monitora e suspende o uso quando identifica risco; logs ≥ 6 meses — [art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26)
- Revisão periódica: risco reavaliado "em intervalos planejados ou após mudança significativa" (8.2) — [Bastion](https://bastion.tech/learn/iso42001/requirements); Agent Hub prevê "revisões de governança recorrentes" no Monitor — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Aposentar: revogar credenciais, desligar integrações, transferir posse, preservar auditoria — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Achado — detectar e provar: teste contínuo que gera evidência quando passa — [Vanta Help](https://help.vanta.com/en/articles/11346110-maximizing-your-vanta-roi-with-integrations); triar e agir: recomendação com política de um clique ou passos guiados, estados Não iniciada/Descartada/Concluída — [Microsoft Learn](https://learn.microsoft.com/en-us/purview/dspm-for-ai); provar: não conformidade e ação corretiva documentadas (10.2) — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- Aprovação por nível de risco: leitura segue sozinha, escrita de baixo risco com um revisor, alto risco (financeiro, exclusão de dados, comunicação externa) com aprovação mais forte; classificador determinístico, não LLM, como sinal autoritativo; timeout com fallback seguro (bloquear); logar quem aprovou e quando — [AWS Well-Architected, Agentic AI Lens](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)
- "Persistent trust grants" (aprovar um padrão uma vez) são válvula para rotina, mas devem ser restritos a comando/recurso específico, auditáveis e revogáveis; nunca curinga — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)

### Inferências
- **[inferência]** Tabela do agente, com o que pode ser padrão:

| Passo | Padrão automático | Humano decide |
|---|---|---|
| Descobrir | varrer usuários técnicos, RFC/OData, chaves de serviço, chamadas LLM | — |
| Registrar com dono | ficha criada sozinha, dono sugerido (quem criou/solicitou) | o dono aceita (1 clique) |
| Classificar risco | regra determinística (lê ou escreve? dado pessoal? financeiro?) | só confirma se cair em alto risco |
| Acesso mínimo | proposta de perfil a partir do uso observado; começar em "observar" | aprovar o perfil se escreve em dado sensível |
| Monitorar | contínuo, com log retido ≥ 6 meses | — |
| Revisar | campanha gerada sozinha, pré-aprovada quando nada mudou | só as exceções (uso novo, acesso não usado, dono saiu) |
| Incidente | detectar, suspender por regra, juntar evidência | decidir: reativar, corrigir, comunicar autoridade/titular |
| Aposentar | gatilho por inatividade ou dono desligado; revogar e arquivar | confirmar |

- **[inferência]** Achado: detectar (automático) → triar (automático por regra, humano só no alto) → agir (um clique ou passo guiado, em simulação primeiro) → provar (o próprio teste volta a passar e grava a evidência; o humano não "anexa print").

### Gaps
- Não encontrei referência que dê periodicidade obrigatória de revisão de agentes (ISO diz "intervalos planejados"; o intervalo é escolha da empresa).

## 4. Os papéis na prática e o que cada um precisa, com o mínimo de toques

### Takeaway
As referências pedem papéis atribuídos e uma pessoa com autoridade para a supervisão humana, não um comitê por passo. Os produtos separam **dono do ativo** (decide sobre o seu agente), **steward/gestor de agentes** (configura e coordena) e **especialistas** (segurança, privacidade, jurídico) que opinam mas não são donos da decisão.

### Cited Findings
- ISO 42001 5.3: responsabilidades e autoridades atribuídas e comunicadas; 9.3: a direção revisa em intervalos planejados — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- AI Act: supervisão por pessoas com competência, treino, autoridade e apoio — [art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26)
- ServiceNow: dono do ativo submete e responde avaliações; AI steward configura os playbooks; gerente de risco (AIRC manager) aprova classificação e deploy; segurança, jurídico, privacidade contribuem mas não são donos — [ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html); [ServiceNow roles](https://www.servicenow.com/docs/r/zurich/intelligent-experiences/ai-control-tower/roles-installed-with-ai-control-tower.html)
- SAP: o "Agent Manager", tipicamente arquiteto corporativo ou líder de governança de TI, descobre, verifica, ativa, monitora, ajusta permissões e desativa — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Revisores precisam do contexto (raciocínio, fontes, consequência), não só da ação proposta; sem isso a revisão vira formalidade — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)

### Inferências
- **[inferência]** Mapa de papéis para o mundo SAP, com o toque mínimo:

| Papel | Precisa de | Toque mínimo |
|---|---|---|
| Gerente SAP (dono do produto/da operação) | um placar e a fila de "o que decidir" | resumo semanal + decidir exceções |
| Basis | o que mudar no sistema (usuário técnico, perfil, RFC) com o passo pronto | executar a ação de um clique ou o transporte |
| CISO | risco alto e incidentes, tendência | só alertas de alto risco + revisão trimestral |
| DPO/encarregado (LGPD) | onde há dado pessoal e decisão automatizada (art. 20) | confirmar a avaliação de impacto dos casos com dado pessoal |
| Auditor (interno/externo) | evidência pronta, com data e quem decidiu | somente leitura, exporta o pacote |
| Dono do agente (área de negócio) | saber o que o seu agente faz e responder pela renovação | aceitar o registro; responder a revisão só se algo mudou |

- **[inferência]** O Agent Manager da SAP e o AI steward da ServiceNow são o mesmo papel; no cliente SAP médio isso cabe ao gerente SAP ou ao Basis sênior, não a um cargo novo.

### Gaps
- Não achei pesquisa com tempo real gasto por papel em governança de IA.

## 5. Anti-padrões: excesso de processo, fadiga de aprovação, campanhas que ninguém termina, teatro

### Takeaway
A evidência é consistente e vem sobretudo da revisão de acessos: revisão manual vira carimbo, prazos são perdidos, e aprovar tudo gera aprovações cegas. A cura citada é a mesma em todas as fontes: rotear ao humano só o que muda o resultado, com contexto, e medir a própria fadiga.

### Cited Findings
- 41% das empresas perdem prazos de revisão de acesso (Zluri/Censuswide, 215 líderes de TI, GRC e segurança, jun/2025) — [NHI Mgmt Group](https://nhimg.org/articles/access-review-deadlines-are-slipping-in-enterprise-identity-governance/); [Zluri](https://www.zluri.com/blog/access-review-statistics)
- Mais de 70% das organizações não têm análise automática de risco de acesso, revisão de acesso nem provisionamento/desprovisionamento automáticos (Pathlock 2025) — [NHI Mgmt Group](https://nhimg.org/articles/access-review-deadlines-are-slipping-in-enterprise-identity-governance/)
- Netwrix 2022 (590 profissionais de TI): 81% fazem revisões manualmente; outro resumo do mesmo estudo dá 41% sem envolver o negócio — números conflitantes — [Netwrix](https://www.netwrix.com/netwrix_survey_75_percent_of_organizations_strengthen_their_cybersecurity_posture_by_conducting_regular_access_reviews.html); [NHI Mgmt Group](https://nhimg.org/articles/access-reviews-are-becoming-standard-but-manual-reviews-still-dominate/)
- Afirmação sem estudo citado: revisores aprovam mais de 95% dos acessos e gastam menos de 10 s por decisão — tratar como não verificado — [StartWithIdentity](https://startwithidentity.com/articles/access-review-certification-best-practices.md)
- Mandar toda ação do agente para revisão humana gera "fadiga do revisor e aprovações carimbadas"; revisão sem contexto vira formalidade; aprovação sem timeout trava o agente — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)
- Sinais de que o portão parou de funcionar: taxa de aprovação perto de 100%, tempo de revisão caindo enquanto o volume sobe, aprovações em lote — [Fullstack](https://www.fullstack.com/blog/gate-fatigue-when-human-approval-stops-meaning-anything); [National CIO Review](https://nationalcioreview.com/articles-insights/technology/artificial-intelligence/the-attention-budget-why-the-tired-approver-may-be-your-biggest-risk/)
- Não há padrão universal de quanto de aprovação humana deve permanecer em sistemas agênticos — [NHI Mgmt Group](https://nhimg.org/faq/what-breaks-when-human-in-the-loop-approval-becomes-routine-for-ai-agents/)
- O NIST diz expressamente que o Playbook não é checklist a seguir por inteiro — [NIST Playbook](https://airc.nist.gov/airmf-resources/playbook)
- Vanta: integrações fora de ordem fazem a equipe passar semanas fazendo à mão — [Vanta Help](https://help.vanta.com/en/articles/15878233-integration-journey-what-to-connect-first-in-vanta)

### Inferências
- **[inferência]** Quatro anti-padrões para o produto evitar: (1) questionário longo no intake (Credo e ServiceNow pré-preenchem ou triam); (2) campanha de revisão de todos os agentes a cada trimestre (vira os 41% atrasados e os 95% carimbados); (3) aprovação por ação do agente (fadiga); (4) "teatro": política e matriz bonitas sem teste contínuo ligado ao sistema real — o auditor ISO pede resultado de monitoramento (9.1) e ação corretiva (10.2), não só documento.
- **[inferência]** O produto deveria medir a própria fadiga: taxa de aprovação, tempo por decisão, itens vencidos — e alertar quando passam do limite (AWS recomenda revisar as métricas do fluxo).

### Gaps
- Não encontrei estudo independente e primário de taxa de "rubber stamping"; os números de 95%/10 s não têm metodologia publicada.
- Não achei pesquisa específica sobre fadiga em governança de IA (só em revisão de acesso e em HITL de agentes).

## 6. Qual é o processo mais leve que ainda satisfaz o auditor da ISO 42001, o AI Act e a LGPD?

### Takeaway
**[inferência sustentada pelas fontes]** Um ciclo de sete passos com evidência gerada pelo próprio sistema, mais cinco documentos curtos e quatro rituais com data. O auditor da ISO não pede volume; pede que cada item obrigatório exista, seja do tamanho do escopo e tenha registro (quem, quando, o resultado).

### Cited Findings
- O que a ISO pede como documentado: escopo, política, processo e resultado de risco, tratamento, objetivos, Declaração de Aplicabilidade, avaliação de impacto, monitoramento, auditoria interna, análise crítica, ação corretiva — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- As frequências da ISO são "em intervalos planejados" (8.2, 9.2, 9.3) e "após mudança significativa" — [Bastion](https://bastion.tech/learn/iso42001/requirements)
- AI Act deployer: instruções, supervisão atribuída, monitorar/suspender, reportar incidente, logs ≥ 6 meses, informar trabalhadores e pessoas afetadas (Anexo III) — [art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26); alto risco do Anexo III só a partir de 02/12/2027 — [Orrick](https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes)
- Omnibus dá a empresas até 750 empregados documentação por modelo e gestão de qualidade proporcional — [Orrick](https://www.orrick.com/en/Insights/2026/07/EU-AI-Act-Update-Digital-Omnibus-Finalizes-8-Compliance-Changes)
- LGPD: o art. 20 (revisão de decisões automatizadas) está sendo regulamentado pela ANPD; revisão humana foi destacada para alto risco — [Convergência Digital](https://convergenciadigital.com.br/governo/anpd-avanca-na-regulacao-de-decisoes-automatizadas-por-ia/)
- Logs de aprovação com identidade e data "satisfazem requisitos de compliance" — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)

### Inferências
- **[inferência]** O processo mínimo proposto:
  - **Uma vez (dia 1 a semana 2):** escopo de uma página (quais sistemas SAP); política de IA de uma página a partir de modelo; papéis (dono, gestor, CISO, DPO); critérios de risco em regra (3 níveis); Declaração de Aplicabilidade pré-preenchida pelo produto com o que ele cobre.
  - **Contínuo e automático:** inventário descoberto, ficha com dono sugerido, classificação por regra, checagens contínuas (acesso, uso, log ligado, dono ativo), log retido ≥ 6 meses, achados com estado.
  - **Por evento:** agente novo de risco alto → avaliação de impacto curta (pré-preenchida) e aprovação do dono + DPO se houver dado pessoal; incidente → suspender, decidir, registrar, comunicar quando exigido.
  - **Periódico:** revisão por exceção trimestral (só o que mudou); auditoria interna e análise crítica da direção anuais, com o pacote de evidência gerado pelo produto.
- **[inferência]** Isso cobre: ISO cláusulas 6, 8, 9 e 10 pela operação do produto; 4, 5 e 7 por cinco documentos curtos; AI Act art. 26 §2, §5, §6 pelo inventário, monitoramento e log; LGPD art. 20 e RIPD pela marcação de dado pessoal/decisão automatizada e a avaliação de impacto só onde ela se aplica.
- **[inferência]** Certificação ISO tem ciclo de 3 anos com auditorias de manutenção anuais (prática comum das normas Annex SL) **[não verificado nesta sessão]**; a auditoria interna e a análise crítica anuais encaixam nesse ritmo.

### Gaps
- Nenhuma fonte primária diz "o mínimo que o auditor aceita"; é dedução a partir da lista de documentos e da linguagem "intervalos planejados".
- Não há ainda regulamento brasileiro final que fixe processo para IA (PL 2338 pendente, art. 20 em regulamentação).

## 7. Quais passos o produto deve fazer automáticos por padrão?

### Takeaway
Por padrão: descobrir, criar a ficha, sugerir o dono, classificar por regra determinística, propor o acesso mínimo a partir do uso, monitorar, reter log, abrir e fechar achados pela checagem, gerar a revisão já pré-respondida, disparar a aposentadoria por inatividade e montar o pacote de evidência. Ligar controles em modo observar antes de bloquear.

### Cited Findings
- Descoberta, ficha, identidade, gateway com política e telemetria são automáticos no Agent Hub — [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9)
- Teste contínuo que gera evidência — [Vanta Help](https://help.vanta.com/en/articles/11346110-maximizing-your-vanta-roi-with-integrations)
- Política de um clique em modo simulação — [Microsoft Learn](https://learn.microsoft.com/en-us/purview/dspm-for-ai)
- Triagem que manda o baixo risco para trilho leve; assistente que pré-preenche o intake, com aprovação humana de cada sugestão — [Credo AI](https://www.credo.ai/blog/what-are-ai-use-cases-and-4-reasons-why-you-need-an-ai-registry-now); [Credo AI GAIA](https://www.credo.ai/blog/announcing-general-availability-of-govern-ai-assistant-gaia-credo-ais-ai-governance-agent)
- Playbooks atribuem tarefas e mostram prontidão, mas não aprovam — [ServiceNow Docs](https://www.servicenow.com/docs/r/governance-risk-compliance/ai-risk-management/ai-gov-lifecycle.html)
- Classificação de risco por lógica determinística; leitura autônoma; timeout com bloqueio como fallback — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)

### Inferências
- **[inferência]** O que **não** deve ser automático (o humano decide): aceitar ser dono; liberar agente de risco alto para escrever em produção; decidir no incidente (reativar, comunicar ANPD/autoridade/titular); aceitar risco residual; aprovar a política e o escopo; a análise crítica anual da direção.
- **[inferência]** Uma IA pode sugerir texto (avaliação de impacto, justificativa), mas a classificação de risco autoritativa deve ser regra fixa, para não ser manipulada pelo mesmo conteúdo que avalia (alinha com a AWS).

### Gaps
- Não verifiquei se algum produto aposenta agentes sozinho por inatividade (o Agent Hub descreve a revogação na aposentadoria, não o gatilho automático).

## 8. Quantos toques humanos por mês para um gerente num ambiente bem gerido?

### Takeaway
**[inferência — nenhuma fonte dá esse número]** Algo como **6 a 10 toques por mês, cerca de 1 a 2 horas no total**, para o gerente SAP numa empresa com dezenas de agentes: um resumo semanal (4), poucas decisões de exceção (2 a 4), e um terço de revisão trimestral por mês. Acima disso o processo tende ao carimbo que as pesquisas descrevem.

### Cited Findings
- Revisão humana só onde o julgamento muda o resultado; leitura passa sozinha — [AWS Well-Architected](https://docs.aws.amazon.com/wellarchitected/latest/agentic-ai-lens/agentsec04-bp02.html)
- Fadiga: taxa de aprovação perto de 100% e tempo por decisão caindo são sinais de que o portão morreu — [Fullstack](https://www.fullstack.com/blog/gate-fatigue-when-human-approval-stops-meaning-anything)
- 41% perdem prazo de revisão de acesso — [NHI Mgmt Group](https://nhimg.org/articles/access-review-deadlines-are-slipping-in-enterprise-identity-governance/)
- A ISO não fixa frequência: "intervalos planejados" — [Bastion](https://bastion.tech/learn/iso42001/requirements)

### Inferências
- **[inferência]** Orçamento de atenção do gerente SAP por mês: 4 leituras do resumo semanal (5–10 min cada); 1–3 aprovações de agente novo ou mudança de risco alto; 0–2 decisões de incidente/achado alto; 1 revisão por exceção a cada trimestre (≈ 30 min, só o que mudou); 1 vez por ano, a análise crítica (≈ 1 h). Basis: as ações de um clique que caírem para ele. CISO e DPO: só alertas altos e o que tem dado pessoal; auditor: zero toques de operação (lê o pacote).
- **[inferência]** O produto deveria exibir esse orçamento como métrica ("decisões pedidas a você neste mês") e acender um alerta se passar de ~10 ou se a taxa de aprovação passar de ~95%, sinal de carimbo.

### Gaps
- Não encontrei nenhum benchmark publicado de "toques humanos por mês" em governança de IA ou de revisão de acesso; o número acima é proposta de desenho, a validar com uso real.

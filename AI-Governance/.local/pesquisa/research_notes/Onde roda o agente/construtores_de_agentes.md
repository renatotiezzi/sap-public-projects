# Construtores de agentes corporativos: como os produtos reais funcionam

Pesquisa de 29/11/2026 para desenhar a "Central de agentes" dentro do SAP S/4HANA (ABAP).
Fonte primária: documentação oficial (learn.microsoft.com, docs.servicenow.com/servicenow.com/docs, docs.uipath.com, docs.aws.amazon.com, docs.cloud.google.com, architecture.learning.sap.com, developers.sap.com). A Salesforce bloqueia leitura automática de help.salesforce.com e developer.salesforce.com (403/erro de CSS); ali usei Trailhead e blogs técnicos, marcados como fonte secundária.
`[não confirmado]` = não achei na documentação; vem de memória do produto ou de fonte secundária.
Nomes de campo em **negrito** são os que a tela mostra (em inglês, como no produto).

---

## 1. Microsoft Copilot Studio

### a) Onde roda
- Nuvem da Microsoft, num **environment** do Power Platform (Dataverse) do tenant do cliente. O agente é um componente de **solution**.
- Desde 2026 há três "harnesses" (o runtime entre o desenho e o modelo): **Microsoft Copilot harness** (raciocínio longo, arquivos, skills, memória, sandbox), **Customer Conversation harness** (voz/chat com cliente, subagentes com escalonamento) e **standard harness** (tópicos e regras, o antigo Copilot Studio). Cada um tem cobrança diferente (Copilot Credits).
- Chega aos sistemas do cliente por **connectors** do Power Platform, **agent flows** (Power Automate), **MCP**, **HTTP request** e **connected agents**. Para o SAP: conector **SAP ERP** (RFC/BAPI) via **on-premises data gateway** + SAP .NET Connector (NCo 3.1 64 bits) num Windows com rota ao SAP; ou conector **SAP OData**/HTTP via BTP/Cloud Connector. Autenticação SAP: usuário/senha, Windows (SNC), Kerberos/X.509, Microsoft Entra ID.

### b) Criação (fluxo e campos)
1. **Home** → descrever em linguagem natural o que o agente faz (até 1.024 caracteres). A IA gera **name**, **description** e **instructions** e sugere triggers, canais, knowledge e tools (sugestões não persistem se ignoradas).
2. Opcional antes de criar: **primary language**, **solution**, **schema name**.
3. Página **Overview** do agente, com seções:
   - **Details**: name, description, ícone (PNG < 72 KB, 192×192).
   - **Instructions**: texto livre (tom, regras, quando usar cada ferramenta).
   - **Knowledge**: sites, SharePoint, arquivos, Dataverse, conectores Copilot.
   - **Tools**: conectores, agent flows, prompts, MCP, REST, computer use.
   - **Triggers**: gatilhos de evento (torna o agente "autônomo").
   - **Agents**: agentes conectados/filhos.
   - **Topics**: fluxos determinísticos (gatilho por frase ou por evento do sistema, ex. `OnPlanComplete`).
   - **Suggested prompts**: até 10 (só Teams/M365).
   - Modelo: escolhido por agente (lista inclui GPT-5, Claude Sonnet/Opus) [lista exata não confirmada].
   - **Generative orchestration** ligada é pré-requisito de triggers e do activity map.
4. **Trigger** (evento): escolhe da biblioteca (ex. "When a row is added, modified or deleted" do Dataverse, item criado no SharePoint, arquivo no OneDrive, tarefa no Planner, **Recurrence**). Define parâmetros (qual tabela etc.) e o **trigger payload** (JSON ou texto, com variáveis e instruções específicas daquele evento, ex. "Use content from `Body`"). Payload editável depois no Power Automate.
5. **Authentication** do agente: **Authenticate with Microsoft** (padrão), **Authenticate manually** ou **No authentication**.
6. **Publish** → **Channels** (Teams + M365, SharePoint, Direct Line/site, WhatsApp, Facebook, Omnichannel...).
- Orientação oficial: até ~15 ações/tópicos em sequência; descrever bem cada tool e cada input; preencher fixo o input que não varia.

### c) Teste, versões, promoção
- **Test your agent** (painel lateral): conversa ao vivo; **Show activity map when testing**; **Track between topics**; painel **Variables**; **Chain of Thought** para modelos com raciocínio. Para trigger: **test trigger** mostra o payload como mensagem visível só ao autor.
- **Evaluation** (aba Evaluate): **test set** de até 100 **test cases** (pergunta + resposta esperada opcional). Métodos: **text match**, **similarity**, **quality** (este dispensa resposta esperada). Test set gerado por IA (a partir de knowledge/tópicos; "Quick question" = 10 perguntas), importado de planilha, ou **conversational test set** (multi-turno). Resultados guardados 89 dias; exportar CSV.
- Versão: o agente tem rascunho e **Publish** (o publicado é o que os canais usam) [histórico de versões por agente não confirmado].
- ALM: agente é componente de **solution**; DEV com solution **unmanaged**, TEST/PRD com **managed** (somente leitura); promoção por **Power Platform pipelines** ou export/import; integração Git do Dataverse. Algumas configurações não viajam na solution (refazer após importar).

### d) Onde aparece o resultado; humano no circuito
- Conversacional: no canal (Teams, Copilot do M365, SharePoint, site).
- Autônomo (trigger): o resultado é o efeito das ações (linha criada, e-mail, tarefa no To Do/Planner, mensagem no chat). Não há caixa de entrada própria do agente.
- Humano no circuito, nos **agent flows**: ação **Request for information** (seção **Human review**: pausa o fluxo, pede dados a revisores designados, segue com a resposta) e **Run a multistage approval** (conector **Human in the loop**: estágios humanos e de IA, com condições; preview). Fora disso, o agente pede input/autenticação ao usuário (status **Input required** / **Auth required**).
- Guia oficial de agente autônomo: escopo estreito, menor privilégio, aprovação humana para ações sensíveis, "não confiar na instrução para impedir ação não autorizada" (o limite tem de ser técnico), log de tudo.

### e) Histórico / trace
- Página **Activity** (requer licença Exchange; dados guardados nos serviços M365, região da caixa de correio; o admin pode desligar):
  - Lista: **Name** (usuário ou *Automated* quando é trigger), **Channels**, **Date**, **Completed steps**, **Last step**, **Status**; colunas editáveis; filtros **Failed**, **Blocked**, **In progress**, **Waiting for user**, **Completed**; fixar (pin) atividades.
  - Detalhe: **Transcript + Map view** ou **Map view**. Cada passo é um **node**; ao clicar: entradas, decisão, saídas. Nó de knowledge mostra a consulta reescrita, a resposta, as fontes usadas e as pesquisadas mas não usadas. Nó de tool mostra inputs/outputs e destaca parâmetro faltando ou inválido e duração de cada passo.
  - **Rationale** (explicação gerada por IA de por que chamou a tool; a própria doc avisa que pode estar errada) e **Reasoning** (chain of thought).
  - Estados: **Submitted, In progress, Input required, Auth required, Complete, Canceled, Failed, Rejected**.
  - Por padrão o autor vê só as próprias interações; ver as de outros exige o admin liberar o compartilhamento de transcrições.
- **Analytics** (sessões, resolução, satisfação; atraso de até 1 h); transcrições também em Dataverse. Telemetria adicional em Application Insights.
- Tokens/custo por execução: não aparece no activity map; consumo é medido em Copilot Credits por mensagem/ação no admin center [detalhe por execução não confirmado].

### f) Governança
- **Data policies (DLP)** no Power Platform admin center, por environment ou tenant: conectores em **Business / Non-business / Blocked**; não se misturam dados entre grupos. Casos documentados: exigir autenticação (bloquear "Chat without Microsoft Entra ID authentication in Copilot Studio"), bloquear conectores como tools (bloqueia também MCP), bloquear **HTTP** (ou filtrar endpoints), bloquear canais, bloquear **event triggers** (conector "Microsoft Copilot Studio"). Aplicação em tempo real: o item bloqueado aparece desabilitado e o **Publish** fica indisponível; relatório de violações em planilha.
- **Identidade de execução**: trigger usa **só a credencial do autor (maker)**; para rodar sem usuário, as ações também precisam de autenticação do autor. A doc avisa que isso pode dar ao usuário do agente acesso ao que o autor acessa; o Studio mostra alerta antes de publicar.
- **Microsoft Entra Agent ID**: cada agente novo ganha uma identidade de agente no Entra (aparece no registro de agentes; apagar o agente apaga o ID). Bloqueio por **Conditional Access** que mira a identidade do agente (requer licenças Entra P1/E3 e Agent 365) — é o mais próximo de um "kill switch" documentado.
- Custo: triggers consomem Copilot Credits a cada payload (recorrência a cada 10 min = 1 execução a cada 10 min); cotas e throttling por environment.
- Auditoria: Purview/log unificado do M365 [não confirmado nas páginas lidas]; CoE Starter Kit para inventário.

---

## 2. Salesforce Agentforce

### a) Onde roda
- Dentro da org Salesforce do cliente (nuvem Salesforce/Hyperforce). LLMs externos passam pelo **Einstein Trust Layer** (gateway). Dados de trace e auditoria ficam no **Data 360** (ex-Data Cloud).
- Chega a sistemas externos por actions baseadas em **Flow**, **Apex**, **Prompt Template**, **MuleSoft/External Services** (API) e MCP [MCP não confirmado em doc oficial lida].

### b) Criação (fluxo e campos)
- Ferramenta atual: **Agentforce Builder** (no **Agentforce Studio**), com o agente descrito em **Agent Script** (linguagem própria, editável também no VS Code via Agentforce DX). O builder antigo fica em Setup → Agents ("legacy").
- Mudança de nome (abril/2026): **topics** passaram a se chamar **subagents**; o **Topic Selector** virou **Agent Router**.
- Campos do agente: tipo (Service Agent, Employee Agent etc.), **Agent Name**, **API Name**, **Description**, **Role**, **Company**, **Agent User** (para Service Agent), idioma, **Enrich event logs** [nomes exatos do setup atual não confirmados — fonte Trailhead/legado].
- Cada **subagent (topic)**: **Label**, **Classification Description** (quando o roteador escolhe), **Scope** (o que pode e não pode fazer), **Instructions** (regras e guardrails em linguagem natural), **Actions**.
- Cada **action**: referência a Flow/Apex/Prompt Template/API; **instructions** da ação; inputs (com **Require Input**) e outputs (com **Show in conversation**); confirmação do usuário antes de executar [rótulos exatos não confirmados].
- Agent Script controla a parte determinística: bloco `start_agent` (entrada e roteamento para subagents), transições, ordem de ações, variáveis. Fonte: developer.salesforce.com (Agent Script Reference; leitura direta bloqueada, confirmado pelo resultado de busca).
- Ativação: **Commit Version** e **Activate**; só depois o agente pode ser concedido a usuários por permission set.

### c) Teste, versões, promoção
- **Conversation Preview** no builder, com o **plan tracer** (subagent escolhido, ações, entradas e saídas) [nome "plan tracer" do builder legado].
- **Testing Center** (App Launcher → Agentforce Studio → **Tests**): suíte de testes em lote; CSV com **Utterance**, **Expected Subagent** (antes Expected Topic), **Expected Actions**, **Expected Response**; geração de casos por IA; avaliações prontas e customizadas. Resultado por linha: **Agent Response**, **Actual Subagent**, **Actual Actions**, Pass/Fail em **Subagent Evaluation**, **Action Evaluation**, **Response Evaluation**; resumo em % de aprovação; **Run history** por **Start Time**. Guia oficial: rodar em sandbox, porque o teste executa as ações de verdade e altera dados.
- Versões: versão commitada é imutável; nova versão para mudar; uma versão ativa por vez [detalhe não confirmado]. Promoção sandbox → produção por metadata (change sets / DevOps Center / Salesforce CLI) [não confirmado em doc lida].

### d) Onde aparece o resultado; humano no circuito
- Service Agent: no canal (Messaging/Enhanced Chat no site, WhatsApp, voz).
- Employee Agent: no painel do Agentforce dentro do Lightning (ao lado do registro), Slack, apps móveis [não confirmado na doc lida].
- Execução sem conversa: chamado de Flow/Apex/API [ação de Flow exata não confirmada].
- Escalonamento: subagent **Escalation** + **Omni-Channel flow** de saída (`outbound_route_type` = "OmniChannelFlow") que roteia para fila ou atendente; tentado uma vez por sessão; se não há atendente, o agente volta à conversa com o contexto.

### e) Histórico / trace
- **Session Tracing Data Model** (no Data 360): cada evento até o nível de turno — entrada do usuário, decisões do planner, fluxo de prompts e ações, entradas/saídas do gateway LLM, erros, saída final.
- **Agentforce Observability**: visão da sessão com trace, fontes e notas; erros na posição do raciocínio; **waterfall** para multiagente; métricas de confiança, RAG, saúde e qualidade por subagent/ação/intenção; notas por LLM-juiz (deflexão, abandono, qualidade, customizadas); exportação em lote. Salesforce diz que é sem custo adicional; fonte secundária diz que consome créditos de Data Cloud (conflito, conferir).
- **Agent Platform Tracing** (2026): cada execução de action como árvore OpenTelemetry no Data 360. API de exportação OTel (Beta) cobre turnos, mensagens, chamadas LLM, ações, notas e feedback.
- **Generative AI Audit & Feedback** (Trust Layer): prompt, resposta original sem filtro, notas de toxicidade, feedback; retenção de auditoria de 30 dias citada pela engenharia da Salesforce.

### f) Governança
- **Agent User** (Service Agent): usuário dedicado com licença **Einstein Agent** e perfil **Einstein Agent User**, sem herdar nada; permission set group **AgentforceServiceAgentUserPsg**, **Agentforce Service Agent Secure Base** e um permission set próprio vazio **[Agente]_Permissions** para o mínimo necessário (fonte secundária: SalesforceBen).
- Quem é o "running user": visitante não identificado ou verificado (OTP) → roda como o Agent User (verificar identidade NÃO restringe dados; filtrar por `VerifiedCustomerId` na Flow/Apex); usuário autenticado em portal → roda como ele.
- Employee Agent: roda no contexto do usuário logado; acesso ao agente pela seção **Agent Access** do permission set; sem isso nem o admin usa o agente (Trailhead).
- **Einstein Trust Layer**: recuperação segura respeitando permissões, grounding dinâmico, mascaramento de PII/PCI (Trailhead diz que o mascaramento para LLM está desligado para agentes), defesa de prompt, retenção zero no provedor LLM, detecção de toxicidade (5 categorias, nota 0–1), trilha de auditoria.
- Kill switch: desativar o agente/versão [não confirmado em doc lida].

---

## 3. ServiceNow AI Agent Studio / AI Agent Orchestrator

### a) Onde roda
- Na instância ServiceNow do cliente (nuvem ServiceNow ou instância dedicada). LLM: Now LLM ou provedores externos configurados no Generative AI Controller [não confirmado nas páginas lidas].
- Alcança sistemas externos por tools do tipo **subflow/action** (Integration Hub spokes), **script**, **mcp**, **web_automation**, **desktop_automation** e agentes externos (`agentType: external`).

### b) Criação (fluxo e campos)
- Dois níveis: **agentic workflow** (antes "use case": o problema, o gatilho, a equipe de agentes) e **AI agent** (o especialista). O **AI Agent Orchestrator** coordena os agentes dentro do workflow.
- Guided setup do AI agent (UI): definir especialidade (**Name**, **Description**, **AI agent role**, **List of steps / instructions**) → **Add tools and information** → controles de segurança (ACL + identidade) → disponibilidade/canais/trigger [ordem exata das telas não confirmada além do passo de tools].
- Campos do agente (SDK oficial `AiAgent`): `name`, `description`, `agentRole` (obrigatórios), `active`, `agentType` (`internal`/`external`/`voice`), `processingMessage` e `postProcessingMessage` (o que o usuário vê enquanto roda e ao fim), `channel` (`nap` = só painel ServiceNow Otto; `nap_and_va` = painel + Virtual Agent), `securityAcl` (obrigatório: `Any authenticated user` / `Specific role` / `Public`), `runAsUser` ou `dataAccess` (roles; obrigatório se não houver runAsUser), `tools`, `triggerConfig`, `versionDetails`, `memoryCategories`, `condition`, `contextProcessingScript`.
- Tool: tipos `crud`, `script`, `capability` (Now Assist skill), `subflow`, `action`, `catalog`, `topic`, `search_retrieval` (RAG), `knowledge_graph`, `web_automation`, `deep_research`, `desktop_automation`, `mcp`, `file_upload`. Campos na UI: **Description** (o agente decide por ela), **Execution mode** (**Autonomous** ou **Supervised**), **Output transformation strategy** (como resumir saídas grandes). CRUD exige `table` e `inputFields` com `mappedToColumn`.
- Trigger (`triggerConfig`): `record_create`, `record_create_or_update`, `record_update`, `email`, `scheduled`, `daily`, `weekly`, `monthly`; identidade do gatilho por `runAs` (campo do registro), `runAsScript` ou `runAsUser`. Triggers gerados não se ativam sozinhos.

### c) Teste, versões, promoção
- **AI Agent Studio → Testing**: teste manual do agente ou do workflow (conversa simulada, com **decision log**; **Download logs** baixa o log inteiro).
- **Agentic Evaluations** (AI Skill Kit): avaliação automatizada sobre **execution logs** (gerar logs novos ou reaproveitar existentes); exige role `sn_aia.admin`; se o usuário da execução não tiver as roles, a avaliação falha por acesso negado. Comunidade sugere 10–50 logs para validação inicial e 100–300 para decidir produção (fonte secundária).
- Versões: `versionDetails` com `state` = `draft` → `committed` → `published` → `withdrawn`, cada versão com suas `instructions` e `condition`.
- Promoção entre instâncias: update sets / aplicação com escopo / SDK (`now-sdk`) [padrão da plataforma; não lido especificamente para agentes].

### d) Onde aparece o resultado; humano no circuito
- **ServiceNow Otto panel** (antigo Now Assist panel), aberto por menu de contexto ou chat, e **Virtual Agent**. Agente disparado por trigger atua sobre o registro (ex. notas de trabalho, campos, tarefas) [efeito no registro depende das tools].
- Humano no circuito por tool: **Supervised** = o agente pausa e pede aprovação antes de executar; em execução de fundo/sem ninguém, a tool supervisionada **trava** em vez de seguir. Recomendação oficial: Supervised para escrever, apagar, contatar cliente ou gastar orçamento; Autonomous para leitura e mudanças de baixa consequência. Em flow actions, Supervised exige input do atendente humano.

### e) Histórico / trace
- Plano de execução por run: tabelas `sn_aia_execution_plan` (o run do workflow), `sn_aia_execution_task` (tarefas/tool por plano), `sn_aia_tools_execution`; uso de IA em `sys_gen_ai_usage_log` e `sys_gen_ai_log_metadata` (fonte: comunidade ServiceNow; conferir no dicionário da instância). Retenção de 13 dias citada para `sn_aia_strategy` [não confirmado].
- **AI Agent Analytics dashboard** (Now Assist) como ponto de partida.
- Execução com dynamic user fica registrada em nome do usuário logado.

### f) Governança
- Três camadas (doc oficial "Implement access control"):
  1. **ACL** — quem pode invocar (Allow If; Any authenticated user / Users with specified roles / Public). Não define o que o agente acessa depois. Cada componente a jusante (workflow, agente, tool, flow) com ACL própria tem de ser satisfeito, senão a execução falha.
  2. **User identity (Run as)** — **Dynamic user** (padrão: herda quem invoca, inclusive trigger, workflow ou agente pai) ou **AI user** (registro em `sys_user` com tipo de identidade AI user, roles fixas, para privilégio elevado ou constante).
  3. **Role filtering** — com dynamic user, restringe o agente a um subconjunto de roles aprovado pelo construtor, mesmo que quem invoca tenha mais.
- **Deny by default** em instâncias novas desde a release Australia (agentes e workflows exigem ACL explícita; upgrade precisa optar); o Studio avisa na Home quando falta ACL.
- **AI Control Tower**: inventário automático de agentes, modelos e servidores MCP (internos e de terceiros), com **kill switch** para parar um agente (página de produto; fonte de marketing).

---

## 4. SAP Joule Studio (SAP Build) / Joule Agents

### a) Onde roda
- **SAP-managed runtime** do **SAP Business AI Platform** (SAP opera escala e monitoramento). Agentes implantados se registram sozinhos no Joule. Alternativa "Bring Your Own Agent": agente próprio em subconta BTP do cliente, ligado ao Joule por **A2A**.
- Modelos e RAG pelo **Generative AI Hub** (SAP AI Core): modelos fundacionais, document grounding, mascaramento de dados, filtros de entrada/saída.
- Caminho até o S/4: **Agent Gateway** (autenticação, **principal propagation**, aplicação de política, tenancy, a cada salto); ferramentas expostas como **MCP** (Joule Studio gera servidor MCP a partir de uma API OData/REST existente; **MCP Gateway** no SAP Integration Suite); destinos BTP (**Destination Service**) chamando "em nome do usuário". Na edição classic, a ferramenta é uma **Joule skill** ligada a um **action project** que usa um destination BTP.
- Comunicação bidirecional com agentes de terceiros pelo Agent Gateway ainda não GA (doc SAP Architecture Center).

### b) Criação (fluxo e campos)
- **Low-Code Flow**: builder visual no navegador, iniciado por uma intenção no chat do Joule (Intent-Based Development: Intent → Requirements/PRD → Specification → Solution → Testing → Deployment).
- **Pro-Code Flow**: CLI `jl` + agente de código (Claude Code, OpenCode, Cursor, VS Code) via MCP; implantação por `jl solution deploy`.
- Edição classic (tutorial oficial): SAP Build Lobby → projeto "Joule agent and skill" → **Create → Joule Agent** → **Name**, **Description** → editor do agente:
  - **Expertise** (uma linha: identidade profissional do agente),
  - **Instructions** (comportamento passo a passo),
  - **Additional Context** (tom e estilo),
  - **Model Settings** (modelo; **Agent Execution Steps** para passos de pré e pós-processamento),
  - **Tools** → **Add Tool** → **Joule Skill** / document grounding (exige SAP AI Core + Object Store). Agente precisa de ao menos uma tool.
- **Agent Extensions**: customizam um agente entregue pela SAP sem modificá-lo (instruções injetadas no system prompt).
- Humano no circuito: "optional human-in-the-loop interactions" na definição [mecânica não documentada nas páginas lidas].

### c) Teste, versões, promoção
- **Test** no editor: escolhe environment (privado) e destination → conversa; **Timeline** e **Details** mostram entrada e saída de cada skill; **Stop Testing**.
- Ambientes do SAP Build (**Control Tower → Environments**): **Private** (do autor) e ambientes compartilhados; destinations associados por ambiente. Depois do teste, **Deploy** para ambiente compartilhado [passos não detalhados no tutorial].
- Fase Testing do IBD gera testes unitários e "AI evals" automaticamente.

### d) Onde aparece o resultado
- No **Joule** (assistente/chat sobre os apps SAP; "Joule Work": Conversations, Spaces, Develop). Agentes SAP prontos agem nos apps de negócio. Aprovações e task center via workflow (SAP Build Process Automation) [não confirmado para agentes custom].

### e) Histórico / trace
- **SAP AI Agent Hub** (no SAP LeanIX): registro de agentes, LLMs e servidores MCP; "AI observability" com saúde de sessão e **tool call tracing**; só MCP verificado pode ser chamado em produção.
- **SAP Signavio Agent Behavior Mining**: trilha de comportamento, conformidade de processo, benchmark. **SAP Cloud ALM**: observabilidade da paisagem.
- Detalhe por execução (tokens, custo) [não confirmado].

### f) Governança
- Identidade: agentes guardados no **SAP Cloud Identity Services** (Identity Directory) junto com as identidades humanas. Agente pode agir no contexto do usuário com restrições próprias, ou (autônomo) com **identidade técnica própria**, tokens e trilha de auditoria.
- Permissão efetiva = **interseção** das permissões do usuário e do agente, aplicada pelo Agent Gateway em cada salto.
- Com principal propagation, a transação criada via Joule aparece no S/4 em nome do usuário real (change documents, Security Audit Log) — a autorização do backend é quem decide (fonte secundária, coerente com a doc de IAM do Joule).
- Custo: agent builder gratuito em promoção até 30/09/2026; depois "Premium AI feature".

---

## 5. UiPath Agent Builder (Studio Web)

### a) Onde roda
- **UiPath Automation Cloud** (ou Automation Suite no datacenter do cliente). O agente publicado é um **process** no **Orchestrator**, executado como **job** em robôs (serverless ou máquina do cliente). Chamadas LLM passam pelo **LLM gateway** do **AI Trust Layer**.
- Alcança sistemas por tools: processos RPA (inclusive SAP GUI), activities, Integration Service (conectores, incl. SAP), outros agentes, MCP, apps.

### b) Criação (fluxo e campos)
- Painel de definição com seções **General**, **Tools**, **Contexts**, **Escalations**; argumentos no **Data Manager**.
- **General**: nome, descrição, modelo, temperatura, máx. tokens, máx. iterações [rótulos exatos não confirmados — páginas 404].
- **Prompt editor**: **System prompt** (papel, regras, quando usar cada tool) e **User prompt** (como as entradas chegam; o agente só vê argumentos citados nele). Argumentos, tools, contexts, escalations e outputs aparecem como referências coloridas no texto.
- **Arguments**: entrada e saída tipadas (schema). O agente é chamado como função: dados entram, saída estruturada sai.
- **Tools**: nome, descrição, schema de entrada/saída; **tool guardrails** (antes/depois da execução: **Filter** campos, **Block** com motivo, **Escalate**).
- **Contexts**: índice **Context Grounding** (base de conhecimento com permissão; respostas com citação).
- **Escalations**: **Action app** (implantado no tenant), **Prompt** (quando escalar), **Assignment criteria** (User, Workload, All users in group, Round Robin, LLM inferred, Email or group name), **Inputs** (pré-preenchidos pelo agente conforme o Action Schema), e por **outcome**: **Continue** (retoma com a resposta do humano) ou **End**.
- **Agent memory**: resoluções de escalonamento guardadas como par pergunta+contexto; caso parecido depois é resolvido sem escalar (requer pasta Shared).
- **Guardrails** prontos: **PII detection** (Azure Cognitive Services) com ação **Log**, **Block** ou **Escalate**.

### c) Teste, versões, promoção
- **Test Run** no builder (aba **Execution Trail** ao vivo; **History**; **Output**).
- **Evaluations**: **evaluation sets**; casos criados à mão ou direto de traces de execução (falha de produção vira caso de teste) [tipos de evaluator não confirmados — página 404].
- Boas práticas oficiais antes de publicar: 3–5 exemplos no prompt, ≥ 30 testes interativos, ≥ 30 casos de avaliação, nota ≥ 70% sem regressão, versão semântica com changelog, aprovação de segurança/ops/produto, canary ou divisão de tráfego, reavaliar em agenda.
- **Publish** → pacote no Orchestrator como process (versão do pacote), em uma **folder**; chamado de workflows pela activity **Run Job**, ou orquestrado no **Maestro**.
- Políticas de admin (Automation Ops) podem exigir nota mínima de confiabilidade, teto de tokens, faixa de temperatura antes de ir ao ar (blog 2025.10; fonte de marketing).

### d) Onde aparece o resultado; humano no circuito
- Saída estruturada do job (argumentos de saída) consumida pelo processo chamador; agentes conversacionais em chat/apps.
- **Action Center**: o escalonamento vira tarefa; o agente pausa; abrir a tarefa inicia um job na pasta do Action app (precisa de robô serverless ou máquina); a decisão do humano volta ao agente (Continue) ou encerra (End).

### e) Histórico / trace
- **Traces**: spans **Agent run** → **LLM call** → **Model run**, tool calls, guardrail checks (com tipo, severidade, escopo e ação tomada); hover mostra trecho de entrada/saída, clique mostra JSON completo; tokens e latência; selo de consumo por span (**Agent Units**, **Platform Units**, `AgenticPool.UnifiedTokens`) e seção **Usage** na aba Metadata; logs e erros por nó; cor por status (sucesso, falha, retry).
- Onde: Agent Builder (**Execution Trail**, **History**), **Agents → Instances** (run → trace + logs), job no **Orchestrator** (permissões `Logs.View` e `Jobs.View`), métricas no **Insights**.
- Retenção: 90 dias padrão; TTL de 1 ou 7 dias por tenant; feedback ou memória num span preservam o trace inteiro.
- **Audit log do AI Trust Layer**: cada interação LLM, visível por 60 dias; opção **Enable prompts saving for Audit?** = No grava só metadados ("Blocked by policy"), irreversível para o passado.

### f) Governança
- **AI Trust Layer policies** em **Automation Ops → Governance**: modelos permitidos, **PII masking** em trânsito (pseudonimiza antes do LLM; separado para Agents e GenAI activities; escopo texto/arquivo; categorias e limiar de confiança), auditoria.
- Identidade: o job roda com a conta de robô/credenciais da folder do Orchestrator; RBAC por folder [identidade específica do agente não confirmada].

---

## 6. AWS Bedrock Agents (e AgentCore) / Google Vertex AI (resumo)

### AWS
- **Atenção**: Bedrock Agents virou **Agents Classic**, em modo de manutenção, sem novos cadastros. O sucessor é o **Amazon Bedrock AgentCore** (Harness, Runtime, Memory, Gateway, Identity, Observability, Evaluations, Policy, Registry...).
- Agents Classic (o desenho que inspirou muitos): **Agent name**, **Agent description**, **Agent resource role** (papel IAM de serviço — a identidade do agente), **Select model**, **Instructions for the Agent**, **Additional settings** (**Code Interpreter**, **User input** = pode pedir mais informação, **KMS key**, **Idle session timeout** 30 min padrão), **Action groups**, **Knowledge bases**, **Guardrail details** (guardrail + versão), **Orchestration strategy**, **Multi-agent collaboration**. **Prepare** antes de testar.
- **Action group**: definido por **OpenAPI schema** ou **function details**; execução por **Lambda** ou **RETURN_CONTROL** (devolve ao app chamador executar); **user confirmation** por ação → o usuário responde **CONFIRM**/**DENY** (recomendado contra prompt injection).
- Versões: rascunho `DRAFT` + alias de teste `TSTALIASID`; **version** = snapshot imutável numerado; **alias** aponta para uma versão (o app chama o alias; reverter = apontar o alias para a versão anterior). **Pausa** (kill switch): `aliasInvocationState` = `REJECT_INVOCATIONS` / `ACCEPT_INVOCATIONS`.
- **Trace** por resposta (`enableTrace`): `agentId`, `agentVersion`, `agentAliasId`, `sessionId`, `callerChain`; passos **PreProcessingTrace**, **OrchestrationTrace** (com `rationale`, `invocationInput` — action group, apiPath, parâmetros, knowledge base —, `observation` — saída da ação, referências recuperadas, `ASK_USER`, `FINISH`), **PostProcessingTrace**, **RoutingClassifierTrace**, **GuardrailTrace** (`GUARDRAIL_INTERVENED`, avaliações de entrada e saída por política: tópicos, conteúdo, palavras, PII/regex), **FailureTrace** (`failureReason`); cada chamada de modelo com `usage.inputTokens`/`outputTokens`, temperatura, topP.
- AgentCore: **Policy** intercepta cada tool call no Gateway com regras determinísticas (linguagem compatível com Cedar); **Observability** em OpenTelemetry/CloudWatch; **Identity** compatível com IdPs (Entra, Okta, Cognito); **Registry** com fluxo de publicar/revisar/aprovar.

### Google
- Nome atual: **Gemini Enterprise Agent Platform** (antes Vertex AI Agent Builder / Agent Engine); agentes de código (ADK, LangGraph, LlamaIndex) implantados no **Agent Runtime**.
- **Agent Identity**: identidade própria por agente (`principal://TRUST_DOMAIN/NAMESPACE/AGENT_NAME`), políticas IAM allow/deny sobre ela; apagar o agente não remove as permissões (limpar à parte).
- **Tracing**: Cloud Trace, uma trace por consulta, spans (chamada LLM, tool) com início/fim, status, entradas e saídas; console **Deployments → instância → Traces** (Session view / Span view). Capturar conteúdo de mensagens exige flag e grava prompts e IDs de usuário.
- Guardrail: **Model Armor** (prompt injection, triagem de tool calls e respostas) [fonte: blog].

---

## Padrões comuns (o que quase todos têm)

1. **Agente = ficha declarativa**, não código: nome, descrição, instruções (system prompt), modelo, ferramentas, conhecimento, gatilho, identidade. Todos têm isso; Bedrock exige só papel + modelo + instruções para "preparar".
2. **A descrição é para a máquina**: a descrição da ferramenta (e do subagente/tópico) é o que o modelo usa para escolher. Todos os guias pedem descrição detalhada de tool e de cada input.
3. **Ferramentas tipadas** com entrada/saída em schema (OpenAPI, função, flow, CRUD de tabela, MCP). O agente não "cria" ação: escolhe entre as que o autor deu.
4. **Dois modos de disparo**: conversa (canal) e evento/agenda (registro criado/alterado, e-mail, recorrência). O evento chega como **payload** com dados + instrução específica.
5. **Identidade de execução explícita e escolhida**: "em nome de quem chama" (dynamic user, running user, principal propagation) vs. "identidade própria do agente" (AI user, Agent User, IAM role, Entra Agent ID, identidade técnica SAP). Recomendação comum: herdar o usuário + restringir a um subconjunto; identidade própria só quando precisa e com o mínimo.
6. **Permissão efetiva = interseção/limite**: role filtering (ServiceNow), interseção usuário∩agente (SAP), permission set vazio a preencher (Salesforce), DLP por conector (Microsoft). O limite é técnico, não a instrução ("não confie na instrução para impedir ação" — Microsoft).
7. **Aprovação humana por ação, não por agente**: Supervised/Autonomous por tool (ServiceNow), requireConfirmation por ação (AWS), escalation com outcome Continue/End (UiPath), Request for information / multistage approval (Microsoft). Ação de leitura roda solta; escrita/apagar/contatar/gastar pede humano.
8. **Pausa e retomada**: o run fica em estado "aguardando" (Input required, Waiting for user, tarefa no Action Center) e retoma com a resposta humana como novo input.
9. **Painel de teste ao lado da ficha**: conversar com o rascunho e ver o plano passo a passo (activity map, plan tracer, Timeline/Details, Execution Trail, trace no test window).
10. **Conjunto de avaliação em lote**: casos (entrada + esperado: ferramenta/subagente esperado, resposta esperada), notas por correspondência/semelhança/LLM-juiz, % de aprovação, histórico de runs; caso pode nascer de uma execução real que falhou.
11. **Rascunho → versão imutável → publicação/ativação**; o publicado é um ponteiro para uma versão (alias, published, active version), o que permite reverter.
12. **Ambientes separados** (sandbox/DEV → TEST → PRD) com pacote transportável (solution managed, pacote Orchestrator, update set, metadata) e configurações que precisam ser refeitas no destino.
13. **Trace por execução em árvore**: run → passos → chamada de modelo (prompt, tokens, latência) → tool call (entrada, saída, erro) → guardrail (interveio ou não), com status por nó e o "porquê" (rationale/reasoning).
14. **Lista de execuções** com quem/qual gatilho ("Automated"), canal, data, nº de passos, último passo, status, filtros por falha/bloqueio/aguardando; retenção definida (60–90 dias típicos) e exportação.
15. **Inventário central + interruptor**: registro de todos os agentes/modelos/MCP (AI Control Tower, SAP AI Agent Hub, AgentCore Registry, Entra agent registry) e meio de parar um agente sem apagá-lo (alias REJECT_INVOCATIONS, kill switch, Conditional Access).

## 5 diferenças relevantes

1. **Onde o agente mora**: na plataforma onde estão os dados (Salesforce, ServiceNow: agente dentro da instância, mesmas tabelas e permissões) vs. plataforma externa que alcança o sistema por conector/gateway (Microsoft via data gateway/RFC, UiPath via robô/conector, AWS/Google via API). A SAP fica no meio: runtime gerenciado no BTP, chegando ao S/4 pelo Agent Gateway com principal propagation.
2. **Determinismo**: Salesforce (Agent Script) e Microsoft standard harness (topics) põem trilhos explícitos; ServiceNow e UiPath confiam no orquestrador LLM + limites por tool; AWS/Google dão o loop e deixam a lógica no código.
3. **Identidade padrão**: ServiceNow herda quem invoca (dynamic user); Microsoft usa a credencial do autor para triggers (risco documentado); Salesforce usa um Agent User dedicado para visitantes; AWS usa um papel IAM de serviço; SAP faz interseção usuário∩agente.
4. **Onde fica o humano**: inbox de tarefas dedicada (UiPath Action Center), aprovação no fluxo (Microsoft agent flows), confirmação inline na conversa (AWS, ServiceNow supervised), transferência para atendente (Salesforce Omni-Channel). Só UiPath tem "caixa de entrada" de tarefas do agente como peça central.
5. **Custo e telemetria**: UiPath mostra consumo por span (Agent Units); AWS dá tokens por chamada no trace; Microsoft cobra por mensagem/execução (Copilot Credits) sem custo no mapa; Salesforce guarda tudo no Data 360 (custo discutido); ServiceNow em tabelas de log da instância.

---

## Fontes

Microsoft Copilot Studio
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/authoring-review-activity
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/authoring-triggers-about
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/guidance/autonomous-agents
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/fundamentals-get-started
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/harnesses-overview
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/admin-data-loss-prevention
- https://learn.microsoft.com/microsoft-copilot-studio/analytics-agent-evaluation-create
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-intro
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/analytics-agent-evaluation-multi-turn
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/flows-request-for-information
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/flows-advanced-approvals
- https://learn.microsoft.com/microsoft-copilot-studio/guidance/alm
- https://learn.microsoft.com/en-us/microsoft-copilot-studio/admin-use-entra-agent-identities
- https://learn.microsoft.com/en-in/training/modules/secure-access-entra-agent-identity/3-configure-agent-conditional-access-policy
- https://learn.microsoft.com/en-us/azure/sap/microsoft-ai/copilot-studio/architecture-on-premises-data-gateway
- https://learn.microsoft.com/en-us/connectors/saperp/

Salesforce Agentforce (help.salesforce.com e developer.salesforce.com recusaram leitura automática)
- https://developer.salesforce.com/docs/einstein/genai/guide/agent-script.html
- https://developer.salesforce.com/docs/ai/agentforce/guide/ascript-reference.html
- https://developer.salesforce.com/docs/ai/agentforce/guide/otel-api.html
- https://developer.salesforce.com/docs/ai/agentforce/guide/trust.html
- https://developer.salesforce.com/sample-apps/agent-script-recipes/architectural-patterns/escalation-patterns
- https://trailhead.salesforce.com/content/learn/modules/agentforce-agent-testing/view-test-results
- https://trailhead.salesforce.com/content/learn/modules/agentforce-agent-testing/trust-your-agents
- https://trailhead.salesforce.com/content/learn/projects/quick-start-create-employee-agents-in-agentforce/grant-access-and-use-the-agents
- https://trailhead.salesforce.com/content/learn/modules/the-einstein-trust-layer/follow-the-response-journey
- https://trailhead.salesforce.com/content/learn/modules/agentforce-deployment-quick-look/set-up-the-messaging-connection
- https://www.salesforce.com/blog/agentforce-observability/
- https://www.salesforce.com/agentforce/levels-of-determinism/
- https://engineering.salesforce.com/architecting-ai-agent-auditing-systems-in-agentforce-overcoming-data-cloud-and-kafka-integration-challenges/
- https://www.salesforceben.com/agentforce-permissions-explained-agent-users-access-and-security/ (secundária)
- https://developer.salesforce.com/workshops/agentforce-workshop/employee-agents/2-standard-actions

ServiceNow
- https://www.servicenow.com/docs/r/intelligent-experiences/enable-ai-experiences/exploring-ai-agents.html
- https://www.servicenow.com/docs/r/intelligent-experiences/enable-ai-experiences/aia-security-implementation.html
- https://www.servicenow.com/docs/r/intelligent-experiences/add-tool-aia-new.html
- https://www.servicenow.com/docs/r/intelligent-experiences/test-ai-agent.html
- https://www.servicenow.com/docs/r/intelligent-experiences/execute-aia-eval.html
- https://servicenow.github.io/sdk/api/aiagent-api
- https://unpkg.com/@servicenow/sdk@4.7.1/docs/guides/building-ai-agents-guide.md
- https://www.servicenow.com/community/now-assist-for-creator-forum/is-there-a-dedicated-log-table-for-ai-agent-runs/m-p/3321329 (comunidade)
- https://www.servicenow.com/community/ceg-ai-coe-articles/a-field-guide-to-evaluating-analyzing-and-debugging-ai-agents-on/ta-p/3545229 (comunidade)
- https://www.servicenow.com/products/ai-control-tower.html (produto)

SAP Joule Studio
- https://developers.sap.com/tutorials/joulestudio-agent-create
- https://developers.sap.com/tutorials/joulestudio-document-grounding.html
- https://architecture.learning.sap.com/docs/ref-arch/219c07
- https://architecture.learning.sap.com/docs/ref-arch/d2ba1e
- https://architecture.learning.sap.com/docs/ref-arch/98efa0
- https://architecture.learning.sap.com/docs/ai-native-north-star-architecture/frequently-asked-questions
- https://www.sap.com/products/technology-platform/joule-studio-agent-builder.html
- https://nhimg.org/sap-joule-security-guide (secundária)

UiPath
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/agent-traces
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/agent-escalations
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/agent-prompts
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/best-practices-for-publishing-and-deploying-agents
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/out-of-the-box-guardrails
- https://docs.uipath.com/agents/automation-cloud/latest/user-guide/tool-guardrails
- https://docs.uipath.com/automation-cloud/Automation-cloud/latest/admin-guide/about-ai-trust-layer
- https://docs.uipath.com/automation-ops/automation-cloud/latest/USER-GUIDE/settings-for-ai-trust-layer-policies
- https://www.uipath.com/blog/product-and-updates/agentic-enterprise-governance-and-security-2025-10-release (marketing)

AWS e Google
- https://docs.aws.amazon.com/bedrock/latest/userguide/agents-create.html
- https://docs.aws.amazon.com/bedrock/latest/userguide/deploy-agent.html
- https://docs.aws.amazon.com/bedrock/latest/userguide/agents-deploy.html
- https://docs.aws.amazon.com/bedrock/latest/userguide/trace-events.html
- https://docs.aws.amazon.com/bedrock/latest/userguide/agents-userconfirmation.html
- https://docs.aws.amazon.com/bedrock-agentcore/latest/devguide/what-is-bedrock-agentcore.html
- https://docs.cloud.google.com/agent-builder/agent-engine/manage/tracing
- https://docs.cloud.google.com/gemini-enterprise-agent-platform/scale/runtime/agent-identity
- https://docs.cloud.google.com/iam/docs/agent-identity-overview

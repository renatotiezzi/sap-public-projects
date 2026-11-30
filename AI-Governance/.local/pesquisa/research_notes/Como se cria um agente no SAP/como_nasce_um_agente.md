# Como nasce um agente no SAP: os três caminhos, de ponta a ponta

Pesquisa de 27/11/2026. Fontes oficiais da SAP primeiro, cada uma com a data. O que não confirmei está marcado **não confirmado**.

## Resumo (8 linhas)

1. **Joule Studio é o caminho da SAP:** cria-se no navegador (low-code) ou no IDE com a CLI `jl` e um agente de código (Claude Code ou OpenCode), e o agente roda no runtime gerenciado pela SAP, não no S/4.
2. Hoje convivem duas edições: a **classic edition**, dentro do SAP Build (Lobby, Control Tower, ambientes privado e compartilhado), e a **nova Joule Studio**, anunciada no Sapphire (13/05/2026) e no TechEd (27/10/2026), acessada pelo Joule Work e baseada em intenção.
3. O agente define nome, descrição, expertise, instruções, as configurações do modelo e as ferramentas: skills, documentos, servidores MCP e A2A. Uma skill chama o S/4 por uma **action** (um OData embrulhado) através de um **destino do BTP**, com Cloud Connector no on-premise.
4. **LLM:** o modelo vem do Generative AI Hub (SAP AI Core). A SAP diz "mais de 70 modelos", e o agente tem um campo "Model Settings". A lista exata por agente: **não confirmado**.
5. **Custo:** o design-time é grátis (fair use), e o runtime de agentes custom é grátis até 31/12/2026, com o consentimento do admin no Joule Admin Center. Depois disso, cobra-se pelo consumo (BTPEA/AI Units), e o preço de 2027 não foi publicado.
6. **ABAP AI SDK + ISLM:** é o LLM chamado de dentro do S/4. Vem de série no S/4HANA 2025 (PCE e on-premise), por TCI no 2023 e também no BTP ABAP Environment e no Public Cloud. Exige uma instância própria do AI Core. O tool calling nativo: **não confirmado** na documentação oficial.
7. **ABAP chamando direto a Anthropic ou a OpenAI** por SM59/HTTPS é tecnicamente possível, e há bibliotecas da comunidade e SDKs do Google e da Microsoft. É código Z sob responsabilidade do cliente, e a SAP não dá suporte ao LLM.
8. A **API Policy v.4.2026a** (§2.2.2) proíbe o uso de APIs SAP por IA que "planeja, seleciona ou executa sequências de chamadas", exceto pelas arquiteturas endossadas pela SAP. Um agente ABAP→LLM externo que escolhe sozinho quais APIs chamar cai nessa zona cinzenta.

---

## 1. Joule Studio / Joule Agents (o caminho principal da SAP)

### Onde se cria
- **Classic edition (SAP Build):** no SAP Build Lobby, num projeto "Joule agent and skill"; dentro dele, *Create > Joule Agent*. ([developers.sap.com — Use Joule Studio, Classic Edition to Create an Agent, sem data](https://developers.sap.com/tutorials/joulestudio-agent-create))
- **Pré-requisitos da classic:**
  - os entitlements de SAP Build Process Automation (build_default), Joule (standard) e SAP Cloud Identity Services; o Joule Booster no cockpit;
  - a ativação de "Generative AI" e "Agent Builder" no Control Tower ([community.sap.com — Activate Joule Studio in 5 Simple Steps](https://community.sap.com/t5/technology-blog-posts-by-sap/activate-joule-studio-in-5-simple-steps/ba-p/14252945); só o trecho da busca, a página recusou a leitura);
  - o Agent Builder está em GA desde 19/12/2025 ([community.sap.com — Agent builder GA](https://community.sap.com/t5/artificial-intelligence-blogs-posts/agent-builder-in-joule-studio-is-now-generally-available-build-your-own/ba-p/14289282)).
- **Nova Joule Studio (2026):**
  - nasce de "intent-based development": descreve-se o objetivo em linguagem natural, e ela gera o PRD, a especificação, o esqueleto de código, os testes e um preview, usando o Signavio, o SAP Knowledge Graph, o LeanIX e os SAP Domain Models ([news.sap.com, 13/05/2026](https://news.sap.com/2026/05/new-joule-studio-enterprise-scale-agentic-development/));
  - é acessada pelo **Joule Work** ([news.sap.com, 27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/)).
- **Dois fluxos na nova edição:**
  - **Low-code:** o builder no navegador.
  - **Pro-code:** o IDE local com a CLI `jl` e um agente de código (Claude Code ou OpenCode) ligado por MCP; as "IBD skills" vêm num pacote NPM. ([architecture.learning.sap.com — Joule Studio, atualizado em 25/10/2026](https://architecture.learning.sap.com/docs/ref-arch/d2ba1e))
- **"Joule Studio 2.0":**
  - a documentação oficial fala em "Joule Studio 1.0" ao tratar das implantações antigas ([What is Joule, PDF de 20/10/2026](https://help.sap.com/doc/75f5965fbb514fbcb89f1e47c094ea3f/CLOUD/en-US/9d8c0ef2443b49f993a27de8f38f83af.pdf));
  - a SAP News diz "new Joule Studio";
  - o nome "2.0" aparece só em posts da comunidade e de parceiros ([community.sap.com — Joule Studio 2.0 with JEV](https://community.sap.com/t5/technology-blog-posts-by-sap/joule-studio-2-0-with-jev-at-the-decision-boundary-for-autonomous/ba-p/14490897)).
  - **Não confirmado** como nome oficial.

### O que se define no agente
- **Nome** e **descrição de negócio:** o Joule usa a descrição para decidir quando acionar o agente ([developers.sap.com, tutorial da classic](https://developers.sap.com/tutorials/joulestudio-agent-create)).
- **Expertise** (o resumo do que faz), **Instructions** (as regras de comportamento) e **Additional Context** (o tom e o estilo) ([mesmo tutorial](https://developers.sap.com/tutorials/joulestudio-agent-create)).
- **Model Settings:** o LLM e os parâmetros padrão, mais os "Agent Execution Steps" de pré e pós-processamento ([mesmo tutorial](https://developers.sap.com/tutorials/joulestudio-agent-create)).
- **Ferramentas (Add Tool):**
  - **Joule Skill** ([mesmo tutorial](https://developers.sap.com/tutorials/joulestudio-agent-create));
  - **Documents**, o grounding por um pipeline do Document Grounding do AI Core (extended) com um object store ([developers.sap.com — Joule Studio document grounding](https://developers.sap.com/tutorials/joulestudio-document-grounding.html));
  - **Servidores MCP:** pelo destino do BTP, só HTTPS "streamable", com a propriedade `sap-joule-studio-mcp-server = true` e a URL sem terminar em `/mcp` ([help.sap.com — Add MCP Servers to Your Joule Agent](https://help.sap.com/docs/Joule_Studio/45f9d2b8914b4f0ba731570ff9a85313/3d9dfad0bc39468292d508f0808a12fe.html); só o trecho da busca, a página não renderizou);
  - na nova edição, a Joule Studio **gera um servidor MCP a partir de uma API OData ou REST existente**, implanta no runtime gerenciado e o anexa como fonte de ferramentas ([architecture.learning.sap.com, 25/10/2026](https://architecture.learning.sap.com/docs/ref-arch/d2ba1e)).
- **Outros agentes:**
  - o A2A é o padrão da SAP para a colaboração entre agentes ([architecture.learning.sap.com — Build AI Agents, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents));
  - um agente de terceiros chama um Joule Agent pelo **agent gateway**, por A2A e MCP ([news.sap.com, 27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/));
  - o "agente como ferramenta de outro agente" dentro do builder: **não confirmado**.
- **Workflows e regras** do SAP Build Process Automation também entram como ferramentas ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)).
- **n8n:** os workflows do n8n rodam dentro da Joule Studio, por enquanto só para quem está no early adopter ([news.sap.com, 27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/)).

### Skill × action, e como a action chama o S/4
- **A skill** é um fluxo determinístico feito na Joule Studio: parâmetros de entrada e de saída, actions, lógica condicional e template de resposta. Nas actions de criar, alterar e apagar, recomenda-se um passo de confirmação. ([architecture.learning.sap.com — Joule Skills, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/joule-skills))
- **A action** é uma chamada de API: um "Action Project" embrulha a API OData ou REST do sistema SAP ou não SAP ([mesma página](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/joule-skills)).
- **A cadeia que a SAP descreve:** o agente chama as suas skills, as skills disparam as SAP Build Actions, e estas chamam o OData do S/4 pelo destino do BTP configurado ([SAP Service Request Agent — Configuration Guide, api.sap.com](https://api.sap.com/odata/1.0/catalog.svc/Files('SAP_Service_Request_Agent_Configuration_Guide')/$value); só o trecho da busca).
- **A preparação no BTP:**
  - o destino no cockpit (*Connectivity > Destinations*);
  - no SAP Build, *Control Tower > Destinations*, liga-se o destino aos ambientes;
  - no teste, escolhe-se o ambiente privado e o destino ([developers.sap.com, tutorial da classic](https://developers.sap.com/tutorials/joulestudio-agent-create)).
- **On-premise ou PCE:** o destino tem `ProxyType = OnPremise` e passa pelo **Cloud Connector**, pelo host virtual.
- **Com o usuário de quem:**
  - o destino de runtime do Joule para o S/4HANA PCE, `S4HANA_PCE_SSO`, diz "Principal Propagation is supported", ou seja, o S/4 vê o **usuário final**;
  - o destino de leitura do conteúdo do FLP usa um **usuário técnico** com autenticação básica ("Principal Propagation is not supported");
  - fonte: [Integrating Joule with SAP Solutions, Integration Guide, PDF de 18/11/2026, §4.3](https://help.sap.com/doc/de3af3c0f81642dbaa4d36172ed57a72/CLOUD/en-US/79bfc83ab386450c8cd9c7937ce26a3a.pdf).
- **A principal propagation no Cloud Connector:** o certificado X.509 e o mapeamento para o usuário do backend ([learning.sap.com — Setting Up Cloud Connector for Principal Propagation](https://learning.sap.com/learning-journeys/Setting-Up-SAP-Build-Work-Zone-standard-edition-and-SAP-Mobile-Start-with-SAP-S-4HANA/setting-up-cloud-connector-for-principal-propagation)).
- **Atenção nas ferramentas MCP:** a tabela de autenticação do MCP na Joule Studio marca a principal propagation como **não suportada**, então o MCP entra com um usuário técnico ou OAuth ([help.sap.com — Add MCP Servers](https://help.sap.com/docs/Joule_Studio/45f9d2b8914b4f0ba731570ff9a85313/3d9dfad0bc39468292d508f0808a12fe.html); só o trecho da busca). Que valha também para os MCP gerados pela nova edição: **não confirmado**.
- **No Public Cloud:** o Joule usa o cenário de comunicação **SAP_COM_0882** (Joule Integration) e o SAP_COM_0193 ([Integration Guide, 18/11/2026, §4.4](https://help.sap.com/doc/de3af3c0f81642dbaa4d36172ed57a72/CLOUD/en-US/79bfc83ab386450c8cd9c7937ce26a3a.pdf)).

### Onde roda o agente
- **Low-code:** num "managed runtime on SAP AI Core", com metering, tracing e segurança ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)).
- **O novo runtime da Joule Studio:**
  - é gerenciado pela SAP: configuração, cluster, storage e acesso aos modelos, sem infraestrutura do cliente;
  - cada agente fica isolado num sandbox **NVIDIA OpenShell**;
  - a memória de longo prazo no HANA Cloud está no futuro ("will be equipped");
  - fonte: [news.sap.com, 13/05/2026](https://news.sap.com/2026/05/new-joule-studio-enterprise-scale-agentic-development/).
- **Antes do runtime gerenciado:** o runtime ficava no BTP do cliente, com destinos e Cloud Connector a cargo dele ([The New Stack, maio/2026](https://thenewstack.io/sap-joule-studio-managed-agents/); só o trecho da busca).
- **Subconta:**
  - na classic, a subconta do cliente que tem SAP Build + Joule (e o AI Core, que pode ficar em outra subconta) ([community.sap.com, guia de ativação](https://community.sap.com/t5/technology-blog-posts-by-sap/activate-joule-studio-in-5-simple-steps/ba-p/14252945); trecho);
  - na nova, a implantação é "one-click deployment from Joule Studio into an SAP-managed sub-account" (trecho de um post da SAP na comunidade). Os detalhes: **não confirmado**.
- **Pro-code:**
  - no SAP Business AI Platform (o novo nome do BTP), em Cloud Foundry ou Kyma ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents));
  - ou no runtime gerenciado, com `jl solution deploy` ([architecture.learning.sap.com, 25/10/2026](https://architecture.learning.sap.com/docs/ref-arch/d2ba1e)).
- **O runtime do Joule** é SaaS no BTP, na subconta do Joule com o Build Work Zone, e o usuário chega por ele ([Integration Guide, 18/11/2026, cap. 3](https://help.sap.com/doc/de3af3c0f81642dbaa4d36172ed57a72/CLOUD/en-US/79bfc83ab386450c8cd9c7937ce26a3a.pdf)).
- **Dentro do S/4 não roda nada do agente:**
  - o S/4 recebe as chamadas OData pelo destino;
  - expõe o conteúdo do FLP ao BTP (SAP_COM_0647 no Public Cloud);
  - liga o plug-in do Joule num target mapping do FLP para o ícone aparecer;
  - fonte: [Integration Guide, 18/11/2026, §4.3 e §4.4](https://help.sap.com/doc/de3af3c0f81642dbaa4d36172ed57a72/CLOUD/en-US/79bfc83ab386450c8cd9c7937ce26a3a.pdf).

### Qual LLM
- **"Mais de 70 modelos de IA"** para escolher na Joule Studio ([news.sap.com, 27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/)).
- **Os modelos vêm do Generative AI Hub** (SAP AI Core):
  - Azure OpenAI, AWS Bedrock, Google Vertex e outros, com o orchestration service (grounding, masking, filtros) ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents));
  - modelos de fronteira de Mistral, OpenAI, Gemini e Anthropic, mais os SAP-RPT-1 (tabulares) ([news.sap.com — release highlights Q4 2025, jan/2026](https://news.sap.com/2026/01/sap-business-ai-release-highlights-q4-2025/); só o trecho da busca).
- **Claude:**
  - a SAP e a Anthropic anunciaram o Claude como "primary reasoning and agentic capability" no portfólio, junto com o Joule ([news.sap.com, 12/05/2026](https://news.sap.com/2026/05/sap-anthropic-to-bring-claude-sap-business-ai-platform/));
  - são planos anunciados, sem data de GA.
- **O cliente escolhe?**
  - o agente tem o campo "Model Settings" ([tutorial da classic](https://developers.sap.com/tutorials/joulestudio-agent-create));
  - os modelos oferecidos nesse campo e se dá para trazer um modelo próprio: **não confirmado**.
  - O Joule "padrão" (o assistente) usa os modelos que a SAP escolhe: **não confirmado** na documentação oficial.

### Como se publica (ciclo de vida)
- **Classic:**
  - testa-se num **ambiente privado**; depois *Release* gera a versão (1.0.0) e *Deploy* leva a um **ambiente compartilhado**, com o mapeamento dos destinos;
  - a SAP recomenda **dois ambientes compartilhados**: um de teste, com o "expor ao Joule" desligado, e um de produção, com ele ligado, em que "all projects in the environment are made available in production to people with permission to this environment";
  - fonte: [developers.sap.com — Joule Studio CodeJam 9, release & deploy](https://developers.sap.com/tutorials/joule-studio-codejam-9-release-deploy.html).
- **Classic, o teste e a produção** ([architecture.learning.sap.com — Joule Skills, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/joule-skills)):
  - "standalone" é o teste, isolado do Joule de produção;
  - "shared" é a produção e exige o entitlement do Joule.
- **Nova edição, Git:**
  - o projeto ligado ao GitHub, GitLab ou Bitbucket;
  - a promoção para produção por um portão de aprovação no Git, em que o admin dispara o empacotamento e a implantação;
  - fonte: posts da comunidade (só o trecho da busca); o exercício 4 do [TechEd AD161](https://github.com/SAP-samples/teched2026-AD161) é "Push your agentic solutions to git and promote to production".
- **Nova edição, o registro no Joule:** é automático. A implantação cria os artefatos do Joule (scenarios, dialog functions) e registra o agente no catálogo ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)).
- **CTMS:** **não confirmado.** Não achei documento oficial que transporte os agentes ou as skills da Joule Studio pelo Cloud Transport Management; a promoção que achei é por ambiente e por Git.
- **Joule Preview Landscape:** o ambiente em que o cliente valida as atualizações de conteúdo e de framework do Joule antes de chegarem à produção ([Integration Guide, 18/11/2026, cap. 2](https://help.sap.com/doc/de3af3c0f81642dbaa4d36172ed57a72/CLOUD/en-US/79bfc83ab386450c8cd9c7937ce26a3a.pdf)).
- **Quem usa e como chama:**
  - o usuário que tem permissão no ambiente;
  - ele chama em linguagem natural no Joule: no Work Zone, no FLP do S/4, no SuccessFactors, no Joule Work e até no Microsoft 365 Copilot;
  - o Joule decide pela descrição do agente;
  - fontes: [architecture.learning.sap.com — Joule Skills](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/joule-skills) e [What is Joule, 20/10/2026, cap. 7](https://help.sap.com/doc/75f5965fbb514fbcb89f1e47c094ea3f/CLOUD/en-US/9d8c0ef2443b49f993a27de8f38f83af.pdf).
- **Governança depois da implantação:**
  - o SAP AI Agent Hub (no LeanIX);
  - a observabilidade de comportamento, de modelo e de gasto;
  - o Cloud ALM para uso e custo;
  - fontes: [news.sap.com, 13/05/2026](https://news.sap.com/2026/05/new-joule-studio-enterprise-scale-agentic-development/) e [27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/).

### O código (pro-code)
- **O SAP Cloud SDK for AI** (Java, Python, JS/TS) dá acesso ao Generative AI Hub e ao orchestration, com adaptadores LangChain. Frameworks aceitos: LangGraph, AG2, CrewAI, Smolagents, Google ADK e Pydantic AI. ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents))
- **"Bring Your Own Agent" (code-based agents)** ([architecture.learning.sap.com, 26/10/2026](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)):
  - o agente expõe um endpoint **A2A server**, e um Joule Scenario o chama;
  - a chamada síncrona responde em até 60 s; há callback assíncrono e contexto multi-turno;
  - a página oficial existe: [help.sap.com — Code-Based Agents (Bring Your Own Agent)](https://help.sap.com/docs/joule/joule-development-guide-ba88d1ec6a1b442098863d577c19b0c0/code-based-agents-bring-your-own-agent?locale=en-US) (o conteúdo não renderizou na leitura).
- **O Agent Gateway de entrada:**
  - o endpoint A2A público gerenciado pela SAP (A2A 0.3.0, HTTP+JSON), autenticado por tokens App2App do IAS;
  - na data da página, "not yet GA" ([mesma página](https://architecture.learning.sap.com/docs/golden-path/ai-golden-path/build-and-deliver/build-ai-agents)).
- **A nova Joule Studio pro-code:**
  - `jl` + Claude Code ou OpenCode, `jl solution deploy` e o registro automático ([architecture.learning.sap.com, 25/10/2026](https://architecture.learning.sap.com/docs/ref-arch/d2ba1e));
  - aceita LangChain, Pydantic AI e LlamaIndex, e a extensão no VS Code ou no Cursor ([news.sap.com, 13/05/2026](https://news.sap.com/2026/05/new-joule-studio-enterprise-scale-agentic-development/)).
- **Exemplos da SAP:**
  - [SAP-samples/codejam-code-based-agents](https://github.com/SAP-samples/codejam-code-based-agents): Python ou JS, implantação no Kyma e orquestração pelo Joule;
  - [SAP-samples/joule-a2a-agent-toolkit](https://github.com/SAP-samples/joule-a2a-agent-toolkit/): A2A no Cloud Foundry com LangGraph + GenAI Hub; **arquivado em 17/11/2026**.

### Custo e licença
- **Runtime grátis até 31/12/2026:**
  - "Custom Agent in Joule is currently available as a free promotional feature until December 31, 2026";
  - o Customer Administrator precisa dar o **consentimento uma vez** no Joule Admin Center; sem ele, a implantação fica bloqueada;
  - fonte: [What is Joule, PDF de 20/10/2026, Joule Admin Center for Custom Agent](https://help.sap.com/doc/75f5965fbb514fbcb89f1e47c094ea3f/CLOUD/en-US/9d8c0ef2443b49f993a27de8f38f83af.pdf).
- **O que o TechEd disse:** grátis "through December 2026 … for select customers", e o design-time grátis com limites de fair use ([news.sap.com, 27/10/2026](https://news.sap.com/2026/10/sap-teched-ai-developers-build-what-matters-autonomous-execution/)).
- **Depois de 2026:**
  - o consumo (compute, storage, transações e tokens) é cobrado pelo **BTPEA**;
  - agentes custom por passo: Basic 0,005, Standard 0,01 e Advanced 0,025 AI Units;
  - agentes entregues pela SAP: 0,02 AI Units por ação;
  - fonte: [sap.com — SAP AI plans and pricing](https://www.sap.com/products/artificial-intelligence/pricing.html) (só o trecho da busca; a página recusou a leitura).
  - O preço de 2027: **não confirmado**.
- **Capacity units:** o AI Core extended (Generative AI Hub) é cobrado em capacity units, pela calculadora do Discovery Center ([sap.com — generative AI hub](https://www.sap.com/cz/products/artificial-intelligence/generative-ai-hub.html); trecho). A SAP sinaliza que boa parte das capacidades que hoje usam AI Units vai para o "Base AI" sem custo extra (trecho da página de preços): **não confirmado** no detalhe.

---

## 2. O ABAP chamando o LLM (dentro do próprio S/4)

### ABAP AI SDK + ISLM: o que é e em quais releases
- **O ABAP AI SDK:**
  - é uma biblioteca de reuso no ABAP que dá acesso à IA generativa via **ISLM**;
  - o ISLM gerencia o **Intelligent Scenario** e o **Intelligent Scenario Model**, objetos transportáveis que guardam o LLM e a versão escolhidos;
  - fonte: [SAP ISLM Hands-on (sap-clm-sl.github.io)](https://sap-clm-sl.github.io/ISLM/ISLM_with_SAPGenAI/overview).
- **Onde existe:**
  - S/4HANA Cloud Private Edition e on-premise **de série a partir do 2025**; nos releases anteriores, por TCI (SAP Note 3513374);
  - também no **SAP BTP ABAP Environment** e no **S/4HANA Cloud Public Edition**;
  - fonte: [community.sap.com — Developing AI Enabled Applications with ABAP AI SDK](https://community.sap.com/t5/artificial-intelligence-blogs-posts/developing-ai-enabled-applications-with-abap-ai-sdk-powered-by-islm/ba-p/14252514) (trecho).
- **O tutorial oficial:**
  - exige o "SAP S/4HANA 2023 or higher";
  - as notas são 3513374, 3490653, 3668194, 3682148 e 3700379;
  - o bgRFC (`ISLM_QBGRFC_INBOUND_DEST`) e o papel SAP_BR_ANALYTICS_SPECIALIST;
  - fonte: [developers.sap.com — abap-islm-setup-prepare](https://developers.sap.com/tutorials/abap-islm-setup-prepare.html).
- **Licença:** o cliente precisa de uma **instância própria do SAP AI Core** ([community.sap.com — Joule speaks ABAP!](https://community.sap.com/t5/technology-blog-posts-by-sap/joule-speaks-abap/ba-p/14018226); trecho).
- **2602:** as RAP recommendations com IA via SDK estão no BTP ABAP Environment 2602 e no S/4HANA Cloud 2602 ([community.sap.com — Business AI in ABAP Cloud, Part 2](https://community.sap.com/t5/technology-blog-posts-by-sap/business-ai-in-abap-cloud-embedding-ai-with-the-abap-ai-sdk-part-2/ba-p/14501649); trecho).

### Como se configura (on-premise e PCE)
1. **No BTP:** a instância do AI Core (extended) e do AI Launchpad; a service key.
2. **No S/4:**
   - o **cliente OAuth 2.0** (client credentials) para o ISLM se autenticar no AI Core;
   - o **destino HTTP no SM59** apontando para a API do AI Core, que o ISLM usa;
   - opcional: o mTLS por certificado;
   - fontes: [developers.sap.com — abap-islm-setup-oauth](https://developers.sap.com/tutorials/abap-islm-setup-oauth.html) e [abap-islm-setup-mtls](https://developers.sap.com/tutorials/abap-islm-setup-mtls.html).
3. **O mapeamento cenário → conexão:** pela transação `ISLM_CONN_MAP` ([sap-clm-sl.github.io — connection](https://sap-clm-sl.github.io/ISLM/ISLM_with_SAPGenAI/connection); trecho).
4. **O cenário e o modelo:**
   - nos apps F4469 (Intelligent Scenarios) e F4470 (Intelligent Scenario Management), cria-se o INTS do tipo *Side-by-Side*, "Generative AI";
   - cria-se o INTM, em que se **escolhe o provedor e o modelo** da lista suportada;
   - publica-se, implanta-se no AI Core e ativa-se "For All";
   - fonte: [developers.sap.com — abap-islm-simple-genai-scenario](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html).
5. **No código:**
   - `cl_aic_islm_compl_api_factory=>get( )->create_instance( islm_scenario = ... )`;
   - `create_message_container`, `set_system_role`, `add_user_message` e `execute_for_messages( )->get_completion( )`;
   - o LLM **não está no código**, e sim no INTM;
   - fontes: [mesmo tutorial](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html) e [SAP-samples/abap-cheat-sheets — 30_Generative_AI](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/30_Generative_AI.md) (o template de prompt com `cl_aic_islm_prompt_tpl_factory` e a contagem de tokens).
6. **Orchestration e grounding:** há os tutoriais do orchestration service e de grounding a partir do ABAP ([developers.sap.com — abap-islm-orchestration-grounding-consumption](https://developers.sap.com/tutorials/abap-islm-orchestration-grounding-consumption.html)).

### Tool calling / function calling
- **O cheat sheet oficial** não menciona tool calling ([abap-cheat-sheets](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/30_Generative_AI.md)).
- **A página do help sobre o orchestration a partir do ABAP** diz que nem todos os recursos da completion API estão disponíveis na Orchestration API, e o function calling aparece como limitação ([help.sap.com — Utilization of the Orchestration Service](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/utilization-of-orchestration-service-of-generative-ai-hub); só o trecho da busca).
- **Um post na comunidade** descreve um agente ABAP que registra ferramentas como "function schemas" do SDK e chama `EXECUTE_FOR_MESSAGES`, com duas limitações: o SDK usa Chat Completions, e o streaming funciona sem tool calls (trecho da busca, post não localizado para leitura).
- **Veredito:** tool calling nativo no ABAP AI SDK é **não confirmado** na documentação oficial.
- **Por fora do ABAP:** o orchestration do Generative AI Hub tem tool calling nos SDKs Python e JS ([help.sap.com — Orchestration Service V2 API](https://help.sap.com/doc/generative-ai-hub-sdk/CLOUD/en-US/_reference/orchestration-service2.html)), e o V1 será descontinuado em outubro de 2026.

### "Agente em ABAP" da SAP
- **O que a SAP chama de "agentic ABAP" é para o desenvolvedor**, não para o processo de negócio:
  - o **ABAP MCP Server**, em GA anunciado no Sapphire 2026, expõe ao Claude Code, ao Copilot e ao Amazon Q a leitura e escrita de objetos, os transportes e o syntax check;
  - o **Joule for Developers, ABAP AI**, tem os agentes de conversão de custom code;
  - fonte: [rotecodefraktion.de, 13/05/2026](https://www.rotecodefraktion.de/en/blog/abap-mcp-server-agentic-ai-sapphire-2026/), que cita "Entering the New Era of Agentic AI for ABAP Development" (SAP Community, 12/05/2026).
- **O Joule for Developers ABAP AI:**
  - chega ao PCE (releases 2021+) no Q2/2026;
  - é cobrado por consumo em AI Units;
  - **exclui o on-premise puro sem conectividade com a nuvem** ([mesma fonte](https://www.rotecodefraktion.de/en/blog/abap-mcp-server-agentic-ai-sapphire-2026/); fonte secundária).
- **Um framework oficial da SAP para escrever "agentes de negócio" em ABAP** (loop de raciocínio + ferramentas rodando no S/4): **não achei.** O caminho da SAP para o agente de negócio é a Joule Studio.

---

## 3. O caminho alternativo, sem o BTP: um job ABAP chamando a Anthropic ou a OpenAI

### É tecnicamente possível?
- **Sim.** É uma chamada HTTPS de saída: destino SM59 tipo G para `api.anthropic.com` ou `api.openai.com`, certificado na STRUST e `CL_HTTP_CLIENT`, rodando num job (SM36). Isso é ABAP padrão; não achei um guia oficial da SAP para esse caso específico.
- **Exemplos da comunidade:**
  - [abap-ai/llm_client](https://github.com/abap-ai/llm_client): OpenAI, **Anthropic**, Azure OpenAI, Gemini, Bedrock, Ollama e outros; **tool calling** suportado; 7.52 e ABAP 2022; MIT; Beta; **arquivado em 31/05/2026**. Recomenda autenticação suportada pelo SM59 e um API gateway para mapear a credencial.
  - [abap-ai/llm_agent](https://github.com/abap-ai/llm_agent): o framework de agente sobre o llm_client, fundido nele; arquivado em 17/02/2025.
- **SDKs de hyperscaler (não da SAP):**
  - o **Google ABAP SDK for Google Cloud** (on-premise ou qualquer nuvem, v1.15) tem function calling que **chama function modules SAP automaticamente** (`set_auto_invoke_sap_function`) e uma classe para o **Claude** via Vertex (`/GOOG/CL_MODEL_CLAUDE`) ([docs.cloud.google.com — Use SAP function calling](https://docs.cloud.google.com/sap/docs/abap-sdk/on-premises-or-any-cloud/latest/vertex-ai-sdk/use-function-calling));
  - o [Microsoft AI SDK for SAP ABAP](https://microsoft.github.io/aisdkforsapabap/docs/working-with-sdk/chat_completions) tem chat completions no Azure OpenAI e na OpenAI, e a documentação é antiga (APIs de 2023).

### O que a SAP diz
- **A API Policy (texto oficial)** ([SAP API Policy v.4.2026a, PDF de 24/04/2026](https://help.sap.com/doc/sap-api-policy/latest/en-US/API_Policy_latest.pdf)):
  - **§1.2:** o cliente não pode usar APIs não publicadas, "except … (e.g., customers may use custom-developed ABAP interfaces in private cloud and on-premise deployments)";
  - **§2.2.2:** fora das "SAP-endorsed architectures", proíbe usar as APIs para "interaction or integration with (semi-) autonomous or generative AI systems that plan, select, or execute sequences of API calls", e também a extração em massa;
  - **§3:** proíbe contornar os controles "through intermediary services, custom code or developments, proxies, gateways";
  - a SAP pode estrangular, suspender ou encerrar o acesso.
- **A leitura para o caminho 3:**
  - um job ABAP que manda um texto ao LLM e recebe um texto (resumir, classificar), sem o LLM decidir quais APIs SAP chamar, não é "IA que planeja sequências de chamadas";
  - um **agente** em ABAP em que o LLM escolhe quais BAPIs, FMs ou OData executar fica perto do §2.2.2 e do §3 ("custom code");
  - é interpretação minha, **não confirmado** pela SAP: a política não fala de uma chamada de saída do ABAP para um LLM.
- **A interpretação da imprensa** ([ERP Today, 14/09/2026](https://erp.today/sap-api-policy-integrations-custom-abap-ai-agents/)):
  - as interfaces ABAP Z continuam permitidas, mas o custom code não pode ser "a route for unendorsed agentic AI";
  - os caminhos endossados são o MCP Gateway na Integration Suite, os servidores MCP da SAP via Joule Studio e o A2A;
  - um MCP de terceiros é permitido se cumprir a política, mas sem a mesma garantia de suporte.
- **A fiscalização:** começou em 09/06/2026 para o acesso ODP-RFC, com uma autoavaliação na SAP Note 3439624 ([ASUG](https://www.asug.com/insights/sap-api-policy-overview-api-availability-agentic-ai-architectures-and-impacts-on-existing-integrations); trecho).
- **O suporte:**
  - o código Z e o LLM externo são do cliente; a SAP suporta o SM59 e o ICM, não a integração;
  - as integrações que usam APIs não publicadas não entram no escopo padrão do RISE ([ERP Today, 14/09/2026](https://erp.today/sap-api-policy-integrations-custom-abap-ai-agents/));
  - uma nota oficial da SAP especificamente sobre o suporte a "ABAP → LLM externo": **não achei**.

---

## Tabela comparativa

| Caminho | Onde se cria | Onde fica | Onde roda | Com que usuário entra no S/4 | Qual LLM | Custo | Quem dá suporte |
|---|---|---|---|---|---|---|---|
| **1. Joule Studio / Joule Agents** | Joule Studio: classic no SAP Build Lobby; a nova pelo Joule Work, no navegador ou no IDE com `jl` + Claude Code | Projeto da Joule Studio (classic: ambientes do SAP Build; nova: Git + catálogo do Joule) | Runtime gerenciado pela SAP (sobre o AI Core, sandbox OpenShell); pro-code BYOA em CF/Kyma; **nada no S/4** | Destino do BTP + Cloud Connector; `S4HANA_PCE_SSO` com **principal propagation** (o usuário final); o MCP **sem** principal propagation (técnico/OAuth) | Generative AI Hub, "70+ modelos" (OpenAI, Anthropic, Gemini, Mistral…); campo Model Settings; a lista por agente não confirmada | Design-time grátis (fair use); runtime grátis até 31/12/2026 com consentimento; depois consumo no BTPEA / AI Units por passo | SAP (produto padrão) |
| **2. ABAP AI SDK + ISLM** | ADT (classe ABAP) + apps ISLM F4469/F4470 no S/4 | Objetos ABAP e INTS/INTM transportáveis (transporte ABAP normal) | O código no **S/4**; o LLM no **AI Core** do cliente (BTP) | O usuário que roda o código ABAP (diálogo ou job); o ISLM fala com o AI Core por OAuth client credentials | O que o INTM escolher no Generative AI Hub | AI Core extended (capacity units / AI Units) | SAP (SDK, ISLM, AI Core); o código Z é do cliente |
| **3. ABAP → LLM externo direto** | ADT / SE80 (código Z) | Código Z no S/4 | **S/4** (job) → API da Anthropic ou da OpenAI pela internet | O usuário do job (SM36), em geral técnico; a chave da API no SM59/SSF | Qualquer um do fornecedor (Claude, GPT…) | O contrato direto com o fornecedor do LLM (tokens) | O cliente ou o parceiro (a SAP não suporta a integração); risco no §2.2.2 da API Policy se o LLM escolher as chamadas |

---

## O que não achei

- **A lista oficial dos modelos** que o campo "Model Settings" oferece por agente, e se o cliente pode trazer um modelo próprio ou um deployment próprio do AI Core.
- **O transporte da Joule Studio pelo CTMS:** só achei a promoção por ambiente (classic) e por Git (nova).
- **Um texto oficial que chame a nova edição de "Joule Studio 2.0":** a SAP usa "new Joule Studio"; a documentação cita "Joule Studio 1.0".
- **A subconta e a região do runtime gerenciado,** e se o cliente vê ou controla esse runtime.
- **A principal propagation nos servidores MCP gerados pela nova Joule Studio,** e o detalhe de autenticação do Agent Gateway até o S/4 on-premise.
- **O "agente como ferramenta" dentro do builder** (agent-to-agent no low-code): só achei o A2A pro-code e o gateway.
- **Tool calling nativo no ABAP AI SDK** na documentação oficial: há indício na comunidade e uma limitação listada no orchestration.
- **O preço de 2027** do runtime da Joule Studio e a tabela oficial das AI Units por passo (a página de preços recusou a leitura; vale o trecho da busca).
- **Uma posição oficial da SAP** sobre o ABAP chamando um LLM externo (saída) à luz da API Policy, e sobre o suporte desse cenário.
- **A depreciação** em jan/2027 dos recursos de IA generativa do SAP Build Process Automation e da Joule Studio classic, citada num blog: não confirmei na fonte oficial. A SAP fala em "guided transition support" para quem construiu na classic ([SAPinsider](https://sapinsider.org/blogs/sap-makes-its-cost-case-for-joule-studio-as-the-free-runtime-window-nears-its-end)).
- **Várias páginas** da SAP Community, do help.sap.com (renderizado por JS) e do sap.com recusaram a leitura direta. Onde marquei "trecho", a afirmação vem do resumo da busca, não da página lida.

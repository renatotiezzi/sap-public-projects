# IA & Agentes por dentro

Entregável: A013

Pesquisa de 25/11/2026 sobre como o app **IA & Agentes** do AI Governance for SAP deve funcionar dentro do S/4HANA do cliente, e se cada peça é possível. Complementa o desenho atual do app ([IAs e agentes](../IAS_E_AGENTES.md)) e os [agentes do produto](../AGENTES.md); não os substitui.

**Como ler**
- Cada afirmação traz a marca e o link: **[Fato]** (documentação oficial ou texto de política), **[Fonte de fornecedor]** (página de produto, notícia ou blog do próprio fornecedor), **[Fórum]** (SAP Community de membro, blog de terceiro, consultoria, imprensa), **[Inferência]** (conclusão nossa, a partir das fontes citadas).
- **[Fato · S/4 da RIEVO]** é leitura feita hoje no S/4 de teste pelo Speed Up (somente leitura), com o número da evidência.
- Algumas páginas recusaram a leitura direta (erro 403: sap.com, ServiceNow, ASUG). Nelas usamos o trecho que a busca mostrou, marcado **(trecho)**.
- O orçamento de buscas da sessão acabou antes do fim. O que ficou sem fonte está nas lacunas de cada seção e nas [perguntas ao dono](#8-perguntas-abertas-para-o-dono), nunca afirmado.
- Sem estimativa de horas ([a decisão](../decisoes/2026-11-25-sem-estimativa-de-horas-a-complexidade-no-lugar.md)); onde ajuda, a complexidade é baixa, média ou alta.

---

## Em uma página

1. **A SAP tem uma pilha completa de IA para agentes, mas quase toda no BTP.** No S/4 fica o **ABAP AI SDK com o ISLM**: o cliente cria um "cenário inteligente", escolhe o modelo do Generative AI Hub, implanta e ativa; o código ABAP chama pelo nome do cenário. O SDK é "o cliente oficial para consumir LLMs em ABAP" e tem **chamada de ferramentas (function calling)** ([SAP Help](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/abap-ai-sdk-powered-by-intelligent-scenario-lifecycle-management)). O resto (Joule Studio, Agent Gateway A2A, AI Agent Hub, MCP Gateway) roda no BTP.
2. **No nosso S/4 de teste o SDK ainda não está instalado.** É S/4HANA 2023 (S4CORE 108, SAP_BASIS 758); os apps do ISLM existem (F4469, F4470), mas as classes do SDK não, e as notas 3513374 e 3490653 estão baixadas e não implementadas (status N) [Fato · S/4 da RIEVO, evi_7537f83bb20a4001b0d6664d73f5aa85, evi_877c64a6e3b74a01bfc3bbae6c462b1d].
3. **Nossos agentes podem usar a IA da SAP. O melhor caminho é o ISLM.** Ele é o caminho oficial e o que menos esbarra na política de API, e o nosso adaptador `ZIF_AIG_IA` já prevê a troca. O custo: o cliente precisa de BTP com o SAP AI Core no plano *extended*, pago por token, e das notas TCI no S/4 ([SAP Community, 08/2026](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119)). A chamada direta à Anthropic fica como alternativa para quem não tem BTP. O Joule Studio só faz sentido para o cliente que já vive no Joule.
4. **A política de API da SAP de 2026 é o maior risco do produto, e também o maior argumento de venda.** A seção 2.2.2 proíbe usar APIs SAP com IA que "planeja, escolhe ou executa sequências de chamadas", exceto pelas arquiteturas endossadas. A seção 3 nomeia "custom code, proxies, gateways" como forma proibida de contornar os controles ([política v.4.2026a](https://help.sap.com/doc/sap-api-policy/latest/en-US/API_Policy_latest.pdf)). O FAQ permite servidores MCP próprios desde que cumpram a política, com o cliente "totalmente responsável" (Q56). Também diz que código Z não pode virar "caminho para interação agêntica não endossada" (Q27) ([FAQ v1.3](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf)). A nossa porta precisa se mostrar como a camada de governança que a SAP exige: identidade por agente, limite de volume, só APIs publicadas ou código do cliente, registro e aprovação humana para a escrita. O que entra por fora, como o ADT usado por agente sobre dado de negócio (vetado pelo FAQ Q33), é justamente o que o Raio-X acha.
5. **A escolha do modelo é por agente, a partir de uma lista que o administrador libera.** O ISLM grava o modelo e a versão por cenário ([ISLM](https://sap-clm-sl.github.io/ISLM/ISLM_with_SAPGenAI/overview)). O Copilot Studio escolhe por agente e o admin liga cada provedor externo ([Microsoft](https://learn.microsoft.com/en-us/microsoft-copilot-studio/authoring-select-agent-model)). O ServiceNow escolhe um padrão global, com exceção por skill ([ServiceNow](https://www.servicenow.com/docs/r/intelligent-experiences/enable-ai-experiences/select-aia-llm.html)).
6. **O usuário técnico deve ser proposto, não criado sozinho.** O produto gera o pedido exato (tipo de usuário, papéis, validade, dono e patrocinador); o Basis aprova no My Inbox; a criação roda na sessão de quem aprovou. É o modelo do mercado: a Microsoft exige um patrocinador humano para cada identidade de agente ([Entra Agent ID](https://learn.microsoft.com/en-us/entra/agent-id/agent-owners-sponsors-managers)).
7. **A aprovação humana de uma escrita é possível agora, com o que o S/4 já tem.** A porta segura a operação, grava a operação exata com um hash e abre um item de workflow (SAP Business Workflow ou Flexible Workflow) no My Inbox do aprovador. Com o "aprovar", executa uma vez só, depois de conferir que nada mudou. As peças existem no S/4 da RIEVO (`SAP_WAPI_START_WORKFLOW`, o pacote `SWF_FLEX_IFS`) [Fato · S/4 da RIEVO, evi_9eb2b959040b4e9a84c7d26f51bd2af8]. É o mesmo padrão do Copilot Studio (multistage approvals), do ServiceNow (modo supervisionado) e do Agentforce ("Require user confirmation").
8. **O inventário do mercado separa o descoberto do gerenciado.** O Agent 365 mostra os *shadow agents*; o AI Agent Hub da SAP descobre e verifica, e só o servidor MCP verificado roda em produção ([SAP](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html)). O nosso diferencial: a descoberta é feita dentro do SAP (RFC, OData, ADT pelo Raio-X), coisa que nenhum deles vê por dentro.

**Veredito curto:** conectar uma IA de fora, propor o usuário, suspender, separar descoberto de gerenciado e aprovar a escrita por workflow são **possíveis agora**. Os agentes pelo ISLM **precisam** das notas TCI no S/4 e do AI Core *extended* no BTP do cliente. O agente pelo Joule Studio e a publicação no AI Agent Hub **precisam** de BTP, IAS e licença, e ficam para depois. A agir **em nome de uma pessoa** (principal propagation de ponta a ponta), a SAP ainda diz que parte está "em preparação" ([SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/f4a2c8)).

---

## 1. Como a IA da SAP para agentes funciona de ponta a ponta em 2026

### 1.1 O mapa em uma tabela

| Peça | O que é (em uma frase) | Onde roda | Situação em 11/2026 |
|---|---|---|---|
| **Joule** | O assistente da SAP nas aplicações; os **Joule agents** são agentes que executam processos | BTP (SAP Business AI Platform) | Em produção. Em 05/2026 a SAP anunciou o Claude como "capacidade principal de raciocínio e agêntica" no portfólio [Fonte de fornecedor](https://news.sap.com/2026/05/sap-anthropic-to-bring-claude-sap-business-ai-platform/) |
| **Joule Studio** (agent builder) | A ferramenta para construir agentes Joule: instruções, o LLM, as ferramentas (MCP), o teste e a implantação | BTP | Versão gerenciada anunciada no Sapphire 2026, com GA planejada para o 3º trimestre de 2026 [Fórum](https://thenewstack.io/?p=22822879) (trecho) |
| **A2A + Agent Gateway** | O protocolo agente-para-agente, com a porta governada por onde um agente de fora chama um agente SAP | BTP | A2A de entrada GA em 10/2026; a saída (A2A e MCP) é "direção futura" [Fato](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability) |
| **SAP AI Agent Hub** | O inventário e a governança de agentes, LLMs e servidores MCP, de qualquer fornecedor (nasceu no LeanIX) | BTP / LeanIX | Fontes conflitantes: "disponível" [Fórum](https://thenewstack.io/?p=22822916) (trecho) contra "GA planejada para o 3º trimestre, sem custo no Business AI Platform" [Fonte de fornecedor](https://news.sap.com/japan/?p=28529) (trecho) |
| **Generative AI Hub no SAP AI Core** | O acesso único aos LLMs (Anthropic, OpenAI, Google, Mistral, SAP-RPT e outros), com orquestração: modelo de prompt, mascaramento, filtro de conteúdo, grounding e tradução | BTP (AI Core) | Em produção [Fato](https://sap.github.io/ai-sdk/docs/js/orchestration/chat-completion) |
| **ABAP AI SDK + ISLM** | A biblioteca ABAP e o gerenciador de cenários que levam o LLM do Generative AI Hub para dentro do código ABAP | **No S/4** (chama o AI Core) | GA; no S/4 on-premise de 2021 em diante, por TCI [Fonte de fornecedor](https://community.sap.com/t5/technology-blog-posts-by-sap/your-2026-roadmap-to-getting-started-with-abap-ai-and-abap-1/ba-p/14312060) |
| **ABAP MCP server (ADT)** | Servidor MCP para o desenvolvedor (objetos, transportes, testes, ATC) no Eclipse e no VS Code | Na IDE, contra o ABAP | GA no 2º trimestre de 2026 [Fonte de fornecedor](https://news.sap.com/2026/08/with-agentic-ai-abap-takes-evolution-to-the-next-level/) |
| **MCP Gateway (Integration Suite)** | A porta MCP endossada pela SAP para agentes externos chegarem às APIs SAP | BTP (Integration Cell) | Endossada no FAQ da política [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf) |

### 1.2 Joule, Joule agents e Joule Studio

- O agent builder do Joule Studio constrói, testa e implanta agentes Joule "ancorados em dados de negócio", em sistemas SAP e não SAP [Fonte de fornecedor](https://www.sap.com/products/technology-platform/joule-studio-agent-builder.html) (trecho).
- Os passos de construção: definir o agente, **escolher o LLM** que raciocina por ele e configurar o servidor MCP com as ferramentas [Fonte de fornecedor](https://learning.sap.com/courses/introducing-joule-studio-in-sap-build/building-joule-agents-with-joule-studio) (trecho; a página hoje dá 404).
- O Joule Studio gera um servidor MCP a partir de uma API OData ou REST da SAP. Esse servidor roda no runtime gerenciado e entra em qualquer agente como fonte de ferramentas [Fórum](https://thenewstack.io/?p=22822879) (trecho).
- No pro-code, o desenvolvedor usa o CLI do Joule Studio (`jl`) com um agente de código (Claude Code ou OpenCode) ligado por MCP [Fórum](https://thenewstack.io/?p=22822879) (trecho).
- O Joule Studio 2.0 aceita LLMs externos e frameworks como LangChain, Pydantic AI e LlamaIndex, com um n8n embutido [Fórum](https://www.techtarget.com/searchERP/news/366642871/SAP-unveils-agentic-AI-tools-to-partially-automate-ERP-suite) (trecho).
- **Preço (fontes conflitantes):** o agent builder é promoção gratuita até 30/09/2026 e depois vira "Premium AI feature" [Fonte de fornecedor](https://www.sap.com/spain/products/financial-management/joule-studio-agent-builder.html) (trecho); para a Forrester, o Joule Studio 2.0 é gratuito e o runtime de agentes também, até 31/12/2026 [Fórum](https://www.forrester.com/blogs/sap-sapphire-2026-the-autonomous-enterprise-is-credible-but-it-comes-with-concentration-risk) (trecho).
- **Confirmação humana:** o padrão de design do Joule tem um "passo de confirmação" antes da ação, com "Voltar" para cancelar [Fonte de fornecedor](https://www.sap.com/design-system/fiori-design-ios/v26-4/joule/patterns/joule-confirmation) (trecho). No treinamento da SAP, o agente para nos pontos definidos pela empresa (por exemplo, acima de um limite financeiro) e espera a aprovação explícita [Fonte de fornecedor](https://learning.sap.com/courses/discovering-agentic-ai/explaining-the-agentic-loop-and-task-execution_d595c405-1280-488c-b9af-f8980af17152) (trecho).
- O Joule age como o usuário, por principal propagation: o Destination Service do BTP troca o token do Joule por um token da aplicação, e o log mostra o usuário real [Fórum](https://nhimg.org/sap-joule-security-guide) (trecho; guia independente, não revisado pela SAP).

### 1.3 A2A e o SAP Agent Gateway

Tudo nesta subseção é [Fato], do [SAP Architecture Center, 27/10/2026](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability):
- O Agent Gateway é "um ponto de entrada único e governado" para chamadas A2A de entrada. O cliente de fora chama o agente SAP sem que o sistema de negócio fique exposto.
- **As peças:** a descoberta (ARD), que devolve o catálogo de agentes com o AgentCard; o AgentCard, que descreve o agente e o endpoint A2A; a **ACL**, que diz que consumidor chama que agente; e as "formations" da SAP, que montam a identidade, a confiança e a autorização nessa ordem.
- **O caminho:** o admin registra o cliente externo no SAP for Me como "Agent Gateway Consumer", e isso sozinho não dá acesso. Depois aplica as três formations; o desenvolvedor configura a conexão A2A; em tempo de execução, o gateway valida o token, resolve o tenant e confere a ACL.
- **A identidade:** o SAP Cloud Identity Services cria uma Agent Identity (OpenID Connect). Para descobrir basta um token técnico; para **chamar** um agente é preciso um **token de usuário**. O agente trabalha dentro das autorizações do usuário logado.
- **Disponível:** A2A de entrada GA em 10/2026. A2A de saída e MCP de saída ainda são "direção futura".

A troca de token, do [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/f4a2c8) [Fato]:
- O agente de fora faz uma troca `jwt-bearer` no IAS, com o parâmetro `resource` apontando o alvo SAP. A cada salto, o gateway troca de novo e mantém o sujeito: `sub`, `sap_id_type` e `sap_user_type` são preservados.
- **Três tipos de sujeito:** `user` (pessoa), `techUser` (aplicação) e `agentUser` (agente autônomo, por client credentials).
- A permissão efetiva é a **interseção** das permissões do usuário e do agente.
- **O que ainda falta:** a própria página diz que a propagação de agent-user e technical-user e a autorização aplicação-para-agente estão "ainda em preparação".

### 1.4 SAP AI Agent Hub

Do [site da SAP](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html) [Fonte de fornecedor]:
- É um "centro de comando agnóstico de fornecedor" para descobrir e governar agentes, LLMs e servidores MCP.
- **O registro** descobre sozinho o que existe em SAP, Microsoft, Google, AWS, Databricks e ServiceNow, com classificação, status e ficha.
- **A avaliação e a verificação** trazem a nota de risco, o tipo de construção, as decisões de arquitetura e o mapa de conformidade, num fluxo formal de verificação.
- **A identidade e o acesso:** "só servidores MCP verificados podem ser chamados em fluxos de produção, e quando a verificação muda, o acesso é revogado".
- Também tem **observabilidade** (sessão, taxa de conclusão, acerto das chamadas de ferramenta), **agent mining** (pelo Signavio) e o mapa de áreas e papéis afetados (pelo SuccessFactors).
- Antes do Sapphire 2026, só clientes do LeanIX tinham acesso; desde então, ele vem pelo Joule Studio [Fórum](https://thenewstack.io/?p=22822916) (trecho).

### 1.5 Generative AI Hub no SAP AI Core

- **A orquestração** tem estes módulos: o modelo de prompt (o modelo, o prompt com espaços, as ferramentas, o formato da resposta), o mascaramento de dado sensível, o filtro de conteúdo na entrada e na saída (Azure Content Safety e Llama Guard), o grounding e a tradução [Fato](https://sap.github.io/ai-sdk/docs/js/orchestration/chat-completion). Os filtros do Azure cobrem ódio, sexual, violência e autolesão, com limiares [Fato](https://help.sap.com/doc/generative-ai-hub-sdk/CLOUD/en-US/_api_doc/gen_ai_hub.orchestration.models.html).
- **O mascaramento:** a anonimização troca o dado pessoal por `MASKED_ENTITY` e não volta; a pseudonimização pode ser revertida na resposta [Fonte de fornecedor](https://learning.sap.com/courses/genai-lpad-gnd/prd-orch-intro-1) (trecho).
- **As ferramentas (tool calling):** a definição vai na configuração do prompt; o modelo devolve o nome e os argumentos; o cliente executa e devolve o resultado numa mensagem `tool` [Fato](https://sap.github.io/ai-sdk/docs/js/orchestration/chat-completion).
- **Os modelos:**
  - GPT 5.2, Gemini 3.0 Pro, Claude Opus 4.6 e Claude Sonnet 4.6 [Fonte de fornecedor](https://news.sap.com/?p=239691) (trecho);
  - os modelos próprios SAP-RPT-1-small e -large [Fonte de fornecedor](https://news.sap.com/2026/01/sap-business-ai-release-highlights-q4-2025/) (trecho) e o SAP-RPT-1.5 em GA [Fonte de fornecedor](https://www.sap.com/india/products/artificial-intelligence/generative-ai-hub.html) (trecho);
  - Mistral e Cohere como "opções soberanas na nuvem da SAP" [Fonte de fornecedor](https://news.sap.com/germany/2026/05/sap-stellt-das-autonome-unternehmen-vor/) (trecho);
  - a lista oficial, com os limites, as taxas de conversão de token e as datas de saída, está na **Nota SAP 3437766** [Fonte de fornecedor](https://learning.sap.com/courses/solve-your-business-problems-using-prompts-and-llms-in-sap-generative-ai-hub/selecting-a-suitable-large-language-model) (trecho). Não a lemos: exige login.
- **Onde o Claude roda:** o Claude chega ao Hub pelo **Amazon Bedrock**, desde o anúncio SAP e AWS de 2024 [Fonte de fornecedor](https://news.sap.com/2024/05/aws-sap-generative-ai-new-innovation/); a AWS também aponta a Nota 3437766 para os modelos via Bedrock [Fonte de fornecedor](https://docs.amazonaws.cn/sap/latest/general/rise-jra-ai.html).
- **A região:** a oferta de modelos muda de região para região do BTP; US East, EU West e AP têm a maior oferta [Fórum](https://community.sap.com/t5/artificial-intelligence-blogs-posts/sap-generative-ai-hub-a-practitioner-s-setup-guide/ba-p/14344910) (trecho).
- **O dado:** a SAP diz que não passa dado do cliente aos parceiros para treinar modelos e que a conexão aos modelos dos parceiros é por TLS [Fonte de fornecedor](https://www.sap.com/canada/products/artificial-intelligence/generative-ai-hub.html) (trecho). O dado só é processado para atender o pedido [Fonte de fornecedor](https://learning.sap.com/courses/building-confidence-in-ai-with-sap/does-ai-train-on-my-data) (trecho). Há modelos hospedados pela própria SAP (Mistral, Aleph Alpha) para a soberania do dado [Fonte de fornecedor](https://learning.sap.com/courses/building-confidence-in-ai-with-sap/does-ai-train-on-my-data) (trecho).
- **Bring your own:** a SAP diz que o cliente escolhe o modelo numa "grande lista" no AI Core e no AI Launchpad, e que nas funções embutidas da SAP quem escolhe é a SAP [Fonte de fornecedor](https://www.sap.com/canada/products/artificial-intelligence/generative-ai-hub.html) (trecho). Não confirmamos como trazer um modelo próprio, que fica nas lacunas.

### 1.6 ABAP AI SDK com ISLM, dentro do S/4

**O que é** [Fato] ([SAP Help](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/abap-ai-sdk-powered-by-intelligent-scenario-lifecycle-management)):
- uma biblioteca ABAP para falar com os LLMs do Generative AI Hub; "o cliente oficial para consumir LLMs em ABAP";
- os componentes: *prompt completion*, biblioteca de prompts, **function calling** e tratamento de exceção;
- o ISLM entrega: o cenário inteligente que representa o caso de uso de IA, a conexão com o Hub e a implantação do modelo, o cliente HTTP, a gestão básica de modelos de prompt e a ativação "turnkey".

**Onde está disponível:**
- BTP ABAP Environment, S/4HANA Cloud Public, Private Edition e S/4HANA [Fato](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/availability);
- no Private Edition e no on-premise, de série a partir do 2025; do **2021 em diante por TCI** (correção por transporte), pela Nota 3513374 [Fonte de fornecedor](https://community.sap.com/t5/technology-blog-posts-by-sap/your-2026-roadmap-to-getting-started-with-abap-ai-and-abap-1/ba-p/14312060) (SAP, 21/01/2026). Um blog cita também a Nota 3558794 para as versões antigas [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119);
- **o que o cliente precisa ter:** o AI Core no **plano extended**, cobrado por token [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119). O plano gratuito do AI Core não traz o Hub, como já registrado nos [agentes do produto](../AGENTES.md) [Fato](https://developers.sap.com/tutorials/ai-core-genaihub-provisioning.html).

**O que o administrador faz** [Fato] (tutoriais da SAP: [preparação](https://developers.sap.com/tutorials/abap-islm-setup-prepare.html) e [cenário simples](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html)):
1. Implementa as notas 3513374, 3490653, 3668194, 3682148 e 3700379 na SNOTE, com o TCI quando houver.
2. Ativa o conteúdo Fiori (STC01, task list `SAP_FIORI_CONTENT_ACTIVATION`, papel `SAP_BR_ANALYTICS_SPECIALIST`) e atribui o papel na SU01.
3. Configura o bgRFC (SBGRFCCONF): o supervisor `BGRFC_SUPERVISOR` e o destino de entrada `ISLM_QBGRFC_INBOUND_DEST`, com o prefixo `ISLM_`.
4. Liga o S/4 ao AI Core por OAuth. É um tutorial à parte (`abap-islm-setup-oauth`), que não lemos.
5. No app **Intelligent Scenario Management** (F4470), implanta o cenário (cria a implantação do LLM no AI Core) e o **ativa** ("For All").

**O que o desenvolvedor faz** [Fato] (mesmos tutoriais e o de [orquestração](https://developers.sap.com/tutorials/abap-islm-orchestration-service-consumption.html)):
1. No app **Intelligent Scenarios** (F4469), cria o cenário *Side-by-Side* do tipo *Generative AI* e o **modelo do cenário**, escolhendo o provedor e o modelo da lista suportada.
2. Publica o cenário num pacote. O cenário e o modelo são objetos ABAP transportáveis.
3. No código, chama pelo nome do cenário, sem citar o modelo: `cl_aic_islm_compl_api_factory=>get( )->create_instance( islm_scenario = ... )`, depois `execute_for_messages( )->get_completion( )`.
4. Para a orquestração: `CL_AIC_ISLM_ORCH_API_FACTORY` e um *execution flow template* em JSON com o modelo (o exemplo usa `anthropic--claude-4-sonnet`), a temperatura, os tokens e os módulos `filtering` e `masking`.

**As ferramentas na prática** [Fórum] ([SAP Community, estudantes, 10/2026](https://community.sap.com/t5/technology-blog-posts-by-sap/building-an-abap-ai-agent-from-a-configuration-question-to-live-sap/ba-p/14512882)):
- Um agente ABAP num S/4 on-premise registra as ferramentas no container de mensagens, chama `EXECUTE_FOR_MESSAGES`, lê `GET_TOOL_CALLS`, executa, grava com `SET_CALL_RESULT` e devolve com `ADD_TOOL_RESULTS`. O cliente devolvido implementa `IF_AIC_COMPLETION_API`.
- **Os limites que eles acharam:**
  - a lista de modelos permitidos vem fixa no SDK (`AIC_MODEL_ID`, `CL_AIC_LLM_MAP_FACT_PROV`); para usar um modelo novo, mexeram em objeto SAP e não recomendam;
  - o SDK usa a API Chat Completions da OpenAI, não a Responses; modelo que só faz ferramenta pela Responses não serve;
  - streaming e ferramenta não andam juntos;
  - a compactação da conversa fica com quem escreve o agente.

**No S/4 de teste da RIEVO** [Fato · S/4 da RIEVO]:
- S4CORE 108 (S/4HANA 2023), SAP_BASIS 758, SAP_UI 758; o FPS aparece como 0, sem confirmação (evi_b3adf8865e144fa3a4eb88c5703f0f95);
- existem as transações F4469 e F4470 (pacotes `R_APS_ISM_DEV_UX` e `R_APS_ISM_ADM_UX`);
- **não** existem `CL_AIC_ISLM_COMPL_API_FACTORY`, `CL_AIC_ISLM_ORCH_API_FACTORY`, `IF_AIC_COMPLETION_API` nem a tabela `ISLM_PRV_MDL` (evi_7537f83bb20a4001b0d6664d73f5aa85, evi_4df95b2ff69543ecbddddb5fd892468f);
- as notas 3513374 e 3490653 estão na SNOTE com status N, ou seja, não implementadas (evi_877c64a6e3b74a01bfc3bbae6c462b1d).

**Licença e AI Units:**
- A SAP está trocando a cobrança por usuário por mês por cobrança por uso, em "AI units" [Fonte de fornecedor](https://news.sap.com/2026/08/with-agentic-ai-abap-takes-evolution-to-the-next-level/).
- O Generative AI Hub é cobrado por créditos do BTPEA (o contrato pré-pago do BTP) [Fonte de fornecedor](https://www.sap.com/products/artificial-intelligence/pricing.html) (trecho).
- Para um analista, ainda não há uma tabela de preço unificada do Business AI Platform [Fórum](https://sapinsider.org/analyst-insights/untangling-the-business-ai-platform-pricing-puzzle/) (trecho).
- O Joule for Developers tem material próprio (8019124 para cliente) e era gratuito até 09/2026 [Fonte de fornecedor](https://community.sap.com/t5/technology-blog-posts-by-sap/your-2026-roadmap-to-getting-started-with-abap-ai-and-abap-1/ba-p/14312060). Ele é outra coisa: o assistente do desenvolvedor, não o SDK.

### 1.7 Os servidores MCP da SAP e o MCP Gateway

- **O ABAP MCP server** (ADT) está em GA no Eclipse e no VS Code desde o 2º trimestre de 2026 [Fonte de fornecedor](https://news.sap.com/2026/08/with-agentic-ai-abap-takes-evolution-to-the-next-level/). Trabalha com artefatos de desenvolvimento; nenhuma das suas 18 ferramentas cria documento de negócio [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119).
- **O que o FAQ da política diz do ADT:** as APIs do ADT são internas e servem só para desenvolvimento. "Não se destinam" a ler tabela de aplicação, exportar dado de negócio, executar SQL nem a "fluxos agênticos de IA sobre dado de negócio" (Q33) [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Os servidores MCP endossados:** os da própria SAP (CAP MCP Server, UI5 MCP Server, Fiori Elements MCP Server) e o MCP Gateway do Integration Suite (Q37) [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Os limites do MCP Gateway:** chega ao S/4 e ao ECC por RFC; hoje tem até 15 ferramentas por servidor e 200 mil tokens por resposta, e roda só no Integration Cell [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119).
- **Fora da SAP:** o "AWS for SAP MCP Server" (Bedrock AgentCore) está em GA desde 01/05/2026 e atende S/4HANA e ECC [Fonte de fornecedor](https://aws.amazon.com/about-aws/whats-new/2026/05/aws-sap-mcp-amazon-bedrock/). É de outro fornecedor.

### Lacunas da seção 1
- A lista exata de modelos por região (a Nota 3437766 exige login) e o custo por token em AI Units.
- Se o ISLM deixa trocar o modelo de um cenário sem um novo transporte. A página do ISLM só diz que o modelo do cenário guarda "o LLM e a versão".
- O tutorial de OAuth entre o S/4 e o AI Core (`abap-islm-setup-oauth`), que não lemos.
- Como trazer o próprio modelo (bring-your-own) no AI Core.

---

## 2. Os nossos agentes podem usar a IA da SAP?

**Resposta:** sim, pelo ISLM, desde que o cliente tenha as notas TCI e o AI Core *extended*. É o caminho mais alinhado com a SAP. As três opções:

| | (a) ABAP AI SDK + ISLM + Generative AI Hub | (b) Agente no Joule Studio chamando as nossas ferramentas (MCP/A2A) | (c) Direto na Anthropic ou na OpenAI |
|---|---|---|---|
| **Onde roda o agente** | O laço do agente roda **no S/4** (o nosso motor `ZIF_AIG_IA`); só a inferência vai ao AI Core | No BTP (runtime do Joule Studio) | O laço no S/4; a inferência no provedor |
| **O que o cliente precisa** | Notas 3513374 e cia. no S/4 (TCI); BTP com o AI Core no plano extended; o cenário ISLM criado, implantado e ativado; a conexão OAuth S/4 → AI Core | BTP, Joule e Joule Studio (licença "Premium AI" depois da promoção), IAS, o caminho do BTP até a nossa porta MCP no S/4 (Cloud Connector ou destino) | Conta no provedor, a chave guardada no SAP, o destino SM59 e o certificado na STRUST |
| **Ferramentas** | Sim, o SDK tem *function calling* [Fato](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/abap-ai-sdk-powered-by-intelligent-scenario-lifecycle-management); só pela Chat Completions, sem streaming junto [Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/building-an-abap-ai-agent-from-a-configuration-question-to-live-sap/ba-p/14512882) | Sim, o agent builder configura servidores MCP [Fonte de fornecedor](https://learning.sap.com/courses/introducing-joule-studio-in-sap-build/building-joule-agents-with-joule-studio) (trecho) | Sim, completas, com os recursos mais novos do provedor |
| **Mascaramento e filtro** | Os da SAP, configurados no *execution flow template* [Fato](https://developers.sap.com/tutorials/abap-islm-orchestration-service-consumption.html) | Os da SAP | Só os nossos (ex.: CPF e CNPJ na porta) |
| **Escolha do modelo** | Da lista do Hub; no SDK a lista vem fixa por versão [Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/building-an-abap-ai-agent-from-a-configuration-question-to-live-sap/ba-p/14512882) | O passo "escolher o LLM" [Fonte de fornecedor](https://learning.sap.com/courses/introducing-joule-studio-in-sap-build/building-joule-agents-with-joule-studio) (trecho) | Qualquer modelo do provedor, no dia do lançamento |
| **Residência do dado** | Na região do BTP do cliente; o Claude passa pelo Bedrock; há modelos hospedados na SAP para soberania (ver 1.5) | Igual à (a) | No provedor. [A ESCLARECER: as opções de região e de retenção da Anthropic e da OpenAI para clientes no Brasil; não pesquisado] |
| **Custo** | Token cobrado no BTPEA ou em AI Units; o nosso produto não paga nada | Licença do Joule Studio, runtime e tokens | Token na conta do cliente |
| **Política de API 2026** | O mais alinhado: o SDK é "o cliente oficial" da SAP. A chamada sai do ABAP para o modelo; não é um agente de fora entrando nas APIs. O FAQ não trata desse sentido [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119) | Endossado na parte SAP (Joule Studio e A2A). A nossa porta MCP no S/4 continua sendo "servidor MCP próprio" (Q56) | O mesmo sentido da (a), sem o selo de "cliente oficial". O blog lembra que a seção 3 cita "custom code" como forma de contorno [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119) |
| **Complexidade para nós** | Média (adaptador `ZCL_AIG_IA_ISLM`, cenário por agente, mapear as ferramentas para o SDK) | Alta (outro runtime, outro ciclo de vida, o agente sai do SAP) | Baixa (já desenhada em [AGENTES.md](../AGENTES.md)) |

### O que a política de API diz, no texto

- **Seção 2.2.2:** "exceto por arquiteturas endossadas pela SAP, [...] a SAP proíbe o uso de API para (a) interação ou integração com sistemas de IA (semi)autônomos ou generativos que planejam, selecionam ou executam sequências de chamadas de API" [Fato](https://help.sap.com/doc/sap-api-policy/latest/en-US/API_Policy_latest.pdf).
- **Seção 3:** clientes e parceiros não podem contornar os controles "inclusive por serviços intermediários, código ou desenvolvimento próprio, proxies, gateways, técnicas de personificação" [Fato](https://help.sap.com/doc/sap-api-policy/latest/en-US/API_Policy_latest.pdf).
- **Q1:** a política vale também para o portfólio on-premise, incluindo o S/4HANA Private Cloud (RISE) [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q23:** interfaces no namespace do cliente (RFC, BAPI, módulo de função Z) são "código do cliente" e a restrição não se aplica a elas, "desde que não usadas para contornar os controles" [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q27:** "o código próprio não pode criar um caminho para casos como interação agêntica de IA não endossada ou extração massiva de dados" [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q35:** os caminhos endossados são três: o MCP Gateway do Integration Suite, os servidores MCP gerados pelo Joule Studio e o A2A [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q40:** RPA determinístico, sem raciocínio de IA, fica fora da 2.2.2 [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q56:** servidores MCP de terceiros ou próprios podem ser usados "desde que todo uso cumpra [...] a política", com autenticação e autorização em toda conexão e respeitando os limites publicados. O cliente fica "totalmente responsável", e a SAP não dá suporte nem garantia [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **Q17:** os agentes endossados "devem apresentar uma identidade digital verificável" [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **A leitura de fora:** para a imprensa e os analistas, a política é um "perímetro" em volta da IA agêntica [Fórum](https://www.theregister.com/2026/04/29/new_sap_api_policy_provokes/), e no Sapphire 2026 a SAP disse que, para o caso agêntico, "A2A via Joule é o único caminho" [Fórum](https://www.techzine.eu/blogs/applications/141323/sap-blocks-external-ai-agents-salesforce-and-servicenow-dont/).
- **A recomendação da SAP para servidor MCP próprio:** não repassar o token do chamador ao sistema de baixo; trocar por um token que identifique o agente e guarde o usuário; menor permissão por ferramenta; limite abaixo do limite da API SAP; registrar toda chamada. Com a escrita, há "risco significativo de transação de negócio incorreta" [Fato](https://architecture.learning.sap.com/docs/ref-arch/137800).

### Inferências para o produto
- **[Inferência]** A nossa porta (`/sap/bc/zaig/mcp`) é um "servidor MCP próprio" no sentido da Q56. É permitida se fizer o que a Q56 e a referência 137800 pedem: autenticar e autorizar toda chamada, identificar o agente, respeitar os limites, registrar e usar só APIs publicadas ou código do cliente. O risco da Q27 é ser lida como "um caminho para agentes não endossados". Por isso a porta deve:
  - expor ferramentas de negócio estreitas, não uma "leitura de qualquer tabela";
  - ter limite de volume por agente, contra a extração massiva;
  - segurar a escrita para um humano aprovar.
  
  Isso também é o que o mercado vende como governança.
- **[Inferência]** O Raio-X ganha um argumento direto da política. O agente que entra pelo ADT para ler dado de negócio fere a Q33. O que entra pelo RFC ou pelo OData sem passar pela porta fere a 2.2.2. O cliente que liga o bloqueio corrige a própria exposição à política.
- **[Inferência]** Para os agentes do produto, a ordem recomendada é: (a) ISLM quando o cliente tem BTP com AI Core; (c) Anthropic direto como alternativa; (b) Joule Studio só sob pedido. O adaptador por agente, já decidido ([decisão de 24/11](../decisoes/2026-11-24-o-motor-dos-agentes-fala-com-a-anthropic-e-com-a-ia-da-sap.md)), segue válido; muda só a ordem de preferência.
- **[Inferência]** A decisão "só os agentes rodam fora" ([25/11](../decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)) muda de sentido com a (a). Pelo ISLM, o **laço do agente roda no S/4** e só a inferência sai, para o AI Core do próprio cliente. Isso aproxima o produto de "tudo no SAP do cliente". [A ESCLARECER: se o Renato quer trazer o laço dos agentes para dentro do S/4 quando o cliente tiver o ISLM.]

### Lacunas da seção 2
- Se a seção 2.2.2 cobre a chamada de IA que **sai** do ABAP. O blog recomenda pedir a confirmação por escrito à SAP [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119).
- O preço por token no AI Core contra o preço direto da Anthropic, que não pesquisamos.
- Se um agente do Joule Studio alcança um servidor MCP on-premise. O MCP de saída do Agent Gateway é "direção futura" [Fato](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability); o MCP configurado dentro do Joule Studio não teve o caminho de rede documentado nesta pesquisa.

---

## 3. A pessoa escolhe o modelo? Como?

### O que a SAP deixa escolher
- **ISLM:** o modelo é escolhido **por cenário**. O "modelo do cenário" guarda o LLM e a versão [Fato](https://sap-clm-sl.github.io/ISLM/ISLM_with_SAPGenAI/overview). O desenvolvedor cria; o administrador implanta e ativa [Fato](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html). Na orquestração, o modelo fica no *execution flow template* [Fato](https://developers.sap.com/tutorials/abap-islm-orchestration-service-consumption.html). O código ABAP não cita o modelo, só o cenário [Fato](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html).
- **Joule Studio:** "escolher um LLM" é um passo da construção do agente [Fonte de fornecedor](https://learning.sap.com/courses/introducing-joule-studio-in-sap-build/building-joule-agents-with-joule-studio) (trecho).
- **Funções embutidas da SAP:** quem escolhe é a SAP [Fonte de fornecedor](https://www.sap.com/canada/products/artificial-intelligence/generative-ai-hub.html) (trecho).

### O que o mercado faz

| Produto | Quem escolhe | Onde | Controle do admin |
|---|---|---|---|
| **Microsoft Copilot Studio** | O criador do agente, **por agente** | Na página "Overview" do agente, campo "Model" | O admin liga os modelos externos no Power Platform admin center e libera **cada provedor** (Anthropic, Mistral, xAI) no Microsoft 365 admin center; liga ou desliga os modelos preview e o processamento fora da região ("cross-geo"); se o modelo escolhido sai do ar, o agente cai no padrão [Fato](https://learn.microsoft.com/en-us/microsoft-copilot-studio/authoring-select-agent-model). Os modelos da Anthropic rodam fora do ambiente da Microsoft, sob os termos da Anthropic [Fato](https://learn.microsoft.com/en-us/microsoft-365/copilot/connect-to-ai-subprocessor) (trecho) |
| **ServiceNow AI Agents** | O admin (`sn_aia.admin`), **global** | AI Agent Studio > Settings > Model provider > AI Admin Hub: Now LLM, AWS Claude, Azure OpenAI ou Google Gemini | O padrão vale para todos os agentes; a exceção é por skill, na tabela `sys_generative_ai_prompt`; quem troca o padrão tem de testar os agentes [Fato](https://www.servicenow.com/docs/r/intelligent-experiences/enable-ai-experiences/select-aia-llm.html). Modelo novo pelo Skill Kit (BYOK ou BYOLLM) [Fórum](https://www.servicenow.com/community/now-assist-articles/using-external-llms-with-now-assist-including-byok-byollm/ta-p/3218103) |
| **Salesforce Agentforce** | O admin | "Salesforce Default" (mistura gerida, hoje com GPT-4o) ou "AWS-Hosted" (Claude Sonnet 4 no Bedrock) [Fato](https://developer.salesforce.com/docs/ai/agentforce/guide/supported-models.html) (trecho); modelo próprio pelo Model Builder (BYOLLM), sempre pelo Einstein Trust Layer [Fonte de fornecedor](https://developer.salesforce.com/blogs/2024/03/bring-your-own-large-language-model-in-einstein-1-studio) (trecho) | A troca de modelo por subagente ("model override") [Fórum](https://medium.com/@marketingcloudtips/agentforce-easily-switch-llm-models-for-each-subagent-with-model-override-fc83493ee86b) (trecho) |

### O que fazemos
- **[Inferência]** A escolha fica em **dois níveis**, como no Copilot Studio:
  1. **O administrador de governança** mantém a lista de modelos permitidos: o provedor (SAP Generative AI Hub ou Anthropic direto), o modelo, a região e se é "cross-geo", o mascaramento obrigatório e se pode tocar dado pessoal. Desligar um provedor tira o modelo de todos os agentes, que caem no modelo padrão daquele agente e deixam um aviso.
  2. **O dono do agente** escolhe, **por agente**, um modelo dessa lista.
  
  No ISLM, cada agente nosso é um cenário próprio (ex.: o cenário do Investigador), e trocar o modelo é trocar o modelo do cenário. No Anthropic direto, o modelo é um campo do agente.
- **[Inferência]** A ficha do agente mostra o modelo, a região, quem trocou e quando, e o custo dos últimos 30 dias. É o que a política e a LGPD vão perguntar.

---

## 4. Ao ligar uma IA de terceiro: criar o usuário técnico ou só propor?

### O que existe no SAP
- **Os tipos de usuário:**
  - *Dialog* é para pessoas;
  - *System* é para "procedimentos internos do sistema, sem interação" (fundo, ALE, workflow), e só o administrador troca a senha;
  - *Service* é anônimo;
  - *Reference* não faz logon [Fato](https://help.sap.com/saphelp_46c/helpdata/en/52/67119e439b11d1896f0000e8322d00/content.htm);
  - para contas técnicas, a SAP recomenda os tipos System ou Communication [Fonte de fornecedor](https://learning.sap.com/courses/technical-implementation-and-operation-i-of-sap-s-4hana-and-sap-business-suite/creating-copying-and-maintaining-user-master-records) (trecho);
  - no `BAPI_USER_CREATE1`, o tipo vai em `LOGONDATA-USTYP`, e `B` é o tipo System [Fonte de fornecedor](https://userapps.support.sap.com/sap/support/knowledge/en/3634909) (trecho).
- **As BAPIs** existem no S/4 da RIEVO: `BAPI_USER_CREATE1`, `BAPI_USER_ACTGROUPS_ASSIGN` e `BAPI_USER_LOCK` (grupo `SU_USER`) [Fato · S/4 da RIEVO, evi_9eb2b959040b4e9a84c7d26f51bd2af8].

### Como o mercado faz a identidade do agente
- **Microsoft Entra Agent ID:**
  - **pelo menos um patrocinador** (*sponsor*) é obrigatório para cada identidade de agente: a pessoa de negócio que responde pelo propósito e pelo ciclo de vida, sem acesso técnico;
  - o patrocinador desativa, troca os patrocinadores e faz a exclusão reversível, mas não reativa;
  - o *owner*, técnico, é opcional;
  - num incidente, o patrocinador decide se o comportamento era esperado e autoriza a suspensão;
  - na criação feita por uma aplicação, o serviço tem de nomear o patrocinador [Fato](https://learn.microsoft.com/en-us/entra/agent-id/agent-owners-sponsors-managers).
- **SAP:**
  - a Agent Identity no IAS, com `sap_user_type` = `user`, `techUser` ou `agentUser`; a permissão é a interseção da pessoa e do agente; parte da propagação ainda está "em preparação" [Fato](https://architecture.learning.sap.com/docs/ref-arch/f4a2c8);
  - o FAQ da política exige que o agente endossado tenha uma "identidade digital verificável" (Q17) [Fato](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf).
- **A especificação MCP de 2025-06-18:**
  - o servidor MCP é um *resource server* OAuth 2.1 e publica o Protected Resource Metadata (RFC 9728);
  - o cliente **tem de** mandar o parâmetro `resource` (RFC 8707);
  - o servidor **tem de** validar que o token foi emitido para ele (audiência);
  - o servidor **não pode** repassar o token recebido ao sistema de baixo;
  - o PKCE é obrigatório [Fato](https://modelcontextprotocol.io/specification/2025-06-18/basic/authorization).
- **Principal propagation (o agente agindo em nome de uma pessoa):**
  - o Joule age como o usuário, pela troca de token no Destination Service [Fórum](https://nhimg.org/sap-joule-security-guide) (trecho);
  - o Agent Gateway exige token de usuário para chamar um agente [Fato](https://architecture.learning.sap.com/news/2026/10/27/a2a-agent-gateway-interoperability);
  - a SAP pede a troca de token (RFC 8693), que leva a identidade do agente **e** guarda o usuário para o controle e a auditoria [Fato](https://architecture.learning.sap.com/docs/ref-arch/137800).

### O que recomendamos
- **[Inferência]** **Propor, não criar sozinho, como padrão.** O motivo: para criar usuário, o produto precisaria de `S_USER_GRP` e `S_USER_AGR` no próprio usuário técnico. Um produto de governança que dá a si mesmo o poder de criar usuários e papéis é o conflito de funções que o GRC aponta. O assistente "Conectar uma IA" gera o **pedido de usuário** com:
  - o nome sugerido;
  - o tipo **System (`B`)**, porque a porta é HTTP e não há logon de pessoa;
  - os papéis do acesso escolhido;
  - a validade;
  - o dono, o **patrocinador** e o motivo.
  
  O pedido vira um item no My Inbox do administrador Basis. Ao aprovar, a criação roda **na sessão de quem aprovou**: o log da SU01 mostra o Basis, não o produto. Nos ambientes de teste (DEV e SANDBOX), um interruptor pode deixar criar direto.
- **[Inferência]** **Patrocinador obrigatório**, como no Entra. O patrocinador renova a validade e pode suspender. O dono técnico é opcional.
- **[Inferência]** **Dois modos de identidade** no cadastro da IA:
  1. **"Usuário técnico próprio"**, o de hoje: a IA entra com o usuário dela, e o acesso é o da porta.
  2. **"Em nome de quem usa"**: o Claude Code ou o Copilot da pessoa obtém um token OAuth para a porta, e a permissão efetiva é a **interseção** dos papéis da pessoa com o acesso da IA.
  
  O segundo é o padrão que a SAP e a especificação MCP apontam. Ele depende de um servidor de autorização que o cliente MCP alcance (o IAS ou o OAuth do próprio ABAP) [A ESCLARECER: qual servidor de autorização usar no on-premise; não pesquisado].

---

## 5. "Gera tudo e manda para uma pessoa aprovar": workflow no SAP

### As opções no SAP

| Opção | O que é | Serve para nós? |
|---|---|---|
| **SAP Business Workflow** (clássico) | O motor de workflow do ABAP; o item de decisão chega ao My Inbox | **Sim, agora.** `SAP_WAPI_START_WORKFLOW` e `SAP_WAPI_DECISION_COMPLETE` existem no S/4 da RIEVO [Fato · S/4 da RIEVO, evi_9eb2b959040b4e9a84c7d26f51bd2af8] |
| **Flexible Workflow** | O workflow configurável por app ("Manage Workflows"), com condições de início | **Sim.** No on-premise o cliente pode **desenvolver cenários novos**; no cloud, só configurar [Fonte de fornecedor](https://learning.sap.com/courses/implementing-sap-s-4hana-cloud-public-edition-sourcing-and-procurement/defining-workflows-in-sourcing-and-procurement_a17030df-33b7-4c0e-a8c6-31ec490618e9) (trecho). O pacote `SWF_FLEX_IFS` está no S/4 da RIEVO [Fato · S/4 da RIEVO, evi_7537f83bb20a4001b0d6664d73f5aa85]. As condições de início próprias usam os BAdIs `SWF_PROCESS_WORKFLOW_CONDITION` e `SWF_WORKFLOW_CONDITION_EVAL` [Fórum](https://blogs.sap.com/t5/enterprise-resource-planning-blogs-by-sap/purchase-order-flexible-workflow-add-customizing-workflow-start-condition/ba-p/13432696) (trecho) |
| **SAP Fiori My Inbox** | A caixa de aprovação do S/4 | **Sim.** A tela do item vem da visualização da tarefa (SWFVISU), que pode abrir um app UI5 próprio [Fonte de fornecedor](https://learning.sap.com/courses/sap-workflow-overview-basics-strategy-and-extensibility/explaining-the-work-item-visualization-in-the-my-inbox-app) (trecho); campos próprios pelo BAdI `/IWWRK/BADI_TGW_CUSTOM_ATTR` [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3170472) (trecho); título pelo `/IWPGW/BADI_TGW_TASK_DATA` [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3151871) (trecho) |
| **SAP Task Center** | A caixa única no BTP, juntando tarefas de vários sistemas | **Opcional.** Atende todas as tarefas do S/4 on-premise, mas exige BTP com modelo de consumo (CPEA ou Pay-As-You-Go), IAS e o Work Zone; no on-premise, cobra por tarefa [Fato](https://pages.community.sap.com/topics/task-center/faq) |
| **SAP Build Process Automation** | Workflow e automação no BTP | Possível, mas tira a aprovação do S/4. [Lacuna: não pesquisado] |
| **Situation Handling** | Alertas de negócio no S/4 com ação sugerida | Pode avisar de uma pendência vencida. [Lacuna: não pesquisado] |
| **Confirmação do Joule** | O "passo de confirmação" na conversa | Só para quem usa o Joule; a confirmação é de quem pediu, não de um aprovador [Fonte de fornecedor](https://www.sap.com/design-system/fiori-design-ios/v26-4/joule/patterns/joule-confirmation) (trecho) |

### Como o mercado faz
- **Copilot Studio:** a ação "Run a multistage approval" do conector *Human in the loop* combina etapas humanas e de IA, com condição entre as etapas (preview). A etapa de IA consome Copilot Credits [Fato](https://learn.microsoft.com/en-us/microsoft-copilot-studio/flows-advanced-approvals).
- **ServiceNow:** no modo "supervisionado", o agente prepara os passos e uma pessoa aprova antes da execução [Fórum](https://www.itechguides.com/how-to-set-servicenow-ai-agent-autonomy-approvals-and-human-review/). O guia diz que os controles de aprovação vêm desligados por padrão [Fórum](https://www.itechguides.com/how-to-set-servicenow-ai-agent-autonomy-approvals-and-human-review/).
- **Agentforce:** com o "Require user confirmation" ligado na ação, o agente repete o caso e a mudança e espera o OK antes de executar o fluxo [Fonte de fornecedor](https://developer.salesforce.com/workshops/agentforce-new-workshop/employee-agents/3-flow-actions). Ele não prevê um aprovador separado.
- **Amazon Bedrock Agents:** tem a confirmação sim ou não e o *return of control*, em que a pessoa altera os parâmetros antes da execução [Fonte de fornecedor](https://aws.amazon.com/blogs/machine-learning/implement-human-in-the-loop-confirmation-with-amazon-bedrock-agents/).
- **Joule, segundo a SAP:** o agente que age por uma pessoa passa pelos mesmos fluxos de aprovação e de auditoria do usuário humano [Fonte de fornecedor](https://www.sap.com/sweden/documents/2026/06/526001c1-567f-0010-bca6-c68f7e60039b.html) (trecho).
- **Uma boa prática de SAP:** deixar o agente fazer o passo reversível (estacionar, criar) e deixar a liberação existente fazer o irreversível (lançar, liberar). Também: derivar a chave de idempotência da intenção de negócio, não da tentativa, e fechar a LUW com `BAPI_TRANSACTION_COMMIT` [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119).

### O fluxo concreto (ex.: a IA quer mudar um pedido de compra)

**[Inferência]**, montado sobre as peças acima:

1. **A IA pede.** A IA chama pela porta uma ferramenta de escrita, por exemplo "mudar a quantidade do item 10 do pedido 4500001234 para 50".
2. **A porta segura.** A regra classifica a ferramenta como escrita, e o acesso da IA diz "escrita precisa de aprovação". A porta **não executa**. Antes de gravar, lê o estado atual (a quantidade 30, o valor, o fornecedor) e grava a **operação pendente** com:
   - a IA, a pessoa por trás (no modo "em nome de quem usa") e a ferramenta;
   - os parâmetros exatos, o "antes e depois" e o **hash** da operação;
   - a **chave de idempotência** (a IA, o objeto e a intenção);
   - a validade (ex.: 24 horas).
3. **A porta responde à IA na hora.** A resposta é: "Pendente de aprovação, número 0000123; aprovador: Fulano (liberador de compras)". A IA pode consultar o andamento por uma ferramenta de leitura. A chamada MCP não fica esperando.
4. **O workflow começa.** A porta inicia o workflow (`SAP_WAPI_START_WORKFLOW`) ou o cenário de Flexible Workflow do produto. O aprovador sai da regra: o dono do processo, o liberador de compras pela estratégia de liberação, ou o patrocinador da IA.
5. **O item chega ao My Inbox.** A tela do item é o nosso app UI5 e mostra:
   - a operação exata, com o antes e o depois;
   - quem pediu e por quê (o texto da IA);
   - a regra que segurou;
   - os riscos (ex.: o valor passa do limite).
   
   Os botões: **Aprovar**, **Recusar** (com o motivo) e **Pedir mudança** (devolve à IA).
6. **A execução, uma vez só.** Ao aprovar:
   - trava o objeto (enqueue);
   - confere que o estado ainda é o "antes" gravado e que o hash bate;
   - executa a BAPI e fecha a LUW com `BAPI_TRANSACTION_COMMIT`;
   - grava o resultado e marca a pendência como **consumida**.
   
   Se o estado mudou, não executa e pede nova aprovação. Uma segunda tentativa com a mesma chave devolve o resultado da primeira.
7. **A IA fica sabendo.** Ela recebe o resultado na próxima consulta. A prova (quem pediu, quem aprovou, o que mudou e o documento) vai para as evidências.

**Com que usuário executar** [Inferência]:
- **Opção A:** com o usuário técnico da IA, limitado àquela BAPI. O documento mostra o usuário da IA, e a aprovação liga a pessoa.
- **Opção B:** na sessão do aprovador. O documento mostra a pessoa, como numa liberação normal.

A SAP já alertou que um job grava o usuário do passo, por exemplo `BKPF-USNAM` = o usuário da IA, e que a atribuição ao humano pode se perder [Fórum](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119). Recomendamos a **B** para o que é financeiro ou crítico e a **A** para o resto. [A ESCLARECER: a escolha é do Renato.]

### Lacunas da seção 5
- Como a etapa de aprovação do MCP conversa com o *elicitation* da especificação MCP (pedir dado ao usuário do cliente MCP): não pesquisado.
- O SAP Build Process Automation e o Situation Handling ficaram sem fonte.

---

## 6. Como o mercado inventaria e governa agentes, e o que a nossa tela deve mostrar

| Produto | O que inventaria | Como descobre | O que dá para fazer |
|---|---|---|---|
| **ServiceNow AI Control Tower** | Agentes, modelos, servidores MCP e conjuntos de dados, próprios e de terceiros, ligados à CMDB [Fonte de fornecedor](https://servicenow.com/products/ai-control-tower.html) (trecho) | Três mecanismos de descoberta e registro; o servidor MCP passa por um "approval playbook" antes de entrar [Fórum](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445) (trecho) | Ciclo de vida e desligamento; desvio de papel do agente; revisão de agente privilegiado e de agente parado; "kill switch"; o papel AI Security Operator (desativar e reativar sem ser AI Steward); mapa para NIST AI RMF e EU AI Act; publicar o agente no Agent 365 [Fórum](https://www.servicenow.com/community/ai-control-tower-articles/ai-control-tower-what-s-new-in-the-june-2026-release/ta-p/3561445) (trecho) |
| **Microsoft Agent 365 + Entra Agent ID** | O "registro, sistema de registro dos agentes", da Microsoft e de fora [Fonte de fornecedor](https://microsoft.com/en-us/security/blog/2026/05/01/microsoft-agent-365-now-generally-available-expands-capabilities-and-integrations) | Os agentes com Agent ID, os registrados à mão e os **shadow agents** pelo Defender e pelo Intune (página Shadow AI, em preview); sincroniza registros do Bedrock, Google, Databricks e Anthropic [Fonte de fornecedor](https://microsoft.com/en-us/security/blog/2026/05/01/microsoft-agent-365-now-generally-available-expands-capabilities-and-integrations) | Publicar, bloquear, desbloquear, apagar, trocar o dono; regras automáticas (vencer o inativo, bloquear o arriscado); o Entra segue com a identidade e o Conditional Access [Fato](https://learn.microsoft.com/en-us/entra/agent-id/agent-registry-convergence); GA em 05/2026, a US$ 15 por usuário [Fórum](https://venturebeat.com/technology/microsoft-takes-agent-365-out-of-preview-as-shadow-ai-becomes-an-enterprise-threat) |
| **SAP AI Agent Hub** | Agentes, LLMs e servidores MCP | Descoberta automática em SAP, Microsoft, Google, AWS, Databricks e ServiceNow | A nota de risco, a verificação formal (só o MCP verificado roda em produção), a observabilidade e o agent mining [Fonte de fornecedor](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html) |

### O que a nossa tela deve mostrar

**[Inferência]**, a partir do mercado e do que já temos ([IAs e agentes](../IAS_E_AGENTES.md)):
- **Três estados, separados:**
  - **Gerenciada:** cadastrada, com dono, patrocinador, acesso e validade;
  - **Descoberta:** o Raio-X viu entrar por fora da porta (RFC, OData, ADT), com a prova;
  - **Suspensa ou vencida.**
  
  O Agent 365 separa do mesmo jeito o registrado do *shadow*.
- **Por IA ou agente:**
  - o tipo e o estado;
  - o **dono e o patrocinador**;
  - o usuário técnico e o tipo dele;
  - o **modo de identidade** (próprio ou em nome de quem usa);
  - o **modelo, o provedor e a região** (para os agentes do produto);
  - o acesso resumido (o que pode, onde e quanto);
  - a **nota de risco**: o maior dado que alcança (CPF, financeiro), se escreve, se age sozinho;
  - a validade, com a próxima revisão;
  - o uso de 7 dias e as vezes que passou de uma regra;
  - as **aprovações pendentes** e as recusadas;
  - a última atividade e o custo (para os agentes do produto);
  - a **conformidade com a política de API da SAP**: entra só pela porta? Usa só API publicada ou código Z?
- **As ações:** suspender num clique (o "kill switch"), renovar (patrocinador), ajustar o acesso, adotar a descoberta, investigar e exportar a ficha.
- **O que ninguém mais mostra:** a prova de dentro do SAP. O Control Tower, o Agent 365 e o Agent Hub inventariam pelo lado da plataforma de IA. Nenhum deles diz que o usuário `X` leu a tabela `Y` pelo RFC às 3 da manhã. Esse é o nosso lugar.
- [A ESCLARECER: se o produto deve exportar a ficha para o SAP AI Agent Hub (que registros ele aceita de fora); a interface de entrada do Agent Hub não foi pesquisada.]

---

## 7. O nosso desenho: telas, fluxos, o que roda onde, objetos e veredito

### 7.1 As telas do app IA & Agentes

| Parte | O que mostra |
|---|---|
| **O topo** | A frase do estado e os números clicáveis: IAs gerenciadas ativas, IAs descobertas sem cadastro, aprovações esperando, agentes do produto funcionando, IAs com usuário de pessoa ou compartilhado |
| **Aba "IAs conectadas"** (gerenciadas) | Os cartões de hoje, com o patrocinador, o modo de identidade, a nota de risco e o selo da política de API |
| **Aba "Descobertas"** (nova) | O que o Raio-X viu entrar por fora da porta: o usuário, o canal (RFC, OData, ADT), o padrão que parece IA, a primeira e a última vez, a prova; e os botões **Adotar** (abre o "Conectar uma IA" já preenchido), **Não é IA** (com o motivo) e **Bloquear** (o bloqueio do Raio-X) |
| **Aba "Agentes do produto"** | Os agentes, com o **provedor e o modelo** escolhidos, a região, o custo de 30 dias e o estado do ciclo de vida |
| **Aba "Aprovações"** (nova) | As operações seguradas: pendente, aprovada, executada, recusada ou vencida; cada uma com o antes e o depois, quem pediu, quem aprova e o link do item no My Inbox |
| **Configuração** | Os **modelos permitidos** (provedor, modelo, região, cross-geo, mascaramento obrigatório), as ferramentas que exigem aprovação e quem aprova, e o interruptor "criar usuário direto" (só em DEV e SANDBOX) |

### 7.2 Os fluxos, passo a passo

**F1. Conectar uma IA de terceiro** (o assistente de hoje, com três mudanças):
1. Que IA é.
2. Quem é: o nome, o código, o **dono técnico** e o **patrocinador** (obrigatório).
3. **O modo de identidade:** "usuário técnico próprio" ou "em nome de quem usa" (OAuth; ver seção 4).
4. **O usuário técnico:**
   - se já existe, o SAP confere como hoje;
   - se não existe, "**Pedir a criação**": o produto monta o pedido (tipo System, os papéis do acesso, a validade) e manda ao Basis pelo My Inbox; a IA fica "Aguardando o usuário".
5. O acesso, que diz **o que exige aprovação** (por padrão, toda escrita).
6. A validade.
7. Como ligar.
8. A revisão.

**F2. Registrar um agente do produto com a escolha do modelo:**
1. O agente, do catálogo do produto (Investigador e os outros).
2. **O provedor:**
   - "IA da SAP (Generative AI Hub)", que só aparece se o S/4 tem o SDK e um cenário ISLM ativo para o agente;
   - "Anthropic (conta do cliente)";
   - "[depois] Joule Studio".
3. **O modelo**, da lista permitida, com a região e o aviso de cross-geo.
4. **A proteção do dado:** o mascaramento obrigatório (no ISLM, o do *execution flow template*; no direto, o nosso).
5. O teto de uso (chamadas e tokens por dia).
6. O gatilho e a agenda.
7. O usuário técnico do agente (pelo F1, passo 4).
8. **O teste de prova:** um caso de exemplo; só ativa se o teste passa.
9. A ativação, que vai ao patrocinador aprovar.

**F3. O ciclo de vida de um agente ou IA:** **Rascunho → Em teste (DEV) → Aprovado (patrocinador e segurança) → Ativo → Suspenso / Vencido → Desligado.**
- A revisão periódica (o patrocinador renova ou desliga) e o aviso a 30 dias do vencimento.
- A configuração viaja por transporte de DEV a QAS e PRD; o cenário ISLM já é transportável [Fato](https://developers.sap.com/tutorials/abap-islm-simple-genai-scenario.html).
- Toda troca de modelo, acesso ou patrocinador fica no histórico.

**F4. A aprovação humana de uma ação:** o fluxo da [seção 5](#o-fluxo-concreto-ex-a-ia-quer-mudar-um-pedido-de-compra).

**F5. Suspender num clique:**
1. A porta passa a recusar a IA na hora, com o motivo "suspensa".
2. As aprovações pendentes dela são canceladas.
3. Opcional: trava o usuário técnico (`BAPI_USER_LOCK`), pela mesma aprovação do F1 se o produto não tiver a permissão.
4. Nos agentes do produto, o motor para de chamar.

Tudo fica registrado com quem suspendeu e por quê. Quem pode suspender: o administrador de governança, o patrocinador e o papel de segurança, como o AI Security Operator do ServiceNow.

**F6. De descoberta a gerenciada:**
1. O Raio-X marca a entrada por fora.
2. O cartão aparece em "Descobertas".
3. **Adotar** abre o F1 já preenchido com o usuário e o canal.
4. Ao concluir, a IA passa a ser gerenciada, e o canal de fora pode ser bloqueado: ela tem de passar pela porta.

### 7.3 O que roda onde

| Peça | Onde roda |
|---|---|
| O app IA & Agentes (Fiori UI5), a porta MCP, as regras, o Raio-X, as aprovações e o workflow | **No S/4 do cliente** |
| O laço dos agentes do produto, quando o provedor é a IA da SAP | **No S/4**; a inferência vai ao **AI Core do próprio cliente** (BTP), pelo ISLM [Inferência] |
| O laço dos agentes do produto, quando o provedor é a Anthropic | Pela decisão de 25/11, **no nosso servidor**; [A ESCLARECER: ou no S/4, chamando a Anthropic pelo SM59, como em [AGENTES.md](../AGENTES.md)] |
| As IAs de terceiros (Claude Code, Copilot, robôs) | Na máquina ou na nuvem do cliente; entram pela porta |
| Joule Studio, Agent Gateway, AI Agent Hub, Task Center | No BTP do cliente, só se ele já tiver e quiser |

### 7.4 Os objetos

Os que já existem estão citados nos documentos do produto; os **novos** são proposta, com o nome a confirmar.

| Objeto | Para quê | Situação |
|---|---|---|
| `ZUI_AIG_CENTRAL` (serviço RAP) | O cadastro das IAs | Existe ([IAs e agentes](../IAS_E_AGENTES.md)) |
| `ZIF_AIG_IA` (adaptador da IA) | O motor dos agentes fala com o provedor | Existe ([AGENTES.md](../AGENTES.md)) |
| `ZAIG_CHAMADA`, `ZAIG_FORA` | O registro da porta e o que entrou por fora | Existem (README, auditoria dos números) |
| `ZCL_AIG_IA_ISLM` | O adaptador do ABAP AI SDK (`IF_AIC_COMPLETION_API`, ferramentas) | **Novo**; precisa do SDK no S/4 |
| Cenário ISLM por agente (ex.: `ZAIG_INVESTIGADOR`) e o modelo do cenário | A escolha do modelo, transportável | **Novo**; criado no F4469 |
| Tabela dos modelos permitidos | O provedor, o modelo, a região, o cross-geo e o mascaramento | **Nova** |
| Tabela das operações pendentes | A operação exata, o hash, a chave de idempotência, o antes e o depois, o estado e a validade | **Nova** |
| Tabela dos pedidos de usuário | O pedido ao Basis e o resultado | **Nova** |
| Workflow de aprovação (modelo de workflow ou cenário de Flexible Workflow) | O item no My Inbox | **Novo** |
| App UI5 da tela do item (pela SWFVISU) | O antes e o depois na caixa do aprovador | **Novo** |
| Os campos novos no cadastro da IA | O patrocinador, o modo de identidade, a nota de risco e o estado "descoberta" | **Mudança** |

### 7.5 O veredito por peça

| Peça | Veredito | Complexidade | O que falta |
|---|---|---|---|
| Conectar uma IA de terceiro, com patrocinador e pedido de usuário | **Possível agora** | Baixa | Só o nosso código |
| Criar o usuário técnico direto, sem aprovação | **Possível, não recomendado em PRD** | Baixa | A permissão de administrar usuários no produto; deixar só em DEV e SANDBOX |
| Criar o usuário com a aprovação do Basis, executado na sessão dele | **Possível agora** | Média | O workflow e a tela do item |
| Identidade "em nome de quem usa" (OAuth na porta, interseção de permissões) | **Precisa de** um servidor de autorização que o cliente MCP alcance | Alta | Decidir o IAS ou o OAuth do ABAP; a SAP ainda diz que parte está "em preparação" [Fato](https://architecture.learning.sap.com/docs/ref-arch/f4a2c8) |
| Agente do produto pelo ISLM (IA da SAP), com ferramentas | **Precisa de** notas TCI no S/4 + AI Core *extended* + cenário ativo | Média | Na RIEVO: implementar 3513374 e cia. (hoje com status N) e um BTP com AI Core extended |
| Agente do produto pela Anthropic | **Possível agora** | Baixa | A chave cadastrada pelo cliente (já previsto) |
| Agente pelo Joule Studio | **Precisa de** BTP, Joule Studio, IAS e o caminho até a porta | Alta | Licença e o MCP de saída do Agent Gateway (futuro) |
| Escolha do modelo por agente, a partir da lista do admin | **Possível agora** (no ISLM, pelo cenário) | Baixa a média | A tabela e a tela |
| Aprovação humana de uma escrita pelo workflow do SAP e My Inbox | **Possível agora** | Média | O workflow, a tabela de pendências, a execução única e a tela do item |
| Aprovação pelo SAP Task Center | **Precisa de** BTP CPEA, IAS e Work Zone | Média | Opcional; cobra por tarefa |
| Suspender num clique (e travar o usuário) | **Possível agora** | Baixa | Já existe a suspensão; falta o `BAPI_USER_LOCK` opcional |
| Descoberta x gerenciada, com "Adotar" | **Possível agora** | Média | A aba nova sobre o Raio-X |
| Selo da política de API por IA | **Possível agora**, como leitura nossa da política | Média | A regra: só pela porta e só API publicada ou código Z; não é um selo da SAP |
| Exportar a ficha para o SAP AI Agent Hub | **Não sabemos** | — | A interface de entrada do Agent Hub não foi pesquisada |

---

## 8. Perguntas abertas para o dono

1. **O laço dos agentes:** quando o cliente tiver o ISLM, o laço do agente roda **dentro do S/4** (só a inferência vai ao AI Core dele)? Isso muda a decisão "só os agentes rodam fora" para os clientes com BTP.
2. **A ordem dos provedores:** a IA da SAP (ISLM) passa a ser a primeira opção e a Anthropic direta a segunda? O Joule Studio fica só sob pedido?
3. **O teste na RIEVO:** implantamos as notas do ABAP AI SDK (3513374, 3490653, 3668194, 3682148 e 3700379) no S/4 da RIEVO e contratamos ou abrimos um BTP com AI Core *extended* para provar o adaptador da SAP? Sem isso, o adaptador ISLM não sai do papel.
4. **A política de API:** pedimos à SAP, por escrito, a confirmação de que (a) a nossa porta MCP com identidade, limite, registro e aprovação está dentro da Q56 e não é um "caminho não endossado" da Q27; e (b) a IA chamada de dentro do ABAP fica fora da 2.2.2?
5. **O usuário técnico:** o padrão é **propor** (o Basis aprova no My Inbox) e "criar direto" só em DEV e SANDBOX?
6. **O patrocinador:** passa a ser obrigatório em toda IA e agente, como no Entra?
7. **A identidade "em nome de quem usa":** entra no produto agora ou depois? Se entrar, com o IAS (o cliente precisa ter) ou com o OAuth do próprio ABAP?
8. **A aprovação:** a escrita aprovada executa **com o usuário da IA** ou **na sessão de quem aprovou**? E quem aprova por padrão: o dono do processo, a estratégia de liberação do SAP ou o patrocinador da IA?
9. **O escopo da aprovação:** toda escrita passa por aprovação, ou só acima de um limite (valor, quantidade de registros, dado pessoal)?
10. **O Task Center:** oferecemos para quem já tem BTP, ou só o My Inbox do S/4?
11. **O AI Agent Hub:** vale integrar (exportar a nossa ficha para lá) ou ficamos de fora e nos posicionamos como "a visão de dentro do SAP"?
12. **O nome:** o app passa a se chamar "IA & Agentes" na tela também (hoje é "IAs e agentes", `ZAIG_GUARDRAILS`)?

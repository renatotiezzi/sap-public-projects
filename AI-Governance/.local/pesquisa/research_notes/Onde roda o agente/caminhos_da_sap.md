# Onde roda o agente: os caminhos da SAP para um agente que usa a nossa porta MCP

Pesquisa de 27/11/2026. Continua a nota [como_nasce_um_agente.md](../Como%20se%20cria%20um%20agente%20no%20SAP/como_nasce_um_agente.md) e não repete o que está lá. Legenda:
- **[Fato]** a fonte primária foi lida (página da SAP, PDF oficial, código);
- **[Secundária]** blog, imprensa ou fornecedor, lido;
- **[não confirmado]** veio só do resumo da busca, ou a fonte não pôde ser lida, ou há conflito entre fontes.

Várias páginas do help.sap.com (renderizadas por JS), da SAP Community e do sap.com recusaram a leitura (403 ou página vazia). Os PDFs oficiais foram baixados e lidos pelo texto.

---

## Resumo: o que muda a decisão

1. **O ABAP AI SDK tem tool calling.** As interfaces liberadas têm `IF_AIC_COMPLETION_API~REGISTER_FUNCTION`, `IF_AIC_COMPLETION_API_RESULT~GET_TOOL_CALLS` e `IF_AIC_MESSAGE_CONTAINER~ADD_TOOL_RESULTS`. Um loop de agente 100% em ABAP, com o LLM no AI Core, é possível. A nota e o release exatos em que isso entrou: não achei.
2. **O Claude está no Generative AI Hub:** as constantes ativas do SDK oficial vão do 4.5 (Haiku, Sonnet, Opus) ao **Claude 4.8 Opus**, este último adicionado em 01/07/2026. O tool calling no orchestration existe e funciona com o Claude. A região de cada modelo está só na Nota 3437766, que exige login.
3. **O AI Core para o ISLM:** é preciso o plano **extended**, cobrado por token, sem baseline quando se usam só modelos de fundação. O plano free foi **descontinuado em 22/05/2026**, e não há plano mínimo pago com franquia.
4. **A Joule Studio consumindo a nossa porta direto do S/4 pelo Cloud Connector não está documentada.** Todo exemplo achado tem um servidor MCP **no BTP** no meio, e o MCP da Joule Studio não aceita principal propagation. O MCP Gateway da Integration Suite ainda **não faz proxy de um servidor MCP externo** (está no roadmap).
5. **A API Policy, pelo FAQ v1.3 (junho de 2026):**
   - o código Z do cliente é "customer-owned" e fica fora da restrição do §1.2;
   - mas "custom code must not create a pathway for … unendorsed agentic AI interactions";
   - e, para o acesso de agentes externos ao processo de negócio, a SAP endossa o MCP Gateway "rather than direct community-built or customer-operated MCP servers";
   - **a política vale para as aplicações de parceiros**, e a renovação da certificação depende das arquiteturas endossadas.
6. **A concorrência direta já existe:** o Skybuffer vende um **servidor MCP como add-on ABAP no S/4** (SICF), que roda como o usuário logado, com a PFCG e o registro, e conversa com a Joule por A2A e com o MCP Gateway. É quase a nossa porta. A própria SAP tem o **Access Governance and Security Assistant**, com agentes de revisão de certificação, de log de acesso de emergência e de outliers.

---

## 1. ABAP AI SDK (ISLM): o tool calling

### O que está confirmado
- **A documentação da SAP lista o "function calling"** entre os componentes de reuso do SDK, ao lado de prompt completion, biblioteca de prompts e tratamento de exceção. Já estava na nota anterior ([IA_E_AGENTES.md §1.6](../../../../docs/apps/IA_E_AGENTES.md), que cita o [help.sap.com](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/abap-ai-sdk-powered-by-intelligent-scenario-lifecycle-management)). A página não renderizou nesta leitura.
- **Os métodos das interfaces liberadas** [Fato, por código]:
  - o repositório [IlyaPrusakou/aipf](https://github.com/IlyaPrusakou/aipf) ("ABAP Agent", criado em 14/11/2025, último push em 11/07/2026) tem classes Z que **implementam as interfaces liberadas da SAP** para servir de dublê de teste;
  - uma classe ABAP só ativa se implementar todos os métodos da interface, então a lista abaixo é a lista dos métodos das interfaces no sistema do autor (o release dele não aparece).
  - `IF_AIC_COMPLETION_API`: `CREATE_MESSAGE_CONTAINER`, `DEFINE_RESPONSE_FORMAT`, `EXECUTE_FOR_MESSAGES`, `EXECUTE_FOR_STRING`, `GET_PARAMETER_SETTER`, **`REGISTER_FUNCTION`** ([arquivo](https://github.com/IlyaPrusakou/aipf/blob/main/src/zpru_agent_example/zpru_agent_example_environment/zpru_agent_example_ai/zpru_cl_aic_completion_api.clas.abap));
  - `IF_AIC_COMPLETION_API_RESULT`: `GET_CHOICES`, `GET_COMPLETION`, `GET_FINISH_REASON`, `GET_ORIGINAL_FINISH_REASON`, `GET_RESPONSE_FORMAT_REFUSAL`, os contadores de token, `GET_RUNTIME_MS` e **`GET_TOOL_CALLS`** ([arquivo](https://github.com/IlyaPrusakou/aipf/blob/main/src/zpru_agent_example/zpru_agent_example_environment/zpru_agent_example_ai/zpru_cl_aic_completion_api_res.clas.abap));
  - `IF_AIC_MESSAGE_CONTAINER`: `ADD_ASSISTANT_MESSAGE`, **`ADD_TOOL_RESULTS`**, `ADD_USER_MEDIA_MESSAGE`, `ADD_USER_MESSAGE`, `GET_MESSAGES`, `SET_SYSTEM_ROLE` ([arquivo](https://github.com/IlyaPrusakou/aipf/blob/main/src/zpru_agent_example/zpru_agent_example_environment/zpru_agent_example_ai/zpru_cl_aic_message_container.clas.abap));
  - `IF_AIC_COMPLETION_PARAMETERS`: `SET_ANY_PARAMETER`, `SET_MAXIMUM_TOKENS`, `SET_TEMPERATURE`.
- **O loop**, como o post da SAP Community descreve [não confirmado: a página deu 403; vale o trecho da busca] ([Building an ABAP AI Agent…](https://community.sap.com/t5/technology-blog-posts-by-sap/building-an-abap-ai-agent-from-a-configuration-question-to-live-sap/ba-p/14512882)):
  - registrar as funções (o post converte as descrições em "function schemas" por RTTI);
  - `EXECUTE_FOR_MESSAGES` e ler `GET_TOOL_CALLS`;
  - executar a ferramenta em ABAP e gravar com `SET_CALL_RESULT` em cada chamada;
  - devolver com `ADD_TOOL_RESULTS` e repetir.
- **Um bug no exemplo da SAP** [Secundária]: um gerador de código de terceiros diz corrigir "the upstream SAP sample's undeclared-tool_calls bug", em que a tabela de `tool_calls` não era declarada antes do `ADD_TOOL_RESULTS` ([glama.ai — abap-mcp, scaffold_abap_ai_sdk](https://glama.ai/mcp/servers/palimkarakshay/abap-mcp/tools/scaffold_abap_ai_sdk)). O exemplo da SAP em si: não localizado.

### Esqueleto do loop (montado dos nomes acima; as assinaturas não foram lidas na fonte da SAP)
```abap
DATA(api) = cl_aic_islm_compl_api_factory=>get( )->create_instance( islm_scenario = 'ZAIG_AGENTE' ).
api->register_function( ... ).                  " uma por ferramenta da porta (ler tabela, ler código...)
DATA(msgs) = api->create_message_container( ).
msgs->set_system_role( `Você investiga casos de segurança...` ).
msgs->add_user_message( lv_caso ).
DO lv_teto_passos TIMES.
  DATA(res) = api->execute_for_messages( msgs ).
  DATA(calls) = res->get_tool_calls( ).
  IF calls IS INITIAL. EXIT. ENDIF.              " o modelo respondeu sem pedir ferramenta
  " para cada chamada: perfil/categoria/teto/máscara da porta -> executa -> registra
  " -> set_call_result( ) na chamada
  msgs->add_tool_results( calls ).
ENDDO.
```
- **Release e nota:** em que SP, nota ou TCI o `REGISTER_FUNCTION` entrou: **não achei.**
  - O cheat sheet oficial ([SAP-samples/abap-cheat-sheets 30_Generative_AI](https://github.com/SAP-samples/abap-cheat-sheets/blob/main/30_Generative_AI.md)) não cobre o function calling [Fato].
  - O tutorial do orchestration a partir do ABAP ([developers.sap.com — abap-islm-orchestration-service-consumption](https://developers.sap.com/tutorials/abap-islm-orchestration-service-consumption.html)) usa `CL_AIC_ISLM_ORCH_API_FACTORY`, um JSON com `anthropic--claude-4-sonnet` e as exceções `CX_AIC_ORCHESTRATION_API`; não fala de ferramentas [Fato].
  - **A conferir no S/4 da RIEVO** depois de implementar as notas 3513374 e 3490653: o método `REGISTER_FUNCTION` na SE24 ou no ADT. Hoje as classes não existem lá (registrado em IA_E_AGENTES.md §1.6).

### O orchestration service do Generative AI Hub e as ferramentas
- **O SDK Python oficial** [Fato] ([release notes do generative-ai-hub-sdk](https://help.sap.com/doc/generative-ai-hub-sdk/CLOUD/en-US/_reference/RELEASE_NOTES.html)):
  - 5.3.4: "Added support for function calling in the orchestration service";
  - 5.7.5: a correção "allow tool binding with Claude 4";
  - 5.11.0: o suporte à Orchestration V2 API.
- **No What's New do AI Core** [Fato] ([SAP AI Core, PDF de 16/11/2026](https://help.sap.com/doc/c31b38b32a5d4e07a4488cb0f8bb55d9/CLOUD/en-US/f17fa8568d0448c685f2a0301061a6ee.pdf)):
  - em 29/09/2026, o campo `model.params.tools` permite a "dynamic tool assembly at runtime without requiring tools to be predefined in a prompt template", e o `provider_specific_fields` devolve o que o provedor manda além do esquema do Chat Completions;
  - há métricas de avaliação "designed to evaluate tool calling" no Prompt Optimization.
- **A leitura:** o orchestration aceita ferramentas, inclusive montadas em tempo de execução, e com o Claude. O loop ABAP pode ir pelo `CL_AIC_ISLM_COMPL_API_FACTORY` (completion com `REGISTER_FUNCTION`) ou pelo `CL_AIC_ISLM_ORCH_API_FACTORY` (o JSON do orchestration com tools, que somam o masking e o filtro).
  - Que o cliente ABAP do orchestration passe `tools` no JSON: **não confirmado.** Um trecho do help.sap.com ("Utilization of the Orchestration Service") listava o function calling como limitação; essa página não renderizou.
- **O modelo de ABAP da SAP:** o **SAP-ABAP-1** está no Generative AI Hub, treinado num corpus de ABAP e CDS, só pelo orchestration, com o system prompt predefinido [não confirmado, trecho] ([community.sap.com — Your 2026 Roadmap to Getting Started with ABAP AI and ABAP-1](https://community.sap.com/t5/technology-blog-posts-by-sap/your-2026-roadmap-to-getting-started-with-abap-ai-and-abap-1/ba-p/14312060)). É candidato natural para o agente de revisão de código.

---

## 2. Claude no Generative AI Hub

- **As constantes do SDK Java oficial** [Fato] ([OrchestrationAiModel](https://sap.github.io/ai-sdk/java-api/v1/com/sap/ai/sdk/orchestration/OrchestrationAiModel.html)):
  - ativas: `CLAUDE_4_OPUS`, `CLAUDE_4_5_HAIKU`, `CLAUDE_4_5_SONNET`, `CLAUDE_4_5_OPUS`, `CLAUDE_4_6_SONNET`, `CLAUDE_4_6_OPUS`, `CLAUDE_4_7_OPUS` e `CLAUDE_4_8_OPUS`;
  - descontinuadas: as 3.x e a `CLAUDE_4_SONNET` (que manda trocar pela 4.5 Sonnet).
- **As datas no What's New do AI Core** [Fato] ([PDF de 16/11/2026](https://help.sap.com/doc/c31b38b32a5d4e07a4488cb0f8bb55d9/CLOUD/en-US/f17fa8568d0448c685f2a0301061a6ee.pdf)):
  - Claude 3.7 Sonnet (2025);
  - Claude Opus 4 e Sonnet 4 (2025);
  - Claude 4.5 Haiku e Claude Opus 4.5 (19/01/2026);
  - Claude Opus 4.6 (01/03/2026);
  - Claude Opus 4.7 (08/05/2026);
  - `anthropic--claude-4.8-opus` (01/07/2026);
  - várias entradas dizem "Additional selected models … from Anthropic via AWS Bedrock". O Claude chega ao Hub **pelo Bedrock**.
- **O ID do modelo:** `anthropic--claude-<versão>-<família>`, por exemplo `anthropic--claude-4.5-sonnet` [Secundária] ([chrwittm.github.io, 29/01/2026](https://chrwittm.github.io/posts/2026-01-29-sap-orchestration-hello-world)).
- **Tool use:** o orchestration tem tool calling (seção 1), e o SDK Python corrigiu o "tool binding with Claude 4" [Fato]. O Claude no Hub, portanto, faz tool use pelo esquema harmonizado (estilo OpenAI) do orchestration.
- **Regiões:**
  - a lista por região está na **Nota SAP 3437766**, que o PDF cita em toda entrada de modelo e que exige login: **não lida**;
  - o próprio PDF prevê "automatic fallbacks if processing fails (for example, due to unsupported models in a region)" [Fato], ou seja, os modelos variam por região;
  - o Claude no eu10 (Frankfurt): **não confirmado**;
  - a página do Hub lista as regiões AWS, com Frankfurt marcada "EU Access" [não confirmado, trecho] ([sap.com — generative AI hub](https://www.sap.com/products/artificial-intelligence/generative-ai-hub.html)).
- **O anúncio SAP e Anthropic** (maio de 2026): o Claude é "foundational model" no Business AI Platform e na camada de orquestração da Joule, por MCP [Secundária] ([ERP Today, 20/05/2026](https://erp.today/sap-anthropic-claude-joule-mcp/)). Sem modelos, regiões nem datas de GA.

---

## 3. A Joule Studio consumindo a nossa porta MCP no S/4 on-premise

### O que está documentado
- **O cadastro do MCP na Joule Studio** é por um destino HTTP do BTP com `sap-joule-studio-mcp-server=true`, transporte streamable HTTP e a URL sem `/mcp` (já na nota anterior).
  - O exemplo de destino MCP que achei usa `Authentication=OAuth2ClientCredentials` e `ProxyType=Internet` [Secundária] ([saptix.com, 25/08/2026](https://saptix.com/2026/08/25/oauth-for-joule-agents-step-by-step-developer-guide/)).
  - Um post cita também `sap.mcp.tools.enabled=true`, em conflito com outro [não confirmado].
- **A principal propagation:** a tabela de autenticação do MCP na Joule Studio a marca como não compatível com servidores MCP e recomenda client credentials [não confirmado: a página do help não renderiza; vale o trecho] ([help.sap.com — Add MCP Servers to Your Joule Agent](https://help.sap.com/docs/Joule_Studio/45f9d2b8914b4f0ba731570ff9a85313/3d9dfad0bc39468292d508f0808a12fe.html)).
- **O padrão on-premise que todo mundo usa** é Joule Studio → **servidor MCP no BTP (Cloud Foundry)** → destino OnPremise → Cloud Connector → S/4 [Secundária]:
  - a Mindset Consulting montou 9 servidores MCP com 132 ferramentas no CF, contra um S/4HANA 2023 on-premise;
  - "Calls from a Joule agent to an MCP server run under a service identity, not the identity of the business user";
  - fonte: [mindsetconsulting.com, 07/05/2026](https://www.mindsetconsulting.com/building-joule-agents-that-actually-ship/).
- **O Cloud Connector com a Joule Studio:** o post de Felix Bartler (SAP, 28/10/2025) mostra o destino com Proxy Type On-Premise para **Actions** (OpenAPI), não para MCP [Secundária] ([espelho em hirekraft.ai](https://hirekraft.ai/2025/10/knowledge-hub-206/); o original na Community deu 403).
- **Destino MCP da Joule Studio com `ProxyType=OnPremise`** apontando direto para um ICF do S/4: **não achei nenhum documento, nem a favor nem contra.**

### O MCP Gateway da Integration Suite (a alternativa endossada)
- **O que é e o que exige** [Fato] ([developers.sap.com — Build and Govern MCP Servers with SAP Integration Suite](https://developers.sap.com/tutorials/btp-integration-suite-mcp-gateway.html)):
  - exige a Integration Suite **Premium ou Enhanced Edition** e o runtime **Integration Cell**;
  - o servidor MCP nasce de um **API artifact** (com spec OpenAPI);
  - os clientes autenticam por client credentials (Bearer da subscrição no Developer Hub);
  - "your MCP server can be picked up by both SAP and non-SAP AI Agents".
- **As outras fontes do servidor MCP:**
  - um servidor MCP a partir de um **HTTP endpoint com OpenAPI**, com origem por URL ou por **Destination**, até 50 ferramentas por servidor [não confirmado, trecho] ([help.sap.com — Create an MCP Server from an HTTP Endpoint](https://help.sap.com/docs/integration-suite/isuite-integrations-and-apis/create-mcp-server-from-http-endpoint?locale=en-US));
  - se o destino pode ser OnPremise (Cloud Connector): **não confirmado** na página oficial; posts da comunidade usam `ProxyType=OnPremise` para o S/4 com principal propagation [não confirmado, trecho] ([community.sap.com — Principal Propagation for MCP Servers, Integration Suite to S/4HANA On-Premise](https://community.sap.com/t5/technology-blog-posts-by-sap/principal-propagation-for-mcp-servers-sap-integration-suite-to-sap-s-4hana/ba-p/14488140)).
- **A Joule Studio vê esses servidores:** "MCP Servers created in SAP Integration Suite are also accessible in the Joule studio" [Fato] ([architecture.learning.sap.com — A2A and MCP, 26/10/2026](https://architecture.learning.sap.com/docs/ref-arch/76ec36)).
- **O que ainda falta, segundo um fornecedor** [Secundária] ([agenticintegrationhub.com, nov/2026](https://agenticintegrationhub.com/articles/sap-integration-suite-mcp-gateway)):
  - o **proxy de um servidor MCP externo** "not a current capability", no roadmap;
  - a principal propagation "Rolling out (from the September 2026 update)";
  - MCP no Edge Integration Cell (o runtime gerido pelo cliente) em Q1/2027.
  - Isso contradiz em parte o tutorial da SAP, que diz que o Gateway agrega "external MCP servers".
- **A segurança que a SAP pede de um MCP de terceiro** [Fato] ([architecture.learning.sap.com — Third-Party MCP Access to SAP Solutions, 26/10/2026](https://architecture.learning.sap.com/docs/ref-arch/137800)):
  - o servidor "must never proxy the caller's auth token directly to a downstream API", e sim fazer **token exchange (RFC 8693)**, mantendo o usuário original para a autorização e a auditoria e com o escopo mínimo por ferramenta;
  - o registro de toda invocação de ferramenta, com o dado pessoal mascarado;
  - limites de taxa abaixo das cotas da API SAP;
  - o OWASP MCP Top 10.
  - A página não trata de MCP rodando dentro do ABAP: só de MCP no BTP (padrão 2) ou de terceiro (padrão 1).

### O que isso significa para a nossa porta (a minha leitura)
- **Direto (destino MCP OnPremise na Joule Studio):** não há prova de que funcione nem de que seja suportado; o MCP da Joule Studio entraria com o usuário técnico (sem principal propagation), o que quebra o "quem fez o quê" da porta.
- **Endossado:** publicar as ferramentas da porta como API (OpenAPI) e criar o servidor MCP no MCP Gateway da Integration Suite, com destino pelo Cloud Connector. Assim a porta vira ferramenta da Joule Studio e de agentes externos pela via que o FAQ da API Policy endossa (seção 5).
  - O custo é do cliente: Integration Suite Premium ou Enhanced e o Integration Cell.
  - A porta perde o protocolo MCP nativo, porque o Gateway fala MCP e chama a nossa API REST.

---

## 4. A SAP e o MCP no ABAP

- **ADT MCP Server, o oficial e único da SAP ligado ao ABAP** [Fato] ([developers.sap.com — abap-dev-adt-mcp-server-tools](https://developers.sap.com/tutorials/abap-dev-adt-mcp-server-tools.html)):
  - é um servidor HTTP **local, dentro da extensão ABAP Development Tools for VS Code**, na porta 2236 por padrão;
  - liga-se em `adt.mcpServer.enabled`, e "experimental … not intended for productive use";
  - as ferramentas são de **desenvolvimento**: ativar, ATC, criar objetos, gerar RAP, ABAP Unit, transportes;
  - age pela sessão e pelas autorizações do desenvolvedor.
  - Há o equivalente no Eclipse, com token gerado [Secundária] ([analyticslegends.ai, 21/10/2026](https://analyticslegends.ai/guides/sap-mcp-servers/)).
- **Um artigo de prática diz** que o "ABAP MCP Server" lê dados de tabela, executa RFC, autentica por Bearer e registra na transação `MCP_CALL` [Secundária, conflitante] ([dev.to, 09/10/2026](https://dev.to/ayraix/the-abap-mcp-server-is-live-what-saps-agentic-ide-bet-means-for-your-s4-program-58jf)).
  - Isso contradiz o tutorial oficial e o FAQ da API Policy: o Q33 diz que as APIs do ADT **não** são para "programmatic reading of application tables … SQL execution … agentic AI workflows operating on business data".
  - **Trato como não confiável.**
- **A lista dos MCP oficiais da SAP** [Secundária] ([github.com/marianfoo/sap-ai-mcp-servers](https://github.com/marianfoo/sap-ai-mcp-servers)):
  - ADT, Fiori, CAP, UI5, MDK, UI5 Web Components, BTP Administration e LeanIX;
  - **nenhum servidor MCP oficial da SAP roda dentro do ABAP nem expõe dado de negócio do S/4.**
- **Para o dado de negócio, a SAP oferece:**
  - o MCP Gateway da Integration Suite (seção 3);
  - os MCP "gerados" pela Joule Studio, a partir do catálogo semântico de APIs da SAP, "enriched with domain knowledge" [Fato] ([architecture.learning.sap.com/docs/ref-arch/137800](https://architecture.learning.sap.com/docs/ref-arch/137800)).
- **O catálogo da SAP:** o **AI Skills Library** ([skills.cloud.sap](https://skills.cloud.sap)) lista skills, plugins e servidores MCP, com o filtro SAP ou Third-Party [Fato].
  - No Joule Work, os conectores MCP entram por URL e autenticação None, Bearer ou OAuth 2.0, e o catálogo marca o nível de confiança: "SAP Certified, Partner Verified, Community" [Fato] ([learning.sap.com — Connecting to Systems with MCP](https://learning.sap.com/courses/using-joule-work/connecting-to-systems-with-mcp_bc2435ca-7c22-4ddf-94d8-5f8094e490eb)).
  - É um canal de vitrine possível para parceiros; como submeter um servidor MCP (não uma skill): **não achei**.
  - O Joule Work Desktop está em Early Adopter Care [Secundária] ([analyticslegends.ai](https://analyticslegends.ai/guides/sap-mcp-servers/)).

---

## 5. A API Policy (v.4.2026a) e o FAQ (v1.3, junho de 2026)

### O texto da política
[Fato] ([API_Policy_latest.pdf, v.4.2026a, PDF de 24/04/2026](https://help.sap.com/doc/sap-api-policy/latest/en-US/API_Policy_latest.pdf)). Citação única: o §2.2.2 proíbe, fora das "SAP-endorsed architectures", a "interaction or integration with (semi-) autonomous or generative AI systems that plan, select, or execute sequences of API calls".
- **O que conta como "API":** a política define "APIs" como as interfaces de programação, as extensões e as interfaces de transmissão de dados "made available as part of SAP solutions".
- **§1.2:** a exceção para "custom-developed ABAP interfaces in private cloud and on-premise deployments".
- **§2.2.1:** proíbe o uso para análise competitiva, para cenários fora do "Documented Use" e o que arrisque o desempenho do sistema.
- **§2.2.2(b):** proíbe a extração sistemática ou em larga escala.
- **§3:** o monitoramento; e não contornar os controles "through intermediary services, custom code or developments, proxies, gateways".

### O que o FAQ v1.3 diz e importa para nós
[Fato] ([SAP_API_Policy_FAQ_v1.3_June.pdf](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf)); paráfrases, salvo indicação.
- **Q4:** a política se aplica às **aplicações de parceiros**, incluindo as SAP Solution Extensions.
- **Q27, o código Z:**
  - interfaces no namespace do cliente (ABAP, OData, CDS, RFC) são "custom-developed" e não são proibidas por si;
  - mas "its compliant use … is determined by the underlying SAP components it interacts with";
  - e o código Z "must not create a pathway for use cases like unendorsed agentic AI interactions or mass data extraction".
- **Q24 e Q26:** "any interface your organisation has built in the customer namespace … is customer-owned code and the policy's restriction does not apply to them", desde que o uso siga o resto da política. "It does not reach into the Z namespace".
- **Q33, o ADT:** as APIs do ADT são internas e só para desenvolvimento; não servem para ler tabela de aplicação, executar SQL ou rodar "agentic AI workflows operating on business data".
  - Não afeta o produto, que lê pelo próprio ABAP; afeta qualquer ferramenta nossa que leia tabela pelo ADT.
- **Q35, as arquiteturas endossadas:**
  1. o MCP Gateway na Integration Suite;
  2. os servidores MCP fornecidos pela SAP via Joule Studio;
  3. o A2A (via o Agent Gateway).
  - O Q36 acrescenta o BDC/Delta Sharing para o acesso analítico.
- **Q37:** os agentes e MCP custom no BTP também estão sujeitos à política. Os MCP publicados pela SAP (CAP, UI5, Fiori) são endossados por si.
- **Q39:** "For enterprise business process access by external AI agents, SAP endorses the MCP Gateway … rather than direct community-built or customer-operated MCP servers", até a especificação do MCP amadurecer, quando "SAP will expand endorsed integration pathways".
- **Q40:** o RPA determinístico, sem LLM decidindo, fica fora do §2.2.2.
- **Q52 e Q53, as certificações:**
  - as concluídas não serão revogadas, mas "future certification renewals will be contingent upon adherence to the current Integration Certification guidelines, which are aligned with the API Policy and the endorsed architectures";
  - a Integration Certification existe "for the endorsed pathways".
- **Q56:** MCP de terceiro ou custom é permitido se cumprir a política, com autenticação e autorização em cada conexão e respeito às cotas. "SAP provides no support or stability guarantees".

### Vale para um add-on ABAP que lê tabela pelo próprio código e chama um LLM de fora?
**A política e o FAQ não falam desse caso.** O que segue é interpretação minha, não confirmada pela SAP.
- **A favor:**
  - a porta e as ferramentas são código no namespace do parceiro e do cliente (Q24, Q26, Q27);
  - o Open SQL sobre tabelas não é um "Published API" nem um "API interno rotulado";
  - um job que só manda texto ao LLM e recebe texto não é "IA que planeja sequências de chamadas".
- **Contra:**
  - um LLM que escolhe quais ferramentas da porta chamar, e em que ordem, é exatamente o padrão do §2.2.2;
  - o Q27 diz que o código Z não pode ser "pathway for … unendorsed agentic AI";
  - o Q39 prefere o MCP Gateway a "customer-operated MCP servers";
  - o Q4 inclui as aplicações de parceiros;
  - o Q52 amarra a certificação às arquiteturas endossadas.
  - Para um produto de parceiro vendido a muitos clientes, o risco é comercial (certificação, SAP Store, a conversa com o AE do cliente), mais do que técnico.
- **Onde fica menos exposto:**
  1. um loop com **fluxo determinístico** (o código escolhe as ferramentas e o LLM só resume ou classifica), que fica fora do §2.2.2 pelo espírito do Q40;
  2. o agente com o LLM **no AI Core do cliente**, pelo ISLM. O FAQ cita o AI Core e o Generative AI Hub (Q36) como parte da plataforma endossada, mas não diz que o ISLM é uma "arquitetura endossada" para o agente;
  3. a porta exposta a agentes externos **pelo MCP Gateway** (seção 3).
- **Uma posição pública da SAP** sobre o LLM dentro do ABAP à luz do §2.2.2: um blog de membro diz que a pergunta "remains unanswered" [não confirmado, trecho] ([community.sap.com — SAP's API Policy on AI Agents: What It Prohibits, Allows, and Leaves Open](https://community.sap.com/t5/technology-blog-posts-by-members/sap-s-api-policy-on-ai-agents-what-it-prohibits-allows-and-leaves-open/ba-p/14475119)).

### Posições de terceiros
- **Forrester:** a política é "the wrong strategy", uma tentativa de virar o "gatekeeper of enterprise AI".
  - Recomenda exigir da SAP, por escrito, o grandfathering, os limites e o preço de 2027.
  - Lembra que a Joule Studio, o runtime e o A2A são grátis até 31/12/2026.
  - Fonte: [Forrester, 20/05/2026](https://www.forrester.com/blogs/sap-is-attempting-to-become-the-gatekeeper-of-enterprise-ai-cios-should-push-back/) [Secundária].
- **ERP Today / SAPinsider:**
  - "customer-developed interfaces remain permitted, including custom ABAP interfaces";
  - o RPA fica de fora;
  - "customers can use third-party or custom MCP servers, provided they comply";
  - fonte: [ERP Today, 14/09/2026](https://erp.today/sap-api-policy-integrations-custom-abap-ai-agents/) [Secundária].
- **DSAG:**
  - o CTO Stefan Nogly diz que as regras estão mal definidas e podem frear a adoção de IA;
  - o presidente Jens Hungershausen: "The unclear formulation of the policy creates uncertainty on the customer side";
  - [não confirmado, trecho; o comunicado da DSAG não foi lido].
- **Gartner:** teria chamado a política de "Indirect Access 2.0" [não confirmado, trecho].
- **ASUG:** só a visão geral, sem posição forte ([ASUG](https://www.asug.com/insights/sap-api-policy-overview-api-availability-agentic-ai-architectures-and-impacts-on-existing-integrations)) [não confirmado, trecho].

---

## 6. O custo prático

### SAP AI Core (o que o ISLM precisa)
[Fato] ([SAP AI Core, PDF de 16/11/2026](https://help.sap.com/doc/c31b38b32a5d4e07a4488cb0f8bb55d9/CLOUD/en-US/f17fa8568d0448c685f2a0301061a6ee.pdf), §1.1 e §4.1.4.1):
- "The generative AI hub is available only as part of the extended service plan."
- **Os planos:**
  - Standard: produção sem IA generativa, "pay per resource + baseline charge";
  - Extended: produção com o Hub, "pay per resource + model/token usage";
  - os dois exigem conta enterprise;
  - dá para subir de Standard para Extended, mas não para descer.
- **Com só modelos de fundação e grounding,** a plataforma "waives compute, storage, and baseline costs", e a cobrança é só por token.
- **A conversão:** os tokens viram GenAI tokens (a taxa por modelo está na Nota 3437766) e depois capacity units (CU).
  - O exemplo da SAP: 25.000 pedidos de 3.500 tokens de entrada e 300 de saída dão 232,25 CU; o fator 1,90385 do exemplo é "fictitious".
- **O plano free** foi descontinuado em **22/05/2026** (Nota 3735945). Resta o trial de 30 dias com o Hub.
- **O plano mínimo do cliente:** uma instância **extended** do AI Core numa subconta enterprise, paga pelo BTPEA, CPEA ou pay-as-you-go. Sem taxa fixa quando só se usam modelos de fundação.
- **O preço do CU em moeda:** depende do contrato e da calculadora do Discovery Center. Não publicado nas fontes lidas.

### Joule Studio e Joule Agents (2027)
- **O preço de 2027: não publicado.** O SAPinsider de 10/11/2026 repete "free through December 2026" para "select customers" e uma redução de 50% no custo por tarefa, sem tabela ([SAPinsider](https://sapinsider.org/blogs/sap-makes-its-cost-case-for-joule-studio-as-the-free-runtime-window-nears-its-end)) [Secundária].
- **As taxas por ação conflitam** [não confirmado; o sap.com deu 403]:
  - a página de preços da SAP (trecho): Standard 0,02 e Advanced 0,05 AI Units por "agent action";
  - um post da SAP Community (trecho): Basic 0,005, Standard 0,01 e Advanced 0,025 AI Units por passo para os agentes da Joule Studio;
  - um terceiro cita o "whitepaper v10.2026" com 0,02 e 0,05 ([redresscompliance.com](https://redresscompliance.com/sap-joule-ai-units-licensing-pillar-2026)) [Secundária].
- **As AI Units:**
  - compra mínima de 100 por ano, que expiram em 12 meses;
  - o preço unitário é negociado por contrato, sem preço de lista público;
  - fonte: [redresscompliance.com, 24/06/2026, atualizado em 23/09/2026](https://redresscompliance.com/sap-joule-ai-units-licensing-pillar-2026) [Secundária].
- **As ofertas do Joule Work:** 15.000 ações sem custo para quem já tem AI Units e 500 AI Units grátis por 12 meses para cliente novo [não confirmado, trecho do sap.com].
- **O whitepaper oficial** "Understanding the SAP Business AI Commercial Model" ([sap.com/documents/2026/07/…](https://www.sap.com/documents/2026/07/68a7db71-5a7f-0010-bca6-c68f7e60039b.html)) deu 403, e não foi lido.

---

## 7. Parceiros com IA "dentro do SAP"

| Parceiro / produto | Arquitetura | O LLM | Fonte e grau |
|---|---|---|---|
| **Skybuffer AI**, MCP server para ECC e S/4 | **Add-on ABAP no S/4 ou ECC** (SICF, desde a 7.01), sem BTP. As ferramentas são classes ABAP num registro MCP, transportadas. "Every call runs as the signed-in user, with SAP authorizations enforced in the ABAP kernel." Registra as mudanças "next to the user who made it". Conversa com Claude, ChatGPT, Copilot e **a Joule por A2A**; o MCP Gateway "can sit in front of it". | Do cliente (qualquer cliente MCP); a plataforma tem também LLM local no HANA (Llama 3.1 8B citado) | [skybuffer.com/mcp-server](https://www.skybuffer.com/mcp-server/) [Secundária, do fornecedor]. A SAP o lista como "the only SAP-certified, on-premises Business AI platform", com o selo "Built with SAP Business AI" (abril de 2025) [não confirmado, trecho do sap.com] |
| **SecurityBridge**, Code Vulnerability Analyzer (release 6.34, abril de 2025) | Add-on certificado que roda dentro do SAP, "no external servers"; a IA explica o código ABAP e as vulnerabilidades e sugere a correção | **Não revelado** | [SAPinsider](https://sapinsider.org/blogs/security-bridge-releases-ai-powered-abap-analysis/), [Intelligent CISO](https://www.intelligentciso.com/2025/04/24/securitybridge-launches-ai-powered-sap-code-analyser/) [não confirmado, trecho] |
| **Pathlock** (plataforma Nexus, jun/2026) | Trata o agente como uma identidade, com acesso por tarefa e revisado; pesquisa sobre a falta de rastreio do que o agente faz no ERP | Não revelado | [SAPinsider](https://sapinsider.org/map/many-organizations-cannot-fully-verify-what-ai-agents-do-in-business-systems) [não confirmado, trecho] |
| **Onapsis**, SAP Security Advisor com IA | Orientação de correção; plataforma externa ao SAP | Não revelado | [não confirmado, trecho] |
| **SAP**, Access Governance and Security Assistant | Joule Assistant que orquestra Joule Agents e agentes custom: revisão de certificação, log de acesso de emergência, ameaças, outliers de acesso, pedidos de acesso. Um comparativo de terceiros dá o GA para Q1/2027. | SAP (Joule) | [sap.com — access governance AI](https://www.sap.com/india/use-cases/joule-assistant/access-governance-ai); o GA por [smartgrc.eu](https://smartgrc.eu/sod-tools/) [não confirmado, trecho] |

- **O programa da SAP para parceiros com IA** [não confirmado, trecho]:
  - a certificação antiga "BTP-EXT-GenAI" (2024) exigia o app no runtime do BTP e o uso do Generative AI Hub ([sap.com/documents/2024/07/…](https://www.sap.com/documents/2024/07/7e65c822-cb7e-0010-bca6-c68f7e60039b.html));
  - o programa "SAP Business AI validated" de 2026 pede soluções feitas com a Joule Studio, implantadas no runtime do Business AI Platform, com o SAP Cloud SDK for AI;
  - com o FAQ Q52 e Q53, a tendência é: **ser vendável "pelo SAP", com o selo de IA, passa pelo BTP, pelo AI Core e pela Joule Studio, não por um add-on ABAP com LLM de fora.**
- **Um add-on de revisão de código ABAP com IA listado no SAP Store:** não achei.

---

## O que não achei
- O release, SP, nota ou TCI em que o `REGISTER_FUNCTION` e o `GET_TOOL_CALLS` entraram no ABAP AI SDK, e as assinaturas oficiais (o help.sap.com não renderiza).
- Se o cliente ABAP do orchestration (`CL_AIC_ISLM_ORCH_API_FACTORY`) aceita `tools` no JSON.
- A disponibilidade do Claude por região do BTP (Nota 3437766, com login).
- Um documento que confirme ou negue um destino MCP da Joule Studio com `ProxyType=OnPremise` direto num ICF do S/4.
- A data de GA e a lista oficial de fontes do MCP Gateway (se o HTTP endpoint aceita destino OnPremise; se já faz proxy de MCP externo).
- Como um parceiro publica um servidor MCP no AI Skills Library (skills.cloud.sap) com o selo "Partner Verified".
- Uma posição da SAP sobre um add-on ABAP de parceiro com um LLM em loop de ferramentas, à luz do §2.2.2 e do Q27.
- O preço de 2027 da Joule Studio, a tabela oficial das AI Units por ação e o preço do CU em moeda.
- O LLM e a arquitetura do SecurityBridge CVA, e um parceiro de revisão de código ABAP com IA no SAP Store.
- O texto do comunicado da DSAG e a nota da Gartner.

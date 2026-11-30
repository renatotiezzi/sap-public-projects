# O estudo do crivo: como nada entra no SAP sem passar por ele

Versão 1.0 · 10/11/2026

O estudo que sustenta o [desenho-alvo](ARQUITETURA.md): o que o SAP já oferece em cada canal, como um portão conversa com um agente desconhecido e quem já vende parte disso. Três pesquisas na web em 10/11/2026, cada afirmação com a fonte; o que não se confirmou está marcado. Nada aqui foi testado num sistema: o piloto é que prova.

## 1. A conclusão em uma frase

Nenhum controle do SAP, sozinho, cobre todos os canais e ainda barra. O crivo perfeito tem quatro anéis: **a porta única para máquina** (o Portão, com a rede e as chaves fechadas para todo o resto), **o registro nativo de cada sistema** (que vê qualquer caminho que sobrou), **os jobs que leem esse registro em minutos** e **as regras do cliente**, que mandam nos três.

## 2. O que o SAP já tem, canal por canal

| Controle | Canais | Barra ou registra | Ler de fora | Licença | Fonte |
|---|---|---|---|---|---|
| UCON, a lista de RFC | RFC de entrada | barra (depois de uma fase só de registro) | sem API pública | ABAP Platform, desde o 7.40 | [Onapsis](https://onapsis.com/?p=3246), [SAP](https://www.sap.com/documents/2015/07/a494b08e-5b7c-0010-82c7-eda71af511fa.html) |
| UCON, a lista HTTP | redirect, framing, CORS | barra | n/a | ABAP Platform | [SAP Help](https://help.sap.com/docs/ABAP_PLATFORM_NEW/1ca554ffe75a4d44a7bb882b5454236f/446767668a484d8d98c0113310c0a311.html) |
| Read Access Logging (RAL) | RFC, SAP GUI, Web Dynpro, SOAP, OData V2 e V4 | registra quem leu campo sensível | sem API confirmada | ABAP Platform | [SAP Help](https://help.sap.com/SAPHELP_SCM700_EHP02/helpdata/EN/5a/a4344338c64f91ad2fb7f6352e07f1/content.htm), [Gateway](https://community.sap.com/t5/technology-blogs-by-sap/read-access-logging-in-gateway/ba-p/13410970) |
| Security Audit Log | logon (diálogo, RFC, HTTP), chamadas RFC, transações | registra | minutos (tabela `RSAU_LOG` desde o 7.50; na Public Edition, OData pelo `SAP_COM_0750`, não confirmado) | ABAP Platform | [KBA 3327478](https://userapps.support.sap.com/sap/support/knowledge/en/3327478) |
| Web Dispatcher | só HTTP | barra (403, por IP e por URL) | arquivo | NetWeaver | [SAP Help](https://help.sap.com/doc/saphelp_nw74/7.4.16/en-us/48/9ab29948c673e8e10000000a42189b/content.htm) |
| Cloud Connector | HTTP e RFC entre o BTP e o on-premise | barra (lista de host, porta, caminho, prefixo de função) | CSV local | BTP | [SAP Learning](https://learning.sap.com/courses/sap-s-4hana-system-administration/monitoring-cloud-connector_a84a0698-ac74-40a5-b084-064b102a722c) |
| BTP Audit Log | BTP, CPI, IAS | registra (deploy, payload, security material, com usuário e IP) | API REST, 90 dias grátis; a demora até aparecer não foi confirmada | BTP | [SAP Help](https://help.sap.com/docs/btp/sap-business-technology-platform/audit-logging-in-cloud-foundry-environment) |
| HANA Cloud | SQL | barra (lista de IPs, tudo negado até liberar) e registra (`AUDIT_LOG`, `M_CONNECTIONS` com o programa e o IP de quem conecta) | SQL, quase em tempo real | HANA Cloud | [SAP Learning](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550), [M_CONNECTIONS](https://help.sap.com/docs/SAP_HANA_PLATFORM/4fe29514fd584807ac9f2a04f6754767/20abcf1f75191014a254a82b3d0f66bf.html) |
| API Management | HTTP e OData que passam pelo proxy | barra, com a resposta que quisermos (Raise Fault, AssignMessage) | analytics | Integration Suite, à parte | [SAP Help](https://help.sap.com/docs/sap-api-management/sap-api-management/spike-arrest?version=Cloud) |
| Enterprise Threat Detection | todos os registros acima | detecta e alerta, quase em tempo real | — | produto à parte | [SAP Learning](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/investigating-sap-enterprise-threat-detection-cloud-edition_b4d807e6-9872-4a47-9418-05b5f201a2cc) |

**Correção do que a IA disse na conversa de 10/11:** a lista HTTP do UCON **não** controla quem chama os serviços do S/4; ela cuida de redirect e framing. No HTTP, quem barra é o Web Dispatcher, o API Management ou o nosso Portão.

**O que ficou sem resposta confirmada:**
- **SELECT no HANA Cloud:** se a política de auditoria registra o SELECT tabela a tabela (o exemplo achado audita o CONNECT).
- **Service key no BTP:** se o Audit Log registra a criação de uma service key.
- **O nome do usuário no HANA:** o "application user" do HANA é declarado por quem conecta, e o HANA não confere.
- **Um gancho global no Gateway:** não existe BAdI que veja todo pedido OData. No on-premise e na Private Cloud, um handler próprio no nó do SICF, antes do padrão, consegue responder no lugar do serviço; isso conta como modificação de objeto da SAP e na Public Edition é impossível (raciocínio da pesquisa, sem fonte).

## 3. Como o Portão conversa com um agente que nunca combinou nada

Nenhum padrão do MCP ou do OAuth obriga um agente a ler uma política. Mas as peças padrão bastam para a primeira resposta ser o protocolo do cliente:

- **RFC 9728 (o metadado do recurso protegido):** o MCP exige que o servidor o implemente. Ele já tem os campos `resource_policy_uri` ("os requisitos de uso dos dados") e `resource_tos_uri`. [RFC 9728](https://www.rfc-editor.org/rfc/rfc9728.html), [MCP, autorização](https://modelcontextprotocol.io/specification/latest/basic/authorization)
- **O 401 da primeira chamada:** leva `WWW-Authenticate` com o endereço desse metadado, um `Link` para o protocolo e um corpo `application/problem+json` (RFC 9457) que diz "leia o protocolo do cliente antes de pedir dados".
- **Depois de autenticado:** o `instructions` da descoberta resume o protocolo; uma ferramenta e um recurso do Portão entregam o documento inteiro; e uma extensão própria marca o aceite. [MCP, versões e extensões](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning)
  - Segundo a pesquisa, na revisão 2026-07-28 o `initialize` deu lugar ao `server/discover`. A IA não conferiu: confirmar antes de escrever a extensão.
- **O aceite:** não tem padrão. O mais firme é o escopo `sap:read` só ser emitido depois do aceite registrado. Quem não aceitou recebe 403 `insufficient_scope`, com o mesmo protocolo.

**Quem é a pessoa e quem é o agente:**
- **No token:** `sub` é a pessoa; `client_id` mais `act` é o agente (o ID-JAG e a extensão Enterprise-Managed Authorization do MCP, já suportados por Okta, Ping, Auth0 e Keycloak). [EMA](https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization), [ID-JAG](https://datatracker.ietf.org/doc/draft-ietf-oauth-identity-assertion-authz-grant/)
- **Pela assinatura HTTP do agente (Web Bot Auth):** prova a chave, não a intenção. O agente do ChatGPT já assina assim. [Draft](https://www.ietf.org/ietf-ftp/internet-drafts/draft-ietf-webbotauth-httpsig-protocol-01.html)
- **User-Agent e `clientInfo`:** são só pista, porque qualquer um falsifica.

**A regra do cliente, de um lugar só para dois formatos:** o app Fiori grava um modelo; dele saem o **Cedar**, que o Portão avalia (`permit` e `forbid`, o `forbid` vence; o esquema tipado deixa gerar o formulário), e o **documento do protocolo**, que o agente lê (JSON, no espírito do ODRL). O Portão pergunta pela **AuthZEN 1.0**, Final desde janeiro de 2026, com o perfil COAZ-MCP ainda em rascunho. [AuthZEN](https://openid.net/authorization-api-1-0-final-specification-approved/), [Cedar](https://docs.cedarpolicy.com/)

**Os gateways de MCP que existem:** IBM ContextForge, Kong, agentgateway, Cloudflare, Docker, Azure APIM e Lasso. Eles alertam, barram por lista ou escondem ferramentas, mas **nenhum entrega a política ao agente**. Esse é o diferencial do produto.

## 4. Quem já vende parte disso

| Quem | O que faz | Agente e MCP | Fonte |
|---|---|---|---|
| SecurityBridge | IDS dentro do ABAP | um MCP para o LLM do próprio cliente; não detecta agente de fora | [site](https://securitybridge.com/?p=52382) |
| Onapsis | ameaças e vulnerabilidades | um MCP Gateway (03/2026) para agentes aprovados consultarem a Onapsis | [notícia](https://techintelpro.com/news/cybersecurity/ai/onapsis-unveils-agentic-ai-capabilities-for-sap-cybersecurity-workflows) |
| SAP ETD | correlação de registros | segundo a ASUG (06/2026), falta conteúdo para agentes, e o agente não se distingue da pessoa nos registros | [ASUG](https://www.asug.com/insights/asug-utility-voice-who-secures-saps-autonomous-enterprise) |
| Pathlock | acesso e SoD, com identidades não humanas | governa a identidade do agente; o uso em minutos não foi confirmado | [notícia](https://aijourn.com/?p=537771) |
| SAP AI Agent Hub | inventário de agentes, LLMs e MCP | só vê o que foi declarado; o Enterprise AI Gateway foi anunciado e ainda não é produto | [SAP](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html) |
| Zenity, Noma, Okta, Cloudflare | agentes e MCP em geral | sem a leitura do lado do SAP | [Cloudflare](https://forkast.news/cloudflare-gateway-mcp-detection-makes-shadow-mcp-visible-and-blockable/) |

**O espaço que sobra para o produto:**
1. Achar o agente **pelo lado do SAP** (o Security Audit Log, o RAL, o registro do CPI, a auditoria do HANA e do BTP), não pela rede nem pelo inventário declarado.
2. Comparar com as regras **do próprio cliente** e alertar em minutos, com o "proibido por MCP" marcado por uma pessoa.
3. **Ensinar as regras** ao agente desconhecido: nenhum gateway faz isso.
4. A higiene do ambiente ligada ao risco de agente: a service key velha e o usuário genérico são a porta de entrada.
5. **Entregar no BTP e no Work Zone**, sem add-on ABAP, para o cliente RISE em clean core.

**O risco:** a SAP (AI Agent Hub, Enterprise AI Gateway) e a Pathlock e a Onapsis devem fechar parte disso em 2027. A janela estimada é de 12 a 18 meses (estimativa da pesquisa, não confirmada).

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 10/11/2026 | O estudo inicial: os controles do SAP, os padrões do portão e o mercado |

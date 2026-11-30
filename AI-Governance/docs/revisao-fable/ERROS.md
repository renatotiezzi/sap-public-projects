# Os erros: o que está errado no desenho, no estudo, nas decisões, no plano e no código

Versão 1.0 · 11/11/2026

A lista do que a revisão 2 achou errado, impreciso ou desatualizado nos documentos e no código do projeto, cada item com a fonte conferida em 11/11/2026 e a correção.

Como ler: **Errado** contradiz a fonte; **Impreciso** é meio certo e leva a decisão errada; **Não confirmado** não deu para conferir e segue aberto. "Pela busca" quer dizer que a fonte apareceu no resultado da pesquisa e a página não foi aberta inteira.

## 1. Os três pontos que o pedido mandou conferir

### 1a. O `initialize` foi substituído pelo `server/discover`?

**Impreciso nos documentos, e a consequência é grande.** Na revisão 2026-07-28 do MCP:

- O `initialize` e o `notifications/initialized` foram **removidos**, junto com a sessão do protocolo e o cabeçalho `Mcp-Session-Id`. O MCP virou sem estado: cada pedido leva a versão do protocolo e as capacidades do cliente no `_meta` (`io.modelcontextprotocol/protocolVersion`, `io.modelcontextprotocol/clientCapabilities`), e a identificação do cliente (`clientInfo`) é recomendada, não obrigatória. Fonte: [changelog 2026-07-28](https://modelcontextprotocol.io/specification/2026-07-28/changelog), itens 1 e 2 (SEP-2567 e SEP-2575).
- O `server/discover` existe, o **servidor é obrigado** a implementar e o **cliente não é obrigado a chamar**: "Clients MAY call it before sending any other requests". Fonte: [versioning](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning), [server/discover](https://modelcontextprotocol.io/specification/2026-07-28/server/discover).
- O servidor "MUST NOT rely on prior requests over the same connection to establish context". Fonte: [base do protocolo, Statelessness](https://modelcontextprotocol.io/specification/2026-07-28/basic/index).

Logo, não houve troca de um aperto de mão por outro: **o aperto de mão acabou**. O que está errado por causa disso:

| Onde | O que diz | Por que está errado |
|---|---|---|
| `docs/GUIA.md`, passo 1 da extensão | "No `initialize`, o lado do cliente apresenta a carta de regras" | Não há `initialize`. O texto de instruções mora só no resultado do `server/discover`, que o cliente pode nunca chamar |
| `plano/itens/A004` | "no `initialize`, o servidor entrega a política" | Idem |
| `docs/REVISAO_DO_CRIVO.md`, a extensão | "o mecanismo de extensões do MCP, negociado na conexão" | Não há conexão negociada: a extensão é declarada pelo cliente **em cada pedido**, e pelo servidor no `server/discover`. Fonte: [extensões, Negotiation](https://modelcontextprotocol.io/docs/extensions/overview) |
| `docs/REVISAO_DO_CRIVO.md`, passos 2 e 3 | "o agente sem a extensão só enxerga a ferramenta de ler o protocolo… só aí as ferramentas de dado aparecem" | A lista de ferramentas "MUST NOT vary per-connection or as a side effect of other requests on the connection". Ela **pode** variar pela autorização apresentada no pedido. Então o aceite tem de virar estado de autorização (escopo no token, ou registro no Portão ligado à credencial), não estado de conexão. E o cliente guarda a lista em cache (`ttlMs`): depois do aceite, a lista nova só aparece se o cache for curto. Fonte: [tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools) |
| `docs/ESTUDO_DO_CRIVO.md` §3 | "o `instructions` da descoberta resume o protocolo" | Vale só para o cliente que chama a descoberta. Não confirmado se o Claude Code, o Copilot e o ChatGPT levam o `instructions` ao modelo |
| `tecnico/sap-agent-guard/guard/mcp_server.py` linha 86 | `elicitation_id=a["request_id"]` | O campo `elicitationId` da elicitação por URL foi **removido** na 2026-07-28; o servidor guarda o identificador no `requestState`. Fonte: [changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog), mudança menor 11. Os testes passam com o SDK instalado; conferir com o SDK da revisão final |

O que a mudança dá de bom, e ninguém tinha visto: existe o erro padrão **`MissingRequiredClientCapability` (-32021)**. Se o pedido precisa de uma capacidade que o cliente não declarou, o servidor **deve** devolver esse erro com a lista do que falta (HTTP 400). É a peça padrão para "sem a extensão, não avança". Fonte: [base do protocolo, `_meta`](https://modelcontextprotocol.io/specification/2026-07-28/basic/index).

### 1b. O cliente MCP trata o 401 sozinho, sem o corpo chegar ao modelo?

**Sim, confirmado, e vale também para o 403.**

- A especificação descreve o 401 como assunto do cliente: ele lê o `WWW-Authenticate`, busca o metadado do recurso (RFC 9728), acha o servidor de autorização e abre o navegador. Nada no texto manda entregar o corpo ao modelo. Fonte: [autorização](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization), o fluxo e "Scope Challenge Handling".
- O Claude Code faz isso: "marks a remote server as needing authentication when the server responds with `401 Unauthorized` or `403 Forbidden`", e o login é pelo `/mcp`, no navegador. Ao modelo chega só "which server failed and its connection error". Fonte: [Claude Code, MCP](https://code.claude.com/docs/en/mcp).
- A autorização do MCP **não se aplica ao stdio**: "Implementations using an STDIO transport SHOULD NOT follow this specification". O servidor MCP que existe no projeto (`mcp_server.py`) é stdio. Fonte: [autorização](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization).

O que está errado por causa disso:

| Onde | O que diz | Correção |
|---|---|---|
| `docs/ARQUITETURA.md` 2.0, a peça "O protocolo primeiro · 401 e RFC 9728" e o caminho "Um MCP chega pela primeira vez" | "a resposta é um 401 com o endereço do protocolo… o agente lê" | O agente não lê. A revisão 1 já tinha apontado, o Opus aceitou, e **a arquitetura não foi corrigida**: ela ainda é a fonte do Mapa |
| `docs/ESTUDO_DO_CRIVO.md` §3 | "Quem não aceitou recebe 403 `insufficient_scope`, com o mesmo protocolo" | O 403 também é tratado pelo cliente (no Claude Code, vira "precisa autenticar"). O corpo não chega ao modelo |
| `docs/ESTUDO_DO_CRIVO.md` §3 | a RFC 9728 "já tem os campos `resource_policy_uri`… e `resource_tos_uri`" | Existem, são **opcionais**, apontam para página **legível por pessoa**, e o cliente "MAY" mostrar. Não é política para máquina e ninguém é obrigado a ler. Fonte: [RFC 9728](https://www.rfc-editor.org/rfc/rfc9728.html), seção 2 |

O canal que chega ao modelo, pela especificação, é o **resultado de ferramenta**: "Clients SHOULD provide tool execution errors to language models". Um resultado com `isError: true` e o texto do protocolo é entregue ao modelo; um erro de protocolo "MAY". Fonte: [tools, Error Handling](https://modelcontextprotocol.io/specification/2026-07-28/server/tools). O canal que chega à pessoa é a **elicitação** (formulário ou URL), pelo resultado `input_required`. Fonte: [elicitation](https://modelcontextprotocol.io/specification/2026-07-28/client/elicitation).

### 1c. As afirmações sobre o SAP

| Afirmação nos documentos | Veredito | Fonte e correção |
|---|---|---|
| Security Audit Log: "tabela `RSAU_LOG` desde o 7.50" (estudo §2) | Impreciso | A gravação em banco do 7.50 usa a `RSAU_BUF_DATA`; a `RSAU_LOG` aparece em versões mais novas, e as notas da SAP citam as duas ("RSAU_BUF_DATA or RSAU_LOG"). Pela busca: [saptechnicalguru](https://www.saptechnicalguru.com/tag/audit-log/), KBAs da SAP. A versão exata em que a `RSAU_LOG` entra: não confirmado. O Raio-X precisa olhar as duas e o modo de gravação (arquivo ou banco) |
| Security Audit Log na Public Edition pelo `SAP_COM_0750` (estudo §2 e arquitetura) | Em parte confirmado | O serviço `RSAU_LOG_API` com o cenário `SAP_COM_0750` aparece na documentação do BTP (ambiente ABAP), pela busca, numa cópia da documentação. Para o S/4HANA Cloud Public Edition, a SAP abriu a API do Security Audit Log na versão 2108: [blog da SAP](https://blogs.sap.com/2021/08/17/the-sal-api-for-sap-s-4hana-cloud-and-how-you-can-use-it/). Se o cenário na Public Edition é o mesmo `SAP_COM_0750`: não confirmado |
| HANA Cloud: "se a política de auditoria registra o SELECT" ficou sem resposta (estudo §2) | **Resolvido: registra** | A política de auditoria aceita `SELECT` por schema e por objeto: `CREATE AUDIT POLICY ... AUDITING SUCCESSFUL DELETE, EXECUTE, INSERT, SELECT, UPDATE ON <schema> ... TRAIL TYPE TABLE RETENTION 180` ([KBA 3757018](https://userapps.support.sap.com/sap/support/knowledge/en/3757018), pela busca) e "both write and read access… can be recorded" ([SAP Learning](https://learning.sap.com/learning-journeys/provision-and-administer-databases-in-sap-hana-cloud/auditing-in-sap-hana-cloud_a6522675-08c8-45ac-801d-a2f7afe00550)). O custo é o volume; ler exige `AUDIT READ` |
| HANA Cloud: "só o IP do Portão abre conexão SQL" (arquitetura, anel 2) | **Errado como desenho** | O bloqueio por IP existe e o padrão é negar tudo ([KBA 3244236](https://userapps.support.sap.com/sap/support/knowledge/en/3244236), pela busca). Mas as opções são "só IPs do BTP", "IPs específicos além do BTP" e "todos". Se o Portão roda no BTP, o IP de saída dele é o da região, compartilhado com os apps de outros clientes; e os apps CAP do próprio cliente também precisam entrar. A lista de IPs barra o notebook; **não faz do Portão a única entrada**. Quem faz isso é a credencial (usuário do banco ou certificado), que fica só no Portão. O compartilhamento do IP de saída do Cloud Foundry: não confirmado nesta revisão |
| "Web Dispatcher e Cloud Connector: o HTTP e o RFC de fora só passam vindos do Portão" (arquitetura) | **Errado** | O Web Dispatcher é por onde entram os navegadores do Fiori e as integrações; ele filtra por IP e por URL, e não distingue um navegador de um script com o login de uma pessoa. A revisão 1 (item 1) já dizia, o Opus aceitou, a arquitetura não mudou. No RISE, o Web Dispatcher é operado pela SAP |
| UCON: a lista HTTP não controla quem chama os serviços (a correção do estudo) | Certo | A correção do próprio estudo está certa |
| UCON RFC "barra as funções RFC não liberadas" | Certo, com ressalva | Barra a chamada **de fora** de função que não está no conjunto liberado; não diz quem é agente. Fonte do estudo, não reconferida |
| RAL: "registra quem leu campo sensível, em qualquer canal, inclusive OData" (arquitetura) | Impreciso | Os canais existem (Dynpro, Web Dynpro, RFC, web service, OData V2 e V4), mas o RAL só registra o **campo que alguém configurou**, canal por canal; no Dynpro e no Web Dynpro exige gravação de tela; no RFC exige o parâmetro `sec/ral_enabled_for_rfc = 1`. "Qualquer canal" vale só para o que foi configurado. Fontes, pela busca: [Onapsis](https://onapsis.com/blog/i-know-what-you-read-last-summer-how-sap-read-access-logging-can-help-identify-data-theft/), [SAP, RAL no Gateway](https://community.sap.com/t5/technology-blogs-by-sap/read-access-logging-in-gateway/ba-p/13410970) |
| BTP Audit Log: "API REST, 90 dias" | Confirmado, pela busca | 90 dias no plano padrão, mais com o plano premium; leitura pelo Audit Log Viewer ou pela Audit Log Retrieval API. A demora até o evento aparecer continua não confirmada. Atenção: os eventos do Cloud Foundry têm retenção própria e menor (as fontes falam em 14 e em 31 dias) |
| Propagação da pessoa pelo Cloud Connector | Confirmado | O Cloud Connector emite um certificado X.509 de vida curta com o usuário, e o ABAP mapeia pelo `CERTRULE` (`login/certificate_mapping_rulebased = 1`). Fonte: [SAP Help](https://help.sap.com/doc/00f68c2e08b941f081002fd3691d86a7/2022.14/en-US/80140fff3260494fb8eb45ca4c2d744a.html), pela busca. Ressalva nova: com a propagação, o SAP vê **a pessoa**, e o Security Audit Log não mostra que foi um agente. O `sap_backend.py` sugere "um token com `act` para o SM20 mostrar os dois": não existe isso no SM20 que eu saiba (não confirmado) |
| "A licença pesa menos… o modelo de acesso digital conta documento, não usuário" (leitura do Opus) | Impreciso | O acesso digital conta a **criação** de itens de nove tipos de documento, e só vale para quem contratou esse modelo; quem está no modelo antigo paga usuário nomeado para o uso indireto. Leitura não cria documento. Fonte: [SAP Learning](https://learning.sap.com/courses/exploring-sap-cloud-erp/understanding-subscription-licensing), pela busca. Depende do contrato de cada cliente |
| "SAP AI Agent Hub: inventário… o Enterprise AI Gateway foi anunciado e ainda não é produto" | Não reconferido em fonte da SAP | Pela busca: o Hub fica no LeanIX, com disponibilidade geral prevista para o terceiro trimestre; o A2A de mão dupla do Joule (agentes de terceiros chamando agentes do Joule) previsto para o quarto trimestre de 2026 ([SAP News, 05/2026](https://news.sap.com/2026/05/future-enterprise-autonomous/)). O estado de hoje: não confirmado |

## 2. Os erros de identidade

1. **"Identificar o MCP: dá, pelo token… `sub` é a pessoa, `client_id` e `act` são o agente"** (resposta do coração). Impreciso em três pontos:
   - A identificação que o cliente MCP manda (`clientInfo`) é declarada, e a especificação diz para **não** usar em decisão de segurança. Fonte: [base do protocolo](https://modelcontextprotocol.io/specification/2026-07-28/basic/index).
   - Um cliente público (o Claude Code no notebook, um app de desktop) não guarda segredo: o `client_id` dele pode ser usado por outro programa. A identidade do **programa** só é firme em cliente confidencial (um agente que roda em servidor, com segredo ou chave) ou com token preso a uma chave. Isto vem do que eu sei dos rascunhos do OAuth; não reconferido em fonte nesta revisão.
   - O `act` no ID-JAG é **opcional**, e o rascunho diz que o tratamento do ator está fora do escopo e que conferir o `client_id` "does not by itself identify or authenticate any actor represented in an act claim". Fonte: [ID-JAG, draft-06 de 30/10/2026](https://datatracker.ietf.org/doc/draft-ietf-oauth-identity-assertion-authz-grant/). No fluxo normal do MCP não há token de ator: o "agente" é o cliente OAuth.
2. **O código só olha o `act.sub`** (`gateway.py` linha 129, `policy.py` linhas 54 a 63) e ignora o `client_id`. Um token sem `act` é tratado como "pessoa" e **pode ler** (`no_actor_allowed_actions: [READ]`): um agente que se apresenta sem `act` lê sem ser identificado. Conferido rodando: a leitura sem `act` devolveu o registro.
3. **"EMA e ID-JAG já suportados por Okta, Ping, Auth0 e Keycloak"** (estudo §3). Impreciso: Okta e Ping emitem e aceitam; Auth0 só aceita, em acesso antecipado; Keycloak só aceita, experimental, atrás de uma opção. **Entra ID e SAP Cloud Identity Services não aparecem na lista**, e são os dois que o cliente SAP típico usa. E na matriz de clientes, **nenhum** (Claude, Claude Code, Copilot, ChatGPT, Cursor) tem a coluna do Enterprise Auth marcada. Fontes: [EMA](https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization), [matriz de clientes](https://modelcontextprotocol.io/extensions/client-matrix). A matriz é mantida pela comunidade: célula vazia quer dizer "não documentado".
4. **"ID-JAG, estável"** (guia). Impreciso: estável é a extensão do MCP; o ID-JAG é rascunho do grupo de trabalho da IETF (draft-06), não é RFC.
5. **A revisão 1 (minha) errou no item 3**: propus que a pessoa aceite as regras "na tela de consentimento do OAuth". No fluxo corporativo (EMA) **não há tela de consentimento**: o cliente "Do not redirect the user to the MCP Authorization Server's authorization endpoint". O aceite precisa de outro lugar: a elicitação por URL no primeiro pedido de dado, que funciona nos dois fluxos.

## 3. Os erros do vazamento

1. **"A regra 'só agente da conta empresarial' faz esse caso não receber dado"** (a tabela do check). **Errado como está**: o Portão não tem como saber em que conta de IA o notebook está logado. O token do MCP não diz nada sobre a conta do provedor. Sem uma prova vinda do lado do provedor, a regra é só uma declaração. A prova existe e está em [CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md): o aperto de mão de custódia.
2. **"A conta empresarial mostra onde ficou; procurar a isca ali"**. A API existe, com limites que o documento não conhecia: só Claude Enterprise; só sessões logadas com a conta Enterprise (o Claude Code com chave de API do Console, por Bedrock, Google Cloud ou Foundry **não entra**; sessões na nuvem do Claude Code não entram; sessões com retenção zero não entram); nas páginas lidas há listar e buscar por identificador, **não há busca por conteúdo**; o texto de resultado de ferramenta vem cortado em 10.000 bytes por padrão. Fontes: [Compliance API](https://platform.claude.com/docs/en/manage-claude/compliance-api), [transcrições de sessão](https://platform.claude.com/docs/en/manage-claude/compliance-sessions).
3. **"Notebook da consultoria + conta empresarial do cliente: em parte"**. Errado para pior: é o caso em que **mais** dá para conferir, porque a Anthropic tem os **Inference hooks**: cada pedido de inferência da organização passa, antes do modelo, por um servidor do cliente, com a transcrição e os resultados de ferramenta, e o servidor pode negar. Vale em qualquer máquina, sem instalar nada. Fonte: [Inference hooks](https://platform.claude.com/docs/en/manage-claude/inference-hooks).
4. **A isca como "um registro falso"**. Um registro falso dentro do dado de negócio pode ser somado num relatório ou virar alvo de uma ação do agente. A isca tem de ser um rótulo que não muda o resultado. Detalhe em [CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md).
5. **`docs/CUSTODIA.md`**: o registro de exemplo traz `signer: spiffe://corp.example/agent/claude-code` e `account: org:<id>`. Nenhum host de hoje tem chave para assinar nem expõe o identificador da organização; isso é desenho futuro, e o documento não diz. As afirmações sobre retenção de 5 anos e transcrição local de 30 dias não foram reconferidas nesta revisão.

## 4. Os erros entre decisões, desenho e código

1. **Três regras que se contradizem.** A decisão de 10/11 diz "nunca barra por padrão"; a outra decisão de 10/11 diz "a primeira resposta não entrega nada"; e o código nega por padrão (`policy.py`: `no_rule_default_deny`, `DELETE: deny`, `CREATE` com aprovação). São três políticas diferentes. Precisam virar uma. [A ESCLARECER: a proposta está em [O_CORACAO.md](O_CORACAO.md), seção "As três camadas do sim e do não"; a escolha é do Renato.]
2. **"Com o Portão fora do ar, o agente passa e alerta"** (leitura do Opus, item 1). **Errado**: se o Portão é o caminho e guarda a credencial, com ele fora do ar o agente não tem como passar; para passar, teria de ter credencial direta, e isso é o furo. O certo: com o Portão fora do ar, **os agentes param e a operação do cliente não para**, porque pessoas e integrações não passam por ele.
3. **"Alerta em minutos" para o que passa pelo Portão.** O Portão sabe na hora. Os 5 a 15 minutos valem só para o que entra por fora, lido dos registros. A arquitetura mistura os dois no caminho "Um agente faz algo fora da regra" (ali o alerta poderia sair em segundos).
4. **As peças "ok" que não estão ok** (arquitetura):
   - "Motor comportamental · suspeito, barra e pede step-up · ok": o `detector.py` não está ligado ao `gateway.py` (nenhum importa o outro), o "bloqueio" é uma variável em memória e o step-up é uma estrutura de dados sem envio. Ele pontua eventos simulados.
   - "Auditoria encadeada · ok": conferido rodando: a cadeia **quebra quando o processo reinicia** (o `AuditLog` recomeça do zero num arquivo que já tem linhas), a **última linha pode ser alterada** sem a verificação notar, e **cortar o fim do arquivo** não é notado.
   - "Obrigações · limita os registros · ok": conferido rodando: `top = -1` devolveu **101 registros** com o limite em 50 (o Portão confia que o backend respeita o `top`).
   - "Agentes | Claude, Copilot, Joule e scripts | ok": não é uma peça do produto, e "ok" ali não quer dizer nada.
5. **A arquitetura 2.0 não recebeu a revisão 1.** Os itens 1, 2, 3 e 7 foram aceitos pelo Opus e seguem no desenho: a porta fechada como entrada única, o cofre com a chave técnica, o 401 e o SQL direto no HANA.

## 5. Os erros do plano

1. **A004 descreve uma coisa que não existe** (`initialize`) e está na S3; o coração do produto fica para dezembro, depois do Raio-X e da Ronda. A ordem certa está em [PLANO.md](PLANO.md).
2. **A003 lista "token com `act`" como sinal de detecção nos registros do SAP.** O SAP não registra o `act`. Esse sinal só existe no registro do próprio Portão.
3. **S3 põe a extensão e o app do Work Zone em duas semanas**, e a S4 começa em 22/12, na semana do Natal, com um piloto em cliente. A revisão 1 já dizia; o plano não mudou.
4. **A001 marca o DEV "com o adaptador OData V2 contra um SAP real"**. O adaptador, como está, usa usuário e senha técnicos (a chave-mestra que a revisão 1 mandou tirar) e tem dois defeitos que o fazem falhar num sistema real (seção 6). Marcar o DEV com ele seria provar a peça errada.

## 6. Os erros do código

Todos em `tecnico/sap-agent-guard/guard/`. Os marcados "rodado" foram reproduzidos nesta revisão com um script fora do repositório.

| Arquivo e ponto | O defeito | Gravidade |
|---|---|---|
| `gateway.py`, `call()`, passo 8 (linhas 219 a 225) | `top` negativo passa na normalização e vira `rows[:-1]` no mock: o limite de registros é furado (rodado: 101 de 102, limite 50). O Portão não corta a resposta ele mesmo | Alta |
| `gateway.py`, `AuditLog.__init__` | `_prev` começa em zeros mesmo com o arquivo já existente: a cadeia quebra a cada reinício (rodado) | Alta |
| `gateway.py`, `AuditLog.verify_chain` | Não detecta alteração da última linha nem corte do fim (rodado). Sem assinatura e sem âncora fora da máquina, quem tem o arquivo reescreve a cadeia inteira | Alta |
| `gateway.py`, `call()` | Não há limite acumulado: 50 leituras seguidas com o mesmo token passaram (rodado). O limite é por chamada, e a operação grande se divide em pequenas | Alta |
| `policy.py`, `no_actor_allowed_actions: [READ]` | Token sem `act` lê: o agente sem identidade de agente não é barrado nem marcado (rodado) | Alta |
| `gateway.py` e `jws.py` | O token é só de portador: sem DPoP, sem mTLS, sem conferir `jti`. Token copiado vale 15 minutos de qualquer lugar | Alta |
| `catalog.py`, `HeaderNote: "internal"` | O texto livre do SAP, com a injeção de prompt plantada, vai ao modelo sem marca (rodado). O teste `test_prompt_injection_in_sap_data_changes_nothing` só prova que **o Portão** não muda de comportamento | Média |
| `sap_backend.py`, `ODataSalesOrderBackend._csrf` e `_req` | O `urllib` não guarda cookie: o token CSRF vem preso ao cookie de sessão, e sem ele o POST, o PATCH e o DELETE são recusados num S/4 real | Alta para a A001 |
| `sap_backend.py`, `read()` | `$filter=SoldToParty eq '...'` vai com espaços na URL: o `urllib` recusa a URL | Alta para a A001 |
| `sap_backend.py`, `__init__` | Autenticação básica com usuário técnico: apaga a pessoa dentro do SAP (revisão 1, item 2) | Alta |
| `serve.py`, `do_GET` | `/dev/token` emite token de agente **sempre**, sem conferir `SAG_DEV`; e a tela de aprovação aprova com duas identidades fixas. Com `SAG_HOST=0.0.0.0`, qualquer um na rede emite token e aprova | Alta se sair do localhost |
| `mcp_server.py` | Servidor stdio no notebook, com o token numa variável de ambiente: o agente e o usuário têm o token na mão | Desenho (é o modo de desenvolvimento) |
| `detector.py`, `AI_PROVIDER_EGRESS` | Só `160.79.104.0/21`. A Anthropic publica também `153.61.208.0/20` para saída. Os outros provedores não estão. Fonte: [IPs da Anthropic](https://platform.claude.com/docs/en/api/ip-addresses) | Média |
| `detector.py`, "a dialog user calling from a published AI-provider egress range is an agent, full stop" | Vale só para conector hospedado pelo provedor. O agente local sai do IP do notebook | Média |
| `approval.py`, `get()` e `serve.py` | Quem tem o link da aprovação lê os argumentos da operação sem autenticar | Média |
| `gateway.py`, `_redact` | Classifica só o primeiro nível: o que vem dentro de `Items` passa inteiro | Média |

## 7. O que os documentos afirmam e não deu para conferir

- "Nenhum gateway de MCP entrega a política ao agente. Esse é o diferencial" (estudo §3). Não confirmado, e há um grupo de trabalho oficial do MCP, o de Interceptors (SEP-1763, experimental), fazendo ganchos de governança (validar e alterar chamadas) com um componente lateral para times de plataforma. Fonte: [grupo de Interceptors](https://modelcontextprotocol.io/community/working-groups/interceptors), pela busca. O diferencial que sobra é mais estreito: a regra **do dono do dado**, o aceite e o cruzamento com o que o SAP registra.
- "O A2A já recusa o agente sem a extensão obrigatória". O texto do A2A diz que o agente "should reject", não "must". Fonte: [A2A, extensões](https://a2a-protocol.org/latest/topics/extensions/).
- A janela de 12 a 18 meses, os números do `simulate.py` e as descrições dos concorrentes: sem fonte nova nesta revisão.
- AuthZEN 1.0, COAZ-MCP, MCPS, SCITT para agentes e Web Bot Auth: não reconferidos.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A lista inicial da revisão 2: os três pontos conferidos (o fim do `initialize`, o 401, o SAP), os erros de identidade, do vazamento, das decisões, do plano e do código |

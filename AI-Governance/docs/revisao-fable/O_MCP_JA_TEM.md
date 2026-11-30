# O que o MCP já tem, o que falta e o desenho exato da extensão

Versão 1.0 · 11/11/2026

O que o MCP e os padrões em volta já oferecem hoje para "o cliente diz o que permite, o agente recebe e não avança sem aceitar", o que falta, e o desenho da extensão que o Renato quer, com as mensagens de exemplo.

Tudo aqui foi conferido na fonte em 11/11/2026, na revisão 2026-07-28 do MCP. O que não foi conferido está marcado.

## 1. O que existe, peça por peça

| Peça | O que dá | O que não dá | Fonte |
|---|---|---|---|
| **MCP sem estado** (2026-07-28) | Cada pedido leva a versão e as capacidades do cliente no `_meta`. Não há `initialize` nem sessão | Não há "momento da conexão" para apresentar regras. Tudo o que depende de "antes" precisa de um identificador explícito ou da credencial | [changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog), [base](https://modelcontextprotocol.io/specification/2026-07-28/basic/index) |
| **`server/discover`** | O servidor publica versões, capacidades, extensões e o texto `instructions` para o modelo. Obrigatório para o servidor | Opcional para o cliente. O `serverInfo` e o `clientInfo` não servem para decisão de segurança | [server/discover](https://modelcontextprotocol.io/specification/2026-07-28/server/discover) |
| **Extensões** | Identificador `{prefixo}/{nome}`; o cliente declara em cada pedido, o servidor no `server/discover`; cada extensão define o objeto de ajustes. Uma extensão de terceiro usa o domínio invertido de quem a publica | "Extensions are always disabled by default": nenhum host liga sozinho. Quem não tem a extensão cai no comportamento padrão **ou** é recusado, à escolha de quem a exige | [extensões](https://modelcontextprotocol.io/docs/extensions/overview), [versioning](https://modelcontextprotocol.io/specification/2026-07-28/basic/versioning) |
| **Erro `MissingRequiredClientCapability` (-32021)** | Se o pedido precisa de capacidade que o cliente não declarou, o servidor **deve** devolver o erro com `data.requiredCapabilities` (HTTP 400) | O que o host faz com o erro não é definido; o modelo pode nem ver | [base, `_meta`](https://modelcontextprotocol.io/specification/2026-07-28/basic/index) |
| **OAuth 2.1 no MCP** | Token com audiência presa ao servidor (RFC 8707); o servidor não aceita nem repassa token de outro; escopos pedidos no 401 e aumentados no 403 | Só HTTP: no stdio não vale. O 401 e o 403 são tratados pelo cliente, e o corpo não vai ao modelo | [autorização](https://modelcontextprotocol.io/specification/2026-07-28/basic/authorization) |
| **RFC 9728** (metadado do recurso) | Obrigatória no MCP. Tem `resource_policy_uri`, `resource_tos_uri`, `dpop_bound_access_tokens_required`, `authorization_details_types_supported` | Os campos de política são opcionais, apontam para página de gente ler, e o cliente "MAY" mostrar | [RFC 9728](https://www.rfc-editor.org/rfc/rfc9728.html) |
| **A lista de ferramentas pela autorização** | `tools/list` pode devolver só o que os escopos do token permitem | Não pode variar por conexão nem por efeito de outro pedido. Tem cache (`ttlMs`, `cacheScope`) | [tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools) |
| **RFC 8693** (troca de token, `act`) | O token diz por quem (`sub`) e quem age (`act`). O Portão troca o token do agente por um para o SAP, sem repassar o original | Alguém tem de emitir o `act` com base em algo: num cliente público, é declaração | RFC 8693 (do que eu sei; não reaberta nesta revisão) |
| **ID-JAG** | O provedor de identidade da empresa emite uma asserção para o cliente trocar por token no servidor MCP. Traz `sub`, `client_id`, `aud`, `resource`, `scope`; `act` opcional | Rascunho (draft-06, 30/10/2026), não RFC. O tratamento do ator está fora do escopo | [ID-JAG](https://datatracker.ietf.org/doc/draft-ietf-oauth-identity-assertion-authz-grant/) |
| **Enterprise-Managed Authorization** | O provedor de identidade decide, num lugar só, quem acessa qual servidor MCP; corta o acesso de uma vez; sem tela de consentimento por servidor | Estável como extensão, mas: Okta e Ping emitem e aceitam; Auth0 e Keycloak só aceitam, em pré-lançamento; **Entra ID e SAP Cloud Identity Services não estão na lista**; nenhum cliente da matriz marca suporte | [EMA](https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization), [matriz](https://modelcontextprotocol.io/extensions/client-matrix) |
| **Elicitação por formulário** | O servidor pede um dado à **pessoa** no meio de uma chamada; a pessoa aceita, recusa ou cancela | O host mostra e pode preencher; não serve para segredo | [elicitation](https://modelcontextprotocol.io/specification/2026-07-28/client/elicitation) |
| **Elicitação por URL** | O servidor manda a pessoa a uma página **dele**; o host mostra o endereço, pede o consentimento e abre de um jeito em que nem o host nem o modelo veem a página. O servidor **deve** conferir que quem abriu é a mesma pessoa do token | O "aceito" que o host devolve só diz que a pessoa concordou em abrir; o servidor descobre o resultado quando o pedido volta | [elicitation](https://modelcontextprotocol.io/specification/2026-07-28/client/elicitation) |
| **MRTR** (`input_required`) | A ferramenta responde "preciso de mais" e o cliente repete o pedido com a resposta e o `requestState` | — | [changelog](https://modelcontextprotocol.io/specification/2026-07-28/changelog), item 7 |
| **Erro de execução de ferramenta** (`isError: true`) | "Clients SHOULD provide tool execution errors to language models": é o canal padrão para o texto chegar ao modelo | É texto: o modelo pode ignorar | [tools](https://modelcontextprotocol.io/specification/2026-07-28/server/tools) |
| **Skills pelo MCP** | O servidor publica instruções de trabalho que o host carrega (extensão oficial, em beta; o ChatGPT tem suporte parcial) | Beta; poucos hosts | [extensões](https://modelcontextprotocol.io/docs/extensions/overview), [matriz](https://modelcontextprotocol.io/extensions/client-matrix) |
| **Server Cards** | Um documento estático que diz onde e como conectar, antes de conectar (extensão em beta, SEP-2127) | De propósito **não** leva capacidades, extensões nem ferramentas. Dá para pôr o endereço do protocolo num `_meta` com prefixo próprio, e ninguém é obrigado a ler | [SEP-2127](https://modelcontextprotocol.io/seps/2127-mcp-server-cards) |
| **Interceptors** | Ganchos de governança (validar ou alterar uma chamada), com um componente lateral para o time de plataforma | Experimental (SEP-1763); não é extensão oficial | [grupo de trabalho](https://modelcontextprotocol.io/community/working-groups/interceptors), pela busca |
| **A2A, extensão obrigatória** | O agente declara `required: true`; o cliente ativa pelo cabeçalho `A2A-Extensions`; quem não declara "should" ser recusado | É "should", não "must". Vale para o A2A, não para o MCP | [A2A](https://a2a-protocol.org/latest/topics/extensions/) |
| **AuthZEN 1.0** | A pergunta padrão do ponto que aplica ao ponto que decide (sujeito, ação, recurso, contexto) | Não define aprovação nem obrigações; o projeto já as põe no `context` | não reconferido |

## 2. O que o Renato quer, contra o que existe

| O que ele quer | Existe? | Com o quê |
|---|---|---|
| Saber quem é a pessoa | Sim | OAuth com o login da empresa; `sub` |
| Saber qual é o programa | Em parte | `client_id`, firme só em cliente confidencial ou com chave presa; num cliente público é declarado |
| A empresa dizer quem pode conectar | Sim, onde o provedor de identidade suporta | EMA; nos clientes SAP com Entra e IAS, não confirmado |
| O ambiente dizer "este cliente segue o modelo X" | Sim | `capabilities.extensions` no `server/discover`, e o `_meta` de cada resposta |
| O agente sem a extensão não avançar | **Sim** | O erro -32021 para quem não declara; e a lista de ferramentas pela autorização |
| O agente sem a extensão só ver a ferramenta do protocolo | Sim, com ajuste | A lista varia pelo que a credencial já aceitou, não pela conexão |
| A pessoa aceitar de um jeito que o host não falsifica | Sim | Elicitação por URL numa página do Portão |
| O modelo receber as regras | Sim, como texto | Resultado de ferramenta, `instructions`, Skill |
| O host carregar as regras como regra que ele cobra | **Não existe** | É a parte nova da extensão |
| O aceite assinado, por versão | **Não existe** | É a parte nova da extensão |
| Saber em que conta de IA o dado foi parar | **Não existe no MCP** | Vem do lado do provedor ([CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md)) |

A conclusão: **o "não avança" já se monta com peças padrão.** O que é novo, e é a extensão, são três coisas: o documento de regras legível por máquina, o aceite assinado por versão, e o atestado do host.

## 3. O desenho da extensão

### 3.1 O nome

- Identificador: `{domínio invertido da RIEVO}/data-owner-policy`. [A ESCLARECER: o domínio que a RIEVO controla; o exemplo abaixo usa `br.com.rievo`, que precisa ser conferido.] O prefixo não pode ter `mcp` nem `modelcontextprotocol` como segundo rótulo: esses são reservados.
- Nome de trabalho em português: **o protocolo do cliente**. Em inglês, para a publicação: *Data Owner Policy*. O nome diz a diferença para tudo o que existe: a regra é de quem é dono do dado, não de quem é dono do host nem de quem escreveu o servidor.
- Estágio: nasce como extensão de terceiro, com prefixo próprio, sem pedir licença a ninguém. A proposta oficial vem depois (seção 5).

### 3.2 O documento de regras (o "modelo X")

Um JSON, publicado pelo Portão, com endereço e resumo criptográfico (digest). O que é cobrado pelo Portão e o que só o host pode cumprir ficam separados, porque a garantia é diferente.

```json
{
  "policy_id": "urn:rievo:policy:cliente-exemplo",
  "model": "X",
  "version": 3,
  "digest": "sha256:9f2c...",
  "effective_from": "2026-11-11T12:00:00Z",
  "supersedes": 2,
  "change": "material",
  "summary_pt": [
    "Só o ambiente QAS. Produção nunca.",
    "CPF, CNPJ e nome de pessoa saem como pseudônimo.",
    "Escrita só com aprovação de outra pessoa.",
    "Só a conta corporativa de IA do cliente.",
    "Tudo fica registrado no seu nome."
  ],
  "gate_enforced": {
    "environments": ["QAS"],
    "operations": {"READ": "allow", "CREATE": "approval", "UPDATE": "approval", "DELETE": "deny"},
    "data_classes": {"public": "plain", "internal": "plain", "personal": "pseudonym", "free_text": "withhold", "confidential": "deny"},
    "budgets": {"records_per_day": 500, "distinct_business_partners_per_day": 50, "write_amount_per_day_brl": "50000.00"},
    "custody_tiers": {"minimum": ["public"], "standard": ["public", "internal", "personal"], "sensitive": ["public", "internal", "personal", "free_text"]}
  },
  "host_obligations": {
    "provider_accounts": [{"provider": "anthropic", "kind": "enterprise", "org": "org_..."}],
    "local_retention_days": 0,
    "no_forward": true,
    "no_mixing_with_egress_tools": true,
    "treat_results_as_untrusted": true
  },
  "audit": {"notice_pt": "O uso é registrado e pode ser revisto pelo cliente."}
}
```

### 3.3 O que o servidor anuncia

No `server/discover`, em `capabilities.extensions`:

```json
{
  "br.com.rievo/data-owner-policy": {
    "revision": "0.1",
    "mode": "strict",
    "policy": {"policy_id": "urn:rievo:policy:cliente-exemplo", "model": "X", "version": 3, "digest": "sha256:9f2c...", "uri": "https://portao.cliente.example/policy/3"},
    "acceptance": {"person": "url", "host": "attestation"},
    "tiers": ["minimum", "standard", "sensitive"]
  }
}
```

- `mode: "strict"`: sem a extensão, só as ferramentas do protocolo. É o que o Renato descreveu.
- `mode: "compatible"`: sem a extensão, o host ainda trabalha, no nível `minimum`, depois do aceite da pessoa. É o que deixa vender antes de os hosts adotarem.

E no `_meta` de **cada resposta**, para o host que nunca chamou a descoberta:

```json
{"br.com.rievo/policy": {"version": 3, "digest": "sha256:9f2c...", "tier": "standard"}}
```

### 3.4 O que o cliente declara, em cada pedido

Em `_meta["io.modelcontextprotocol/clientCapabilities"].extensions`:

```json
{
  "br.com.rievo/data-owner-policy": {
    "revision": "0.1",
    "accepted": {"policy_id": "urn:rievo:policy:cliente-exemplo", "version": 3, "digest": "sha256:9f2c..."},
    "receipt": "<JWS do Portão: o recibo do aceite>",
    "enforces": ["provider_accounts", "local_retention_days", "no_forward", "no_mixing_with_egress_tools"],
    "host_attestation": "<JWS do host: carreguei a versão 3 como regra>"
  }
}
```

O Portão nunca confia no `accepted` sozinho: confere o `receipt`, que ele mesmo assinou.

### 3.5 As ferramentas e os métodos

Para funcionar com qualquer host, o protocolo existe como **ferramenta** (todo host sabe chamar) e como **método** da extensão (para o host que a implementa):

| Ferramenta | Método | O que faz |
|---|---|---|
| `protocolo_ler` | `policy/get` | Devolve o documento, o resumo em português e um código único de custódia. Sempre disponível, a qualquer credencial válida |
| `protocolo_aceitar` | `policy/accept` | Registra o aceite. Devolve `input_required` com a elicitação por URL para a pessoa; quando o host manda o atestado, grava também o atestado. No fim, devolve o recibo |
| `protocolo_estado` | `policy/status` | Diz a versão vigente, a aceita, o nível de custódia e o orçamento que resta |

### 3.6 O aceite assinado

Dois papéis, dois documentos.

**O recibo do aceite**, assinado pelo Portão (JWS):

```json
{
  "iss": "https://portao.cliente.example",
  "typ": "policy-receipt+jwt",
  "sub": "idp://cliente/users/42",
  "client_id": "https://speedup.rievo.example/client.json",
  "policy_id": "urn:rievo:policy:cliente-exemplo",
  "version": 3,
  "digest": "sha256:9f2c...",
  "accepted_by": "person-url",
  "accepted_at": 1762862400,
  "host_key": "sha256:<impressão da chave do host, se houver>",
  "tier": "standard",
  "exp": 1770638400,
  "jti": "rcp-7Hq..."
}
```

**O atestado do host**, assinado pela chave da instalação do host (JWS). O Portão só dá peso a ele se a chave foi cadastrada pelo cliente:

```json
{
  "iss": "urn:host:speedup:instalacao-8841",
  "typ": "policy-attestation+jwt",
  "policy_digest": "sha256:9f2c...",
  "enforces": ["provider_accounts", "local_retention_days", "no_forward", "no_mixing_with_egress_tools"],
  "provider": {"name": "anthropic", "kind": "enterprise"},
  "nonce": "<o código único que veio no policy/get>",
  "iat": 1762862395
}
```

O `nonce` impede o reaproveitamento de um atestado antigo. Quem **aceita** é a pessoa; quem **atesta** é o host; o modelo é **informado**. Nenhum dos três substitui o outro ([FUROS.md](FUROS.md), F10).

### 3.7 A negociação, caso a caso

| Quem chega | O que o Portão faz |
|---|---|
| Sem token | 401 padrão: o cliente faz o login. Nada de protocolo aqui: o corpo não chega a ninguém |
| Com token, sem aceite, host sem a extensão, modo `strict` | `tools/list` devolve só `protocolo_ler`, `protocolo_aceitar` e `protocolo_estado`. Uma chamada a ferramenta de dado devolve o erro -32021 com `requiredCapabilities` |
| Com token, sem aceite, host sem a extensão, modo `compatible` | A chamada de dado devolve `input_required` com a elicitação por URL (o aceite da pessoa). Se o host não tem elicitação, devolve resultado com `isError: true` e o resumo do protocolo com o endereço do aceite: esse texto chega ao modelo. Depois do aceite, entrega no nível `minimum` |
| Com token, com recibo válido, host sem a extensão | Entrega no nível que a custódia provou (`minimum`, ou `standard` se o provedor confirmou a conta) |
| Com token, com recibo e com atestado de chave cadastrada | Entrega no nível da regra para aquele host |
| Recibo de versão antiga, mudança editorial | Entrega e avisa no `_meta` |
| Recibo de versão antiga, mudança material | Devolve `input_required` com novo aceite; o host com a extensão recarrega a regra antes de continuar |

### 3.8 A troca de versão

- **Editorial** (texto, exemplo): a versão sobe, o digest muda, o recibo antigo segue valendo até expirar; o `_meta` da resposta avisa.
- **Material** (o que pode, o que não pode, o orçamento, o provedor): o recibo antigo deixa de valer na hora marcada em `effective_from`. O próximo pedido de dado volta com o pedido de aceite. As aprovações pendentes caem (o código já faz isso com o `policy_ref`).
- **Emergência** (o dono marca "proibido agora"): não espera versão; é a lista de proibidos, consultada em cada chamada.
- O cache do host nunca decide: quem compara o digest é o Portão, em cada chamada ([FUROS.md](FUROS.md), F12).

## 4. As mensagens de exemplo

Um host com a extensão (o Speed Up), no modo `strict`, da primeira chamada ao primeiro dado. As mensagens estão resumidas; o `_meta` obrigatório do protocolo aparece só na primeira.

**1. O host descobre o servidor**

```json
{"jsonrpc": "2.0", "id": 1, "method": "server/discover",
 "params": {"_meta": {
   "io.modelcontextprotocol/protocolVersion": "2026-07-28",
   "io.modelcontextprotocol/clientInfo": {"name": "SpeedUp", "version": "1.0"},
   "io.modelcontextprotocol/clientCapabilities": {
     "elicitation": {"url": {}},
     "extensions": {"br.com.rievo/data-owner-policy": {"revision": "0.1"}}}}}}
```

```json
{"jsonrpc": "2.0", "id": 1, "result": {"resultType": "complete",
  "supportedVersions": ["2026-07-28"],
  "capabilities": {"tools": {}, "extensions": {"br.com.rievo/data-owner-policy": {
    "revision": "0.1", "mode": "strict",
    "policy": {"model": "X", "version": 3, "digest": "sha256:9f2c...", "uri": "https://portao.cliente.example/policy/3"}}}},
  "instructions": "Este ambiente segue o protocolo do cliente, modelo X, versão 3. Leia com protocolo_ler antes de qualquer pedido.",
  "ttlMs": 60000, "cacheScope": "private"}}
```

**2. O host lê o protocolo** (o método da extensão; um host sem ela chamaria a ferramenta `protocolo_ler`)

```json
{"jsonrpc": "2.0", "id": 2, "method": "policy/get", "params": {}}
```

```json
{"jsonrpc": "2.0", "id": 2, "result": {"resultType": "complete",
  "policy": {"policy_id": "urn:rievo:policy:cliente-exemplo", "model": "X", "version": 3, "digest": "sha256:9f2c...", "gate_enforced": {}, "host_obligations": {}},
  "nonce": "ctd-4KQ7-91XA", "ttlMs": 60000, "cacheScope": "private"}}
```

**3. O host carrega as regras como configuração e pede o aceite**

```json
{"jsonrpc": "2.0", "id": 3, "method": "policy/accept",
 "params": {"digest": "sha256:9f2c...", "host_attestation": "<JWS do host, com o nonce ctd-4KQ7-91XA>"}}
```

```json
{"jsonrpc": "2.0", "id": 3, "result": {"resultType": "input_required",
  "inputRequests": {"aceite": {"method": "elicitation/create", "params": {
    "mode": "url",
    "message": "O cliente exige que você aceite o protocolo de uso de IA, versão 3, antes de qualquer dado.",
    "url": "https://portao.cliente.example/aceite/apr-9d2f"}}},
  "requestState": "eyJhcHIiOiJhcHItOWQyZiJ9"}}
```

**4. A pessoa abre a página do Portão, entra com o login da empresa, lê as cinco linhas e aceita.** O host repete o pedido:

```json
{"jsonrpc": "2.0", "id": 4, "method": "policy/accept",
 "params": {"digest": "sha256:9f2c...", "host_attestation": "<JWS>",
   "inputResponses": {"aceite": {"action": "accept"}},
   "requestState": "eyJhcHIiOiJhcHItOWQyZiJ9"}}
```

```json
{"jsonrpc": "2.0", "id": 4, "result": {"resultType": "complete",
  "receipt": "<JWS do Portão: o recibo>", "tier": "standard",
  "_meta": {"br.com.rievo/policy": {"version": 3, "digest": "sha256:9f2c...", "tier": "standard"}}}}
```

O Portão não acredita no `"action": "accept"`: ele olha o próprio registro da página. É o que o código já faz com a aprovação (`mcp_server.py`, "Nothing the client sends back… is treated as proof").

**5. Agora a lista de ferramentas traz as de dado**

```json
{"jsonrpc": "2.0", "id": 5, "method": "tools/list", "params": {}}
```

```json
{"jsonrpc": "2.0", "id": 5, "result": {"resultType": "complete",
  "tools": [{"name": "protocolo_ler"}, {"name": "protocolo_estado"}, {"name": "sales_order_read"}],
  "ttlMs": 30000, "cacheScope": "private"}}
```

**6. O pedido de dado, com o recibo**

```json
{"jsonrpc": "2.0", "id": 6, "method": "tools/call",
 "params": {"name": "sales_order_read", "arguments": {"sold_to_party": "10100001"},
  "_meta": {"io.modelcontextprotocol/clientCapabilities": {"extensions": {"br.com.rievo/data-owner-policy": {
    "revision": "0.1", "accepted": {"version": 3, "digest": "sha256:9f2c..."},
    "receipt": "<JWS do Portão>", "enforces": ["provider_accounts", "local_retention_days", "no_forward"]}}}}}}
```

```json
{"jsonrpc": "2.0", "id": 6, "result": {"resultType": "complete",
  "content": [{"type": "text", "text": "{...}"}],
  "structuredContent": {"rows": [{"SalesOrder": "0000004711", "SoldToPartyName": "pn_8f3a", "SoldToPartyTaxNumber": "tx_c41e", "TotalNetAmount": "4250.00", "_ref": "K7Q2-M9"}]},
  "_meta": {"br.com.rievo/policy": {"version": 3, "digest": "sha256:9f2c...", "tier": "standard"},
            "br.com.rievo/custody": {"tag": "K7Q2-M9", "classes": ["internal", "personal:pseudonym"], "obligations": ["no_forward", "local_retention_days:0"], "budget_left": {"records_per_day": 499}}}}}
```

**7. Um host sem a extensão, no modo `strict`, pede dado**

```json
{"jsonrpc": "2.0", "id": 7, "error": {"code": -32021, "message": "Missing required client capability",
  "data": {"requiredCapabilities": {"extensions": {"br.com.rievo/data-owner-policy": {}}},
           "policy": {"version": 3, "uri": "https://portao.cliente.example/policy/3"}}}}
```

**8. A regra vira a versão 4 (mudança material) e o host manda o recibo da 3**

```json
{"jsonrpc": "2.0", "id": 8, "result": {"resultType": "input_required",
  "inputRequests": {"aceite": {"method": "elicitation/create", "params": {
    "mode": "url", "message": "O protocolo do cliente mudou para a versão 4. Leia o que mudou e aceite para continuar.",
    "url": "https://portao.cliente.example/aceite/apr-a71c"}}},
  "requestState": "eyJhcHIiOiJhcHItYTcxYyJ9",
  "_meta": {"br.com.rievo/policy": {"version": 4, "digest": "sha256:1b7d...", "change": "material"}}}}
```

[A ESCLARECER: se uma extensão pode definir métodos próprios (`policy/get`) num prefixo de terceiro. A extensão oficial de tarefas define `tasks/get`; para terceiros, a regra não foi lida nesta revisão. O protótipo começa só com as ferramentas, que não dependem disso.]

## 5. Como publicar

- A regra de hoje: discutir antes num grupo de trabalho ou numa discussão no GitHub (a discussão ligada é obrigatória); prototipar em repositório experimental; propor uma SEP do tipo **Extensions Track**, com protótipo que rode. A SEP precisa de um **patrocinador**: um Core Maintainer, um Maintainer ou o líder do grupo de trabalho da área; sem patrocinador em 180 dias, ela fica dormente. Para virar estável, duas implementações independentes que conversem (uma de cliente, uma de servidor) e um cenário de conformidade. Fontes: [guia de SEP](https://modelcontextprotocol.io/community/sep-guidelines), [extensões](https://modelcontextprotocol.io/docs/extensions/overview). Isto responde a marca do guia do projeto sobre a regra exata da SEP.
- O grupo que mais se aproxima do assunto é o de **Interceptors**: levar a ideia para lá antes de escrever a SEP.
- A extensão de terceiro, com o prefixo da RIEVO, não depende de nada disso e pode ser usada desde o primeiro dia.
- O aceite e o recibo não mexem no núcleo do protocolo: usam elicitação, MRTR, `_meta` e capacidades, tudo já existente. Isso ajuda a aprovação.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | O levantamento do que o MCP já tem, o desenho da extensão do protocolo do cliente e as mensagens de exemplo |

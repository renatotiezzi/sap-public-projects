# O código: o que existe, o que está fraco e o que falta

Versão 1.0 · 11/11/2026

O que o `tecnico/sap-agent-guard` já tem para cada uma das três promessas, com o arquivo e a função, o que está errado ou fraco, e o que falta construir, na ordem.

A leitura foi do código inteiro (`guard/*.py`, a política e as 35 funções de teste, que o projeto registra como 73 execuções com as variações; a suíte não foi rodada de novo nesta revisão). O que está marcado "rodado" foi reproduzido em 11/11/2026 com um script e um ambiente Python fora do repositório; nada no código do projeto foi alterado.

## 1. O que o código é hoje

Um ponto de aplicação de regra para **uma** entidade (a ordem de venda), com um SAP de mentira, um provedor de identidade de mentira e um servidor MCP local (stdio). A parte forte é a **escrita com aprovação presa ao digest**: está bem pensada e bem testada. A parte do coração (o protocolo, o aceite, a extensão, a custódia) **não existe em nenhuma linha**.

## 2. Promessa 1: identificar

| O que existe | Onde | Avaliação |
|---|---|---|
| Conferir a assinatura, o emissor, a audiência, o tipo e a validade do token | `jws.py`, `verify()`; `gateway.py`, `Gateway.call()` passo 1 | Bom: um algoritmo só, chaves fixadas, sem `alg` escolhido pelo token |
| A pessoa (`sub`) e o agente (`act.sub`) no registro de cada decisão | `gateway.py`, `call()` linhas 128 a 130 | Só o `act.sub`; o `client_id` não é lido |
| A lista de agentes confiáveis | `policy.py`, `evaluate()` linhas 59 a 63; `policies/enterprise-sap-sd-v1.yaml`, `trusted_actors` | Comparação exata de texto com o que o token declara |
| Token sem `act` não escreve | `policy.py`, linha 60 | Mas **lê** (`no_actor_allowed_actions: [READ]`): rodado, a leitura sem `act` passou |
| Token de um ambiente não vale em outro | `gateway.py`, `audience`; teste `test_token_for_other_gateway_rejected` | Bom |
| O padrão de robô num usuário de pessoa | `detector.py`, `Detector.feed()` e `_score()` | Roda sozinho, com eventos simulados; **não está ligado ao Portão** nem a nenhuma fonte real |
| O provedor de identidade | `idp.py`, `MockIdP` | De mentira: emite o que o teste pedir |

**Fraco ou errado:**

1. O token é só de portador: sem amarra a chave, sem conferir reuso. Copiado, vale 15 minutos de qualquer lugar.
2. A identidade do agente é um texto no token; nada distingue host com chave de host declarado.
3. Não há lista de proibidos (a decisão de 10/11 pede "proibido por MCP").
4. `detector.py`: a lista de IPs de provedor tem só `160.79.104.0/21`; falta `153.61.208.0/20` da Anthropic e todos os outros provedores. O bloqueio é uma variável em memória; o step-up é uma estrutura sem envio.
5. `serve.py`, `do_GET`: o `/dev/token` emite token de agente sem conferir `SAG_DEV`.

## 3. Promessa 2: o protocolo sempre e o "não avança sem aceitar"

| O que existe | Onde | Avaliação |
|---|---|---|
| Um texto de instruções fixo do servidor | `mcp_server.py`, `build_server()`, `instructions=` | Fala de aprovação de escrita; não é o protocolo do cliente |
| A política do cliente | `policies/enterprise-sap-sd-v1.yaml` | O comentário do arquivo diz que o agente **não pode ler** a política: o contrário do coração |
| O mecanismo de "preciso de mais, volte depois" com elicitação por URL | `mcp_server.py`, `relay()`, `InputRequiredResult` | **É a peça a reaproveitar para o aceite**: o fluxo da aprovação é o mesmo |
| O serviço que mostra uma página, confere quem é e assina um resultado preso a uma versão | `approval.py`, `ApprovalService.open_request()`, `decide()`; `serve.py`, `_approval_page()` | **É a peça a reaproveitar para o recibo do aceite** |
| A mudança de versão invalida o que estava pendente | `gateway.py`, linha 209 (`approval:policy_changed`) | Bom; estender ao recibo |

**Falta tudo o que é próprio do coração:** o documento do protocolo, a ferramenta de ler, o registro do aceite, o recibo, a lista de ferramentas pela autorização, a extensão, o erro de capacidade ausente, a conferência de versão em cada chamada.

**Errado para a revisão final do MCP:** `mcp_server.py` linha 86 passa `elicitation_id`, campo removido na 2026-07-28 ([ERROS.md](ERROS.md), 1a). E o servidor é stdio: a autorização do MCP não se aplica a ele.

## 4. Promessa 3: as rédeas e o vazamento

| O que existe | Onde | Avaliação |
|---|---|---|
| O catálogo próprio: a ferramenta desconhecida não passa, e o que ela faz é o Portão que diz | `catalog.py`, `TOOLS`; `gateway.py` passo 2 | Bom |
| Argumento desconhecido é recusado; os valores são normalizados antes do digest | `canonical.py`, `normalize()`, `operation_digest()` | Bom; é a melhor parte do código |
| A regra por ambiente, entidade e ação, com condição sobre o registro do SAP | `policy.py`, `evaluate()`, `_matches()` | Bom; falha fechada quando o atributo falta |
| A aprovação de outra pessoa, presa ao digest, de uso único, com prazo | `approval.py`; `gateway.py` passo 7, `_consume_jti()` | Bom |
| Esconder o campo pela classe; campo sem classe é confidencial | `gateway.py`, `_redact()`; `catalog.py`, `DATA_CLASSES` | Só o primeiro nível; só "mostra ou esconde" |
| O limite de registros por leitura | `gateway.py` passo 8 | **Furado**: `top = -1` devolve 101 de 102 com o limite em 50 (rodado) |
| A auditoria encadeada | `gateway.py`, `AuditLog` | **Quebra no reinício; não detecta alteração da última linha nem corte do fim** (rodado) |
| O acesso direto ao backend é recusado | `sap_backend.py`, `MockSalesOrderBackend._auth()` | É o SAP de mentira conferindo um segredo; no SAP real isso é configuração do cliente |

**Fraco ou errado:**

1. **Não há orçamento acumulado**: 50 leituras seguidas passaram (rodado). É o furo F14.
2. **O texto livre do SAP sai como "interno"** (`HeaderNote`), com a injeção plantada e sem marca (rodado).
3. **Não há pseudônimo nem nível de custódia**: o campo ou sai, ou vira `***REDACTED***`.
4. **Não há rótulo**: nada liga uma entrega ao que aparece do outro lado.
5. **O backend real** (`ODataSalesOrderBackend`): usuário e senha técnicos (apaga a pessoa); o token CSRF sem o cookie de sessão (as escritas falham); a URL com espaço no filtro (a leitura por cliente falha). Nunca rodou.
6. **O registro de auditoria não é assinado nem ancorado fora**: quem tem o arquivo reescreve a cadeia.
7. **A página de aprovação** mostra os argumentos a quem tiver o link, sem login.

## 5. O que falta construir, na ordem

A ordem segue o [PLANO.md](PLANO.md): primeiro o que prova o coração, depois o que o torna seguro, depois o SAP real.

### Bloco A: o coração (o protótipo)

| # | O quê | Onde entra | Reaproveita |
|---|---|---|---|
| A1 | O servidor MCP por HTTP, sem estado, com o token no cabeçalho (o stdio fica como modo de desenvolvimento) | `mcp_server.py` novo modo; `serve.py` | o SDK |
| A2 | O documento do protocolo, gerado da política, com versão e digest | novo `guard/protocol.py`; `policy.py` | o YAML |
| A3 | As ferramentas `protocolo_ler`, `protocolo_aceitar`, `protocolo_estado` | `mcp_server.py`, `catalog.py` | — |
| A4 | O registro do aceite e o recibo assinado, com a página de aceite | novo `guard/acceptance.py` | `approval.py` quase inteiro |
| A5 | O portão do aceite dentro do `Gateway.call()`: sem recibo da versão vigente, a resposta é o protocolo | `gateway.py`, entre os passos 1 e 2 | — |
| A6 | A lista de ferramentas pela autorização, com cache curto | `mcp_server.py` | — |
| A7 | A extensão: ler a capacidade do cliente, o modo estrito com o erro de capacidade ausente, o atestado do host | `mcp_server.py`, novo `guard/extension.py` | `jws.py` |
| A8 | O código de custódia no protocolo e o rótulo em cada entrega | `gateway.py`, `_out()` | — |
| A9 | O receptor de custódia (o servidor que o gancho do provedor chama) e um simulador do gancho | novo `guard/custody.py` | `serve.py` |
| A10 | Os níveis de custódia na decisão | `policy.py`, `gateway.py` | `_redact()` |

### Bloco B: as rédeas que faltam

| # | O quê | Onde entra |
|---|---|---|
| B1 | Corrigir o `top` negativo e cortar a resposta no próprio Portão | `gateway.py` passo 8; `canonical.py` (faixa do número) |
| B2 | O orçamento acumulado por pessoa, host e dia | novo `guard/budget.py`; `gateway.py` |
| B3 | As classes novas: pessoal como pseudônimo, texto livre retido | `catalog.py`, `gateway.py`, novo `guard/pseudonym.py` |
| B4 | A classificação nos níveis de dentro (`Items`) | `gateway.py`, `_redact()` |
| B5 | A lista de proibidos | `policy.py`, `gateway.py` |
| B6 | Token sem identidade de agente não lê pelo Portão (a pessoa usa a tela) | a política |

### Bloco C: a prova que se sustenta

| # | O quê | Onde entra |
|---|---|---|
| C1 | A cadeia de auditoria que continua depois do reinício (ler a última linha) | `gateway.py`, `AuditLog.__init__` |
| C2 | Cada linha assinada, e um resumo assinado por hora guardado fora | `gateway.py`, `jws.py` |
| C3 | O `/dev/token` e a aprovação de mentira só com `SAG_DEV=1` e só no localhost | `serve.py` |
| C4 | A página de aceite e de aprovação com login | `serve.py`, `approval.py` |
| C5 | O token preso a uma chave do cliente, ou o plano B (5 minutos e alerta de dois IPs) | `jws.py`, `gateway.py` |

### Bloco D: o SAP de verdade

| # | O quê | Onde entra |
|---|---|---|
| D1 | O adaptador OData com sessão (cookie e CSRF), URL codificada e só leitura primeiro | `sap_backend.py` |
| D2 | A propagação da pessoa no lugar do usuário técnico | `sap_backend.py`, a configuração do cliente |
| D3 | O provedor de identidade real (o do cliente) no lugar do `MockIdP` | `idp.py` vira adaptador |
| D4 | Uma segunda entidade, para provar que o catálogo generaliza | `catalog.py` |

### Bloco E: o lado de fora

| # | O quê | Onde entra |
|---|---|---|
| E1 | O detector lendo um registro real (o Security Audit Log pelo Speed Up) e com linha de base por usuário | `detector.py` |
| E2 | As listas de IP dos provedores carregadas das páginas publicadas | `detector.py` |

## 6. Os testes que faltam

Os de hoje provam a escrita com aprovação. Para o coração, cada linha abaixo é um teste novo:

1. Pedido de dado sem aceite devolve o protocolo, não o dado.
2. Aceite de uma pessoa não vale para outra, nem para outro host.
3. O "aceito" devolvido pelo host sem o registro da página não libera nada.
4. Recibo adulterado é recusado; recibo de outro Portão é recusado.
5. Versão nova com mudança material pede novo aceite; editorial não pede.
6. No modo estrito, host sem a extensão recebe o erro de capacidade ausente e a lista só com as ferramentas do protocolo.
7. Atestado de chave não cadastrada não sobe o nível.
8. Sem a confirmação do receptor de custódia, o nível é o mínimo; com ela, sobe; confirmação de outra pessoa não sobe.
9. O orçamento acumulado barra a leitura dividida.
10. `top` negativo, zero e gigante respeitam o limite.
11. O campo pessoal sai como pseudônimo, e a escrita com o pseudônimo volta ao valor verdadeiro.
12. O texto livre não sai; quando a regra abre, sai marcado.
13. A cadeia de auditoria sobrevive ao reinício; alterar a última linha e cortar o fim são detectados pela âncora.
14. Token sem identidade de agente não lê.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A leitura do código pela revisão 2: o que existe por promessa, os defeitos reproduzidos, os cinco blocos do que falta e os 14 testes novos |

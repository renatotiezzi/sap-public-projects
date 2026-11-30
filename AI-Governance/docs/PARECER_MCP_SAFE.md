# MCP-SAFE — Parecer técnico adversarial

Nov 7, 2026 · @Renato Tiezzi

## Resumo executivo

**Veredito: PIVOT.** O problema é real e o modelo de ameaça do pacote está correto. Mas criar um protocolo novo não se justifica em novembro de 2026: a maior parte do que o MCP-SAFE descreve já existe em padrões publicados ou em rascunho avançado. O que sobra é uma lacuna estreita e valiosa: **aprovação humana fora de banda, vinculada ao digest exato da operação, mais obrigações pós-decisão (redação, limite de registros) aplicadas no gateway**. Esse é o pedaço a padronizar. O produto SAP é o que vende.

**Criar protocolo ou evoluir o MCP?** Nenhum dos dois na forma original. A recomendação é publicar um **perfil** que compõe padrões existentes, e propor **uma única extensão MCP** pelo processo oficial (o MCP ganhou um framework formal de extensões na spec 2026-07-28):

- Identidade corporativa → extensão oficial **Enterprise-Managed Authorization** (ID-JAG), já estável.
- Agente agindo em nome do usuário → **OAuth Token Exchange (RFC 8693)** com claim `act`.
- Decisão por chamada de ferramenta, com argumentos → **AuthZEN Authorization API 1.0** (final em jan/2026) + binding **COAZ-MCP** (draft 1, fev/2026).
- Aprovação vinculada à operação → **a lacuna real**. Nem o COAZ-MCP nem o MCP core definem isso; o draft IETF de agentes recomenda CIBA mas admite que ele não cobre confirmação no meio da execução.

**Três correções de rota antes de qualquer anúncio:**

1. **Trocar o nome.** Já existe o **SAFE-MCP**, catálogo de técnicas de ataque a MCP adotado pela Linux Foundation e pela OpenID Foundation. "MCP-SAFE" vai colidir com ele no mercado e na busca.
2. **Rebaixar a promessa de detecção.** Distinguir humano de agente com a mesma credencial é impossível. O produto deve vender *rota controlada + credencial de agente separada*, não detecção.
3. **Correr contra a SAP.** A SAP já tem o MCP Gateway no Integration Suite (Q2/2026) e anunciou um **SAP Enterprise AI Gateway** como *planejado* no TechEd 2026. A diferenciação defensável é semântica de negócio SAP (empresa, valor, SoD, objeto RAP) e aprovação vinculada, não "gateway com auth".

## A dor: o cliente está cego em quatro camadas

O cliente não sabe quem usa IA, o que a IA fez no DEV, para onde foram os dados, nem se o entregue bate com o pedido. Descobre no teste integrado ou no UAT, meses depois. O SAP já registra quase tudo que precisa: falta ler esses registros com essa pergunta e cruzar uns com os outros.

**Resumo das quatro luzes (detalhe completo no artefato publicado):**

| Cegueira | Sinal que o SAP já tem | O que o cliente passa a ver | Limite honesto |
| --- | --- | --- | --- |
| 1. Quem usa IA | ICM (user-agent, IP, ADT/OData), SM20, STAD, IPs publicados | Lista por pessoa: canal, ferramenta provável, nível de evidência | Copiar e colar no chat não aparece no SAP |
| 2. O que a IA fez | E070/E071, TADIR, VRSD, SCU3 | Cada objeto e customizing alterado ou deletado em sessão de agente | Mudança feita pelo humano a partir de código gerado fora não é marcada |
| 3. Para onde foram os dados | Volume e tabelas lidas por sessão | "Esta sessão leu 1.200 clientes com CPF" | Destino só provado com proxy corporativo |
| 4. Entregue bate com o pedido? | Objetos por pacote/WRICEF, tipo, ATC, ABAP Unit | Por WRICEF: conforme, divergente, sem teste | Depende do WRICEF ligado a pacote/request |

## Custódia de dados: a peça original

**É uma extensão nova, não um protocolo do zero.** As peças de base existem (assinatura de mensagem MCP, registro encadeado, ID de correlação). O que ninguém define é: cada salto assina para onde entregou o dado, o último registro marca onde a custódia terminou, e o gateway só libera dado sensível para quem aceita estender a cadeia. Detalhe completo no documento próprio (docs/custodia.md).

## Especificação mínima (0.1)

Duas partes: um **perfil** que só aponta padrões existentes, e **uma extensão** com o que é novo. Enforcement no gateway, sem cooperar com o harness.

### Parte A — Perfil (só composição)

1. Identidade do usuário: EMA/ID-JAG.
2. Identidade do agente: access token com `sub` = usuário e `act.sub` = workload (RFC 8693). Token sem `act` nunca escreve.
3. Token preso ao remetente: mTLS (RFC 8705) ou DPoP (RFC 9449).
4. Decisão: AuthZEN 1.0 com mapeamento COAZ-MCP. O gateway é o PEP. Fail-closed.
5. Downstream: o gateway nunca repassa o token do cliente ao SAP.

### Parte B — Extensão `operation-approval`

- **B1. Digest da operação** calculado só pelo PEP: `sha256(JCS(method, tool, argumentos normalizados, resource, tenant, env, subject, actor))`. JCS = RFC 8785. Normalizar antes do hash (`"10.00"` e `10` viram o mesmo decimal).
- **B2. Resposta de decisão** usa o campo `context` do AuthZEN com `reason_code`, `approval` (request_id, operation_digest, approve_url, expires_in) e `obligations`.
- **B3. Ida ao cliente** via MRTR `input_required` (core 2026-07-28). Fallback `isError: true` com o link em texto.
- **B4. Aprovação** no serviço independente, step-up MFA, operação renderizada pelo serviço a partir dos argumentos normalizados. Emite um JWS com `operation_digest`, `aud`, `jti`, `exp`, `approver`, `requester`, `policy_id`.
- **B5. Reexecução** recalcula o digest e só executa se: assinatura válida, `aud` correta, não expirado, `jti` nunca usado, digest idêntico, `policy_id` vigente.
- **B6. Obrigações**: `redact`, `max_records`, `deny_if_data_class`.
- **B7. Auditoria**: um evento encadeado por decisão.

## Red team (resumo)

Cenários 1-10 cobertos pelo gateway e testados: `approved:true` do cliente, replay, troca de argumento, troca de formato, aprovação QAS em PRD, JWS forjado, manifest falso, token sem `act`, prompt injection, redação. Cenários 11-14 ficam fora do protocolo (rota paralela OData/RFC, quatro olhos, fadiga de aprovação) e precisam de controle SAP (UCON, `S_SERVICE`, `S_RFC`).

## MVP (já existe como código)

`sap-agent-guard`: ~1.500 linhas Python, 73 testes passando, SDK MCP 2.x (protocolo 2026-07-28). Gateway PEP, PDP AuthZEN, serviço de aprovação JWS Ed25519, servidor MCP com MRTR, motor comportamental. SAP é mock; adaptador OData V2 escrito mas não testado contra S/4.

Próximos passos: ligar o adaptador OData a um S/4 sandbox; IdP real (Entra/Okta); enforcement RAP no próprio S/4 (fecha o bypass por rota); rodar em 2 clientes MCP; aprovação em lote.

## Referências principais

- MCP 2026-07-28: https://blog.modelcontextprotocol.io/posts/2026-07-28/
- Enterprise-Managed Authorization: https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization
- AuthZEN 1.0: https://openid.net/authorization-api-1-0-final-specification-approved/
- COAZ-MCP: https://openid.github.io/authzen/authzen-coaz-mcp-binding-1_0.html
- MCPS: https://datatracker.ietf.org/doc/draft-sharif-mcps-secure-mcp/
- SCITT agentes: https://datatracker.ietf.org/doc/html/draft-emirdag-scitt-ai-agent-execution-00
- SAFE-MCP: https://thenewstack.io/safe-mcp-a-community-built-framework-for-ai-agent-security/
- Claude Code data usage: https://code.claude.com/docs/en/data-usage

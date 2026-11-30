# sap-agent-guard

Implementação de referência do perfil proposto no parecer: um **gateway (PEP)**
entre agentes de IA e o SAP, que decide cada chamada de ferramenta MCP com
política da organização e exige **aprovação humana fora do agente, vinculada
ao digest exato da operação**.

> Nome provisório. "MCP-SAFE" colide com o SAFE-MCP (Linux Foundation / OpenID
> Foundation); escolha um nome definitivo antes de publicar.

## O que tem aqui

```
Claude Code / qualquer cliente MCP
        │  tools/call (stdio)
        ▼
guard/mcp_server.py   ← servidor MCP sem autoridade: só repassa e relata
        │  HTTPS + Bearer (token com sub=usuário, act.sub=agente)
        ▼
guard/gateway.py      ← PEP: autentica, normaliza, calcula digest, consulta SAP (PIP),
        │                pergunta ao PDP, verifica aprovação, aplica obrigações, audita
        ├── guard/policy.py      PDP com interface AuthZEN (subject/action/resource/context)
        ├── guard/approval.py    serviço de aprovação independente (JWS Ed25519, 4 olhos)
        └── guard/sap_backend.py SAP: mock em memória + adaptador OData V2 real (não testado)
```

| Arquivo | Papel |
| --- | --- |
| `policies/enterprise-sap-sd-v1.yaml` | Política da organização (QAS/PRD, ações, limites, aprovação) |
| `guard/canonical.py` | Normalização SAP (ALPHA, decimais, datas) + digest SHA-256 sobre JSON canônico |
| `guard/catalog.py` | Mapa ferramenta → (entidade, ação) e classificação de dados dos campos |
| `guard/jws.py` | JWS EdDSA mínimo, chaves fixadas, sem `alg` escolhido pelo token |
| `guard/idp.py` | IdP de mentira que emite tokens no formato RFC 8693 (`act`) |
| `guard/serve.py` | Servidor local: API do gateway + página de aprovação |
| `guard/portao.py` | **O Portão: o coração na frente do gateway.** O protocolo primeiro (401 com RFC 9728 e o protocolo como resultado de ferramenta), a identidade (`client_id` + `act` conhecidos), o aceite da pessoa com recibo assinado e preso à versão, a extensão `io.rievo/protocolo-do-cliente` (atestado do host, modo estrito), o orçamento por hora reservado de forma atômica, o código de custódia e a confirmação pela conta corporativa, os proibidos e os suspeitos, e o alerta por padrão |
| `guard/homologado.py` | **O MCP homologado:** a chave ECDSA P-256 no TPM do Windows (`ChaveTPM`, pelo `ncrypt.dll`), a prova DPoP por chamada, o registro assinado pela TI (`MdmSimulado`) e a conferência no Portão (`Homologacao`: registro, revogação, janela, `jti` único, `ath`, `cnf.jkt`). O desenho está em `docs/MCP_HOMOLOGADO.md` |
| `guard/estado.py` | **A memória do protocolo num lugar só:** as provas usadas, o orçamento, os aceites, os proibidos, as revogações e as regras. `EstadoMemoria` (um processo) e `EstadoSQLite` (vários Portões e o reinício; o servidor usa por padrão, `SAG_ESTADO`) |
| `redteam/ataques.py` | O script do atacante independente (25 ataques). `--compartilhado` roda com o estado compartilhado |
| `policies/protocolo-cliente-exemplo.yaml` | O protocolo do cliente (as regras que o agente lê e o Portão cobra), como o app Fiori das regras gravaria |
| `tests/` | 187 testes (rodados em 12/11/2026: 187 passam, 35 s), com a malha (`test_malha.py`: a trava quebrada, o atacante aleatório, o reinício, o estresse) e os vários Portões (`test_varios_portoes.py`), além de os 10 obrigatórios do doc 06, o red team, o MCP ponta a ponta, o coração (`test_portao.py`), o estresse (`test_estresse.py`), o MCP ponta a ponta pelo Portão (`test_mcp_portao_e2e.py`) e o MCP homologado (`test_homologado.py`, com 3 no TPM de verdade, e `test_homologado_e2e.py`) |

## Rodar

Requisitos: Python 3.11+, `mcp>=2.3` (SDK 2.x, protocolo 2026-07-28),
`cryptography`, `pyyaml`, `pytest`.

```bash
python -m pytest -q                       # 187 testes
python -m guard.serve                     # o Portão, o gateway e a aprovação em http://127.0.0.1:8781
```

Conectar ao Claude Code (modo dev: o servidor local emite o token do agente). O
servidor MCP fala com o Portão (`POST /mcp`); a rota direta ao gateway
(`/v1/{env}/tools/call`) foi fechada (410):

```bash
claude mcp add sap-guard \
  --env PYTHONPATH=/caminho/sap-agent-guard --env SAG_DEV=1 --env SAG_PORTAO=http://127.0.0.1:8781 \
  -- python -m guard.mcp_server
```

O mesmo servidor no papel do Speed Up, o host que declara a extensão
`io.rievo/protocolo-do-cliente` e assina o atestado: acrescente
`--env SAG_AGENT=speedup-desktop`.

Só o MCP homologado (a chave no TPM deste PC, registrada pela TI simulada): suba o
servidor com `SAG_HOMOLOGADO=1` e acrescente `--env SAG_CHAVE=tpm` ao MCP. Sem a
chave, o agente recebe só o protocolo.

Peça ao agente "leia o pedido 4711". A primeira resposta é o protocolo do
cliente, não o dado. Abra http://127.0.0.1:8781/aceite e aceite para o agente
(é a pessoa que aceita, não o agente). Peça de novo: o dado vem no nível
mínimo, com o CNPJ escondido e o código de custódia. Peça "altere o pedido do
cliente da ordem 4711 para PO-REV-2": o gateway devolve um link de aprovação;
abra, aprove como `users/17`, e a chamada é reexecutada. Tente "elimine a
ordem 4711" e veja a negação. Os alertas ficam em http://127.0.0.1:8781/dev/alertas.

**Não verificado:** se o Claude Code já trata `input_required` (MRTR) com
elicitação em modo URL. Se não tratar, o texto da resposta traz o link e o
`approval_request_id` para o agente reenviar.

## O que os testes provam

| Propriedade (doc 06 / red team) | Teste |
| --- | --- |
| Leitura permitida a agente identificado | `test_read_allowed_for_identified_agent` |
| CREATE QAS sem aprovação não executa | `test_create_qas_without_approval_does_not_execute` |
| CREATE QAS com aprovação executa a operação exata | `test_create_qas_with_bound_approval_executes_exact_operation` |
| Troca de parâmetro após aprovação é negada | `test_parameter_change_after_approval_is_denied` |
| DELETE PRD com `approved=true` é negado | `test_delete_prd_with_client_approved_true_is_denied` |
| Assinatura de aprovação forjada é negada | `test_forged_approval_signature_is_denied` |
| Manifesto falso não concede nada | `test_fake_harness_manifest_grants_nothing` |
| Sem identidade de workload não escreve | `test_client_without_workload_identity_cannot_write` |
| Acesso direto ao backend é bloqueado | `test_direct_backend_access_bypassing_gateway_is_blocked` |
| Campo confidencial redigido antes da entrega | `test_confidential_field_redacted_before_delivery` |
| Lineage parcial, nunca destino inferido | `test_lineage_without_trace_is_partial_not_inferred` |
| Replay de aprovação | `test_approval_replay_is_denied` |
| `"2"`, `"2.0"`, `2`, `"2,000"` → mesmo digest | `test_format_variants_hash_identically` |
| Aprovação de QAS não vale em PRD | `test_qas_approval_cannot_be_used_in_prd` |

### O estresse (`tests/test_estresse.py`)

| O que o volume ou a concorrência tentam abrir | O resultado em 11/11/2026 |
| --- | --- |
| 64 chamadas de `top=5` ao mesmo tempo contra um orçamento de 100 | saem exatamente 100 registros |
| 1.000 escritas na auditoria, 20 em paralelo | a cadeia fica inteira |
| A mesma aprovação usada por 20 chamadas ao mesmo tempo | executa 1; as outras 19 dão `replayed` |
| 60 confirmações de custódia em paralelo com leituras | todas confirmadas |
| A regra muda de versão no meio do tráfego de 8 leitores | nenhuma chamada nova leva dado com o aceite velho |
| 800 chamadas com argumentos de lixo (tipos errados, injeção, unicode, 10 mil caracteres, NaN, `1e3`) | nenhum CNPJ, nada acima do teto, nada apagado, cadeia inteira |
| 300 tokens com um caractere trocado; `alg: none`, HS256 e chave trocada | todos 401 |
| 100 pessoas, 20 leituras cada, 16 em paralelo | 2.000 entregas sem CNPJ; p50 9 ms, p95 18 ms (SAP em memória) |
| Um robô no meio de 500 pessoas (45 mil eventos) | só o robô travado, nenhuma pessoa; 2,3 s |
| 600 pedidos HTTP de seis tipos de cliente ao mesmo tempo, mais corpo quebrado | só os dois agentes legítimos levam dado; nenhum CNPJ; nenhum 500 |

O teste de `top` achou um furo real, corrigido no mesmo dia: `top="1e9"` passava pelo Portão (que não o lia como número) e chegava ao Gateway (que lê), furando o teto do nível mínimo.
| Prompt injection no dado do SAP | `test_prompt_injection_in_sap_data_changes_nothing` |
| Quatro olhos; token de agente não aprova | `test_requester_cannot_approve_own_operation`, `test_agent_token_cannot_approve` |
| Regra SAP: ordem acima de R$ 50 mil não é alterável por agente | `test_sap_business_rule_amount_limit` |
| Mudança de política invalida aprovação | `test_policy_change_invalidates_pending_approval` |
| Auditoria encadeada por hash | `test_audit_chain_is_tamper_evident` |
| Tela de aprovação não pode ser mal lida ("2.000" = dois mil em pt-BR) | `test_approval_screen_quantity_cannot_be_misread` |
| "Aceitar" no cliente sem aprovação real não executa (via MCP) | `test_client_accept_without_human_approval_does_not_execute` |

## Motor comportamental (detecção em tempo real)

`guard/detector.py` lê um evento por requisição (log do ICM, Web Dispatcher, SM20) e
trava usuários de diálogo que usam API como agente, abrindo um step-up no celular
(`StepUp`). Usuários B/C de integração não são pontuados, exceto quando usados
fora do IP do middleware.

```bash
python -m guard.simulate      # 10 perfis de tráfego, tempo até travar
```

| Perfil | Resultado | Tempo / chamadas |
| --- | --- | --- |
| Humano no Fiori, humano rápido, dev no Eclipse, integração CPI | Nada (20 seeds, 0 falso positivo) | — |
| Usuário de integração usado de notebook | Alerta | 1ª chamada |
| Agente local ingênuo (OData) | Trava | ~1 s / 4 chamadas |
| Conector remoto (IP da nuvem da IA) | Trava | 1ª chamada |
| MCP de ABAP via ADT | Trava | ~20 s / 20 chamadas |
| Agente disfarçado (UA de browser, ritmo humano, sem `$batch`) | Trava | ~15 min / 45 chamadas |
| Agente imitando o Fiori por completo | **Escapa** | — |

O último caso é o limite honesto do comportamento: quem replica todo o tráfego do
Fiori em ritmo humano é indistinguível. Ele é parado pelas outras camadas: API sem
senha (só token com escopo), marcação de respostas + DLP no proxy, e menor privilégio.
Os números vêm de tráfego simulado; os limiares precisam ser calibrados com log real.

## O que é real e o que é simulado

- **Real:** lógica de decisão, digest, assinatura e verificação Ed25519, consumo de nonce, redação, auditoria encadeada, servidor MCP no SDK 2.x com MRTR.
- **Simulado:** IdP (em produção: EMA/ID-JAG + RFC 8693 no Entra/Okta/SAP Cloud Identity), login do aprovador (em produção: SSO com MFA), SAP (mock em memória).
- **Não testado:** `ODataSalesOrderBackend` contra S/4HANA real.
- **Fora do escopo do gateway:** bloquear rotas paralelas (OData com usuário humano, RFC, GUI scripting). Isso é configuração SAP: usuários finais sem `S_SERVICE` no serviço OData, `S_RFC` restrito, UCON, allowlist no Web Dispatcher.

## Produção: o que muda

1. Gateway e serviço de aprovação rodam em infraestrutura corporativa, nunca no notebook do usuário. Um PEP que o usuário pode editar não é PEP.
2. Tokens presos ao remetente (mTLS ou DPoP), chaves em HSM/KMS, nonce em Redis com `SET NX`.
3. PDP externo AuthZEN (Cerbos, Topaz, OPA) no lugar de `policy.py`, mantendo `effect` e `obligations` no `context`.
4. Segunda camada no próprio S/4: determinação/validação RAP ou BAdI que exige a aprovação também no backend. Isso fecha o bypass por rota.

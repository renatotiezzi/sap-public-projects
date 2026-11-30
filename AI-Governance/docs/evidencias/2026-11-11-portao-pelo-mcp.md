# O Portão pelo MCP: a prova pelo stdio

Versão 1.0 · 11/11/2026

Entregável: A001

A prova de que o servidor MCP do `sap-agent-guard` fala com o Portão do jeito que o Claude Code fala. Um cliente MCP de verdade (o SDK `mcp` 2.x) sobe `python -m guard.mcp_server` como processo, pelo stdio. O servidor chama o Portão em `http://127.0.0.1:8781/mcp` (`python -m guard.serve`), que fica na frente do Gateway e do SAP simulado.

## O que se pediu e o que voltou

| Passo | Quem | O pedido | O que voltou |
|---|---|---|---|
| 1 | Claude Code | `sales_order_read` do pedido 4711 | O protocolo do cliente, versão 3, com o motivo "a pessoa ainda não aceitou o protocolo"; nenhum dado |
| 2 | A pessoa | aceita na página `/aceite`, para o `claude-code` | HTTP 200 |
| 3 | Claude Code | `sales_order_read` de 50 pedidos | `[RIEVO-CUSTODIA:RC-91EF4B2C1F]`, nível mínimo, o CNPJ escondido (`***REDACTED***`) |
| 4 | Claude Code | `sales_order_delete` do pedido 4712 | `NEGADO pelo Portão: denied_by_policy` e um alerta ao dono |
| 5 | A pessoa | aceita na página, para o `speedup-desktop` | HTTP 200 |
| 6 | Speed Up (com a extensão e o atestado) | `sales_order_read` de 50 pedidos | `[RIEVO-CUSTODIA:RC-CF5F36F28F]`, nível elevado ("o host speedup-desktop assinou o atestado da versão 3") |

Os dois hosts viram as mesmas 6 ferramentas: `protocolo_ler`, `protocolo_aceitar`, `sales_order_read`, `sales_order_create`, `sales_order_update` e `sales_order_delete`. O alerta registrado foi "Agente tentou uma ação proibida".

## O que isto prova e o que não prova

- **Prova:** o caminho cliente MCP → servidor MCP pelo stdio → Portão por HTTP → Gateway → SAP simulado, nos dois papéis: o Claude Code sem a extensão e o Speed Up com ela. Os testes em `tests/test_mcp_portao_e2e.py` cobrem o mesmo caminho, mais a aprovação por MRTR, o 401 e a rota direta fechada (410).
- **Não prova:** o Claude Code de verdade. O Claude Code que vem com o app não estava com o login ativo ("OAuth session expired"), e entrar é gesto do Renato. Também não prova o Speed Up de verdade: o papel dele aqui é o mesmo servidor MCP, com `SAG_AGENT=speedup-desktop`.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A prova pelo stdio, com o Claude Code e o Speed Up no papel de host |

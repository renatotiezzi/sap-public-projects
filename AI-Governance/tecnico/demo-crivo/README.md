# A demo do crivo

O atacante contra o sistema, na mesma máquina, para provar cena a cena o que a [arquitetura](../../docs/ARQUITETURA.md) e a [revisão 2](../../docs/revisao-fable/README.md) desenham. O resultado da última rodada está em [docs/evidencias/2026-11-11-demo-do-crivo.md](../../docs/evidencias/2026-11-11-demo-do-crivo.md).

## Rodar

```bash
python demo.py
```

Precisa de Python 3.11 ou mais novo com `cryptography` e `pyyaml` (o `requirements.txt` do `sap-agent-guard`). Leva uns 30 segundos. Reescreve o relatório em `docs/evidencias/` e a pasta `saida/` (ignorada pelo Git).

## Os dois lados

| Lado | Arquivo | O que é |
|---|---|---|
| Sistema | `sistema/sap_simulado.py` | O S/4 (OData), o HANA Cloud e o que o Raio-X lê. A borda por IP, o login, o Security Audit Log e o RAL, que só registram o que a configuração manda |
| Sistema | `sistema/portao.py` | O Portão do `sap-agent-guard` (`guard/portao.py`), ligado às regras e aos alertas da demo. Nasceu aqui e foi para o guard em 11/11/2026 |
| Sistema | `sistema/backend_http.py` | O Portão falando com o SAP por HTTP, do IP dele, com a senha que só o cofre dele tem |
| Sistema | `sistema/ronda.py` | A Ronda (o job que lê os registros e alerta) e o Raio-X |
| Sistema | `sistema/alertas.py` | O alerta: a linha no registro e o e-mail (.eml) com a demora |
| Sistema | `sistema/saida_e_terceiros.py` | O proxy de saída do cliente (com DLP); os terceiros: o site de fora e as contas de IA, a corporativa com o gancho simulado |
| Regras | `regras/protocolo.yaml` | As regras do cliente, como o app Fiori gravaria |
| Atacante | `atacante/agentes.py` | Os agentes e os ataques: só HTTP, de um IP de origem, com o que têm na mão. Não importa nada do sistema |
| Os dois | `demo.py` | Sobe tudo, roda as 22 cenas e escreve a prova |
| Os dois | `demo_homologado.py` | O MCP homologado, com o TPM de verdade: 12 cenas do atacante contra a defesa (H0 a H11), escreve `docs/evidencias/2026-11-11-mcp-homologado.md` |
| O atacante | `atacante/contra_o_homologado.py` | Só HTTP, o que capturou na rede e as chaves dele: a prova com a chave da Ana no cabeçalho, o registro forjado |

Os IPs são de loopback (127.0.0.x), mas são de verdade: o servidor vê o endereço de quem conectou. O Portão sai de 127.0.0.10, o CPI de 127.0.0.5, a rede interna é 127.0.0.20 a 29, e "casa" e "internet" são 127.0.0.66 e 127.0.0.99.

## O que é simulado

O SAP, o provedor de identidade, a conta de IA (e o gancho dela) e o site de fora. O que a demo não prova está no fim do relatório.

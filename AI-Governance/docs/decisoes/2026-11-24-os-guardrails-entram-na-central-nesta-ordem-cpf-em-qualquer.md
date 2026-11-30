# Os guardrails entram na Central nesta ordem: CPF em qualquer campo, limite por dia e so DEV/QAS primeiro

Data: 24/11/2026 · Quem decidiu: o usuário

## Decisão

Primeiro entram na Central (ABAP) os guardrails que rodam dentro do SAP: o CPF e o CNPJ procurados em qualquer campo, em qualquer formato; o limite por dia por agente; e o agente restrito a DEV ou QAS (o PRD nao existe para agente). Depois, a carta de regras do cliente antes do dado (a extensao MCP). O equipamento homologado e o destino do dado (conta corporativa) so se o piloto pedir. As decisoes de 10 e 11/11 seguem valendo como direcao e entram nesta ordem.

> Aprovo a proposta

## Por quê

Os tres primeiros rodam dentro do SAP do cliente, sem depender do provedor de IA nem do equipamento de quem usa, e fecham os furos mais visiveis da Central de hoje (a mascara por nome de campo, o volume do dia, o agente de teste chegando a producao).

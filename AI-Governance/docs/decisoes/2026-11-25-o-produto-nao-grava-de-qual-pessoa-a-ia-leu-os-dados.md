# O produto nao grava de qual pessoa a IA leu os dados

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

O registro de cada chamada nao guarda o titular lido (a pessoa cujos dados a IA leu). A IA tem o mesmo tratamento de uma pessoa no SAP: quem debuga e extrai uma tabela interna tambem leva muita coisa e o SAP nao registra cada titular. Quem quiser esse rastro usa o Read Access Logging da propria SAP.

> a gente nao vai reinventar a roda, a pessoa esta no sistema o cara da debugando e extrair a itab e vem um monte de coisa e ai ?? mesma coisa

## Por quê

Nao reinventar a roda: o SAP nao rastreia o titular lido para as pessoas, e o produto nao cria esse rastro so para a IA.

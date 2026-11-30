# A extensão MCP: o agente que vem buscar no ambiente leva primeiro o protocolo do cliente, não o dado

Data: 10/11/2026 · Quem decidiu: o usuário

## Decisão

Quando um MCP vem buscar algo no ambiente do cliente, a primeira resposta não entrega nada do que ele pediu: entrega o protocolo de como o cliente funciona, as regras. É por esse caminho que o produto se comunica com o agente.

> a gente tem que conseguir comunicar com ele, ele vem busar coisa no a,mbiente... a gente nao dar NADA do que ele pedir, o que ele vai levar eh o protocolo de como o cloiente funciona as regras...

## Por quê

Sem canal com o agente, só sobra cortar a chave depois; respondendo com as regras no lugar do dado, o agente fica sabendo o que o cliente permite antes de levar qualquer coisa.

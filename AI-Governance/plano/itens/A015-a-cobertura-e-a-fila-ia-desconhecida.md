---
id: A015
titulo: Os caminhos de cada agente e a política de API da SAP
grupo: Ver
responsavel: Renato Tiezzi
sprint: S4
andamento: 
dev: 
qas: 
prd: 
testes: []
---
# A015 — Os caminhos de cada agente e a política de API da SAP

## O que é

A primeira pergunta do gerente de SAP: quantas IAs entram no SAP e quantas a gente controla. No Painel, a barra "governadas · com desvio · sem cadastro" e o top 5 sem cadastro; em IAs e agentes, a fila "IA desconhecida", com a origem, o primeiro e o último uso e o que tocou, e o botão "Cadastrar" já preenchido com o que o log viu (as ideias I01 e I02 da [pesquisa](../../docs/PESQUISA_GOVERNANCA.md)).

## Como está

- **25/11/2026:** planejado no [mapa](../../docs/ROADMAP.md), a 1ª entrega do norte. A F01 e o Raio-X já acham o uso por fora; a barra e a fila não existem. Complexidade: alta.

## Pronto quando

O ataque de prova faz uma IA entrar por fora, o Painel a conta como "sem cadastro", e o cadastro sai da fila com os dados já preenchidos, conferido na tela.

## Desde o mapa 6.0 (25/11/2026)

A cobertura e a fila "IA desconhecida" viraram parte de uma frente maior: cada IA que chega ao S/4, por qual caminho (Joule, MCP Gateway, MCP do cliente, RFC, OData, Eclipse), com que volume e se o caminho é endossado pela política de API da SAP de 2026 (seção 2.2.2). É a frente 6 do [mapa](../../docs/ROADMAP.md) e a 7 do [estudo](../../docs/ESTUDO_DAS_FRENTES.md). O texto original da política e o parecer jurídico dependem do Renato. Complexidade: média.

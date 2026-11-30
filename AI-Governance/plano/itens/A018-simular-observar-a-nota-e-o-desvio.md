---
id: A018
titulo: Simular e observar antes de barrar, a nota de 0 a 100 e o desvio do acesso
grupo: Controlar
responsavel: Renato Tiezzi
sprint: S4
andamento: 
dev: 
qas: 
prd: 
testes: []
---
# A018 — Simular e observar antes de barrar, a nota de 0 a 100 e o desvio do acesso

## O que é

O que faz o cliente ligar as regras em produção e acompanhar a curva: rodar uma regra contra os últimos 30 dias antes de ligar e o estado "observar" (I12, I13); a nota de governança de 0 a 100, por IA e da empresa, com o histórico por semana (I06); e o desvio do acesso, o que a IA pode contra o que ela usou (I03). As ideias estão na [pesquisa](../../docs/PESQUISA_GOVERNANCA.md).

## Como está

- **25/11/2026:** planejado no [mapa](../../docs/ROADMAP.md), a 4ª entrega do norte. Complexidade: alta.

## Pronto quando

A simulação de uma regra bate com o que a regra barra depois de ligada; a nota e o desvio conferidos contra o log bruto, como na [auditoria dos números](../../docs/AUDITORIA_DOS_NUMEROS.md).

## Desde o mapa 6.0 (25/11/2026)

Fica para depois do piloto, sem sprint: simular, observar e o desvio do acesso rendem mais com uso real ([o mapa](../../docs/ROADMAP.md), frentes 20 e 21).

## Desde o mapa 7.0 (25/11/2026)

Volta para a onda 1: simular no histórico antes de ligar e o modo observar (app Regras) e a nota única do Painel são do piloto ([catálogo](../../docs/CATALOGO_DOS_APPS.md)). O desvio do acesso ("pode fazer contra o que fez") também é da onda 1, no Inventário.

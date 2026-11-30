---
id: A016
titulo: O código escrito por IA: o inventário, as regras P13 a P15 e o Revisor de código
grupo: Código feito por IA
responsavel: Renato Tiezzi
sprint: 
andamento: 
dev: 
qas: 
prd: 
testes: []
---
# A016 — O código escrito por IA: o inventário, as regras P13 a P15 e o Revisor de código

## O que é

A terceira pergunta da dor: que código a IA escreveu ou mudou, e alguém revisou? O inventário de cada objeto que uma IA criou ou mudou (pela porta ou pelo Eclipse, com as regras L13 e L14 do Raio-X), ligado à ordem de transporte e ao chamado; as regras P13 (gravar com liberação), P14 (mudança só com ordem e chamado) e P15 (objeto standard não se modifica) na porta; e o Revisor de código, que lê o objeto e diz se ele é seguro. Entrou no núcleo pela [decisão de 25/11/2026](../../docs/decisoes/2026-11-25-o-codigo-escrito-por-ia-entra-no-nucleo-o-mapa-do-produto-pa.md).

## Como está

- **25/11/2026:** planejado no [mapa](../../docs/ROADMAP.md), a 2ª entrega do norte. As regras L13 e L14 do Raio-X já veem o código rodado e ativado pelo Eclipse; a porta sabe qual IA chamou. P13 a P15 não existem na porta. Complexidade: alta.

## Pronto quando

O ataque de prova cria e ativa uma classe pelo Eclipse e tenta gravar pela porta; o inventário mostra o objeto com a IA, a ordem e a falta de chamado, e a P14 pega a mudança sem chamado.

## Desde o mapa 7.0 (25/11/2026)

Fica para a onda 2 do [catálogo](../../docs/CATALOGO_DOS_APPS.md), sem sprint até a data das ondas 2 e 3 ser decidida.

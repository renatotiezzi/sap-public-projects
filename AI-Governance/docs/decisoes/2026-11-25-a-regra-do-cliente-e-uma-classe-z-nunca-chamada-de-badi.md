# A regra do cliente é uma classe Z, nunca chamada de BAdI

Data: 25/11/2026 · Quem decidiu: o usuário

## Decisão

O que deixa o cliente criar regra no AI Governance é uma interface Z de regra: o cliente escreve uma classe que a implementa e o motor a encontra. Não se chama BAdI, exit nem enhancement: esses nomes são do jeito de adaptar o standard SAP, e o produto não adapta o standard

> pelo amor de deus não chama de BADI algo em cima de um Z.. isso não existe!!

## Por quê

BAdI, exit e enhancement servem para adaptar o sistema SAP; chamar assim algo em cima de um Z confunde o cliente e quem mantém

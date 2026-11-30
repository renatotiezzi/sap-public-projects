# A malha: não importa o atacante, sempre vale o protocolo do cliente

Data: 12/11/2026 · Quem decidiu: o usuário

## Decisão

O objetivo do produto é uma malha: todo caminho até o dado do cliente passa por uma trava que cobra o protocolo que o cliente definiu, ou por um sensor que acha quem passou por fora. Não se testa só os ataques conhecidos: a garantia é uma invariante (dado só sai com todas as condições do protocolo), conferida de novo na saída e provada por atacantes aleatórios e por um atacante independente. Cada caminho fica num mapa com a trava, o sensor, a prova e o que ainda está aberto.

> e é isso que vc deveria fazer criar uma malha, que garanta que nao importa o atacante nao tenha esse problema eh exatamente esse o obejtivo.. que SEMPRE fica o protocolo que o cliente definiu !!

## Por quê

Testar ataque por ataque deixa passar o atacante que ninguém imaginou; o cliente compra a garantia de que o protocolo dele vale sempre.

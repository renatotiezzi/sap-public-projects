# A auditoria dos números, antes e depois do catálogo único (25/11/2026)

A `ZCL_AIG_AUDITORIA` rodou duas vezes: às 17:34, antes de mudar qualquer coisa ([antes](auditoria-antes.txt)), e às 18:10, depois do catálogo único e do atacante ([depois](auditoria-depois.txt)).

| Número (7 dias, IAs e agentes) | Antes | Depois | Diferença |
|---|---|---|---|
| Chamadas | 235 | 274 | +39 |
| Barradas | 138 | 171 | +33 |
| Chamadas de IA cadastrada | 203 | 242 | +39 |
| Sem agente | 32 | 32 | 0 |
| Barradas por falta de licença | 31 | 31 | 0 |

A diferença é exatamente a rodada do atacante das 18:00 e 18:01 (modos DEPOIS, DIA e REGRAS): na `ZAIG_CHAMADA`, a partir das 17:59, pela regra única de chamada (`tools/call` ou barrada), há 39 chamadas, 33 barradas e 6 que passaram. Nenhum número mudou por causa do ID novo: o catálogo único muda o nome que a tela mostra, não a conta.

O Painel conta pela `ZAIG_KPI_DIA`, que o job `ZAIG_KPI_HORA` recalcula de hora em hora (o recálculo pelo Eclipse ficou preso numa reserva antiga do Speed Up para a `ZCL_AIG_KPI_AGREGAR`). O motivo das barradas no Painel passou a ser o ID e o nome da regra ("P06 Senha, credencial e segredo nunca saem"), e o das entradas por fora, "F01 pela L10 ...".

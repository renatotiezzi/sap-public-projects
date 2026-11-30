# O S/4 da RIEVO é o ambiente de teste: criar sem pedir OK e nunca perder a conexão

Data: 13/11/2026 · Quem decidiu: o usuário

## Decisão

No S/4 da RIEVO (mandante 250, pelo Speed Up) a IA cria, roda e ataca sem pedir OK, porque é o nosso ambiente de teste; a conexão dele no Speed Up nunca pode se perder: backup do speedup.db e do cofre antes de atualizar o Speed Up e conferência depois

> nao perca nunca mais essa conexão mesmo que atualiza o speeup / pedir ok do que ??? tem que criar, eh nosso ambiente de teste

## Por quê

É o ambiente de teste do Raio-X; parar para pedir OK trava o trabalho, e perder a conexão numa atualização do Speed Up já aconteceu e custou o retrabalho do usuário

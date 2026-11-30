# O Raio-X é um plugin que lê; a lupa liga o SAL só para o suspeito

Data: 13/11/2026 · Quem decidiu: o usuário

## Decisão

O Raio-X funciona como plugin: só lê o que o S/4 já registra por padrão (a estatística de workload, o log HTTP do ICM, o SAL como está e o cadastro de usuários), sem exigir ligar nada. Quando acha um suspeito, a lupa liga um filtro do SAL só para aquele usuário, com todos os eventos, por um prazo (ex.: 7 dias), e desliga depois. A regra da lupa é aprovada pelo Basis do cliente uma vez, na instalação, e a política do cliente cobre o lado de LGPD e RH. Os logs ficam no máximo 7 dias. A auditoria do HANA fica como recomendação, não requisito.

> queria que nossa ferramenta fosse mto mais um plugin do que ficar ligando coisas no s4 / e vc consegue ligar somente pra um user se vc achar ele suspeito ? / ok vamos seguir por esse caminho !!

## Por quê

O cliente quer uma ferramenta que se encaixe no S/4 sem sair ligando registro e pesando o sistema.

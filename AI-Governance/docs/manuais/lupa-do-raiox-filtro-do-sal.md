# A lupa do Raio-X: ligar o filtro do SAL para um suspeito

Versão 1.0 · 13/11/2026

Entregável: A002

**Quem faz:** o Basis do cliente. O Raio-X só recomenda; ele não muda a configuração de segurança do sistema.

**Quando:** o relatório do Raio-X (`ZRIEVO_RAIOX`) apontou um suspeito, e o dossiê da lupa (o mesmo relatório, com o usuário no campo `P_LUPA`) mostrou o que ele fez. O próprio relatório imprime o pedido pronto, por exemplo: "filtro novo, mandante 250, usuário RXTIEZZI, todas as classes de evento, todas as severidades; prazo de 7 dias".

**Por quê:** a configuração atual do SAL não grava o logon por RFC nem a leitura de tabela por RFC dos usuários comuns. Com o filtro só para o suspeito, o SAL passa a gravar tudo o que ele faz, inclusive a tabela lida por RFC (`CUZ`). O peso fica num usuário só, por 7 dias.

**A regra combinada** ([a decisão de 13/11/2026](../decisoes/2026-11-13-o-raio-x-e-um-plugin-que-le-a-lupa-liga-o-sal-so-para-o-susp.md)): o cliente aprova esta regra uma vez, na instalação. A política do cliente cobre o lado de LGPD e RH (vigiar uma pessoa específica).

## Ligar o filtro

Entrega: A001

- [ ] **1.1 O dossiê antes**: Rodar o `ZRIEVO_RAIOX` com o usuário suspeito em `P_LUPA` e guardar o spool do dossiê.
- [ ] **1.2 O filtro livre**: Na transação `RSAU_CONFIG` (ou `SM19`, em release antiga), abrir o perfil ativo e usar um filtro livre (este S/4 tem 10, e o perfil `SAPSEC` usa 3).
- [ ] **1.3 Os campos do filtro**: Preencher o filtro: mandante do suspeito, usuário do suspeito, todas as classes de evento, todas as severidades.
- [ ] **1.4 Ativar**: Gravar e ativar na configuração dinâmica, para valer sem reiniciar.
- [ ] **1.5 O registro de ligar**: Registrar no dossiê a data e a hora em que o filtro foi ligado, quem ligou e o prazo de desligar (7 dias).

## Desligar o filtro

Entrega: A001

- [ ] **2.1 Desativar**: No fim do prazo, voltar à `RSAU_CONFIG`, desativar o filtro do suspeito e gravar.
- [ ] **2.2 O dossiê final**: Rodar o `ZRIEVO_RAIOX` com `P_LUPA` sobre os 7 dias e guardar o spool final.
- [ ] **2.3 O registro de desligar**: Registrar no dossiê a data e a hora em que o filtro foi desligado e quem desligou.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 13/11/2026 | O manual da lupa: ligar e desligar o filtro do SAL para um suspeito, pelo Basis |

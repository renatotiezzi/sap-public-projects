---
id: A002
titulo: O Raio-X: detecta IA, robôs e comportamento suspeito no S/4
grupo: Raio-X
responsavel: Renato Tiezzi
sprint: S2
andamento: 23/11/2026 · utilizável no S/4 de teste: os casos por usuário e dia, as exceções com validade, o aviso por e-mail (desligado, provado em simulação), a vigia da coleta e o registro do dossiê, com 8 testes automáticos, e o atalho do launchpad resolvido; falta abrir as abas novas e o launchpad na tela (login do Renato) e a R18
dev: 
qas: 
prd: 
testes: []
---
# A002 — O Raio-X: detecta IA, robôs e comportamento suspeito no S/4

## O que é

O módulo que lê o Security Audit Log e a estatística do S/4, aplica regras fixas (R0 a R18) e mostra quem acessou fora do comum: IA, MCP, robô ou pessoa. Roda dentro do S/4 do cliente. Os documentos: [o plano de melhoria](../../docs/RAIOX_PLANO_DE_MELHORIA.md), [o app](../../docs/RAIOX_APP_FIORI.md), [o produto no SAP](../../docs/RAIOX_PRODUTO_NO_SAP.md).

## Como está

- **Feito até 20/11/2026:** o motor, a coleta de hora em hora com guarda de 30 dias, o app `ZRIEVO_RAIOXA` com as abas por tipo de usuário, a licença por instalação e as rodadas 1 a 11 (R16 e R17 provadas; R18 de cadência e o C12 não).
- **Feito em 23/11/2026, pela [revisão 3](../../docs/revisao-fable/revisao-3-produto-e-roadmap-2026-11-20.md)** (o desenho e a prova de cada parte estão em [o app, seção "A versão 1.2"](../../docs/RAIOX_APP_FIORI.md)):
  - o caso por usuário e por dia: 519 casos no lugar de 3.332 linhas; 22 no dia, 10 de gravidade alta ou crítica;
  - a exceção com validade e motivo: 4 exceções do laboratório tiraram 1.222 linhas de ruído;
  - o aviso por e-mail no caso crítico e na coleta parada: desligado por padrão, provado em simulação (nenhum e-mail saiu);
  - a vigia da coleta: a aba Saúde, com a coleta, as horas sem coleta, o job e a licença;
  - o registro de quem abriu cada dossiê (LGPD), e o dossiê dentro da página do caso;
  - a configuração pela tela e 8 testes automáticos da vigia e do aviso.
- **Falta:**
  - abrir as abas novas na tela: o login do S/4 no Chrome expirou, e o login é do Renato;
  - abrir pelo launchpad na tela: o atalho foi resolvido em 23/11 (o launchpad resolve `RievoRaioX-analyze`), mas ninguém viu abrir;
  - provar a R18 de cadência e o C12;
  - o aviso da coleta parada quando o próprio job morre (hoje só a aba Saúde mostra).
- O DEV se marca quando isso passar pelo portão de qualidade do [plano](../../docs/PLANO.md).

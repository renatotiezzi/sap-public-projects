# Auditoria dos números

Os números dos cinco apps do espaço "Governança de IA" conferidos contra o log bruto, em 25/11/2026 às 13:40 (horário de Brasília), pela IA.

## Como foi feita

- **O log bruto.** Contagem direta por SQL em quatro fontes:
  - `ZAIG_CHAMADA`: 244 linhas;
  - `ZAIG_FORA`: 74 linhas;
  - `ZAIG_RX_I_CASO`: os casos do Raio-X;
  - `E070` e `E071`: as ordens e os objetos.
- **A regra de "chamada" aplicada à mão.** Conta o `tools/call` e, do aperto de mão, só o que a porta barrou. A barrada por falta de licença fica no grupo "(sem licença)".
- **O que os apps calculam.**
  - **Guardrails e Monitor:** o JSON que a própria API devolve à tela, lido pela classe [`ZCL_AIG_AUDITORIA`](../tecnico/auditoria/zcl_aig_auditoria.clas.abap) (F9 no Eclipse). Ela chama as mesmas classes que os apps usam.
  - **Visão geral:** a tabela `ZAIG_KPI_DIA` que o app lê, mais a conta que o navegador faz sobre ela, conferida no código.
  - **Central:** a view `ZC_AIG_AG_PERIODO`.
  - **Investigação:** as views `ZC_AIG_INV_SUJ` e `ZAIG_INV_TRAB`.
- **A tela não foi conferida.** A sessão do SAP no navegador tinha expirado. O que se conferiu foi o dado que chega à tela e a conta do app em cima dele.

## O resultado

| App | O que se conferiu | Bate? |
|---|---|---|
| Visão geral | Chamadas, barradas, entradas por fora e casos, por dia e por tipo, de 13/11 a 25/11 | Sim, todos os dias |
| Visão geral | Agentes fora da política em 7 dias: 5 de 7 ativos | Sim |
| Guardrails | Chamadas em 7 dias: 116 (43 permitidas e 73 barradas); 4 agentes fora hoje | Sim |
| Guardrails | Por política e por agente: CONSULTA 54 e 26, PROVA-VOLUME 18 e 9, SO-DEV 3 e 3, INVESTIGADOR 9 e 3 | Sim |
| Central | Por agente, em 7 e em 30 dias: chamadas, violações, dias fora e dias com uso | Sim |
| Monitor | Hoje: 22 permitidas, 18 barradas, 36 casos, 16 graves, com a hora certa no fuso de Brasília | Sim |
| Monitor | Em 7 dias: 308 casos e 130 graves. Em 30 dias: 74 entradas por fora | Sim |
| Investigação | Chamadas por agente (41, 8 e 18) e tabelas distintas (6, 5 e 8); RXTIEZZI com 80 chamadas | Sim |
| Investigação | Objetos das ordens: 60, 62 e 140 | Sim. A ordem S4HK914348 tem hoje 141 porque ganhou a classe da auditoria depois da foto da investigação |

## O que estava errado e foi corrigido

1. **Monitor, o gráfico de chamadas por agente.**
   - As 32 chamadas sem agente apareciam numa barra sem nome: 31 eram barradas por falta de licença e 1 era de usuário sem cadastro.
   - Agora aparecem como "(sem licença)" e "Usuário RXTIEZZI (sem cadastro)", como nas outras telas. A correção está na `ZCL_AIG_MON_API`, no método `chamadas`.
2. **Visão geral, o cartão "% fora da política".**
   - As 31 barradas por falta de licença entravam na porcentagem. Mas elas são falha do produto (a licença do laboratório em 23 e 24/11), não ação de agente fora da política.
   - **Antes:** 65,9% em 7 dias (83 de 126 ações). **Agora:** 54,7% (52 de 95), e o rodapé avisa quantas ficaram de fora.
   - Os cartões de chamadas e de barradas continuam contando as 31, porque a porta de fato disse não.

## O que está certo, mas precisa ser lido com cuidado

- **O Investigador aparece fora da política.**
  - São 3 barradas de KNA1, em 24 e 25/11. Elas vêm da prova da porta (`ZCL_AIG_AG_PROVA`), que tenta ler KNA1 com a identidade do Investigador para mostrar que a porta barra.
  - O dado é verdadeiro, mas na demonstração parece que o agente do produto viola a política.
  - [A ESCLARECER: a prova da porta passa a usar um agente de prova em vez do Investigador?]
- **As entradas por fora (`ZAIG_FORA`) estão todas em simulação.**
  - O achado é real: o cruzamento do Raio-X com o agente. A simulação quer dizer só que o bloqueio não foi executado, porque no laboratório ela é forçada.
- **A Central conta só as barradas como violação.** A Visão geral também conta as entradas por fora.
  - Nos dados de hoje isso não muda quem está fora: o AGENTE-TESTE está fora nos dois apps.
- **O sistema aparece como QAS.**
  - O client 250 está como "Teste" na T000, então a política "só DEV" barra aqui, e isso está certo.
- **A investigação é uma foto.** Ela vale do momento em que foi gerada (a coluna "Criado"), não do instante em que se olha.

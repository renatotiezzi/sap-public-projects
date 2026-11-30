# O plano

A fonte única da fase, das sprints e de onde cada entregável está. Cada entregável é um arquivo em [plano/itens/](../plano/itens/); o ambiente só se marca com a data e a prova (`node Sap-Speed-Up/tools/plano.js subir "RIEVO/AI Governance for SAP" <ID> DEV --prova "..."`). O porquê da ordem está no [mapa do produto](ROADMAP.md); o mapa de tudo o que o produto pode vir a fazer, no [plano macro das frentes](PLANO_MACRO_DE_FRENTES.md).

Fase: Prepare

Meta da fase: DEV

Ambientes: DEV, QAS, PRD

O DEV é o produto rodando no S/4 de teste (o da RIEVO), instalado e provado; o QAS é o piloto num cliente, com a autorização por escrito; o PRD é o produto vendido.

## O calendário (regravado em 25/11/2026, pelo mapa)

O que construir, em que ordem e por quê está no [mapa do produto](ROADMAP.md) (a [página](https://claude.ai/artifact/1C3VELFUCJHS9t6TqPEPE1)): a dor do gerente de SAP, o estudo do que entra na governança e o norte. Este plano é o calendário do norte: cada entrega é um item em [plano/itens/](../plano/itens/), numa sprint. O núcleo é a IA no SAP: ver, controlar e provar, e o código escrito por IA ([a decisão de 25/11/2026](decisoes/2026-11-25-o-codigo-escrito-por-ia-entra-no-nucleo-o-mapa-do-produto-pa.md)). **Tudo fica pronto até 31/12/2026** ([a decisão](decisoes/2026-11-24-tudo-pronto-em-2026-nada-para-fevereiro-de-2027.md)); o piloto é em janeiro de 2027.

| Semana | Itens | O que entrega |
|---|---|---|
| 24/11 | A014, A019, A008, A002, A004 | O produto pronto para entrar num cliente: os testes da porta verdes, a segurança do próprio produto e a instalação; o Raio-X e a Central em dia |
| 01/12 | A025, A020, A021, A005 | O modelo dos oito objetos; Privacidade, onda 1: o QAS tem gente de verdade, as proteções do SAP ligadas e o relógio do incidente |
| 08/12 | A017, A018, A015 | Regras e Inventário, onda 1: simular antes de ligar, observar, a saúde do controle, as regras de uso; descobertas e gerenciadas, pode fazer contra o que fez, por onde cada IA entra |
| 15/12 | A022, A024, A026 | Cyber Security, Ocorrências e Pendências, onda 1: a linha do tempo com a produção aberta; a pendência com dono, a pendência fecha com a prova, o resumo diário; a nota do Painel |
| 22/12 a 31/12 | A007 | A oferta e o ensaio com o gerente |
| Janeiro de 2027 | A006 | O piloto: a primeira IA real de um cliente passando pela porta |

Desde o mapa 7.0, o produto são sete apps, um por pergunta (Torre de Controle, IA & Agentes, Guardrails, Raio-X, Central de Ação, Escudo LGPD e Cofre de Evidências), mais o oitavo, Cyber Security (A026),, do [catálogo dos apps](CATALOGO_DOS_APPS.md); a onda 1 é o piloto. As ondas 2 e 3 (A013, A016, A023 e o resto do catálogo) ficam sem sprint até a data delas ser decidida. O produto governa o ambiente, não só a porta ([o estudo das frentes](ESTUDO_DAS_FRENTES.md) e [a decisão](decisoes/2026-11-25-o-produto-governa-o-ambiente-nao-so-a-porta-as-frentes-do-es.md)).

Primeiro o que faz o produto ser vendável, depois a funcionalidade nova ([a auditoria de produto](AUDITORIA_DE_PRODUTO.md), nota 4 de 10 em 25/11/2026, versão 2).

**Depois do piloto, sem sprint** ([a lista de depois](ROADMAP.md)): A001 (o Portão de laboratório), A003 (o Check-up), A009 (Acessos), A010 (Mudanças), A011 (o Código Z da casa), A012 (Integrações) e A018 (simular, observar e o desvio).

## A sequência, com as datas como detalhe

O plano se guia pela sequência do [norte](ROADMAP.md): o produto confiável, o motor comum, o sensor que só nós temos, um ciclo inteiro de ponta a ponta, um cliente de verdade antes da largura e, só então, as lentes e as áreas ([a decisão](decisoes/2026-11-25-a-sequencia-vale-mais-que-a-data.md)). As datas abaixo são indicativas; o que vale é a coluna "Depende de". Adotado em 25/11/2026 a partir da proposta da conversa de funcional e arquitetura ([o que temos e o que o mapa pede](../funcional/TEMOS_X_MAPA.md)). **F&A** é a conversa de funcional e arquitetura (escreve a especificação funcional, a EF, e valida no S/4); **DEV** é a AI Governance DEV (constrói pela EF); o mapa marca "provado" depois da validação ([os papéis das três conversas](decisoes/2026-11-25-tres-conversas-tres-papeis-funcional-e-arquitetura-desenvolv.md)). A coluna "Depende de" diz o que trava cada linha.

| Data | O quê | Quem | Depende de |
|---|---|---|---|
| ✅ 25/11 | Auditoria, item 3: mudar pede AUDA | DEV, validado por F&A | — |
| ✅ 25/11 | Auditoria, item 5: CPF e CNPJ em qualquer formato (o telefone age com o motor) | DEV, validado por F&A | — |
| 27/11 | A EF do modelo dos oito objetos | F&A | — |
| 27/11 | Auditoria, itens 1, 4 e 6: os testes da porta, a `S_DEVELOP` por objeto, o registro sem perda | DEV | A correção das reservas no Speed Up (a semana de 24/11 está travada por elas). [A ESCLARECER: a data em que a correção do Speed Up chega ao main que roda] |
| 28/11 | O motor de regras por BAdI: a EF, CA01 a CA09; o item 10 da auditoria vem junto (RF12) | DEV, validado por F&A | Os itens 1 e 4 |
| 28/11 | Auditoria, item 7: o papel do FLP com o nome ZAIG | DEV | — |
| 28/11 | A EF do Escudo LGPD, onda 1 | F&A | A EF dos objetos |
| 30/11 | **Portão:** o produto pronto para entrar num cliente (o norte 1) | F&A valida, o mapa marca | Tudo acima |
| 01/12 a 05/12 | O modelo dos objetos construído; o Escudo LGPD, onda 1 | DEV | As duas EF |
| 04/12 | As EF de Guardrails e IA & Agentes, onda 1 | F&A | — |
| 08/12 a 12/12 | Guardrails e IA & Agentes, onda 1 | DEV | As EF |
| 11/12 | As EF de Raio-X, Central de Ação, Torre de Controle e Cyber Security, onda 1 | F&A | — |
| 15/12 a 19/12 | Raio-X, Central de Ação, Torre de Controle e Cyber Security, onda 1 | DEV | As EF |
| 22/12 | A oferta e o ensaio | Renato | — |
| Janeiro | O piloto | Renato e o cliente | A autorização por escrito do cliente ([AGENTS.md](../AGENTS.md), "Limites") |

**Regra de toda EF de app:** os itens 8 e 9 da [auditoria de produto](AUDITORIA_DE_PRODUTO.md) (os testes e o front end) não ganham data própria. Cada app refeito nasce com os textos traduzíveis, o modelo OData, os testes de tela e os testes automáticos do back end; corrigir os 4 apps de hoje seria trabalho jogado fora, porque eles vão ser refeitos nos 8 do mapa.

**O portão de qualidade:** um módulo novo só abre quando o anterior está instalado por transporte num sistema limpo, com o tile abrindo, rodando com usuário técnico próprio, com a tela principal em casos (não em linhas) e exceção com validade, com um teste que pega e um que não pega por regra, e com o que guarda escrito para a LGPD.

## Sprints

| Sprint | Nome | Início | Semanas |
|---|---|---|---|
| S1 | O Raio-X no ar | 10/11/2026 | 2 |
| S2 | O produto pronto para entrar num cliente | 24/11/2026 | 1 |
| S3 | Privacidade, onda 1 | 01/12/2026 | 1 |
| S4 | Regras e Inventário, onda 1 | 08/12/2026 | 1 |
| S5 | Ocorrências, Pendências e o Painel, onda 1 | 15/12/2026 | 1 |
| S6 | A oferta e o ensaio | 22/12/2026 | 1 |
| S7 | O piloto | 05/01/2027 | 4 |

As sprints foram regravadas em 25/11/2026 com o mapa 7.0 (os sete apps do catálogo e a onda 1).

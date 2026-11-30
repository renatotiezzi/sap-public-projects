---
id: A010
titulo: Mudanças: tudo o que sobe, cruzado com o chamado do ITSM por MCP
grupo: Mudanças
responsavel: Renato Tiezzi
sprint: 
andamento: 20/11/2026 · desenhado; é o primeiro módulo depois do piloto
dev: 
qas: 
prd: 
testes: []
---
# A010 — Mudanças: tudo o que sobe, cruzado com o chamado do ITSM por MCP

## O que é

A governança real das mudanças ([a decisão de 20/11/2026](../../docs/decisoes/2026-11-20-toda-mudanca-que-sobe-e-cruzada-com-o-chamado-do-itsm-por-mc.md)): para cada objeto de cada ordem de transporte, e para cada iFlow implantado, o produto responde quem pediu, por quê, quem fez, quem testou, quem aprovou e quem pôs em produção. Vale igual para sustentação (AMS) e para projeto. Vem das frentes 4 e 11 do [plano macro](../../docs/PLANO_MACRO_DE_FRENTES.md).

### Os dois lados que hoje ninguém cruza

| Lado | O que tem | De onde o produto lê |
|---|---|---|
| A ferramenta de chamados (ITSM) | O pedido: o incidente ou a melhoria (AMS), o GAP ou a história (projeto); quem pediu, quem aprovou, o estado, o teste | Pelo servidor MCP da ferramenta (Jira, ServiceNow, Azure DevOps) quando ela oferece um; pela API dela quando não |
| O SAP | O que mudou de verdade: a ordem (E070), os objetos (E071), quem criou, quem liberou, quem importou e quando (TPALOG); o iFlow e quem implantou (o log de auditoria do CPI) | Tabelas standard e a API do CPI |

A ligação é o número do chamado na ordem de transporte (no texto ou num atributo da ordem), por convenção do cliente.

### O que o cruzamento confere, por ordem

- a ordem tem chamado, e o chamado existe;
- o chamado estava aprovado **antes** de a ordem ir para produção;
- quem pediu, quem desenvolveu e quem aprovou não são a mesma pessoa;
- o chamado tem a prova do teste (o estado, o anexo ou o caso de teste ligado);
- os objetos da ordem batem com o escopo do chamado (o módulo, o pacote); objeto de fora é achado;
- a ordem passou por QAS antes de PRD;
- a mudança de emergência foi regularizada com chamado em até N dias;
- o objeto foi criado ou alterado por um agente de IA: qual agente (a Central de Agentes) e em qual chamado.

### AMS e projeto, a mesma engrenagem

- **AMS:** o incidente ou a melhoria, a correção, a ordem, o teste, a aprovação e a produção. A visão é por chamado e por semana.
- **Projeto:** o GAP ou a história, o desenvolvimento, as ordens da entrega, o teste integrado, a aprovação e a produção. A visão é por entrega (release) e por GAP: o que foi pedido, o que subiu e o que subiu sem ter sido pedido.

### Os três modos, que o cliente escolhe

1. **Ver:** o relatório do que subiu, com e sem chamado. É por onde começa.
2. **Avisar:** o e-mail ao gestor quando uma ordem é liberada sem chamado válido.
3. **Travar:** a ordem só é liberada com chamado aprovado (a verificação standard na liberação da ordem, o BAdI `CTS_REQUEST_CHECK`). [A ESCLARECER: conferir no S/4 de teste que esse BAdI segura a liberação como esperado.]

### O que fica para depois

- Escrever de volta no chamado (a ordem, os objetos e a data da produção): só com o cliente pedindo.
- O impacto antes de subir (onde os objetos são usados, que outras ordens mexem neles).

## Como está

- **20/11/2026:** desenhado, com a decisão gravada. É o primeiro módulo depois do piloto; a ordem entre A009, A011 e A012 se decide com o que o piloto pedir.
- **Depende do cliente do piloto:** qual ferramenta de chamados ele usa e se ela tem servidor MCP; a convenção do número do chamado na ordem.

## Quando

Desde 25/11/2026 fica para depois do piloto, sem sprint ([a lista de depois do mapa](../../docs/ROADMAP.md)).

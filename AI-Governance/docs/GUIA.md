# Guia do projeto — RIEVO — AI Governance for SAP

Criado em 10/11/2026. A fonte da visão, das decisões e do que depende de alguém. O status de cada entrega mora no [plano](PLANO.md) e no [status](STATUS.md).

## O que estamos fazendo

O **AI Governance**: um cockpit com módulos que roda dentro do S/4 do cliente e dá **visibilidade e governança ativa** do ambiente SAP dele, para protegê-lo de ataques e de vazamento. A RIEVO é só o ambiente de teste; a empresa dona do produto está por definir ([revisão 3](revisao-fable/revisao-3-produto-e-roadmap-2026-11-20.md)).

O coração do produto é a IA: **quem usa agentes e MCP no SAP do cliente, e se usa dentro das regras que o cliente definiu.** Em volta, a higiene do ambiente.

Os módulos de hoje estão no [cockpit](COCKPIT.md) e a ordem no [plano](PLANO.md). A tabela abaixo é a de 10/11/2026 e fica como histórico: a Ronda virou o Check-up, as Regras e o Portão viraram a Central de Agentes.

| Módulo | O que mostra |
|---|---|
| Raio-X | Quem já usa IA no SAP hoje, por pessoa, canal, ferramenta provável e nível de evidência. Só leitura; é a porta de entrada da venda |
| Ronda | A higiene: instâncias e subaccounts sem uso, integrações de teste mortas (iFlows sem mensagem), usuários errados, jobs agendados por usuário de diálogo, usuário de integração usado de notebook |
| Regras | O app Fiori em que o cliente escreve todas as regras e marca quem é proibido por MCP; dali elas vão ao Portão, ao MCP (pela extensão) e aos jobs. Mostra quem as cumpre, quem as viola e quem nem as aceitou |
| Portão | O hook na entrada (o `sap-agent-guard`): por padrão deixa passar e, em minutos (no máximo uma hora), identifica, alerta e manda o e-mail; barra só quem o dono marcou como proibido por MCP e a ação suspeita ([a decisão](decisoes/README.md)). A aprovação vinculada ao digest fica para o que o cliente quiser exigir |
| Custódia | Para onde foi o dado lido pelo agente, e onde a rastreabilidade termina |

## Por que

O cliente está cego em quatro pontos: (1) quem usa IA nos sistemas dele, (2) o que a IA fez no DEV, (3) para onde foram os dados, (4) se o entregue bate com o pedido. Descobre no teste integrado ou no UAT, meses depois. O SAP já registra quase tudo (ICM, SM20, STAD, E070/E071, TADIR, VRSD, SCU3, os jobs, os usuários); falta ler esses registros com essa pergunta e cruzá-los.

O MCP é forte, mas nada nele diz que **quem manda é o dono do dado**. As políticas de MCP que existem nos harnesses (Claude Code, Copilot) são do dono do notebook; na consultoria, o notebook é da consultoria, não do cliente. Essa é a lacuna que o projeto ocupa.

## Como funciona

O desenho-alvo é **o crivo em quatro anéis** (o Portão, a porta fechada, o registro nativo de cada sistema e a Ronda), com as regras do cliente mandando nos quatro: está na [arquitetura](ARQUITETURA.md), e a pesquisa que o sustenta, com as fontes, no [estudo do crivo](ESTUDO_DO_CRIVO.md).

### A extensão MCP: primeiro, perguntar o que o cliente permite

Hoje a primeira pergunta do MCP é "o que você sabe fazer" (as capacidades). A proposta é que seja "o que você me permite fazer":

0. **Decisão de 10/11/2026:** o agente que vem buscar algo no ambiente não leva nada do que pediu na primeira vez: leva o protocolo de como o cliente funciona, as regras. É assim que o produto conversa com um agente que nunca combinou nada com ele ([a decisão](decisoes/README.md)).
1. No `initialize`, o lado do cliente (o servidor ou o gateway na frente do SAP) apresenta a carta de regras, legível por máquina: só QAS e nunca PRD, CPF nunca sai, só conta corporativa de IA, que provedores, retenção da transcrição, aprovação humana para escrita.
2. O harness aceita, assinado: este agente, desta conta, aceita a versão N destas regras. Sem aceitar, sem dado.
3. As regras se dividem em duas: as que o gateway cobra sozinho (ambiente, operação, campos, volume, aprovação), que são trava de verdade, e as que só o harness cumpre (conta, retenção, provedor, cópia para outra ferramenta), em que o aceite assinado faz da violação uma prova.
4. O harness carrega as regras como permissão (bloqueia antes de chamar), não como prompt, e informa em cada chamada a versão que está seguindo.
5. O monitor confere: quem chegou sem aceitar, quem aceitou e violou, a versão em vigor por sessão.

Precedente fora do MCP: as políticas de uso dos data spaces (IDS, Gaia-X) em ODRL (W3C), em que o conector que recebe se compromete a cumpri-las. O Speed Up pode ser o primeiro harness que obedece.

A extensão nasce dentro do projeto (o rascunho em `docs/`, a implementação no `sap-agent-guard` e no Speed Up) e só é publicada depois do primeiro piloto: discussão aberta no repositório do `modelcontextprotocol`, depois a SEP com um patrocinador, e em paralelo o AuthZEN (OpenID) e, se valer, um draft individual na IETF. [A ESCLARECER: a regra exata da SEP hoje (patrocinador, modelo) no guia de contribuição do MCP.] [A ESCLARECER: se algo será patenteado, isso vem antes de qualquer publicação.]

### O que já existe: o `sap-agent-guard`

Um gateway (PEP) entre os agentes e o SAP: autentica o token (`sub` = usuário, `act.sub` = agente), normaliza os argumentos, calcula o digest da operação, consulta o SAP, pergunta à política (interface AuthZEN), exige a aprovação assinada (JWS Ed25519, quatro olhos), aplica as obrigações (redação, limite de registros) e grava uma auditoria encadeada por hash. O motor comportamental trava usuário de diálogo que usa API com cara de agente e pede step-up no celular. Detalhes no [README dele](../tecnico/sap-agent-guard/README.md).

### Como o produto chega ao cliente

Dentro do S/4 do cliente (decisão de 13/11/2026): objetos ABAP instalados por ordem de transporte, apps Fiori no launchpad dele e licença por instalação. O que o SAP protege e não protege contra cópia está em [o produto no SAP](RAIOX_PRODUTO_NO_SAP.md).

### Os limites honestos (nunca prometer além disto)

- Não dá para distinguir humano de agente com a mesma credencial: inverter o ônus (rota controlada e credencial de agente separada).
- A rastreabilidade vai até o último elo que coopera; dentro do provedor de IA é caixa-preta para todos. O IP de saída não é o local do processamento.
- Rastreador que reporta de dentro da máquina de outro é malware. O que existe e é legal: marca passiva (canary), chave que caduca, custódia.
- Hack-back é crime mesmo para a vítima (Lei 12.737). O caminho: cortar na origem, preservar a prova assinada, entregar à polícia ou ao CERT.
- Blockchain não rastreia dado; serve só para a prova não ser adulterada. Para custódia basta a cadeia de hash assinada; SCITT como log de transparência.
- Quem replica o tráfego inteiro do Fiori em ritmo humano escapa do motor comportamental; ele é parado pelas outras camadas (API só com token de escopo, DLP, menor privilégio).

### O estado da arte (nov/2026): reusar, não reinventar

- MCP 2026-07-28: o framework de extensões, o MRTR (`input_required`), os headers `Mcp-Method`.
- Enterprise-Managed Authorization (ID-JAG), estável; OAuth Token Exchange (RFC 8693) com `act`.
- AuthZEN 1.0 (final, jan/2026) e o binding COAZ-MCP (draft, fev/2026).
- MCPS (assinatura de mensagens MCP) e SCITT para agentes, drafts.
- ODRL, Usage Control (IDS), Verifiable Credentials 2.0, Open Finance Brasil.
- Do lado da SAP: o MCP Gateway no Integration Suite e o SAP AI Agent Hub (registro e governança de agentes). Da higiene SAP tradicional: SecurityBridge, Pathlock, Onapsis. A diferença deste projeto: as regras do cliente para a IA, cobradas e cruzadas com o que o SAP registra, e a aprovação vinculada à operação.

## A ordem do trabalho

Mora no [plano](PLANO.md), regravado em 20/11/2026 pela [revisão 3](revisao-fable/revisao-3-produto-e-roadmap-2026-11-20.md): a fundação, o Raio-X utilizável e a Central de Agentes; depois o Cockpit e o Check-up; o piloto; e só então os outros módulos.

## O que já fizemos

- 07/11/2026: o parecer, a proposta de custódia e o `sap-agent-guard` (no zip `mcp-custodia`).
- 10/11/2026: o estudo do material, a escolha do nome e a criação desta pasta.
- 13 a 18/11/2026: o Raio-X no S/4 de teste, com o app Fiori, a coleta de hora em hora e a licença.
- 19/11/2026: o nome AI Governance, o repositório próprio, o plano macro das frentes e o desenho do cockpit.
- 20/11/2026: a revisão 3, o plano regravado e o começo da Central de Agentes.

## O que cadastramos

No S/4 de teste: os objetos do Raio-X ([a lista](RAIOX_OBJETOS_NO_S4.md)), o pacote `ZRIEVO_RAIOX`, a ordem `S4HK914263`, o catálogo e o papel do tile, e a licença do laboratório.

## Decisões

Cada decisão tem o seu arquivo em [decisões](decisoes/README.md).

## Depende de alguém

- [A ESCLARECER: a busca de colisão da marca no INPI, classes 9 e 42, antes de investir na marca.]
- Para qualquer piloto: a autorização por escrito do cliente.

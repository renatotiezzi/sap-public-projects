# O plano: a ordem de construção recomendada

Versão 1.0 · 11/11/2026

A ordem de construção que a revisão 2 recomenda, com o primeiro protótipo que prova o coração e o que muda nos itens A001 a A007. É uma proposta: o `docs/PLANO.md` e os itens em `plano/itens/` não foram alterados.

As estimativas estão em horas de trabalho da IA com o Renato acompanhando, e são da revisão: nada foi medido.

## 1. O princípio

O plano de hoje deixa o coração (A004) para a terceira sprint e começa por uma peça (o adaptador OData com usuário técnico) que a própria revisão 1 mandou trocar. Proponho o contrário:

1. **Provar o coração em casa, primeiro**, com o SAP simulado: é o que responde à dúvida do Renato, e não depende de cliente, de SAP real nem de licença.
2. **O Raio-X em paralelo**, porque é o que se vende sem ninguém adotar nada, e porque sem a lista das portas o "sempre" não tem base.
3. **O SAP real só depois**, já com a pessoa propagada, não com chave técnica.
4. **O app no Work Zone por último**: antes do piloto, um painel simples basta.

## 2. O primeiro protótipo: o coração em casa

**O que ele prova, com um host que obedece (o Speed Up) e um que não conhece a extensão (o Claude Code):**

| # | A cena | O que tem de acontecer |
|---|---|---|
| 1 | O agente pede um dado pela primeira vez | Recebe o protocolo do cliente, não o dado |
| 2 | A pessoa abre a página, entra e aceita | O Portão assina o recibo |
| 3 | O agente pede de novo | Recebe o dado, no nível mínimo, com rótulo |
| 4 | O Speed Up declara a extensão e manda o atestado | O nível sobe |
| 5 | Um host sem a extensão, no modo estrito | Só vê as ferramentas do protocolo; o pedido de dado dá o erro padrão |
| 6 | A regra vira a versão seguinte | O próximo pedido volta com o pedido de novo aceite |
| 7 | O agente lê um por um para passar do limite | O orçamento acumulado barra |
| 8 | O código de custódia volta pela conta de IA (simulada) | O nível sobe para "confirmado" |
| 9 | O código não volta | O nível fica no mínimo, e sai o alerta "entregue e não confirmado" |
| 10 | O dono marca a pessoa como proibida | O próximo pedido é barrado |

**O que entra** (os blocos A e parte do B e do C de [CODIGO.md](CODIGO.md)):

| Passo | O quê | Horas |
|---|---|---|
| P1 | O servidor MCP por HTTP, sem estado, com token no cabeçalho | 6 |
| P2 | O documento do protocolo gerado da política, com versão e digest; as três ferramentas do protocolo | 5 |
| P3 | O aceite: a página, o registro, o recibo assinado (a partir do serviço de aprovação) | 6 |
| P4 | O portão do aceite no `Gateway.call()` e a lista de ferramentas pela autorização | 4 |
| P5 | A extensão: a capacidade, o modo estrito, o atestado do host | 6 |
| P6 | A conferência de versão em cada chamada; mudança material e editorial | 3 |
| P7 | O orçamento acumulado; a correção do `top`; token sem identidade de agente não lê | 5 |
| P8 | O rótulo, o código de custódia, o receptor e o simulador do gancho; os níveis | 8 |
| P9 | A lista de proibidos | 2 |
| P10 | A auditoria que sobrevive ao reinício e é assinada | 3 |
| P11 | O Speed Up como o primeiro host que declara a extensão e carrega a regra | 8 |
| P12 | Os 14 testes novos e a demonstração das 10 cenas, gravada como evidência | 6 |
| | **Total** | **62** |

**O que fica de fora do protótipo, de propósito:** SAP real, provedor de identidade real, pseudônimos, app de regras, Work Zone, Ronda.

**O critério de pronto:** as 10 cenas rodam em sequência, com os dois hosts, e a evidência (a saída dos testes e a gravação) fica em `docs/evidencias/`.

**O teste que vem logo depois, se houver a conta:** trocar o simulador do gancho pelo Inference hook de uma organização Claude Enterprise de verdade. É o único jeito de saber se o aperto de mão de custódia funciona como a documentação descreve. [A ESCLARECER: a RIEVO tem, ou contrata, uma organização Claude Enterprise para esse teste?]

## 3. A ordem inteira

| Etapa | O quê | Depende de | Horas |
|---|---|---|---|
| **1** | O protótipo do coração (acima) | nada | 62 |
| **1, em paralelo** | O Raio-X, desenho: a lista dos sinais e o que o Speed Up já lê | nada | 8 |
| **2** | O Raio-X, primeira versão, no ambiente da RIEVO: as portas, as chaves, os registros ligados ou não, os agentes da SAP ligados; sai um relatório | etapa 1 em paralelo | 30 |
| **3** | As rédeas que faltam: pseudônimos, texto livre retido, classes nos níveis de dentro | etapa 1 | 16 |
| **4** | O SAP real, só leitura, com a pessoa propagada, num sistema da RIEVO ou de teste | um sistema; etapa 1 | 24, mais a configuração do sistema |
| **5** | O teste do gancho de verdade (Claude Enterprise) | a conta | 8 |
| **6** | O modelo de ameaça do próprio produto e um teste de invasão do Portão | etapas 1 e 3 | 16, mais terceiro |
| **7** | O piloto do **Raio-X** num cliente, com a autorização por escrito | etapa 2; o cliente | — |
| **8** | A Ronda: os jobs sobre os registros que o piloto achou ligados, com a demora medida | etapa 7 | 40 |
| **9** | O piloto do **Portão** no QAS do mesmo cliente | etapas 4, 6 e 7 | — |
| **10** | O painel do monitor e, depois, o tile no Work Zone | etapa 9 | 40 |
| **11** | A publicação da extensão: a discussão no grupo de Interceptors, depois a SEP | duas implementações (Speed Up e outra) | — |

## 4. O que muda em cada item

| Item | Hoje | A proposta |
|---|---|---|
| **A001** O Portão com a suíte rodando | "Falta o adaptador OData V2 contra um SAP real"; com ele, o DEV se marca | **Trocar a meta.** O DEV se marca com os defeitos corrigidos (o `top`, a auditoria no reinício, o `/dev/token`) e o servidor por HTTP. O adaptador OData sai daqui e vai para um item novo, já com a pessoa propagada |
| **A002** O Raio-X | As instâncias, as integrações mortas, os usuários, os jobs | **Manter e ampliar**: as portas de máquina (chaves de serviço, destinos, usuários de comunicação), os agentes da SAP ligados (Joule, AI Core, servidores MCP do Integration Suite), o scripting do SAP GUI, e se cada registro está ligado, em arquivo ou em tabela. **Subir de prioridade**: começa junto com o protótipo |
| **A003** A Ronda | "token com `act`, usuário de diálogo com padrão de API, chamadas em rajada" | **Tirar "token com `act`"** (o SAP não registra). **Acrescentar** o grau de confiança em cada achado e a medição da demora de cada registro antes de prometer prazo. **Descer na ordem**: depois do piloto do Raio-X |
| **A004** A extensão MCP | "no `initialize`, o servidor entrega a política… o host a segue como regra" | **Reescrever e dividir.** A004 vira "o protocolo primeiro e o aceite" (o que funciona com qualquer host), e sobe para a primeira etapa. A extensão (o host que obedece) vira item próprio |
| **A005** O app no Work Zone | Sprint 3, junto com a extensão | **Adiar** para depois do piloto. Antes disso, o relatório do Raio-X e um painel simples |
| **A006** O piloto | "o Raio-X e a Ronda ligados" | **Dividir em dois pilotos**: o do Raio-X (só leitura, vende sozinho) e o do Portão no QAS. Antes de qualquer um: a autorização por escrito e o relatório de impacto à proteção de dados |
| **A007** A marca e a oferta | A busca no INPI, a página, a proposta | **Acrescentar** as frases honestas de [O_CORACAO.md](O_CORACAO.md) e de [CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md), e a oferta em degraus de [MELHORIAS.md](MELHORIAS.md) |

Os itens novos que a proposta pede (os números são sugestão; o próximo livre é o A008):

| Item | O quê |
|---|---|
| A008 | A extensão "o protocolo do cliente": a capacidade, o atestado, o modo estrito; o Speed Up como primeiro host |
| A009 | A custódia confirmada: o rótulo, o código, o receptor, a conciliação; o teste com o gancho de verdade |
| A010 | O mínimo: as classes, os pseudônimos, o orçamento acumulado, os níveis |
| A011 | O SAP real com a pessoa propagada |
| A012 | A segurança do próprio produto: o modelo de ameaça, a auditoria ancorada, o teste de invasão |

## 5. As sprints, refeitas

| Sprint | Hoje | Proposta |
|---|---|---|
| S1 | Fundação: A001 e A007 | **O coração em casa**: A001 corrigido, A004 (protocolo e aceite), A008 (extensão), A009 com o simulador; e o desenho do A002 |
| S2 | Raio-X e Ronda | **O Raio-X e o mínimo**: A002, A010 |
| S3 | A extensão e o app | **O SAP real e a segurança**: A011, A012, A009 com o gancho de verdade |
| S4 | O piloto | **O piloto do Raio-X**: A006 primeira parte; A007 |
| depois | — | A Ronda (A003), o piloto do Portão, o monitor (A005), a publicação |

[A ESCLARECER: as datas. A S4 de hoje começa em 22/12; um piloto em cliente na semana do Natal é improvável. A proposta não põe datas: o Renato decide.]

## 6. O que não fazer agora

- O adaptador OData com usuário técnico "só para marcar o DEV".
- A regra em Cedar e o app Fiori das regras.
- A custódia por salto como padrão a publicar.
- A SEP antes de duas implementações que conversem.
- A Ronda prometendo 15 minutos antes de medir.
- O tile no Work Zone antes do piloto.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A ordem de construção da revisão 2: o protótipo do coração em 12 passos e 10 cenas, as 11 etapas, o que muda em A001 a A007 e os cinco itens novos |

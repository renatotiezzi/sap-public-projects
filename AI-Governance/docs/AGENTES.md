# Os agentes do AI Governance: onde entra agente, onde fica job, e por quê

Entregável: A013

Versão 2.2 · 24/11/2026

Os agentes de IA que o próprio produto vai ter, área por área. "Agente" aqui é o nosso; a IA do cliente, que a Central governa, está no [roadmap](ROADMAP.md). A SAP ou um concorrente já ter algo parecido não tira um agente da lista ([a decisão](decisoes/2026-11-24-a-sap-ou-um-concorrente-ja-fazer-nao-tira-um-agente-da-lista.md)). A matriz foi aprovada em 24/11/2026, com a construção já e cada relatório no monitor ([a decisão](decisoes/2026-11-24-os-seis-agentes-aprovados-construidos-agora-e-com-os-relator.md)), e tudo pronto em 2026 ([a decisão](decisoes/2026-11-24-tudo-pronto-em-2026-nada-para-fevereiro-de-2027.md)). Como cada agente roda está na seção 6.

## 1. A regra, em três frases

1. **O job acha.** Uma regra fixa varre o SAP e aponta o problema: sempre igual, rápida, refazível na frente do auditor.
2. **O agente investiga e prepara.** Depois que o job achou, o agente segue o caminho que cada caso pede (abre o dossiê, compara, procura uma alternativa) e entrega o parecer ou a correção pronta.
3. **A pessoa decide.** Nenhum agente fecha caso, aprova, grava ou leva nada para a produção.

**Quando é agente e não job:** quando não dá para escrever os passos antes, porque cada caso pede um caminho diferente; quando é preciso ler texto, código ou muitas fontes juntas; quando o resultado é uma sugestão. **Quando fica job:** quando a resposta tem de ser sempre a mesma, quando precisa sair em milissegundos, ou quando ela é o próprio controle ou a prova.

É o que o mercado inteiro recomenda (Anthropic, OpenAI, Google, Microsoft) e o que a SAP faz no Joule: a skill é o passo fixo; o agente escolhe as skills que chama.

## 2. A matriz, área por área

| Área | O job (acha, sempre igual) | O agente | O que o agente faz que o job não consegue | Quando |
|---|---|---|---|---|
| A IA no SAP (Raio-X) | As 19 regras: SQL livre pelo ADT, `RFC_READ_TABLE`, OData sensível, IP novo... | **Investigador** | Pega o caso e decide o caminho: o IP é de nuvem? o agente está cadastrado? houve transporte? já fez isso antes? Escreve "IA ou pessoa, normal ou estranho, por quê, o que fazer" | Semana de 24/11 |
| A porta e os guardrails | As 10 conferências e os guardrails (tabela, campo, CPF, limite por dia, só DEV/QAS) | **Atacante de prova** | Tenta dar a volta nos controles no DEV e no QAS, variando o ataque como uma IA faria, e mostra o que foi pego e o que passou | Semana de 01/12 |
| A prova | O relatório do que cada IA fez | Nenhum | — (a prova tem de ser igual toda vez: é job) | Semana de 01/12 |
| A IA que grava | A aprovação presa à operação exata | Nenhum | — (aprovar é da pessoa; conferir a operação é regra) | Semana de 15/12 |
| Usuários e acessos | Superpoderes (`SAP_ALL`), conflitos de função (cria fornecedor e paga), acesso sem uso em 90 dias, fantasmas | **Revisor de acessos** | Para cada usuário apontado, olha o que ele usou de fato e acha a troca: qual papel tirar, qual papel menor cobre o trabalho dele sem o conflito. Escreve o pedido pronto, com a prova do uso | Semana de 08/12 |
| Mudanças e transporte | Ordem sem chamado, chamado não aprovado, quem fez é quem aprovou, não passou no QAS, criada por IA | **Revisor de mudança** | Lê o chamado (texto do Jira ou ServiceNow) e o que a ordem mexe, e responde: a mudança é o que o chamado pediu? o que mais ela toca? qual o risco? Parecer antes da liberação | Semana de 08/12 |
| Código Z | Os padrões perigosos: SQL montado com o que o usuário digita, `sy-uname = 'FULANO'`, senha no código, comando do sistema | **Revisor de código** | Segue o dado pelos includes e chamadas para dizer se o achado é explorável de verdade, e escreve a correção pronta para uma pessoa aprovar | Semana de 15/12 |
| Integrações | Certificado que vence, senha em destino, integração morta, job com usuário de pessoa | Nenhum | — (são todos fatos de uma tabela) | Semana de 15/12 |
| Configuração (Check-up) | Parâmetros de senha, gateway, serviços abertos, notas de segurança | Nenhum | — (comparar parâmetro com o recomendado é regra) | Semana de 22/12 |
| Fraude | A conta do fornecedor trocada e o pagamento logo depois; nota paga duas vezes | O **Investigador** | O mesmo agente do Raio-X investiga o caso de fraude: quem trocou, de onde, se o fornecedor existe | Semana de 22/12 |
| Licenças | A licença cara de quem só consulta; documentos criados por IA e robô | Nenhum | — (classificar o usuário pelo uso é regra) | Semana de 22/12 |
| Dados e LGPD | Os campos que o SAP já marca como pessoais (CPF, nome, endereço) | **Mapeador de dado pessoal** | Nas tabelas Z e nos campos de texto livre, que nenhuma regra conhece: lê o nome, a descrição e uma amostra, e diz onde há dado pessoal e de que tipo | Semana de 22/12 |

**No total: 6 agentes, para 7 das 12 áreas.** As outras 5 são só job, porque nelas a resposta é um fato que uma regra lê.

## 3. Os seis agentes, com um exemplo cada

**1. Investigador**
- **O exemplo:** o Raio-X acusa "o usuário do Carlos leu 1.500 linhas de clientes às 23h, de um IP novo". O Investigador abre o dossiê, vê que o IP é de nuvem, que o Carlos nunca fez isso, que não há agente cadastrado com esse usuário e que o padrão é de IA. Escreve: "IA por fora da porta; recomendo perguntar ao Carlos e cadastrar a ferramenta na Central".
- **Por que agente:** cada caso pede um caminho diferente. Escrever uma regra para cada combinação não fecha.
- **O valor:** o gestor recebe o caso já investigado, não uma lista para estudar. Sem ele, o Raio-X vira um relatório que ninguém lê.

**2. Atacante de prova**
- **O exemplo:** no QAS do cliente, com o usuário de teste, ele tenta ler a USR02 pela porta, depois por `RFC_READ_TABLE`, depois por um OData, depois troca a ordem dos passos. No fim: "7 tentativas, 7 pegas, a mais lenta em 1 hora".
- **Por que agente:** a lista fixa de ataques é job e fica como base. O agente inventa variações que a lista não tem, e é isso que acha o buraco antes de um atacante de verdade.
- **O valor:** responde à pergunta do auditor, "como sei que o controle funciona?", com prova e não com "confie em nós".

**3. Revisor de acessos**
- **O exemplo:** o job aponta que a Ana cria fornecedor e também paga. O Revisor vê, nos últimos 90 dias, que ela pagou 340 vezes e criou fornecedor 2 vezes, ambas no mesmo dia. Propõe: tirar o papel de cadastro de fornecedor e passar as 2 criações para o time de cadastro. O pedido sai pronto, com a prova.
- **Por que agente:** achar a troca certa é uma busca entre papéis, transações e o uso real de cada pessoa. Cada usuário dá um caminho diferente.
- **O valor:** a revisão de acesso, que hoje leva semanas de planilha, vira uma lista de pedidos prontos para aprovar. É o que a SAP vende no GRC, por uma fração do preço.

**4. Revisor de mudança**
- **O exemplo:** o chamado diz "ajustar o desconto do cliente X". A ordem mexe no cálculo de preço de todos os clientes e numa tabela de fornecedor, e foi escrita por uma IA. O Revisor escreve: "a mudança é maior que o chamado; toca fornecedor, que o chamado não cita; sem teste anexado".
- **Por que agente:** comparar o texto do chamado com o que o código faz é leitura e julgamento. A regra só sabe se o chamado existe.
- **O valor:** quem aprova a liberação entende o que está aprovando.

**5. Revisor de código**
- **O exemplo:** o job acha um SQL montado com uma variável. O Revisor segue a variável e vê que ela vem de um campo da tela, sem checagem: é explorável. Escreve a correção com o parâmetro e o teste.
- **Por que agente:** saber se o dado vem do usuário exige seguir o código por vários includes e chamadas, e esse caminho muda em cada programa.
- **O valor:** o time recebe só o achado que importa, já com a correção, em vez de centenas de alertas.

**6. Mapeador de dado pessoal**
- **O exemplo:** a tabela `ZSD_OBS` tem o campo `TEXTO`. O Mapeador lê uma amostra e acha "cliente pediu para ligar no 11 9..., CPF ...". Marca o campo: telefone e CPF em texto livre.
- **Por que agente:** nenhuma regra conhece as tabelas Z de cada cliente. É preciso ler o nome, a descrição e o conteúdo, e decidir.
- **O valor:** o mapa de onde está o dado pessoal, que a LGPD pede, e que alimenta os guardrails da porta.

## 4. O que não vira agente, e por quê

| Candidato | Por que não |
|---|---|
| A prova, o aviso, as conferências da porta, os guardrails | São o controle. Têm de dar sempre o mesmo resultado, e alguns em milissegundos |
| Pergunte (perguntar em português sobre o SAP) | Quem faz a pergunta é a IA do cliente (Claude, Copilot, Joule), pela nossa porta. O produto entrega a ferramenta "consultar achados" na Central, não um agente nosso |
| Guarda contra injeção (uma IA lendo cada resposta do SAP) | Deixaria cada chamada lenta e daria resultados diferentes a cada vez. A regra é tratar o texto do SAP como dado |
| Integrações, Check-up, Licenças | A resposta é um fato numa tabela. Uma regra lê |

## 5. As regras de todo agente nosso

- **Entra pela mesma porta da Central**, com cadastro, perfil, validade e registro, como qualquer IA do cliente. O produto se governa com a própria porta.
- **Nunca decide nem aprova.** Sugere, escreve, ataca no ambiente de teste. A decisão é de uma pessoa ou de um job.
- **O texto do SAP é dado, nunca instrução.**
- **Sem canal de saída:** o resultado fica no SAP do cliente.
- **Limite de passos e de custo** por execução, e cada execução registrada.
- **Cada agente tem uma métrica de valor** (por exemplo, o gestor concordar com 80% dos pareceres do Investigador no piloto) e sai do produto se não a bater.

## 6. Como roda: gatilho, agenda e botão, e tudo no monitor

**A resposta curta: as três coisas.** O agente que investiga um caso roda **por gatilho**, quando o job acha algo novo. O que faz uma revisão periódica roda **por agenda**. E todos têm **o botão** no monitor, para a pessoa pedir na hora.

| Agente | Gatilho (quando acontece algo) | Agenda (de tempos em tempos) | O relatório que entrega no monitor |
|---|---|---|---|
| Investigador | O Raio-X abriu um caso novo de gravidade alta ou crítica (na coleta de hora em hora); um caso de fraude novo | — | O parecer ao lado do caso: IA ou pessoa, normal ou estranho, por quê, o que fazer, cada fato com a linha de onde veio |
| Atacante de prova | Mudou uma regra do Raio-X, um perfil ou um guardrail da Central (mudou o controle, testa de novo) | Uma vez por semana, na janela marcada com o cliente, só no DEV ou no QAS | A rodada: cada tentativa, se foi pega, por qual regra, em quanto tempo, e o que passou |
| Revisor de acessos | O job de Acessos achou um conflito ou um superpoder novo | A revisão completa, a cada trimestre (a revisão de acesso que o auditor pede) | Por usuário: o que ele pode, o que usou, o papel a tirar, o papel menor, o pedido pronto |
| Revisor de mudança | Uma ordem foi liberada ou marcada para a produção | — | Por ordem: faz o que o chamado pediu? o que mais toca? o risco, antes da liberação |
| Revisor de código | Um objeto Z foi ativado ou entrou numa ordem | Uma varredura do código antigo por semana, aos poucos | Por achado: explorável ou não, por quê, a correção |
| Mapeador de dado pessoal | Uma tabela Z nova foi criada | Uma vez por mês, o mapa inteiro | O mapa: tabela, campo, que dado pessoal, a amostra que provou (mascarada) |

**Por que o gatilho não chama a IA na hora:** o job que acha (o Raio-X, as conferências) não pode ficar lento nem parar porque a IA demorou ou caiu. Então o job só põe o pedido numa **fila**, e o **motor dos agentes** (um job de 5 em 5 minutos) tira da fila e roda o agente. Se a IA cair, o pedido espera; o controle segue.

**As peças no SAP** (pacote `ZAIG`, A013):

| Peça | O que guarda ou faz |
|---|---|
| `ZAIG_AG_CAD` | O cadastro de cada agente: ligado ou não, a agenda, o limite de passos e de custo por dia, a IA que usa |
| `ZAIG_AG_FILA` | Os pedidos: qual agente, sobre o quê (o caso, a ordem, o usuário), quem pediu (o gatilho, a agenda ou a pessoa) |
| `ZAIG_AG_EXEC` | Cada execução: início, fim, passos, custo, se terminou bem |
| `ZAIG_AG_PASSO` | Cada ferramenta que o agente chamou e o que leu: o auditor refaz o caminho |
| `ZAIG_AG_RELAT` | O relatório: o veredito, o texto, os fatos com a origem, a recomendação, e o "concordo/discordo" da pessoa |
| O motor (`ZAIG_AG_MOTOR`, job de 5 minutos) | Lê a fila, monta a conversa, chama a IA, executa as ferramentas pela porta da Central, grava os passos e o relatório |

**No monitor** (o app do produto no launchpad):
- **A aba Agentes:** cada agente, ligado ou desligado, a fila, a última execução, o custo do mês, quanto o gestor concordou; o botão "rodar agora".
- **A aba Relatórios:** cada relatório entregue, por agente, por data, por veredito.
- **Em cada caso, ordem ou usuário:** o relatório do agente ao lado, com o botão "investigar" (pede de novo) e o "concordo/discordo". É esse clique que mede o valor do agente.

**A IA que o motor chama: a Anthropic ou a da SAP, à escolha do cliente** ([a decisão](decisoes/2026-11-24-o-motor-dos-agentes-fala-com-a-anthropic-e-com-a-ia-da-sap.md)). O motor tem um núcleo que não sabe qual IA está do outro lado: o laço do agente, as ferramentas, as travas e o registro. Ele fala com a IA por um adaptador (`ZIF_AIG_IA`), e cada agente, no cadastro, diz qual adaptador usa.

| Adaptador | Para quem | Como chama | O que o cliente precisa |
|---|---|---|---|
| Anthropic | Quem tem conta na Anthropic (o teste da RIEVO, com a conta do Renato) | A API de mensagens da Anthropic, com as ferramentas, por um destino SM59 | A conta, a chave guardada pelo próprio cliente no SAP, o certificado na STRUST |
| SAP (Generative AI Hub) | Quem tem BTP com o SAP AI Core | O serviço de orquestração do AI Core, com as ferramentas, por um destino SM59 com OAuth | O AI Core no plano extended (pago; há trial de 30 dias), o destino e o cliente OAuth |

- **O que a SAP oferece:** o Generative AI Hub dá acesso ao Claude (pela AWS), ao GPT, ao Gemini, ao Mistral e a outros, com o mascaramento de dado pessoal e o filtro de conteúdo da própria SAP. O plano gratuito do AI Core não traz o Hub ([SAP](https://developers.sap.com/tutorials/ai-core-genaihub-provisioning.html), [SAP AI SDK](https://sap.github.io/ai-sdk/docs/js/orchestration/chat-completion)).
- **Por que pela chamada direta, e não pelo SDK de ABAP da SAP:** o ABAP AI SDK existe a partir do S/4HANA 2023 (padrão no 2025), mas os tutoriais não mostram o uso de ferramentas, que o agente precisa. A chamada direta controla tudo e roda em qualquer versão. Quando o SDK mostrar as ferramentas no release do cliente, ele vira um terceiro adaptador ([tutorial](https://developers.sap.com/tutorials/abap-islm-orchestration-service-consumption.html)).
- **O mesmo nos dois:** o dado sai do SAP só para a conta do próprio cliente e passa pelos guardrails da Central, porque o nosso agente é um agente cadastrado como qualquer outro.
- **No teste da RIEVO:** começamos pela Anthropic. A chave é cadastrada pelo Renato no SAP, nunca colada na conversa. O adaptador da SAP é testado se houver um BTP com o AI Core extended. [A ESCLARECER: se a RIEVO terá o trial do Generative AI Hub para testar o segundo adaptador.]

## 7. De onde veio

- **Agente ou job:** [Anthropic](https://www.anthropic.com/engineering/building-effective-agents), [OpenAI](https://openai.com/business/guides-and-resources/a-practical-guide-to-building-ai-agents/), [Google](https://docs.cloud.google.com/architecture/choose-design-pattern-agentic-ai-system), [Microsoft](https://learn.microsoft.com/en-us/training/modules/plan-design-ai-agent-solution/3-plan-data-workflow-dependencies), [Gartner](https://www.gartner.com/en/newsroom/press-releases/2025-06-25-gartner-predicts-over-40-percent-of-agentic-ai-projects-will-be-canceled-by-end-of-2027) (mais de 40% dos projetos de agente cancelados até 2027), [OWASP LLM06](https://genai.owasp.org/llmrisk/llm06/), [Willison](https://simonwillison.net/2025/Jun/16/the-lethal-trifecta/) (dado privado, texto de fora e canal de saída juntos).
- **A SAP:** a skill e o agente no [Joule Studio](https://learning.sap.com/courses/introducing-joule-studio-in-sap-build/introducing-joule-agents-in-sap-joule-studio); os agentes de acesso no [Access Governance Assistant](https://www.sap.com/india/use-cases/joule-assistant/access-governance-ai); os do [Cloud ALM](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/joule-agentic.html).
- **O que outros vendem, como referência de escopo e preço:** Pathlock, Saviynt Zuma, Onapsis, SecurityBridge, Xiting Falcora, Panaya. Quase tudo é material do próprio fornecedor.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 24/11/2026 | A primeira matriz: os três níveis, o teste de sete perguntas, 13 candidatos, 2 agentes |
| 2.0 | 24/11/2026 | Refeita área por área: para cada área, o job e o agente; 6 agentes (Investigador, Atacante de prova, Revisor de acessos, Revisor de mudança, Revisor de código, Mapeador de dado pessoal), cada um com um exemplo; a SAP já fazer não tira um agente da lista |
| 2.1 | 24/11/2026 | Aprovada; como roda: o gatilho, a agenda e o botão de cada agente, a fila e o motor, as tabelas `ZAIG_AG_*`, as abas Agentes e Relatórios no monitor, a IA do cliente por destino; as datas de 2026, por semana |
| 2.2 | 24/11/2026 | O motor fala com as duas IAs, por adaptador: a Anthropic e o Generative AI Hub da SAP; o teste começa pela Anthropic |

# Dúvidas: conectar uma IA e conectar um modelo (LLM)

Entregável: A013

As dúvidas do Renato em 25/11/2026, olhando o app IAs e agentes, e as perguntas que o produto ainda não responde. A sessão "Mapa e governança do projeto" responde cada uma, com a decisão ou a pesquisa que faltar, e grava a resposta aqui.

## O que o Renato perguntou

1. Como se conecta uma IA? Na tela não está claro.
2. O agente precisa ser construído aqui? Deveria ser mais intuitivo.
3. "IAs conectadas" tem 8. O que é uma IA conectada? Ele achou que eram os modelos (LLMs), e não são.
4. Em algum lugar deveria se conectar o modelo (LLM). É um para um?
5. Cada Claude Code que ele usa precisa ser criado aqui?
6. Se ele conecta o Speed Up, isso libera a conexão para tudo?
7. A SAP tem modelos de IA? Se tem, conseguimos conectar?

## O que o produto é hoje (para a resposta partir do real)

| Conceito | O que é hoje | Onde está |
|---|---|---|
| **IA conectada** | Um programa de fora (cliente MCP) que entra no SAP pela nossa porta MCP, com um usuário técnico, um dono, uma validade e um acesso. O SAP vê o programa, não o modelo por trás dele | App IAs e agentes, aba "IAs conectadas"; tabela `ZAIG_AGENTE` |
| **As 8 de hoje** | O Claude Code do Renato (`CLAUDE-CODE-TESTE`, usuário `ZAIG_MCP_TST`), cinco IAs de prova do atacante, o Investigador e o Copilot de teste. Seis delas usam o RXTIEZZI | O mesmo |
| **Agente do produto** | A nossa IA, que trabalha para a governança (o Investigador e outros cinco). Ela precisa de um **modelo** para pensar | Aba "Agentes do produto"; `ZAIG_AG_CAD` |
| **O modelo (LLM) dos nossos agentes** | Hoje só a Anthropic direto, com a chave digitada pelo Renato no `ZAIG_AG_CONTA`. A chave ainda não foi digitada, e nenhum agente rodou | Programa `ZAIG_AG_CONTA` |
| **O Speed Up** | É um cliente MCP, mas entra pelo ADT (`/sap/bc/adt`) com o usuário de quem o liga, não pela nossa porta. A porta não o vê, e as regras P não valem para ele | Fora do produto |

## As perguntas a responder

### A. O que é "IA conectada" e quantas entradas criar

1. **A unidade.** Uma entrada é por programa, por pessoa, por equipe ou por finalidade? O Claude Code de 20 desenvolvedores são 20 IAs conectadas ou uma?
2. **O usuário técnico.** Um usuário técnico por IA conectada (a regra P02) ou um por equipe? Como fica o custo de licença SAP de usuário técnico para o cliente?
3. **O nome na tela.** "IAs conectadas" confunde com o modelo. Seria melhor "Programas de IA conectados", "Clientes de IA" ou "Conexões de IA"?

### B. Como conectar, de forma intuitiva

4. **O passo a passo do "Conectar uma IA".** Escolher o tipo (Claude Code, Copilot, Cursor, um robô), o dono e o acesso, e receber o arquivo de configuração MCP pronto para colar no programa. O que falta hoje para isso ser um assistente de 3 passos?
5. **Como o usuário técnico é criado.** O produto cria, ou é o time de segurança do cliente? O produto não mexe em usuário sem OK, por decisão do Renato.

### C. O modelo (LLM) e onde ele entra

6. **O modelo dos nossos agentes.** Só a Anthropic direto, ou também o Generative AI Hub da SAP (SAP AI Core), que oferece Claude, GPT, Mistral e outros por um contrato SAP? Qual primeiro?
7. **A SAP tem modelos?** Sim: o Generative AI Hub no SAP AI Core dá acesso a modelos de vários fornecedores (Anthropic, OpenAI, Mistral, Cohere e outros), com o controle de custo e de dado da SAP. Do ABAP se chama pelo ISLM com o ABAP AI SDK, que este S/4 de teste não tem (S4CORE 108 sem pacote de suporte), ou por HTTP para o AI Core. Para conectar precisamos de uma conta BTP com AI Core (é custo). Vale para o produto? Para o laboratório?
8. **Um para um?** Um modelo para todos os agentes, ou um por agente (o Investigador num modelo forte, a triagem num barato)? A tela "Agentes do produto" deveria ter "o modelo deste agente" com a conta (Anthropic ou SAP AI Core).
9. **O modelo das IAs de fora.** O SAP não vê o modelo do Claude Code de um desenvolvedor. Vale registrar o modelo declarado na IA conectada, para o inventário (como o SAP AI Agent Hub faz)?

### D. O Speed Up e outros MCP que entram pelo ADT

10. **Ligar o Speed Up "libera tudo"?** Hoje sim: ele entra pelo ADT com o usuário de quem o liga, por fora da porta. Ele deveria passar a ser uma IA conectada pela nossa porta? Ou o produto só detecta (a regra F01, pelo Raio-X) e avisa?
11. **O MCP de ADT em geral** (Speed Up e similares). A regra F01 pega quando a IA é cadastrada e o usuário bate. E o MCP de ADT de um usuário qualquer, não cadastrado?

## As respostas

Respondidas em 25/11/2026 pela sessão "Mapa e governança do projeto", a partir da pesquisa [IA & Agentes por dentro](apps/IA_E_AGENTES.md), que tem a fonte de cada afirmação. Cada grupo separa **a pesquisa** (o que é fato ou inferência) da **decisão do Renato** (com a recomendação).

### Primeiro, as três coisas que se confundem

A confusão vem de chamar de "IA" três coisas diferentes. O produto precisa de uma palavra para cada uma:

| A coisa | O que é | Exemplo | Onde mora no produto |
|---|---|---|---|
| **A conexão de IA** | O programa que entra no SAP e faz chamadas: o "braço" | O Claude Code do Renato, o Copilot da equipe de vendas, o Speed Up, um robô | Aba "IAs conectadas" de hoje. O SAP vê o programa e o usuário com que ele entra, **nunca o modelo** |
| **O modelo (LLM)** | O "cérebro" que o programa usa para pensar | Claude Sonnet, GPT, Gemini, Mistral | O modelo das conexões de fora é escolhido **no programa delas**, não no SAP. No produto, só se registra o modelo declarado |
| **O nosso agente** | A IA do próprio produto, que trabalha para a governança | O Investigador, que lê o caso e escreve o parecer | Aba "Agentes do produto". **É aqui que se conecta um modelo**: o agente precisa de um cérebro, e o produto escolhe qual |

Por isso as 8 "IAs conectadas" de hoje não são modelos: são 8 programas (o Claude Code do Renato, cinco IAs de prova do atacante, o Investigador e um Copilot de teste). E o lugar de "conectar o LLM" que falta na tela é o dos **nossos agentes**.

### A. O que é uma conexão de IA e quantas criar

**A pesquisa.**
- O mercado separa a identidade do agente da pessoa que o usa. A Microsoft exige um **patrocinador humano** para cada identidade de agente (Entra Agent ID). A SAP fala em "identidade digital verificável" do agente (FAQ da política de API, Q17) e em permissão que é a **interseção** da pessoa com o agente (Agent Identity no IAS).
- A especificação MCP de junho de 2025 traz o login por OAuth: o programa (Claude Code, Copilot) obtém um token **em nome da pessoa** para o servidor MCP. Com isso, 20 desenvolvedores usam **uma** conexão de IA, e cada chamada carrega quem pediu.
- Sem esse login, a única forma de saber quem pediu é um usuário técnico por pessoa, e isso multiplica usuários. O custo de licença SAP de usuário técnico **não foi pesquisado**. [A ESCLARECER: a regra de licença SAP para usuário do tipo System usado por IA]

**A decisão do Renato.**
1. **A unidade.** Recomendação: **uma conexão por finalidade e equipe** (ex.: "Claude Code da equipe de desenvolvimento"), com o modo **"em nome de quem usa"** (o login OAuth da pessoa) como alvo. Até esse modo existir, uma conexão por pessoa só no laboratório.
2. **O usuário técnico.** Recomendação: no modo de hoje ("usuário técnico próprio"), um usuário por conexão (a regra P02). No modo "em nome de quem usa", nenhum usuário novo: entra a pessoa, que já tem licença.
3. **O nome na tela.** Recomendação: **"Conexões de IA"**. O app IA & Agentes fica com três abas: **Conexões de IA** (os programas que entram), **Nossos agentes** (os do produto) e **Modelos** (os cérebros que os nossos agentes podem usar).

### B. Conectar de forma intuitiva

**A pesquisa.**
- O usuário técnico deve ser **proposto, não criado sozinho**. [A ESCLARECER: mesmo com a aprovação do Basis, o produto disparar a criação do usuário no SAP do cliente é escopo de segurança alto e precisa de decisão explícita do Renato; a alternativa é o produto só gerar o pedido pronto e o Basis criar o usuário na SU01, como faz hoje] Para criar usuário, o produto precisaria dar a si mesmo o poder de criar usuários e papéis, que é o conflito de funções que o GRC aponta. O produto gera o **pedido** (o tipo System, os papéis do acesso escolhido, a validade, o dono, o patrocinador e o motivo), o pedido cai no **My Inbox** do Basis e, ao aprovar, a criação roda **na sessão de quem aprovou**: o log mostra o Basis, não o produto. As funções do SAP para isso existem no S/4 da RIEVO.
- Isso bate com a regra do Renato: o produto não mexe em usuário sem OK.

**O assistente "Conectar uma IA" em 3 passos** (a recomendação):
1. **Que programa e para quê:** escolher o programa numa lista (Claude Code, Copilot, Cursor, Speed Up, robô, outro), a finalidade, o dono e o patrocinador, e o modelo declarado.
2. **O que ele pode:** escolher o acesso por função (ex.: "ler cadastro de material e de cliente no DEV") e o modo de identidade (usuário técnico próprio ou em nome de quem usa).
3. **Pronto para colar:** o produto mostra o arquivo de configuração MCP já preenchido para aquele programa e manda o pedido de usuário ao Basis. A conexão fica "aguardando o usuário" até a aprovação.

**O que falta hoje para isso:** a lista de programas com o modelo de configuração de cada um, o pedido de usuário pelo My Inbox e o modo "em nome de quem usa" (que depende de um servidor de autorização no cliente, [A ESCLARECER: qual usar no on-premise]).

### C. O modelo (LLM) e onde ele entra

**A pesquisa.**
- **A SAP tem modelos, sim.** O **Generative AI Hub**, no SAP AI Core (BTP), dá acesso a modelos de vários fornecedores: GPT, Gemini, Claude (Opus e Sonnet, pela Amazon Bedrock), Mistral, Cohere, e os modelos próprios da SAP (SAP-RPT). A lista oficial, com limites e datas de saída, está na Nota SAP 3437766 (exige login). O Hub traz o mascaramento de dado pessoal, o filtro de conteúdo e o controle de custo da SAP.
- **Conseguimos conectar.** O caminho oficial do ABAP é o **ISLM com o ABAP AI SDK**: o cliente cria um "cenário inteligente", escolhe o modelo do Hub, implanta e ativa; o código ABAP chama o cenário pelo nome, sem citar o modelo. O SDK tem chamada de ferramentas, que é o que um agente precisa. É o caminho que menos esbarra na política de API da SAP.
- **O custo e os pré-requisitos:** o cliente precisa de BTP com o AI Core no plano *extended*, pago por token, e das notas do SDK no S/4.
- **No S/4 da RIEVO o SDK ainda não está.** É o S/4 2023 e tem os apps do ISLM, mas as classes do SDK não; as notas 3513374 e 3490653 estão baixadas e não implementadas. Sem elas, o caminho da SAP não pode ser testado aqui.
- **Um para um? Não.** O mercado escolhe o modelo **por agente**, a partir de uma lista que o administrador libera (é o caso do Copilot Studio; o ServiceNow usa um padrão global com exceção). No ISLM, cada agente nosso é um cenário, e trocar o modelo é trocar o modelo do cenário.
- **O modelo das conexões de fora** não é visível do SAP: o Claude Code decide o modelo dele. O que dá é registrar o **modelo declarado**, como o AI Agent Hub da SAP faz, e ele importa para a LGPD: o país onde o modelo roda diz se há transferência internacional.

**A decisão do Renato.**
4. **Os provedores dos nossos agentes.** Recomendação: **dois**, atrás do mesmo adaptador que já existe: a **Anthropic direto** e o **SAP Generative AI Hub**, os dois chamados pela API REST, **com o agente rodando fora**, no nosso servidor, como já decidido em 25/11. Onde o agente roda e qual modelo ele usa são escolhas separadas: o ISLM e o ABAP AI SDK só seriam necessários se o agente rodasse dentro do ABAP, o que a decisão de 25/11 descartou (leitura de arquitetura da conversa de funcional e arquitetura, de 25/11). Fica o registro de que o ISLM é o caminho que a SAP chama de oficial para o ABAP; ele volta à mesa só se um cliente exigir o agente dentro do S/4. **Decidido em 25/11/2026: os dois caminhos, e o cliente escolhe** ([a decisão](decisoes/2026-11-25-o-agente-roda-dos-dois-jeitos-fora-com-a-llm-pela-api-e-no-s.md)): (1) o agente cadastrado na plataforma, com uma LLM fora da SAP ou o Generative AI Hub pela API, rodando fora, que tem de funcionar já; (2) o agente no S/4 pelo ISLM, com o modelo no SAP AI Core. No laboratório, as notas 3513374 e 3490653 e as premissas são feitas para validar o caminho 2.
5. **O laboratório da SAP.** Recomendação: basta uma conta BTP com o SAP AI Core (custo por token) para testar o Generative AI Hub pela API. **Não** é preciso implementar as notas 3513374 e 3490653 no S/4 da RIEVO (implementar nota muda o sistema). **Decidido em 25/11/2026:** o setup do laboratório é feito, as notas e as premissas, para validar o caminho do ISLM ([a decisão](decisoes/2026-11-25-o-agente-roda-dos-dois-jeitos-fora-com-a-llm-pela-api-e-no-s.md)).
6. **A escolha do modelo.** Recomendação: em dois níveis. O administrador de governança mantém a lista de modelos permitidos (o provedor, o modelo, a região e se pode tocar dado pessoal); o dono de cada agente escolhe um da lista. O Investigador num modelo forte, a triagem num barato. A ficha do agente mostra o modelo, quem trocou e o custo dos últimos 30 dias.
7. **O modelo declarado das conexões de fora.** Recomendação: sim, registrar no cadastro, marcado como "declarado, não verificado", com o país, para o mapa de transferências do Escudo LGPD.

### D. O Speed Up e os MCP que entram pelo ADT

**A pesquisa.**
- **Hoje, ligar o Speed Up libera tudo o que o usuário de quem o liga pode.** Ele entra pelo ADT (a porta de desenvolvimento do SAP) com esse usuário, por fora da nossa porta; as regras P não valem para ele.
- **A política de API da SAP de 2026 veta isso para dado de negócio.** O FAQ (Q33) diz que o ADT não é caminho para agente sobre dado de negócio, e a Q27 diz que código Z não pode virar caminho para interação agêntica não endossada. A Q56 permite um servidor MCP do próprio cliente que cumpra a política.
- **O que o Raio-X já vê:** o uso do ADT por qualquer usuário (o console SQL, a prévia de dados, o código rodado e ativado, as regras L10, L13 e L14), cadastrado ou não. A F01 casa esse uso com uma conexão cadastrada. O uso de ADT de um usuário **não** cadastrado vira caso no Raio-X, mas o produto não sabe com certeza se foi uma pessoa ou uma IA. Sinais de IA (ritmo de máquina, volume, horário) ajudam, mas são inferência.

**A decisão do Renato.**
8. **O Speed Up.** Recomendação: separar dois usos. **Para ler dado de negócio**, o Speed Up passa a ser uma conexão de IA pela nossa porta (é o que a política de API pede). **Para desenvolver** (ler e escrever código no DEV), segue pelo ADT, registrado como conexão conhecida, e o Raio-X vigia. Como o Speed Up é produto do próprio Renato, isso também entra no roadmap dele. [A ESCLARECER: o Speed Up passa pela porta para dado de negócio]
9. **O MCP de ADT de qualquer usuário.** Recomendação: o uso de ADT não cadastrado entra como **"Descoberta"** no app IA & Agentes (o modelo "descobertas e gerenciadas" do catálogo), com o que fez e o botão de adotar como conexão ou de bloquear. Em produção, o padrão é alertar; o bloqueio do usuário fica sempre com uma pessoa.

**Onde isto entra na sequência.** A conexão de IA pertence ao passo 6 do [norte](ROADMAP.md) (as lentes, no app IA & Agentes). A especificação funcional dela vem depois da especificação dos oito objetos, que é a próxima; estas respostas ficam como insumo dela.

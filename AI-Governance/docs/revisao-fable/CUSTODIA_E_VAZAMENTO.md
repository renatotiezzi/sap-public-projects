# A custódia e o vazamento: dá para saber, e dá para impedir?

Versão 1.0 · 11/11/2026

A resposta da revisão 2 à pergunta "dá para saber, e até impedir, que o dado do cliente vaze para o provedor do modelo, para outra ferramenta ou para o notebook da consultoria", com o check proposto conferido na fonte e a resposta clara sobre a solução 100%.

## 1. A resposta curta

- **Impedir, 100%: não existe.** O dado em texto claro numa máquina que o cliente não controla pode ser copiado, fotografado ou digitado em outro lugar. Nenhuma técnica muda isso.
- **Impedir, de verdade, só de três jeitos:** não entregar o dado; entregar um substituto (pseudônimo, agregado); ou manter o agente dentro de um ambiente do cliente (a sala limpa).
- **Saber: dá, muito mais do que os documentos do projeto supõem**, quando a conversa vai para uma conta empresarial **do cliente** num provedor que tem gancho de auditoria. Na Anthropic o gancho é em tempo real. Isso vale no notebook da consultoria, sem instalar nada.
- **Fora disso** (conta pessoal, chave de API, outro provedor sem gancho, cópia para outra ferramenta): o que sobra é a isca, que pega o descuido e a saída em massa, não o adversário.

## 2. O que a custódia por salto resolve e o que não resolve

A proposta de `docs/CUSTODIA.md`: cada peça que repassa o dado assina "recebi de A, entreguei a B".

| Resolve | Não resolve |
|---|---|
| Deixa escrito, e assinado, quem foi o último a ter o dado entre as peças que participam | Se o host não participa, a cadeia acaba no Portão: é um registro de entrega, que o Portão já tem |
| Uma declaração falsa vira prova contra quem assinou | Ninguém confere a declaração do host ("mandei para a conta X"): é a palavra dele |
| Dá um formato comum para o dia em que os hosts adotarem | Nenhum host de hoje tem chave para assinar nem expõe a organização do provedor. Depende de adoção que não existe |
| | Não vê a cópia para fora do caminho declarado |

**O veredito:** a custódia por salto, como padrão, é a peça mais fraca do projeto: custa adoção de terceiros e entrega uma declaração. O que entrega prova é outra coisa: **a confirmação vinda de uma peça que o cliente controla do outro lado**, a conta empresarial dele no provedor. Proponho trocar "cada salto assina" por "cada ponta que o cliente controla confirma". O registro por salto fica como formato do recibo, e sai da lista de coisas a padronizar agora.

## 3. O que cada provedor oferece (conferido em 11/11/2026)

### Anthropic

| O quê | O que é | Alcance | Fonte |
|---|---|---|---|
| **Compliance API** | API para o cliente Enterprise ler a atividade, os usuários, e o conteúdo: conversas, arquivos e projetos do claude.ai, e as **transcrições das sessões** do Claude Code, Cowork, Claude para Microsoft 365, Claude in Chrome e outros | Só Claude Enterprise. As sessões entram quando o usuário está logado com a conta Enterprise. **Não entram:** Claude Code com chave de API do Console; Claude Code por Amazon Bedrock, Google Cloud ou Microsoft Foundry; as sessões na nuvem do Claude Code; as sessões com retenção zero. A organização só de Console (API) lê só o registro de atividade | [Compliance API](https://platform.claude.com/docs/en/manage-claude/compliance-api), [transcrições](https://platform.claude.com/docs/en/manage-claude/compliance-sessions) |
| Buscar um conteúdo | Nas páginas lidas há listar (por data) e ler por identificador. **Não achei busca por conteúdo**: para achar a isca, baixa-se e procura-se. O texto de resultado de ferramenta vem cortado em 10.000 bytes por padrão, e até cerca de 1 MiB a pedido | Limite de 600 pedidos por minuto por organização | [transcrições](https://platform.claude.com/docs/en/manage-claude/compliance-sessions) |
| Retenção das transcrições | 6 anos por padrão, ou o prazo que a organização definiu | — | idem |
| **Inference hooks** | Antes de cada inferência, a Anthropic manda a transcrição a um servidor **do cliente** e espera "permite" ou "nega" (5 segundos por padrão). O servidor recebe o texto, as chamadas de ferramenta e os **resultados de ferramenta, sem corte**, com o usuário (identificador e e-mail), a sessão e o modelo. Uma ferramenta de um servidor MCP local do Claude Code aparece como `mcp__<servidor>__<ferramenta>` | Só Claude Enterprise. Vale para todos os produtos da organização (claude.ai, Claude Code, Cowork, Chrome, Microsoft 365). **Não vale** para a API da plataforma, nem Bedrock, nem Google Cloud. Só permite ou nega: não reescreve. Imagem não é inspecionada. Se o servidor cai, o cliente escolhe: bloquear ou deixar passar | [Inference hooks](https://platform.claude.com/docs/en/manage-claude/inference-hooks), [o servidor](https://platform.claude.com/docs/en/manage-claude/inference-hooks-endpoint) |

O nome que a revisão do crivo deixou em aberto (a marca sobre o nome e o alcance da API de compliance da conta empresarial) é **Compliance API**, e o achado maior é o **Inference hooks**, que os documentos não conheciam.

### OpenAI

- A **Compliance API** existe para ChatGPT Enterprise e Edu; desde dezembro de 2025 ela faz parte da **Compliance Logs Platform**, que exporta arquivos de registro por janela de tempo (JSONL), para ligar a ferramentas de eDiscovery, DLP e SIEM. Não apaga dados. A documentação fica atrás do login do cliente. Fonte: [ajuda da OpenAI](https://help.openai.com/en/articles/9261474-compliance-api-for-enterprise-customers), pela busca.
- Busca por conteúdo, tempo até o registro aparecer e cobertura da API de desenvolvedor: **não confirmado**.

### Microsoft

- O **Purview** grava as perguntas e as respostas do Copilot no registro unificado de auditoria e na caixa de correio do usuário; dá para buscar pelo eDiscovery ("Copilot activity"). O DSPM for AI cobre também sites de IA de terceiros, e para isso exige a extensão de navegador do Purview e o equipamento cadastrado; capturar o conteúdo exige uma política de coleta. Fonte: [Purview, outros apps de IA](https://learn.microsoft.com/en-us/purview/ai-other-apps), pela busca.
- Ou seja: forte para o Copilot do próprio cliente; para outras IAs, só em equipamento gerido pelo cliente.

### Google

- O **Vault** busca e exporta as conversas do app Gemini (desde fevereiro de 2025), retém e põe em guarda legal (junho de 2026), e exporta o Gemini dentro do Workspace com filtro por usuário e por data (outubro de 2026). Fontes: [Vault, buscar no Gemini](https://knowledge.workspace.google.com/vault/search/use-vault-to-search-gemini-app), [novidade de 22/10/2026](https://workspaceupdates.googleblog.com/2026/10/google-vault-now-supports-filtered-exports-for-Gemini-in-Workspace.html), pela busca.
- Registro de pedidos e respostas do Vertex AI e do Gemini Enterprise: **não confirmado**.

### O quadro

| Provedor | Ver o conteúdo depois | Barrar antes de chegar ao modelo | Cobre a API e as nuvens de terceiros |
|---|---|---|---|
| Anthropic (Enterprise) | Sim: Compliance API | **Sim: Inference hooks** | Não |
| OpenAI (Enterprise, Edu) | Sim: Compliance Logs Platform | Não confirmado | Não confirmado |
| Microsoft (Copilot) | Sim: Purview | Em parte: DLP do Purview | — |
| Google (Workspace) | Sim: Vault | Não confirmado | Não confirmado |

## 4. A inspeção do tráfego cifrado com DLP: é viável num cliente SAP?

- **No equipamento do cliente: sim.** Empresa grande costuma ter proxy de saída com inspeção (Zscaler, Netskope e semelhantes). O Claude Code funciona atrás dele: "Enterprise TLS-inspection proxies work without additional configuration when their root certificate is installed in the OS trust store". Fonte: [Claude Code, rede](https://code.claude.com/docs/en/network-config). Procurar uma cadeia exata (a isca) é o caso mais simples de DLP.
- **No notebook da consultoria: não**, a não ser que o consultor trabalhe por dentro do cliente (área de trabalho remota do cliente, ou VPN que leva todo o tráfego). É o caso que mais importa, e é onde o proxy não chega.
- **Os limites mesmo onde chega:** vê o destino e o conteúdo, não a conta (o cabeçalho de autorização mostra a chave, não o dono); resposta em fluxo e corpo comprimido atrapalham alguns produtos (o próprio Claude Code tem uma opção para desligar a compressão por causa disso); custa licença e operação; e é do time de rede do cliente, não do produto.
- **O veredito:** o proxy é um **reforço** para o equipamento do cliente, que o produto aproveita se já existir (o produto entrega a lista de iscas para o DLP procurar). Não pode ser a base do check. A base é o lado do provedor.

## 5. O check que eu proponho

### 5.1 A isca certa

A isca dos documentos é "um registro falso". Problema: um registro falso entra na soma do relatório e pode virar alvo de uma ação do agente. Três iscas, cada uma para um uso:

| Isca | O que é | Pega o quê | Risco |
|---|---|---|---|
| **O rótulo** | Uma coluna a mais em cada linha (`_ref: "K7Q2-M9"`), única por entrega, e o mesmo código no `_meta` | A entrega vista do outro lado (a conta empresarial, o proxy) | Nenhum no resultado; sai fácil se alguém quiser tirar |
| **O código de custódia** | Um código único dentro do texto do **protocolo** | Prova que o protocolo entrou naquela conta de IA | Nenhum |
| **O registro-armadilha** | Um parceiro de negócio falso, com e-mail e telefone que avisam quando alguém usa, entregue só em leituras em massa e marcado para o host que obedece | A saída para fora de todo canal controlado: o único que pega isso | Sujar um relatório; por isso é opcional, e só em listas grandes |

Nenhuma isca resiste a quem a procura para tirar. Ela pega o descuido, a automação e o volume.

### 5.2 O aperto de mão de custódia (a peça nova)

O problema que ninguém tinha resolvido: o Portão não sabe em que conta de IA o host está logado ([FUROS.md](FUROS.md), F15). A solução junta a decisão do Renato ("leva primeiro o protocolo") com o Inference hook:

1. O agente pede um dado. O Portão responde com **o protocolo**, e dentro dele um **código de custódia** único daquela pessoa e daquela hora.
2. O resultado da ferramenta entra na conversa. No pedido seguinte ao modelo, a Anthropic manda a transcrição ao **receptor de custódia** do cliente (o servidor do Inference hook, no BTP do cliente).
3. O receptor acha o código no resultado da ferramenta do Portão, vê **o usuário** (o e-mail da conta Enterprise) e **a sessão**, e avisa o Portão: "o código X foi visto na organização do cliente, pela pessoa Y".
4. O Portão confere que a pessoa Y é a mesma do token, e **sobe o nível de custódia** daquela pessoa naquele host, por um prazo.
5. Daí em diante, cada entrega leva um rótulo, e o receptor confirma cada rótulo visto. O Portão guarda as duas colunas: **entregue** e **visto na conta do cliente**.

O que isso dá:

- **A prova de que o protocolo entrou no modelo, na conta certa.** É a metade que faltava do "recebe sempre o protocolo": além de o Portão ter mandado, o provedor confirma que chegou.
- **A regra "só a conta corporativa" passa a ser conferida**, em vez de declarada: quem está em conta pessoal nunca devolve o código, e fica no nível mínimo.
- **A conciliação:** todo dia, "entregue 412, visto 412". Uma entrega que nunca foi vista é um alerta: o dado foi a outro lugar, ou a sessão caiu antes.
- **O bloqueio em tempo real, de graça:** o mesmo receptor pode **negar** o pedido ao modelo quando o rótulo é de um dado acima do nível daquela sessão.
- **Vale no notebook da consultoria**, desde que o consultor use uma conta da organização Enterprise do cliente.

O que isso **não** dá, e precisa estar escrito:

- **Só Anthropic Enterprise hoje.** Não cobre a API da plataforma, Bedrock nem Google Cloud. Para a OpenAI, a Microsoft e o Google, o mesmo desenho funciona **depois**, pelos registros, com atraso; não confirmado.
- **Prova que foi para a conta certa; não prova que não foi também para outro lugar.** Depois de entregue, a pessoa pode copiar.
- **A fraude de duas sessões:** a pessoa cola o código numa conversa da conta do cliente para subir o nível e usa o dado em outra conta. É fraude deliberada, de uma pessoa identificada, que assinou o aceite; e a conciliação contínua a obriga a repetir o truque em cada entrega. Encarece e deixa prova; não impede.
- **O host pode cortar o resultado** antes de mandar ao modelo, e aí o rótulo não aparece (falso alerta). Mede-se no protótipo.
- **O receptor recebe a transcrição inteira da organização do cliente**: é dado sensível, roda no cliente, guarda só os códigos e joga o resto fora. Tem de responder em até 5 segundos, e o cliente decide o que acontece se ele cair.
- **Nada disso foi testado.** Os campos vieram da documentação; o primeiro protótipo é que prova. [A ESCLARECER: a RIEVO tem uma organização Claude Enterprise para o protótipo, ou o primeiro teste é com um simulador do gancho?]

### 5.3 Os três registros, na ordem de força

| Registro | Quem controla | Diz o quê | Vale onde |
|---|---|---|---|
| **1. O Portão** | O cliente | O que foi entregue, a quem, com qual rótulo | Sempre |
| **2. A conta empresarial do cliente no provedor** (o gancho ao vivo e a API depois) | O cliente | Que o rótulo chegou àquela conta, por aquela pessoa | Em qualquer máquina, com a conta do cliente |
| **3. A rede do cliente** (proxy com DLP) | O cliente | Que o rótulo saiu daquela máquina para aquele destino | Só em máquina do cliente |
| **4. A armadilha** | O cliente | Que alguém usou o dado falso, de onde | Em qualquer lugar, se alguém morder |

O check dos documentos punha a rede em segundo e a conta em terceiro. A ordem certa é a conta antes da rede.

## 6. A tabela das situações, corrigida

| Situação | Dá para conferir? | Dá para impedir? |
|---|---|---|
| Agente na **sala limpa** do cliente (roda no ambiente dele) | Sim | Sim, até a tela |
| Notebook do cliente + conta Enterprise do cliente | Sim: gancho, API e proxy | Em parte: o gancho nega; a cópia local não |
| **Notebook da consultoria + conta Enterprise do cliente** | **Sim: gancho e API** (os documentos diziam "em parte") | Em parte: o gancho nega; o disco do notebook não |
| Notebook do cliente + conta pessoal | Em parte: só o proxy, se houver | O proxy pode bloquear o destino |
| Notebook da consultoria + conta pessoal, ou chave de API, ou Bedrock e semelhantes | **Não** | Só não entregando: sem o código devolvido, o nível é o mínimo |
| Outro provedor, com conta empresarial do cliente | Depois, pelos registros (não confirmado) | Não confirmado |
| Cópia para outra ferramenta, arquivo, foto | Só se a armadilha for usada | Não |

## 7. Os níveis de custódia: o dado segue a prova

A consequência de tudo acima: **quanto mais o cliente consegue provar sobre o destino, mais dado ele entrega.**

| Nível | Como se prova | O que recebe |
|---|---|---|
| **Sala limpa** | O pedido vem do ambiente do cliente (rede e certificado) | Tudo o que a regra permite |
| **Confirmado** | O código de custódia voltou pela conta Enterprise do cliente, e o host tem chave cadastrada | Público, interno, pessoal como pseudônimo; texto livre se a regra abrir |
| **Aceito** | A pessoa aceitou; o destino não foi provado | O mínimo: público, agregados, pseudônimos |
| **Desconhecido** | Nada | Só o protocolo |

## 8. Existe solução 100%? E como vender sem mentir

**Não existe.** O mais perto, em ordem:

1. **Não entregar** o que não é preciso (o mínimo, o agregado, o pseudônimo). É a única prevenção que não depende de ninguém.
2. **A sala limpa** para o dado sensível: o agente roda no ambiente do cliente, e quem trabalha de fora vê a tela.
3. **A conta empresarial do cliente como condição**, conferida pelo aperto de mão, com o gancho barrando em tempo real.
4. **A isca e a conciliação** para o resto: saber, com prova, quando algo saiu do combinado.
5. **O contrato**: o aceite assinado da pessoa e a cláusula da consultoria fazem da violação um descumprimento provado.

Como vender:

- **Dizer:** "Nenhum dado sai sem regra aceita. O dado sensível sai como pseudônimo ou não sai. E a gente mostra, todo dia, o que foi entregue e o que a sua conta de IA confirmou ter recebido."
- **Dizer também:** "Ninguém impede uma pessoa de fotografar uma tela. O que a gente faz é entregar pouco, provar para onde foi e avisar quando sair do combinado."
- **Nunca dizer:** "impede vazamento", "100%", "rastreia o dado", "sabe tudo o que a IA fez".
- O argumento que fecha: o concorrente que promete 100% está mentindo, e o time de segurança do cliente sabe.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A resposta da revisão 2: o que a custódia por salto resolve, o que cada provedor oferece (Compliance API e Inference hooks da Anthropic, OpenAI, Microsoft, Google), a inspeção de tráfego, o aperto de mão de custódia, os níveis e a venda sem mentir |

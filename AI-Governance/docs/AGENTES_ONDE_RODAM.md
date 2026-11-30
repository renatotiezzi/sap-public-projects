# Onde os agentes rodam: a rede, a SAP e o valor

Versão 1.0 · 27/11/2026
Entregável: A013

O pedido do Renato, de 27/11: "estuda como seria a melhor forma... tem questão de VPN, não é fácil chamar de fora... no cenário da RIEVO seria muito melhor, mas temos que pensar em produto... gera muito mais valor pelo SAP... não tem uma chamada síncrona que poderia fazer isso?". Este estudo responde onde roda o agente de IA do produto (o [Investigador e os outros cinco](AGENTES.md)), como ele chega ao SAP do cliente e o que isso muda no que construímos. As notas da pesquisa, com cada fonte, estão em `.local/pesquisa/research_notes/Onde roda o agente/` (rede e implantação; os caminhos da SAP). Este estudo continua a pesquisa de 25/11 ([IA & Agentes por dentro](apps/IA_E_AGENTES.md)) sem repeti-la.

## Resposta direta

1. **O SAP chama para fora; ninguém de fora chama o SAP.** No cliente, a saída HTTPS do S/4 pelo proxy é o caminho normal: a própria SAP faz assim no Cloud ALM, um job ABAP que empurra os dados para fora. A entrada é a exceção: VPN, firewall de aplicação e, no RISE, um pedido à SAP. O Cloud Connector não resolve para nós, porque o túnel termina no BTP e a licença dele proíbe levar dado em massa a um produto que não é da SAP.
2. **A chamada síncrona é o desenho certo: o parecer numa chamada só.** O job ABAP junta a prova do caso, sempre as mesmas leituras para cada tipo de caso (o dossiê), e faz **uma** chamada síncrona à IA. A IA só lê o dossiê e escreve o parecer, sem escolher nenhuma leitura. Isso não precisa de VPN, custa uma chamada por caso e fica fora da proibição da política de API da SAP, que atinge a IA que escolhe as chamadas (FAQ Q40).
3. **A investigação aberta, com a IA escolhendo o que ler, fica para o caminho da SAP.** O ABAP AI SDK tem chamada de ferramentas (`REGISTER_FUNCTION`, `GET_TOOL_CALLS`), e o Claude está no Generative AI Hub. O loop com ferramentas roda no ABAP, com a IA no AI Core do cliente, só para quem tem o BTP e depois da resposta da SAP sobre a Q27.
4. **O valor está no SAP, e o mercado confirma.** A SecurityBridge roda dentro do ABAP e é certificada para o RISE. A Microsoft aposentou o contêiner do Sentinel para SAP em 14/09/2026 e passou para o BTP do cliente, por "zero footprint". Do nosso jeito, nenhum dado do cliente passa pelo nosso servidor: só vai à IA que ele escolheu.
5. **Na RIEVO, a sua máquina serve para descobrir o dossiê.** O S/4 da RIEVO responde na internet, e o Claude Code no CLI já lê pela nossa porta MCP. É o laboratório: deixamos a IA ler à vontade, com a porta controlando, para descobrir quais leituras importam em cada tipo de caso. Essas leituras viram o dossiê fixo do produto. Não é o produto.

## 1. A rede: por que chamar de fora é difícil

| Direção | No on-premise | No RISE (PCE) | Fonte |
|---|---|---|---|
| **Saída do S/4** (job ABAP, destino SM59 tipo G, certificado na STRUST) | O caminho normal; o proxy da empresa libera a URL | Sem internet por padrão; a saída passa pelo proxy do RISE e se libera por sistema, a pedido | [Deck da SAP sobre o RISE, p. 20](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/240816_securing_rise_with_sap_s4hana_cloud_private_edition.pdf), [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sap/workloads/rise-integration-network) |
| **Entrada no S/4** (alguém de fora chama o ICF) | VPN, peering ou firewall de aplicação: um projeto de rede e de segurança | Só HTTPS, a pedido, atrás de um gateway com firewall de aplicação | as mesmas |
| **Cloud Connector** (túnel aberto de dentro para fora) | Só leva ao BTP do cliente | Idem | A licença do conector proíbe "permit mass data extraction from an SAP product to a non-SAP product" e disponibilizá-lo a terceiros ([tools.hana.ondemand.com](https://tools.hana.ondemand.com/)) |
| **Contêiner na rede do cliente** que abre conexão de saída | Padrão fora da SAP (o runner do GitHub, o Azure Arc) | Idem | A Microsoft largou esse modelo para o SAP em 2026 ([Sentinel](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-agent-migrate)) |
| **O SAP mandar o caso para fora** (evento, webhook) | Resolve a ida | Idem | Se o agente de fora precisa voltar para ler mais, a entrada volta a ser preciso |

O exemplo que decide: o Cloud ALM, produto da própria SAP, recebe os dados por um job ABAP que chama para fora pelo proxy. A SAP diz que o Cloud Connector não serve entre o ABAP on-premise e o Cloud ALM ([SAP Support](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/calm-op-troubleshooting/calm-troubleshooting-abap.html)).

**O limite da chamada síncrona.** O teto de 300 s vale só para o diálogo; um job de fundo não tem esse teto ([help.sap.com](https://help.sap.com/saphelp_snc70/helpdata/en/4b/2b3c3e8eb51780e10000000a42189c/content.htm)). O tempo de espera do ICM é de 60 s por padrão num sistema só ABAP ([help.sap.com](https://help.sap.com/saphelp_nw73/helpdata/en/48/88b52977323cb8e10000000a42189d/content.htm)): o destino da IA precisa de um tempo maior, e o parecer, de um tamanho limitado.

## 2. Os caminhos, lado a lado

A cor: OK é verde, Lacuna é laranja, Bloqueia é vermelho.

| Caminho | A rede do cliente | A política da SAP | O que o cliente precisa | O custo da IA | O valor pelo SAP | Veredito |
|---|---|---|---|---|---|---|
| **A. O parecer numa chamada** (o ABAP junta o dossiê e faz uma chamada síncrona) | OK: só saída, uma URL no proxy | OK: a IA não escolhe chamadas (Q40) | Lacuna: o destino SM59 para a IA (a Anthropic, ou o AI Core pelo ISLM) | OK: uma chamada por caso, previsível | OK: tudo no SAP, na tela do monitor | **O padrão do produto** |
| **B. O loop no ABAP com ferramentas** (o que construímos) | OK: só saída | Lacuna: a IA escolhe as leituras; a Q27 sem resposta da SAP; mais defensável pelo ISLM | Lacuna: o mesmo de A, e o AI Core para o ISLM | Lacuna: até 12 chamadas por caso | OK | **A investigação aberta, opcional, pelo ISLM** |
| **C. O cérebro na nossa nuvem, com o ABAP abrindo o canal** (o ABAP pergunta à nossa nuvem e executa as leituras) | OK: só saída | Bloqueia: a IA escolhe as leituras, fora de uma arquitetura endossada | Lacuna: um contrato para o dado passar por nós | Lacuna | Bloqueia: o cérebro e o dado saem do SAP | Não |
| **D. Um contêiner nosso na rede do cliente** | Lacuna: mais um servidor para o Basis instalar e manter | Bloqueia: o mesmo de C | Bloqueia: a VM e a manutenção | Lacuna | Bloqueia | Não; a Microsoft desistiu |
| **E. O BTP do cliente** (a Joule Studio, ou o MCP Gateway da Integration Suite) | OK: o Cloud Connector do próprio cliente | OK: endossado (Q35) | Bloqueia: BTP, Joule, Integration Suite Premium e o MCP Gateway; a nossa porta publicada como API (OpenAPI) | Lacuna: AI Units, preço de 2027 não publicado | OK | **Quando o cliente já vive no BTP: entregamos a porta como API** |
| **F. A IA do próprio cliente pela nossa porta** (Copilot, Claude, Joule) | Lacuna: a entrada é problema do cliente | Lacuna: a SAP endossa o MCP Gateway, não o servidor MCP do cliente (Q39) | OK: ele já tem a IA | OK: é dele | OK | **É a Central de Agentes** (governar a IA dele), não o nosso agente |
| **G. A máquina do Renato pelo CLI** | OK na RIEVO (a porta responde em HTTPS); Bloqueia no cliente | Lacuna | OK | OK | Bloqueia | **O laboratório** |

## 3. O desenho recomendado: o parecer em dois tempos

1. **O job acha o caso.** Já existe: o Raio-X, os acessos e as mudanças, sem IA.
2. **O corte.** Só vai à IA o caso de gravidade alta ou crítica que a regra não fecha sozinha. Hoje a fila tem 135 casos porque todo caso do Raio-X entra; com o corte, entram poucos.
3. **O dossiê.** O ABAP lê, sempre as mesmas tabelas para cada tipo de caso, pelo próprio código e com as regras da porta (a categoria, a máscara, o teto de linhas). O dossiê é o que um analista olharia primeiro.
4. **Uma chamada síncrona à IA.** É feita num job de fundo, com o dossiê e o formato do parecer: o veredito, o porquê, a gravidade, o que fazer e cada fato com a linha de onde veio.
5. **O parecer no monitor.** A pessoa concorda ou discorda, e esse "concordo/discordo" mede se o agente vale o que custa.
6. **Quando a IA diz "falta ver X".** O pedido vira uma proposta de ampliar o dossiê, decidida por nós, e não uma leitura livre. O dossiê melhora com o uso, e a IA continua sem escolher chamadas.

**Os seis agentes nesse desenho:**

| Agente | O dossiê fixo | Precisa do loop? |
|---|---|---|
| Revisor de acessos | Os papéis do usuário, o que ele usou nos últimos 90 dias e os conflitos que o job achou | Não |
| Revisor de mudança | A ordem e os objetos dela, quem fez, quem aprovou e se passou no QAS | Não, mas o texto do chamado (Jira, ServiceNow) precisa chegar ao SAP |
| Revisor de código | O objeto, o achado e as rotinas que ele chama, um nível abaixo | Ajuda: seguir o dado por vários includes é investigação. É o candidato ao loop pelo ISLM |
| Mapeador de dado pessoal | O nome e a descrição da tabela e dos campos e uma amostra mascarada | Não |
| Investigador | O caso e as tabelas da regra que o abriu | Não, na maioria dos casos |
| Atacante de prova | — | Já é job, sem IA |

**A concorrência no Revisor de acessos.** A SAP tem o Access Governance and Security Assistant, com agentes de revisão de certificação e de acesso de emergência ([sap.com](https://www.sap.com/india/use-cases/joule-assistant/access-governance-ai)), e a disponibilidade geral seria no 1º trimestre de 2027 [não confirmado]. Pela [decisão de 24/11](decisoes/2026-11-24-a-sap-ou-um-concorrente-ja-fazer-nao-tira-um-agente-da-lista.md), isso não tira o agente da lista, mas pesa na ordem.

## 4. A IA: qual modelo e por onde

- **O cliente com BTP e AI Core:** o ISLM e o ABAP AI SDK, que é o caminho da SAP. O Claude está no Generative AI Hub, pelo AWS Bedrock, do 4.5 ao Opus 4.8 ([SAP AI SDK](https://sap.github.io/ai-sdk/java-api/v1/com/sap/ai/sdk/orchestration/OrchestrationAiModel.html)). O AI Core precisa do plano extended, cobrado por token; o plano free acabou em 22/05/2026 ([PDF do AI Core](https://help.sap.com/doc/c31b38b32a5d4e07a4488cb0f8bb55d9/CLOUD/en-US/f17fa8568d0448c685f2a0301061a6ee.pdf)).
- **O cliente sem BTP:** a Anthropic direto, por um destino SM59, com a conta e a chave do cliente.
- **A chave da IA:** hoje fica numa tabela do S/4 (`ZAIG_AG_CHAVE`). Deve ir para um lugar que nenhum agente consegue ler pela porta, como o armazenamento seguro do SAP, e o acesso "Ler credencial" do Investigador precisa ser estreitado.
- **A chamada de ferramentas no ABAP AI SDK:** a prova é indireta. Um repositório público tem classes que implementam `IF_AIC_COMPLETION_API~REGISTER_FUNCTION` e `GET_TOOL_CALLS` ([GitHub](https://github.com/IlyaPrusakou/aipf)). Precisa ser conferida no S/4 da RIEVO depois das notas 3513374 e 3490653.

## 5. A RIEVO agora: o laboratório

1. **Descobrir o dossiê pelo CLI.** O Claude Code, na sua máquina, investiga 5 casos reais pela porta MCP, livre para escolher as leituras. A porta registra cada leitura em `ZAIG_CHAMADA`. O que se repete nos 5 casos é o dossiê daquele tipo de caso.
2. **Medir o valor.** Para cada parecer, a pergunta: um analista usaria isso? Ele economiza trabalho? Se não, o agente sai da lista.
3. **Passar para o ABAP.** O dossiê e o texto do pedido à IA viram o modo "parecer" do motor ABAP. A chamada sai pelo destino com a chave da RIEVO.

O CLI roda com o usuário técnico da porta (`ZAIG_MCP_TST`), nunca com o seu.

## 6. O que muda no que eu disse e no que construímos

- **Eu errei na resposta anterior.** Disse que o motor ABAP era o erro e que ele sairia. A pesquisa mostra o contrário: o loop no ABAP, chamando a IA para fora, é o caminho que a rede do cliente aceita e o que o mercado de segurança SAP usa. Os erros foram outros: o modo (a IA escolhendo as leituras, até 12 passos) e a ordem (o motor e a tela antes de um parecer provado).
- **O motor ABAP fica e ganha o modo "parecer":** o dossiê e uma chamada, como padrão. O loop com ferramentas passa a ser opcional, pelo ISLM.
- **A fila só recebe o caso que passa pelo corte.**
- **A chave da IA sai da tabela, e o acesso "Ler credencial" é estreitado.**
- **O destino da IA ganha o tempo de espera ajustado** acima dos 60 s do ICM.
- **A decisão de 25/11** ([o produto roda todo no SAP; só os agentes rodam fora](decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)) contraria este estudo, que põe os agentes também no SAP e manda para fora só a chamada à IA. Mudar é decisão do Renato.

Nada disso foi aplicado: é a proposta.

## 7. Os riscos e o que não achei

- **A política de API:** o texto do §2.2.2 não trata da IA chamada de dentro do ABAP. A Q27 diz que o código Z não pode virar "pathway for unendorsed agentic AI". A Q4 diz que a política vale para parceiros, e a Q52 liga a renovação da certificação às arquiteturas endossadas ([FAQ v1.3](https://d.dam.sap.com/x/UL9AiqH/SAP_API_Policy_FAQ_v1.3_June.pdf)). O modo parecer fica do lado seguro pela Q40; o loop depende da resposta da SAP, já pedida como pergunta aberta em [IA & Agentes por dentro](apps/IA_E_AGENTES.md).
- **O proxy do RISE:** não achei o prazo da SAP para liberar uma URL de saída nem o tempo de espera do proxy (a KBA 3345151 pede login).
- **As fontes divergem sobre o MCP de ABAP da SAP.** Uma notícia da SAP fala em disponibilidade geral no 2º trimestre de 2026 para "conectar soluções de terceiros" ([news.sap.com](https://news.sap.com/2026/08/with-agentic-ai-abap-takes-evolution-to-the-next-level/)). O tutorial mostra um servidor local no VS Code, experimental e só com ferramentas de desenvolvimento ([developers.sap.com](https://developers.sap.com/tutorials/abap-dev-adt-mcp-server-tools.html)).
- **Onde roda a IA dos concorrentes:** não achei para a SecurityBridge nem para a Pathlock. A Onapsis expõe um gateway MCP para a IA do cliente ([Onapsis](https://onapsis.com/?p=35842)), e o MCP da Avantra está em beta ([Avantra](https://www.avantra.com/avantra-air-beta)).
- **O preço de 2027** da Joule Studio e o preço da AI Unit não foram publicados.

## 8. As perguntas para o Renato

1. Os agentes passam a rodar dentro do SAP do cliente, com só a chamada à IA saindo? Isso muda a decisão de 25/11.
2. O parecer numa chamada é o padrão, e a investigação aberta só pelo ISLM?
3. A prova começa pelo Revisor de acessos, que tem mais valor e mais concorrência, ou pelo Investigador, que já tem a classe?

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 27/11/2026 | O estudo: a rede (saída × entrada, o Cloud Connector, o RISE), os sete caminhos lado a lado, o parecer em dois tempos, os seis agentes no desenho, a IA por onde, o laboratório da RIEVO e a correção da resposta anterior |

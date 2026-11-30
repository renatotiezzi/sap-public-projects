# A arquitetura proposta

Versão 1.0 · 11/11/2026

A arquitetura que a revisão 2 propõe no lugar do crivo em quatro anéis: as peças da esquerda para a direita, o que é garantido, provado ou detectado, o que o cliente precisa configurar, e os blocos no formato do Mapa. É uma proposta: o `docs/ARQUITETURA.md` não foi alterado.

## 1. O que muda em relação à arquitetura 2.0

| Na 2.0 | Na proposta | Por quê |
|---|---|---|
| O Portão é a **porta única para máquina**; a rede fecha todo o resto | O Portão é a **porta dos agentes**. As integrações conhecidas seguem pelo caminho delas, com perfil vigiado | A porta única para toda máquina para a operação e não é configurável no RISE ([ERROS.md](ERROS.md), 1c) |
| O protocolo vai no **401** e na RFC 9728 | O protocolo é **condição do dado**: vai no resultado da ferramenta, na página de aceite e no `_meta` | O 401 não chega ao modelo ([ERROS.md](ERROS.md), 1b) |
| A extensão é "negociada na conexão" | A extensão é declarada **em cada pedido**; o aceite é um **recibo assinado** ligado à credencial | Não há mais `initialize` nem sessão ([ERROS.md](ERROS.md), 1a) |
| O **cofre** guarda as chaves técnicas do SAP | O Portão **propaga a pessoa**; o SAP cobra a autorização dela. O cofre guarda só as chaves de assinatura do Portão | A chave técnica apaga a pessoa e vira chave-mestra |
| A regra em **Cedar**, escrita num **app Fiori** | A regra num **arquivo versionado** (JSON), com uma tela simples depois | Menos peça antes de provar o coração |
| A **custódia por salto**: cada peça assina | A **custódia confirmada**: o provedor de IA, na conta do cliente, confirma o que recebeu | A assinatura do host é declaração; a confirmação do provedor é prova ([CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md)) |
| O dado sai inteiro, com o CPF escondido | O dado sai no **nível que a prova permite**: mínimo, pseudônimo, inteiro | O que não foi entregue não vaza |
| O limite é por chamada | O **orçamento acumulado** por pessoa, por host e por dia | A operação grande se divide em pequenas ([FUROS.md](FUROS.md), F14) |
| A Ronda lê tudo a cada 5 minutos e promete 15 | A Ronda lê o que o Raio-X achou ligado, e promete o que o piloto medir | Os 15 minutos não estão provados |
| Quatro anéis | **Três zonas**: a porta, o lado de dentro, o lado de fora | Cada zona tem uma palavra: garantido, provado, detectado |

## 2. As três zonas

1. **A porta (o Portão): o que é garantido.** Todo agente entra por ela, com a pessoa identificada. Sem o aceite da regra vigente, nada sai. O que sai é o mínimo do nível, dentro do orçamento, com rótulo.
2. **O lado de fora (depois da entrega): o que é provado.** O recibo do aceite, o atestado do host, e a confirmação da conta de IA do cliente de que o protocolo e o dado chegaram a ela.
3. **O lado de dentro (as outras portas do SAP): o que é detectado.** O Raio-X lista as portas e os registros; a Ronda lê os registros e acha o que entrou sem passar pela porta.

A regra do cliente manda nas três.

## 3. As peças, da esquerda para a direita

```esteira
titulo: A proposta da revisão 2, peça a peça
1. Quem pede | A pessoa | quem responde pelo pedido; entra com o login da empresa do cliente | parcial
1. Quem pede | O host · Speed Up, Claude Code, Copilot | o programa do agente; o Speed Up é o primeiro que obedece à extensão | falta
1. Quem pede | A conta de IA | para onde a conversa vai; a do cliente confirma o que recebe | falta
2. Regra do cliente | O documento do protocolo · modelo X | as regras em JSON, com versão e resumo; uma fonte só | falta
2. Regra do cliente | A política que o Portão avalia | gerada do mesmo documento; hoje é um YAML à parte | parcial
2. Regra do cliente | A lista de proibidos | a pessoa ou a chave marcada pelo dono, consultada em cada chamada | falta
3. Portão | A entrada · MCP por HTTP | o servidor MCP remoto, sem estado, na revisão 2026-07-28 | falta
3. Portão | Identidade · pessoa, host e chave | o token do login do cliente, preso ao Portão e, quando o host tem, a uma chave | parcial
3. Portão | O protocolo primeiro · o resultado da ferramenta | sem aceite, a resposta ao pedido de dado é o protocolo com o código de custódia | falta
3. Portão | O aceite · a página e o recibo | a pessoa aceita numa página do Portão; o Portão assina o recibo por versão | falta
3. Portão | A extensão · o protocolo do cliente | o host declara que carregou a regra e manda o atestado; sem ela, só as ferramentas do protocolo | falta
3. Portão | Digest da operação | normaliza os argumentos e calcula o sha256 do que vai ser feito | ok
3. Portão | Decisão · as três camadas | apresentar-se sempre; o comum passa e registra; o perigoso barra | parcial
3. Portão | O mínimo · classes e pseudônimos | cada campo sai inteiro, como pseudônimo, retido ou negado, pelo nível de custódia | parcial
3. Portão | O orçamento acumulado | registros, parceiros distintos e valor de escrita por pessoa, host e dia | falta
3. Portão | Aprovação · JWS Ed25519 | outra pessoa aprova a operação exata, presa ao digest | ok
3. Portão | O rótulo | cada entrega leva um código único, na linha e no _meta | falta
3. Portão | Propagação da pessoa | o Portão troca o token e chega ao SAP como a pessoa, nunca com chave-mestra | falta
4. SAP do cliente | S/4HANA · OData | os dados e as transações; cobra a autorização da pessoa | parcial
4. SAP do cliente | BTP e CPI | as subaccounts, os iFlows, os destinos e as chaves | parcial
4. SAP do cliente | HANA Cloud | o banco; nenhum SQL de agente, só pelas ferramentas do Portão | parcial
4. SAP do cliente | Joule e os agentes da SAP | agentes que rodam dentro do SAP e não passam pelo Portão: inventariados, não cobrados | falta
5. Custódia | O receptor de custódia | o servidor do cliente que o provedor de IA chama antes de cada inferência; vê o código e o rótulo | falta
5. Custódia | A conciliação | o que o Portão entregou contra o que a conta do cliente confirmou | falta
5. Custódia | A armadilha | o dado falso que avisa quando alguém usa; só em leitura em massa | falta
6. Registro nativo | Security Audit Log | no S/4, quem entrou, por qual canal; em arquivo ou em tabela | parcial
6. Registro nativo | Read Access Logging | no S/4, quem leu o campo que alguém configurou | parcial
6. Registro nativo | BTP Audit Log | no BTP e no CPI, quem implantou e quem mexeu em segredo; 90 dias | parcial
6. Registro nativo | A auditoria do HANA | quem conectou e, se a política pedir, o que leu | parcial
7. Ronda | Raio-X · as portas e os registros | lista as portas de máquina, os agentes da SAP ligados, as chaves e se cada registro está ligado | falta
7. Ronda | Os jobs | leem os registros ligados e acham padrão de máquina em usuário de pessoa, com grau de confiança | falta
7. Ronda | O alerta | poucos, com gravidade e dono; o prazo é o que o piloto medir | falta
8. Monitor | O painel | entregue e confirmado, quem aceitou, o que foi barrado, os achados, o botão de proibir | falta
9. Prova | Auditoria encadeada e ancorada | cada decisão gravada com o hash da anterior, assinada, com o resumo guardado fora do Portão | parcial
9. Prova | O recibo e o atestado | quem aceitou qual versão, e o que o host assinou que cobra | falta
```

O estado segue o código de hoje. "ok" ficou só onde os testes provam a lógica (com o SAP simulado); a auditoria caiu para "parcial" porque a cadeia quebra no reinício e não é ancorada ([ERROS.md](ERROS.md), seção 6).

## 4. Os caminhos

```esteira
titulo: Um agente chega pela primeira vez e pede um dado
1. Quem pede | O host | o agente chama a ferramenta de leitura | falta
3. Portão | Identidade | o token diz a pessoa; não há aceite da versão vigente | parcial
3. Portão | O protocolo primeiro | a resposta é o protocolo, com o código de custódia: nada do que foi pedido | falta
1. Quem pede | A pessoa | abre a página do Portão, lê as cinco linhas e aceita | falta
3. Portão | O aceite | o Portão assina o recibo: pessoa, host, versão | falta
5. Custódia | O receptor de custódia | a conta de IA do cliente confirma que o código chegou a ela, por aquela pessoa | falta
3. Portão | O mínimo | o nível sobe; o pedido volta e é atendido com pseudônimos e rótulo | falta
9. Prova | O recibo e o atestado | fica gravado: o protocolo foi entregue, aceito e visto na conta certa, antes do primeiro dado | falta
```

```esteira
titulo: Um host sem a extensão, no modo estrito
1. Quem pede | O host | um agente sem a extensão pede a lista de ferramentas | falta
3. Portão | A extensão | a lista traz só as ferramentas do protocolo | falta
1. Quem pede | O host | o agente tenta a ferramenta de dado mesmo assim | falta
3. Portão | A extensão | o erro padrão de capacidade ausente: não avança | falta
9. Prova | Auditoria encadeada e ancorada | fica gravado quem tentou, com qual host | parcial
```

```esteira
titulo: A regra muda de versão
2. Regra do cliente | O documento do protocolo | o dono publica a versão 4, com uma proibição nova | falta
1. Quem pede | O host | o agente pede um dado com o recibo da versão 3 | falta
3. Portão | O aceite | o recibo é de versão antiga e a mudança é material: novo aceite | falta
3. Portão | Aprovação | as aprovações pendentes da versão 3 caem | ok
1. Quem pede | A pessoa | aceita a versão 4 | falta
3. Portão | Decisão | o pedido segue pela regra nova | parcial
```

```esteira
titulo: O agente divide uma leitura grande em pequenas
1. Quem pede | O host | o agente lê um pedido por vez, centenas de vezes | falta
3. Portão | O orçamento acumulado | o total do dia passa do limite da regra | falta
3. Portão | Decisão | barra a partir dali e avisa o dono na hora | parcial
8. Monitor | O painel | o achado mostra a pessoa, o host e o total | falta
```

```esteira
titulo: O dado vai para a conta de IA errada
1. Quem pede | A conta de IA | o consultor usa a conta pessoal | falta
3. Portão | O protocolo primeiro | o protocolo sai com o código de custódia | falta
5. Custódia | O receptor de custódia | o código nunca aparece na conta do cliente | falta
3. Portão | O mínimo | o nível fica no mínimo: só agregados e pseudônimos | falta
5. Custódia | A conciliação | entregue e não confirmado: o alerta ao dono | falta
```

```esteira
titulo: Um robô usa o login de uma pessoa, por fora
1. Quem pede | O host | um script lê OData com o login de uma pessoa, sem passar pelo Portão | falta
4. SAP do cliente | S/4HANA | o S/4 aceita: o login é válido | parcial
6. Registro nativo | Security Audit Log | registra o logon e as chamadas | parcial
7. Ronda | Os jobs | padrão de máquina num usuário de pessoa, com grau de confiança | falta
7. Ronda | O alerta | o aviso ao dono, com a evidência | falta
8. Monitor | O painel | o dono decide: proibir a pessoa por MCP, ou marcar como falso alerta | falta
```

```esteira
titulo: O Raio-X das portas
4. SAP do cliente | BTP e CPI | as chaves de serviço, os destinos, os iFlows e os servidores MCP expostos | parcial
4. SAP do cliente | Joule e os agentes da SAP | o que está ligado e com que acesso | falta
6. Registro nativo | Security Audit Log | está ligado? em arquivo ou em tabela? cobre RFC e HTTP? | parcial
7. Ronda | Raio-X | cada porta com dono, uso esperado e risco; cada registro ligado ou não | falta
8. Monitor | O painel | o relatório do Raio-X: é o que se vende primeiro | falta
```

## 5. O quadro: garantido, provado, detectado

| Peça | Garantido | Provado | Detectado |
|---|---|---|---|
| Identidade | A pessoa | O host com chave | — |
| O protocolo primeiro e o aceite | Sem aceite, sem dado | Quem aceitou qual versão | — |
| A extensão | Sem ela, no modo estrito, só o protocolo | O que o host assinou | — |
| O mínimo, o orçamento, a aprovação, o proibido | Sim | — | — |
| A propagação da pessoa | O SAP cobra a autorização da pessoa | — | — |
| O receptor de custódia | Nega o pedido ao modelo, onde o provedor tem o gancho | A conta que recebeu o protocolo e cada rótulo | — |
| A conciliação | — | Entregue contra confirmado | A entrega nunca confirmada |
| A armadilha | — | — | O uso do dado falso |
| O Raio-X | — | — | As portas e os registros desligados |
| A Ronda | — | — | O agente por fora, com grau de confiança |
| Joule e os agentes da SAP | — | — | Só o inventário |
| O agente que opera a tela | — | — | Não |

## 6. O que o cliente precisa configurar

Em ordem de quem só compra o Raio-X até quem liga tudo.

| Para | O cliente faz | Quem, em geral |
|---|---|---|
| **Raio-X** | Autorização por escrito; um usuário só de leitura no S/4 e no BTP; acesso à Audit Log Retrieval API | Basis e segurança |
| **Ronda** | Ligar o que estiver desligado: Security Audit Log gravando em tabela e cobrindo HTTP e RFC; a auditoria do HANA; o RAL nos campos que importam | Basis; no RISE, parte por chamado |
| **Portão** | Um subaccount do BTP para o produto; a confiança com o provedor de identidade do cliente; o Cloud Connector com a propagação da pessoa (certificado de vida curta e `CERTRULE`), ou OAuth com asserção SAML no S/4; os serviços OData que os agentes podem usar | Basis, BTP e identidade |
| **A regra** | Escrever o protocolo: os ambientes, as classes de dado, os orçamentos, quem aprova | O dono do dado, com segurança e jurídico |
| **Fechar as outras portas** | Usuário de diálogo só com SSO e segundo fator, sem senha; chaves de serviço com dono e validade; o HANA Cloud sem "todos os IPs"; o ADT e as APIs fora do perfil de quem não precisa | Basis e segurança |
| **Custódia confirmada** | Uma organização Claude Enterprise do cliente; ligar o Inference hook apontando para o receptor; dar contas dessa organização aos consultores | TI e o dono do contrato de IA |
| **Proxy com DLP** (opcional) | Carregar a lista de rótulos no DLP que já existe | Rede |
| **Sala limpa** (opcional) | O ambiente em que o agente roda dentro do cliente | TI |

## 7. Como o ponto que aplica a regra se adapta ao cliente

A decisão (a regra, o recibo, o orçamento, o rótulo) é do produto. O ponto que a aplica pode ser:

- **O Portão do produto**, onde o cliente não tem nada na frente do SAP.
- **O SAP API Management ou o MCP Gateway do Integration Suite**, onde o cliente já tem: o Portão vira o serviço de decisão que a política do gateway consulta. Limite: o gateway precisa devolver o protocolo como resultado de ferramenta e suportar o pedido de entrada adicional; se não suportar, o aceite fica só na página. Não confirmado.
- **O gateway da própria SAP**, quando existir como produto: o produto entrega a regra e o cruzamento com os registros, que é o que a SAP não faz pelo lado do cliente.

## 8. O que ainda falta decidir

- [A ESCLARECER: as três camadas do sim e do não ([O_CORACAO.md](O_CORACAO.md), seção 5) substituem as duas decisões de 10/11?]
- [A ESCLARECER: o modo padrão da extensão num cliente novo é o estrito (só o Speed Up trabalha) ou o compatível (qualquer host, no nível mínimo)? A recomendação é o compatível.]
- [A ESCLARECER: o produto exige a conta Claude Enterprise do cliente para o nível "confirmado", ou aceita outros provedores com confirmação atrasada?]
- [A ESCLARECER: a S/4HANA Cloud Public Edition entra no primeiro ano? Ali não há Cloud Connector nem `CERTRULE` do cliente; a propagação da pessoa é pelos arranjos de comunicação. Não estudado nesta revisão.]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A arquitetura proposta pela revisão 2: as três zonas, as peças, sete caminhos, o quadro do garantido, provado e detectado, e o que o cliente configura |

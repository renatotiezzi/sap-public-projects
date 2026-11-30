# A arquitetura — AI Governance for SAP

Versão 2.0 · 10/11/2026

O desenho-alvo do produto: **o crivo**, para que nenhuma máquina entre no SAP do cliente sem passar por ele, por qualquer canal. Ele vem do [estudo do crivo](ESTUDO_DO_CRIVO.md), que traz as fontes. O porquê de cada peça está no [guia](GUIA.md); onde cada entrega está, no [status](STATUS.md). Este documento é a fonte do **Mapa** do projeto no Speed Up (`docs/mapa/mapa.config.json`).

O estado de cada peça: `ok` existe e foi testada; `parcial` existe e falta parte; `falta` ainda não existe.

## O crivo em quatro anéis

Nenhum controle do SAP cobre sozinho todos os canais e ainda barra. Por isso o crivo tem quatro anéis, e cada um cobre o que o outro não vê:

1. **A porta única para máquina: o Portão.** Todo agente que fala com o SAP passa por ele. Na primeira vez, ele não entrega o dado: entrega o protocolo do cliente. Depois deixa passar e alerta, e barra só o proibido e o suspeito ([as decisões de 10/11](decisoes/README.md)).
2. **A porta fechada para o resto.** A rede e as chaves fazem do Portão a única entrada: o HANA Cloud só aceita o IP dele, o Web Dispatcher e o Cloud Connector só deixam passar o que vem dele, e as chaves técnicas moram só no cofre dele.
3. **O registro nativo de cada sistema.** O que ainda entrar por outro caminho (uma pessoa no SAP GUI, um login de pessoa usado por um robô) fica registrado pelo próprio SAP: o Security Audit Log, o RAL, o registro do BTP e do CPI, a auditoria do HANA. O Raio-X confere primeiro se esses registros estão ligados: registro desligado é o primeiro achado.
4. **A Ronda: os jobs que leem tudo em minutos.** A cada 5 minutos, ela lê os registros, reconhece o padrão de agente, compara com as regras e manda o alerta. O alvo é 15 minutos, e o limite é uma hora.

E **as regras do cliente** mandam nos quatro: escritas uma vez no app Fiori, elas viram o Cedar que o Portão avalia, o protocolo que o agente lê e o critério da Ronda.

## As peças, da esquerda para a direita

```esteira
titulo: O produto, peça a peça
1. Agentes | Claude, Copilot, Joule e scripts | quem pede ao SAP em nome de uma pessoa | ok
2. Regra do cliente | O app Fiori das regras | o cliente escreve ali todas as regras e marca quem é proibido por MCP; é o lugar único delas | falta
2. Regra do cliente | A política em Cedar · o que o Portão avalia | gerada do app: permit e forbid, o forbid vence; hoje em YAML no Portão | parcial
2. Regra do cliente | O protocolo do cliente · o que o agente lê | gerado do mesmo app, em JSON, publicado no endereço do Portão | falta
3. Portão | O protocolo primeiro · 401 e RFC 9728 | ao agente desconhecido, a primeira resposta é o protocolo, não o dado; o aceite libera o escopo de leitura | falta
3. Portão | Identidade · sub, client_id e act | separa a pessoa do agente pelo token; a assinatura HTTP do agente confirma a chave | parcial
3. Portão | Digest da operação | normaliza os argumentos e calcula o sha256 do que vai ser feito | ok
3. Portão | Decisão · AuthZEN | pergunta à política: deixa e alerta, ou barra só o proibido e o suspeito | parcial
3. Portão | Obrigações | esconde o campo sensível e limita os registros da resposta | ok
3. Portão | Aprovação · JWS Ed25519 | quando o cliente exige, a aprovação humana presa ao digest | ok
3. Portão | Motor comportamental | o padrão de robô num usuário de pessoa: suspeito, barra e pede step-up | ok
3. Portão | O cofre das chaves | as chaves técnicas do SAP moram só aqui | falta
4. Porta fechada | A lista de IPs do HANA Cloud | só o IP do Portão abre conexão SQL | falta
4. Porta fechada | Web Dispatcher e Cloud Connector | o HTTP e o RFC de fora só passam vindos do Portão | falta
4. Porta fechada | UCON · a lista de RFC | só as funções RFC liberadas podem ser chamadas de fora | falta
5. SAP do cliente | S/4HANA · OData e RFC | onde estão os dados e as transações | parcial
5. SAP do cliente | BTP e CPI | as subaccounts, os iFlows, os destinos e as service keys | parcial
5. SAP do cliente | HANA Cloud | o banco, por SQL | parcial
6. Registro nativo | Security Audit Log | no S/4, quem entrou, por qual canal, e as chamadas RFC | parcial
6. Registro nativo | Read Access Logging · RAL | no S/4, quem leu campo sensível, em qualquer canal, inclusive OData | parcial
6. Registro nativo | BTP Audit Log | no BTP e no CPI, quem implantou, leu payload ou mexeu em segredo, com o IP; 90 dias | parcial
6. Registro nativo | A auditoria do HANA | quem conectou, de que programa e de que IP | parcial
7. Ronda | Raio-X · o inventário | os registros ligados ou não, as instâncias sem uso, as integrações de teste mortas, os usuários errados, os jobs de usuário de diálogo, as chaves fora do cofre | falta
7. Ronda | Os jobs · a cada 5 minutos | leem os registros, reconhecem o agente e comparam com as regras | falta
7. Ronda | O alerta · e-mail | sai em até 15 minutos, no máximo uma hora, para o dono da regra | falta
8. Work Zone | O monitor · o tile | os achados com dono, o que foi barrado e o botão de proibir por MCP | falta
9. Prova | Auditoria encadeada | cada decisão do Portão gravada com o hash da anterior | ok
9. Prova | Custódia · por salto | cada componente que colabora assina para onde entregou o dado | falta
```

## Os caminhos

Cada caminho é um cenário do Mapa: escolher um acende as peças por onde ele passa.

```esteira
titulo: Um MCP chega pela primeira vez
1. Agentes | Claude, Copilot, Joule e scripts | um MCP vem buscar dados de cliente | ok
3. Portão | Identidade | o Portão não conhece aquele agente | parcial
3. Portão | O protocolo primeiro | a resposta é um 401 com o endereço do protocolo: nada do que ele pediu | falta
2. Regra do cliente | O protocolo do cliente | o agente lê: o que o cliente permite, o que alerta e o que é proibido | falta
1. Agentes | Claude, Copilot, Joule e scripts | o agente aceita a versão do protocolo e volta autenticado | ok
3. Portão | Decisão | com o aceite, o escopo de leitura sai; o pedido segue a regra | parcial
5. SAP do cliente | S/4HANA | a leitura acontece | parcial
9. Prova | Auditoria encadeada | fica gravado que o agente recebeu e aceitou o protocolo antes do dado | ok
```

```esteira
titulo: Um agente pede uma leitura que o cliente permite
1. Agentes | Claude, Copilot, Joule e scripts | o vendedor pede ao Claude o saldo de um cliente | ok
3. Portão | Identidade | o token diz: a pessoa é o vendedor, o agente é o Claude | parcial
3. Portão | Digest da operação | a leitura vira um digest | ok
3. Portão | Decisão | a política diz deixar, com a obrigação de esconder o CPF | parcial
3. Portão | O cofre das chaves | o Portão usa a chave técnica dele; o agente nunca a vê | falta
5. SAP do cliente | S/4HANA | a leitura acontece | parcial
3. Portão | Obrigações | o CPF sai da resposta antes de voltar ao agente | ok
9. Prova | Auditoria encadeada | fica gravado quem, qual agente, o quê e o que foi escondido | ok
```

```esteira
titulo: Um agente faz algo fora da regra
1. Agentes | Claude, Copilot, Joule e scripts | um agente muda o limite de crédito de um cliente, o que a regra não permite a agente | ok
3. Portão | Identidade | o token mostra a pessoa e o agente | parcial
3. Portão | Decisão | não é proibido nem suspeito: deixa passar | parcial
5. SAP do cliente | S/4HANA | a mudança acontece | parcial
7. Ronda | O alerta | em minutos, o e-mail ao dono da regra | falta
8. Work Zone | O monitor | o achado aparece com quem, qual agente e o quê | falta
2. Regra do cliente | O app Fiori das regras | o dono marca aquele agente como proibido por MCP | falta
3. Portão | Decisão | dali em diante, o mesmo agente é barrado | parcial
9. Prova | Auditoria encadeada | o pedido, o alerta, a marca de proibido e o barrar ficam encadeados | ok
```

```esteira
titulo: Alguém tenta entrar por fora do Portão
1. Agentes | Claude, Copilot, Joule e scripts | alguém liga um MCP no notebook direto no HANA Cloud | ok
4. Porta fechada | A lista de IPs do HANA Cloud | o IP do notebook não está na lista: a conexão nem abre | falta
6. Registro nativo | A auditoria do HANA | a tentativa fica registrada, com o IP | parcial
7. Ronda | Os jobs | a Ronda lê a tentativa e acha a chave usada | falta
7. Ronda | O alerta | o e-mail diz quem tentou, de onde e com qual chave | falta
8. Work Zone | O monitor | o achado aparece, com o botão de proibir e o de cortar a chave | falta
```

```esteira
titulo: Um robô usa o login de uma pessoa
1. Agentes | Claude, Copilot, Joule e scripts | um script usa o login de diálogo de uma pessoa para ler OData no S/4 | ok
5. SAP do cliente | S/4HANA | o S/4 aceita, porque o login é válido | parcial
6. Registro nativo | Security Audit Log | registra o logon e as chamadas | parcial
6. Registro nativo | Read Access Logging | registra os campos sensíveis lidos | parcial
7. Ronda | Os jobs | centenas de leituras em 2 minutos às 23h: padrão de agente num usuário de pessoa | falta
7. Ronda | O alerta | o e-mail sai em minutos | falta
8. Work Zone | O monitor | o achado mostra quem, quando, o quê e a regra quebrada | falta
```

```esteira
titulo: O Raio-X do ambiente
5. SAP do cliente | BTP e CPI | as subaccounts, os iFlows, as service keys e os jobs do cliente | parcial
6. Registro nativo | Security Audit Log | o Raio-X confere se está ligado e cobrindo RFC e HTTP | parcial
7. Ronda | Raio-X | lê só, pelo Speed Up: o registro desligado, a integração de teste sem mensagem há 90 dias, o job de usuário de diálogo, a chave fora do cofre | falta
8. Work Zone | O monitor | cada achado com o dono, a gravidade e o que fazer | falta
```

## O que ainda falta decidir

- [A ESCLARECER: quando a Ronda acha uma chave usada fora do Portão, cortar a chave (revogar a service key, bloquear o usuário) é sempre ação de uma pessoa, ou o cliente pode deixar automático para o suspeito?]
- [A ESCLARECER: na S/4HANA Cloud Public Edition não há Web Dispatcher, SICF nem UCON do cliente; ali o crivo é só o Portão, a chave no cofre e a leitura do Security Audit Log pelo OData. Confirmar o cenário de comunicação (SAP_COM_0750) num sistema real.]
- [A ESCLARECER: o produto lê o inventário do SAP AI Agent Hub, se ele tiver API, para somar o declarado ao achado.]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 10/11/2026 | O desenho inicial: as sete partes e os quatro caminhos |
| 1.1 | 10/11/2026 | As duas decisões de 10/11: o Portão alerta em minutos e só barra o proibido e o suspeito; o app Fiori das regras; o caminho do MCP que chega pela primeira vez e leva o protocolo |
| 2.0 | 10/11/2026 | O desenho-alvo do crivo, a partir do [estudo](ESTUDO_DO_CRIVO.md): os quatro anéis (o Portão, a porta fechada, o registro nativo, a Ronda), o protocolo pelo 401 e pela RFC 9728, a regra em Cedar e em JSON, o cofre das chaves e dois caminhos novos: quem tenta entrar por fora e o robô com login de pessoa |

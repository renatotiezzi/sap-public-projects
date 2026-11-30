# O coração: como eu faria

Versão 1.0 · 11/11/2026

Como a revisão 2 desenharia o coração do produto do zero: a identificação, a entrega do protocolo sempre, o "não avança sem aceitar", a cobrança das rédeas, o que roda onde, e o que é garantido, o que é provado e o que é só detectado.

## 1. A ideia em uma frase

**O dado do cliente só sai do SAP para uma máquina por uma porta que conhece a pessoa, exige o aceite da regra vigente, entrega o mínimo que o nível de prova permite, e marca o que entregou.** Tudo o mais (as outras portas, o que acontece depois da entrega) o produto detecta e prova, e diz com todas as letras que não impede.

As três palavras do produto, e nunca uma no lugar da outra:

| Palavra | Quer dizer | Exemplo |
|---|---|---|
| **Garantido** | Não acontece, porque quem decide é uma peça que o cliente controla | Sem aceite, o Portão não entrega |
| **Provado** | Pode acontecer, e fica uma prova que aponta quem | O aceite assinado; a isca vista na conta errada |
| **Detectado** | Pode acontecer, e há uma chance, menor que 100%, de alguém ser avisado | O robô com o login de uma pessoa |

## 2. A identificação

Três identidades, com firmeza diferente. O produto mostra as três separadas e nunca as funde em "o agente".

| Quem | De onde vem | Firmeza |
|---|---|---|
| **A pessoa** | O login da empresa do cliente (SSO com segundo fator); no token, o `sub` | Firme |
| **O host** (o programa: Speed Up, Claude Code) | Num cliente confidencial ou com chave cadastrada: a chave. Num cliente público: o que ele declara | Firme só com chave; senão, declarado |
| **A conta de IA** (para onde a conversa vai) | A confirmação do provedor: o código único visto na conta empresarial do cliente | Firme onde o provedor tem o gancho; senão, desconhecida |

As regras de decisão:

1. **Sem pessoa, sem nada.** Não há acesso de agente anônimo nem com usuário técnico compartilhado. Um agente autônomo (sem pessoa na frente) tem um dono nomeado e uma chave própria, e é tratado como host confidencial.
2. **A regra nunca decide pelo nome do host.** Decide pela pessoa, pela chave cadastrada e pela conta confirmada. O nome serve para o relatório.
3. **O bloqueio prende a pessoa e a chave.** "Proibido por MCP" marca a pessoa (todas as entradas de máquina dela) ou a chave do host.
4. **O que entra por fora do Portão é identificado por evidência**, com o grau escrito ao lado: confirmado (o IP é de um provedor de IA), provável (padrão de máquina num usuário de pessoa), possível (volume fora da linha de base).

## 3. O protocolo sempre

"Sempre" tem dois sentidos, e o produto só promete o primeiro.

- **Sempre, pela porta de máquina: garantido.** O protocolo é condição do dado dentro do próprio Portão. Não há pedido de dado que seja atendido sem o registro do aceite da versão vigente. Não depende de o host ler um cabeçalho, chamar a descoberta ou obedecer a um link.
- **Sempre, por qualquer porta: não existe.** Quem entra com o login de uma pessoa pela tela não recebe protocolo nenhum. Ali o produto detecta.

O protocolo chega por **quatro canais ao mesmo tempo**, porque nenhum, sozinho, chega a todo host:

| Canal | Chega a quem | É obrigatório para o host? |
|---|---|---|
| O resultado da ferramenta de dado antes do aceite (o texto do protocolo, com `isError`) | Ao modelo | A especificação diz "SHOULD" |
| A página de aceite, por elicitação de URL | À pessoa | Depende de o host ter elicitação; sem ela, o endereço vai no texto |
| O `instructions` e a extensão no `server/discover` | Ao host e ao modelo | Não |
| O `_meta` de cada resposta (a versão e o digest) | Ao host | Não |

O primeiro canal é o que sustenta a promessa: **a resposta ao primeiro pedido de dado é o protocolo**. É exatamente a decisão do Renato de 10/11, só que pelo lugar certo (o resultado da ferramenta), não pelo 401.

## 4. O "não avança sem aceitar"

Um registro no Portão, por pessoa, por host e por versão. Sem ele, as ferramentas de dado não entregam.

1. **A pessoa aceita** numa página do Portão, com o login da empresa. Cinco linhas, um botão. O host não vê a página.
2. **O Portão assina o recibo** (pessoa, host, versão, digest, hora, nível).
3. **O host que tem a extensão atesta** que carregou a regra como configuração, e assina com a chave dele.
4. **Cada pedido é conferido** contra a versão vigente. Mudou de forma material: novo aceite.

O que isso garante e o que não:

- **Garantido:** nenhum dado sai pelo Portão para uma pessoa que não aceitou a versão vigente.
- **Provado:** a pessoa X aceitou a versão N às tantas horas; o host Y assinou que cobra as obrigações A, B e C.
- **Não garantido:** que a pessoa leu; que o host cumpre o que assinou; que o modelo obedece ao texto.

O desenho completo, com as mensagens, está em [O_MCP_JA_TEM.md](O_MCP_JA_TEM.md).

## 5. As três camadas do sim e do não

As duas decisões de 10/11 e o código dizem três coisas diferentes ([ERROS.md](ERROS.md), seção 4). A proposta que junta as três:

| Camada | A regra | Por quê |
|---|---|---|
| **1. Apresentar-se** | Sem pessoa identificada e sem aceite da versão vigente, **não entra**. Sempre | Não é "barrar": é a porta. É a decisão "leva primeiro o protocolo" |
| **2. Dentro, o comum** | Leitura de dado público e interno, dentro do orçamento: **passa e registra**; o que sai do esperado **alerta** | É a decisão "não barra por padrão" |
| **3. Dentro, o perigoso** | **Barra**: o que o cliente marcou proibido; o suspeito; o dado acima do nível de custódia; a escrita sem aprovação onde a regra pede; o orçamento estourado | É o "barra só o proibido e o suspeito", com o "proibido" escrito |

[A ESCLARECER: o Renato confirma as três camadas? Em especial: a escrita em produção começa proibida para agente, e o cliente abre o que quiser, ou começa com aprovação?]

## 6. A cobrança das rédeas

O que o Portão cobra sozinho, em cada chamada:

| Rédea | Como | No código hoje |
|---|---|---|
| O ambiente | Um Portão por ambiente; o token vale para um só | existe |
| A operação | O catálogo do Portão diz o que cada ferramenta faz; ferramenta desconhecida não passa | existe |
| Os campos | Cada campo tem uma classe; a classe decide: inteiro, pseudônimo, retido, negado. Campo sem classe é confidencial | existe em parte (não há pseudônimo nem texto livre) |
| **O mínimo** | A resposta leva só o que a pergunta precisa: agregado no lugar de linhas quando dá, pseudônimo no lugar de CPF e nome | falta |
| **O orçamento acumulado** | Por pessoa, por host, por dia: registros, parceiros distintos, valor das escritas | falta (o limite é por chamada) |
| A aprovação | Outra pessoa aprova a operação exata, presa ao digest | existe |
| A regra de negócio do SAP | A identidade da pessoa é propagada: o SAP cobra a autorização dela, como na tela | falta (hoje é usuário técnico) |
| O proibido | Lista consultada em cada chamada, mudada pelo monitor | falta |
| O suspeito | Sinais do próprio Portão (token de dois IPs, rajada, varredura de chaves) | falta (o detector não está ligado) |

O que o Portão **não** cobra, e o produto diz que não cobra: o que o host faz com o dado depois. Para isso, três respostas, em ordem de força: **entregar menos** (o que não foi, não vaza), **provar para onde foi** (a custódia confirmada pelo provedor) e **detectar a saída** (a isca). Em [CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md).

### O pseudônimo: a peça que mais reduz o vazamento

O modelo quase nunca precisa do CPF verdadeiro nem do nome verdadeiro para fazer o trabalho. O Portão troca cada valor pessoal por um pseudônimo estável dentro da sessão (`pn_8f3a`), guarda a tabela de troca e, quando o agente pede uma escrita com o pseudônimo, troca de volta antes de mandar ao SAP. O provedor de IA, o notebook e a transcrição só veem pseudônimos. Se vazar, vazou `pn_8f3a`.

Os limites: não cobre texto livre, não cobre o valor de negócio (preço, quantidade), e a combinação de campos comuns pode identificar alguém. Por isso é uma classe de dado, não a solução inteira.

## 7. O que roda onde

| Peça | Onde | Por quê |
|---|---|---|
| **O Portão** (servidor MCP por HTTP, aplicação da regra, recibo, rótulos) | No BTP **do cliente**, uma instalação por cliente | O dado e as chaves não passam pela RIEVO |
| **O serviço de aceite e de aprovação** | No BTP do cliente, separado do Portão, com o login do cliente | Quem aprova não pode ser quem pede |
| **A regra** (o documento e a política) | No Portão; escrita primeiro num arquivo versionado, depois num app | Um lugar só |
| **A propagação da pessoa** | Do Portão ao S/4 pelo Cloud Connector (certificado de vida curta) ou por OAuth com asserção SAML | O SAP continua cobrando a autorização da pessoa |
| **O receptor da custódia** (o servidor que o Inference hook chama) | No BTP do cliente | Recebe a transcrição: não pode sair do cliente |
| **A Ronda e o Raio-X** (leitura dos registros) | No BTP do cliente, com usuário só de leitura | Vigiar pessoas exige o menor acesso possível |
| **O monitor** | Um app no BTP do cliente; o tile do Work Zone vem depois | — |
| **O host que obedece** (o Speed Up) | No notebook de quem trabalha | É a única peça fora do cliente, e é a única em que ele não manda |
| **A RIEVO** | Entrega o pacote e as atualizações; **não tem acesso** ao dado nem ao registro | LGPD e confiança |

O servidor MCP **nunca** roda no notebook em produção. O que existe hoje (`mcp_server.py`, stdio, token em variável de ambiente) é o modo de desenvolvimento.

Com o Portão fora do ar: os agentes param; as pessoas e as integrações seguem, porque não passam por ele.

## 8. O quadro do coração

| Promessa | Garantido | Provado | Detectado | Fora do alcance |
|---|---|---|---|---|
| **1. Identificar** | A pessoa de todo acesso pelo Portão | O host com chave; a conta de IA confirmada pelo provedor | O agente com login de pessoa, por padrão de uso, com grau de confiança; as portas de máquina, pelo Raio-X | O agente que opera a tela; a pessoa que copia e cola |
| **2. Protocolo e aceite** | Nenhum dado pelo Portão sem o aceite da versão vigente | Quem aceitou, o quê, quando; o que o host assinou; que o protocolo entrou na conta de IA (o código único visto pelo provedor) | Quem usa IA por fora, sem protocolo | Que a pessoa leu; que o modelo obedece |
| **3. Rédeas e vazamento** | Ambiente, operação, campos, mínimo, orçamento, aprovação, proibido | Para qual conta de IA o dado foi, onde o provedor confirma; a cadeia de quem recebeu | A isca na rede do cliente, na conta empresarial, em uso na internet | A cópia para fora depois da entrega; a foto da tela |

**A resposta à pergunta do Renato:** o coração fica de pé com ressalvas. A promessa 2, do jeito que ele descreveu, se cumpre por inteiro **pela porta de máquina**, e isso é mais do que qualquer produto do mercado entrega. A promessa 1 se cumpre para a pessoa, e para o programa só com chave. A promessa 3 se cumpre no que o Portão cobra, e daí em diante vira prova e detecção. Não existe 100%, e o produto fica mais forte dizendo isso.

**As frases para a venda:**

- "Nenhum agente recebe um dado seu sem que uma pessoa identificada tenha aceito a sua regra."
- "O que passa pela porta é garantido. Para onde foi, a gente prova. O que sai por fora, a gente acha."
- "O que não foi entregue não vaza: por isso o agente recebe o mínimo."

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | O desenho do coração da revisão 2: as três identidades, os quatro canais do protocolo, o aceite, as três camadas, as rédeas e o quadro do garantido, provado e detectado |

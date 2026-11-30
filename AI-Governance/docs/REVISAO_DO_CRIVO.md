# A revisão do crivo

Versão 1.2 · 11/11/2026

As revisões do [desenho-alvo](ARQUITETURA.md) (a arquitetura 2.0) e a resposta à pergunta do coração do projeto. Cada revisão diz quem revisou, o que achou e o que se aceitou. Nada daqui muda a arquitetura sozinho: o que for aceito entra nela, e o que for decisão do Renato entra em [decisões](decisoes/README.md).

## Revisão 1 — Claude Fable 5.2, 10/11/2026

O Renato pediu: "revise o plano e encontre falhas ou melhorias... seu papel é apenas revisar e dar insights". O Fable revisou sem pesquisa nova, do que já sabia; o que ele marcou "a confirmar" precisa de fonte.

### As falhas graves

1. **A porta fechada contradiz o "nunca barra".** Se o Portão é a única entrada de máquina, as integrações do cliente (CPI, EDI, bancos, sistemas legados) passam por ele, e o Portão fora do ar para a operação. Proposta: o Portão cuida só de agentes; as integrações conhecidas ficam numa lista liberada, vigiadas pela Ronda.
2. **O cofre das chaves apaga a pessoa dentro do SAP.** Com a chave técnica do Portão, o SAP só vê "PORTAO": a autorização de cada pessoa deixa de valer, a segregação de funções quebra, e o cofre vira a chave-mestra do cliente. Proposta: propagação de identidade (principal propagation pelo Cloud Connector, OAuth SAML Bearer), e o SAP aplica a autorização da pessoa. A confirmar: o impacto na licença.
3. **O protocolo no 401 não chega ao modelo.** O cliente MCP trata o 401 sozinho e abre o login; o corpo não chega ao modelo, e o aceite de um agente não compromete ninguém. Proposta: a pessoa aceita as regras na tela de consentimento do OAuth, gravado no nome dela; o modelo recebe o protocolo nas instruções do servidor e no resultado da primeira ferramenta.
4. **O agente que opera a tela é invisível.** Um agente que usa o SAP GUI ou o Fiori pelo mouse parece uma pessoa em tudo; a detecção por volume também acusa Fiori, RPA e planilha. Proposta: linha de base por usuário e um nível de confiança em cada alerta. É um limite que o produto deve declarar.

### As falhas médias

5. **Os 15 minutos não estão provados:** o Security Audit Log em arquivo não se lê por tabela, o RAL é configurado campo a campo e gera volume, e a demora do log do BTP é desconhecida. Medir no piloto antes de prometer.
6. **Vigiar pessoas tem lei:** é monitoramento de funcionário, com base na LGPD e transparência; a Ronda vira um usuário com leitura ampla e precisa de privilégio mínimo e auditoria sobre ela mesma.
7. **No RISE, o cliente não manda na borda:** o Web Dispatcher é da SAP, por chamado; os apps CAP do cliente conectam direto ao HANA. Proposta: nenhum SQL de agente; ao HANA, só pelas ferramentas do Portão.
8. **"Proibido por MCP" precisa de alvo firme:** o nome do agente se troca em um minuto; o bloqueio prende a pessoa e a chave.

### As melhorias de estratégia

9. **Não construir outro gateway:** publicar as regras como políticas no API Management e no MCP Gateway anunciado pela SAP (clean core); o `sap-agent-guard` fica como referência e motor de decisão.
10. **O plano está invertido e otimista:** o guia manda começar pelo Raio-X e pela Ronda, mas a S1 começa pelo Portão; a S3 põe a extensão e o app do Work Zone em duas semanas.
11. **O desenho exagera o "ok":** as peças verdes só passaram com o SAP simulado; o honesto é "testado em simulação".

### A leitura do Claude Opus 5.5 sobre a revisão 1

- **Aceitos:** 1, 2, 3, 4, 5, 6, 7, 8, 10 e 11.
  - **No 1:** com o Portão fora do ar, o agente passa e alerta, coerente com a decisão de não barrar por padrão; a lista de proibidos fica guardada perto da porta.
  - **No 2:** é o ponto mais importante para a venda. A licença pesa menos do que parece, porque o modelo de acesso digital da SAP conta documento, não usuário (a confirmar).
  - **No 4:** o Raio-X confere se o scripting do SAP GUI está ligado e para quem (`sapgui/user_scripting`).
- **Aceito com ajuste: o 9.** A decisão (as regras e o motor) é nossa; o ponto que aplica a decisão se adapta ao cliente: uma política no API Management, o gateway da SAP quando existir de verdade, o nosso Portão onde não houver nada.
- **O que a revisão 1 não viu:**
  - **A segurança do próprio produto:** ele lê tudo, os alertas levam dado pessoal e o Portão guarda tokens; precisa do próprio modelo de ameaça.
  - **Onde ele roda:** a proposta é o BTP do cliente, com a RIEVO sem acesso aos dados.
  - **O cansaço de alerta:** pouco alerta e certeiro, com gravidade e ajuste por cliente.
  - **Provar em casa primeiro:** o Speed Up é o primeiro harness a obedecer, e o piloto roda no nosso ambiente.

[A ESCLARECER: o item 3 muda a decisão de 10/11 sobre o protocolo (quem aceita passa a ser a pessoa, na tela de consentimento; o agente recebe o protocolo nas instruções e na primeira ferramenta). O Renato ainda não respondeu.]

## O coração: identificar o MCP, entregar o protocolo sempre e garantir as rédeas

A pergunta do Renato, em 11/11/2026: "a gente conseguiu montar o coração do nosso projeto? uma forma que identifique o MCP e que ele receba o protocolo da empresa, sempre!! e garanta que ele vai seguir dentro das rédeas?"

A resposta do Claude Opus 5.5: no papel, sim; na prática, não, porque a parte nova não existe em código. Das três promessas, duas se garantem e a terceira só em parte.

1. **Identificar o MCP: dá.** Pelo token que nós emitimos: `sub` é a pessoa, `client_id` e `act` são o agente, e a assinatura HTTP confirma a chave quando houver. Sem token não entra. O bloqueio prende a pessoa e a chave, porque o nome do agente se troca.
2. **O protocolo sempre: dá, se o Portão for a única porta.** O "sempre" vem de não haver outro caminho (a porta fechada), não da boa vontade do MCP: a pessoa aceita no consentimento, e o agente recebe nas instruções e na primeira ferramenta. O furo: a pessoa que dá o próprio login a um robô não recebe o protocolo; a Ronda pega pelo rastro.
3. **As rédeas: em parte.**

| As regras | Exemplos | Garantido? |
|---|---|---|
| As que o Portão cobra sozinho | ambiente, operação, campos escondidos, volume, proibido, suspeito | sim: o pedido passa pelo Portão |
| As que só o agente pode cumprir | não copiar o dado, não mandar a outro provedor de IA, apagar a conversa | não: ninguém vê dentro do notebook; o produto prova, pelo aceite assinado, pela custódia e pela auditoria encadeada |

A frase para a venda: **"o que passa pelo Portão é garantido; o que sai dele é provado."**

| Peça | O que existe |
|---|---|
| O Portão: identidade, decisão, obrigações, auditoria | código, 73 testes, com o SAP simulado |
| O protocolo primeiro e o aceite | só no desenho |
| A porta fechada | só no desenho; é configuração no cliente |
| A propagação da pessoa até o SAP | só no desenho |
| A Ronda | só no desenho |

O próximo passo para o coração existir: um protótipo no Portão com o ciclo inteiro (o MCP conecta, recebe o protocolo, a pessoa aceita, o Portão cobra as regras), com o Speed Up como o primeiro agente a obedecer.

## A extensão e o vazamento: as respostas de 11/11/2026

As perguntas do Renato e as respostas do Claude Opus 5.5, na conversa de 11/11.

### A extensão: "este cliente segue o modelo X; enquanto o agente não aceitar, não avança"

A ideia do Renato: o MCP conecta, o ambiente diz "este cliente segue o modelo X" (uma página que o nosso MCP aceita), o agente entende e se adapta, e enquanto não fizer isso não avança. A resposta: dá, e é o desenho certo.

1. O agente conecta; o Portão anuncia que o ambiente exige a extensão `protocolo`, modelo X, versão 3 (o mecanismo de extensões do MCP, negociado na conexão; o A2A já recusa o agente sem a extensão obrigatória).
2. O agente sem a extensão só enxerga a ferramenta "ler o protocolo": nenhuma ferramenta de dado aparece.
3. O agente com a extensão carrega o modelo X, aceita a versão 3 com assinatura, e só aí as ferramentas de dado aparecem.
4. Cada pedido leva a versão aceita; se a regra virar a versão 4, ele para e aceita de novo.

- **Não avança sem aceitar:** garantido, porque quem tem o dado é o Portão.
- **Se adapta por dentro:** depende do host obedecer; o Speed Up é o primeiro, e por isso a publicação da extensão importa.

### O que já existe no padrão

| O que o Renato quer | No padrão? |
|---|---|
| Identificar a pessoa e o agente | sim: `sub` e `act` no token |
| A empresa dizer quem pode conectar | sim: Enterprise-Managed Authorization (o login da empresa decide) |
| O servidor publicar as regras | em parte: o `resource_policy_uri` da RFC 9728, um link que ninguém é obrigado a ler |
| O agente receber as regras como texto | em parte: o `instructions` |
| O agente carregar as regras como regra que obedece, com aceite assinado | não existe: é a extensão |

### O vazamento: a custódia sabe se o dado foi para a Anthropic?

**Não sozinha.** A custódia só sabe o que cada peça que participa assina. A assinatura do host ("mandei para a Anthropic, pela conta empresarial X") é declaração dele, e ninguém de fora confere. Se o host não participa, a custódia para no Portão.

**O check que funciona** cruza três registros que o cliente controla, ligados por uma isca:

1. **O Portão marca o que saiu.** Cada resposta leva uma isca única da sessão (um registro falso com um código que só aquela sessão recebeu), e o Portão grava a sessão, a pessoa, o agente, os registros e a isca.
2. **A rede do cliente vê para onde foi.** O proxy de saída com inspeção do tráfego cifrado e o DLP procuram a isca no que sai: a isca num envio para `api.anthropic.com` prova o destino, a máquina e a sessão.
3. **A conta empresarial do cliente na Anthropic mostra onde ficou.** O administrador do cliente tem o registro das conversas da própria organização; procurar a isca ali mostra a conversa e a conta. [A ESCLARECER: o nome e o alcance da API de compliance da conta empresarial da Anthropic.]

| Situação | Dá para conferir? |
|---|---|
| Notebook do cliente + conta empresarial do cliente | sim |
| Notebook da consultoria + conta empresarial do cliente | em parte: só a conta mostra |
| Notebook da consultoria + conta pessoal | não; a regra "só agente da conta empresarial" faz esse caso não receber dado |

**Existe solução 100%?** Não: o dado que chega a uma máquina fora do controle do cliente pode até ser fotografado da tela. O mais perto: o que passa é garantido, o que sai é o mínimo (mascarado, agregado, limitado), e se vazar a isca diz de onde saiu. As duas peças novas (a isca e o "entregar o mínimo") entram no desenho depois da revisão do Fable.

## Revisão 2 — Claude Fable 5.2, 11/11/2026

O Renato pediu a revisão de tudo, adversarial, com pesquisa em fonte primária e liberdade para mudar a arquitetura. O resultado está na pasta [docs/revisao-fable/](revisao-fable/README.md), um assunto por arquivo; nada do que segue muda a arquitetura sozinho.

**O veredito: o coração está de pé com ressalvas.**

1. A promessa 2 (o protocolo sempre e o "não avança sem aceitar") se cumpre por inteiro **pela porta de máquina**, desde que o protocolo vire condição do dado dentro do Portão. Os canais do desenho de hoje não chegam ao agente: o `initialize` foi removido do MCP e não há mais sessão; o 401 e o 403 são tratados pelo cliente.
2. A promessa 1 se cumpre para a pessoa; o nome do programa é declarado; o login de pessoa usado por robô, o agente que opera a tela e o Joule não passam pelo Portão.
3. A promessa 3 se cumpre no que o Portão cobra; depois da entrega vira prova e detecção. Não existe solução 100%.
4. O Portão não vê a conta de IA: a regra "só conta corporativa" só se confere pelo lado do provedor. A Anthropic tem a Compliance API e os Inference hooks (em tempo real) para a conta Enterprise; com eles, o caso "notebook da consultoria com a conta do cliente" passa de "em parte" para "sim".
5. O código tem defeitos reproduzidos: o limite de registros se fura com número negativo e com pedidos divididos, e a cadeia de auditoria quebra no reinício.

**O que a revisão 2 corrige nas respostas acima:** o item 3 da revisão 1 (o aceite na tela de consentimento do OAuth não existe no fluxo corporativo); "com o Portão fora do ar, o agente passa" (não passa: ele é o caminho); "negociado na conexão" e "só aí as ferramentas de dado aparecem" (a lista varia pela autorização, não pela conexão); e a tabela do check do vazamento.

**Onde ler:** [os erros](revisao-fable/ERROS.md), [os furos](revisao-fable/FUROS.md), [o que o MCP já tem e a extensão](revisao-fable/O_MCP_JA_TEM.md), [o coração](revisao-fable/O_CORACAO.md), [a custódia e o vazamento](revisao-fable/CUSTODIA_E_VAZAMENTO.md), [a arquitetura proposta](revisao-fable/ARQUITETURA_PROPOSTA.md), [o código](revisao-fable/CODIGO.md), [o plano](revisao-fable/PLANO.md) e [as melhorias](revisao-fable/MELHORIAS.md).

[A ESCLARECER: o que da revisão 2 o Renato aceita; as perguntas que esperam por ele estão no fim do [índice da pasta](revisao-fable/README.md).]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A revisão 1 (Fable), a leitura dela e a resposta do coração |
| 1.1 | 11/11/2026 | A extensão que não deixa avançar sem o aceite, o que já existe no padrão e o check do vazamento com a isca |
| 1.2 | 11/11/2026 | A revisão 2 (Fable): o veredito, o que ela corrige nas respostas anteriores e o link para a pasta docs/revisao-fable/ |

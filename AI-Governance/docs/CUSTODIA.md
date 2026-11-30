# Custódia de dados no retorno de ferramentas MCP

Nov 7, 2026 · @Renato Tiezzi

## Resumo

**Quando um agente de IA chama uma ferramenta MCP, o retorno sai do sistema corporativo e ninguém registra para onde ele foi.** Os padrões atuais respondem quem pode chamar a ferramenta e se aquela chamada é permitida. Nenhum responde a pergunta que a empresa faz depois: *onde está o meu dado agora?*

Este documento propõe **custódia de dados no retorno MCP**: cada salto que repassa o dado assina um registro dizendo de quem recebeu e para onde entregou. O último registro mostra exatamente onde a rastreabilidade termina. E o sistema de origem só entrega dado sensível a quem aceita estender a cadeia.

A proposta não é um protocolo novo. É uma extensão pequena, montada sobre o que já existe: o mecanismo de metadados do MCP, assinaturas no estilo do SCITT e IDs de correlação do W3C Trace Context.

## O problema

**O retorno de uma ferramenta MCP vira parte da conversa do agente, e a conversa vai para o provedor do modelo.** Num cenário comum, o caminho é:

```
sistema corporativo → MCP Server (notebook) → harness (notebook) → provedor de IA → infraestrutura interna do provedor
```

O sistema de origem só enxerga o primeiro salto. Para ele, a chamada parece uma chamada comum de API, feita com o usuário de uma pessoa. Ele não sabe que existe um agente, não sabe qual provedor recebeu o dado e não sabe se a conta era corporativa ou pessoal.

Na prática, em projetos SAP de grande porte, isso deixa a empresa cega em quatro pontos:

1. **Quem usa IA** nos seus sistemas, e com qual ferramenta.
2. **O que a IA alterou**, porque o log registra o nome da pessoa, não o agente.
3. **Para onde foram os dados** lidos pelo agente.
4. **Se o que foi entregue bate com o que foi pedido**, algo que normalmente só aparece no teste integrado ou no UAT, meses depois.

A custódia ataca o terceiro ponto diretamente e dá a base de evidência para os outros três.

## Por que importa

**O risco não é o provedor treinar modelos com o dado. É o dado sair do controle da empresa sem registro nem contrato.** Mesmo com treino desligado e retenção curta, o dado já foi parar num terceiro.

| Dimensão | O que está em jogo |
| --- | --- |
| Proteção de dados (LGPD) | Dado pessoal enviado a um provedor sem contrato com a empresa pode configurar compartilhamento e transferência internacional sem base definida. A empresa não consegue nem responder a um titular para onde o dado dele foi. |
| Contas pessoais de IA | Nas contas pessoais, o uso para treino depende de uma opção da própria conta, e a retenção pode chegar a 5 anos quando ela está ligada ([política de dados do Claude Code](https://code.claude.com/docs/en/data-usage)). Quem decide é o dono da conta, não a empresa dona do dado. |
| Dado parado no notebook | Ferramentas de agente guardam a transcrição das sessões localmente. No caso do Claude Code, em texto puro, por 30 dias por padrão. Dado corporativo fica num equipamento que a empresa pode não controlar. |
| Contratos | Contratos de consultoria têm cláusula de confidencialidade. Enviar código ou dado do cliente a um serviço externo pode violá-la, mesmo sem nenhum uso indevido depois. |
| Auditoria | Controles de TI pedem evidência de quem acessou e alterou o quê. Sem custódia, a evidência para no primeiro salto. |
| Qualidade de entrega | Em projetos de dezenas de milhões, um agente sem controle no ambiente de desenvolvimento gera dano que só aparece tarde, quando corrigir custa caro. |

Este documento não é parecer jurídico. Os pontos de LGPD indicam o risco; o enquadramento de cada caso depende do contrato e do fluxo de dados.

## O que existe e o que falta

**Os padrões de 2026 controlam a entrada da chamada. Nenhum controla a saída do dado.** A tabela mostra cada peça e o que ela não cobre.

| Padrão ou proposta | Responde | Não responde |
| --- | --- | --- |
| [MCP Enterprise-Managed Authorization](https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization) (extensão estável, 2026) | Quem pode acessar cada servidor MCP, decidido pelo IdP da empresa | O que acontece com o retorno |
| [AuthZEN 1.0](https://openid.net/authorization-api-1-0-final-specification-approved/) + [COAZ-MCP](https://openid.github.io/authzen/authzen-coaz-mcp-binding-1_0.html) (draft) | Se uma chamada específica é permitida | Para onde o resultado vai depois |
| [W3C Trace Context](https://www.w3.org/TR/trace-context/) | ID de correlação entre serviços | Sem assinatura nem destino; quem não coopera remove o ID |
| [MCPS](https://datatracker.ietf.org/doc/draft-sharif-mcps-secure-mcp/) (draft individual, ago/2026) | Quem enviou cada mensagem MCP, com assinatura e anti-replay | Para onde o dado segue |
| [SCITT para agentes](https://datatracker.ietf.org/doc/html/draft-emirdag-scitt-ai-agent-execution-00) (draft individual, abr/2026) | Registro assinado e encadeado das ações de um agente | Fluxo de dados entre saltos e destino declarado |
| [Audit context para MCP](https://github.com/modelcontextprotocol/modelcontextprotocol/discussions/2704) (discussão, mai/2026) | Motivo, modelo e provedor da chamada, informados pelo cliente | Não é assinado; registros assinados ficaram para outra proposta |

A lacuna é específica: **um registro assinado, por salto, dizendo para onde o retorno foi entregue**, e uma regra que condicione a entrega do dado a esse registro.

## A proposta: custódia por salto

**Cada componente que repassa o retorno de uma ferramenta assina um registro dizendo de quem recebeu e para onde entregou.** É o mesmo conceito de cadeia de custódia usado em perícia: ninguém prova o que aconteceu depois da última assinatura, mas todos sabem quem foi o último a ter a prova.

**Registro de custódia (rascunho):**

```json
{"custody_id": "cus-7f3a",
 "prev": "sha256:<hash do registro anterior>",
 "data_ref": "sha256:<hash do retorno, nunca o dado>",
 "from": "pep://sap-gw/QAS",
 "to": {"kind": "model_provider", "name": "anthropic",
        "account": "org:<id da organização>", "endpoint": "api.anthropic.com"},
 "signer": "spiffe://corp.example/agent/claude-code",
 "ts": 1762531200}
```

**Como funciona:**

1. O sistema de origem, ou o gateway na frente dele, emite o primeiro registro ao devolver o resultado.
2. Cada salto que repassa o retorno assina um novo registro, encadeado pelo hash do anterior.
3. O harness, ao enviar a conversa ao modelo, declara o destino: provedor, conta e endpoint.
4. A origem só entrega dado sensível a quem apresenta a cadeia e assume estendê-la.
5. Onde existe proxy corporativo, o destino observado é comparado com o declarado. Divergência vira prova assinada pelo próprio componente que declarou.
6. Uma sessão que pede dado sem custódia fica marcada como suspeita.

## O que a custódia garante e o que não garante

**A custódia não segue o dado para sempre. Ela prova onde o dado esteve e quem foi o último a tê-lo.** Prometer mais que isso seria falso, e quem compra segurança percebe.

| Garante | Não garante |
| --- | --- |
| Saber exatamente onde a rastreabilidade terminou, com quem e quando | O que o provedor de IA faz com o dado depois de receber; isso é assunto de contrato |
| Dado sensível só sai para quem aceita estender a cadeia | Proteger o dado de quem lê na tela e copia à mão |
| Uma declaração falsa de destino vira prova assinada, onde há proxy corporativo para comparar | Detectar a mentira fora da rede da empresa |
| Sessão que pede dado sem custódia fica visível como suspeita | Provar em que país o dado foi processado; o IP mostra a porta de saída, não o local do processamento |

As duas colunas juntas são o argumento: a custódia fecha o que a tecnologia consegue fechar e deixa explícito o que só contrato e menor privilégio cobrem.

## Princípios de desenho

1. **Quem define é o dono do dado, nunca o harness.** A empresa decide o que exige custódia, de quem e com qual destino aceito. O agente não amplia nem negocia essas regras.
2. **Sem custódia, sem dado sensível.** É isso que faz uma extensão opcional valer na prática: ninguém é obrigado a adotá-la, mas quem não adota não recebe.
3. **O registro nunca carrega o dado.** Carrega o hash do retorno. A cadeia pode ser guardada e auditada sem virar, ela mesma, um vazamento.
4. **Cada salto assina o que fez, não o que os outros fizeram.** A responsabilidade fica com quem repassou, inclusive pela declaração de destino.
5. **Usar o que já existe.** Transporte no `_meta` do MCP, assinatura COSE ou JWS, ancoragem opcional num log de transparência SCITT, correlação por `traceparent`.
6. **Falhar fechado.** Cadeia inválida, assinatura que não confere ou destino fora do aceito: o dado não sai.

## Próximos passos

Este é um rascunho aberto. Os próximos passos são:

1. **Implementação de referência** com um gateway que exige custódia na frente de um sistema SAP, um MCP Server que assina os registros e um painel que mostra onde cada cadeia terminou.
2. **Piloto** num ambiente de desenvolvimento real, com autorização formal do cliente, para medir quantos acessos hoje chegam sem nenhuma rastreabilidade.
3. **Proposta de extensão** pelo processo oficial de extensões do MCP, alinhada ao trabalho do SCITT para que a custódia não nasça isolada.

Comentários são bem-vindos, em especial de quem opera SAP em projetos grandes, de segurança da informação e de quem trabalha nos padrões citados.

## Referências

Consultadas em 07/11/2026.

- [MCP — The 2026-07-28 Specification](https://blog.modelcontextprotocol.io/posts/2026-07-28/)
- [MCP — Enterprise-Managed Authorization](https://modelcontextprotocol.io/extensions/auth/enterprise-managed-authorization)
- [OpenID AuthZEN Authorization API 1.0 Final](https://openid.net/authorization-api-1-0-final-specification-approved/)
- [COAZ-MCP Binding, Draft 1](https://openid.github.io/authzen/authzen-coaz-mcp-binding-1_0.html)
- [W3C Trace Context](https://www.w3.org/TR/trace-context/)
- [MCPS — draft-sharif-mcps-secure-mcp](https://datatracker.ietf.org/doc/draft-sharif-mcps-secure-mcp/)
- [SCITT — AI Agent Execution Profile, draft-emirdag](https://datatracker.ietf.org/doc/html/draft-emirdag-scitt-ai-agent-execution-00)
- [Notarized Agents: Receiver-Attested Confidential Receipts](https://arxiv.org/pdf/2606.04193)
- [Proposal: Standard audit context for AI-initiated MCP tool invocations](https://github.com/modelcontextprotocol/modelcontextprotocol/discussions/2704)
- [Claude Code — Data usage](https://code.claude.com/docs/en/data-usage)
- [Anthropic — IP addresses](https://platform.claude.com/docs/en/api/ip-addresses)

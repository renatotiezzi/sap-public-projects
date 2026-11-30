# A revisão 2 do projeto: o índice e o veredito

Versão 1.0 · 11/11/2026

O índice da revisão de tudo feita pelo Claude Fable 5.2 em 11/11/2026, como revisor adversarial e arquiteto: o veredito sobre o coração do projeto, a ordem de leitura e o que cada documento desta pasta traz.

## O veredito

**O coração está de pé com ressalvas.**

1. **A promessa 2 se cumpre por inteiro pela porta de máquina:** nenhum dado sai pelo Portão sem que uma pessoa identificada tenha aceito a regra vigente. Mas o desenho de hoje a entrega pelos canais errados (o 401 e a "conexão"), e nada disso existe em código.
2. **A promessa 1 se cumpre para a pessoa, não para o programa:** o nome do agente é declarado, e o que entra com o login de uma pessoa, pela tela ou pelo Joule, não passa pelo Portão.
3. **A promessa 3 se cumpre no que o Portão cobra** (ambiente, operação, campos, volume, aprovação), e daí em diante vira prova e detecção: **não existe solução 100%** contra o vazamento.
4. **O achado que mais muda o jogo:** a conta empresarial do cliente na Anthropic tem um gancho em tempo real (Inference hooks) que confirma, em qualquer notebook, que o protocolo e o dado chegaram à conta certa. Com ele, "só a conta corporativa" deixa de ser declaração e vira conferência.
5. **O próximo passo é um protótipo de 62 horas, em casa, com o SAP simulado**, que prova as dez cenas do coração antes de qualquer SAP real, app ou piloto.

## A ordem de leitura

| # | Documento | O que traz | Para quem tem 10 minutos |
|---|---|---|---|
| 1 | [O coração](O_CORACAO.md) | Como a revisão faria o coração: as três identidades, o protocolo como condição do dado, o aceite, as rédeas, e o quadro do garantido, provado e detectado | Ler este |
| 2 | [Os erros](ERROS.md) | O que está errado no desenho, no estudo, nas decisões, no plano e no código, com a fonte: o fim do `initialize`, o 401, o SAP, a identidade, o vazamento e os defeitos reproduzidos | Ler a seção 1 |
| 3 | [Os furos](FUROS.md) | As 22 formas de quebrar as três promessas, cada uma com o cenário, a gravidade e como fechar | Ler o quadro do fim |
| 4 | [A custódia e o vazamento](CUSTODIA_E_VAZAMENTO.md) | O que a custódia por salto resolve, o que cada provedor oferece de auditoria, a inspeção de tráfego, o aperto de mão de custódia e a resposta sobre a solução 100% | Ler as seções 1 e 8 |
| 5 | [O que o MCP já tem](O_MCP_JA_TEM.md) | O que o MCP e os padrões em volta já oferecem, o que falta, e o desenho exato da extensão, com as mensagens de exemplo | Ler a seção 2 |
| 6 | [A arquitetura proposta](ARQUITETURA_PROPOSTA.md) | As três zonas, as peças e os caminhos no formato do Mapa, o que é garantido, provado ou detectado, e o que o cliente configura | Ler as seções 1 e 2 |
| 7 | [O código](CODIGO.md) | O que o `sap-agent-guard` tem para cada promessa, com arquivo e função, o que está fraco e o que falta, na ordem | — |
| 8 | [O plano](PLANO.md) | A ordem de construção, o primeiro protótipo e o que muda em A001 a A007 | Ler a seção 2 |
| 9 | [As melhorias](MELHORIAS.md) | O produto em degraus, a venda, o preço, a LGPD, a segurança do produto, onde roda, o cansaço de alerta, a concorrência e os cortes | — |
| 11 | [A revisão 3: o produto inteiro e o roadmap (20/11/2026)](revisao-3-produto-e-roadmap-2026-11-20.md) | Os catorze erros e correções (os documentos que se contradiziam, o nome RIEVO no produto, o Raio-X que avisa demais, o bloqueio perigoso, a licença, a instalação num sistema só), as opções novas, o portão de qualidade e o roadmap corrigido | Ler o veredito e a seção 4 |
| 10 | [O Raio-X como produto (13/11/2026)](raiox-produto-2026-11-13.md) | A revisão do Raio-X no S/4 e do app: o veredito, as brechas (R11 isenta usuário técnico, app sem autorização, caminhos e funções que faltam, fonte cega, motor a cada leitura), a proteção contra cópia, as melhorias e os cenários de teste que faltam | — |

## Os cinco achados mais graves

1. **O protocolo não chega ao agente pelo caminho desenhado.** O `initialize` foi removido do MCP e não há mais sessão; o 401 e o 403 são tratados pelo cliente e o corpo não vai ao modelo. A arquitetura 2.0 e o item A004 ainda dependem disso. ([ERROS.md](ERROS.md), 1a e 1b)
2. **O Portão não sabe em que conta de IA o dado vai parar**, e os documentos tratam a regra "só conta corporativa" como se ele a cobrasse. Só o lado do provedor confirma. ([ERROS.md](ERROS.md), seção 3; [CUSTODIA_E_VAZAMENTO.md](CUSTODIA_E_VAZAMENTO.md), seção 5)
3. **O limite de dados se fura dividindo o pedido**, e no código também com um número negativo: 101 registros saíram com o limite em 50, e 50 leituras seguidas passaram. ([ERROS.md](ERROS.md), seção 6; [FUROS.md](FUROS.md), F14)
4. **A auditoria que sustenta a "prova" não se sustenta:** a cadeia quebra quando o processo reinicia, e alterar a última linha ou cortar o fim não é notado. ([ERROS.md](ERROS.md), seção 6)
5. **A identidade do agente é declarada, e o que não passa pelo Portão não tem protocolo nenhum:** o login de pessoa usado por robô, o agente que opera a tela, o Joule e os agentes da própria SAP. O produto precisa dizer isso por escrito. ([FUROS.md](FUROS.md), F01, F02, F03 e F05)

## Como a revisão foi feita

- **Lido:** todos os documentos do projeto, as três decisões, o plano e os sete itens, e o código inteiro do `sap-agent-guard`.
- **Conferido na fonte, em 11/11/2026:** a especificação 2026-07-28 do MCP (changelog, versionamento, descoberta, base, autorização, ferramentas, elicitação, extensões, a matriz de clientes, os Server Cards, o guia de SEP); a RFC 9728; o rascunho do ID-JAG; as extensões do A2A; a documentação do Claude Code (MCP e rede); a Compliance API, as transcrições de sessão, os Inference hooks e os IPs da Anthropic.
- **Conferido pela busca, sem abrir a página inteira:** os pontos do SAP (Security Audit Log, RAL, BTP Audit Log, HANA Cloud, Cloud Connector, acesso digital), a OpenAI, o Purview da Microsoft e o Vault do Google. Cada um está marcado "pela busca" onde aparece.
- **Rodado:** um script fora do repositório reproduziu cinco defeitos do código (o `top` negativo, a leitura sem identidade de agente, as 50 leituras seguidas, a cadeia de auditoria no reinício e a alteração da última linha).
- **Não feito:** nada foi testado num SAP, num provedor de identidade ou numa conta empresarial de IA de verdade. O aperto de mão de custódia é desenho sobre a documentação: o protótipo é que prova.
- **Não alterado:** nenhum outro arquivo do projeto, salvo a linha desta pasta no `README.md` e a seção "Revisão 2" no `docs/REVISAO_DO_CRIVO.md`.

## O que espera a resposta do Renato

Cada documento marca com `[A ESCLARECER: …]` o que é decisão dele. Os principais:

- As três camadas do sim e do não substituem as duas decisões de 10/11? ([O_CORACAO.md](O_CORACAO.md), seção 5)
- O modo padrão da extensão num cliente novo: estrito ou compatível? ([ARQUITETURA_PROPOSTA.md](ARQUITETURA_PROPOSTA.md), seção 8)
- A RIEVO tem, ou contrata, uma organização Claude Enterprise para testar o gancho de verdade? ([PLANO.md](PLANO.md), seção 2)
- O domínio da RIEVO para o identificador da extensão. ([O_MCP_JA_TEM.md](O_MCP_JA_TEM.md), seção 3.1)
- A ordem nova do plano e os itens novos (A008 a A012). ([PLANO.md](PLANO.md), seções 4 e 5)

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 11/11/2026 | A revisão 2: o veredito, a ordem de leitura, os cinco achados mais graves e como a revisão foi feita |
| 1.1 | 13/11/2026 | A revisão do Raio-X como produto, com o app no FLP |

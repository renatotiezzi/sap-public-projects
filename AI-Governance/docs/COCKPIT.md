# O cockpit do AI Governance: os apps e como cada um funciona

Entregável: A005

O desenho macro do cockpit: o que o gestor vê ao abrir, os apps que o compõem e como cada um funciona. Sai do [plano macro das frentes](PLANO_MACRO_DE_FRENTES.md). A versão visual está publicada em [Cockpit AI Governance](https://claude.ai/artifact/SwyBRxnWUjPYrmcw1sD5Fc) e é gerada deste arquivo. É uma proposta: só o Raio-X existe hoje, e a Central de Agentes está em construção.

## A ideia

- **Um lugar só.** Hoje, saber se o SAP está seguro pede um Basis abrindo dezenas de transações. O cockpit junta, cruza e diz em português.
- **Dentro do SAP do cliente.** Um tile no launchpad (FLP); cada app é um Fiori elements sobre RAP, instalado por uma ordem de transporte.
- **Um achado igual para todos os apps.** Todo app grava o mesmo tipo de achado: o módulo, a regra, a gravidade, o objeto (usuário, programa, ordem, iFlow…), o que aconteceu, o impacto, o que fazer, o dono, o prazo e o estado. É isso que deixa o cockpit somar tudo numa tela.
- **Primeiro ver, depois controlar.** Os apps nascem mostrando. Bloquear ou corrigir é uma opção que o cliente liga quando quiser.

## Como funciona, do dado ao corrigido

1. **A coleta:** um job por app, de hora em hora ou por dia, lê as fontes standard do SAP (tabelas, logs, estatística) e, quando ligado, o Jira e o CPI.
2. **As regras:** regras fixas, sem IA, decidem o que é achado e a gravidade. O cliente ajusta limites e exceções.
3. **O achado:** gravado na tabela comum, com o dono sugerido pela regra (o gestor do usuário, o dono do pacote, o responsável pela interface).
4. **O tratamento:** o dono marca "em tratamento", "risco aceito" (com justificativa e validade) ou corrige no SAP.
5. **A conferência:** a próxima coleta confere sozinha; o achado que sumiu vira "corrigido e conferido", com a data. Ninguém marca corrigido à mão.
6. **A evidência:** tudo fica guardado e vira o pacote do auditor.

## A tela inicial: o Cockpit

- **A nota de cada área**, de 0 a 100, com a seta do mês: IA, Acessos, Mudanças, Código, Basis, Integrações, Dados, Fraude, Licença.
- **O que fazer hoje:** os 10 achados mais graves, uma linha cada: o quê, quem, desde quando, o impacto e o próximo passo.
- **Os tiles dos apps**, cada um com o número que importa (ex.: "12 usuários com SAP_ALL", "4 ordens sem chamado").
- **Pergunte:** uma caixa para perguntar em português, respondida pela IA só lendo.

## Os apps

| App | A pergunta que responde | De onde lê | O que mostra | Estado |
|---|---|---|---|---|
| **Raio-X** | Que IA, robô ou pessoa está fazendo algo fora do comum? | SAL, estatística (STAD), USR02 | Achados por regra (R0 a R18) e por tipo de usuário; o dossiê e a lupa | No ar no S/4 de teste |
| **Central de Agentes** | Que agentes de IA existem, o que cada um pode e o que fez? | As tabelas da Central e o registro de cada chamada MCP | Os agentes, os perfis (pré-definidos e adaptados), o servidor MCP gerado, as chamadas permitidas e as barradas, e o bloqueio de quem sai do caminho | Em construção ([o desenho](CENTRAL_DE_AGENTES.md)) |
| **Acessos** | Quem pode demais, quem não devia mais poder e quem tem conflito? | USR02, AGR_USERS, UST04, AGR_1251, estatística | SAP_ALL e poderes críticos, conflitos de SoD, acesso nunca usado, usuários fantasmas e padrão, firefighter sem revisão | A fazer |
| **Mudanças** | Por que cada ordem subiu, quem fez, o que afeta e se foi testada? | E070, E071, TPALOG, SE06/SCC4, o log de tabelas; o Jira ou o ServiceNow | Cada ordem com o chamado e o GAP, o impacto antes de subir, as órfãs, as de emergência, produção aberta | A fazer |
| **Código Z** | Que programa da casa é perigoso, morto ou porta dos fundos? | TADIR, REPOSRC, a lista de uso (SCMON/SUSG), o ATC | Comando do SO, SQL dinâmico, falta de AUTHORITY-CHECK, `sy-uname` fixo, transação Z sem autorização, código morto, código escrito por IA | A fazer |
| **Integrações** | As integrações estão seguras, vivas e com dono? | O CPI (API e log de auditoria), SM59, STRUST | Quem implantou cada iFlow e o chamado, credencial em script, log com dado pessoal, certificado vencendo, RFC com senha, iFlow morto | A fazer |
| **Check-up da Basis** | A configuração de segurança do SAP está fechada? | RZ10/RZ11, SMGW (secinfo, reginfo), SICF, notas de segurança, a configuração do SAL | Uma nota por item contra a referência, o que falta e o porquê | A fazer |
| **Dados e LGPD** | Onde estão os dados pessoais e quem os leu ou baixou? | O dicionário (DD03L), o Read Access Logging, a estatística | O mapa dos dados pessoais, quem leu, os downloads em massa, o dado real fora de produção | A fazer |
| **Fraude** | Algum processo está sendo usado para desviar dinheiro? | CDHDR/CDPOS, LFA1/LFBK, BSEG/BSAK, EKKO | Banco do fornecedor trocado e pago, pagamento duplicado, fornecedor com a conta de funcionário, pedido alterado depois de aprovado | A fazer |
| **Licenças** | Pago a licença certa, e a IA está no caminho que a SAP permite? | USR02 (tipo), USMM, a estatística, o Raio-X | Usuário com licença cara que só consulta, documentos criados por IA e robôs, os caminhos fora da política de API da SAP | A fazer |
| **Auditoria** | O que mostro ao auditor, com prova? | Os achados de todos os apps | O pacote dos controles gerais de TI (acessos, mudanças, operação) do período, que não se altera | A fazer |

O app de administração do produto completa o conjunto: a licença, as regras ligadas e os limites, as exceções aprovadas e quem é dono de quê.

## As fases

A ordem mora no [plano](PLANO.md) (regravado em 20/11/2026): primeiro a fundação, o Raio-X utilizável e a Central de Agentes; depois o Cockpit mínimo e o Check-up; o piloto; e só então Acessos, Mudanças, Código Z e Integrações. Fraude, Licenças, Dados e LGPD, Auditoria e a caixa "Pergunte" ficam para mais tarde, sem data.

[A ESCLARECER: se o cockpit e os apps vão num launchpad só, com um catálogo e um papel por app, ou num app único com abas.]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 19/11/2026 | O desenho macro: a tela inicial, os onze apps, o achado comum, do dado ao corrigido, e as fases |
| 1.1 | 20/11/2026 | A Central de Agentes no lugar do Portão; as fases passam a morar no plano |

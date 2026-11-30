# AI Governance: o plano macro das frentes

Entregável: A008

O mapa de tudo o que o AI Governance pode atacar no SAP do cliente, além da IA: segurança, governança e as pontas soltas que o SAP não fecha sozinho. É uma proposta, para escolher a ordem; nada daqui foi construído, salvo o que diz "existe".

## O jeito de construir, que vale para todas as frentes

- **Dentro do SAP do cliente**, em ABAP, lendo o que o SAP já registra (tabelas standard, logs, estatística). Sem IA no motor: regras fixas, como o Raio-X.
- **Primeiro ver, depois controlar.** Cada frente nasce como detecção e relatório ("desligado"); bloquear ou corrigir só quando o cliente pedir.
- **O mesmo esqueleto:** coleta de hora em hora ou diária, achados gravados com a regra e a gravidade, app Fiori com abas, licença por instalação.
- **O que o SAP já vende e o nosso diferencial:** o SAP tem o GRC, o Enterprise Threat Detection e o Code Vulnerability Analyzer, caros, pesados e separados. O nosso é leve, instala por uma ordem de transporte, mostra em um app só e fala a língua do gestor.

## O que o SAP já tem, espalhado em mil transações

Quase tudo deste plano o SAP já registra. O problema é que está espalhado: para responder "o meu SAP está seguro?", um Basis experiente abre dezenas de transações, cruza na mão e interpreta. É caro, depende de quem sabe, e ninguém faz toda semana. O produto é **juntar, cruzar e dizer em português** o que hoje mora aqui:

| A pergunta do gestor | Onde o Basis procura hoje |
|---|---|
| Quem tem acesso demais? | SUIM, RSUSR002, RSUSR003, PFCG, SU01, SU53 |
| Quem usa o quê, de verdade? | ST03N, STAD, SM20 |
| O que mudou em produção? | SE06, SCC4, STMS, SE03, SCU3, CDHDR/CDPOS |
| O gateway e os RFC estão fechados? | SMGW, SM59, RZ10, RZ11, SNC |
| Que serviços estão abertos para a internet? | SICF, SMICM |
| Faltam correções de segurança? | SNOTE, System Recommendations, a versão do kernel |
| O que roda sozinho e com que usuário? | SM37, SM36, SM50, SM66 |
| Os certificados estão vencendo? | STRUST, o keystore do CPI |
| A auditoria está ligada? | RSAU_CONFIG, SM19/SM20, SCU3, o Read Access Logging (SRALMANAGER) |
| Quanto pago de licença, e se posso pagar menos? | USMM, SLAW, SU01 (tipo de usuário) |
| O código Z é seguro? | SE38, SE80, SCI/ATC, a lista de uso (SCMON, SUSG) |

Cada frente abaixo transforma um bloco dessa tabela em achados prontos, com a gravidade, o dono e o que fazer, sem precisar de um Basis olhando cada transação.

## As frentes

### 1. A IA no SAP (existe)

| Produto | O que faz | Estado |
|---|---|---|
| Raio-X | Detecta IA, MCP, robôs e comportamento suspeito | No ar no S/4 de teste |
| Portão | O gateway: a IA só faz o que o cliente permitiu | Protótipo (`tecnico/sap-agent-guard`) |
| Identidade do agente | Qual IA está pedindo, com a chave presa ao PC | Desenhado ([MCP homologado](MCP_HOMOLOGADO.md)) |
| Custódia dos dados | O que sai na resposta e para onde vai | Desenhado ([Custódia](CUSTODIA.md)) |
| Aprovação humana | Escrita da IA só com o OK de uma pessoa | No [parecer](PARECER_MCP_SAFE.md) |

### 2. Acessos indevidos (as identidades)

O SAP tem milhares de usuários e papéis, e quase ninguém sabe quem pode o quê.

- **Superpoderes:** quem tem `SAP_ALL`, `SAP_NEW`, `S_DEVELOP` em produção, debug com troca de valor, a SE16N com edição, a SM59 ou a SU01.
- **Segregação de funções (SoD):** a mesma pessoa cria o fornecedor e paga; cria o pedido e aprova; cadastra o funcionário e lança a folha. As regras clássicas de conflito, sem o GRC.
- **Acesso concedido e não usado:** compara o que o usuário pode com o que ele de fato usou em 90 dias (a estatística). O que nunca foi usado é candidato a sair: o menor privilégio, com prova.
- **Usuários fantasmas:** desligados que seguem ativos (cruzando com o RH quando houver), inativos há meses, genéricos compartilhados por várias pessoas, de consultoria sem data de fim.
- **Usuários padrão do SAP:** `SAP*`, `DDIC`, `EARLYWATCH`, `TMSADM` e `SAPCPIC` com a senha de fábrica ou desbloqueados em algum mandante.
- **Usuários técnicos mal usados:** usuário de diálogo usado por interface, usuário de comunicação com senha de anos, com `SAP_ALL`.
- **Firefighter sem controle:** o acesso de emergência usado sem registro do motivo nem revisão depois.

### 3. O código Z (o que a casa criou)

O código customizado é a maior porta dos fundos do SAP: ninguém revisa e ele roda com todo o poder do sistema.

- **O código perigoso:**
  - SQL dinâmico montado com o que o usuário digita (injeção);
  - comando do sistema operacional (`CALL 'SYSTEM'`, `SXPG_COMMAND_EXECUTE`);
  - leitura e gravação de arquivo com o caminho vindo da tela;
  - `SUBMIT` e `CALL TRANSACTION` dinâmicos;
  - RFC chamável de fora sem `AUTHORITY-CHECK`.
- **Portas dos fundos:** `IF sy-uname = 'FULANO'`, usuário ou senha no código, a autorização pulada para alguém.
- **Transação Z sem objeto de autorização:** qualquer um que a tenha no menu faz tudo o que ela faz.
- **Código morto:** os programas Z que ninguém roda há um ano (a estatística de uso); risco a mais e custo de upgrade.
- **Cópias do standard:** o `Z` que copiou um programa da SAP e não recebe mais as correções de segurança dela.
- **Código escrito por IA:** o que entrou pelo ADT de um agente, com quem, quando e se passou por revisão (liga com o Raio-X).

### 4. As mudanças em produção

- **Sistema aberto:** produção ou mandante modificável (SCC4 e SE06); quem abriu, quando e quanto tempo ficou aberto.
- **Mudança direta em produção:** objeto editado em PRD, debug com troca de valor, tabela alterada pela SE16N.
- **O caminho do transporte:** o que foi a produção sem passar por QAS; transporte de emergência sem revisão; quem libera o próprio transporte.
- **Configuração mudada:** as tabelas de customizing alteradas em produção, com o antes e o depois (o log de tabelas).

### 5. A configuração de segurança do SAP (as pontas soltas da Basis)

- **O gateway de RFC aberto:** o `secinfo` e o `reginfo` permissivos são o ataque mais clássico ao SAP; qualquer um registra ou dispara um programa no servidor.
- **Os destinos RFC com senha gravada:** a SM59 com usuário e senha, ainda mais com `SAP_ALL`; e as relações de confiança entre sistemas (o salto de um sistema para outro).
- **Os serviços web abertos:** nós da SICF ativos sem uso, ou com usuário anônimo.
- **Os parâmetros de perfil:** a política de senha, o bloqueio por tentativas, o SNC, a criptografia. Uma nota contra a referência.
- **As notas de segurança:** a SAP publica correções todo mês; quais faltam neste sistema e quais são críticas.
- **Os certificados:** os que vencem na STRUST e no CPI. O "a integração parou porque o certificado venceu" avisado com 30 dias.
- **A própria auditoria:** o SAL está ligado e com os eventos certos? O log de tabelas está ligado? Sem isso, nenhuma frente enxerga.

### 6. Os dados (LGPD e vazamento)

- **Onde estão os dados pessoais:** CPF, salário, conta bancária, saúde, inclusive nas tabelas Z que ninguém mapeou.
- **Quem leu:** o Read Access Logging do SAP, ligado nos campos que importam, com o relatório pronto.
- **A extração em massa:** download pela SE16, pela ALV para planilha ou por `GUI_DOWNLOAD`, de muitas linhas fora do padrão da pessoa.
- **Os dados reais fora de produção:** a cópia de PRD para QAS ou DEV sem mascarar, onde a segurança é mais fraca.

### 7. A fraude nos processos

As regras de auditoria interna que hoje se fazem em planilha, depois do prejuízo:
- **A conta bancária do fornecedor alterada** e um pagamento logo depois: a fraude mais comum em ERP;
- **o fornecedor criado e pago pela mesma pessoa;**
- **o fornecedor com a mesma conta ou o mesmo endereço de um funcionário;**
- **o pagamento em duplicidade:** o mesmo valor, o mesmo fornecedor, a mesma nota;
- **o preço do pedido alterado depois da aprovação;**
- **o lançamento manual de valor alto,** fora do horário ou no último dia do fechamento.

### 8. As integrações e a nuvem

- **CPI:** credenciais e certificados dos iFlows, integrações mortas, endpoints sem autenticação, mensagens com dado pessoal guardadas.
- **BTP:** quem tem os papéis de administrador nas subcontas, os destinos com senha, as relações de confiança com o IAS.
- **Os jobs:** jobs agendados por usuário de pessoa, que param quando ela sai; jobs que rodam programa perigoso; jobs que enchem o spool (o caso do RXDOUGLAS em 18/11, que derrubou o S/4 de teste).

### 9. A licença SAP (governança que vira dinheiro)

- **O tipo de usuário certo:** usuário com licença profissional que só consulta; usuário inativo pagando licença. Economia direta.
- **O acesso indireto e o digital:** quando a IA, um robô ou uma integração cria documento no SAP, a SAP pode cobrar (o "digital access"). Saber quantos documentos cada agente criou antes da auditoria de licença da SAP. Liga direto com o Raio-X.

### 10. A visão do gestor (transversal)

- **A nota do ambiente:** uma pontuação de 0 a 100 por frente, com a evolução mês a mês.
- **O pacote do auditor:** os controles gerais de TI (ITGC) que SOX, ISO 27001 e LGPD pedem (acessos, mudanças e operação), com a evidência pronta e que não se altera.
- **O dono de cada achado:** cada ponta solta com responsável, prazo e o "corrigido" conferido pela próxima coleta.

### 11. A rastreabilidade das mudanças: o GAP, a request e o porquê

O que mais aparece em fórum e em auditoria: a mudança chega a produção e ninguém sabe dizer por que, quem pediu, o que afeta e se foi testada. O cockpit liga cada mudança ao pedido de negócio:
- **A request com o porquê:** cada ordem de transporte (E070/E071) ligada ao chamado (Jira, ServiceNow, Azure DevOps) e ao GAP ou à história de usuário que ela atende; quem criou, quem liberou, quem importou, quando.
- **O impacto antes de subir:** os objetos da ordem, onde eles são usados, que processos e que outros programas tocam; e o que mais está em QAS mexendo nos mesmos objetos (a ordem que vai atropelar outra).
- **As mudanças órfãs:** ordem sem chamado, chamado fechado com ordem ainda aberta, ordem em produção que não passou por QAS, a de emergência que nunca foi regularizada depois. O auditor sempre amostra isso.
- **O CPI e a BTP do mesmo jeito:** cada iFlow implantado no tenant de produção, com quem, a versão, o que mudou em relação à anterior e o chamado. O log de auditoria do tenant guarda quem implantou e quem desfez; o produto cruza com o chamado.
- **Pelo MCP:** o produto lê a ferramenta de chamados (Jira, ServiceNow, Azure DevOps) pelo servidor MCP dela, ou pela API quando não há um, e o SAP pelas tabelas standard; a resposta de "por que essa ordem subiu?" vem pronta, com o link do chamado.
- **AMS e projeto, a mesma engrenagem**, e os três modos (ver, avisar, travar a liberação): o detalhe está no item [A010](../plano/itens/A010-mudancas-com-o-chamado.md) (decisão de 20/11/2026).

### 12. O CPI governado

As integrações são o caminho do dado para fora, e o CPI costuma ser terra de ninguém:
- **Quem pode o quê no tenant:** papel de desenvolvedor no tenant de produção é achado de auditoria.
- **As regras de qualidade de cada iFlow:** credencial ou senha dentro de script, o log gravando o corpo da mensagem com dado pessoal, endpoint sem autenticação, adaptador sem TLS. (O CPILint faz parte disso por linha de comando; o produto mostra no cockpit, por pacote e por tenant.)
- **Os certificados e as credenciais** do keystore que vencem nos próximos 30 dias.
- **As integrações mortas:** iFlows implantados sem mensagem há meses, que só ocupam e ainda abrem porta.

### 13. A política de API da SAP para a IA (novo, de 2026)

A SAP publicou a política de API v4/2026: a seção 2.2.2 restringe o uso das APIs da SAP por IA que planeja e executa sequências de chamadas sozinha, e o ODP-RFC entrou na lista do que não é permitido. A SAP diz que não confere se o produto de terceiros cumpre a política: isso fica com o cliente. [A ESCLARECER: ler o texto da política na fonte da SAP antes de vender em cima dela; o que está aqui vem de análises de terceiros.]
- **O inventário do risco:** que agentes, robôs e integrações chamam o SAP por qual caminho (OData publicado, RFC, ODP-RFC, API não documentada). O Raio-X já vê esses caminhos.
- **A evidência:** o relatório para a conversa com a SAP e para a auditoria de licença: o que está no caminho permitido e o que precisa mudar.
- Isso põe o AI Governance no centro de uma preocupação que todo cliente SAP com IA tem agora.

### 14. O transporte de tudo (em desenho, 20/11/2026)

Um lugar só para levar qualquer coisa de um ambiente a outro, com as mesmas regras: nada sobe sem chamado e sem a aprovação de outra pessoa. É o lado que **age** do módulo Mudanças, que confere.
- **O que ele leva:** ordens ABAP (código e configuração), iFlows, pacotes e value mappings do CPI, APIs do API Management, apps Fiori, catálogos e tiles do launchpad, aplicações e destinos da BTP, conteúdo do Work Zone.
- **Como:** um adaptador por tipo. O ABAP pelo sistema de transporte (TMS); o CPI pela API de conteúdo de integração (baixar da origem, subir no destino, ajustar os parâmetros do ambiente, implantar); a BTP pelo Cloud Transport Management.
- **Os passos de todo transporte:** o pedido ligado ao chamado, a comparação entre origem e destino, a aprovação, o transporte na ordem certa, a prova e, onde o tipo permite, a volta à versão anterior.
- **Pelo MCP:** o chamado e a aprovação lidos na ferramenta do cliente; e um agente de IA pode pedir o transporte pela Central de Agentes, mas nunca aprovar.
- **Os modos:** ver a fila de todos os ambientes; pedir e aprovar por aqui; e, por fim, o próprio app levar.
- [A ESCLARECER: começar por CPI e ABAP; e conferir o que cada cliente tem contratado, porque o Cloud Transport Management é um serviço à parte.]

O desenho da tela e do motor está na [página do roadmap](https://claude.ai/artifact/1C3VELFUCJHS9t6TqPEPE1), no card "Transporte".

## Quem já vende parte disso

| Quem | O que faz | O que falta, e é o nosso espaço |
|---|---|---|
| SAP GRC Access Control | Acessos e SoD | Caro, pesado de implantar, fora da IA |
| SAP AI Agent Hub e Joule | Inventário e regras dos agentes da própria SAP | Os agentes de fora (Claude, Copilot, MCP do cliente) |
| Onapsis, SecurityBridge | Segurança da Basis, do código e dos controles de TI | Produtos caros e separados; não falam de IA nem de chamado |
| Rev-Trac, Realtech, Cross Connector | A ordem de transporte ligada ao Jira ou ao ServiceNow | Só a mudança; não juntam com acesso, IA e código |
| Figaf, ReleaseOwl, CPILint | Transporte e regras do CPI | Só o CPI |

O AI Governance não precisa ganhar de cada um na sua frente. Ele ganha por ser **um cockpit só**, leve (uma ordem de transporte), dentro do SAP, em português, e por cruzar o que eles não cruzam: o acesso, a mudança, o chamado e a IA no mesmo achado.

## O cockpit

O que o gestor vê ao abrir:
- **A nota de cada área** (acessos, mudanças, código, Basis, dados, integrações, IA), de 0 a 100, com a seta do mês.
- **O que fazer hoje:** os 10 achados mais graves, cada um em uma linha com o quê, quem, desde quando, o impacto e o que fazer. Sem jargão.
- **Cada achado com o dono e o prazo**, e o "corrigido" conferido sozinho pela próxima coleta.
- **O botão do auditor:** o pacote de evidências do período, pronto.
- **A pergunta livre:** "por que a ordem S4HK914263 subiu?", "quem pode pagar fornecedor?", respondida com o dado e o link, pela IA, só lendo.

## A ordem

A ordem de construção mora no [plano](PLANO.md), regravado em 20/11/2026 pela [revisão 3](revisao-fable/revisao-3-produto-e-roadmap-2026-11-20.md). Este documento fica como o mapa de tudo o que o produto pode vir a fazer; nem tudo aqui tem item ou data.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 19/11/2026 | O mapa das dez frentes, o jeito de construir e a ordem sugerida |
| 1.3 | 20/11/2026 | A frente 14: o transporte de tudo (ABAP, CPI, BTP, Fiori), em desenho |
| 1.2 | 20/11/2026 | A ordem sai daqui e passa a morar no plano |
| 1.1 | 19/11/2026 | A pesquisa em fóruns e no mercado: a rastreabilidade das mudanças (GAP, request, chamado e impacto), o CPI governado, a política de API da SAP para a IA, quem já vende parte disso e o cockpit |

## Fontes da pesquisa (19/11/2026)

- Mudança e chamado: [Realtech, SAP e Jira](https://www.realtech.com/smart-change-management-sap/sap-jira-integration/?lang=en), [Cross Connector 5](https://marketplace.atlassian.com/apps/1224483), [Rev-Trac](https://sapinsider.org/articles/unlock-seamless-sap-change-management-with-rev-tracs-enhanced-references), [ASUG: IA e gestão de mudança](https://www.asug.com/insights/how-agentic-ai-is-reshaping-sap-change-management)
- CPI: [Figaf](https://blogs.sap.com/2019/11/19/figaf-transport-system-for-sap-pi-po-cpi-and-api-mgt/), [CPILint](https://blogs.sap.com/2019/08/11/cpilint-development-update/), [o log de auditoria do tenant (KBA 2524719)](https://userapps.support.sap.com/sap/support/knowledge/en/2524719)
- Auditoria (ITGC): [Onapsis, ITGC](https://onapsis.com/blog/mastering-sap-itgc-sox-compliance/), [firefighter](https://sapaudits.pages.dev/blog/sap-firefighter-id), [NTT, checklist SOX](https://services.global.ntt/insights/blog/the-sap-grc-sox-compliance-checklist)
- Gateway de RFC: [E3 Magazine](https://e3mag.com/en/importance-of-the-sap-gateway-for-security/), [10KBLAZE na comunidade SAP](https://community.sap.com/t5/technology-blog-posts-by-sap/10kblaze-and-sap-from-an-administrative-point/ba-p/13416227)
- Código Z: [Onapsis, código e IA](https://onapsis.com/blog/e-book-sap-abap-code-quality-benchmark/), [SecurityBridge CVA](https://www.securityBridge.com/code-vulnerability-analysis), [transações Z sem autorização](https://blogs.sap.com/t5/financial-management-blogs-by-members/identifying-risks-associated-with-custom-transaction-codes-in-sap-best/ba-p/13571644)
- IA e a política de API da SAP: [arquitetura de referência da SAP para MCP](https://architecture.learning.sap.com/docs/ref-arch/ca1d2a3e/10), [ASUG](https://www.asug.com/insights/sap-api-policy-overview-api-availability-agentic-ai-architectures-and-impacts-on-existing-integrations), [Forrester](https://www.forrester.com/blogs/sap-is-attempting-to-become-the-gatekeeper-of-enterprise-ai-cios-should-push-back/), [Kai Waehner](https://www.kai-waehner.de/blog/2026/05/02/data-ownership-in-the-age-of-agentic-ai-why-saps-api-policy-forces-a-data-integration-reckoning-for-every-enterprise/)

Quase tudo é material de fornecedor ou de consultoria; serve para achar as dores, não como prova.

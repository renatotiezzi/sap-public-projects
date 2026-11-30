# Pesquisa de governança: o que o mercado faz e o que trazer para o produto

Entregável: A013

Pesquisa de 25/11/2026 em produtos de governança de nuvem, de IA e de agentes, em ferramentas de segurança SAP e nas normas de IA. O objetivo era achar ideias concretas para o AI Governance. O público é o gerente ou coordenador de TI e de segurança de uma empresa SAP no Brasil.

**Como ler:**
- Quase tudo vem do site e da documentação de cada fornecedor. São afirmações dele, sem avaliação independente.
- O que não se conseguiu confirmar está marcado **[não confirmado]**.
- As páginas do sap.com e do securitybridge.com recusaram a leitura direta (erro 403). Nelas usamos o trecho que a busca mostra, marcado **(trecho)**.
- Os tamanhos estão em horas, numa estimativa de quem conhece o produto. Eles contam o ABAP, o app UI5 e a prova; não contam o ensaio com o cliente.

O que o produto já tem está no [README](../README.md), nas [Regras de governança](REGRAS_DE_GOVERNANCA.md), nos [Três apps](TRES_APPS.md), nos [Agentes do produto](AGENTES.md) e no [Estado](ESTADO.md).

## 1. Os produtos

### Governança de nuvem: o Firefly e o Wiz

**Firefly** ([firefly.ai](https://www.firefly.ai))
- **O que faz:** acha os recursos de nuvem (AWS, GCP, Azure, Kubernetes) e compara o que está no código (a infraestrutura como código) com o que roda de verdade. A diferença é o desvio (*drift*). Corrige por pull request e gera o código dos recursos que ninguém escreveu (o "codificar").
- **O melhor:**
  - **o painel** abre com a cobertura numa barra só: "80% codificado / 11% com desvio / 9% fora da gestão". Embaixo, o "Top 5 propriedades com desvio", o "Top 5 fora da gestão" e o custo do desvio ([painel](https://docs.firefly.ai/detailed-guides/dashboard-overview.md));
  - **o desvio** mostra o campo, o antes, o depois e quem mudou. A correção vai nos dois sentidos: o código aceita o estado novo, ou o recurso volta ao que diz o código. Nenhuma correção pula a revisão ([drift](https://www.firefly.ai/use-cases/drift-management));
  - **cada recurso tem um "Mutation Log"**, a linha do tempo das mudanças, com o botão de gerar o código que volta àquela versão ([inventário](https://docs.firefly.ai/detailed-guides/cloud-asset-inventory.md));
  - **as políticas:** mais de 600 prontas, filtráveis por norma (CIS, SOC 2, PCI). A severidade tem cinco níveis. Cada política mostra a **% dos recursos que passam nela**, e há um **playground que testa a política contra os recursos reais antes de ligar**. A política nova pode nascer de uma frase em português comum, que a IA traduz para a regra ([políticas](https://docs.firefly.ai/detailed-guides/policy-and-governance.md));
  - **três efeitos no pipeline:** barrar, alertar e "barrar com liberação" (*Allow Override*) ([guardrails](https://docs.firefly.ai/detailed-guides/workflows.md));
  - **os agentes de fora** (Claude, Cursor) entram pelo MCP sob as mesmas regras, com a trava no caminho de controle e não no prompt ([IA](https://www.firefly.ai/ai)).
- **Score geral e histórico:** a documentação não mostra um score geral nem a tendência no tempo **[não confirmado]**.
- **Outro "Firefly":** só se achou o da Adobe (conteúdo criativo), que não é de governança.

**Wiz** ([attack path](https://www.wiz.io/academy/attack-path-analysis))
- **O que faz:** monta um grafo que liga os recursos aos riscos.
- **O melhor:** as **"combinações tóxicas"**. São achados fracos que, somados, abrem caminho até um ativo crítico. No exemplo do fornecedor, de 171 máquinas mal configuradas só 17 eram exploráveis de fato. O resto segue acompanhado como problema de postura, sem alarme.

### Governança de IA

**Credo AI** ([produto](https://www.credo.ai/product))
- **O que faz:** um inventário de casos de uso, modelos, fornecedores e agentes (o *AI Registry*), que também acha a IA usada por fora (*shadow AI*).
- **O melhor:**
  - os **Policy Packs**: cada lei vira uma lista de passos que se pode cumprir (EU AI Act, NIST AI RMF, ISO 42001, SOC 2). O inventário sugere o pacote certo para cada caso;
  - o **Agent Card** de cada agente: para que serve, as ferramentas, as fontes de dados e os guardrails;
  - um grafo de dependências entre agente, modelo e ferramenta;
  - a escalada para uma pessoa nas ações de alto risco.

**Holistic AI** ([shadow AI](https://www.holisticai.com/blog/shadow-ai-discovery-risk-scoring-staging-reconciliation))
- **O que faz:** acha, protege e faz valer a regra, em três módulos (Identify, Protect, Enforce).
- **O melhor:** a aba **Shadow AI**, uma fila de triagem.
  - Cada IA descoberta vem com a origem e um **score de risco por quatro fatores**: a exposição (interna ou externa), a sensibilidade do dado (pessoal, financeiro, saúde), o impacto e o volume.
  - O botão **Reconcile** transforma a IA achada em IA governada sem perder o histórico.
  - A página não diz os pesos nem a escala **[não confirmado]**.

**IBM watsonx.governance** ([referência](https://www.ibm.com/docs/en/SSLSRPV_latest/svc-watsonxgov/wxgov_reference.html))
- **O que faz:** cada caso de uso de IA tem uma **ficha** (*AI Factsheet*), que se atualiza sozinha ao longo da vida da IA.
- **O melhor:**
  - os **questionários prontos**, entre eles o *AI Agent Onboarding* e o *EU AI Act Applicability Assessment*. Este último classifica a IA em Proibida, Alta, Limitada ou Mínima;
  - as respostas puxam os riscos de uma biblioteca pronta, o *AI Risk Atlas*.

**Microsoft Purview, DSPM para IA** ([DSPM for AI](https://learn.microsoft.com/en-us/purview/dspm-for-ai), [governança](https://learn.microsoft.com/en-us/security/security-for-ai/govern))
- **O que faz:** mostra que dado sensível cada IA e cada agente tocou na empresa.
- **O melhor:**
  - a tela de entrada tem **"Primeiros passos" e "Recomendações"**. Cada uma tem status e se resolve com um clique, com **políticas prontas para ligar**;
  - o **Activity explorer** filtra por usuário, app e tipo de dado sensível e mostra o prompt e a resposta;
  - uma **avaliação semanal automática** do que está compartilhado demais, com exportação em Excel, CSV e JSON;
  - o Compliance Manager traz modelos para EU AI Act, ISO 42001 e NIST AI RMF.

**ServiceNow AI Control Tower** ([descoberta](https://www.servicenow.com/docs/r/zurich/intelligent-experiences/aict-discovering-ai-assets.html), [AI Gateway](https://www.servicenow.com/docs/r/intelligent-experiences/ai-control-tower/ai-gateway-overview.html))
- **O que faz:** um inventário único de IAs, modelos, prompts e **servidores MCP**. Cada item é marcado gerenciado ou não gerenciado.
- **O melhor**, e o mais perto de nós:
  - **o agente só fala com o gateway**, nunca direto com o servidor MCP;
  - **o servidor MCP tem ciclo de vida:** Novo → Em análise → Aprovado → Ativo → Descontinuado;
  - **o responsável pode pausar e retomar** as chamadas de cada servidor;
  - a tela mostra o total de chamadas e a taxa de sucesso por servidor.
- Os detalhes do gateway vêm em parte da comunidade e mudam entre versões.

### Segurança de agentes e gateways de MCP

**Zenity** ([MCP security](https://zenity.io/platform/mcp-security))
- **O que faz:** um inventário dos agentes e dos servidores MCP, inclusive dos não oficiais, com o que cada um toca. Permite ou barra cada ferramenta por agente, por pessoa ou por time.
- **O melhor:**
  - as **regras recomendadas já escritas**, que se ligam com um clique, se desfazem e ficam auditadas;
  - o rastro passo a passo (o pedido, a ferramenta, a resposta) ligado à pessoa.

**Prompt Security, da SentinelOne** ([MCP gateway](https://prompt.security/blog/security-for-agentic-ai-unveiling-mcp-gateway-mcp-risk-assessment))
- **O que faz:** um gateway que intercepta as chamadas e as respostas, acha a IA usada por fora e mascara o dado sensível na hora.
- **O melhor:** **cada servidor MCP tem uma nota de risco sempre atualizada**, que decide entre permitir, barrar ou revisar.
- A compra pela SentinelOne foi anunciada em 08/2025; a conclusão é **[não confirmado]**.

**Lakera Guard, hoje Check Point AI Guardrails** ([políticas](https://docs.lakera.ai/docs/policies))
- **O que faz:** defende contra injeção de prompt e vazamento de dado pessoal, e varre a resposta da ferramenta.
- **O melhor:** **cada política tem dois modos**, detectar e bloquear. Primeiro se observa, depois se passa a barrar.

**Os gateways de MCP**
- **Kong AI Gateway** ([MCP Tool ACLs](https://konghq.com/blog/product-releases/mcp-tool-acls-ai-gateway)):
  - permite e barra por ferramenta, por consumidor e por grupo;
  - **o `tools/list` sai filtrado: a IA só vê o que pode chamar.**
- **Cloudflare MCP Server Portals** ([docs](https://developers.cloudflare.com/cloudflare-one/access-controls/ai-controls/mcp-portals), disponível para todos desde 24/09/2026):
  - um endereço único para os servidores aprovados, e cada servidor só aparece para quem tem permissão;
  - o registro de uso vai para o SIEM.
- **Docker MCP Gateway** ([blog](https://www.docker.com/blog/docker-mcp-gateway-secure-infrastructure-for-agentic-ai/)):
  - **procura segredos na entrada e na saída**, ligado por padrão;
  - confere a assinatura do servidor e expõe só as ferramentas escolhidas.
- **MCP-Scan, da Invariant Labs** ([blog](https://invariantlabs.ai/blog/introducing-mcp-scan)):
  - **guarda o hash de cada ferramenta** e avisa quando ela muda depois de aprovada (o *rug pull*);
  - acha instrução escondida na descrição da ferramenta (o *tool poisoning*).
- **Obot** ([controle de acesso](https://obot.ai/blog/access-control-security-proxying-in-obot/)):
  - **o log se vê conforme o papel:** o administrador vê só os metadados, o auditor vê o conteúdo.
- **Pomerium** ([MCP](https://www.pomerium.com/docs/capabilities/mcp)):
  - a recusa entra no log com um motivo padrão (`mcp-tool-unauthorized`).
- **Lasso** ([gateway](https://lasso.security/resources/lasso-releases-first-open-source-security-gateway-for-mcp)) e **Operant** ([Gatekeeper](https://siliconangle.com/2025/06/16/operant-ai-expands-gatekeeper-platform-mcp-gateway-ai-runtime-security)):
  - o mascaramento de dado pessoal por plugin e a descoberta automática dos agentes.

**Os catálogos de política para agentes**
- **OWASP MCP Top 10** ([projeto](https://owasp.org/www-project-mcp-top-10/), ainda em beta):
  - de MCP01, token ou segredo exposto, a MCP10, contexto compartilhado demais;
  - no meio, o escopo que cresce, o envenenamento de ferramenta, a injeção de prompt pelo conteúdo e o servidor MCP não oficial.
- **OWASP Top 10 for Agentic Applications** ([recurso](https://genai.owasp.org/resource/owasp-top-10-for-agentic-applications/), 12/2025):
  - de ASI01, sequestro do objetivo, a ASI10, agente fora de controle;
  - o princípio central é o *least agency*: só a autonomia mínima.
- **CoSAI, Agentic IAM** ([PDF](https://www.coalitionforsecureai.org/wp-content/uploads/2026/04/agentic-identity-and-access-control.pdf)):
  - o agente é uma identidade própria, sem privilégio permanente: o acesso vem na hora, por tarefa, e se revoga;
  - uma matriz cruza o que o agente pode fazer com a sensibilidade do recurso.

### Governança e segurança no SAP

**SAP GRC Access Control** ([EAM](https://blog.sap-press.com/emergency-access-management-with-sap-grc), [mitigação](https://learning.sap.com/courses/discovering-the-main-functionalities-of-sap-access-control/mitigating-risks_c7455ede-e4fd-4553-b4af-4e0e68cc6bcf))
- **O firefighter (EAM):** o acesso de emergência, temporário. O log da sessão vai ao responsável (o *controller*), que revisa e aprova.
- **A mitigação:** o risco que a empresa aceita ganha um controle compensatório com dono e revisão periódica.
- **A revisão de acesso (UAR):** a certificação periódica, por workflow.
- **Agentes Joule de acesso:** a SAP anuncia três, entre eles o *User Access Review Agent*, que põe primeiro na fila os acessos de alto risco fora do padrão (trecho, [página](https://www.sap.com/india/use-cases/joule-assistant/access-governance-ai)).

**SAP Process Control** ([produto](https://www.sap.com/products/financial-management/internal-control.html), trecho)
- Monitora os controles de forma contínua (o CCM), agendado ou em tempo real, e testa automaticamente.
- A certificação e o aceite formal (o *sign-off*): **[não confirmado]**.

**SAP Cloud ALM** ([BPMon](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/business-process-monitoring.html), [CSA](https://support.sap.com/ja/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis.html), [KBA 3715477](https://userapps.support.sap.com/sap/support/knowledge/en/3715477))
- **A saúde:** uma nota com limites configuráveis.
- **A configuração:** compara a configuração com a recomendada.
- **A mudança:** a ordem de transporte fica ligada à *feature*.
- **A lacuna:** o KBA 3715477 mostra um cliente pedindo uma aprovação automática antes da produção, que o Cloud ALM não tem pronta.

**A governança de IA da SAP**
- **A ética de IA** ([AI ethics](https://www.sap.com/products/artificial-intelligence/ai-ethics.html), trecho; [manual](https://news.sap.com/2024/09/updated-sap-ai-ethics-handbook-helps-create-ethical-ai/)):
  - todo caso de uso passa por uma avaliação de impacto;
  - o dado pessoal, o dado sensível, o RH e a saúde contam como alto risco;
  - **toda IA generativa é alto risco** e vai a um comitê;
  - há casos proibidos, as "linhas vermelhas".
- **O Generative AI Hub** ([orquestração](https://developers.sap.com/tutorials/ai-core-orchestration-consumption-opt-v2)):
  - mascara o dado pessoal antes do modelo e filtra o conteúdo na entrada e na saída;
  - **sem filtro configurado, a entrada passa direto.**
- **O AI Agent Hub** ([produto](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html), trecho):
  - o registro central de agentes, inclusive os de Microsoft, Google, AWS e ServiceNow;
  - cada agente tem uma ficha com o dono e o status de governança, e fica "pendente" até passar nas conferências.
- **O MCP Gateway do Integration Suite** ([arquitetura](https://architecture.learning.sap.com/docs/ref-arch/76ec36)):
  - expõe as APIs como ferramentas, com OIDC e limite de chamadas;
  - **a SAP deixa com o cliente as permissões e as políticas.**

**Onapsis** ([Agentic Gateway](https://onapsis.com/?p=35842))
- **O que faz:** acha vulnerabilidades, detecta ameaças e controla o transporte e o código.
- **Com IA:** desde 17/03/2026, um MCP pelo qual o Copilot e o Claude consultam a Onapsis.
- **O que não faz:** não governa o que a IA faz dentro do SAP.

**SecurityBridge** ([CRIS](https://securitybridge.com/cybersecurity-resilience-index-for-sap/), [benchmark](https://securitybridge.com/blog/sap-security-benchmark-cris/))
- **A linha de base:** mais de 550 conferências, com **nota de 0 a 100% por área e faixas fixas**: Arriscado (abaixo de 50%), Aceitável, Bom e Ótimo (acima de 80%).
- **O ponto de partida dito em voz alta:** o cliente novo começa em 30 a 40%.
- **A comparação com o mercado:** um índice compara os clientes entre si.
- **Com IA:** já liga LLM pelo MCP; vigiar os agentes Joule é plano para o futuro.

**Pathlock** ([AVM](https://www.sap.com/products/financial-management/access-violation-management.html), [relatório 2026](https://pathlock.com/news/pathlock-releases-2026-ai-governance-gap-report/))
- **O valor em dinheiro:** põe um valor em cada violação de acesso.
- **"Pode fazer" contra "fez":** separa o risco possível (*CAN DO*) do risco exercido (*DID DO*).
- **As identidades não humanas:** governa agentes, robôs e contas de serviço.
- **O dado de mercado:** o relatório de 05/2026 diz que 52% das empresas não conseguem conferir o que os agentes fazem.

**Xiting XAMS** ([parceiro](https://nttdata-solutions.com/dk/products/security-compliance/xiting-xams/))
- **O melhor:** o *Security Architect* compara o sistema vivo com o conceito de segurança e aponta a diferença antes da auditoria.
- Só se leram páginas de parceiros.

**SAP Enterprise Threat Detection** ([pacotes](https://community.sap.com/topics/enterprise-threat-detection/content-packages), [padrões](https://blogs.sap.com/2015/05/06/attack-detection-patterns-of-sap-enterprise-threat-detection/))
- **Os padrões de ataque prontos**, entregues em pacotes de conteúdo: escalada de privilégio, log desligado, debug em produção, download grande.
- **Os padrões do cliente:** ele cria os seus sem programar, com filtro e limite.

### As normas que viram produto

**ISO/IEC 42001:2023** ([ISO](https://www.iso.org/standard/81230.html))
- O sistema de gestão de IA, que se pode certificar.
- **O Anexo A**, com cerca de 38 controles. Os que pesam aqui:
  - o inventário dos recursos de IA (A.4);
  - a avaliação de impacto (A.5);
  - o ciclo de vida, com a decisão de quando o registro de eventos fica ligado (A.6.2.8);
  - o uso responsável (A.9);
  - os terceiros (A.10).
- A numeração veio de guias secundários **[não confirmado]**.

**EU AI Act, Regulamento (UE) 2024/1689** ([art. 26](https://ai-act-service-desk.ec.europa.eu/en/ai-act/article-26), [Omnibus](https://www.whitecase.com/insight-alert/eu-ai-omnibus-enters-force-amending-ai-act))
- **Quem usa a IA (art. 26):** segue as instruções, põe pessoas competentes na supervisão, **guarda os logs por pelo menos 6 meses** e avisa o fornecedor dos incidentes.
- **A supervisão humana (art. 14):** uma pessoa tem de poder interromper a IA.
- **Os prazos (Digital Omnibus, Regulamento 2026/1744):** a alto risco do Anexo III foi para 02/12/2027. A data saiu de análises de escritórios de advocacia, não do texto oficial **[não confirmado]**.
- **Para quem:** vale para o cliente brasileiro com operação na Europa.

**NIST AI RMF e o perfil de IA generativa, NIST AI 600-1** ([RMF](https://www.nist.gov/itl/ai-risk-management-framework), [600-1](https://nvlpubs.nist.gov/nistpubs/ai/NIST.AI.600-1.pdf))
- As quatro funções: Governar, Mapear, Medir e Gerenciar.
- O perfil lista 12 riscos de IA generativa, entre eles a confabulação, a segurança da informação e a privacidade.
- Pede o inventário das IAs e o monitoramento depois da entrada em produção.

**LGPD e ANPD** ([tomada de subsídios](https://www.gov.br/participamaisbrasil/tomada-de-subsidios-inteligencia-artificial-e-revisao-de-decisoes-automatizadas), [sandbox](https://www.gov.br/anpd/pt-br/assuntos/projetos-acoes-iniciativas/sandbox))
- **Os artigos:**
  - art. 20, a revisão de decisão automatizada;
  - art. 37, o registro das operações;
  - art. 38, o relatório de impacto (RIPD).
- **O que a ANPD fez:**
  - uma tomada de subsídios sobre IA e decisão automatizada, de 11/2024 a 01/2025, no item 7 da agenda regulatória 2025-2026;
  - um sandbox de IA;
  - a norma final sobre o art. 20 não foi achada **[não confirmado]**.

**PL 2338/2023, o marco da IA no Brasil** ([Senado](https://www25.senado.leg.br/web/atividade/materias/-/materia/157233))
- **Onde está:** aprovado no Senado, segue na comissão especial da Câmara; em 08/2026 estava sem data de votação.
- **O que diz:** a regra é por risco, com avaliação de impacto para o alto risco e supervisão humana.
- **Depois de 08/2026:** **[não confirmado]**.

## 2. As ideias para nós

Cada ideia tem um número (I01 a I28), que o top 10 usa. "Onde" é o app: **Painel**, **Regras**, **IAs e agentes**, **Investigação** ou **novo**.

### Ver: o inventário e o desvio

| ID | O que é | De quem veio | Por que ajuda o gerente de TI | Onde | Horas |
|---|---|---|---|---|---|
| I01 | **A barra de cobertura das IAs:** "12 governadas · 3 com desvio · 2 sem cadastro", com o "Top 5 sem cadastro" embaixo. Sem cadastro é o usuário técnico ou a pessoa cujo uso o Raio-X classificou como IA (RFC, OData, SQL do ADT) e que não está na porta | Firefly, o painel de cobertura | Responde em um segundo à pergunta da diretoria: "quantas IAs entram no nosso SAP e quantas a gente controla?" | Painel | 12 |
| I02 | **A fila "IA desconhecida" com o botão "Cadastrar":** cada IA achada vem com a origem, o primeiro e o último uso e as tabelas tocadas, e o cadastro já sai preenchido com o que o log viu. O histórico fica | Holistic AI (Reconcile), ServiceNow (gerenciado ou não), SAP AI Agent Hub | Transforma o "achamos uma IA por fora" (a R19) num passo de cinco minutos, em vez de um projeto | IAs e agentes | 16 |
| I03 | **O desvio do acesso:** comparar o acesso cadastrado da IA com o que ela de fato usou em 30 dias. São dois desvios: "tem e não usa" (acesso demais) e "tentou e foi barrada" (acesso de menos). A correção vai nos dois sentidos e o dono aprova: "aceitar no cadastro" ou "tirar do acesso" | Firefly (drift nos dois sentidos), Pathlock (pode fazer contra fez), Xiting (conceito contra sistema vivo) | É o menor privilégio provado com dado, não com opinião. É o que o auditor pede na revisão de acesso | IAs e agentes (a ficha); Painel (a contagem) | 20 |
| I04 | **A linha do tempo da IA:** toda mudança no cadastro (o dono, a validade, o acesso, o modelo de regras) com quem e quando, e o botão "voltar a esta versão" | Firefly, o Mutation Log | Responde a "quem liberou isso para essa IA, e quando?" sem abrir a SU01 nem a tabela de log | IAs e agentes | 10 |
| I05 | **O hash das ferramentas da porta:** guardar a assinatura da descrição e dos parâmetros de cada ferramenta MCP, e alertar quando ela mudar sem ordem de transporte | MCP-Scan (tool pinning), Docker (assinatura) | Fecha o "envenenamento de ferramenta" (OWASP MCP03): a ferramenta aprovada não muda escondida | Regras (uma regra nova, R20) | 8 |

### Avaliar: a nota e o risco

| ID | O que é | De quem veio | Por que ajuda o gerente de TI | Onde | Horas |
|---|---|---|---|---|---|
| I06 | **A nota de governança de 0 a 100, por IA e da empresa**, com as faixas fixas (Arriscada abaixo de 50, Aceitável, Boa, Ótima acima de 80) e o **histórico por semana**. A nota sai das regras: a parte das regras ligadas do modelo que a IA cumpre, com peso pela gravidade | SecurityBridge (nota com faixas e ponto de partida), Firefly (a % por política) | O gerente leva um número ao comitê e mostra a curva subindo. A faixa diz o que é bom sem explicar a conta | Painel; a ficha da IA | 16 |
| I07 | **A % de conformidade por regra e por modelo:** em cada cartão de regra, "14 de 17 IAs cumprem (82%)". Clicar abre as três que falham | Firefly (Compliance Percentage, Compliance Packs) | Mostra qual regra está sendo mais quebrada. É ali que se conversa com o dono ou se ajusta a regra | Regras | 8 |
| I08 | **O score de risco da IA por quatro fatores:** a exposição (só lê ou grava), o dado (pessoal, financeiro, RH), o sistema (DEV, QAS ou PRD) e o volume. Ele ordena as listas e escolhe a IA que a Investigação abre primeiro | Holistic AI (os quatro fatores), Prompt Security (a nota viva por servidor) | Separa a IA perigosa da IA barulhenta. O gerente olha as três primeiras, não as trinta | IAs e agentes; Painel; Investigação | 10 |
| I09 | **As combinações perigosas:** o Investigador só abre caso grave quando os sinais fracos se somam numa linha de ataque (validade vencida + usuário de pessoa + leitura de folha, por exemplo). A tela mostra o caminho como desenho, não como lista | Wiz (toxic combinations, attack path) | Menos alarmes, e cada um faz sentido. É a resposta para "o Raio-X dá falso positivo demais" | Investigação | 20 |
| I10 | **O valor em reais da exposição:** cada caso diz "o que estava em jogo". Por exemplo: "leu REGUH: R$ 4,2 mi em pagamentos da semana", contado do próprio SAP, sem inventar perda | Pathlock (o valor em dinheiro das violações) | A diretoria entende reais, não nome de tabela. Ajuda a priorizar e a justificar a compra | Investigação; Painel | 14 |
| I11 | **O questionário de entrada da IA:** seis a oito perguntas ao cadastrar (para que serve, que sistemas, se grava, se toca dado pessoal, RH ou financeiro, quem supervisiona). A resposta dá a classe de risco e já sugere o modelo de regras. "IA generativa com dado pessoal" pede a aprovação de um nível acima | IBM (AI Agent Onboarding, a avaliação do AI Act), SAP AI Ethics (o alto risco), Credo (o pacote sugerido) | O cadastro deixa de ser formulário e vira decisão com critério. A avaliação de impacto fica pronta de graça | IAs e agentes ("Conectar uma IA") | 12 |

### Controlar: as regras e a porta

| ID | O que é | De quem veio | Por que ajuda o gerente de TI | Onde | Horas |
|---|---|---|---|---|---|
| I12 | **Simular antes de ligar:** rodar a regra, o modelo ou a mudança de parâmetro contra os últimos 30 dias do registro e mostrar "teria barrado 41 chamadas de 3 IAs; teria escondido 212 CPFs", com a lista | Firefly (o playground) | Ninguém liga uma regra que derruba a integração da diretoria. Com a simulação, liga sem medo | Regras | 14 |
| I13 | **O modo "observar" por regra e por modelo:** um quarto estado, além de ligada e desligada. A regra registra o que teria feito e não age, por um prazo, com a frase no Painel: "a R11 teria barrado 18 chamadas esta semana" | Lakera (detectar e depois bloquear) | É o caminho seguro para entrar em produção. Duas semanas observando, depois barrando | Regras; Painel | 10 |
| I14 | **"Barrar com liberação":** um efeito novo. A porta segura a chamada, o dono (ou o responsável da regra) libera com motivo e prazo, e a liberação entra no registro com o ID da regra | Firefly (Allow Override), Credo (a escalada para uma pessoa) | Tira o dilema "ou bloqueia tudo ou libera tudo". É o que a R10 e a R13 pedem ("com liberação") | Regras; um aviso para o dono | 18 |
| I15 | **A sessão de emergência da IA (o firefighter da IA):** acesso maior por algumas horas, com motivo, e o log da sessão vai ao dono para revisar e aprovar no app | SAP GRC EAM | O cliente SAP já conhece o firefighter e o auditor já aceita. É a linguagem dele, aplicada à IA | IAs e agentes; Investigação (a revisão) | 16 |
| I16 | **A mitigação com dono e data:** a regra que a empresa decide não cumprir para uma IA vira uma exceção com controle compensatório, dono e data de reavaliação. Vencida, volta a valer | SAP GRC (os controles de mitigação) | Hoje a exceção tem motivo e validade. Falta o controle e o dono, que é o que o auditor do SOX olha | Regras (as exceções) | 6 |
| I17 | **O `tools/list` filtrado:** a IA só vê as ferramentas que o acesso dela libera. As outras nem aparecem | Kong (Tool ACLs), Cloudflare (Portals) | Menos tentativas barradas, menos ruído, e a IA nem descobre o que existe | A porta (sem tela nova) | 6 |
| I18 | **Procurar segredo também na entrada:** a R06 olha os argumentos da chamada (um token ou uma senha colados no pedido), não só a resposta | Docker (block-secrets nas duas direções) | Pega o desenvolvedor que cola a senha do RFC no prompt. Acontece | Regras (R06 ampliada) | 6 |
| I19 | **O texto do SAP tratado como suspeito:** a porta marca, na resposta, o campo de texto livre (texto de pedido, observação de fornecedor) que contém instrução para IA ("ignore as regras…"). O efeito pode ser alertar ou esconder | OWASP Agentic ASI01, OWASP MCP06 | Fecha a injeção pelo próprio dado do SAP: um fornecedor escreve no cadastro e a IA obedece | Regras (R21) | 14 |
| I20 | **As regras recomendadas pelo Raio-X:** quando o Raio-X vê um padrão que nenhuma regra cobre, propõe a regra pronta ("a IA X lê KNA1 às 3h toda noite: ligar a R17 para ela?"), com um clique para ligar e um para desfazer | Zenity (as regras recomendadas), Purview (as recomendações) | O produto ensina o gerente a governar, em vez de esperar que ele saiba as 19 regras | Painel (Recomendações); Regras | 14 |
| I21 | **A regra a partir de uma frase:** o gerente escreve "nenhuma IA lê dado de cliente fora do horário", e um agente nosso monta a regra no assistente para ele conferir e salvar. A regra continua determinística | Firefly (o português virado regra) | Tira a barreira de quem não conhece a tabela nem o nome da ferramenta | Regras ("Criar uma regra") | 12 |
| I22 | **Parar esta IA:** um botão na ficha e na Investigação que suspende as chamadas na hora, sem apagar o cadastro, com motivo, e o botão de retomar | ServiceNow (pausar e retomar o servidor), EU AI Act art. 14 | É a supervisão humana que a norma pede, e o gerente dorme melhor sabendo que o botão existe | IAs e agentes; Investigação | 6 |

### Revisar e provar: o ciclo e a norma

| ID | O que é | De quem veio | Por que ajuda o gerente de TI | Onde | Horas |
|---|---|---|---|---|---|
| I23 | **A ficha da IA com ciclo de vida:** Nova → Em análise → Aprovada → Ativa → Suspensa → Desativada. A porta só aceita a Ativa (a R01 passa a ler o estado) | ServiceNow (o ciclo do servidor MCP), SAP AI Agent Hub (pendente até passar), IBM (Factsheet) | Ninguém liga uma IA sem que alguém a aprove. O estado diz onde ela está, sem pergunta no e-mail | IAs e agentes | 10 |
| I24 | **A certificação trimestral das IAs:** de três em três meses, cada dono reconfirma a IA dele (o acesso, a finalidade, a validade). Quem não confirma em 15 dias é suspenso. A fila começa pelas IAs com mais desvio (I03) | SAP GRC (UAR), o agente de revisão de acesso da SAP | É a revisão de acesso que todo auditor pede, aplicada à IA, com a prova gerada sozinha | IAs e agentes; um aviso por e-mail | 14 |
| I25 | **O mapa das regras contra as normas:** R01-R19 contra LGPD, SOX, ISO 42001 (Anexo A), NIST AI RMF, OWASP MCP Top 10 e OWASP Agentic Top 10. A tela mostra "cobertos 8 de 10 do OWASP MCP; faltam MCP03 e MCP06" e liga à regra que falta | Credo (Policy Packs), Purview e IBM (os modelos regulatórios), OWASP | Dá o argumento ao gerente de segurança: "estamos cobertos contra a lista que o mercado usa" | Regras (uma aba "Normas") | 10 |
| I26 | **O relatório de evidência para o auditor:** para cada controle da ISO 42001 e do SOX que o produto atende, a evidência do período (o cadastro, o registro, as regras ligadas, as certificações), em PDF e Excel. Retenção mínima de 6 meses no registro, sem poder alterar | Purview (exportação), EU AI Act art. 12 e 26, ISO 42001 A.6.2.8 | Corta semanas de preparação de auditoria. É o que o comprador mostra ao diretor | Novo: "Auditoria", ou uma ação no Painel | 20 |
| I27 | **O log conforme o papel:** o gerente vê o que aconteceu (quem, qual tabela, o resultado); o auditor e a segurança veem o conteúdo da chamada e da resposta | Obot | Respeita a LGPD dentro do próprio produto: o gerente não precisa ver o CPF que a IA tentou ler | Investigação | 8 |
| I28 | **Primeiros passos e recomendações no Painel:** uma lista curta com status ("Ligar o modelo LGPD", "3 IAs sem dono", "A R18 está desligada"), cada item resolvido com um clique | Purview (Overview, Recommendations) | O primeiro dia do cliente tem um caminho, não uma tela vazia | Painel | 8 |

## 3. O top 10, por valor para o cliente

| # | Ideia | Por que está aqui | O que já temos | O que falta | Horas |
|---|---|---|---|---|---|
| 1 | **I01 + I02: a cobertura e a fila "IA desconhecida"** | É a primeira pergunta de todo gerente, e ninguém responde dentro do SAP | A R19 e o Raio-X já acham uso por fora; o cadastro existe | A barra no Painel, a fila com a origem e o "Cadastrar" já preenchido | 28 |
| 2 | **I06: a nota de 0 a 100 com histórico** | Um número que vai ao comitê, com a curva | As regras com o ID no registro; o dicionário de números | A conta com peso, as faixas, a foto semanal (uma tabela de histórico) e o gráfico | 16 |
| 3 | **I12 + I13: simular e observar antes de barrar** | Sem isso o cliente não liga as regras em produção | O registro de 100% das chamadas, que permite refazer a conta; o assistente com simulador previsto em [TRES_APPS](TRES_APPS.md) | Rodar a regra contra o registro; o estado "observar" na porta | 24 |
| 4 | **I03: o desvio do acesso (pode contra fez)** | O menor privilégio provado com dado | O acesso cadastrado e o registro de cada chamada | A comparação de 30 dias, as duas correções e a aprovação do dono | 20 |
| 5 | **I26: o relatório de evidência para o auditor** | Vira tempo economizado em auditoria, o argumento de compra | O registro, as regras com o porquê e a referência, a classe ZCL_AIG_AUDITORIA | O relatório por controle, a exportação e a retenção travada | 20 |
| 6 | **I14 + I15: barrar com liberação e o firefighter da IA** | Tira o "ou bloqueia ou libera"; usa a linguagem que o cliente SAP já conhece | O efeito barrar; a R10 e a R13 já dizem "com liberação" | O pedido segurado, o aviso ao dono, a sessão com prazo e a revisão do log | 34 |
| 7 | **I23 + I24: o ciclo de vida e a certificação trimestral** | A governança que se repete sozinha, que é o que o auditor pede | Dono e validade na R01 e na R03 | Os estados na ficha, a porta lendo o estado, a campanha trimestral com aviso e suspensão | 24 |
| 8 | **I08 + I09: o score de risco e as combinações perigosas** | Menos alarme, e cada alarme com sentido | O Investigador com gatilhos; o Raio-X com os casos | Os quatro fatores, a soma dos sinais e o desenho do caminho na Investigação | 30 |
| 9 | **I25: o mapa contra as normas e o OWASP** | O argumento do gerente de segurança, e o que mostra a R20 e a R21 que faltam | A referência de cada regra (LGPD, SOX, ISO 27001) | A ISO 42001, o NIST e o OWASP no mapa; a aba Normas; as lacunas com a regra sugerida | 10 |
| 10 | **I20 + I28: as recomendações no Painel** | O produto ensina a governar desde o primeiro dia | Os modelos prontos; o Raio-X vendo os padrões | A lista com status e o clique que liga; o Raio-X propondo a regra | 22 |

Fora do top 10, mas baratas e com valor certo: **I22 "Parar esta IA"** (6 h), **I17 o `tools/list` filtrado** (6 h), **I18 o segredo na entrada** (6 h), **I16 a mitigação com dono** (6 h) e **I05 o hash das ferramentas** (8 h). Juntas são 32 horas, e cada uma fecha um ponto que um auditor ou um atacante acharia.

## 4. O que não copiar, e por quê

- **A IA decidindo na hora da chamada.** Lakera, Prompt Security e o filtro do Generative AI Hub põem um modelo para julgar cada prompt e cada resposta. Isso deixa a chamada lenta, dá resultado diferente a cada vez e não se explica ao auditor. A nossa regra é determinística; a IA entra depois, no Investigador. Já está decidido em [AGENTES.md](AGENTES.md) ("Guarda contra injeção"). A I19 é uma regra de padrão de texto, não um modelo.
- **O catálogo de 600 regras.** O Firefly vende volume. O gerente de TI não lê 600 regras, e uma regra que ninguém entende vira regra desligada. Ficamos com poucas, cada uma com o porquê em português, e crescemos pela recomendação (I20).
- **A política escrita em linguagem de programação** (Rego, a linguagem do Pomerium). É para engenheiro de nuvem. O nosso cliente monta a regra no assistente ou numa frase (I21).
- **O inventário de tudo que é IA na empresa** (Credo, Holistic, Purview, ServiceNow). É outro produto, outro comprador e outra briga: a Microsoft e a ServiceNow já estão lá. Ficamos no que só nós vemos: a IA dentro do SAP. Quem precisar do inventário geral recebe os nossos dados por exportação ou pelo SIEM.
- **O valor em dinheiro inventado.** O Pathlock põe preço na violação. Nós só mostramos o valor que o SAP prova ("R$ 4,2 mi em pagamentos na tabela lida"), nunca uma "perda estimada", que a diretoria derruba na primeira pergunta.
- **O comparativo com outras empresas** (o índice da SecurityBridge). Pede dado de muitos clientes fora do SAP de cada um, o que vai contra o produto rodar dentro do S/4 do cliente. Mostramos o ponto de partida típico e a evolução da própria empresa.
- **O gateway na nuvem, na frente do SAP** (Cloudflare, Kong, o MCP Gateway da SAP). Exige BTP ou outra infraestrutura e não vê o que entra por RFC ou pelo ADT. A nossa porta fica no ABAP, e a R19 olha o que passa por fora. É a diferença do produto.
- **A ficha cheia de campo para preencher** (o Factsheet da IBM, os questionários longos). O nosso cliente não preenche formulário. O cadastro sai do que o log viu (I02) e de seis a oito perguntas (I11).

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A primeira pesquisa: Firefly e Wiz, as cinco plataformas de governança de IA, a segurança de agentes e os gateways de MCP, a governança SAP e as normas; 28 ideias, o top 10 e o que não copiar |

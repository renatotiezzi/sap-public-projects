# Telas dos pares: como os melhores produtos de governança e segurança desenham as telas equivalentes às do AI Governance for SAP

Pesquisa de 26/11/2026. Fontes: documentação oficial (Microsoft Learn, Vanta e Drata Help Center, GitHub Docs, Cloudflare Docs, Splunk Docs, ServiceNow Docs), blogs de design (Linear), avaliações (G2, AWS Marketplace, PeerSpot, TrustRadius) e fóruns (Microsoft Tech Community). O que vem do site ou de press release do fornecedor está marcado como **[marketing]**. As páginas de produto da Wiz, da Zenity, da Noma e do Onapsis são quase todas marketing; a documentação de tela da Wiz e da Zenity fica atrás de login. Por isso a parte delas é mais fraca, e isso está dito nas lacunas.

Legenda dos apps: **TC** Torre de Controle · **IA** IA & Agentes · **GR** Guardrails · **RX** Raio-X · **CA** Central de Ação · **LGPD** Escudo LGPD · **CE** Cofre de Evidências · **CS** Cyber Security.

---

## 1. Torre de Controle (postura): Microsoft Secure Score, ServiceNow AI Control Tower (Home), SecurityBridge, Drata e Vanta como painel

### Takeaway
Quem faz bem põe no alto **um número só** (percentual com "pontos obtidos de pontos possíveis"), uma tendência e uma **lista curta de ações já ordenadas pelo ganho e pelo esforço**. O detalhe abre num painel lateral ("flyout") sem sair da tela. O número tem faixas com nome (arriscado, aceitável, bom, ótimo). Também existe a variante de "pontuação planejada", que mostra quanto o número sobe quando as ações planejadas forem feitas.

### Cited Findings
- **Secure Score, topo:** o bloco "Your secure score" mostra a nota em percentual e os "pontos obtidos de pontos possíveis". A página de visão geral também mostra a nota total, o histórico com comparação de benchmark e as ações recomendadas já priorizadas. — [Microsoft Learn: Secure Score improvement actions](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Secure Score, as visões da nota:** o botão "Include" sobrepõe "Planned score" (a nota projetada com as ações planejadas feitas), "Current license score" e "Achievable score" (o que dá para atingir com as licenças e os riscos aceitos). — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Secure Score, agrupamento:** as ações se dividem em quatro grupos fixos (Identity, Device, Apps, Data), e a visão geral mostra como os pontos se repartem entre eles. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Secure Score, a ordem:** ganha posição a ação com muitos pontos restantes e baixa dificuldade, baixo impacto no usuário e baixa complexidade. A mudança aparece na nota em 24 a 48 horas. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Secure Score, o "feito" que não se marca à mão:** a ação "Completed" é confirmada pelos dados da Microsoft, e o usuário não muda esse status. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **ServiceNow AI Control Tower, Home:** a documentação descreve a Home como uma visão única de "top priority actions", composição do inventário, postura de governança, risco regulatório, valor realizado e tarefas pendentes, com o propósito de agir no trabalho de governança que mais importa. — [ServiceNow Docs: Exploring AI Control Tower](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/ArxN6qiAut4aZKym0_HaKg)
- **ServiceNow, posição das recomendações:** um trecho dos resultados de busca na documentação da ServiceNow diz que a Home mostra as recomendações de ação **no topo** e tem abas de valor, adoção, risco e conformidade, segurança e privacidade (a aba de segurança acompanha problemas de acesso e agentes inativos ou privilegiados). A página que eu li não confirmou a posição. — [ServiceNow Docs: AI asset inventory](https://www.servicenow.com/docs/r/zurich/intelligent-experiences/disc-ai-asset-inventory.html); [ServiceNow Docs: Exploring](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/ArxN6qiAut4aZKym0_HaKg)
- **SecurityBridge, painel:** cobre monitoramento de ameaças, notas de conformidade, status de patch, segurança de código e tráfego de interfaces. Traz widgets padrão como ponto de partida, que o usuário ajusta. **[marketing]** — [SecurityInfoWatch (press release)](https://www.securityinfowatch.com/cybersecurity/press-release/55040618/securitybridge-introduces-its-next-generation-security-dashboard-for-sap); [Security Systems News](https://www.securitysystemsnews.com/article/securitybridge-introduces-next-gen-security-dashboard)
- **SecurityBridge CRIS (índice de maturidade, mar/2026):** a nota por área tem faixas com nome: abaixo de 50% "risky", 51–60% "acceptable", 61–80% "good", acima de 80% "great". O próprio texto diz que a maioria dos clientes novos começa entre 30% e 40%. **[marketing]** — [Business Wire, 17/03/2026](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking/)
- **Drata, painel de testes:** no topo da aba Production ficam "% of tests passed", "Passed tests", "Failed tests" e "Error tests", e os rascunhos (Draft) não entram na conta. — [Drata Help: Monitoring overview](https://help.drata.com/en/articles/13391811-monitoring-overview)
- **Microsoft 365 admin center, cartão "Agents at risk" na visão geral:** mostra só os **três** agentes de maior risco e o botão "View agents", que abre a lista já filtrada e ordenada pelo risco. — [Microsoft Learn: Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)

### Inferences
- O padrão comum é **número, tendência e as 3 a 5 próximas ações**. O cartão de visão geral mostra o "top 3" e leva para a lista filtrada, nunca para a lista inteira.
- Para a TC, vale copiar a "nota planejada": ela mostra ao gerente quanto a nota sobe com o que já está combinado, e isso motiva sem exigir mais itens na tela.
- Faixas com nome ("arriscado/aceitável/bom/ótimo") explicam o número sem legenda, o que atende à regra do projeto de que o visual se explica sozinho.
- O "feito confirmado pelo sistema, não marcável à mão" do Secure Score casa com a prova real exigida pelo produto. O status "Concluído" só entra quando o motor confirmar.

### Gaps
- Não achei, em fonte pública, quantos cartões ficam acima da dobra no Secure Score nem no Wiz Home. A documentação da Wiz fica atrás de login.
- Não achei tela pública do Vanta Home com a contagem de itens. A página do Help Center sobre a tela de testes não descreve um resumo de topo.
- Não achei estado vazio documentado para Secure Score 100%, nem o padrão Apple de "you're all set" (a busca não trouxe as HIG da Apple). O melhor que achei é o guia Fiori de estados vazios (ver a seção 10).

---

## 2. IA & Agentes (inventário): Microsoft Agent 365 / Registry, ServiceNow AI Control Tower, Zenity, Noma, SAP AI Agent Hub (LeanIX)

### Takeaway
O inventário bom tem **três contadores clicáveis no topo**, cada um vira filtro com um clique (Total, Sem dono, Não gerenciados; e "Em risco"). Abaixo fica uma tabela com a coluna "Riscos" mostrando só uma contagem; o clique nela abre o painel do risco agrupado por severidade e com link para a origem. A ação forte (Bloquear) fica **logo abaixo do nome do agente**, no painel de detalhe. O "gerenciado vs. descoberto" vira um filtro ou um contador, e não uma tela separada.

### Cited Findings
- **Agent 365 / M365 Registry, topo:** três números do tenant inteiro: "Total agents", "Agents without owners" e "Unmanaged agents" (criados ou geridos fora do Agent 365, sem a proteção e a observabilidade dele). O filtro não muda o "Total agents". — [Microsoft Learn: Agent Registry (atualizado em 16/11/2026)](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, contador que vira filtro:** clicar no cartão "Agents without owners" filtra a lista na hora ("One-click filter"). A contagem se atualiza quando um usuário é excluído do diretório ("Real-time updates"). — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, tipos de agente:** a lista separa "Microsoft agents", "External partner-built agents", "Published by your org" e "Shared by creator". Os filtros são Status, Publisher Type, Channel, Platform e Data source. — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, coluna e painel de risco:** a coluna "Risks" mostra a contagem agregada; o clique abre o painel "Risk details", com os sinais em seções expansíveis High/Medium/Low, a contagem "Occurrences" por sinal e a lista "Risk signals are sourced from", em que cada plataforma (Purview, Entra, Defender) é um link profundo para o portal dela. A contagem zero quer dizer "nenhum sinal ativo". — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, o tile "Agents at risk":** o tile abre a visão já filtrada só com os agentes com sinal. — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, ações da lista:** Refresh, Export (CSV, mais de 30 campos), Add agent, Customize view (escolher colunas) e Search. Há ainda a alternância "Normal list" / "Compact list". — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **Agent 365, bloquear:** o caminho é Agents > All agents > agente > "Block" ou "Unblock" **logo abaixo do nome do agente** no painel de detalhe, com confirmação. O bloqueio vale para a organização inteira. Também existem "Remove", "Delete" e "Manage Ownerless Agents". — [Microsoft Learn: Agent actions](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-actions)
- **Agent 365, o registro sincronizado com outras plataformas (preview):** o admin instala, publica, bloqueia, desbloqueia, exclui e atribui dono novo direto do registro, inclusive para agentes do AWS Bedrock e do Google Cloud. — [Microsoft Learn: Agent registry convergence](https://learn.microsoft.com/en-us/entra/agent-id/agent-registry-convergence); [Tech Community: What's new in Agent 365, maio/2026](https://techcommunity.microsoft.com/blog/agent-365-blog/what%E2%80%99s-new-in-agent-365-may-2026/4516340)
- **Agent 365, aplicar o modelo de segurança no cadastro:** ao subir um agente, o passo 6 pede um "existing policy template", uma política própria ou a política padrão. — [Microsoft Learn: Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
- **ServiceNow AI Control Tower, inventário:** o "registro central de todos os ativos de IA". A descoberta é automática para o que é nativo (skills, agentes, modelos) e tem conectores para AWS Bedrock, Azure AI Foundry e Microsoft Agent 365. O produto sinaliza **duplicados prováveis** para um "AI steward" revisar e tem um "AI Inventory Enrichment Agent" que sugere o que falta nos registros. O agente gerenciado se desativa pelo "kill switch" no próprio registro. — [ServiceNow Docs: Managing your AI asset inventory](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/5GEQeQNnxerpqIvGQEme9Q); [ServiceNow Docs: Discovering AI assets](https://www.servicenow.com/docs/r/zurich/intelligent-experiences/aict-discovering-ai-assets.html); [ServiceNow: produto AI Control Tower **[marketing]**](https://www.servicenow.com/au/products/ai-control-tower.html)
- **ServiceNow, a ficha do ativo:** a página do ativo junta detalhes, fase do ciclo de vida, postura de risco e conformidade, achados de segurança, notas de monitoramento e valor realizado. — [ServiceNow Docs: Exploring AI Control Tower](https://www.servicenow.com/docs/r/SRy58xeijUUqttfwLgfrHQ/ArxN6qiAut4aZKym0_HaKg)
- **Zenity, a navegação:** o guia do usuário se organiza em quatro verbos: **Discover** (Guardian Agents, Shadow AI), **Assess** (Exposure Issues, AI Red Teaming), **Protect** (Incidents, AI Detection & Response) e **Enforce** (Boundaries, **Kill switch**). — [Zenity Docs (menu)](https://docs-next.zenity.io/user-guide/general)
- **Zenity, painel:** redesenhado em março de 2026 como "Agentic Hub", com o funil de risco, as lacunas de cobertura dos playbooks, a tendência de adoção e exportação em PDF. Os achados ("Total Findings") vão de Critical a Informational. — [Zenity Release Notes, mar/2026](https://docs-next.zenity.io/release-notes); [Zenity Platform **[marketing]**](https://www.zenity.io/platform)
- **Noma:** inventário contínuo de agentes, servidores MCP e ferramentas, e o "Agentic Risk Map" (out/2025), que desenha o raio de impacto de cada agente (as conexões, as ferramentas, as identidades e as fontes de dados). Em 2026 vieram o "Agent Access Control" e um registro. **[marketing / press release]** — [Help Net Security, 02/06/2026](https://www.helpnetsecurity.com/2026/06/02/noma-brings-visibility-and-access-governance-to-ai-agents-and-mcp-servers/); [DRJ: Agentic Risk Map](https://drj.com/industry_news/noma-security-launches-industry-first-agentic-risk-map-as-part-of-comprehensive-ai-agent-security-solution/)
- **SAP AI Agent Hub (LeanIX):** um inventário único de agentes SAP, próprios e de terceiros (Joule Studio, Copilot Studio e Azure AI Foundry via Entra ID, Google Agent Engine), de LLMs e de servidores MCP. Começa na descoberta e soma controle de identidade e acesso, mapeamento de conformidade e aprovação por decisão de arquitetura. O registro de um agente cria a identidade no SAP Cloud Identity Services. É um opcional do LeanIX APM. **[marketing / documentação SAP]** — [SAP AI Agent Hub](https://www.sap.com/products/artificial-intelligence/ai-agent-hub.html); [SAP Architecture Center](https://architecture.learning.sap.com/docs/ref-arch/jfhsd9); [LeanIX: AI Agent Hub](https://www.leanix.net/en/ai-agent-hub)

### Inferences
- Para a IA & Agentes: no topo, **4 contadores clicáveis** (Total · Sem dono · Descobertos não gerenciados · Em risco), e abaixo a tabela com a coluna "Riscos" só como número. "Suspender" fica no painel do agente, logo abaixo do nome, com confirmação e o alcance escrito ("vale para todos os usuários").
- O verbo da Zenity (Descobrir · Avaliar · Proteger · Impor) é um bom vocabulário de navegação, mas o projeto já tem apps próprios. Fica só como linguagem do "porquê" no wizard.
- A sinalização de duplicados e o agente de enriquecimento da ServiceNow mostram que o inventário calmo **sugere o que falta** em vez de exigir formulário (casa com a regra do projeto "o Renato não preenche formulário").
- O SAP AI Agent Hub é o par mais próximo do cliente SAP e o mais provável de estar no mesmo cliente. O nosso inventário deve conversar com ele (ou importar dele), não competir na descoberta de agentes fora do SAP.

### Gaps
- Não achei a descrição pública das colunas do inventário da Zenity, da Noma nem do SAP AI Agent Hub; as páginas são marketing ou ficam atrás de login.
- O que o "Kill switch" da Zenity faz (suspender, isolar, se dá para desfazer) não está na página pública que eu consegui ler.

---

## 3. Guardrails (regras e políticas): Purview DLP, Intune Security Baselines, Cloudflare WAF Managed Rules, CrowdStrike Prevention Policies, Wiz, Vanta e Drata

### Takeaway
Ninguém mostra centenas de regras soltas. O padrão é: **pacote pronto ligado por padrão** (o baseline ou o ruleset gerenciado), em que **só o que se desviou do padrão aparece** (override no nível do pacote, da tag ou da regra), mais um **modo simulação** antes de impor, com os alertas de simulação numa aba separada, e as **exceções como objeto próprio**, que vale acima do override. A intensidade vira um seletor de poucos níveis (Desligado, Cauteloso, Moderado, Agressivo), e não dezenas de chaves.

### Cited Findings
- **Purview DLP, simulação:** a política em "simulation mode" roda como se estivesse imposta, sem impor. Os resultados ficam separados dos da política imposta. A simulação dura até 15 dias e o resultado fica guardado 30 dias. — [Microsoft Learn: DLP simulation mode](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn)
- **Purview DLP, os alertas de simulação:** os alertas de uma política em simulação aparecem **só na aba de alertas de simulação**, não no console de alertas do DLP nem no Defender. O "Simulation overview" resume os itens varridos, os que bateram e os alertas. Quando a política atende ao objetivo, passa a "Enforce". — [Microsoft Learn: Get started with DLP simulation](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started)
- **Purview DLP, avisos ao usuário durante a simulação:** dá para ligar os "policy tips" na simulação, para educar o usuário antes de bloquear. — [Microsoft Learn: DLP simulation mode](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-learn)
- **Purview DLP, modelos:** os modelos prontos são de dados financeiros, de saúde e de privacidade, por país ou região. — [Microsoft Learn (training): Examine DLP policies](https://docs.microsoft.com/en-us/learn/modules/explore-examine-data-loss-prevention-microsoft-365/4-examine-data-loss-prevention-policies)
- **Intune Security Baselines:** dá para implantar o baseline sem mudar nada ou ajustar só o necessário. O editor mostra cada grupo e o **valor padrão** de cada configuração. A orientação é mudar só quando o padrão não serve, porque o padrão é quase sempre o mais restritivo. Na troca de versão, o admin escolhe entre manter as personalizações ou começar do padrão novo. — [Microsoft Learn: Security baselines overview](https://learn.microsoft.com/en-us/intune/device-security/security-baselines/overview); [Microsoft Learn: Configure security baselines](https://learn.microsoft.com/intune/intune-service/protect/security-baselines-configure)
- **Cloudflare WAF, rulesets gerenciados:** os pacotes prontos (Cloudflare Managed Ruleset, OWASP Core Ruleset e outros) trazem uma ação padrão em cada regra, que "varia conforme a severidade da regra". Os overrides valem no nível do ruleset, da **tag** (ex.: `wordpress`) ou da regra; os de ruleset e de tag valem também para as regras futuras. — [Cloudflare Docs: Managed Rules](https://developers.cloudflare.com/waf/managed-rules/)
- **Cloudflare WAF, exceções:** a exceção ("skip") é uma regra própria, avaliada em ordem, e **vale acima do override** ("Exceptions have priority over overrides"). As ações citadas incluem Block e Managed Challenge. — [Cloudflare Docs: Managed Rules](https://developers.cloudflare.com/waf/managed-rules/)
- **CrowdStrike, política de prevenção:** o machine learning na nuvem e no sensor tem limiares separados de detecção e de prevenção, cada um em **Disabled, Cautious, Moderate ou Aggressive**, e a detecção precisa ser pelo menos tão forte quanto a prevenção. O "Aggressive" alerta até no levemente suspeito e bloqueia só quando a certeza é alta. — [CrowdStrike Tech Center: ML prevention **[conteúdo do fornecedor]**](https://www.crowdstrike.com/blog/tech-center/prevent-malware-falcon-host-machine-learning/); [CrowdStrike Tech Center: Prevent malware](https://www.crowdstrike.com/blog/tech-center/prevent-malware-falcon/)
- **CrowdStrike, recomendação de terceiros:** "Moderate" como equilíbrio; o "Aggressive" sobe os falsos positivos. A recomendação é da InventiveHQ, não oficial. — [InventiveHQ](https://inventivehq.com/knowledge-base/crowdstrike/how-to-setup-prevention-policies-in-crowdstrike-falcon)
- **Wiz, "Issues" vs. "Findings":** a Wiz Issue é uma **combinação tóxica**: um recurso com probabilidade alta de ser comprometido **mais** impacto de negócio alto. O Security Graph junta vários fatores numa issue só. O achado que não está num caminho de ataque vira "Posture Issue", que agrupa achados de um domínio (vulnerabilidades, segredos, dados) para gerir a dívida. **[blog do fornecedor]** — [Wiz: The anatomy of a Toxic Combination](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk); [Wiz: Introducing Posture Issues](https://www.wiz.io/it-it/blog/introducing-posture-issues-transform-security-findings-into-actionable-outcomes)
- **Wiz, efeito da correlação (terceiros):** num exemplo atribuído à Wiz, 171 máquinas mal configuradas viraram 17 realmente expostas e exploráveis depois da busca por combinações tóxicas. — [Security Scientist (Q&A de terceiros)](https://www.securityscientist.net/blog/12-questions-and-answers-about-wiz-toxic-combinations/)
- **Wiz, remediação:** a IA sugere várias estratégias de correção a partir dos riscos e das evidências de cada issue, e o usuário escolhe a estratégia. **[blog do fornecedor]** — [Wiz: AI-powered remediation 2.0](https://www.wiz.io/blog/introducing-ai-powered-remediation-2-0)
- **Vanta, tela de testes:** os mais urgentes ficam no topo. Filtra-se por status e por norma, e a categoria fica na barra lateral, "para que cada líder foque na sua área". Cada teste tem um dono. O detalhe tem as abas Results (com "How to remediate" e criar tarefa no tracker integrado), Evidence, History, Tasks, Controls, Audits e Notes. "Edit SLAs" põe prazos por categoria, com a recomendação da Vanta quando o cliente não sabe. — [Vanta Help: The Tests page](https://help.vanta.com/en/articles/11345374-the-tests-page)
- **Vanta, desativar um teste:** o teste desativado sai do monitoramento e da lista de falhas. — [Vanta Help: Deactivated tests](https://help.vanta.com/en/articles/11345549-deactivated-tests)
- **Drata, tabela de testes:** as colunas são Name (com o selo Draft), Result (Passed / Failed / Error), **Findings** (o número de problemas), Status (Enabled / Disabled / Testing…), Category e Active connection. Os filtros incluem **Exclusions**, Control, Framework e Tickets. As ações em lote são Test now, Enable, Disable e Download CSV. — [Drata Help: Monitoring overview](https://help.drata.com/en/articles/13391811-monitoring-overview)
- **Drata, o botão de falha:** "Fix failure" indica que o Drata tem os dados e viu que a condição não foi cumprida (diferente de "Error", quando falta dado). — [Drata Help: Monitoring (clássico)](https://help.drata.com/en/articles/4790546-monitoring)

### Inferences
- Para os Guardrails: **um cartão por pacote** (ex.: "LGPD", "Dados mestres", "Agentes em produção"), com uma chave liga/desliga e um seletor de efeito (Alertar / Mascarar / Bloquear). Dentro do pacote, a lista mostra **por padrão só o que difere do padrão** (os overrides) e as exceções, e o "ver todas as regras" fica um clique abaixo. É o desenho do Intune com o da Cloudflare.
- O modo simulação do Purview resolve o medo de ligar o bloqueio: cada pacote nasce em "Simulação"; o alerta de simulação fica numa aba separada da Central de Ação; o cartão mostra "teria bloqueado N vezes em 15 dias" e o botão "Passar a impor".
- A distinção "Error" vs. "Failed" do Drata (falta dado vs. regra violada) é barata e evita o falso alarme. Vale para Guardrails e para Cyber Security.
- A "combinação tóxica" da Wiz é o melhor argumento para não mostrar achado solto: só vira caso o agente com acesso amplo **e** dado pessoal **e** sem dono.

### Gaps
- Não achei a tela pública da lista de políticas da Wiz nem da lista de regras do Google Workspace (não pesquisei o Google Workspace por falta de chamadas).
- Não confirmei se existe um modelo LGPD pronto no Purview DLP; a busca não o trouxe.
- Não achei a lista oficial atual das ações da CrowdStrike (rótulos e padrões do console); as fontes são o Tech Center do fornecedor e terceiros.

---

## 4. Raio-X (casos e investigação): Microsoft Defender/Sentinel incidents, Splunk Risk-Based Alerting, Wiz Issue, CrowdStrike

### Takeaway
O caso é **um agrupamento de alertas** contado como uma história. A primeira aba é a "Attack story" (as entidades suspeitas e um grafo que liga cada uma ao que atingiu), e o que é "um alerta a mais" soma pontos ao risco da entidade até cruzar um limiar. A linha do tempo põe o tempo no eixo x e a pontuação no eixo y.

### Cited Findings
- **Defender XDR, o incidente:** o incidente é um conjunto de alertas relacionados mais os dados de apoio. A página abre na aba "Attack story", com as entidades suspeitas (IPs, arquivos, processos) como evidência. O grafo liga essas entidades aos ativos atingidos (usuários, dispositivos, apps, caixas de e-mail), e cada entidade abre para detalhe e ação. — [Microsoft Learn: Investigate incidents](https://learn.microsoft.com/en-us/defender-xdr/investigate-incidents); [Microsoft Learn: Incidents overview](https://learn.microsoft.com/en-us/defender-xdr/incidents-overview)
- **Sentinel no Defender:** o Sentinel está disponível de forma geral dentro do portal unificado do Defender. — [Microsoft Learn: Incidents overview](https://learn.microsoft.com/en-us/defender-xdr/incidents-overview)
- **Sentinel graph:** o grafo novo do incidente mostra o alcance e o espalhamento do ataque, com replay e pivô, e uma visão de "blast radius" que exige o data lake e o graph do Sentinel. O grafo legado de investigação dependia do mapeamento de entidades e só valia para incidentes de até 30 dias. **[anúncio do fornecedor]** — [Tech Community: Introducing Microsoft Sentinel graph](https://techcommunity.microsoft.com/blog/microsoft-security-blog/introducing-microsoft-sentinel-graph-public-preview/4456368); [Tech Community: Anatomy of the change](https://techcommunity.microsoft.com/blog/microsoftsentinelblog/anatomy-of-the-change/4527934)
- **Defender, a fila de incidentes:** a fila é a tela de priorização de incidentes. — [Microsoft Learn: Incident queue](https://learn.microsoft.com/en-us/defender-xdr/incident-queue)
- **Splunk RBA, o "risk notable":** nasce sozinho quando uma regra associa pontos de risco a um objeto (usuário, máquina). A pontuação é a soma dos eventos que contribuíram (ex.: cinco eventos de 10 a 50 somam 150). Os eventos do mesmo objeto normalizado se agrupam e passam o limiar rápido. — [Splunk Help: Risk notables (ES 7.2)](https://help.splunk.com/en/splunk-enterprise-security-7/risk-based-alerting/7.2/identify-threat/risk-notables-in-splunk-enterprise-security)
- **Splunk RBA, a "Risk Timeline":** abre a partir do campo Risk Events na Incident Review. Mostra no máximo 100 eventos; o tempo fica no eixo x e a pontuação no eixo y, e a cor mais clara indica pontuação menor. — [Splunk Help: Risk Timeline (ES 7.2)](https://help.splunk.com/en/splunk-enterprise-security-7/risk-based-alerting/7.2/visualizations-to-evaluate-risk-notables/analyze-risk-events-using-the-risk-timeline-in-splunk-enterprise-security)
- **Wiz Issue como caso:** a issue já nasce correlacionada pelo grafo (o que está exposto, o que é vulnerável, o que alcança dado sensível) e traz a correção sugerida. **[blog do fornecedor]** — [Wiz: Toxic Combination](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk)
- **Agent 365, o risco do agente como mini-caso:** os sinais agrupados por severidade, a contagem de ocorrências e o link para o portal de origem. — [Microsoft Learn: Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)

### Inferences
- No Raio-X: o caso abre na **história em uma frase** ("O agente X leu 4.200 CPFs fora do horário, sem dono desde 03/11"), e depois mostra a linha do tempo (tempo × gravidade, à moda do Splunk) e um mini-grafo (agente, transação/tabela, dado, usuário). As abas Evidências, Ações tomadas e Notas ficam um clique abaixo.
- A pontuação por soma do Splunk evita abrir um caso por evento: o Raio-X abre caso só quando a soma do mesmo agente cruza o limiar. Isso deixa a fila calma.

### Gaps
- Não achei a documentação pública da tela de incidente da CrowdStrike Falcon (só material de prevenção).
- A tela de detalhe da Wiz Issue (o "drawer" e o grafo de evidências) fica atrás de login; só tenho o blog do fornecedor.

---

## 5. Central de Ação (pendências e correção): Secure Score Recommended actions, Vanta e Drata, GitHub Dependabot, Linear

### Takeaway
A lista de ações boa tem **ordem pronta** ("Most important", ou pontos restantes ÷ esforço), um **conjunto pequeno de status com nome** que inclui "Risco aceito" e "Resolvido de outro jeito", o **botão de correção dentro do próprio item** (o PR do Dependabot, o "Manage in…" do Secure Score), e um fechamento que acontece sozinho quando o sistema confirma. O desenho é calmo como o do Linear: a navegação apagada, as bordas suaves, poucos ícones.

### Cited Findings
- **Secure Score, os status:** "To address", "Planned", "Risk accepted" (sem pontos, dá para desfazer, fica no histórico), "Resolved through third party", "Resolved through alternate mitigation" (dão os pontos) e "Completed" (confirmado pelos dados, não muda à mão). — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Secure Score, o painel do item:** um "full page flyout" com "At a glance" (categoria, ataques que evita, produto), "User impact" e "Users affected", e "Implementation" (pré-requisitos, passo a passo, status atual). Os botões são "Manage in Microsoft Defender XDR" (vai à tela que corrige) e "Share" (link direto, e-mail, Teams, Planner). Tem também Notes e tags filtráveis. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
- **Dependabot, a lista:** a ordem padrão é "Most important" (impacto, se dá para agir, relevância). Há a aba "Closed", filtros por pacote, ecossistema, manifesto e "Reachability". — [GitHub Docs: Viewing and updating Dependabot alerts](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/viewing-and-updating-dependabot-alerts)
- **Dependabot, o detalhe:** o botão "Create Dependabot security update" fica no topo do alerta (ou o link para o PR que já existe). Dá para atribuir a uma pessoa, a um time ou a um agente de IA ("Assign to Agent"). "Dismiss" pede um motivo e um comentário opcional, e o alerta dispensado volta pelo "Reopen". — [GitHub Docs](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/viewing-and-updating-dependabot-alerts)
- **Dependabot, fechar sozinho e agrupar:** o PR de correção se liga ao alerta, e o merge marca o alerta como resolvido. As correções de segurança se agrupam num PR só por ecossistema. — [GitHub Docs: Dependabot security updates](https://docs.github.com/en/code-security/concepts/supply-chain-security/dependabot-security-updates); [GitHub Changelog: grouped security updates GA](https://github.blog/changelog/2024-03-28-dependabot-grouped-security-updates-generally-available/)
- **Compliance Manager, ações-chave:** a seção "Key improvement actions" lista as ações que mais sobem a nota. A ação se atribui a alguém, guarda documentação, notas e status, e a nota só sobe depois que a ação é testada (há teste automático). — [Microsoft Learn: Compliance Manager improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions); [Microsoft Learn: Compliance Manager scoring](https://learn.microsoft.com/purview/compliance-manager-scoring)
- **Vanta, as tarefas:** o resultado do teste tem "How to remediate" e "criar tarefa" no tracker integrado; os SLAs são por categoria. — [Vanta Help: The Tests page](https://help.vanta.com/en/articles/11345374-the-tests-page)
- **Vanta, a correção por IA:** o fornecedor gera a instrução de correção personalizada quando um teste falha. **[case do fornecedor]** — [Anthropic: case Vanta](https://www.anthropic.com/customers/vanta)
- **Drata, a ordem de trabalho antes da auditoria:** mirar 100% dos testes passando; clicar em cada falha para ver a pessoa, o ativo ou a configuração fora da regra; o status se atualiza na sincronização seguinte (em geral noturna). — [Drata Help: Pre-audit checklist](https://help.drata.com/en/articles/12020733-pre-audit-checklist-how-to-prepare-for-your-audit-with-drata)
- **Linear, a lista calma (refresh de mar/2026):** a navegação fica "alguns pontos mais apagada" para o conteúdo liderar. A estrutura deve "ser sentida, não vista" (divisórias de baixo contraste). Há menos ícones decorativos (saíram os fundos coloridos de ícone de time), controles mais compactos e uma paleta de cinza menos saturada. — [Linear: Behind the latest design refresh](https://linear.app/now/behind-the-latest-design-refresh); [Linear Changelog 12/03/2026](https://linear.app/changelog/2026-03-12-ui-refresh)

### Inferences
- Na Central de Ação: a **ordem padrão é "Mais importante"**, explicada numa linha ("sobe 6 pontos, esforço baixo"). Os status são os seis do Secure Score traduzidos (A fazer · Planejado · Risco aceito · Resolvido por outro meio · Concluído, confirmado pelo motor), e "Risco aceito" exige um motivo e fica no Cofre de Evidências.
- O botão principal de cada item é a **correção pronta**, no estilo Dependabot: "Gerar a correção" (a regra, a classe ABAP, o ajuste do papel) ou "Atribuir ao agente". A pessoa só aprova.
- Agrupar como o Dependabot (um PR por ecossistema) vira "uma ação para os 12 usuários com SAP_ALL", não 12 itens.

### Gaps
- Não achei a lista exata dos motivos de dispensa do Dependabot na página lida (ela não os enumera).
- Não li a página do Drata sobre as tarefas ("Tasks") nem a das tarefas da Vanta; não sei como elas mostram o prazo vencido.

---

## 6. Escudo LGPD (privacidade): Purview Compliance Manager, OneTrust

### Takeaway
A privacidade se mostra como **avaliações por norma** (a partir de modelos), cada uma com as **ações de melhoria** que sobem uma nota de conformidade, e a nota só sobe depois que a ação é testada, de preferência automaticamente. A OneTrust junta o mapa de dados, as avaliações (PIA/DPIA) e o risco residual em cada registro.

### Cited Findings
- **Compliance Manager:** a nota mede o progresso nas ações de melhoria dentro dos controles e começa pelo "Microsoft 365 data protection baseline". Os modelos servem para criar avaliações rápido. O filtro recalcula a nota na hora. — [Microsoft Learn: Compliance Manager](https://learn.microsoft.com/purview/compliance-manager); [Microsoft Learn: Compliance score calculation](https://learn.microsoft.com/purview/compliance-score-calculation)
- **Compliance Manager, teste automático:** algumas ações se testam sozinhas, com sinais de outras soluções do Purview e do Secure Score; o teste automático vem ligado para clientes novos. — [Microsoft Learn: Improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- **OneTrust:** automatiza avaliações de impacto, de fornecedor e de IA (PIA, DPIA, TIA) e o fluxo de mitigação. O mapa de dados "evergreen" é a base, e o registro de dados mostra o risco encontrado e o nível de **risco residual** depois dos controles aplicados. **[marketing]** — [OneTrust: Assessment automation](https://onetrust.com/products/assessment-automation/); [OneTrust: Data mapping automation (arquivo de 2021)](https://webcf.waybackmachine.org/web/20211005224655/https://www.onetrust.com/products/data-mapping-automation)
- **OneTrust, painéis:** num cliente (Univ. of Wisconsin), os painéis ficam no menu de risco, e cada perfil vê os dele. — [UW KB: OneTrust dashboards](https://kb.wisc.edu/security/114718)

### Inferences
- No Escudo LGPD: **uma avaliação "LGPD"** (o modelo pronto) com a nota e a lista de ações de melhoria (a mesma lista da Central de Ação, filtrada por LGPD). Cada ação diz se é **testada pelo motor** (automática) ou se depende de uma prova manual. Cada objeto SAP com dado pessoal mostra o risco "antes" e o "residual".
- O risco residual da OneTrust resolve a pergunta do DPO ("e depois do guardrail, o que sobra?") sem tela nova.

### Gaps
- Não achei a descrição pública da tela de avaliação da OneTrust (só marketing e o KB de um cliente).
- Não verifiquei se o Compliance Manager tem o modelo de avaliação da LGPD na lista atual.

---

## 7. Cofre de Evidências (auditoria): Vanta auditor view, Drata Audit Hub, AuditBoard

### Takeaway
A tela do auditor é uma **lista de pedidos** (o PBC ou a IRL) em que cada pedido mostra os controles ligados e a evidência já anexada. O status tem poucos valores (Pronto para auditoria · **Sinalizado** pelo auditor · Precisa de mais info), e o cliente pode **ver a tela como o auditor a verá** antes de abrir o acesso. O pacote da auditoria é um retrato num momento (zip).

### Cited Findings
- **Vanta, os status da evidência:** "Ready for audit" (o documento ou a política está anexado e responde pelo teste) e "Flagged" (o auditor sinalizou). Para reenviar: comentar, marcar "Request auditor review" e enviar, e o status volta a "Ready for audit". — [Vanta Help: Approve or flag evidence](https://help.vanta.com/en/articles/11346120-approve-or-flag-evidence-in-an-audit); [Vanta Help: Audit evidence](https://help.vanta.com/en/articles/11345427-audit-evidence)
- **Vanta, ver como o auditor:** em Audits > "Open audit", o cliente vê o que o auditor verá, e sai pelo "Exit audit view". Há visões "full" e "controlled" (visibilidade limitada), e o auditor não troca a visão. — [Vanta Help: How to view Vanta as an auditor](https://help.vanta.com/en/articles/11345983-how-to-view-vanta-as-an-auditor); [Vanta Help: Managing auditor views](https://help.vanta.com/en/articles/11565398-managing-auditor-views)
- **Vanta, IRL:** o pedido fica "Flagged" quando o auditor precisa de atualização, esclarecimento ou mais evidência. — [Vanta Help: Information Request List](https://help.vanta.com/en/articles/12293647-information-request-list-irl-in-vanta-public-preview)
- **Drata Audit Hub:** o Drata puxa sozinho as evidências do período da auditoria. Cada pedido mostra o resumo do que o auditor pede, os controles ligados e a evidência já anexada. O auditor usa a lista de pedidos como fila de trabalho e filtra por status ("New", "Needs more info"). Para os pedidos sem controle ligado, a IA sugere os controles com nível de confiança e uma explicação simples. Há pacotes pré-auditoria e de evidência de controle (zip, retrato num momento). — [Drata Help: What auditors can see in Audit Hub](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience); [Drata Help: Map audit requests with AI](https://help.drata.com/en/articles/16144674-map-audit-requests-to-dcf-controls-with-ai); [Drata: Audit Hub **[marketing]**](https://drata.com/products/compliance/audit-hub)
- **Drata, o alerta do próprio fornecedor:** um controle pode parecer "Ready" só por estar ligado a uma política; é preciso conferir que a evidência foi anexada. — [Drata Help: Pre-audit checklist](https://help.drata.com/en/articles/12020733-pre-audit-checklist-how-to-prepare-for-your-audit-with-drata)
- **Drata, a evidência contínua:** o auditor vê quando os testes rodaram e o que mudou, sem depender de um retrato pontual. **[marketing]** — [Drata: Monitoring and tests](https://drata.com/products/compliance/monitoring-and-tests)
- **AuditBoard:** quem usa elogia os pedidos PBC e a revisão de papéis de trabalho, e a colaboração em tempo real entre o dono do controle e o auditor. Uma queixa: o documento anexado ao PBC não passa para a seção de teste sem fechar o pedido. — [PeerSpot: AuditBoard reviews](https://www.peerspot.com/products/auditboard-reviews); [TrustRadius: AuditBoard](https://www.trustradius.com/products/auditboard)

### Inferences
- No Cofre de Evidências: um botão **"Ver como o auditor"** (copiado da Vanta) e, para cada evidência, só três status (Pronta · Sinalizada · Pedido novo). O pacote fica pronto num clique ("baixar o pacote de 01/10 a 31/10"), como o zip do Drata.
- A queixa do Drata ("Ready só por estar ligado") pede que o nosso "Pronta" exija a **prova gerada pelo motor**, não um vínculo.

### Gaps
- Não achei a documentação pública da tela de pedidos do AuditBoard (só avaliações).

---

## 8. Cyber Security (notas de segurança SAP e exposição): SecurityBridge, Onapsis, Avantra

### Takeaway
Os três vendem a **lista de notas de segurança e HotNews que se aplicam a cada sistema** (pelos componentes instalados), com CVSS e prioridade, e a **validação de que o patch entrou mesmo** (incluindo os passos manuais). O painel de postura dá uma nota por área (configuração Basis, código, patch, papéis e autorizações). Quase tudo o que se acha em público é marketing.

### Cited Findings
- **Onapsis, "SAP Notes Command Center" (no Assess):** a visão central do status de implementação das notas SAP na paisagem inteira. Um painel novo valida que os patches entraram, inclusive as configurações manuais e as soluções de contorno, e ajuda a planejar o "patch day". **[marketing / press release]** — [Help Net Security, 25/09/2025](https://www.helpnetsecurity.com/2025/09/25/onapsis-platform-enhancements/); [SAPinsider](https://sapinsider.org/articles/new-in-the-onapsis-platform-deeper-sap-insights-and-automated-defenses/)
- **Onapsis Assess:** painel com os dados e as tendências das varreduras recentes, em gráficos. **[marketing]** — [SAP Store: Onapsis](https://www.sap.com/uk/products/financial-management/partners/onapsis-inc-cybersecurity-compliance-platform-ea-edition.html)
- **Avantra:** acompanha as HotNews e as Security Notes e diz quais valem para quais sistemas pelos componentes instalados. A tela mostra uma tabela de HotNews com nota, título CVE, componente e CVSS. Ao cadastrar a credencial, ligam-se mais de 140 checagens SAP e o histórico é preenchido para trás. Checa usuários com permissão demais ou combinação errada (ex.: SAP_ALL). **[marketing]** — [Avantra: Patching & Security](https://www.avantra.com/platform/patching-security/); [Avantra: SecOps](https://www.avantra.com/platform/secops/); [Avantra: SAP security notes](https://avantra.com/sap-security-notes-maintaining-secure-sap-operations)
- **SecurityBridge:** uma interface Fiori dá a visão da postura por área (configuração Basis, código, gestão de patch, papéis e autorizações), com notas de segurança por área e o estado de saúde do sistema. **[marketing]** — [SecurityBridge: Security Dashboard](https://securitybridge.com/products/sapsecurity-dashboard) (a página devolveu 403 para a leitura automática; o conteúdo veio do resumo da busca); [Dark Reading](https://darkreading.com/application-security/securitybridge-introduces-the-sap-management-dashboard)

### Inferences
- No Cyber Security: no topo, **"N notas críticas se aplicam a M sistemas"** e o próximo patch day; a lista por nota mostra os sistemas afetados como chips. O status da nota diferencia "aplicada e validada" de "aplicada sem validação" (o diferencial do Onapsis).
- Cadastrar a conexão e as checagens ligarem sozinhas, com o histórico preenchido (Avantra), é o "padrão ligado" aplicado a SAP: nada a configurar no primeiro dia.

### Gaps
- Não achei, em fonte independente, captura de tela nem a descrição da navegação do SecurityBridge, do Onapsis ou do Avantra. A página do SecurityBridge bloqueou a leitura (403).
- Não achei avaliações G2 ou Gartner específicas sobre as telas desses três.

---

## 9. O que os usuários elogiam e reclamam nessas telas (G2, AWS Marketplace, PeerSpot, Tech Community)

### Takeaway
O elogio vai para o painel "intuitivo" que mostra a lacuna de uma vez. As queixas são **notificações demais**, **testes que falham por pequena deriva de configuração**, **contagens que misturam o que não é da norma do cliente**, a dificuldade de achar as coisas, e uma **nota que não bate com o que o cliente fez** (Secure Score).

### Cited Findings
- **Vanta, as queixas:** muitas notificações quando várias atividades correm juntas. Um usuário recebeu "16 testes precisam de atenção", mas a maioria não era do SOC 2. Falhas frequentes por pequenas derivas de configuração exigem manutenção constante. É difícil achar algo quando não se sabe onde está. Há pedidos de testes mais ajustáveis ao ambiente. — [G2: Vanta reviews](https://www.g2.com/products/Vanta/reviews); [AWS Marketplace: Vanta reviews](https://aws.amazon.com/marketplace/reviews/reviews-list/prodview-5ophamrbfxt44?rating=3)
- **Vanta, os elogios:** painel "muito intuitivo" e com "visibilidade clara da postura", o que facilita achar as lacunas. — [G2: Vanta reviews](https://www.g2.com/products/Vanta/reviews)
- **Drata:** quem usa valoriza o alerta que mostra o problema durante a preparação, e não na frente do auditor. — [G2 Discussion: Drata failing test](https://www.g2.com/discussions/how-do-drata-users-trace-the-cause-of-a-failing-test-during-audit-prep)
- **Secure Score, as queixas (Tech Community):** a pontuação é descontada quando a telemetria não confirma. Os Security Defaults não dão todos os pontos que a documentação promete. Não há um jeito simples de mandar feedback pelo portal (out/2025). — [Tech Community: SecureScore bugs](https://techcommunity.microsoft.com/discussions/microsoftthreatprotection/securescore-bugs/4408047/replies/4463327); [Tech Community: Security defaults points](https://techcommunity.microsoft.com/discussions/microsoft-security/secure-score-security-defaults-doesnt-award-full-points-for-improvement-points-s/2450346)
- **Secure Score, o risco aceito:** não dá pontos, e desde 2020 também não mexe no numerador nem no denominador. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions); [Tech Community: what's new in Secure Score preview (2020)](https://techcommunity.microsoft.com/t5/security-privacy-and-compliance/what-s-new-in-the-public-preview-for-microsoft-secure-score/ba-p/1160867)
- **AuditBoard:** elogio aos PBC e à colaboração; queixa do fluxo de documento entre o PBC e o teste. — [PeerSpot](https://www.peerspot.com/products/auditboard-reviews)

### Inferences
- Contar só o que é da norma escolhida pelo cliente (o filtro "do meu pacote") evita a queixa "16 testes, mas não eram do SOC 2".
- A deriva pequena deve ir para um resumo semanal, não para um alerta. Só o caso que passa o limiar (à moda do Splunk RBA) notifica.
- A nota precisa explicar cada ponto ("por que não subiu"), senão vira a queixa do Secure Score.

### Gaps
- A busca não trouxe nenhum tópico do Reddit; não tenho o sentimento do Reddit.
- Não achei avaliações do Gartner Peer Insights sobre as telas de ServiceNow AI Control Tower, Agent 365, Zenity ou Noma (são produtos novos).

---

## 10. Biblioteca de padrões (13 padrões) para o AI Governance for SAP

### Takeaway
Treze padrões cobrem os oito apps. Os de maior efeito na calma das telas são: o contador que vira filtro, o padrão ligado que mostra só o desvio, a simulação antes de impor, a combinação tóxica no lugar do achado solto e o "concluído" que só o sistema confirma.

### Cited Findings (padrão · par · quando usar · apps)
1. **Um número e a próxima ação.** A nota em % mais "pontos de possíveis", a tendência e as 3 a 5 ações ordenadas por ganho ÷ esforço. Par: Secure Score. Quando usar: na tela de entrada de postura. Apps: TC, LGPD. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
2. **Nota planejada.** Uma camada no gráfico mostra a nota quando as ações planejadas forem feitas. Par: Secure Score "Planned score". Quando usar: para motivar e justificar o plano. Apps: TC, CA. — [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
3. **Faixas com nome.** A nota vira "arriscado / aceitável / bom / ótimo". Par: SecurityBridge CRIS **[marketing]**. Quando usar: sempre que um número aparecer sozinho. Apps: TC, CS, LGPD. — [Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking/)
4. **O contador que vira filtro.** Os cartões do topo (Total, Sem dono, Não gerenciados, Em risco) filtram a lista com um clique, e o total não muda com o filtro. Par: Agent 365 Registry. Quando usar: em todo inventário ou lista grande. Apps: IA, CS, CA. — [Microsoft Learn: Agent Registry](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
5. **O top 3 com o "ver todos".** O cartão de visão geral mostra só os três piores e leva à lista já filtrada e ordenada. Par: o cartão "Agents at risk" do M365. Quando usar: na Torre, para cada app. Apps: TC. — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
6. **A contagem na linha e o painel por severidade.** A coluna mostra só o número; o clique abre um painel lateral em seções High/Medium/Low, com ocorrências e links para a origem. Par: "Risks" e "Risk details" do Agent 365. Quando usar: quando um objeto tem muitos sinais. Apps: IA, RX. — [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)
7. **O pacote ligado por padrão, mostrando só o desvio.** O pacote pronto entra ativo, com a ação padrão de cada regra pela severidade; o override vale por pacote, tag ou regra; a lista mostra o que mudou e esconde o resto. Pares: Intune Security Baselines, Cloudflare Managed Rules. Quando usar: em qualquer conjunto com dezenas ou centenas de regras. Apps: GR, CS. — [Microsoft Learn: Intune baselines](https://learn.microsoft.com/en-us/intune/device-security/security-baselines/overview); [Cloudflare Docs](https://developers.cloudflare.com/waf/managed-rules/)
8. **Simular antes de impor.** A regra nasce em simulação, os alertas ficam numa aba separada (não poluem a fila real), o resumo mostra "o que teria acontecido" e o botão "Passar a impor". Par: Purview DLP simulation mode. Quando usar: em toda regra com efeito de bloqueio ou de mascaramento. Apps: GR, LGPD. — [Microsoft Learn: DLP simulation](https://learn.microsoft.com/en-us/purview/dlp-simulation-mode-get-started)
9. **A intensidade em poucos níveis.** Um seletor Desligado / Cauteloso / Moderado / Agressivo no lugar de dezenas de chaves, com a regra "detectar ≥ prevenir". Par: CrowdStrike Prevention Policy **[conteúdo do fornecedor]**. Quando usar: no efeito de um pacote de guardrails. Apps: GR. — [CrowdStrike Tech Center](https://www.crowdstrike.com/blog/tech-center/prevent-malware-falcon-host-machine-learning/)
10. **A exceção como objeto, acima do override.** A exceção tem o alcance, o motivo e a ordem, e vale acima do ajuste da regra; aparece numa lista própria. Par: Cloudflare "Exceptions". Quando usar: quando um usuário ou um job precisa passar por uma regra. Apps: GR, CE (a exceção é evidência). — [Cloudflare Docs](https://developers.cloudflare.com/waf/managed-rules/)
11. **A combinação tóxica no lugar do achado solto.** Só vira item crítico o que junta a probabilidade alta e o impacto alto; o resto fica em "dívida de postura", agrupado por domínio. Par: Wiz Issues vs. Posture Issues **[blog do fornecedor]**. Quando usar: para não afogar a fila. Apps: RX, CA, IA. — [Wiz](https://wiz.io/blog/the-anatomy-of-a-toxic-combination-of-risk); [Wiz Posture Issues](https://www.wiz.io/it-it/blog/introducing-posture-issues-transform-security-findings-into-actionable-outcomes)
12. **O caso por soma de risco, com a linha do tempo.** Os eventos somam pontos no mesmo objeto, e o caso abre quando passa o limiar; a linha do tempo põe o tempo no x e a pontuação no y; o caso abre na "história". Pares: Splunk RBA, Defender "Attack story". Quando usar: na investigação. Apps: RX. — [Splunk Help](https://help.splunk.com/en/splunk-enterprise-security-7/risk-based-alerting/7.2/identify-threat/risk-notables-in-splunk-enterprise-security); [Microsoft Learn: Investigate incidents](https://learn.microsoft.com/en-us/defender-xdr/investigate-incidents)
13. **A correção pronta dentro do item, fechada pelo sistema.** O botão principal gera a correção (o PR), dá para atribuir a um agente, o merge fecha o item sozinho, e o "Concluído" não se marca à mão. Há um conjunto curto de status, que inclui "Risco aceito" com motivo e "Resolvido por outro meio". Pares: Dependabot, Secure Score. Quando usar: em toda pendência. Apps: CA, CS. — [GitHub Docs](https://docs.github.com/en/code-security/dependabot/dependabot-alerts/viewing-and-updating-dependabot-alerts); [Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-improvement-actions)
14. **"Ver como o auditor" e três status de evidência.** A pré-visualização da visão do auditor; os status Pronta / Sinalizada / Pedido novo; o pacote do período num clique. Pares: Vanta auditor view, Drata Audit Hub. Quando usar: no Cofre. Apps: CE. — [Vanta Help](https://help.vanta.com/en/articles/11345983-how-to-view-vanta-as-an-auditor); [Drata Help](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience)
15. **A lista calma.** A navegação apagada, as divisórias de baixo contraste ("sentidas, não vistas"), poucos ícones, controles compactos, a alternância normal/compacta, e colunas escolhidas pelo usuário. Pares: o refresh do Linear (2026), "Compact list" e "Customize view" do Agent 365. Quando usar: em todas as listas. Apps: todos. — [Linear](https://linear.app/now/behind-the-latest-design-refresh); [Microsoft Learn](https://learn.microsoft.com/en-us/microsoft-365/admin/manage/agent-registry)

Complemento do estado vazio (sem par de segurança documentado): o guia Fiori manda dizer para que serve o estado vazio, por que o usuário o vê e o que pode fazer em seguida, e manda que ele nunca pareça vazio ou negativo. A UX Planet sugere celebrar o "nada a reportar" ("You're all caught up!"). — [SAP Fiori: Designing for empty states](https://www.sap.com/design-system/fiori-design-web/v1-136/foundations/best-practices/global-patterns/designing-for-empty-states); [UX Planet: Empty state design](https://uxplanet.org/empty-state-design-a-practical-guide-94ad0adbda45)

### Inferences
- Mapa rápido por app: **TC** 1, 2, 3, 5 · **IA** 4, 6, 11 · **GR** 7, 8, 9, 10 · **RX** 6, 11, 12 · **CA** 2, 11, 13 · **LGPD** 1, 3, 8 · **CE** 10, 14 · **CS** 3, 4, 7, 13 · **todos** 15 e o estado vazio.
- Como o produto roda em Fiori ou UI5 no FLP do cliente, o guia Fiori de estados vazios é a referência formal. O "tudo certo" deve dizer o que foi checado e quando ("140 checagens, 0 desvios, conferido às 08:12") e oferecer o próximo passo, em vez de uma tela em branco.
- Os padrões 7, 8 e 11 são os que mais servem à decisão do projeto "menos complexidade, não menos valor": reduzem o que aparece sem tirar a cobertura.

### Gaps
- Sem fonte para o padrão Apple de "you're all set"; a busca não trouxe as HIG da Apple.
- Contagem de itens acima da dobra: nenhum par documenta isso em público. O número 3 do cartão "Agents at risk" é o único limite explícito que achei.
- Não pesquisei Google Workspace Rules, Google SecOps nem a tela de incidente da CrowdStrike por limite de chamadas; ficam para uma rodada nova, se fizer falta.

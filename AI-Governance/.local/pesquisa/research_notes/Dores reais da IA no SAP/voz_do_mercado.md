# Voz do mercado: dores reais de governança e segurança de IA no universo SAP (2025-2026)

Pesquisa feita em 26/11/2026. Legenda de fonte: **[VoC]** = voz do cliente (usuário, grupo de usuários, pesquisa com clientes, consultor independente falando como praticante); **[Fornecedor]** = SAP, parceiro ou vendedor de ferramenta; **[Analista/Imprensa]** = analista ou jornalista. Por regra de direitos autorais, as falas abaixo vêm em **paráfrase** (marcada "paráfrase"), com no máximo uma citação literal curta no arquivo; a fonte de cada uma está no link.

Limite importante da coleta: a busca não devolveu nenhum fio do Reddit (r/SAP, r/sysadmin, r/cybersecurity), do Hacker News nem pergunta do SAP Community sobre estes temas; a voz do cliente que se achou vem de grupos de usuários (DSAG, ASUG), pesquisas (SAPinsider, ASUG, DSAG) e comentários de leitores na imprensa. Ver "Gaps" em cada seção.

## 1. Quais são as 10 dores e perguntas recorrentes (com sinal de frequência)?

### Takeaway
As dores que mais se repetem em 2026 não são técnicas de ataque, e sim de **controle e confiança**: o que um agente de IA pode fazer no SAP (API Policy 2.2.2), quanto vai custar (AI Units, tokens), se dá para rastrear e provar o que a IA fez, se os perfis e a SoD já existentes viram risco quando um agente herda o usuário, e se os dados mestres estão em condição de alimentar a IA. Segurança e privacidade aparecem como barreira número 1 para escalar além do piloto.

### Cited Findings

**Dor 1: "O que é permitido? Meu agente (Copilot, Claude, MCP próprio) ainda pode chamar o S/4?" (API Policy v4/2026, seção 2.2.2) — sinal alto (DSAG, Forrester, The Register, CIO, Techzine, Computerwoche, abril a outubro de 2026)**
- A seção 2.2.2 da API Policy (abril de 2026) proíbe usar APIs SAP com sistemas de IA (semi)autônomos ou generativos que planejam, escolhem ou executam sequências de chamadas, fora das arquiteturas endossadas pela SAP. [Analista/Imprensa] — [CIO, 04/05/2026](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- Caminhos endossados citados: Joule Agents, MCP Gateway do Integration Suite, Business Data Cloud e A2A pelo Agent Gateway; um agente que chamava OData do S/4 direto precisaria ser rearquitetado via BTP/BDC. [Analista] — [Forrester](https://www.forrester.com/blogs/sap-is-attempting-to-become-the-gatekeeper-of-enterprise-ai-cios-should-push-back/); [CData](https://www.cdata.com/blog/sap-api-policy-ai-strategy) [Fornecedor]
- DSAG (Jens Hungershausen, presidente): só serão suportadas com segurança as integrações cujas interfaces a SAP publicou e documentou; pede mais tempo de transição (paráfrase). [VoC] — [CIO, 04/05/2026](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- DSAG (Stefan Nogly, CTO): vê grande necessidade de esclarecimento e adaptação; quer escrito na policy que as integrações existentes não são afetadas (paráfrase). [VoC] — [CIO](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- Muitos clientes rodam PoCs e pilotos baseados na leitura anterior do uso de API, que a policy pode interromper. [VoC relatado] — [CIO](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- DSAG (Michael Bloch, out/2026): a publicação da policy foi um fracasso — duas páginas seguidas de 18 páginas de FAQ (paráfrase). [VoC] — [IT-Onlinemagazin, 13/10/2026](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Consultor independente Marian Zeis: a SAP é lenta para publicar e melhorar APIs/templates; limitar a APIs documentadas dá à SAP o poder de governar, monitorar e estrangular o desenvolvimento do cliente (paráfrase). [VoC praticante] — [The Register, 29/04/2026](https://www.theregister.com/2026/04/29/new_sap_api_policy_provokes/)
- Leitores do The Register: um diz não ver como a SAP pode ditar como o cliente usa uma API fornecida (4 votos); outro chama de aprisionamento definitivo (6 votos). [VoC, comentário] — [Fórum The Register](https://forums.theregister.com/forum/all/2026/04/29/new_sap_api_policy_provokes/)
- Contraponto da SAP: CEO Christian Klein disse que nenhum cliente ou parceiro precisa se preocupar; o porta-voz disse que a policy não restringe agentes de terceiros de acessar a SAP. [Fornecedor] — [The Register](https://www.theregister.com/2026/04/29/new_sap_api_policy_provokes/); [Techzine](https://www.techzine.eu/blogs/applications/141323/sap-blocks-external-ai-agents-salesforce-and-servicenow-dont/)
- Divergência: Techzine lê como proibição de agentes externos; ERP Today lê que integrações documentadas e ABAP próprio legítimo ficam intactos. [Imprensa] — [Techzine](https://www.techzine.eu/blogs/applications/141323/sap-blocks-external-ai-agents-salesforce-and-servicenow-dont/); [ERP Today](https://erp.today/sap-api-policy-integrations-custom-abap-ai-agents/)

**Dor 2: "Quanto vai custar?" (AI Units, tokens, contratos que mudam) — sinal alto (DSAG Jahreskongress out/2026, Bloomberg, blogs de licenciamento)**
- No Jahreskongress 2026, quatro diretores da DSAG criticaram modelos de custo pouco claros, contratos complexos e novas dependências técnicas, embora aprovem a direção estratégica. [VoC] — [IT-Onlinemagazin, 13/10/2026](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Bloch (DSAG): empresas não conseguem avaliar o benefício econômico de cada caso de uso de IA; quer ferramenta da SAP que atribua o consumo de IA a cada caso de uso; contratos referenciam páginas que mudam depois da assinatura (cobrança de IA, escopo do RISE) (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Hüttmann (DSAG): a IA precisa se pagar, considerando preço de licença e tokens consumidos por tarefa (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Thomas Henzler (presidente da DSAG): os preços das soluções existentes não caem, a IA vem por cima; a DSAG vai olhar o benefício de cada agente (paráfrase). [VoC] — [CIO.de](https://www.cio.de/article/3682089/dsag-chef-henzler-wir-erwarten-klare-spielregeln-von-sap.html); [Computerwoche](https://www.computerwoche.de/article/4237500/dsag-chef-thomas-henzler-wir-erwarten-klare-spielregeln-von-sap.html)
- Nogly (DSAG): quer valores de consumo confiáveis para planejar; ofertas grátis até dezembro de 2026 são só um começo (paráfrase). [VoC] — resumo de busca de [Jeko](https://www.jeko.com/dsag-begruesst-mehr-kontrolle-und-offenheit-bei-ki-und-setzt-sich-fuer-planbare-kosten-ein/) (não abri a página inteira)
- DSAG Investitionsreport 2026: 79% veem a viabilidade econômica como fator central dos investimentos SAP. [VoC, pesquisa] — [IT-Business, 28/10/2026](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- ASUG Pulse 2026 (663 membros, dez/2025): 61% nas Américas citam orçamento como desafio número 1 (+7 pontos em um ano); a migração consome o orçamento e a IA vem depois. [VoC, pesquisa] — [ASUG](https://www.asug.com/insights/3-key-themes-revealed-by-the-2026-pulse-of-the-sap-customer-research); [CIO](https://www.cio.com/article/4170434/sap-customers-say-migration-is-eating-their-budgets-and-ai-is-next-in-line.html)
- Bloomberg (fev/2026, via secundário): clientes e revendedores acham o Joule difícil, limitado e caro para o que entrega; a SAP não publicou base para o ganho de ~20% que alega. [Imprensa, relato de VoC] — [Startup Fortune](https://startupfortune.com/sap-keeps-promoting-its-joule-ai-tools-but-still-hasnt-published-numbers-to-test-them/) (não confirmei no Bloomberg original)
- Preço oficial: o premium é cobrado em AI Units por consumo (agentes padrão e avançados por ação). Blogs relatam que unidades vencem em 12 meses sem rolagem, e o preço por unidade varia muito entre fontes (conflito não resolvido). [Fornecedor] — [SAP pricing](https://www.sap.com/products/artificial-intelligence/pricing.html); [Fornecedor/blog] [Redress Compliance](https://redresscompliance.com/sap-ai-and-data-licensing-strategies-after-the-july-2025-changes)

**Dor 3: segurança, privacidade e governança como barreira para sair do piloto — sinal alto (ASUG, SAPinsider, DSAG)**
- Pesquisa ASUG/SAP/Microsoft/Intel (início de 2026, 142 membros com IA no SAP): governança, segurança e alinhamento operacional foram as maiores barreiras; cerca de 10% prontos para escalar; ~25% citam qualidade de dados. Blake Baltazar (ASUG): a barreira é a prontidão de execução, não a tecnologia (paráfrase). [VoC, pesquisa patrocinada pela SAP] — [TechTarget, 25/08/2026](https://www.techtarget.com/enterprise-software/feature/SAP-AI-customers-link-scale-to-governance-security-operational-uses)
- 41% pilotando, 24% em implantação ativa, 10% em escala empresarial (estudo ASUG-Microsoft-Intel, fev/2026). [VoC, pesquisa] — [ASUG](https://www.asug.com/insights/asug-research-2026-pulse-of-the-sap-customer-research) (via resumo de busca)
- DSAG (pesquisa de janeiro de 2026): 43% já implementaram casos de uso de IA, a maioria PoC/teste e **a maioria com soluções não SAP**; obstáculos: maturidade, integração, governança e acesso difícil às funções de IA da SAP. [VoC, pesquisa] — [IT-Business, 28/10/2026](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- SAPinsider "Cloud and AI Security for SAP" (jul-out/2025): 50% dizem que técnicas de ataque com IA contra ERP/SAP são o fator que mais molda a estratégia; 41% dizem que adotar IA exige mais planejamento de segurança; preocupações citadas: qualidade de dados, complexidade de integrar IA não embarcada, conformidade regulatória, **não expor dado sensível** e monitorar modelos. [VoC, pesquisa com patrocínio] — [SAPinsider PDF, out/2025](https://sapinsider.org/wp-content/uploads/2025/10/SAPinsider-Benchmark-Research-Report-Cloud-and-AI-Security-for-SAP-Oct-2025.pdf)
- Mesma pesquisa: 52% dizem que o CIO/executivos de TI é quem cuida da estratégia de segurança de IA para SAP; só 5% dos iniciantes têm o CoE SAP como dono. [VoC, pesquisa] — [SAPinsider PDF](https://sapinsider.org/wp-content/uploads/2025/10/SAPinsider-Benchmark-Research-Report-Cloud-and-AI-Security-for-SAP-Oct-2025.pdf)
- SAPinsider "AI Adoption and Maturity" (dez/2025, via Neptune): 74% em fase inicial; 63% têm precisão/confiabilidade como maior preocupação; 49% exigem RBAC mapeado às autorizações SAP. [VoC, via fornecedor] — [Neptune Software](https://www.neptune-software.com/resources/ai-sap-enterprises-sapinsider-research/) (números de segunda mão)

**Dor 4: "Dá para rastrear e provar o que a IA/agente fez?" (trilha, auditoria, soberania) — sinal médio**
- Hüttmann (DSAG): processo autônomo só gera confiança se a empresa puder rastrear e verificar o que o sistema faz; autonomia sem soberania de IA cria nova dependência (paráfrase). [VoC] — [IT-Onlinemagazin, 13/10/2026](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Haag (DSAG): a governança de agentes tem de valer também para agentes próprios do cliente e de terceiros; é preciso saber quem escolhe o modelo e o que acontece quando ele é trocado (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- SAPinsider: 39% ainda usam auditoria manual e avaliação periódica para detectar ameaças no SAP (45% no grupo majoritário). [VoC, pesquisa] — [SAPinsider PDF](https://sapinsider.org/wp-content/uploads/2025/10/SAPinsider-Benchmark-Research-Report-Cloud-and-AI-Security-for-SAP-Oct-2025.pdf)
- Fora do SAP, mas na mesma dor: 86,8% de 500 CISOs dos EUA dizem não ver que dados as ferramentas de IA trocam com aplicações SaaS (pesquisa patrocinada pela Vorlon). [VoC, fornecedor] — [Kiteworks, resumo](https://www.kiteworks.com/cybersecurity-risk-management/ciso-ai-risk-without-resources/) (não abri o relatório original)

**Dor 5: "O Joule/agente respeita as autorizações? E a SoD que já está errada?" — sinal médio**
- A SAP afirma que o Joule não acrescenta permissão; o que o perfil do usuário nega continua negado. [Fornecedor] — [SAP Community, blog da SAP](https://community.sap.com/t5/technology-blog-posts-by-sap/trust-and-security-boundaries-from-joule-to-sap-cloud-erp-private/ba-p/14515397)
- A preocupação de praticantes é outra: o agente herda os conflitos de SoD do usuário que delega (ex.: comprador com dois acessos conflitantes delega liberação de pedido). [Fornecedor/consultoria] — [Nashcon, 06/10/2026](https://nashcon.de/sap-joule-authorization-model-cis-sod-2026-10-06-en/)
- O Joule cruza dados de vários módulos numa resposta, então é preciso auditar o efeito combinado dos perfis sobrepostos; perfil bagunçado faz o Joule parecer inconsistente entre usuários. [Consultoria] — [Technical Gyan Guru](https://technicalgyanguru.com/sap-joule-security-governance-guide/); [SAPinsider](https://sapinsider.org/blogs/sap-joule-inherits-customers-erp-security-model)
- O controle humano no meio só é bom quanto a pessoa que aprova. [Consultoria] — [SAPinsider: que ações do agente ainda precisam de aprovação](https://sapinsider.org/blogs/how-sap-teams-can-decide-which-ai-agent-actions-still-need-approval)

**Dor 6: dados mestres ruins tornam a IA perigosa ("a IA amplifica a sujeira") — sinal alto**
- Geoff Scott (CEO da ASUG): com dado errado os agentes saem do controle; no primeiro dia será muita fé cega (paráfrase). [VoC, grupo de usuários] — [TechTarget, 25/08/2026](https://www.techtarget.com/enterprise-software/feature/SAP-AI-customers-link-scale-to-governance-security-operational-uses)
- Hüttmann (DSAG): primeiro arrumar dados mestres, centros de custo, regras de aprovação e variantes de processo, senão a IA não roda confiável (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Haag (DSAG): a SAP vende o futuro, os clientes ainda estão no presente (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)

**Dor 7: código ABAP gerado por IA ("vibe coding") sem checagem de autorização e sem marca no transporte — sinal médio, voz quase toda de fornecedor**
- A IA gera ABAP sintaticamente válido mas sem a lógica de autorização de negócio; a responsabilidade pelo código é 100% do cliente. [Fornecedor] — [Onapsis](https://onapsis.com/blog/vibe-coding-security-risks-sap-clean-core/)
- ATC e Code Inspector nas variantes padrão checam mais qualidade que segurança; sugere marcar no transporte o código assistido por IA. [Fornecedor] — [snok.ai/SecurityBridge](https://snok.ai/en/news/blog/secure-ai-generated-abap-securitybridge/)
- Sinal de praticantes: projetos open source de "release gate" por ordem de transporte com LLM (NO_GO para risco de autorização). [VoC indireto, GitHub] — [sap-transport-gate](https://github.com/shrek-abaper/sap-transport-gate); [Hochfrequenz ai-abap-code-review-service](https://github.com/Hochfrequenz/ai-abap-code-review-service)
- Artigo brasileiro sobre o TechEd 2026: agentes aumentam o volume e a velocidade das mudanças, o que torna a gestão de mudanças mais necessária; IA no ABAP passa a ter custo por uso. [Consultoria BR] — [Qametrik](https://qametrik.com/sap-teched-2026-agentes-joule-governanca/)

**Dor 8: servidores MCP no SAP — o que expõem e quem controla — sinal médio, voz de praticante via projetos**
- No servidor ADT MCP oficial, a restrição por destino/pacote vale para escrita, mas **a leitura de todos os pacotes é permitida** independentemente da restrição; desligando a preferência, nada é restrito. [Fornecedor, documentação] — [SAP Help: Enabling ADT MCP Server](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/enabling-adt-mcp-server-6f6e72852b9746ffbe083d5a818fbbec)
- Projetos da comunidade nascem justamente para pôr trava: ARC-1 (padrão só leitura, mutação com portão, checklist de produção), abap-adt-mcp (PRD só leitura, data preview negado). [VoC praticante] — [ARC-1 / blog de Marian Zeis, 27/04/2026](https://blog.zeis.de/posts/2026-04-27-arc-1/); [abap-adt-mcp security](https://github.com/williansaez/abap-adt-mcp/security)
- A especificação MCP não impõe segurança; mapeamento de identidade e consentimento têm de ser construídos à parte; recomenda auditar quais campos SAP ficam expostos. [Imprensa/fórum] — [WindowsForum](https://windowsforum.com/news/beneering-opens-sap-procurement-to-ai-assistants-via-mcp-copilot-and-security-considerations.453793)
- Há uma lista comunitária de servidores MCP para SAP, sinal do volume de ferramentas que ninguém inventaria no cliente. [VoC praticante] — [marianfoo/sap-ai-mcp-servers](https://github.com/marianfoo/sap-ai-mcp-servers)

**Dor 9: shadow AI — funcionário colando dado SAP no ChatGPT — sinal genérico alto, específico de SAP baixo**
- 49% dos funcionários usam IA não autorizada (BlackFog/Sapio, jan/2026, 2.000 pessoas); 66% (PagerDuty, abr/2026); faixa crível de metade a dois terços. [Pesquisas de fornecedor] — [guptadeepak](https://guptadeepak.com/ciso/benchmarks/shadow-ai-employee-usage/); [Arthur.ai](https://www.arthur.ai/column/how-to-read-ai-security-vendor-survey)
- 88% dos CISOs relatam algum uso não sancionado de IA (Okta, 306 executivos, 2026). [Fornecedor] — [Okta](https://www.okta.com/newsroom/articles/global-ciso-insights-2026/)
- Nenhuma pesquisa achada mede especificamente dado SAP/ERP colado em IA pública (ver Gaps).

**Dor 10: dependência e perda de soberania (on-premise e ECC fora da festa) — sinal médio**
- DSAG: 54% ainda usam ECC/Business Suite; 56% rodam S/4 on-premise; a DSAG não quer a IA amarrada a contrato de nuvem nem o on-premise em desvantagem; o ECC Connector serve mais a grandes empresas que às médias. [VoC, pesquisa] — [IT-Business, 28/10/2026](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- Hüttmann (DSAG): abertura entre SAP e não SAP, entre releases, e para cliente on-premise rodar o próprio modelo de linguagem (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Gartner (Christian Hestermann): a policy pode ser lida como esforço de controlar o acesso às capacidades da plataforma SAP. [Analista] — resumo de busca citando [Techzine](https://www.techzine.eu/blogs/applications/141323/sap-blocks-external-ai-agents-salesforce-and-servicenow-dont/)

### Inferences
- Ordem por frequência/força do sinal (julgamento meu, a partir do número de fontes independentes e de pesquisas com percentual): 1) o que é permitido pela API Policy; 2) custo e previsibilidade; 3) segurança/privacidade/governança travando a escala; 4) dados mestres; 5) rastrear e provar o que a IA fez; 6) autorização e SoD herdadas pelo agente; 7) dependência/soberania (on-prem, modelo próprio); 8) MCP e ferramentas de IA sem inventário; 9) ABAP gerado por IA sem controle no transporte; 10) shadow AI com dado SAP.
- O dado da DSAG de que a maioria dos casos de IA roda em **soluções não SAP** e a policy 2.2.2 juntos criam a pergunta central do cliente em 2026: "como uso IA de terceiros no meu SAP sem violar o contrato e sem perder o controle?". Isso é governança por cima de ferramentas, não mais uma ferramenta de IA.
- O pedido de Bloch (atribuir consumo de IA a cada caso de uso) é um requisito concreto de produto que o cliente formulou em público.

### Gaps
- Nenhum fio do Reddit, Hacker News ou pergunta do SAP Community foi devolvido pelas buscas; não há contagem de votos/respostas dessas comunidades. Recomenda-se busca manual nesses sites (a ferramenta de busca é só EUA e não indexou bem).
- LinkedIn de arquitetos/Basis/CISOs: não acessível pela busca.
- UKISUG e o relatório completo do ASUG Pulse 2026 (só para membros) não foram lidos; os percentuais do ASUG são de resumos.
- A pergunta "como audito mudanças feitas por IA nos transportes" tem pouca voz de cliente; quase tudo é de fornecedor (Onapsis, SecurityBridge).
- Data de vigência da policy (9 de junho vs. julho de 2026) diverge entre fontes; não confirmada.

## 2. Quais dores NÃO têm boa resposta hoje (pergunta sem solução)?

### Takeaway
Sem resposta hoje: (a) o limite exato do permitido para agente de terceiros e como provar conformidade com a 2.2.2; (b) custo previsível por caso de uso; (c) um inventário e trilha únicos do que todas as IAs (Joule, Copilot, Claude, MCP, scripts) fizeram no SAP, inclusive agentes próprios e de terceiros; (d) a SoD do agente; (e) o selo de "código gerado por IA" no transporte.

### Cited Findings
- **Permitido vs. proibido**: a DSAG diz que a lista de APIs no API Hub é mal mantida e desatualizada, que a SAP pode revogar liberação sem critério publicado e que "arquiteturas endossadas" não tem definição. [VoC, via resumo de busca] — [Organisator.ch, 29/04/2026](https://www.organisator.ch/en/management/it/2026-04-29/dsag-kritisiert-neue-sap-api-policy/); [CIO](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- Um analista argumenta que a restrição é inaplicável na leitura mais forte, pois a SAP não distingue no fio o tráfego de agente do humano — ou seja, o cliente fica sem saber se está em conformidade. [Analista] — [shubhendu.ai](https://shubhendu.ai/blog/sap-api-policy-architecture-spec)
- O modelo de "fair use" prometido pela SAP tem detalhes desconhecidos, e a DSAG pede que fiquem escritos na policy. [VoC] — [CIO](https://www.cio.com/article/4166172/dsag-criticizes-saps-new-api-policy.html)
- **Custo por caso de uso**: Bloch pede ferramenta que atribua o consumo de IA ao caso de uso; não existe hoje (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- As novas ofertas de agentes vieram sem preço nem valor de contrato incremental. [Imprensa, via resumo] — [ERP Pilot](https://www.erp-pilot.com/erp/systems/sap-s4hana-public-cloud/agents)
- **Governança que cubra agente próprio e de terceiro**: Haag pede isso; a SAP posiciona o AI Agent Hub (sobre o LeanIX) para agentes SAP e não SAP, e os assistentes de governança e de acesso estão no roadmap: Governance Assistant previsto para GA no 4º tri de 2026 e Access Governance and Security Assistant no 1º tri de 2027. [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/); [Fornecedor] [SAP Connect 2026 guide](https://www.sap.com/topics/events/connect/innovation-news-guide-2026); [ITForum](https://itforum.com.br/noticias/sap-empresa-autonoma-joule-coracao-ia/)
- Henzler: duvida que os agentes de hoje entreguem a autonomia descrita — muitos são workflows com IA por cima; atravessar fronteiras de sistema ainda não está provado (paráfrase). [VoC] — [IT-Onlinemagazin](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- **SoD do agente**: o conflito do usuário que delega continua vivo no agente; os textos achados só recomendam revisar, sem mecanismo pronto. [Consultoria] — [Nashcon](https://nashcon.de/sap-joule-authorization-model-cis-sod-2026-10-06-en/)
- **IA no transporte**: a proposta de marcar código assistido por IA no transporte vem de fornecedor; o ATC padrão não cobre segurança. [Fornecedor] — [snok.ai](https://snok.ai/en/news/blog/secure-ai-generated-abap-securitybridge/); um arquivo ABAP isolado não serve de portão por ordem de transporte, segundo o projeto [sap-transport-gate](https://github.com/shrek-abaper/sap-transport-gate)
- **Leitura ampla pelo MCP oficial**: a leitura de todos os pacotes passa mesmo com restrição ligada — não há na doc uma trava de leitura por pacote. [Fornecedor] — [SAP Help](https://help.sap.com/docs/abap-ai/generative-ai-in-abap-cloud/enabling-adt-mcp-server-6f6e72852b9746ffbe083d5a818fbbec)

### Inferences
- A lacuna mais clara de produto é uma camada **dentro do SAP do cliente** que (1) inventarie toda IA que toca o SAP (SAP e não SAP), (2) registre o que cada uma leu/mudou com o usuário dono, (3) mostre custo por caso de uso, e (4) gere a prova para auditoria e para a conversa contratual da 2.2.2. Os produtos SAP correspondentes ainda estão em roadmap (4º tri de 2026 / 1º tri de 2027) e são centrados em agentes SAP/BTP; clientes on-premise/ECC (54%/56% na DSAG) ficam pior servidos.
- "Provar conformidade com a API Policy" não tem dono nem ferramenta; quem der o relatório "que IA chamou que API, por qual caminho" responde a uma pergunta que a DSAG faz em público.

### Gaps
- Não achei pergunta pública de cliente do tipo "quem responde juridicamente pelo erro do agente" com resposta; só a afirmação de fornecedor de que o código de IA é 100% do cliente ([Onapsis](https://onapsis.com/blog/vibe-coding-security-risks-sap-clean-core/)).
- Não confirmei a disponibilidade real (GA) do Governance Assistant nem do AI Agent Hub em novembro de 2026.

## 3. O que as pessoas dizem explicitamente que NÃO querem?

### Takeaway
O cliente diz não querer: mais complexidade (contrato, licença, produto), custo opaco, IA amarrada à nuvem, regras de API vagas, hype sem caso provado, e autonomia que gere dependência. Nas fontes achadas não há voz de cliente pedindo menos dashboard ou reclamando de fadiga de alertas de IA no SAP — isso não apareceu.

### Cited Findings
- Bloch (DSAG): complexidade não é valor agregado (paráfrase). [VoC] — [IT-Onlinemagazin, 13/10/2026](https://it-onlinemagazin.de/autonomous-enterprise-dsag-kosten-vertraege/)
- Lista do que a DSAG não quer (out/2026): caminho único de migração; inovação só para cliente de nuvem; IA acoplada a contrato de nuvem; regras de API opacas, acesso a dados e custos pouco claros; licença intransparente; sobrecarga organizacional. [VoC] — [IT-Business, 28/10/2026](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- Hungershausen (DSAG), no mesmo evento, usou a frase em inglês "Fix the system, not the symptom" e pediu avaliação de benefício em vez de buzzword e de ativismo cego (paráfrase da segunda parte). [VoC] — [IT-Business](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- Hungershausen comparou o mercado de IA a uma corrida do ouro, com benefício operacional ainda pouco tangível (paráfrase). [VoC] — [IT-Business](https://www.it-business.de/dsag-will-mehr-wahlfreiheit-weniger-komplexitaet-und-messbaren-ki-nutzen-a-8ae7001b1253592884e690313e2d3fe2/)
- Faltam exemplos de clientes com benefício medido. [VoC, via resumo] — [eubuleus](https://www.eubuleus.de/wissen/dsag-jahreskongress-2026/)
- Geoff Scott (ASUG): teme que adaptar o SAP ("bending") vire, com o tempo, algo impossível de manter (paráfrase). [VoC] — [TechTarget](https://www.techtarget.com/enterprise-software/feature/SAP-AI-customers-link-scale-to-governance-security-operational-uses)
- Leitor do The Register (fórum de 2024 sobre a Sapphire): ironiza a ideia de a IA resolver a configuração de um dos sistemas mais complexos e dependentes de consultor (paráfrase). [VoC, comentário antigo — 2024] — [Fórum The Register](https://forums.theregister.com/forum/all/2024/06/07/sap_sapphire_2024/)

### Inferences
- Para um produto de governança de IA no SAP, isso se traduz em: instalação dentro do SAP sem contrato novo de nuvem, funcionar em ECC/on-premise, custo previsível, poucas telas, e o valor provado num caso concreto (não um console de GRC). A rejeição explícita é a complexidade e o custo opaco; "menos dashboard" e "fadiga de alerta" são inferência plausível, mas **sem fonte** nesta coleta.

### Gaps
- Não achei voz de cliente sobre fadiga de alertas ou excesso de GRC ligada a IA no SAP (r/sysadmin e r/cybersecurity não apareceram nas buscas).

## 4. Há dor específica do Brasil / LGPD?

### Takeaway
Há preocupação clara com LGPD e IA generativa nas empresas brasileiras em geral (transferência internacional ao colar dado em ChatGPT/Claude/Gemini, direito de eliminação, revisão humana de decisão automatizada), mas **não achei voz de cliente brasileiro específica de SAP** (SAP Community Brasil, ABAP brasileiro, LinkedIn em português) — só blogs de consultoria.

### Cited Findings
- Enviar prompt com dado pessoal a ChatGPT, Claude ou Gemini equivale a transferência internacional (art. 33 da LGPD), pois os servidores ficam fora do Brasil. [Consultoria BR] — [Confidata](https://confidata.com.br/blog/lgpd-chatgpt-empresas-riscos-politica-uso)
- Se a versão gratuita treina com os dados, o direito de eliminação (art. 15) fica inviável de cumprir. [Consultoria BR] — [Starti](https://blog.starti.com.br/vazamento-de-dados-chat-gpt/)
- O art. 20 garante revisão humana de decisão só automatizada (crédito, seleção de pessoal) — relevante para agentes em processos de RH/financeiro no SAP. [Consultoria BR] — [Reiko](https://reikosoftware.com.br/blog/politica-uso-ia-empresa-lgpd)
- Recomendações recorrentes: política de uso de IA, inventário das ferramentas que tratam dado pessoal, lista de dados proibidos em prompt, contrato de tratamento com o fornecedor. [Consultoria BR] — [Algoritmo Diário](https://algoritmodiario.com/artigos/lgpd-inteligencia-artificial-empresas.php)
- Artigo acadêmico na Revista do TCU sobre regulação de dados pessoais, ChatGPT e IA no Brasil. [Acadêmico] — [Revista TCU](https://revista.tcu.gov.br/ojs/index.php/RTCU/article/view/2073)
- No SAP, consultorias brasileiras apontam dado mestre ruim, permissão herdada mal e falta de SoD aplicada ao agente; e que dado sensível exige atenção à LGPD. [Consultoria BR] — [Qametrik](https://qametrik.com/sap-teched-2026-agentes-joule-governanca/); [Trustsis](https://trustsis.com/sap-joule-ai-aplicacoes-grc/)
- Paralelo europeu com número: na pesquisa SAPinsider, o GDPR foi o requisito que mais exigiu esforço para os líderes (85%) no SAP em nuvem. [VoC, pesquisa] — [SAPinsider PDF](https://sapinsider.org/wp-content/uploads/2025/10/SAPinsider-Benchmark-Research-Report-Cloud-and-AI-Security-for-SAP-Oct-2025.pdf)

### Inferences
- A dor brasileira provável para um produto no SAP: provar à ANPD/DPO **que dado pessoal saiu do SAP para qual IA, por qual usuário e para que país** (art. 33), e garantir revisão humana em decisão automatizada (art. 20). É a mesma trilha da Dor 4 com campo LGPD — inferência, não voz de cliente medida.

### Gaps
- Não confirmei: a investigação da ANPD sobre a OpenAI (credenciais de ~100 mil brasileiros) nem o levantamento da FGV de 2025 que diria que nenhuma das sete grandes plataformas de IA está adequada à LGPD — ambos só aparecem em blogs.
- Situação atual do PL 2338/2023 (marco legal da IA) não verificada.
- Nenhuma fonte de SAP Community Brasil ou de grupo de usuários SAP no Brasil foi achada.

# Onde roda o agente: rede e implantação

Pesquisa de 27/11/2026. Esta nota complementa a de [como nasce um agente no SAP](../Como%20se%20cria%20um%20agente%20no%20SAP/como_nasce_um_agente.md) e não repete o básico de Joule Studio, ABAP AI SDK/ISLM e ABAP chamando a Anthropic. Cada afirmação traz a URL da fonte. Marquei **[não confirmado]** o que veio só do resumo de busca, quando não consegui abrir a página: muitos sites de fornecedores e o SAP Community devolveram 403.

A pergunta: o agente (um LLM em loop chamando ferramentas) roda onde, e como chega ao S/4 do cliente? A porta MCP já existe no S/4, como serviço ICF em `/sap/bc/zaig/mcp`.

## Resumo (10 linhas)

1. **A saída é o caminho normal, e a entrada é a exceção.** No RISE/PCE não há internet de entrada nem de saída por padrão. A saída HTTPS passa pelo proxy do RISE e se libera por sistema, a pedido. A entrada da internet é só HTTPS, a pedido, atrás de um Application Gateway com WAF. Fonte: o deck oficial da SAP sobre a segurança do RISE (p. 20) e a Microsoft Learn.
2. Para o S/4 chamar o LLM, o cliente abre um pedido ao ECS para liberar a URL no proxy, e o Basis configura o SM59 tipo G e o STRUST. Para alguém de fora chamar o nosso ICF, ou se faz VPN ou peering, ou se pede à SAP a publicação pelo WAF. É bem mais pesado.
3. **O Cloud Connector não serve ao nosso servidor.** O túnel dele termina numa subconta do SAP BTP: cadastra-se a subconta e a região, e ele fala com `connectivitytunnel.*.hana.ondemand.com`. A licença dele ainda proíbe "permitir extração em massa de dados de um produto SAP para um produto não SAP".
4. Quem não é SAP e quer o Cloud Connector põe um pedaço seu dentro do BTP **do cliente**. A Microsoft fez isso: aposentou o contêiner on-premise do Sentinel for SAP em 14/09/2026 e passou a um iFlow do Integration Suite do cliente, que chega ao SAP pelo Cloud Connector.
5. **O "runner" que abre conexão de saída** é o padrão do mercado fora da SAP: GitHub runner, Azure Arc, ServiceNow MID, extrator da Celonis. Na SAP, o próprio Cloud Connector e o Edge Integration Cell fazem isso, e "a nuvem da SAP não inicia conexões para a rede privada do cliente".
6. **O mercado de segurança SAP tem dois campos.** De um lado, o add-on ABAP dentro do SAP: SecurityBridge (certificado para o PCE), Pathlock Native e Xiting XAMS. Do outro, o appliance externo sem agente: Onapsis, com o "Platform Connector" leve para segmentos separados.
7. **Na IA, a tendência é expor MCP e deixar o agente do cliente raciocinar.** O Onapsis Agentic Gateway (17/03/2026) atende Copilot, Claude, Gemini e ChatGPT, e o MCP do Avantra está em beta. A SecurityBridge não diz onde roda o LLM do AI Companion.
8. **Um loop dentro do ABAP é viável em job de fundo:** o limite de 300 s (`rdisp/max_wprun_time`) é só do diálogo. O gargalo é o timeout HTTP: o processing timeout do ICM é de 60 s por padrão em sistema só ABAP, e uma chamada ao LLM com saída longa passa disso. A Anthropic recomenda streaming acima de 10 min e avisa que redes derrubam conexões ociosas.
9. **O inverso, com o SAP mandando o caso para fora** (Event Mesh, webhook), resolve a ida. A volta, quando o agente precisa ler mais, exige entrada, e cai de novo no problema do item 2.
10. **Caminho que sai da pesquisa (é inferência minha):** inverter a conexão. Um job ABAP faz long-poll (HTTPS de saída, pelo mesmo SM59 que já chamaria o LLM) ou abre um WebSocket de saída (cliente APC do ABAP) para a nossa nuvem. O agente lá decide, e o ABAP executa as ferramentas localmente pela mesma lógica da porta MCP. É o padrão "runner", só que dentro do ABAP, sem servidor extra no cliente.

---

## 1. Entrada × saída

### 1.1 RISE with SAP / S/4HANA Cloud, private edition

**O que a SAP documenta (deck oficial, "RISE with SAP S/4HANA Cloud, private edition – Security and Compliance", Jana Subramanian, SAP APJ, user group de 16/08/2024, p. 20):** https://assets.dm.ux.sap.com/sap-user-groups/pdfs/240816_securing_rise_with_sap_s4hana_cloud_private_edition.pdf
- Por padrão, não há internet de entrada nem de saída habilitada direto da VNET do RISE.
- Ela pode ser oferecida para sistemas ou serviços selecionados que precisem desse acesso, por exemplo Fiori externo ou integrações externas.
- A entrada é só HTTPS, a pedido, por um Application Gateway com WAF.
- A saída HTTPS passa pelo "RISE Proxy", e a saída que não é HTTPS, por um load balancer de SNAT.
- Também se pode rotear o tráfego de internet do cliente pela rede do próprio cliente ("no default route to customer network").
- No diagrama, a "Customer Gateway / Admin Subnet" tem DNS, Internet Proxy e SNAT.

**Microsoft Learn, "Network connectivity options in Azure with SAP RISE" (atualizada em 16/12/2025):** https://learn.microsoft.com/en-us/azure/sap/workloads/rise-integration-network
- A comunicação de e para a internet não vem habilitada por padrão no RISE/ECS, e a rede usa só IPs privados. Ligar a internet exige planejamento com a SAP.
- Ligada, ela é protegida por NSG, ASG, Application Gateway com WAF e servidores proxy, "inteiramente gerenciados pela SAP" dentro da VNET do RISE.
- "Communication from your SAP RISE landscape to SAP BTP or other public SAP endpoints is on a network path managed by SAP RISE/ECS." O caminho de saída do RISE é da SAP, não do cliente.
- A entrada privada se faz por peering de VNET (o preferido), VPN vnet-to-vnet ou ExpressRoute. A SAP em geral não oferece private endpoints para as cargas do RISE.
- Portas: RFC, HTTPS (OData/REST/SOAP) e JDBC/ODBC pela rede privada, e HTTPS público opcional pelo Application Gateway que a SAP gerencia.

**AWS, "Roles and responsibility for establishing connectivity to RISE":** https://docs.aws.amazon.com/sap/latest/general/rise-responsibility.html
- A ECS gerencia o ambiente, e o cliente é responsável por estabelecer a conexão de rede com a VPC do RISE.

**Como o cliente pede:**
- A KBA 3345151 ("How to Request a Load balancer in SAP Enterprise Cloud Services"), cujas palavras-chave incluem "Internet Access" e "External Destinations", aponta o ECS TechOps Servicedesk como o caminho do pedido. Só li a prévia: https://userapps.support.sap.com/sap/support/knowledge/en/3345151
- Segundo um blog da SAP, a URL de saída pode entrar numa allowlist do Internet Proxy **[não confirmado]** (403 ao abrir): https://community.sap.com/t5/enterprise-resource-planning-blogs-by-sap/secure-data-flow-and-connectivity-with-sap-cloud-services/ba-p/13580781
- Segundo outra KBA, a ECS não abre pedido de serviço sem a aprovação escrita do cliente **[não confirmado]**. A busca não deixou claro o número: https://userapps.support.sap.com/sap/support/knowledge/en/3724809
- Na variante "Customer Data Center" do RISE, o ponto de acesso à internet e o roteamento ficam com o cliente **[não confirmado]** (o PDF de papéis e responsabilidades não foi lido): https://assets.cdn.sap.com/agreements/product-policy/hec/roles-responsibilities/rise-with-sap-s4hana-cloud-private-edition-and-sap-erp-tailored-option-roles-and-responsibilities-english-v3-2025.pdf

**Leitura para nós:** no RISE, o S/4 chamar `api.anthropic.com` (ou a nossa nuvem) é **um pedido de liberação de URL no proxy**, um processo padrão. Expor o nosso ICF à internet também é possível, mas é "a pedido, só HTTPS, atrás de WAF", e o cliente de segurança costuma resistir a isso. A alternativa privada (peering ou VPN) exige que a nossa nuvem esteja na rede do cliente.

### 1.2 On-premise: o ABAP chamando para fora

- **O mecanismo:** um destino SM59 tipo G (HTTP para servidor externo), com SSL ativo e uma PSE de cliente (ANONYM ou DFAULT), e o certificado do servidor importado no STRUST. O proxy de saída fica no SICF (Client Proxy Settings: host, porta e usuário), "não transportar". Fonte, a SAP Help (NW 7.3): https://help.sap.com/saphelp_nw73/helpdata/en/48/d7ad896b57154ee10000000a421937/content.htm **[não confirmado: o conteúdo veio do resumo de busca]**. Erros como `SSSLERR_PEER_CERT_UNTRUSTED` são a cadeia de certificados faltando na PSE (KBA 2368112): https://userapps.support.sap.com/sap/support/knowledge/en/2368112 **[não confirmado]**
- **A própria SAP usa esse caminho em produção:** o SAP Cloud ALM recebe os dados do ABAP on-premise por **PUSH** do próprio ABAP, por um job (`/SDF/CALM_SCHEDULER`), e diz textualmente que "it is not possible to use the Cloud Connector from SAP to establish the connection between your SAP ABAP on-premise system and SAP Cloud ALM". Quando o sistema não alcança o alvo direto, usa-se proxy (KBA 3106170), e com proxy autenticado (HTTP 407) o setup cria um segundo destino `ZSDE_` no SM59. Fonte: https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/calm-op-troubleshooting/calm-troubleshooting-abap.html
  - Isso é a prova de que o desenho "o ABAP empurra por HTTPS de saída, por job, pelo proxy do cliente" é o que a própria SAP escolheu para o ABAP on-premise falar com a nuvem dela.

### 1.3 A entrada

- **On-premise:** expor o ICF à internet exige reverse proxy ou Web Dispatcher na DMZ, ou VPN. Os cursos da SAP contrastam o Cloud Connector com "abrir portas no firewall e usar reverse proxies na DMZ" **[não confirmado]**: https://learning.sap.com/courses/implementing-sap-service-and-asset-manager/explaining-the-sap-cloud-connector
- **RISE:** peering, VPN ou ExpressRoute (privados), ou HTTPS público pelo Application Gateway com WAF gerenciado pela SAP (fontes no §1.1).
- **SAP Private Link:** liga serviços do BTP (CF e Kyma) a recursos na conta Azure/AWS do cliente, em sentido único, com requisições que nascem no BTP. Para o RISE, "contact SAP for availability" (Microsoft Learn, acima). A arquitetura de referência da SAP diz que só suporta os runtimes Cloud Foundry e Kyma **[não confirmado]**: https://architecture.learning.sap.com/docs/ref-arch/a2f89cac57
- **Conclusão:** nenhum desses caminhos de entrada serve a um SaaS nosso chamando o S/4 do cliente sem um projeto de rede com o time do cliente (e com a ECS, no RISE).

---

## 2. SAP Cloud Connector

### 2.1 Como resolve a entrada sem VPN

- É um agente on-premise que funciona como **reverse invoke proxy** entre a rede do cliente e o SAP BTP, e dá controle fino de quais sistemas e recursos ficam acessíveis. Fonte, o SAP Learning: https://learning.sap.com/courses/building-side-by-side-fiori-applications-with-sap-btp/securing-a-connection-between-on-premise-and-cloud
- O túnel é iniciado de dentro da rede, e nenhuma porta de entrada precisa abrir no firewall **[não confirmado]**. Fontes, um blog e um curso da SAP: https://community.sap.com/t5/technology-blog-posts-by-sap/a-complete-guide-to-sap-cloud-connector-concepts-system-requirements-and/ba-p/14283064 e https://learning.sap.com/learning-journeys/sap-integration-suite-managed-gateway-for-spend-management-and-sap-business-network-overview/understanding-the-role-of-cloud-connector_ad0759bf-0448-4c22-9cc0-d3682c4d714a
- **O que exige do cliente:**
  - uma máquina (VM) na rede dele com o Cloud Connector instalado;
  - HTTPS 443 de saída até os hosts da região, como `connectivitytunnel.hana.ondemand.com` e `connectivitynotification.cf.<região>.hana.ondemand.com` **[não confirmado]** (KBA 3266162): https://userapps.support.sap.com/sap/support/knowledge/en/3266162
  - o cadastro de **uma subconta do BTP** (ID, região, autenticação) e a liberação, recurso a recurso, do que fica exposto.
- **No Edge Integration Cell, que embute o Cloud Connector:** um proxy corporativo é aceito, mas não pode terminar o TLS; um proxy que inspeciona TLS derruba o túnel. Fonte, o SAP Learning: https://learning.sap.com/courses/introducing-edge-integration-cell/enabling-communication-between-cloud-and-private-runtime_ca3eb53e-0367-468e-8c30-1d5d0c9721a2

### 2.2 Serve a um serviço que não é BTP? Não, só pelo BTP

- **Técnica:** o túnel termina no serviço Connectivity de uma subconta do BTP. Quem consome é uma aplicação do BTP (Cloud Foundry, Kyma, ABAP Environment, Integration Suite) por destino com `ProxyType=OnPremise`. Não há como apontar o Cloud Connector para um servidor nosso fora do BTP. A KBA 3266162 (acima) mostra a montagem por subconta e região. O SAP Cloud SDK descreve o Cloud Connector como reverse proxy entre "endpoints na allowlist do sistema on-premise e a conta Cloud Foundry conectada": https://sap.github.io/cloud-sdk/docs/js/features/connectivity/on-premise
- **Licença (li o texto, "SAP Cloud Connector License Agreement", v1.2026):** https://tools.hana.ondemand.com/ (o link `cloud-connector-agreement_v1.2026.txt`). O §1 concede o uso "solely for Your own internal business purposes" e proíbe que o uso:
  - (b) contorne restrições de licença da SAP;
  - (d) "permit mass data extraction from an SAP product to a non-SAP product".
  - O §2(b) proíbe disponibilizar o Cloud Connector a terceiros.
  - O §3 proíbe usá-lo para treinar IA.
  - **Ponto de atenção para nós:** um agente nosso lendo tabelas em volume pela ponte do Cloud Connector até um destino não SAP esbarra no (d). Interpretação jurídica: **[não confirmado]**.
- **Como um fornecedor não SAP usa assim mesmo:** pelo BTP do cliente. A **Microsoft aposentou o agente em contêiner** do Sentinel for SAP em 14/09/2026 (as imagens saem em 14/10/2026) e pôs no lugar o conector "agentless". Ele exige uma subconta BTP do cliente com Integration Suite, Process Integration Runtime e Cloud Foundry, mais o Cloud Connector, e suporta o RISE/PCE. Os motivos que a Microsoft dá: "zero footprint on SAP NetWeaver", menos manutenção sem contêiner, e "future-proof architecture based on SAP Integration Suite and SAP Cloud Connector". Fontes: https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-agent-migrate (17/09/2026) e https://learn.microsoft.com/en-us/azure/sentinel/sap/prerequisites-for-deploying-sap-continuous-threat-monitoring (09/11/2026)

### 2.3 Connectivity Proxy e Transparent Proxy (Kyma)

- No Kyma, o **Transparent Proxy** pega o destino do Destination service e encaminha ao alvo, ou ao **Connectivity Proxy** quando o destino é on-premise. O Connectivity Proxy é a contraparte em nuvem do Cloud Connector. As apps chamam o Transparent Proxy sem autenticação explícita, confiando na rede do Istio, e os pods não precisam de binding aos serviços. Fonte, o SAP Cloud SDK: https://sap.github.io/cloud-sdk/docs/js/environments/code/kubernetes-on-premise
- O Connectivity Proxy só funciona com o Cloud Connector ligado à **mesma subconta** do cluster Kyma **[não confirmado]**. Fonte, um blog da SAP de 2022: https://blogs.sap.com/2022/11/29/transparent-consumption-of-connectivity/
- Há um chart Helm para instalar os dois em Kubernetes fora do Kyma, mas ainda ligado a uma subconta do BTP **[não confirmado]**: não achei a página oficial.
- **Leitura para nós:** se quisermos o Cloud Connector, o agente (ou um relay dele) precisa rodar num Kyma ou CF **da subconta do cliente**, ou da nossa, com o Cloud Connector do cliente ligado a ela. Isso traz BTP, entitlement e custo para o cliente, e a cláusula (d).

---

## 3. O padrão "runner on-premise" (conexão de saída para a nuvem)

| Quem | Como | Fonte |
|---|---|---|
| GitHub self-hosted runner | O runner "connect[s] to GitHub to receive job assignments"; precisa só de HTTPS 443 de saída. HTTPS long-poll de 50 s, refeito ao expirar **[não confirmado]** (página traduzida). | https://docs.github.com/en/enterprise-cloud@latest/actions/concepts/runners/communicating-with-self-hosted-runners · https://docs.github.com/ru/actions/hosting-your-own-runners/managing-self-hosted-runners/communicating-with-self-hosted-runners |
| Azure Arc (Connected Machine agent) | "All network communication … is outbound to Azure. Azure will never reach 'into' your network." TLS; funciona com inspeção de TLS (sem pinning). | https://learn.microsoft.com/en-us/azure/azure-arc/servers/security-networking |
| ServiceNow MID Server | Fala com a instância pela 443 e "requires no inbound connections" **[não confirmado]**. | https://www.servicenow.com/docs/r/servicenow-platform/mid-server/c_MIDServerConnectionPrerequisites.html |
| Celonis (extrator on-premise / On-Premise Client) | Quem sempre abre a conexão é o extrator; ele faz polling da Data Integration a cada 7–8 s; RFC de 33xx ao SAP dentro da rede e HTTPS 443 de saída à nuvem; o extrator SAP antigo é descontinuado no fim de 12/2026, com migração para o OPC **[não confirmado]** (a documentação pediu login). | https://docs.celonis.com/en/on-premise-extractors.html · https://docs.celonis.com/en/on-prem-client-system-requirements.html |
| **SAP: Cloud Connector** | É o runner da própria SAP, com túnel de saída para o BTP (§2). | acima |
| **SAP: Edge Integration Cell** | É um runtime Kubernetes do cliente. A conexão é "always initiated from the private infrastructure"; "SAP's cloud infrastructure does not initiate connections into the customer's private network"; o deploy e as atualizações descem pelo canal de saída; o proxy corporativo é aceito sem terminar o TLS. | https://learning.sap.com/courses/introducing-edge-integration-cell/enabling-communication-between-cloud-and-private-runtime_ca3eb53e-0367-468e-8c30-1d5d0c9721a2 |
| **SAP: Cloud ALM** | O próprio ABAP é o "runner": um job empurra os dados por HTTPS de saída, e o Cloud Connector não é suportado (§1.2). | https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/calm-op-troubleshooting/calm-troubleshooting-abap.html |
| Microsoft Sentinel for SAP (até 09/2026) | Contêiner em VM do cliente, RFC ao SAP e saída ao Azure. Foi **aposentado** em favor do Cloud Connector + Integration Suite (§2.2). | https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-agent-migrate |
| Onapsis Platform Connector | É um conector leve (RPM, 1 vCPU, 0,5 GiB) para "agentless monitoring across segregated network segments". A direção da conexão não é dita. | https://onapsis.com/resources/datasheets/assess-onapsis/ |

**Leitura:** o runner de saída é o padrão consagrado fora da SAP, e a SAP o usa nos dois produtos que chegam ao cliente (Cloud Connector e EIC). Há um sinal contrário: a Microsoft, que tinha um runner em contêiner para o SAP, **desistiu dele** em 2026 e foi para dentro do BTP do cliente. Os motivos dados são manutenção e "zero footprint". Um runner nosso seria mais um servidor para o Basis do cliente manter.

---

## 4. Como os fornecedores de segurança e monitoramento SAP se instalam

| Fornecedor | Instalação | IA / onde roda o LLM | Fonte |
|---|---|---|---|
| **SecurityBridge** | É um add-on **dentro** do SAP, com tecnologia SAP padrão e sem hardware extra. O Platform 7 é certificado pela SAP como add-on para o S/4HANA Cloud Private Edition (artigo de 06/08/2026). Tem o desenho controlador (SBC) + agentes (SBA), com Solution Manager, GRC ou S/4 como controlador, e namespace próprio **[não confirmado]**. | O AI Companion foi anunciado em 09/12/2025, com GA no 1º tri de 2026 e incluso na assinatura. **Onde roda o LLM e qual modelo: não divulgado.** No roadmap, um agente com fila de aprovação humana e "recommend-not-execute" **[não confirmado]**. | https://sapinsider.org/articles/securitybridge-sap-s4hana-cloud-private-edition-certification/ · https://www.channelinsider.com/security/tools-and-platforms/securitybridge-ai-security-companion-sap/ · https://securitybridge.com/products/how-it-works **[403]** |
| **Onapsis** | **Fora** do SAP: "connects to your SAP applications without being installed inside them". É um appliance virtual (OVA com OpenSuSE, ou imagem em AWS, Azure ou GCP) ou SaaS da Onapsis; um appliance padrão atende até 200 SIDs com 16 vCPU e 64 GB. O Onapsis critica as ferramentas "embedded": quem tem SAP_ALL pode desligá-las. RFC e portas: não documentado na página. | O **Agentic Gateway** (17/03/2026) é uma interface MCP para agentes "aprovados pela empresa" (Copilot, Claude, Gemini, ChatGPT, agentes próprios) consultarem a inteligência de ameaças e os dados de segurança SAP do cliente. Onde o gateway roda: não dito. | https://onapsis.com/?p=34966 · https://onapsis.com/resources/datasheets/assess-onapsis/ · https://onapsis.com/?p=35842 |
| **Pathlock** | Tem dois modelos. O **Native** roda dentro do ABAP, sem dependência de nuvem, e "instala em horas". O **Cloud** é SaaS gerenciado, com um conector SAP BTP ABAP. Há também um híbrido **[não confirmado]**. | Lançou o "Nexus" para governar identidades humanas e não humanas (agentes) e fala em IA agêntica para recomendar remediação. Onde roda o LLM: não achei **[não confirmado]**. | https://pathlock.com/sap · https://pathlock.com/integrations/sap-btp-abap/ · https://idtechwire.com/pathlock-launches-nexus-for-human-and-non-human-identity-governance-across-erp-systems/ |
| **Xiting (XAMS)** | Add-on on-premise instalado no próprio SAP do cliente **[não confirmado]**. | Não achei. | https://erpresearch.com/erp-add-ons/access-sod/xiting-xams |
| **Avantra** | Servidor Java na rede do cliente mais agentes no host. O agente pode trabalhar "agentless", conectando-se às instâncias SAP. A topologia vai de conexão direta bidirecional a NAT e reverse proxy **[não confirmado]** (a documentação pede login). | O AIR (Root Cause Analyzer) é licença à parte (Avantra 26, 08/05/2026). O **MCP** está em beta: "Connect your own AI assistant, agent or framework to Avantra over MCP", "run the model you've chosen", "All processing within the European Union". | https://docs.avantra.com/25/overview/architecture **[não confirmado]** · https://www.helpnetsecurity.com/2026/05/08/avantra-26-released/ · https://www.avantra.com/avantra-air-beta |
| **SAP Focused Run** | Usa o Simple Diagnostics Agent no SAP Host Agent (porta de entrada 3005 por padrão). O FRUN **inicia** a conexão TLS ao Host Agent. É a direção inversa da que queremos: exige alcance de rede do FRUN ao host **[não confirmado]**. | Não se aplica. | https://support.sap.com/en/alm/sap-focused-run/expert-portal/multiple-focused-run-systems.html · https://support.sap.com/en/alm/sap-focused-run/expert-portal/simple-diagnostics-agent-troubleshooting.html |
| **SAP Cloud ALM** | O ABAP empurra por HTTPS de saída (§1.2). | Não se aplica. | acima |
| **SAP ABAP MCP server** | GA no 2º tri de 2026, para Eclipse e VS Code, para "conectar soluções de terceiros" ao sistema ABAP. Onde roda (na máquina do desenvolvedor ou no ABAP): o artigo não diz. | Qualquer agente que fale MCP. | https://news.sap.com/2026/08/with-agentic-ai-abap-takes-evolution-to-the-next-level/ (18/08/2026) |

**"Como o mercado faz":**
1. Para **ler** o SAP, ou o produto mora dentro do ABAP (SecurityBridge, Pathlock Native, XAMS, e o nosso caso) ou há um appliance na rede do cliente que fala RFC (Onapsis, Avantra). Ninguém que achei chama o S/4 de um SaaS pela internet sem algo instalado na rede do cliente.
2. Para a **IA**, os dois que se abriram (Onapsis, Avantra) **expõem MCP e deixam o agente do cliente raciocinar**, com o LLM fora do produto. O agente roda onde o cliente já tem a IA dele: Copilot, Claude etc.
3. Nenhum divulga um loop agêntico rodando dentro do ABAP.

---

## 5. Síncrono × assíncrono

### 5.1 O loop dentro do ABAP (job de fundo, HTTP síncrono ao LLM a cada passo)

- **O tempo de execução não limita:** o limite de 300 s do diálogo (`rdisp/max_wprun_time`) "always applies to dialog work processes", e "No such limit applies to background work processes". Fonte, a SAP Help: https://help.sap.com/saphelp_snc70/helpdata/en/4b/2b3c3e8eb51780e10000000a42189c/content.htm
- No SAP_BASIS 755 o parâmetro sai do kernel, e entram `rdisp/scheduler/prio_high/max_runtime` e `rdisp/scheduler/prio_low/max_runtime` (Nota 2918906) **[não confirmado]**: https://community.sap.com/t5/technology-q-a/regarding-rdisp-max-wprun-time-parameter/qaq-p/3490490
- **O timeout HTTP limita.** O "processing timeout" é o tempo entre mandar a requisição e receber a resposta. O padrão é **60 s em sistema só ABAP** (600 s em Java e dual-stack). No ICM como cliente (saída), é "the time the ICM waits for until there is a response from the network". O keep-alive também é de 60 s por padrão. O ajuste é por serviço (`PROCTIMEOUT`) no ICM. Fonte, a SAP Help (NW 7.3): https://help.sap.com/saphelp_nw73/helpdata/en/48/88b52977323cb8e10000000a42189d/content.htm
- O timeout também se ajusta por destino, em SM59 > Special Options, e por chamada, no `receive`/`send` do `IF_HTTP_CLIENT` **[não confirmado]**: https://community.sap.com/t5/technology-q-a/abap-environment-in-btp-handling-api-timeout-for-long-running-requests/qaq-p/14012947
- **A duração da chamada ao LLM:** a Anthropic recomenda "the streaming Messages API or Message Batches API for long-running requests, especially those over 10 minutes", avisa que "Some networks might drop idle connections after a variable period of time" e sugere TCP keep-alive. O SDK recusa chamadas sem streaming que passem de 10 min. Fonte: https://platform.claude.com/docs/en/api/errors (seção "Long requests")
- **Inferência:** cada passo do agente (uma resposta com um tool call) costuma levar segundos, mas uma resposta longa ou com raciocínio extenso passa fácil de 60 s. O job ABAP precisa de um timeout de destino bem acima do padrão e de `max_tokens` contido por passo. Pelo proxy do RISE, há ainda o timeout do proxy, que não achei.
- **O work process fica preso** durante a espera HTTP: um job de fundo ocupa um WP BTC pelo tempo todo da investigação. Com muitos casos em paralelo, isso compete com os jobs do cliente (inferência).
- **bgRFC / bgPF:** o bgPF (Background Processing Framework) roda passos em segundo plano com confiabilidade, "exactly once", e vale para o S/4 PCE e on-premise a partir do 2022 **[não confirmado]**: https://community.sap.com/t5/technology-blogs-by-sap/introducing-the-background-processing-framework/ba-p/13579056
  - Ele serve para encadear passos ("um passo do agente = uma unidade"), soltando o WP entre um passo e outro. Não achei se as unidades de bgRFC/bgPF têm teto de tempo próprio.

### 5.2 O inverso: o SAP manda o caso para fora

- **Event Mesh:** o S/4 on-premise publica eventos configurados em `/IWXBE/CONFIG` (canal por service key) e `/IWXBE/OUTBOUND_CFG` (bindings de saída). O protocolo do S/4 para o Event Mesh é AMQP **[não confirmado]**: https://developers.sap.com/tutorials/abap-environment-event-processing-s4h-onpremise.html · https://userapps.support.sap.com/sap/support/knowledge/en/3198726
  - O consumidor assina por AMQP sobre WebSocket (conexão de saída dele) ou por webhook (entrada nele) **[não confirmado]**: https://blogs.sap.com/2023/10/03/sap-event-mesh-s4-hana-on-prem-and-sap-cibtp-is-through-websocket-and-webhooks/
- **O que isso exige:** a ida resolve-se com saída (o S/4 publica). Mas um agente que **precisa voltar para ler mais** (mais uma tabela, o código) volta a precisar de **entrada** no S/4: Cloud Connector + BTP, VPN ou o WAF do RISE. Ou então um canal de volta que o próprio S/4 abriu (§5.3). Mandar "o caso inteiro" antes funciona só quando se sabe de antemão tudo o que o agente vai ler, o que contraria a ideia de investigação (inferência).

### 5.3 O canal de volta aberto pelo próprio ABAP (inferência a validar)

- O ABAP tem **cliente WebSocket** nos ABAP Push Channels (desde a 7.50), criado por `cl_apc_wsp_client_manager=>create_by_destination` ou pelo `CL_APC_TCP_CLIENT_MANAGER`. Depois do `connect( )`, `WAIT FOR PUSH CHANNELS` põe o programa em espera para tratar as mensagens do servidor. Fontes: https://eduardocopat.github.io/abap-docs/7.54/abenapc_ws_client_abexa (o exemplo da documentação 7.54) e https://help.sap.com/doc/abapdocu_751_index_htm/7.51/en-US/abenapc.htm
  - **[não confirmado]**: o cliente APC conectar a um servidor WebSocket externo não SAP por destino tipo G, e atravessar o proxy do RISE. O exemplo oficial conecta ao próprio AS ABAP.
- A alternativa mais simples, sem WebSocket, é o **long-poll HTTPS**, como o GitHub runner e a Celonis: um job ABAP pergunta à nossa nuvem "há passo para mim?", executa a ferramenta localmente (a mesma lógica da porta MCP, com os mesmos controles e o mesmo log) e devolve o resultado. Usa só o SM59 tipo G de saída, o mesmo caminho que o Cloud ALM usa e que o ABAP→LLM já exigiria (inferência, desenho nosso).

---

## Tabela: onde pode rodar o agente, e o que cada opção exige da rede do cliente

| Opção | Onde roda o loop | Conexão | O que o cliente libera | Prós | Contras |
|---|---|---|---|---|---|
| **A. Loop no ABAP** | Job ABAP no S/4 | S/4 → LLM (saída HTTPS) | A URL do LLM no proxy (no RISE, um pedido à ECS); SM59 tipo G; STRUST | Nada fora do S/4; as ferramentas são locais | WP preso; timeout de 60 s a ajustar; sem streaming fácil; chave do LLM no SAP; o §2.2.2 da API Policy (nota anterior) |
| **B. Agente na nossa nuvem, com o ABAP abrindo o canal (long-poll ou WebSocket)** | Nossa nuvem | S/4 → nossa nuvem (só saída) | A URL da nossa nuvem no proxy | Sem entrada, sem VPN, sem servidor extra; o loop e o LLM ficam conosco | Desenho próprio, a validar; os dados das ferramentas saem do S/4 para nós (contrato, LGPD); job ou WP ocupado no polling |
| **C. Runner (contêiner) na rede do cliente** | Contêiner do cliente, ou nossa nuvem | Runner → nossa nuvem (saída); runner → S/4 (HTTP/RFC interno) | Uma VM ou contêiner e a saída 443 | Padrão de mercado (GitHub, Arc, Celonis) | Mais um servidor para o Basis; a Microsoft largou esse modelo para o SAP em 2026 |
| **D. BTP do cliente + Cloud Connector** | App Kyma/CF ou iFlow na subconta do cliente | Cloud Connector → BTP (saída); BTP → nossa nuvem ou LLM | O Cloud Connector, a subconta e os entitlements | O caminho que a SAP endossa; a Microsoft e o Joule usam | Exige BTP; custo; a cláusula (d) da licença se os dados forem para fora do SAP em volume |
| **E. Entrada direta (VPN, peering, WAF do RISE)** | Nossa nuvem | Nossa nuvem → ICF do S/4 | Um projeto de rede e de segurança; no RISE, um pedido à ECS | É o MCP "puro" | É o mais difícil de vender e de aprovar |
| **F. Agente do cliente (Copilot, Claude) chamando a nossa porta MCP** | Onde o cliente já tem a IA | IA do cliente → ICF (rede interna ou E) | Depende de onde está a IA dele | É o que Onapsis e Avantra fazem; não somos donos do LLM | A IA corporativa costuma estar na nuvem, e a entrada volta a ser preciso (inferência) |

---

## O que não achei

- A **página oficial do help.sap.com** do Cloud Connector com a lista de "cenários suportados" e uma frase explícita "só BTP". O portal renderiza em JS e veio vazio. A conclusão de "só BTP" vem da montagem por subconta (KBA 3266162), do SAP Cloud SDK e da licença.
- O **procedimento exato da ECS** para liberar uma URL de saída no proxy do RISE: o nome do serviço no catálogo, o prazo, e se a liberação é por FQDN ou IP. A KBA 3345151 está atrás de login.
- O **timeout do proxy do RISE** e se ele **termina o TLS**, o que importaria para WebSocket e streaming.
- **Onde roda o LLM** do SecurityBridge AI Companion e do Pathlock, e qual modelo usam.
- Se o **gateway MCP da Onapsis** roda no appliance do cliente ou na nuvem da Onapsis.
- A **direção das conexões** do agente Avantra e do Simple Diagnostics Agent (a documentação pede login).
- O **teto de tempo** das unidades bgRFC/bgPF.
- Um caso documentado de **cliente APC do ABAP conectado a um servidor WebSocket externo** atrás de proxy.
- Um parecer sobre a **cláusula (d) da licença** do Cloud Connector aplicada a agentes de IA.

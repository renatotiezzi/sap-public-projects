# Torre de Controle por dentro

Data: 25/11/2026 · App: Torre de Controle (o antigo Painel), subtítulo "Estou bem?" · Entregável do Painel: A013

> **Como ler as marcas.** **[Fato]**: está em documentação oficial, norma, artigo acadêmico ou material de analista, lido na fonte. **[Fonte de fornecedor]**: alegação do fornecedor sobre o próprio produto ou o mercado dele. **[Fórum]**: comunidade, blog, coluna de opinião ou review de usuário. **[Inferência]**: conclusão nossa, sem fonte que a confirme. Quando a página recusou a leitura e o dado veio só do trecho do buscador, isso vem dito. A complexidade vai em baixa, média ou alta, sem estimativa de horas.

## Em uma página

**O que a Torre de Controle tem de responder:** "estou bem?" para quatro pessoas diferentes (a diretoria, o CISO, o DPO e o gerente de SAP), com um número que se desmonta em um clique até a correção. Hoje o Painel mostra **atividade** (chamadas, barradas, entradas por fora, casos de 1, 7 e 30 dias, da `ZAIG_KPI_DIA`). Atividade não é postura. O catálogo pede postura: nota única de 0 a 100, prontidão por norma, mapa de calor do inerente ao residual, indicadores de risco com faixa, as cinco coisas que mais baixam a nota, a visão por papel, o calendário e o resumo semanal.

**O que o mercado ensina, em quatro frases.**
1. **A nota que se confia é a soma de controles testados, com peso público por tipo de controle e crédito parcial por cobertura.** A Microsoft publica os pesos (27, 9, 3 e 1 pontos por tipo de ação no Compliance Manager; até 10 pontos por ação no Secure Score, proporcional à cobertura) [Fato]. A SecurityBridge mede a fração de checagens conformes e usa faixas (abaixo de 50% arriscado, acima de 80% ótimo, cliente novo começa entre 30% e 40%) [Fonte de fornecedor].
2. **A nota que se joga é a que aceita declaração sem prova.** No Secure Score, marcar "resolvido por terceiro" ou "por mitigação alternativa" dá os pontos sem verificação, e a comunidade reclama disso [Fórum]. Os próprios fornecedores avisam que a nota não mede a chance de ser invadido [Fato].
3. **O diretor quer tendência, apetite e decisão, não volume.** O guia da NACD de 2026 pede KRIs e KPIs que mostrem se a tendência melhora, fica estável ou piora, comparáveis entre períodos, com gatilhos formais de escalada [Fato]. O Gartner propõe métricas de resultado (outcome-driven metrics) ligadas ao nível de proteção comprado [Fonte de fornecedor].
4. **O KRI só vale ligado a um risco, com gatilho e dono.** O COSO separa o KPI (olha o que já aconteceu) do KRI (sinal antecipado), e mostra o KRI com status em três cores e seta de tendência [Fato].

**A proposta, em uma frase:** a nota é a média ponderada dos controles do produto, cada um testado por um sinal lido no próprio SAP (a porta da IA, o log, o Raio-X, a autorização), com peso fixo por tipo, crédito parcial pela cobertura, zero para o que não tem prova, exceção visível e "travas" que impedem nota verde com caso crítico aberto. Tudo roda no S/4 do cliente: tabela de controles, job diário que fotografa a nota (a história é a prova), CDS e OData V4 para a leitura, e o app UI5 freestyle que já existe.

**O veredito por peça:**

| Peça | Possível dentro do S/4? | Complexidade | O que pesa de verdade |
|---|---|---|---|
| Nota 0–100 com faixas e tendência | Sim | Média | O catálogo de controles e o teste de cada um, não a tela |
| Desmonte em um clique até a correção | Sim | Baixa | A Central de Ação (Pendências) ter a pendência para onde o clique vai |
| Prontidão por norma | Sim | Média | O mapeamento controle → norma (conteúdo e responsabilidade, não código) |
| Mapa de calor inerente → residual | Sim | Média | Quem declara o inerente; o desenho próprio (o gráfico pronto não desenha a seta) |
| KRIs com faixa de gatilho | Sim | Baixa a média | Calibrar os limites com 30 dias de base |
| Conformidade e uso efetivo por IA | Sim | Média a alta | O "pode" (o que a autorização da IA permite) lido dos papéis |
| As cinco que mais baixam a nota | Sim | Baixa | Sai da própria fórmula |
| Visão por papel | Sim | Baixa a média | Objeto de autorização e espaços/páginas do launchpad |
| Calendário regulatório | Sim | Baixa | Manter as datas com fonte |
| Resumo semanal | Sim | Baixa | O SAPconnect do cliente configurado para e-mail |

**O que não fazer:** comparar a nota com "empresas parecidas" (não temos base de clientes, e montar uma exige telemetria que sai do cliente), traduzir em reais sem modelo de perda (a NACD pede, mas número sem modelo vira teatro), e usar SAP Analytics Cloud na primeira versão (licença e conexão à parte, sem ganho para esta tela).

---

## 1. Como as notas de postura são calculadas e explicadas no mercado

### 1.1 Microsoft Secure Score: pontos por ação, parcial pela cobertura

- O Secure Score dá pontos por configurar recursos recomendados, por tarefas de segurança e por resolver a recomendação com produto de terceiro ou mitigação alternativa [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)).
- **A fórmula da ação:** cada ação vale **10 pontos ou menos**; a maioria é binária (fez, ganha 100%); outras dão a fração da configuração. O exemplo da própria Microsoft: MFA vale 10 pontos, 50 de 100 usuários protegidos dão 5 pontos (50/100 × 10) [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)). A nota geral é a soma dos pontos obtidos sobre o total possível, mostrada em percentual [Inferência a partir da mesma página, que fala em "pontos" e "porcentagem" sem escrever a divisão].
- **Atualização:** a nota se atualiza em tempo real na tela e sincroniza uma vez por dia os pontos de cada ação; algumas recomendações só se atualizam por semana ou por mês [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)).
- **A tendência e as faixas:** a aba "Metrics & trends" tem a "zona" da nota (bom, razoável, ruim, definidos pela própria empresa), a comparação com organizações de tamanho parecido, os pontos ganhos e **regredidos** no período, a linha do tempo das regressões (mudança de configuração, de usuário ou de dispositivo) e a linha do tempo das ações marcadas como "risco aceito" [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-history-metrics-trends)). Abaixo do gráfico da história fica a lista de cada ação que mexeu na nota, com os pontos [Fato] (mesma fonte).
- **A ressalva da Microsoft:** a nota "isn't an absolute measurement of how likely your system or data could be breached"; ela mede o quanto se usam os controles disponíveis [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score)).

### 1.2 Microsoft Purview Compliance Manager: peso por tipo de controle, ponto só com teste aprovado

- **Os pesos são públicos** e dependem de duas perguntas: o controle é obrigatório (não se contorna) ou discricionário (depende de a pessoa seguir), e é preventivo, detectivo ou corretivo [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-scoring)):

| Tipo | Pontos |
|---|---|
| Preventivo obrigatório | 27 |
| Preventivo discricionário | 9 |
| Detectivo obrigatório | 3 |
| Detectivo discricionário | 1 |
| Corretivo obrigatório | 3 |
| Corretivo discricionário | 1 |

- **Contagem:** os pontos valem por ação e por avaliação (uma ação de 10 pontos em duas avaliações vale 20), exceto as ações técnicas do tenant, que contam uma vez; por isso a nota geral pode diferir da média das avaliações [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-scoring)). Em serviços de nuvem, a nota da ação é a média da nota de cada assinatura (0 de 1 recurso e 1 de 2 recursos dão 0% e 50%, média 25%) [Fato] (mesma fonte).
- **Nota inicial:** o cliente começa com a nota do "Data Protection Baseline", tirada de NIST CSF, ISO, FedRAMP e GDPR, já coletando sinais na primeira visita [Fato] (mesma fonte).
- **Ponto só com teste:** a ação tem estado de implementação (não implementada, implementada, implementação alternativa, planejada, fora do escopo) e estado de teste (aprovado, reprovado com risco baixo, médio ou alto, parcialmente testado, a detectar e outros). O avaliador valida a prova; "Pass" dá o total de pontos, "Fail" devolve a ação para o dono. "Fora do escopo" não conta para a nota [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-improvement-actions)).
- **Teste automático:** muitas ações são testadas sozinhas por sinais de outros produtos; o estado se atualiza em até 24 horas; nas ações automáticas não se edita o teste nem a nota de teste, e a prova não se apaga depois de aprovada ou reprovada [Fato] (mesma fonte).
- **A ressalva:** "should not be interpreted as a guarantee of compliance" [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-scoring)).

### 1.3 SecurityBridge: nota de checagens contra linha de base, e o índice CRIS

- **A nota do painel:** fração das checagens conformes contra uma linha de base de **mais de 550 checagens** (a SecurityBridge diz que é o dobro da linha de base de segurança da SAP), com faixas **abaixo de 50% "Risky", 51–60% "Acceptable", 61–80% "Good", acima de 80% "Great"**; o cliente novo costuma começar em **30–40%** [Fonte de fornecedor] ([SecurityBridge](https://securitybridge.com/?p=51608); a página recusou a leitura direta, 403, e o dado veio do trecho do buscador; o repositório já cita a mesma faixa da [página do painel](https://securitybridge.com/products/sapsecurity-dashboard)).
- **O CRIS (Cybersecurity Resilience Index for SAP),** lançado em 17/03/2026, é a média do percentual de checagens conformes em cada "área de responsabilidade", tirada da telemetria anônima de milhares de sistemas de clientes [Fonte de fornecedor] ([Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking)). Os números divulgados: sistema operacional 100%, integração 77%, desenvolvimento 77%, identidade e acesso 73%, autorizações 68%, proteção de dados 65%, Basis 58% [Fonte de fornecedor] ([SecurityBrief](https://securitybrief.news/story/sap-basis-emerges-as-weakest-link-in-new-cris-index)). O comunicado cita controles de aplicação em 40% [Fonte de fornecedor] ([Business Wire](https://www.businesswire.com/news/home/20260317307785/en/SecurityBridge-Releases-the-Cybersecurity-Resilience-Index-for-SAP-CRIS-to-Set-the-Standard-for-SAP-Security-Maturity-Benchmarking)).
- **O limite do índice:** a amostra são clientes que já investiram em segurança SAP, não o mercado; não se publicam o número de sistemas, o período nem a fórmula por área [Fato sobre o que a matéria diz] ([SecurityBrief](https://securitybrief.news/story/sap-basis-emerges-as-weakest-link-in-new-cris-index)).
- **O que não é público:** o peso de cada checagem por criticidade. O repositório já registrou que a SecurityBridge fala em priorização "por relevância e impacto" sem dizer a conta ([CIBERSEGURANCA_NO_SAP.md](../CIBERSEGURANCA_NO_SAP.md)).

### 1.4 Drata e Vanta: prontidão por norma

- **Drata:** o controle está "Ready" quando cumpre as condições de aprovação, a prova mapeada é válida e está no escopo de ao menos um requisito; o requisito só está pronto se **todos** os controles dele estiverem prontos (ou se não tiver controle, fica "Not Ready"); a norma se mede por controles prontos (padrão) ou por requisitos prontos, e a visão por requisito é mais dura: um controle não pronto derruba o requisito inteiro [Fonte de fornecedor] ([Drata](https://help.drata.com/en/articles/13765790-framework-readiness)).
- **Vanta:** não achamos a fórmula pública do percentual. O material da própria Vanta fala em testes automáticos que rodam de hora em hora; um blog que critica o "100% no painel" diz que a nota reflete os testes automáticos e cobre só parte do programa de auditoria [Fórum] ([Attri Edge](https://attriedge.pages.dev/articles/vanta-100-percent-dashboard-trap/)). A conta genérica "controles passando ÷ controles monitorados, pelo último resultado" é a de uma ferramenta que lê os dados da Vanta, não da Vanta [Fórum] ([Metabase](https://www.metabase.com/metrics/control-pass-rate)).

### 1.5 Hyperproof: saúde do controle em três estados, e o residual que cai só com controle saudável

- **Saúde do controle (padrão):** **Crítico** se o teste deu ineficaz ou a implementação está desconhecida, não iniciada ou em andamento; **Em risco** se não foi testado, se a prova está vencida ou com frescor desconhecido, se não tem prova ligada ou se tem pendência vencida; **Saudável** nos demais casos [Fonte de fornecedor] ([Hyperproof](https://intercom.help/hyperproofio/en/articles/14304902-control-health)). Com escopos (por exemplo, por unidade), um escopo crítico deixa o controle crítico [Fonte de fornecedor] (mesma fonte).
- **Saúde do programa:** só se calcula com o programa "Operating"; crítico se algum requisito não está completo ou algum controle está crítico; saudável só com todos os requisitos completos e todos os controles saudáveis [Fonte de fornecedor] ([Hyperproof](https://intercom.help/hyperproofio/en/articles/14304906-program-health)).
- **Do inerente ao residual (a conta publicada):** inerente = probabilidade × impacto (1 a 5 cada); a mitigação declarada de cada controle sofre um desconto pela saúde: **0% se saudável, 50% se em risco, 100% se crítico**; probabilidade residual = probabilidade inerente × (1 − % de mitigação), o mesmo para o impacto; o risco geral é saudável se o residual cabe na tolerância [Fonte de fornecedor] ([Hyperproof](https://intercom.help/hyperproofio/en/articles/14304570-calculating-the-overall-risk)). A página não diz como somar vários controles [Fato sobre a lacuna] (mesma fonte).

### 1.6 SAP Cloud IAG: conformidade e eficácia do acesso

- **Access Compliance score** = riscos mitigados ÷ riscos totais; **Access Effectiveness score** = percentual do acesso de fato usado (usar 2 de 8 papéis dá 25%) [Fato] ([SAP Learning](https://learning.sap.com/courses/sap-cloud-identity-access-governance-implementation-and-configuration/working-with-access-analysis-service)).
- O painel do Access Analysis mostra os usuários por nota de risco, os riscos mais violados, a evolução trimestral por nível e três níveis de detalhe (aplicação, aplicação com usuários, usuário); a nota de risco do usuário segue uma "risk score policy" sem fórmula publicada na lição [Fato] (mesma fonte).

### 1.7 ServiceNow: mapa de calor com inerente, residual e alvo; e o AI Control Tower

- O "Risk heatmap workbench" mostra o risco em três estágios: **inerente** (sem controles), **residual** (depois dos controles) e **alvo** (onde se quer chegar); o movimento só aparece quando o residual usa os mesmos fatores do inerente; a tendência cobre as **últimas cinco avaliações** [Fonte de fornecedor] ([ServiceNow](https://www.servicenow.com/docs/r/DDKNGuzcS_gt6P_P4KM3Dg/CV3C2b29DZ_HTLPtciJCmA)).
- O **AI Control Tower** tem uma aba de risco e conformidade com rosca da nota de conformidade, classes de risco, mapa de calor por tipo de ativo de IA e, por ativo, risco agregado (inerente, residual, eficácia de controle) e nota de conformidade de 0 a 100% com tendência [Fonte de fornecedor; trecho do buscador] ([ServiceNow](https://www.servicenow.com/docs/r/intelligent-experiences/ai-control-tower/risk-compliance-tab-aict.html)).

### 1.8 BitSight e SecurityScorecard: notas de fora para dentro

- **BitSight:** nota diária de 250 a 900 por algoritmo próprio que classifica e pondera dados externos; a metodologia de 2026 fala em 26 vetores de risco, e as faixas citadas são Advanced 740–900, Intermediate 640–730, Basic 250–630; o peso de cada vetor é publicado e, segundo a BitSight, quanto maior o peso, maior a correlação com incidente [Fonte de fornecedor; trecho do buscador, versões não conciliadas] ([BitSight 2026](https://www.bitsight.com/sites/default/files/2026-01/How-bitsight-calculates-security-ratings-2026.pdf); [ajuda BitSight](https://help.bitsighttech.com/hc/article_attachments/34723517052055)).
- **SecurityScorecard:** nota de 0 a 100 com letra (A 90+, B 80–89, C 70–79, D 60–69, F abaixo de 60), achada em ativos expostos na internet; no "Scoring 3.0" o total sai só de pesos por tipo de achado, calibrados por aprendizado de máquina e revistos por trimestre; a empresa diz que nota F tem 13,8 vezes mais chance de incidente que A, mas outra página dela fala em 7,7 vezes [Fonte de fornecedor, números conflitantes] ([SecurityScorecard](https://securityscorecard.com/white-paper/securityscorecards-scoring-methodology); [suporte](https://support.securityscorecard.com/hc/en-us/articles/8366223642651)).
- **Para nós:** essas notas olham de fora (internet). A nossa olha de dentro do SAP. Delas vale copiar a **letra e a faixa** e a **promessa de recalibrar o peso com regra pública**, não o método [Inferência].

### 1.9 O que faz uma nota ser confiada ou jogada

**Confiada quando:**
- o peso de cada item é público e estável (Purview publica 27/9/3/1) [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-scoring));
- o ponto vem de teste automático ou de avaliador independente, e a prova não se apaga depois do teste [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-improvement-actions));
- a história mostra cada ganho e cada **regressão**, e o "risco aceito" tem linha própria [Fato] ([Microsoft Learn](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score-history-metrics-trends));
- a prova envelhece: sem frescor, o controle cai para "em risco" (Hyperproof) [Fonte de fornecedor] ([Hyperproof](https://intercom.help/hyperproofio/en/articles/14304902-control-health)).

**Jogada quando:**
- **declaração vale ponto.** No Secure Score, "resolvido por terceiro" dá todos os pontos; um usuário perguntou por que isso dá nota cheia, e outro achou "kinda sketchy" marcar "mitigação alternativa" sem ter feito; um funcionário da Microsoft respondeu que muitos administradores precisam marcar assim mesmo com a configuração certa [Fórum] ([Tech Community](https://techcommunity.microsoft.com/discussions/microsoft-security/secure-score-resolved-with-third-partys/886732/replies/888112); [Tech Community](https://techcommunity.microsoft.com/discussions/microsoftthreatprotection/securescore-bugs/4408047));
- **a meta vira o alvo (lei de Goodhart):** times fecham chamado em vez de reduzir risco, atrasam a triagem para o relógio começar tarde, dividem um achado em vários; o remédio proposto é pôr uma contramétrica ao lado (SLA cumprido junto com a quantidade e a idade das exceções) [Fórum] ([Safeguard](https://safeguard.sh/resources/blog/goodharts-law-security-metrics-examples)); métrica tem de ser "hard to game" [Fórum] ([Rapid7](https://www.rapid7.com/blog/post/2022/01/18/2022-planning-metrics-that-matter-and-curtailing-the-cobra-effect/));
- **o escopo encolhe para a nota subir** (tirar controle do escopo) [Inferência, a partir do "fora do escopo não conta" do Purview].

**As críticas às notas em si:**
- notas de fora para dentro erram a atribuição (CDN, hospedagem compartilhada, domínio antigo) e geram falso positivo; um analista da Forrester relatou CISOs questionando o investimento por isso [Fato sobre o que o analista disse] ([Forrester](https://www.forrester.com/blogs/cybersecurity-risk-ratings-are-here-to-stay-learn-to-work-with-them));
- uma coluna argumenta que as notas não preveem incidente nem ajudam a decidir [Fórum] ([Dark Reading](https://www.darkreading.com/threat-intelligence/security-ratings-are-a-dangerous-fantasy/a/d-id/1337303));
- o mapa de calor tem "range compression": riscos muito diferentes caem na mesma célula, e a matriz pode pôr nota maior em risco menor; a recomendação é usar com cautela e explicar os julgamentos embutidos [Fato] ([Cox, Risk Analysis 2008](https://ideas.repec.org/a/wly/riskan/v28y2008i2p497-512.html)); um levantamento posterior lista 24 problemas das matrizes ordinais [Fato] ([Krisper, arXiv](https://arxiv.org/pdf/2103.05440)).

**O que isso ensina para nós [Inferência]:** (1) ponto só com sinal lido no SAP ou com prova validada por outra pessoa; (2) a nota de postura não pode ficar verde com incidente aberto, então precisa de trava visível; (3) a história tem de mostrar ganhos, regressões, mudanças de escopo e exceções separados; (4) o mapa de calor mostra o número ao lado da cor e ordena pela conta, não pela célula.

---

## 2. KRIs: definição, faixas de gatilho e exemplos para IA no SAP

### 2.1 Definição

- **KPI x KRI:** o KPI resume o desempenho e olha sobretudo o que já aconteceu; o KRI é a métrica que dá **sinal antecipado** de exposição crescente ao risco [Fato] ([COSO, Beasley, Branson e Hancock, 2010](https://www.coso.org/_files/ugd/3059fc_6b2928dffbdf481dbf32971b3e9b9c85.pdf)).
- **Como desenhar:** parte-se do objetivo, dos riscos que o ameaçam e, para cada risco, volta-se do evento para o evento intermediário e a causa raiz; quanto mais perto da causa raiz, mais tempo o KRI dá para agir [Fato] (mesma fonte).
- **No SAP Risk Management,** o KRI é uma medida voltada ao futuro e "must always be linked to one of the risk drivers"; pode vir de sistemas SAP e não SAP [Fato] ([SAP Learning](https://learning.sap.com/courses/exploring-the-capabilities-of-sap-risk-management/identifying-key-risk-indicators-kris-)).
- **Para IA,** um framework acadêmico de risco de IA trata o KRI como proxy mensurável do risco, sempre com limite, e o pareia com o **KCI** (key control indicator, que mede se a mitigação funciona): para cada tolerância e limite de KRI existe um KCI mínimo a manter [Fato] ([arXiv 2502.06656](https://arxiv.org/pdf/2502.06656)). O mesmo material e outros dizem que não há limites universais publicados para IA [Fato] (mesma fonte).

### 2.2 Faixas de gatilho e escalada

- **COSO:** o responsável pelo ERM define com o dono do risco os **pontos de gatilho** e o plano de ação ou tratamento quando o ponto é atingido; relatórios de exceção saem com frequência que depende do nível de quem recebe; a diretoria vê só os KRIs dos riscos mais altos [Fato] ([COSO](https://www.coso.org/_files/ugd/3059fc_6b2928dffbdf481dbf32971b3e9b9c85.pdf)).
- **No SAP Risk Management:** existe a atividade de customizing "Maintain Thresholds" para os valores de KRI e uma classe de API de status de limite (`CL_GRRM_KRI_THRESHOLD`) [Fato] ([sapdatasheet: GRRMVKRITHLD](https://www.sapdatasheet.org/abap/cus0/grrmvkrithld.html); [sapdatasheet: CL_GRRM_KRI_THRESHOLD](https://www.sapdatasheet.org/abap/clas/cl_grrm_kri_threshold.html)); a análise de risco pode ser disparada por um KRI que viola a tolerância [Fórum] ([SAPinsider](https://sapinsider.org/conduct-a-workflow-driven-risk-analysis-across-your-enterprise-and-tune-it-to-your-business-needs)); o modelo de KRI fica em Risk Monitoring > Key Risk Indicator Template [Fórum] ([SAPinsider](https://sapinsider.org/?p=14769)).
- **No Smart Business da SAP (KPI de launchpad),** o limite depende da **direção de melhoria**: maximizar (maior é melhor, com "Warning Low" e "Critical Low"), minimizar ou faixa-alvo; o limite pode ser fixo ou apontar para outra medida da mesma CDS [Fato] ([SAP Learning](https://learning.sap.com/courses/discovering-sap-s-4hana-embedded-analytics/creating-kpis-and-reports_e34092fc-ea11-48ac-b3e3-4813e159832f)). O Fiori elements usa a mesma ideia no `DataPoint`: verde no intervalo desejado, laranja chegando perto, vermelho no problema [Fato] ([SAPUI5 docs](https://github.com/SAP-docs/sapui5/blob/main/docs/06_SAP_Fiori_Elements/coloring-cards-based-on-threshold-values-02c53f4.md)).
- **NACD:** gatilhos formais de escalada (impacto financeiro, exposição de cliente, parada) que disparam atualização extraordinária à diretoria [Fato] ([NACD, princípio 5](https://www.nacdonline.org/all-governance/governance-resources/governance-research/director-handbooks/2026-cyber-risk-oversight/cyber-risk-handbook-principles-2026/principle-5-guide-cybersecurity-risk-measurement-reporting)).

### 2.3 Como se mostram

- **COSO:** uma tabela de KRIs com **status em verde, amarelo e vermelho** e **seta de tendência**, e o gráfico de linha só dos KRIs fora do plano, com o real e o projetado [Fato] ([COSO, p. 8](https://www.coso.org/_files/ugd/3059fc_6b2928dffbdf481dbf32971b3e9b9c85.pdf)).
- **NACD:** painel visual, conciso, comparável entre períodos e unidades; o objetivo é "insight, not volume of data" [Fato] ([NACD](https://www.nacdonline.org/all-governance/governance-resources/governance-research/director-handbooks/2026-cyber-risk-oversight/cyber-risk-handbook-principles-2026/principle-5-guide-cybersecurity-risk-measurement-reporting)).

### 2.4 Exemplos

**De IA em geral (mercado):** taxa de alucinação, limite de sucesso de injeção de prompt e concentração de fornecedor, definidos por caso de uso [Fonte de fornecedor] ([IBM Promontory](https://www.ibm.com/downloads/documents/us-en/15db1aa51735ad98)); o governo australiano exige avaliação completa quando qualquer risco da IA fica em médio ou acima [Fato] ([DTA](https://www.digital.gov.au/policy/ai/pilot-ai-assurance-framework/step-3-threshold-assessment)).

**Para IA dentro do SAP (proposta, todos calculáveis com o que o produto já grava) [Inferência]:**

| KRI | Risco a que serve | Direção | Faixa inicial sugerida (calibrar com 30 dias) | De onde vem | Antecipa ou atrasa |
|---|---|---|---|---|---|
| % de ações de IA fora da regra (7 dias) | IA age fora da política | Minimizar | verde < 2%, amarelo 2–5%, vermelho > 5% | `ZAIG_KPI_DIA` (já existe) | Atrasa |
| Entradas por fora da porta (7 dias) | IA sem governo | Minimizar | verde 0, amarelo 1–3, vermelho > 3 | `ZAIG_FORA` | Antecipa |
| IAs descobertas sem dono | Identidade não gerenciada | Minimizar | verde 0, vermelho ≥ 1 | Inventário (IA & Agentes) | Antecipa |
| Dados pessoais lidos por IA por dia (CPF, salário, conta) | Vazamento LGPD | Minimizar, contra a base | vermelho acima de 2× a média de 30 dias | `ZAIG_CHAMADA` + regras P07/P09/P12 | Antecipa |
| % de escritas de IA em produção sem aprovador nomeado | IA altera dado de negócio sem dono | Minimizar | verde 0%, vermelho > 0% | `ZAIG_CHAMADA` | Antecipa |
| Exceções vencidas ou sem prova | Aceite de risco virou esquecimento | Minimizar | verde 0, amarelo 1–2, vermelho > 2 | `ZAIG_RX_EXC` | Antecipa |
| Acessos de emergência no mês | Privilégio fora do normal | Faixa-alvo | conforme a base do cliente | Log do SAP (Raio-X) | Antecipa |
| Idade do caso crítico mais antigo aberto | Resposta lenta | Minimizar | verde < 2 dias, amarelo 2–7, vermelho > 7 | Raio-X / Central de Ação | Atrasa |
| Uso efetivo médio da autorização das IAs | Excesso de privilégio | Maximizar | verde > 60%, amarelo 30–60%, vermelho < 30% | Autorização × `ZAIG_CHAMADA` | Antecipa |

Cada KRI só existe ligado a um risco do mapa de calor e com um dono (COSO e SAP Risk Management) [Fato para a regra; Inferência para a lista].

---

## 3. Painéis executivos que funcionam

### 3.1 O que a diretoria pede

- **NACD (manual de 2026, princípio 5):** um resumo executivo da postura e das tendências; os principais cenários com impacto financeiro estimado; exposição em terceiros, dados, sistemas legados; status regulatório; progresso das correções grandes; exposição contra o **apetite aprovado pela diretoria**; tendência ano a ano; relatório pelo menos trimestral e extraordinário depois de incidente material [Fato] ([NACD](https://www.nacdonline.org/all-governance/governance-resources/governance-research/director-handbooks/2026-cyber-risk-oversight/cyber-risk-handbook-principles-2026/principle-5-guide-cybersecurity-risk-measurement-reporting)).
- **Quantificação:** a NACD pede faixas plausíveis de perda, não número único, para poucos cenários de alto impacto [Fato] (mesma fonte).
- **Erros apontados pela NACD:** relatório técnico demais, inconsistente entre unidades, desligado dos objetivos do negócio; foto pontual sem linha de tendência; incidente incompleto (perguntar como os quase-incidentes são capturados) [Fato] (mesma fonte).
- **Gartner (outcome-driven metrics, ODM):** a métrica de resultado traduz o benefício técnico em linguagem executiva e se liga a um "protection-level agreement", a decisão de investir num nível de proteção a um custo; sem esse acordo, a ODM é "simply a data point without context" [Fonte de fornecedor; a página recusou a leitura, 403, e o texto veio do trecho do buscador] ([Gartner](https://www.gartner.com/en/articles/cybersecurity-metrics)). Exemplos citados numa coluna republicada com permissão do Gartner: dias para aplicar patch crítico, horas para remediar incidente crítico, % de terceiros de risco, % de sistemas centrais com teste de recuperação; o teste proposto é se a métrica muda prioridade e decisão, senão se descarta [Fórum] ([iTnews](https://www.itnews.com.au/digitalnation/news/what-cybersecurity-metrics-should-i-report-to-my-board-578874)). O catálogo completo do Gartner tem mais de 100 ODMs e fica atrás do paywall [Fato sobre o acesso] (mesma fonte).

### 3.2 As armadilhas (métricas de vaidade)

- Contagem de atividade (chamados, alertas, chamadas de IA) mede movimento, não risco; vira alvo e se joga (Goodhart) [Fórum] ([Safeguard](https://safeguard.sh/resources/blog/goodharts-law-security-metrics-examples)).
- **No nosso Painel de hoje [Inferência]:** "chamadas" e "barradas" são atividade. Barrar mais pode ser bom (a regra funciona) ou ruim (a IA está mal configurada). Sozinhos, não dizem "estou bem?". Eles ficam, mas na aba "Atividade", e alimentam KRIs com direção e faixa.

### 3.3 O que isso vira na Torre [Inferência]

| Pessoa | Pergunta | O que vê primeiro | Frequência |
|---|---|---|---|
| Diretoria / comitê | Estamos dentro do apetite? Está melhorando? | Nota com faixa e seta de 30 e 90 dias; mapa de calor; as cinco; prazos | Trimestral, com resumo semanal |
| CISO | Onde a postura caiu e por quê? | Ganhos e regressões; KRIs vermelhos; travas | Semanal |
| DPO | A IA está lendo dado pessoal fora do previsto? | Lente LGPD: prontidão, KRIs de dado pessoal, prazos da ANPD | Semanal |
| Gerente de SAP | O que eu corrijo hoje? | As cinco com o botão; IAs com conformidade baixa | Diário |

---

## 4. Como construir no SAP

### 4.1 As opções de tecnologia

| Opção | O que é (em uma frase) | Serve para a Torre? | Fonte |
|---|---|---|---|
| **UI5 freestyle + sap.viz** | App escrito à mão com os controles UI5, como o Painel de hoje | **Sim (recomendado).** Já é o caminho do Painel; dá liberdade para o mapa de calor com seta e o desmonte | [Inferência]; decisão registrada no [README do Painel](../../tecnico/visao-geral/README.md) |
| **Overview Page (OVP)** | Página de cartões gerada por anotação, para monitorar e decidir | Parcial. Aceita OData V2 e V4 na mesma página, mas a documentação diz que o OVP segue "closely aligned" ao V2 e só usa o FilterBar como building block [Fato] | [SAPUI5 docs](https://github.com/SAP-docs/sapui5/blob/main/docs/06_SAP_Fiori_Elements/overview-page-c64ef8c.md) |
| **Cartão analítico do OVP** | Cartão com valor agregado do KPI, tendência, % de mudança e gráfico | Bom modelo de cartão; cor por limite vem do `DataPoint` com direção de melhoria [Fato] | [SAPUI5 docs](https://github.com/SAP-docs/sapui5/blob/main/docs/06_SAP_Fiori_Elements/analytical-cards-d7b0b42.md); [limites](https://github.com/SAP-docs/sapui5/blob/main/docs/06_SAP_Fiori_Elements/coloring-cards-based-on-threshold-values-02c53f4.md) |
| **Analytical List Page (ALP) V4** | Página de gráfico + tabela com filtro visual e KPIs no cabeçalho | Sim para a tela de desmonte (lista de controles ou de chamadas). A documentação atual a dá como Fiori elements para OData V4, com filtro visual "com restrições" [Fato]; precisa de entidade que aceite agregação [Fórum] | [SAPUI5 docs](https://github.com/SAP-docs/sapui5/blob/main/docs/06_SAP_Fiori_Elements/analytical-list-page-3d33684.md); [SAP Community](https://community.sap.com/t5/abap-blog-posts/rap-analytical-tables/ba-p/14380338) |
| **CDS analítica (`@Analytics`)** | View CDS marcada para o motor analítico (cubo, query) | Sim, se usarmos Smart Business ou SAC; o SAC só enxerga views com `@Analytics.query: true` [Fato] | [SAP Help](https://help.sap.com/doc/00f68c2e08b941f081002fd3691d86a7/2023.9/en-US/d2a1edf7cda74315a2c5052de8a3a4eb.html) |
| **KPI do Smart Business** | Tile do launchpad com uma medida de CDS, limites, alvo e tendência | Opcional: o tile "Nota" no launchpad. KPI = uma medida de uma CDS; tiles numérico, comparação e tendência; clique abre relatório [Fato]. Há KBA sobre CDS próprias que não aparecem na lista [Fato] | [SAP Learning](https://learning.sap.com/courses/discovering-sap-s-4hana-embedded-analytics/creating-kpis-and-reports_e34092fc-ea11-48ac-b3e3-4813e159832f); [KBA 3147125](https://userapps.support.sap.com/sap/support/knowledge/en/3147125) |
| **SAP Analytics Cloud (live)** | Ferramenta de BI na nuvem lendo a CDS do S/4 sem copiar dados | Não na v1. Pede CORS ou túnel, SSO e CDS com `@Analytics.query` [Fato]; é outro produto, com outra licença [Inferência] | [SAP Help (CORS)](https://help.sap.com/doc/00f68c2e08b941f081002fd3691d86a7/2023.9/en-us/c1cbf644b0a1434fbb4ea072a0562286.html) |
| **VizFrame** | Biblioteca de gráficos do UI5 (`sap.viz.ui5.controls.VizFrame`) | Sim: tem linha, barra, bullet e heatmap [Fato; trecho do buscador] | [SAP Fiori Design](https://www.sap.com/design-system/fiori-design-web/v1-142/ui-elements/chart-vizframe/chart-types/usage) |
| **Microcharts** (`sap.suite.ui.microchart`) | Gráficos pequenos para cartão e tabela (bullet, radial, linha) | Sim, para o KRI com faixa e a seta [Inferência; conferir a biblioteca no sistema, ela é do SAPUI5, não do OpenUI5] | — |
| **Espaços e páginas** | O launchpad por papel: o papel PFCG recebe espaço e página | Sim, para a visão por papel. Vieram no S/4HANA 2020; o app só aparece se o catálogo estiver no papel [Fato; blogs e cursos SAP] | [SAP Community](https://blogs.sap.com/2022/04/28/sap-fiori-for-sap-s-4hana-how-to-migrate-from-groups-to-spaces-and-pages/); [SAP Learning](https://learning.sap.com/learning-journey/learn-the-basics-of-sap-fiori/creating-sap-fiori-spaces-and-pages_a13f2740-7386-4c78-9f37-4248268a8b35) |

### 4.2 Foto diária ou CDS ao vivo

- **O que a SAP diz sobre agregação:** agregar uma tabela só no HANA é eficiente, mas top-N sobre junções grandes pode levar duas ordens de grandeza a mais (o exemplo "top 10 clientes" de cerca de 10 segundos) [Fato; blog da SAP] ([SAP Community](https://blogs.sap.com/t5/enterprise-resource-planning-blogs-by-sap/cds-view-performance-best-practices/ba-p/13559714)).
- **O que o mercado aceita:** o Secure Score sincroniza uma vez por dia; o Compliance Manager atualiza em até 24 horas [Fato] ([Secure Score](https://learn.microsoft.com/en-us/defender-xdr/microsoft-secure-score); [Purview](https://learn.microsoft.com/en-us/purview/compliance-manager-improvement-actions)).
- **A escolha [Inferência]:** **foto diária** para a nota, os controles, a prontidão, o residual e os KRIs, gravada por job; **CDS ao vivo** só para as listas do desmonte (as chamadas, os casos). Por quê: (1) a tendência precisa da história de qualquer jeito; (2) o auditor precisa reproduzir a nota do dia X, e recalcular hoje com a regra de hoje dá outro número; (3) a fórmula tem pesos, travas e exceções, que ficam claros numa classe ABAP e confusos numa CDS; (4) é o mesmo desenho que já funciona na `ZAIG_KPI_DIA` (job de hora em hora e de madrugada). Um botão "Recalcular agora" para o administrador resolve a espera.

---

## 5. O nosso desenho

### 5.1 A tela

```
┌───────────────────────────────────────────────────────────────────────────────┐
│ Torre de Controle · Estou bem?          Lente: [Diretoria ▾]   Período: 30 dias│
├──────────────────────┬────────────────────────────────────────────────────────┤
│  NOTA   62 / 100     │ Frase do estado: "A nota caiu 4 pontos em 30 dias:     │
│  ████████░░  BOM     │  2 IAs sem aprovador em produção (−3), exceção vencida │
│  ▼ −4 em 30 dias     │  (−1). Trava ativa: nenhuma."                          │
│  [ver a conta]       │ Ganhos +6 · Regressões −8 · Escopo −2 · Em exceção 3 pt │
├──────────────────────┴───────────────┬────────────────────────────────────────┤
│ PRONTIDÃO POR NORMA                  │ MAPA DE CALOR (probabilidade × impacto)│
│ LGPD        ████████░░ 78%  ▲        │   5 │   │   │ ○→●│   │   │             │
│ ISO 42001   █████░░░░░ 51%  ▲        │   4 │   │ ● │   │   │   │             │
│ SOX         ██████░░░░ 60%  =        │   3 │ ● │   │   │   │   │  ○ inerente  │
│ AI Act      ░░░░░░░░░░ não iniciada  │   2 │   │   │   │   │   │  ● residual  │
│ BCB 4.893   ███████░░░ 70%  ▼        │       1   2   3   4   5     ◌ alvo      │
├──────────────────────────────────────┴────────────────────────────────────────┤
│ AS CINCO QUE MAIS BAIXAM A NOTA                                               │
│ 1. 2 IAs escrevem em PRD sem aprovador nomeado        +7 pt  [Abrir pendência]│
│ 2. IA "Compras-bot" sem dono (descoberta em 18/11)     +5 pt  [Abrir pendência]│
│ 3. Regra P09 (salário) desligada                       +4 pt  [Ligar a regra] │
│ 4. Exceção de "Fiscal-IA" vencida em 20/11             +2 pt  [Renovar/encerrar]│
│ 5. Revisão trimestral de acessos das IAs atrasada      +1 pt  [Abrir pendência]│
├───────────────────────────────────────────────────────────────────────────────┤
│ INDICADORES DE RISCO     valor   faixa      30 dias   risco ligado     dono   │
│ Entradas por fora (7d)     3      ● amarelo  ▁▂▅▃     IA sem governo   CISO   │
│ CPFs lidos por IA / dia   412     ● vermelho ▂▂▃█     Vazamento LGPD   DPO    │
│ ...                                                                           │
├───────────────────────────────────────────────────────────────────────────────┤
│ PRAZOS: 31/03 relatório anual BCB (70% pronto) · ... [ver o calendário]       │
├───────────────────────────────────────────────────────────────────────────────┤
│ Abas: [Postura] [Por IA] [Atividade (o Painel de hoje)] [História da nota]     │
└───────────────────────────────────────────────────────────────────────────────┘
```

**O caminho do desmonte (no máximo três cliques até a correção):**
1. **Nota** → "ver a conta": a lista dos controles ordenada pelos **pontos perdidos**, com peso, cobertura, saúde, data do último teste e as travas.
2. **Controle** → a ficha: o que ele promete, a regra que o testa, o sinal lido (a tabela e o período), a cobertura por item ("7 de 9 IAs") e quais itens falham, cada um com a prova.
3. **Item que falha** (uma IA, um usuário, uma exceção) → **a correção**: a pendência na Central de Ação, a regra no Guardrails ou a ficha da IA em IA & Agentes, com o passo sugerido.

As cinco que mais baixam a nota pulam os passos 1 e 2: o botão já abre a correção (um clique).

**As outras peças na tela:**
- **Prontidão por norma:** barra por norma; a norma sem controle ligado aparece cinza, "não iniciada", não vermelha. O clique abre os requisitos e, com o seletor "por requisito", a visão dura (requisito pronto só com todos os controles saudáveis), como a Drata.
- **Mapa de calor:** a célula mostra **quantos riscos** e o clique lista os riscos com a conta (P × I antes e depois). Cada risco tem o círculo vazio (inerente), o cheio (residual) e o tracejado (alvo), ligados por seta. Ao lado da matriz, a lista dos cinco maiores residuais **pelo número**, para não depender só da cor (a crítica de Cox).
- **KRIs:** linha com valor, bolinha da faixa, micrográfico de 30 dias, risco ligado e dono. Passar para vermelho abre **uma** pendência por cruzamento (não uma por dia) e entra no resumo; vermelho de risco crítico avisa na hora.
- **Aba "Por IA":** cada IA com duas notas, **conformidade** (riscos tratados ÷ riscos da IA, como o Access Compliance do IAG) e **uso efetivo** (o que ela usou ÷ o que a autorização permite, como o Access Effectiveness), por exemplo "usa 12% do que pode".
- **Aba "Atividade":** o Painel de hoje, intacto (cartões de 1, 7 e 30 dias, gráfico, linha do tempo, casos).
- **Aba "História da nota":** a curva diária e, embaixo, cada mudança com os pontos e a causa, separada em quatro tipos: ganho, regressão, mudança de escopo e exceção (como o "Metrics & trends" do Secure Score).

### 5.2 A fórmula da nota, e por que ela

**Os termos:**
- **Controle** *i*: uma promessa com dono, testada por uma regra ou leitura do produto (por exemplo, "nenhuma IA escreve em produção sem aprovador nomeado").
- **Peso** *pᵢ*: fixo pelo tipo do controle, publicado na tela, inspirado no Purview, numa escala menor:

| Tipo do controle | Exemplo | Peso |
|---|---|---|
| Preventivo automático (a porta barra) | Regra em "Barrar" | 9 |
| Preventivo que depende de pessoa | Aprovador nomeado para escrita em PRD | 3 |
| Detectivo automático | Regra em "Alertar", achado do Raio-X | 3 |
| Detectivo manual ou periódico | Revisão trimestral dos acessos das IAs | 1 |
| Corretivo | Pendência fechada no prazo | 1 |

- **Cobertura** *cᵢ* (0 a 1): itens conformes ÷ itens no escopo (7 de 9 IAs com aprovador dá 0,78), como o crédito parcial do Secure Score.
- **Fator de prova** *fᵢ*: 1 se o teste rodou dentro da periodicidade e a prova está guardada; 0,5 se o teste está atrasado ou a prova falta; 0 se o controle está desligado ou nunca foi testado (os três estados do Hyperproof: Saudável, Em risco, Crítico).
- **Aproveitamento** *aᵢ = cᵢ × fᵢ*.

**A conta:**

> **Nota = 100 × Σ (pᵢ × aᵢ) ÷ Σ pᵢ**, arredondada, sobre os controles no escopo; depois aplicam-se as travas.

**As cinco proteções contra o jogo:**
1. **Ponto só com sinal ou com prova revisada.** O item conforme por declaração ("resolvido por outro meio") vale 0 até ter prova anexada e aprovada por uma segunda pessoa; mesmo assim, vale no máximo 0,5 e vence em 90 dias. Só o sinal lido no SAP dá 1. É a resposta direta à queixa do "resolvido por terceiro" do Secure Score.
2. **Exceção não é conformidade.** Item com exceção vigente vale 0 para a nota e aparece num contador próprio, "pontos em exceção". Aceitar o risco não sobe a nota; só o torna visível.
3. **O escopo não encolhe calado.** Tirar um controle do escopo pede motivo e aprovador, e a história mostra "a nota subiu 4 pontos porque o controle X saiu do escopo em 12/11, por F. Silva".
4. **Travas visíveis.** Com caso crítico aberto há mais de 7 dias, a nota fica no máximo em 49 ("Arriscado"); com IA descoberta sem dono nos últimos 7 dias, no máximo em 60. A trava aparece escrita ao lado da nota, com o botão para resolvê-la. É a contramétrica de Goodhart: postura boa não esconde incidente.
5. **Peso fixo e público.** O cliente não edita peso na v1; a mudança de peso sai em versão do produto, com nota de versão, e a história recalcula as duas versões lado a lado no dia da troca.

**As faixas (propostas, iguais às da SecurityBridge, que o mercado SAP já conhece):** 0–49 **Arriscado** (vermelho), 50–60 **Aceitável** (laranja), 61–80 **Bom** (verde-claro), 81–100 **Ótimo** (verde). Na primeira medição, a tela avisa que começar entre 30 e 40 é comum no mercado [Fonte de fornecedor, SecurityBridge].

**A tendência:** seta contra 30 dias (e 90 dias na lente da diretoria), mais a decomposição em ganhos, regressões, escopo e exceções.

**As cinco que mais baixam a nota:** para cada controle, o ganho possível é **100 × pᵢ × (1 − aᵢ) ÷ Σ pᵢ**. A lista ordena por ganho, desempata pela gravidade do risco ligado e põe primeiro a ação que destrava uma trava ("destrava: a nota pode passar de 49"). Cada linha mostra "+N pontos" e o botão da correção. O ganho por item (uma IA) é o ganho do controle dividido pelos itens no escopo.

**A prontidão por norma:** **% de controles saudáveis** (cᵢ = 1 e fᵢ = 1) entre os controles no escopo ligados àquela norma, como a Drata. É contagem, não peso, porque a pergunta do auditor é "quantos dos controles que a norma pede estão de pé". O seletor "por requisito" mostra a visão dura. A ligação controle → norma parte dos modelos que já existem no Guardrails (Essencial, LGPD, Financeiro/SOX, Desenvolvimento com IA, em [REGRAS_DE_GOVERNANCA.md](../REGRAS_DE_GOVERNANCA.md)).

**O residual do mapa de calor:** inerente = P × I (1 a 5), declarado no catálogo do produto e ajustável pelo dono do risco com motivo. Cada controle ligado ao risco tem uma mitigação declarada *mⱼ* (0 a 1) que vale só na proporção do aproveitamento medido: *mⱼ × aⱼ*. A mitigação combinada é **1 − Π (1 − mⱼ × aⱼ)** (a Hyperproof não publica como soma vários controles; essa forma impede passar de 100%) [Inferência]. P residual = P inerente × (1 − mitigação de probabilidade), o mesmo para I, arredondados para a célula. O residual só cai quando o controle de fato barrou ou detectou, não quando alguém declarou.

**Lente:** a nota da lente (DPO, gerente de SAP, diretoria) é a mesma conta sobre os controles marcados para a lente. A diretoria vê a nota geral.

**Por que essa fórmula [Inferência]:** é a de Purview e Secure Score (peso por tipo, crédito parcial), com a saúde da Hyperproof (prova e frescor) e duas coisas que nenhum deles faz por padrão: ponto zero para declaração não revisada e trava por incidente. Ela cabe numa linha da tela ("62 = 412 de 665 pontos possíveis"), qualquer auditor refaz a conta com a lista de controles, e a única forma de subir é o sinal do SAP mudar.

### 5.3 Os objetos (pacote ZAIG)

| Objeto | Tipo | O que guarda ou faz |
|---|---|---|
| `ZAIG_TC_CONTROLE` | Tabela | O catálogo de controles: ID, título, promessa, tipo (peso), regra ou leitura que testa, periodicidade, lentes, dono, no escopo (sim/não, com motivo e aprovador) |
| `ZAIG_TC_CTRL_NORMA` | Tabela | Controle × norma × requisito (n:m) |
| `ZAIG_TC_TESTE` | Tabela | O resultado diário de cada controle × item: conforme, prova (ID da evidência), exceção, quando |
| `ZAIG_TC_NOTA` | Tabela | A foto diária: dia × lente → nota, faixa, pontos obtidos e possíveis, trava ativa, versão dos pesos |
| `ZAIG_TC_NOTA_MUD` | Tabela | Cada mudança de pontos do dia: controle, pontos, tipo (ganho, regressão, escopo, exceção), causa |
| `ZAIG_TC_RISCO` | Tabela | O catálogo de riscos: P e I inerentes, alvo, tolerância, dono, controles ligados com a mitigação declarada |
| `ZAIG_TC_KRI` / `ZAIG_TC_KRI_VAL` | Tabelas | A definição do KRI (risco, direção, limites, dono, classe de cálculo) e o valor diário |
| `ZAIG_TC_PRAZO` | Tabela | O calendário: data, norma, o que vence, URL da fonte, controles ligados |
| `ZIF_AIG_TC_TESTE` | Interface | O contrato de cada teste de controle (escopo, itens conformes, prova). Um teste novo é uma classe nova, sem mexer no motor |
| `ZCL_AIG_TC_MOTOR` | Classe | Roda os testes, calcula aᵢ, a nota, as travas, as mudanças, o residual e os KRIs; grava as fotos |
| `ZAIG_TC_DIA` | Programa + job | Roda o motor às 01:00; o "Recalcular agora" chama o mesmo motor |
| `ZCL_AIG_TC_RESUMO` | Classe + job | O resumo semanal e o diário, pelo aviso por e-mail que o produto já tem (hoje desligado) |
| `ZC_AIG_TC_NOTA`, `ZC_AIG_TC_CONTROLE`, `ZC_AIG_TC_NORMA`, `ZC_AIG_TC_RISCO`, `ZC_AIG_TC_KRI`, `ZC_AIG_TC_PRAZO` | CDS | A leitura das fotos para a tela |
| `ZAIG_TC` (DCLS) | Controle de acesso CDS | Filtra por lente pelo objeto de autorização novo |
| `Z_AIG_TC` | Objeto de autorização | Campo LENTE (DIRETORIA, DPO, SAP, CISO) e ATIVIDADE (ver, recalcular, aprovar escopo) |
| `ZUI_AIG_TC` / `ZUI_AIG_TC_O4` | Serviço OData V4 | Somente leitura, RAP |
| App `aig.visao` | UI5 freestyle | Evolui o Painel: abas Postura, Por IA, Atividade, História |
| Tile "Nota" | Launchpad | Tile dinâmico com a nota e a cor (ou KPI do Smart Business, se o cliente preferir) |

### 5.4 O que roda onde

| Peça | Onde | Quando |
|---|---|---|
| Testes dos controles, nota, travas, residual, KRIs | ABAP, job `ZAIG_TC_DIA` no S/4 do cliente | Diário 01:00 e sob demanda |
| KRIs de alta frequência (entradas por fora, escrita sem aprovador) | ABAP, junto com o job de hora em hora que já existe (`ZAIG_KPI_HORA`) | De hora em hora |
| Listas do desmonte (chamadas, casos) | CDS ao vivo sobre `ZAIG_CHAMADA`, `ZAIG_FORA`, Raio-X | Na hora |
| Tela | UI5 no launchpad do S/4 | — |
| Resumo | ABAP + SAPconnect do cliente | Segunda 07:00 (semanal), dias úteis 07:00 (diário de pendências) |
| Nada fora do S/4 | Sem BTP, sem SAC, sem telemetria | — |

### 5.5 Veredito por peça

| Peça | Possível? | Complexidade | Depende de | Observação |
|---|---|---|---|---|
| Nota 0–100, faixas, tendência | Sim | Média | Catálogo de controles; Central de Ação para o destino do clique | O motor é simples; o trabalho é escrever e testar cada `ZIF_AIG_TC_TESTE` |
| Desmonte até a correção | Sim | Baixa | Pendência na Central de Ação; links que já existem (`#AigGuardrails-manage`, `#AigInvestigacao-display`) | — |
| Prontidão por norma | Sim | Média | Mapeamento controle → norma revisado por alguém com responsabilidade sobre a interpretação | O código é baixo; o conteúdo é o risco |
| Mapa de calor inerente → residual → alvo | Sim | Média | Valores inerentes de fábrica; desenho próprio (grade em HTML/CSS ou SVG no UI5) | O heatmap do VizFrame colore células, mas não desenha a seta entre elas [Inferência] |
| KRIs com faixa | Sim | Baixa a média | 30 dias de base para calibrar | Vários já saem da `ZAIG_KPI_DIA` |
| Conformidade e uso efetivo por IA | Sim | Média a alta | Ler o que a autorização do usuário da IA permite (papéis e valores de autorização, por exemplo S_RFC e S_SERVICE) e cruzar com `ZAIG_CHAMADA` | O "pode" é a parte difícil; começar pelas funções e serviços chamados |
| As cinco | Sim | Baixa | A fórmula | — |
| Visão por papel | Sim | Baixa a média | Objeto `Z_AIG_TC`, DCLS, espaços e páginas (S/4 2020 em diante) | Em release anterior a 2020, grupos do launchpad no lugar de espaços [Inferência] |
| Calendário regulatório | Sim | Baixa | Datas mantidas com fonte | — |
| Resumo semanal | Sim | Baixa | SAPconnect configurado no cliente | — |
| Tile com a nota no launchpad | Sim | Baixa (dinâmico) a média (Smart Business) | CDS analítica, se for Smart Business | KBA de CDS própria que não aparece [Fato] |
| Comparação com outras empresas | Não na v1 | — | Telemetria entre clientes | Contradiz "nada sai do S/4" |
| Perda em reais por cenário | Não na v1 | Alta | Modelo de perda (FAIR ou similar) e dados do cliente | Pedido da NACD; fica para depois |

---

## 6. Perguntas para o dono

1. **Faixas:** ficamos com as da SecurityBridge (49/60/80) ou o cliente pode ajustar a "zona", como no Secure Score?
2. **Pesos:** os cinco pesos (9, 3, 3, 1, 1) valem, ou o peso também deve subir quando o controle protege dado pessoal ou produção?
3. **Declaração:** aceitamos o teto de 0,5 e a validade de 90 dias para o item conforme por declaração com prova revisada, ou declaração nunca dá ponto?
4. **Exceção:** a exceção aprovada fica em 0 ponto (nossa proposta) ou vale metade?
5. **Travas:** as duas travas (caso crítico com mais de 7 dias → no máximo 49; IA sem dono → no máximo 60) estão certas? Há outras (regra Essencial desligada)?
6. **Normas da v1:** quais entram (LGPD, ISO 42001, SOX, BCB 4.893, AI Act, ISO 27001)? Quem assina o mapeamento controle → requisito, já que é interpretação de norma?
7. **Risco inerente:** o produto traz os valores de fábrica e o cliente ajusta, ou o cliente declara tudo na implantação?
8. **KRIs:** quem é o dono de cada um no piloto, e quem aprova os limites depois dos 30 dias de base?
9. **Lentes:** são quatro (diretoria, CISO, DPO, gerente de SAP)? O DPO vê nomes de titulares ou só contagens?
10. **Calendário:** quem mantém as datas, e quais entram já (o relatório anual do BCB em 31/03, o fim da manutenção do GRC 12 e as datas do AI Act que o catálogo cita precisam de reconferência na fonte antes de ir para a tela)?
11. **Resumo:** e-mail pelo SAPconnect do cliente basta, ou ele quer Teams ou outro canal (que sairia do S/4)?
12. **Release mínimo:** qual o S/4 mais antigo que vamos aceitar? Espaços e páginas pedem 2020; abaixo disso, a visão por papel vai por grupos.
13. **Tile:** o tile da nota no launchpad é dinâmico simples ou o cliente quer o KPI do Smart Business com limites próprios?
14. **Retenção:** por quanto tempo guardamos a foto diária da nota e dos testes (o auditor pede o período inteiro)?

## Lacunas de fonte

- **SecurityBridge:** as páginas recusaram a leitura (403); faixas e "30–40%" vieram do trecho do buscador e de citações já no repositório. O peso de cada checagem não é público.
- **Vanta:** não achamos a fórmula oficial do percentual.
- **Gartner:** a página das ODMs recusou a leitura (403) e o catálogo de mais de 100 métricas está atrás do paywall.
- **Overview Page com OData V4:** a documentação diz que aceita V2 e V4, mas não lista quais cartões analíticos funcionam em V4.
- **Microcharts e o tile dinâmico:** sem fonte lida nesta pesquisa; conferir no sistema do cliente.
- **SAC:** licença e custo não verificados.
- **IIA e ISO 31000 sobre KRIs:** a busca terminou antes de chegar a esses textos; o desenho de KRI se apoia no COSO, na NACD e no SAP Risk Management.
- **Comparação de desempenho foto × CDS ao vivo:** não há estudo público; a escolha é nossa inferência.

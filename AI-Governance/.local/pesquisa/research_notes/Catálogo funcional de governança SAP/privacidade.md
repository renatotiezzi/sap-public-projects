# Catálogo funcional de plataformas de privacidade (visão do encarregado/DPO LGPD) e o encaixe em dados SAP

Notas de pesquisa, 25/11/2026. Fontes: páginas e documentação dos fornecedores (OneTrust, BigID, Securiti, TrustArc, Microsoft Learn, SAP, Privacy Tools, DPOnet), textos oficiais e análises jurídicas brasileiras. A maioria das afirmações sobre funções vem de material de marketing do próprio fornecedor; onde a fonte é documentação técnica (Microsoft Learn), isso está dito. 20 buscas e leituras; vários pontos ficaram em "Lacunas".

## 1. Que funções as plataformas globais (OneTrust, BigID, Securiti, TrustArc, Microsoft Purview) oferecem ao DPO, e como aparecem na tela

### Takeaway
O conjunto que se repete em todas é: inventário/mapa de dados que gera o ROPA, avaliações com modelos (RIPD/DPIA, fornecedor), portal e fluxo de pedidos do titular, consentimento, incidente com prazo por jurisdição e, no caso da Microsoft, um placar de conformidade (Compliance Manager) com "ações de melhoria" pontuadas, atribuíveis e com evidência. O Compliance Manager é a referência mais bem documentada de UX para "maturidade + ações", e a OneTrust é a referência de amplitude de módulos (incidente com 300 modelos de jurisdição).

### Cited Findings

**OneTrust (Privacy Automation)**
- Mapa de dados (Data Mapping Automation): mantém "inventários permanentes" de ativos, processos e fornecedores para o registro das operações (ROPA), pode gerar automaticamente o RoPA e identificar transferências de dados — [OneTrust Data Mapping Automation](https://aem-int.onetrust.com/products/data-mapping-automation); [OneTrust IAPP data mapping](https://www.onetrust.com/iapp-data-mapping-automation)
- Página LGPD em português: "Crie um mapa de dados permanente" documentando fluxos internos e transferências a terceiros; a página não usa o termo ROPA nem cita a ANPD — [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)
- Avaliações: "modelos pré-construídos com sinalização de riscos automatizada para avaliações baseadas na LGPD", com avaliações de impacto ligadas ao mapa de dados — [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)
- Pedidos do titular (Privacy Rights Automation): fluxo completo de entrada (intake), verificação de identidade, descoberta de dados, redação (tarja) e resposta segura; na página LGPD: "Automatize as solicitações dos titulares de dados com fluxos de trabalho de resposta", incluindo exclusão — [OneTrust Privacy Rights Automation](https://aem-int.onetrust.com/products/privacy-rights-automation); [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)
- Consentimento e preferências: "uma base de dados centralizada de transações de consentimento" e centros de preferência "direcionados aos usuários", mais gestão central de políticas e avisos — [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)
- Incidente e violação: o módulo inclui "um de 300 modelos de jurisdição" para notificação e acompanha o progresso da resposta e os prazos de notificação ao longo do tempo — [OneTrust enhances incident breach response](https://onetrust.com/news/onetrust-enhances-incident-breach-response); [OneTrust Privacy Incident Management](https://aem-int.onetrust.com/products/privacy-incident-management)
- Um executivo da OneTrust observa que leis de notificação variam de 72 horas a mais de 30 dias (motivo do "motor de prazos") — [OneTrust news](https://onetrust.com/news/onetrust-enhances-incident-breach-response)
- Agente de IA: "Privacy Breach Response Agent" que determina as regras de notificação aplicáveis usando a inteligência regulatória da OneTrust (alegação do fornecedor) — [OneTrust first data privacy agent](https://www.onetrust.com/news/onetrust-announces-its-first-data-privacy-agent/)
- Fornecedores: "Gerencie riscos internos relacionados a fornecedores" com modelos pré-construídos e sinalização automática de risco; avaliações de fornecedor ligadas ao mapa de dados — [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)

**BigID**
- Descoberta baseada em conteúdo em SAP HANA (tabelas, colunas, views, schemas, objetos customizados e modelos estendidos), com acesso "escopado, só leitura", em on-premise, nuvem ou híbrido — [BigID SAP HANA](https://bigid.com/data-coverage/sap-hana/)
- Apoio à migração para S/4HANA: descoberta, classificação e remediação (mascaramento e tokenização) de dados de negócio — [BigID S/4HANA migration brief](https://home.bigid.com/download-sap-s4hana-migration-solution-brief)
- A SAP revende BigID como "solution extension"; a BigID diz integrar SAP ERP, S/4HANA, HANA, ASE, SuccessFactors — [BigID SAP reseller](https://bigid.com/blog/sap-reseller-announcement/); [Help Net Security](https://www.helpnetsecurity.com/2019/10/10/bigid-sap/)
- Caso de DSAR automatizado de ponta a ponta (CCPA) com ServiceNow e Apigee, sem SAP como fonte citada — [Protiviti / BigID](https://www.protiviti.com/sites/default/files/2022-09/data-privacy-bigid.pdf)

**Securiti**
- Conector SAP ECC: automatiza fluxos de DSR (pedidos do titular) sobre dados do SAP ECC — [Securiti SAP ECC connector](https://securiti.ai/connectors/sap-ecc)
- Conector SuccessFactors: descobrir, classificar e catalogar objetos de PII — [Securiti SuccessFactors](https://securiti.ai/connectors/sap-successfactors)
- A marca atual na página SAP HANA é "DataAI Command Platform" (sucessora do nome "Data Command Center") — [Securiti SAP HANA](https://securiti.ai/connectors/sap-hana)

**TrustArc**
- PrivacyCentral: LGPD entre os padrões pré-construídos; alega 20.000+ controles pré-definidos mapeados em 140+ padrões, framework baseado em controles e IA para apontar lacunas; cita o Nymity PMAF entre os frameworks — [TrustArc PrivacyCentral](https://trustarc.com/privacycentral/)
- Assessment Manager: automatiza e pontua avaliações (PIA, risco de IA) — [TrustArc press](https://trustarc.com/press/smarter-privacy-workflows-ai-lookup-assistance-global-compliance-solutions/)
- Serviço de avaliação LGPD com consultores, plano de implementação priorizado e relatório de lacunas — [TrustArc LGPD Assessment](https://www.truste.com/lgpd-assessment/)
- Nymity Research: resumos legais e modelos operacionais atualizados — [TrustArc Brazil LGPD handbook](https://trustarc.com/resource/brazil-lgpd-accountability-handbook/)

**Microsoft Purview — Compliance Manager (documentação técnica, Microsoft Learn)**
- Ações de melhoria: cada ação recomenda o que fazer com orientação detalhada, pode ser atribuída, guarda evidência, notas e status; muitas têm teste automático — [MS Learn improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Modelo de responsabilidade compartilhada: parte das ações é do cliente, parte da Microsoft; a aba "Improvement actions" lista só as do cliente — [MS Learn improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Colunas da lista: Points achieved (pontos obtidos/total), Service, Group, Solutions, Categories, Action type (técnica vs. não técnica: documentação ou operacional), owner, status de teste — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Categorias: Control Access, Discover and Respond, Govern Information, Infrastructure Cloud, Manage Compliance, Manage Devices, Manage Internal Risks, Privacy Management, Protect Against Threats, Protect Information — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Status de implementação: Not implemented, Implemented, Alternative implementation, Planned, Out of scope (não conta para o placar), com data e notas — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Status de teste: None, Not assessed, Passed, Failed low/medium/high risk, Out of scope, To be determined, Could not be determined, Partially tested, In progress; automáticos podem mostrar "To be detected" e "Could not be detected"; status automáticos atualizam a cada 24 h — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Teste automático ligado por padrão para ações elegíveis; sinais vêm de outras soluções Purview (DLP, Information Protection, Insider Risk, etc.), Secure Score, Defender for Cloud e conectores (Salesforce, Zoom) — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Evidência: aba Evidence aceita documento ou link; após Passed/Failed/Out of scope a evidência não pode mais ser apagada (trava de auditoria) — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Papel "Compliance Manager Assessor": valida a evidência e marca Pass/Fail, sem poder criar avaliações; Fail devolve ao responsável — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Ações comuns sincronizam entre avaliações do mesmo grupo (implementar uma vez atende vários regulamentos) — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Atualizações regulatórias chegam como "Pending update" com "Review update" (aceitar ou adiar, mostrando impacto no placar); export do histórico de testes e de todas as ações em Excel; alertas de mudança de status/placar — [MS Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Modelos regulatórios: a Microsoft fala em modelos prontos para mais de 360 regulamentos; outra página da mesma época diz 150+ (números divergem conforme página e data) — [MS Learn assessments](https://learn.microsoft.com/purview/compliance-manager-assessments); [MS Learn what's new](https://learn.microsoft.com/en-us/purview/compliance-manager-whats-new)
- O placar da avaliação mostra o progresso em pontos possíveis das ações; os modelos podem ser modificados para criar avaliação própria — [MS Learn assessments](https://learn.microsoft.com/purview/compliance-manager-assessments)

**Microsoft Purview — tipos de informação sensível do Brasil**
- "Brazil CPF number": 11 dígitos com dígito verificador, formatado ou não; função Func_brazil_cpf como validador (checksum); alta confiança = padrão + palavra-chave em até 300 caracteres + checksum válido; média confiança começa pelo padrão; escala: baixa ≤65, média 75 — [MS Learn Brazil CPF](https://learn.microsoft.com/en-gb/purview/sit-defn-brazil-cpf-number); [MS Learn SIT entity definitions](https://learn.microsoft.com/lv-lv/purview/sit-sensitive-information-type-entity-definitions)
- Palavras-chave do CPF incluem "CPF, Identification, Registration, Revenue" e equivalentes em português como "Cadastro de Pessoas Físicas", "Imposto", "Identificação", "Inscrição", "Receita" — [MS Learn Brazil CPF (he-IL)](https://learn.microsoft.com/he-IL/purview/sit-defn-brazil-cpf-number)
- Existe também o tipo "Brazil legal entity number (CNPJ)" — [MS Learn CNPJ](https://learn.microsoft.com/sv-SE/purview/sit-defn-brazil-legal-entity-number)

### Inferences
- O padrão de tela mais "familiar e limpo" para o nosso placar de maturidade LGPD é o do Compliance Manager: lista de ações com pontos, dono, status de implementação + status de teste separados, evidência travada após o veredito, papel de avaliador distinto, teste automático por sinal. No nosso caso o "sinal" pode vir do próprio S/4 (ex.: RAL ligado, ILM configurado, papel crítico atribuído).
- O "motor de prazos" de incidente da OneTrust (modelos por jurisdição) se traduz no Brasil em um único modelo bem feito: Res. ANPD 15/2024 (ver seção 3), com contagem em dias úteis e prazo dobrado para agente de pequeno porte.
- O modelo de confiança do Purview (padrão + checksum + palavra-chave por proximidade → baixa/média/alta) é diretamente reaproveitável para descobrir CPF/CNPJ em campos SAP: no SAP o "contexto" equivalente à palavra-chave é o nome do campo, o elemento de dados e o texto do domínio.

### Gaps
- Não achei a lista oficial de ações do modelo LGPD dentro do Compliance Manager (quantas, pesos); só a mecânica geral.
- Não achei documentação pública de UX detalhada de DSAR, cookies e retenção da OneTrust (só páginas de produto).
- Não confirmei funções atuais da BigID para "AI data" nem da Securiti para DSPM/AI security além das páginas de conector; não li a ficha de preço de nenhuma das cinco (são "sob consulta").
- G2/Gartner: não consegui ler avaliações de usuários com detalhe de UX nesta rodada.

## 2. Ferramentas e serviços brasileiros focados em LGPD (DPOnet, Privacy Tools, ProtecData, Lumis, "LGPD em SAP")

### Takeaway
As brasileiras vendem um pacote mais simples e voltado à rotina do encarregado: mapeamento de processos pré-cadastrados com base legal, análise de risco, incidentes, portal do titular com consentimento, treinamento e até DPO terceirizado. Preço não é público (assinatura mensal por porte). Nenhuma fonte achada mostra conector nativo para dados SAP.

### Cited Findings
- DPOnet: SaaS de gestão de privacidade, segurança e governança de dados; blog lista treinamento EAD, mapeamento de processos pré-cadastrados, enquadramento legal, análise de risco, gestão de incidentes e auditoria — [DPOnet quem somos](https://www.dponet.com.br/quem-somos); [Blog DPOnet](https://blog.dponet.com.br/?p=5038)
- DPOnet: planos por segmento de mercado, preço varia com o porte da empresa, assinatura mensal (sem valores publicados) — [Blog DPOnet](https://blog.dponet.com.br/?p=1160)
- DPOnet lançou IA generativa (assistente) e ferramenta "DPO Advisor" em 2026 — [Mobile Time](https://www.mobiletime.com.br/noticias/29/01/2026/dponet-ia-generativa-dai/)
- DPOnet adquiriu empresa de educação corporativa (AllPrivacy) e tem parceria com o Sebrae para pequenas empresas — [Startupi](https://startupi.com.br/dponet-plataforma-de-gestao-de-dados-adquire-empresa-de-educacao-corporativa/); [DPOnet e Sebrae](https://dponet.com.br/?p=3739)
- Privacy Tools: "Portal da Privacidade" para titulares, acessado pela equipe interna e pelo titular; o titular vê, atualiza ou revoga consentimento; construído sobre os módulos Consent Management e DSAR; integração por link/webview — [Privacy Tools Portal da Privacidade](https://www.privacytools.com.br/en/portal-da-privacidade/); [Portal titulares](https://www.privacytools.com.br/en/portal-da-privacidade-titulares/)
- Privacy Tools Consent Management: registra o consentimento com data, hora, canal, local e finalidade e gera trilha de verificação para auditoria — [Privacy Tools Consent Management](https://www.privacytools.com.br/en/consent-management/)
- Privacy Tools Data Mapping: ciclo de vida do dado, bases legais, finalidades, transferências internacionais e DPIA, com mapeamento visual — [SourceForge PrivacyTools](https://www.sourceforge.net/software/product/PrivacyTools); [Privacy Tools](https://privacytools.com.br/en/?p=5307)
- Privacy Tools tem versão para órgãos públicos — [Privacy Tools governo](https://www.privacytools.com.br/en/LGPD-tool-for-government/)
- TOTVS (ERP concorrente) tem ferramenta de privacidade que encaminha pedidos do titular às aplicações do ERP — exemplo de "privacidade dentro do ERP" — [TOTVS Privacidade de Dados](https://tdn.totvs.com.br/download/attachments/550307175/Tira%20Duvidas%20Suporte%20Plataformas%20RH%20-%20Conhe%C3%A7a%20o%20TOTVS%20Privacidade%20de%20Dados%20280324.pdf?api=v2); [TOTVS](https://www.totvs.com/protecao-e-privacidade-de-dados/)
- SAP tem KBA "LGPD for Brazil" (2910931) para ERP 6.0 e S/4HANA 2020 (conteúdo completo só com login) — [SAP KBA 2910931](https://userapps.support.sap.com/sap/support/knowledge/en/2910931)

### Inferences
- O público brasileiro espera do produto: processos pré-cadastrados por área (RH, Compras, Vendas), base legal escolhida de lista, e um caminho de "incidente" com o formulário da ANPD. Isso é linguagem que um DPO brasileiro reconhece, e que pode ser pré-preenchida a partir dos módulos SAP ativos (HCM, SD, MM, FI).
- A ausência de conector SAP nas brasileiras é a lacuna de mercado mais clara: elas cuidam do "papel" (ROPA, RIPD) e não do dado dentro do S/4.

### Gaps
- ProtecData e Lumis: não achei fontes nesta rodada; nada afirmado sobre eles.
- Nenhum preço publicado de DPOnet ou Privacy Tools.
- Não achei parceiros SAP brasileiros com oferta "LGPD em SAP" nomeada e descrita publicamente.

## 3. Conceitos explicados de forma simples (com o que diz a norma)

### Takeaway
Os relógios que o produto precisa ter são dois: 15 dias para a declaração completa ao titular (art. 19 LGPD) e 3 dias úteis para comunicar incidente relevante à ANPD e aos titulares (Res. CD/ANPD 15/2024), com complemento em 20 dias úteis, prazo dobrado para pequeno porte e registro de todo incidente por 5 anos.

### Cited Findings
- Pedido do titular (DSAR / atendimento ao titular): a declaração completa, com origem, inexistência de registro, critérios e finalidade, deve sair em até 15 dias do pedido (art. 19 LGPD); existe também a via simplificada imediata — [Aurum, LGPD comentada art. 17 a 22](https://www.aurum.com.br/blog/lgpd-comentada/art-17-a-22-lgpd); [LGPD compilada, Planalto](https://planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709compilado.htm)
- Um blog diz que o prazo de 15 dias está no art. 18 e que pequenas empresas têm 30 dias; não confirmado pela lei — [SecurePrivacy (não confiável neste ponto)](https://secureprivacy.ai/pt/blog/lgpd-conformidade-guia-completo-2026); contradito pelo texto do art. 19 em [Aurum](https://www.aurum.com.br/blog/lgpd-comentada/art-17-a-22-lgpd)
- Regulamento da ANPD sobre direitos dos titulares (arts. 9, 18, 19, 20 e 23) em elaboração; consulta pública ainda pendente segundo parecer da AGU de 2025 — [Parecer 00056/2025 PFE-ANPD](https://www.gov.br/agu/pt-br/composicao/procuradoria-geral-federal-1/subprocuradoria-federal-de-consultoria-juridica/parecer-no-00056-2025-gab-pfe-anpd-pgf-agu.pdf)
- Incidente: Res. CD/ANPD 15, de 24/04/2024, aprova o Regulamento de Comunicação de Incidente de Segurança — [DOU via TSE](https://sintse.tse.jus.br/documentos/2024/Abr/26/diario-oficial-da-uniao-secao-1/autoridade-nacional-de-protecao-de-dados-resolucao-no-15-de-24-de-abril-de-2024-aprova-o-regulamento)
- Prazo de 3 dias úteis contados do conhecimento de que o incidente afetou dados pessoais (não da data do ataque), para incidente que possa gerar risco ou dano relevante — [Contábeis](https://www.contabeis.com.br/artigos/72514/anpd-exige-notificacao-de-incidentes-de-seguranca-em-3-dias-uteis/); [Baker McKenzie](https://insightplus.bakermckenzie.com/bm/data-technology/brazil-data-protection-authority-publishes-regulation-on-notification-of-security-incident)
- Complemento da comunicação preliminar em até 20 dias úteis; mesmo prazo de 3 dias úteis para comunicar os titulares; agentes de pequeno porte têm prazos em dobro; todo incidente, comunicado ou não, registrado por no mínimo 5 anos — [Migalhas](https://www.migalhas.com.br/depeso/408328/implementacao-da-comunicacao-de-incidente-de-seguranca); [Baker McKenzie](https://insightplus.bakermckenzie.com/bm/data-technology/brazil-data-protection-authority-publishes-regulation-on-notification-of-security-incident); [CNB/SP](https://cnbsp.org.br/2024/06/03/artigo-implementacao-da-comunicacao-de-incidente-de-seguranca-sobre-a-otica-da-resolucao-cd-anpd-15-por-luiz-henrique-de-cristo/)
- Boas práticas de comunicação de incidente (GT 5, 2025) e apresentação do Governo Digital sobre o tema — [Prefeitura Rio GT 5](https://lgpd.prefeitura.rio/wp-content/uploads/sites/102/2026/03/Relatorio-GT-5-Boas-praticas-para-a-realizacao-de-comunicacao-de-incidente-2025.pdf); [gov.br CIS](https://www.gov.br/governodigital/pt-br/privacidade-e-seguranca/centro-de-excelencia-em-privacidade-e-seguranca/webnario/apresentacaocis-30abr2025-_final.pdf/@@download/file)
- RIPD: o governo federal publicou o Modelo de RIPD v1.0 (PPSI 2.0, 31/07/2026), modelo "pai" do qual cada órgão faz o RIPD completo e, se preciso, uma versão pública; cita o FAQ da ANPD, que recomenda um relatório por projeto ou processo — [Modelo de RIPD v1.0](https://www.gov.br/governodigital/pt-br/privacidade-e-seguranca/ppsi-2.0/arquivos/modelo-de-ripd-v1-0-31072026.pdf); [Migalhas, diretrizes RIPD](https://migalhas.com.br/arquivos/2024/3/7C56BA6E37EF8E_diretrizes1.pdf)
- Bloqueio e eliminação como medidas corretivas da LGPD (anonimização, bloqueio ou eliminação de dados desnecessários ou excessivos) — [Serpro](https://www.serpro.gov.br/lgpd/noticias/escape-armadilhas-lgpd-lei-geral-de-protecao-de-dados-pessoais)

**Glossário simples (o que cada coisa é, em uma linha)** — base: as fontes acima e as da seção 1
- ROPA / registro das operações: a planilha viva "que dado, de quem, para quê, com que base legal, com quem compartilho, por quanto tempo"; a OneTrust gera do mapa de dados — [OneTrust Data Mapping](https://aem-int.onetrust.com/products/data-mapping-automation)
- RIPD: o relatório de risco de um tratamento, um por projeto/processo — [Modelo de RIPD v1.0](https://www.gov.br/governodigital/pt-br/privacidade-e-seguranca/ppsi-2.0/arquivos/modelo-de-ripd-v1-0-31072026.pdf)
- DSAR / atendimento ao titular: entrada do pedido, verificação de identidade, busca dos dados, tarja, resposta — [OneTrust Privacy Rights](https://aem-int.onetrust.com/products/privacy-rights-automation)
- Consentimento: registro com data, hora, canal, local e finalidade, revogável pelo titular — [Privacy Tools Consent](https://www.privacytools.com.br/en/consent-management/)
- Descoberta de dado sensível com confiança: padrão + validação + contexto → nível de confiança — [MS Learn Brazil CPF](https://learn.microsoft.com/en-gb/purview/sit-defn-brazil-cpf-number)
- Placar de maturidade e ações de melhoria: pontos por ação concluída e testada — [MS Learn improvement actions](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)
- Retenção: apagar quando a finalidade acaba; bloquear enquanto houver obrigação legal de guarda (ex.: 6 meses de residência + 10 anos de retenção no exemplo SAP) — [SAP webinar ILM](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/231214_data_pivacy_and_protection_with_sap_information_lifecycle_management.pdf)
- Registro de operadores/fornecedores: avaliações de fornecedor com modelos e sinalização de risco, ligadas ao mapa — [OneTrust LGPD (pt)](https://www.onetrust.com/pt/solutions/brazil-lgpd-compliance/)

### Inferences
- O relógio de incidente precisa de calendário de dias úteis (feriados nacionais) e de um campo "data de ciência", distinto da data do evento; e do status "agente de pequeno porte" no cadastro do controlador para dobrar o prazo.
- O relógio do titular (15 dias corridos, art. 19) é diferente do de incidente (dias úteis); o produto não deve usar a mesma regra para os dois.

### Gaps
- Não li o texto integral da Res. 15/2024 nem o art. 37 (registro das operações) diretamente nesta rodada; os detalhes vêm de análises jurídicas.
- Não confirmei se o regulamento de direitos dos titulares da ANPD foi publicado até nov/2026 (a última fonte achada, de 2025, diz que estava pendente).
- Não achei o modelo oficial de RIPD da própria ANPD (só o do governo federal, que a cita).

## 4. SAP: como as plataformas se ligam (ou não) ao dado SAP, e o que o SAP já faz (IRF, ILM, RAL, UI masking)

### Takeaway
As plataformas globais tocam o SAP pelo banco (HANA/ASE) ou por metadado (Purview), não pelo significado de negócio do objeto SAP (parceiro, fornecedor, empregado, finalidade). O próprio SAP tem as peças (IRF para relatório do titular, ILM para bloqueio/eliminação, RAL e UI Data Protection para log e máscara), mas cada uma é técnica, configurada à parte, algumas são add-on pago, e não há a camada do DPO (ROPA, RIPD, prazos, placar) por cima delas. Esse vão é o espaço do produto.

### Cited Findings

**Conectores das plataformas**
- Purview Data Map para S/4HANA: extrai metadado técnico (instância, componentes, pacotes, tabelas com campos/chaves/índices, views, transações, programas, classes, grupos e módulos de função, domínios com valores, elementos de dados) e linhagem estática entre tabelas e views; só scan completo (sem incremental nem escopado) — [MS Learn SAP S/4HANA source](https://learn.microsoft.com/en-us/purview/register-scan-saps4hana-source)
- Pré-requisitos do Purview no S/4: runtime auto-hospedado, JDK 11, SAP JCo 3.0, SAP .NET Connector, portas 32NN/33NN, recomendação de máquina com pelo menos 128 GB de RAM, e criar no SAP o módulo de função Z_MITI_DOWNLOAD (precisa de desenvolvedor ABAP); só autenticação básica (SNC opcional) — [MS Learn SAP S/4HANA source](https://learn.microsoft.com/en-us/purview/register-scan-saps4hana-source)
- Limitação: objeto apagado no SAP não sai do catálogo no scan seguinte — [MS Learn SAP S/4HANA source](https://learn.microsoft.com/en-us/purview/register-scan-saps4hana-source)
- A parte de governança de dados do Purview (Unified Catalog/Data Map clássico) está sendo aposentada, consolidada no Microsoft Fabric; novas contas não podem ser criadas e o existente fica em manutenção até 12/11/2027; segurança e compliance do Purview não são afetados — [MS Learn SAP S/4HANA source (aviso no topo)](https://learn.microsoft.com/en-us/purview/register-scan-saps4hana-source)
- OneTrust: conectores para SAP HANA, SAP Sybase e SAP Gigya (DataDiscovery + Data Mapping Automation); não achei conector para o ERP S/4 em si — [SAPinsider](https://sapinsider.org/blogs/onetrust-extends-privacy-controls-across-sap-hana-sybase-and-gigya/); [OneTrust SAP HANA](https://www.onetrust.com/integrations/sap-hana/)
- BigID: descoberta por conteúdo no HANA, acesso só leitura — [BigID SAP HANA](https://bigid.com/data-coverage/sap-hana/)
- Securiti: conector SAP ECC para fluxos de DSR — [Securiti SAP ECC](https://securiti.ai/connectors/sap-ecc)

**Peças nativas do SAP**
- IRF (Information Retrieval Framework, componente SAP NetWeaver): busca entre aplicações dos dados pessoais de um titular — [SAP blog, DPP in S/4HANA](https://blogs.sap.com/2019/01/01/data-protection-and-privacy-in-s4-hana/)
- IRF: atividade de customizing "Maintain Purposes" (finalidades) no IMG de Data Protection; log de geração registra quais tabelas, campos e ligações entraram no modelo — [SAP What's New ABAP Platform](https://help.sap.com/doc/34796706f38646f68d51a0fa0d4636e4/100/en-US/3961de6cacf04eaa882199bf2123e295.html)
- "Data Subject Search" gera relatório com todos os dados pessoais do titular disponíveis na aplicação; o relatório só traz campos marcados como dado pessoal, configuráveis para incluir/excluir — [SAP KBA 2628452](https://userapps.support.sap.com/sap/support/knowledge/en/2628452); [SAP KBA 2653996](https://userapps.support.sap.com/sap/support/knowledge/en/2653996)
- ILM bloqueio e eliminação: apaga quando a finalidade termina; se há obrigação legal, bloqueia (só autorizados veem) até a eliminação final — [SAP blog GDPR ILM](https://blogs.sap.com/2018/05/22/comply-with-gdpr-requirement-using-sap-information-lifecycle-management/); [SAP webinar ILM](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/231214_data_pivacy_and_protection_with_sap_information_lifecycle_management.pdf)
- Dado bloqueado não é pesquisável, e um objeto não é encontrado buscando por dado bloqueado (efeito colateral para atender o titular) — [SAP blog GDPR ILM](https://blogs.sap.com/2018/05/22/comply-with-gdpr-requirement-using-sap-information-lifecycle-management/)
- Bloqueio de arquivo (archive) só funciona com as configurações das notas 2169333 e 2167473 — [SAP Press, delete data with ILM](https://blog.sap-press.com/how-to-delete-data-with-sap-ilm)
- Parceiro de negócio bloqueado pode ser desbloqueado sob pedido, com aprovação de usuário autorizado; eliminação após o fim da retenção — [SAP Help, BP blocking](https://help.sap.com/saphelp_sfin100/helpdata/en/32/b45853b2dc7425e10000000a44176d/content.htm)
- Nota de recomendação de release para ILM em proteção de dados: 2590321 — [SAP webinar ILM](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/231214_data_pivacy_and_protection_with_sap_information_lifecycle_management.pdf)
- SAP posiciona o ILM no Brasil como apoio à privacidade do consumidor — [SAP ILM Brasil](https://www.sap.com/brazil/products/technology-platform/information-lifecycle-management.html)
- UI Data Protection Masking: máscara, limpa ou desabilita campos para usuário não autorizado, configurado por campo (escopo, padrão, ativação, papel que vê o valor); acontece na exibição, o banco não muda — [SAP UI Data Protection Masking](https://www.sap.com/products/financial-management/ui-data-protection-masking.html); [SAP blog general info](https://blogs.sap.com/2019/05/06/general-information-ui-masking-solution/)
- UI Data Protection Logging: log de acesso na camada de UI com alerta e análise em tempo real; níveis completo, básico e condicional — [SAP webinar insider threats](https://assets.dm.ux.sap.com/webinars/sap-user-groups-k4u/pdfs/220317_how_to_better_protect_your_crown_jewel_data_assets_from_insider_threats.pdf); [SAP blog 2011 features](https://blogs.sap.com/2020/11/27/ui-data-protection-masking-and-logging-2011-new-feature-overview/)
- Máscara e log são add-ons (ex.: UIMGW 100 e UIMUI5 100 para Fiori); preço sob consulta — [SAP blog Fiori masking](https://blogs.sap.com/2020/01/08/field-masking-for-sapui5-role-based-masking-scenario-in-shop-app-of-sapui5/); [SAP UI masking page](https://www.sap.com/products/financial-management/ui-data-protection-masking.html)
- SAP Data Privacy Integration (serviço BTP para pedidos de privacidade) existe, mas a página retornou 403 nesta pesquisa — [SAP Data Privacy Integration](https://www.sap.com/latinamerica/products/technology-platform/data-privacy-integration.html); [SAP Data Subject Rights (2025)](https://www.sap.com/brazil/documents/2025/05/5a36e0c2-067f-0010-bca6-c68f7e60039b.html)

### Inferences
- Lacunas que o produto dentro do S/4 pode fechar, e que nenhum dos citados fecha:
  1. ROPA gerado do próprio SAP: processos e finalidades do IRF/ILM (finalidades, regras de residência e retenção) viram linhas do registro das operações, em vez de questionário. Purview só vê tabela e campo; OneTrust vê o banco.
  2. Descoberta com confiança "à moda Purview" sobre DDIC: padrão + dígito verificador (CPF/CNPJ) + contexto do campo (elemento de dados, texto do domínio), sem copiar dado para fora do S/4 e sem runtime de 128 GB.
  3. Atendimento ao titular com relógio de 15 dias que chama o relatório do IRF e mostra o que está bloqueado no ILM (porque dado bloqueado não aparece na busca normal).
  4. Placar de maturidade com teste automático por sinal do S/4: RAL ativo nos campos sensíveis, máscara configurada, regra ILM para o objeto, BP com bloqueio. Equivalente ao "automatic testing" do Compliance Manager.
  5. Incidente com relógio de 3 dias úteis e complemento de 20 dias úteis, puxando do RAL/log quem leu o dado.
- Conferir no S/4 da RIEVO (fora desta pesquisa) quais dessas peças estão instaladas (IRF, ILM, RAL, UI masking) antes de prometer o sinal automático.

### Gaps
- Não consegui ler a página do SAP Data Privacy Integration (403); suas funções ficam sem confirmação.
- Licenciamento do RAL (Read Access Logging, que é do NetWeaver) versus UI Data Protection Logging: não achei termo explícito.
- Não confirmei se BigID ou OneTrust fazem DSAR contra o S/4 (camada de aplicação) em vez do banco.
- Não achei detalhe de como o IRF trata dados arquivados nem de quanto esforço de configuração ele exige por módulo.

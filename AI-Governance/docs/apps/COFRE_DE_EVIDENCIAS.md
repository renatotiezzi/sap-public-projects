# Cofre de Evidências por dentro

25/11/2026 · Pesquisa para o app **Cofre de Evidências** ("Consigo provar?") do AI Governance for SAP · Entregável: A025

> **Como ler as marcas.** **[Fato]** é texto de norma, de lei, de RFC ou de documentação oficial (SAP Help, SAP Learning, Microsoft Learn). **[Fonte de fornecedor]** é documentação ou material de um fornecedor ou de uma consultoria (Vanta, Drata, SCF, BDO, KPMG, Compact, Turnkey): diz o que o fornecedor afirma. **[Fórum]** é SAP Community, blog técnico, artigo não revisado ou avaliação de usuário. **[Inferência]** é a minha leitura, sem uma fonte que a confirme. Quando a marca vem de um trecho de busca e não da página lida inteira, isso está dito. A complexidade vai em baixa, média ou alta, sem estimativa de horas ([a decisão](../decisoes/2026-11-25-sem-estimativa-de-horas-a-complexidade-no-lugar.md)).
>
> **Limite desta pesquisa.** O orçamento de buscas da sessão acabou antes do fim. Ficaram sem conferência no texto original: o número do artigo da Res. ANPD 15/2024 que fixa os 5 anos, o requisito 10.5.1 do PCI DSS, o texto integral da PCAOB AS 1105 (o site recusou a leitura) e a Res. BCB 85/538 consolidada. Cada um está marcado como lacuna onde aparece.

## Em uma página

**Dá para fazer quase tudo dentro do S/4, com peças que o próprio SAP já tem.** A evidência nasce no sistema auditado, fica numa tabela que só aceita inclusão e é encadeada por hash. A trava vem da assinatura do período, e o auditor lê pelo launchpad do cliente. Nenhuma parte pede um produto novo da SAP. Duas partes dependem do que o cliente tem: o **arquivamento em mídia que não se regrava** (SAP ILM com armazenamento certificado) e a **assinatura de PDF pelo Adobe Document Services**.

O mercado converge num ciclo de cinco passos: coletar a prova, ligá-la a um controle e a várias normas, ter alguém diferente que a valida, travá-la depois do veredito ou da assinatura e abrir uma janela de leitura para o auditor. O SAP Process Control faz a assinatura de baixo para cima, até o CEO e o CFO, e depois dela "no more changes are permitted for this timeframe" ([SAP Help](https://help.sap.com/doc/e2b9d153e8b34208e10000000a174cb4/1503%20SP%206/en-US/c6b9d153e8b34208e10000000a174cb4.html)) [Fato]. No Microsoft Purview Compliance Manager, a evidência não pode mais ser apagada depois que a ação recebe Passed, Failed ou Out of scope, e há um papel de avaliador que edita mas não cria avaliações ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato]. Na Vanta e na Drata, o auditor entra num portal com o período da auditoria e aprova ou sinaliza cada evidência ([Vanta](https://help.vanta.com/en/articles/11345844-how-will-your-auditor-use-vanta)) [Fonte de fornecedor].

**O que o auditor cobra é IPE** (*information produced by the entity*, a informação gerada pela empresa que o auditor usa como prova). A PCAOB AS 1105 manda testar a exatidão e a completude dessa informação, ou os controles sobre ela, incluindo os ITGC ([PCAOB](https://pcaobus.org/oversight/standards/auditing-standards/details/AS1105), trecho de busca) [Fato]. Por isso a nossa evidência guarda a consulta, os parâmetros, a hora em UTC, a contagem de linhas e o hash do conteúdo, e não um print de tela.

**A integridade dentro do ABAP tem três camadas.** A primeira é a tabela de só inclusão, cujas linhas só a nossa classe grava. A segunda é a cadeia de hash, feita com `CL_ABAP_MESSAGE_DIGEST` e SHA-256. A terceira é uma âncora diária assinada pela SSF com a PSE do STRUST e, se o cliente aceitar, carimbada por uma autoridade de tempo pelo RFC 3161, que só recebe o hash. A cadeia torna a adulteração **detectável, não impossível**: quem tem acesso direto ao banco pode reescrever tudo, e só uma âncora guardada fora pega isso ([DEV Community](https://dev.to/137foundry/how-to-add-tamper-evidence-to-an-existing-audit-table-17f1)) [Fórum]. A própria SAP faz o mesmo no Security Audit Log, com o formato de proteção de integridade por HMAC (`rsau/integrity`) ([SAP Technical Guru](https://www.saptechnicalguru.com/tag/integrity-protection/)) [Fórum].

**A ligação "uma evidência, várias normas" tem método público.** O Secure Controls Framework (SCF) usa o STRM da NIST IR 8477, com cinco tipos de relação (igual, subconjunto, superconjunto, interseção, nenhuma) e uma força de 1 a 10, e publica mapas para a LGPD e o AI Act ([SCF](https://securecontrolsframework.com/set-theory-relationship-mapping-strm)) [Fonte de fornecedor]. Não encontrei um mapa público e oficial que ligue ao mesmo tempo ISO 27001, SOX, LGPD, ISO 42001 e AI Act. O mapa do produto terá de ser nosso, com a origem de cada ligação.

**A retenção não é "5 anos para tudo".** O AI Act pede pelo menos 6 meses para os logs do sistema de alto risco, no art. 26(6) para quem usa e no art. 19 para quem fornece ([AI Act art. 26](https://artificialintelligenceact.eu/article/26/)) [Fato]. A Res. CMN 4.893 pede 5 anos para documentos listados no art. 23, entre eles o relatório anual. Para as trilhas de auditoria, a alteração de dezembro de 2025 (Res. CMN 5.274) pede um tempo de retenção "de acordo com o tipo de processamento" e a "retenção segura das trilhas de auditoria" ([Voto CMN 88/2025](https://normativos.bcb.gov.br/Votos/CMN/202588/Voto_do_CMN_88_2025.pdf)) [Fato]. A ANPD pede o registro dos incidentes por pelo menos 5 anos ([ANPD](https://www.gov.br/anpd/pt-br/assuntos/noticias/anpd-aprova-o-regulamento-de-comunicacao-de-incidente-de-seguranca)) [Fato]. Os 7 anos da SOX valem para os papéis de trabalho do **auditor**, não para o log da empresa ([17 CFR 210.2-06](https://www.law.cornell.edu/cfr/text/17/210.2-06)) [Fato]. E o nosso log guarda dado pessoal, então também precisa de um **prazo máximo** e de eliminação (LGPD, art. 16) ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)) [Fato].

**O veredito:** 11 peças viáveis. Seis são de complexidade baixa ou média sem dependência do cliente: a lista por controle, a validação separada, a atestação, a assinatura do período, o acesso de leitura do auditor e o registro do que ele viu. Três são médias e dependem de uma escolha do Renato: o pacote assinado, a âncora com carimbo de tempo e o resumo escrito pela IA. Duas são altas ou dependem do cliente: a retenção em mídia WORM pelo ILM e a assinatura de PDF pelo ADS. **O primeiro passo é corrigir o que já existe:** hoje o INSERT da `ZAIG_CHAMADA` não confere o `sy-subrc` ([auditoria de produto](../AUDITORIA_DE_PRODUTO.md)), e uma cadeia de hash sobre um log que perde linhas em silêncio prova pouco.

---

## 1. Como o mercado trata a evidência e o que o auditor espera

### O que cada um faz

| Produto | Evidência | Validação e trava | Várias normas | O auditor |
|---|---|---|---|---|
| **SAP Process Control** | Registra a prova de teste e os problemas encontrados, nos testes manuais, semiautomáticos e automáticos, com "a full audit-trail and log of performed test steps, including documented sign-offs" ([Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)) [Fonte de fornecedor] | Autoavaliação e avaliação de desenho feitas pelo dono; o teste de efetividade feito por terceiros independentes; o revisor é opcional; a falha obriga a abrir um problema; quem é dono da correção não fecha o próprio problema ([SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments)) [Fato]. A assinatura do período sobe de baixo para cima até o CEO e o CFO; os problemas abertos passam ao período seguinte; o assinante comenta cada problema relevante ([SAP Help](https://help.sap.com/doc/e2b9d153e8b34208e10000000a174cb4/1503%20SP%206/en-US/c6b9d153e8b34208e10000000a174cb4.html)) [Fato] | O Multiple Compliance Framework testa uma vez o controle que atende duas normas e compartilha o resultado ([SAPinsider](https://sapinsider.org/manage-multiple-compliance-initiatives-using-the-multicompliance-framework-in-sap-process-control-10-0/)) [Fonte de fornecedor] | Alguns auditores usam a descrição do controle e a evidência do Process Control nos seus procedimentos ([Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)) [Fonte de fornecedor] |
| **SAP Audit Management** | Anexos e links sustentam os achados ([SAP Learning](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/processing-open-findings)) [Fato] | O achado só fecha quando todos os planos de ação abertos estão num status final ([SAP Learning](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/processing-open-findings)) [Fato] | Do achado nasce um problema no Process Control, por conector ([SAP Learning](https://learning.sap.com/courses/exploring-key-features-of-sap-audit-management/processing-open-findings)) [Fato] | O GRC 2026 prevê resumos do relatório de auditoria pelo Joule, feitos dos papéis de trabalho e dos achados ([Turnkey](https://www.turnkeyconsulting.com/resources/blog/sap-grc-2026-faq)) [Fonte de fornecedor] |
| **Microsoft Purview Compliance Manager** | Arquivos e links na aba Evidence; o leitor vê, só quem edita sobe ou apaga ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato] | Com o status Passed, Failed ou Out of scope, "evidence files and links can no longer be deleted"; o avaliador valida e escolhe o status ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato]. O papel Assessor edita dados mas não cria avaliações, e o acesso pode ser dado a uma avaliação só ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-setup)) [Fato] | A ação comum sincroniza entre as avaliações do mesmo grupo: "implement one improvement action and meet several requirements across multiple regulations" ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato] | O histórico de testes sai em Excel ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato] |
| **Vanta** | A evidência fica "Ready for audit"; o documento editado depois volta a rascunho e some da vista do auditor até ser marcado completo de novo ([Vanta](https://help.vanta.com/en/articles/11345427-audit-evidence)) [Fonte de fornecedor] | O auditor aprova, sinaliza ou marca N/A; a evidência fora do período de observação vira N/A ([Vanta](https://help.vanta.com/en/articles/11345427-audit-evidence)) [Fonte de fornecedor] | O auditor pode remapear evidência, mas "cannot add or delete controls" ([Vanta](https://help.vanta.com/en/articles/11345844-how-will-your-auditor-use-vanta)) [Fonte de fornecedor] | Vê só o que o cliente compartilhou, dentro do período; comenta cada evidência; exporta a lista ([Vanta](https://help.vanta.com/en/articles/11345844-how-will-your-auditor-use-vanta)) [Fonte de fornecedor]. A vista do auditor não muda depois de criada a auditoria ([Vanta, audits page](https://help.vanta.com/en/articles/11345472-audits-page), trecho de busca) [Fonte de fornecedor] |
| **Drata** | O pacote de evidência por controle sai do portal ([Drata](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience)) [Fonte de fornecedor] | A ajuda chama o acesso de "somente leitura", mas o auditor muda o status da auditoria e apaga pedidos ([Drata](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience)) [Fonte de fornecedor] | O controle do DCF é mapeado aos requisitos de cada framework; o mesmo log de revisão de acesso atende SOC 2 e ISO 27001 só se for mapeado explicitamente (trecho de busca, sem página confirmada) [Fonte de fornecedor] | Portal próprio; o auditor pede evidência e vê os mesmos pedidos que o cliente ([Drata](https://help.drata.com/en/articles/15266741-what-auditors-can-see-in-audit-hub-new-experience)) [Fonte de fornecedor] |
| **Optro (ex-AuditBoard)** | "Every agent action, decision, model entry, and evidence trail is fully logged, cited, and audit-ready" ([TechNode](https://technode.global/?p=995269)) [Fonte de fornecedor] | — | Agentes coletam evidência entre frameworks ([TechNode](https://technode.global/?p=995269)) [Fonte de fornecedor] | Usuários citam o pedido de evidência (PBC, *provided by client*, a lista do que o auditor pede ao cliente) como uma das funções úteis ([GetApp](https://www.getapp.com/finance-accounting-software/a/soxhub/reviews/?rq=risk)) [Fórum] |

O fluxo de trabalho do Process Control mostra um risco que vale para nós. Apagar ou redirecionar uma tarefa presa "must be performed with utmost care", e o erro tem "a large impact on compliance evidence" ([Compact](https://www.compact.nl/articles/a-practical-view-on-sap-process-control/)) [Fonte de fornecedor]. A mesma fonte avisa que uma checagem diária só testa o valor uma vez por dia, e recomenda olhar o log de mudança para provar que o controle operou no período inteiro [Fonte de fornecedor]. Desfazer uma assinatura no Process Control, segundo respostas antigas da comunidade, só se faz limpando as tabelas de assinatura, com um programa que não serve para produção ([SAP Community, 2011](https://archive.sap.com/discussions/thread/2045243); [2012](https://archive.sap.com/discussions/thread/3231960)) [Fórum].

### O que o auditor espera da evidência

- **Exatidão e completude da IPE.** Ao usar informação produzida pela empresa, o auditor tem de testar "the accuracy and completeness of the information, or test the controls over the accuracy and completeness of that information, including, where applicable, information technology general controls" ([PCAOB AS 1105](https://pcaobus.org/oversight/standards/auditing-standards/details/AS1105), trecho de busca) [Fato]. A equipe da PCAOB viu deficiência nesse teste em cerca de 17% das auditorias inspecionadas em 2021 e 2022 ([PCAOB](https://pcaobus.org/news-events/news-releases/news-release-detail/pcaob-staff-report-shares-observations-to-help-auditors-with-testing-of-information-produced-by-companies-and-external-sources), trecho de busca) [Fato].
- **O processo da empresa.** A KPMG diz que a gestão precisa de um processo para confirmar que relatórios, planilhas e quadros usados nos controles estão completos e exatos, e que as inspeções recentes pedem mais prova de que a empresa faz e documenta os seus procedimentos ([KPMG](https://kpmg.com/us/en/articles/2023/ipe-audits-inspections.html)) [Fonte de fornecedor].
- **O inventário da IPE.** A BDO recomenda manter, para cada IPE, o dono, o sistema de origem, o nome do relatório, os parâmetros e a evidência guardada, e saber se houve manipulação depois da extração, por exemplo em Excel ([BDO](https://www.bdo.com/insights/assurance/it-audit-considerations-for-information-produced-by-the-entity-ipe)) [Fonte de fornecedor].
- **Gerada pelo sistema, com o que a reproduz.** [Inferência] Juntando as três fontes: a evidência gerada pelo sistema, com a consulta, os parâmetros, a hora, a contagem e um hash, é mais forte que um print, porque o auditor consegue reexecutá-la e conferir que não foi editada depois. O print continua útil para mostrar uma tela de configuração, mas não prova completude.

### Lacunas

- Não encontrei um texto de uma Big Four que diga "print contra relatório" com essas palavras. A preferência pelo relatório reproduzível é [Inferência].
- A página da Workiva (BusinessWire) recusou a leitura. O que o catálogo diz dela não foi conferido aqui.
- O "instantâneo da evidência na hora da amostragem" da Drata veio de um trecho de busca que não consegui ligar a uma página.

---

## 2. Imutabilidade e integridade dentro do SAP

### As opções, uma a uma

| Opção | O que é | O que garante | O que não garante | Marca |
|---|---|---|---|---|
| **Tabela de só inclusão** | Tabela Z com manutenção bloqueada no SE11, gravada só pela classe do cofre, com um objeto de autorização próprio sem as atividades de mudar e apagar | Que nenhum usuário de negócio, nem o SE16N com o S_TABU_DIS fechado, mude a linha | Que o Basis, o depurador ou o acesso direto ao banco não mudem | [Inferência] (desenho padrão de autorização ABAP) |
| **Cadeia de hash** | Cada linha guarda o hash SHA-256 do seu conteúdo somado ao hash da linha anterior | Que mudar ou apagar uma linha no meio quebre a cadeia, e que um job que recalcula a cadeia ache onde | Reescrever a tabela inteira; para isso é preciso uma âncora fora da tabela. A cadeia simples, sem chave, pode ser refeita por quem escreve na tabela ([DEV Community](https://dev.to/137foundry/how-to-add-tamper-evidence-to-an-existing-audit-table-17f1)) | [Fórum] |
| **Hash no ABAP** | `CL_ABAP_MESSAGE_DIGEST` (hash) e `CL_ABAP_HMAC` (hash com chave); a família SHA-2 entra pela nota 1410294 ([SAP Community](https://answers.sap.com/questions/113669/clabapmessagedigestcalculatehashforchar.html)) | O cálculo dentro do próprio SAP, sem biblioteca externa | — | [Fórum] |
| **Assinatura SSF com PSE** | SSF (*Secure Store and Forward*, a camada de criptografia do ABAP) assina em PKCS#7 com `SSF_KRN_SIGN` e verifica com `SSF_KRN_VERIFY`, usando a chave de uma PSE (*Personal Security Environment*, o cofre de chave e certificado) cuidada no STRUST e registrada para a aplicação no SSFA ([SAP Help](https://help.sap.com/SAPhelp_nw73/helpdata/en/4e/b103da37c125afe10000000a42189b/content.htm); [SAP Community](https://archive.sap.com/discussions/thread/1319529)) | Que a âncora e o pacote foram emitidos por aquele sistema e não mudaram | Que o administrador, que acessa a PSE, não assine outra coisa | [Fato] e [Fórum] |
| **Carimbo de tempo RFC 3161** | O cliente manda à autoridade de tempo (TSA) só o hash e recebe um token assinado que liga o hash a uma hora confiável ([RFC 3161](https://www.rfc-editor.org/rfc/rfc3161)) | Que a âncora existia naquela hora, provado por um terceiro | — | [Fato]. Não achei um cliente de TSA pronto no ABAP; montá-lo com o cliente HTTP e a verificação SSF é [Inferência] |
| **Proteção do Security Audit Log** | O parâmetro `rsau/integrity`, a chave HMAC no RSAU_ADMIN e a checagem de integridade dos arquivos, que pode rodar em lote pelo RSAU_FILE_ADMIN (nota 2033317) ([SAP Technical Guru](https://www.saptechnicalguru.com/tag/integrity-protection/)) | Que os arquivos do SAL não foram mudados | Não cobre as nossas tabelas; serve de precedente e de sinal ("o SAL do cliente está protegido?") | [Fórum] |
| **SAP ILM e armazenamento WORM** | A regra de retenção vale dentro do sistema e no ILM store; o objeto ILM liga-se a um objeto de arquivamento, que pode ser Z; a regra só existe para objetos numa área de auditoria ativa; a mudança da regra só vale para as novas execuções de gravação ([SAP Help](https://help.sap.com/doc/82fcdd5321e8424de10000000a174cb4/3.6/en-US/1d2fa871b22749eaa3faf4f406247901.html); [SAP Community](https://answers.sap.com/questions/440233/ilm-with-cutomer-archiving-object.html)) | O armazenamento "ILM-aware" recebe os metadados e age conforme as regras, e o fornecedor pode ter certificação da SAP; a retenção legal (*legal hold*) protege o dado no banco e no ILM store mesmo depois de vencido ([SAP Help](https://help.sap.com/saphelp_qim100/helpdata/en/09/ec83476f0942bcaea4481bc02ddf23/content.htm); [T-Systems](https://docs.imagemaster.t-systems.com/9141/Content/ERP-SM/SAP_ILM_Integration.htm)) | Depende do ILM e do armazenamento do cliente | [Fato] e [Fonte de fornecedor] |
| **Documento de modificação** | O registro padrão de mudança (CDHDR e CDPOS) por um objeto criado no SCDO | Quem mudou o mapa das normas e a política de retenção, e quando | Não protege contra quem apaga o próprio registro | [Inferência] (mecanismo padrão, sem fonte lida nesta pesquisa) |
| **Tabela versionada do HANA** | A tabela com versão do sistema tem uma tabela de histórico onde caem todas as mudanças ([SAP Community](https://blogs.sap.com/2020/02/25/implementing-system-versioning-and-time-travel-data-handling-scenarios-in-sap-hana-2.0/), trecho de busca) | O histórico de cada linha | Não achei fonte que diga se o dono do esquema pode mexer no histórico; há uma KBA sobre a retenção do histórico ([KBA 3616743](https://userapps.support.sap.com/sap/support/knowledge/en/3616743)) | [Fórum] |
| **Política de auditoria do HANA** | Uma política que registra UPDATE, DELETE e DROP TABLE numa tabela específica ([KBA 3235715](https://userapps.support.sap.com/sap/support/knowledge/en/3235715), só o título) | Que a mudança feita direto no banco deixe um rastro fora do ABAP | É configuração do Basis do cliente, não nossa | [Fato] (só o título) |

### O desenho recomendado

[Inferência] Juntando as peças, a integridade fica em quatro camadas, e cada uma pega o que a anterior não pega:

1. **Só a classe grava.** As tabelas do cofre são de só inclusão. A manutenção fica bloqueada no SE11, e o objeto de autorização `ZAIG_EV` libera só criar (01) e exibir (03). Corrige-se antes o INSERT que não confere o `sy-subrc` na `ZAIG_CHAMADA`. Complexidade baixa.
2. **A cadeia em blocos.** Encadear linha a linha obriga uma trava a cada chamada da IA e pesa no caminho da porta. A saída é um job de poucos em poucos minutos que fecha um bloco das linhas novas: calcula a raiz de Merkle do bloco (o hash que resume todos os hashes dele) e a encadeia à raiz do bloco anterior. A linha guarda o próprio hash e o número do bloco. Complexidade média.
3. **A âncora diária, assinada.** Uma vez por dia, a raiz do último bloco é assinada pela SSF com a PSE do cofre e guardada. Com o aceite do cliente, recebe também o carimbo RFC 3161, que só manda o hash para fora. A âncora sai do sistema: entra no pacote do auditor e pode ser mandada a um destino que o cliente escolher. É ela que pega a reescrita da tabela inteira. Complexidade média.
4. **A conferência que roda.** Um job recalcula a cadeia e confere as assinaturas, e o resultado vira o selo "cadeia íntegra até ..." na tela inicial. A quebra vira um caso no Raio-X e uma pendência na Central de Ação. A cadeia que ninguém confere não serve ([DEV Community](https://dev.to/137foundry/how-to-add-tamper-evidence-to-an-existing-audit-table-17f1)) [Fórum]. Complexidade baixa.

O ILM e o WORM entram como **opção do cliente**, e não como a base, porque dependem de licença e de infraestrutura dele. A eliminação pela LGPD quebra uma cadeia ingênua ([DEV Community](https://dev.to/137foundry/how-to-add-tamper-evidence-to-an-existing-audit-table-17f1)) [Fórum]. Por isso, a linha eliminada deixa no lugar um **marco de eliminação** com o hash antigo, a data e o motivo [Inferência]: a cadeia continua conferível e o dado pessoal sai.

[A ESCLARECER: a decisão de 25/11 diz "nada de cofre de cripto". Pelo contexto, ela fala de esconder o código do produto, e não de assinar a evidência. Confirmar com o Renato que hash e assinatura da evidência estão fora daquela decisão.]

### Lacunas

- Não encontrei, em fórum SAP, uma discussão de como provar a um auditor que uma tabela Z de log não foi mudada. O desenho acima junta fontes gerais e o precedente do SAL.
- Não confirmei se o dicionário ABAP aceita tabela versionada do HANA. Uso por SQL nativo é possível em tese, mas não é a base.
- Não confirmei se o SAP ILM exige uma licença à parte no S/4 do cliente.

---

## 3. Gerar, assinar e entregar o pacote, e o acesso do auditor

### As peças

| Peça | Como se faz no ABAP | Marca |
|---|---|---|
| **ZIP** | `CL_ABAP_ZIP` lê e grava ZIP desde a versão 6.40 ([tutorial](https://wechris.github.io/tips-tutorials/sap/abap/zip/2018/02/20/How-to-zip-files-with-CL_ABAP_ZIP)) | [Fórum] |
| **Excel** | O abap2xlsx é aberto, com licença Apache 2, instalado pelo abapGit, e usa o `CL_ABAP_ZIP` por baixo ([GitHub](https://www.github.com/abap2xlsx/abap2xlsx)). Instalar uma biblioteca aberta no S/4 do cliente é uma dependência que o cliente precisa aceitar. Sem ela, o ALV (`CL_SALV_TABLE`) também exporta para XLSX ([Inferência]) | [Fato] e [Inferência] |
| **PDF** | O Adobe Document Services (ADS) gera o PDF pelo Adobe Forms; o objeto de documento PDF tem o `SET_SIGNATURE`, que assina no servidor e "require a secure connection to ADS" ([SAP Help](https://help.sap.com/doc/saphelp_nw74/7.4.16/en-us/4a/a19342acd5007fe10000000a42189c/content.htm)) | [Fato] |
| **Assinatura do pacote** | Assinatura PKCS#7 separada (`.p7s`) do `manifesto.json` (a lista de cada arquivo com o seu hash), pela SSF com a PSE do cofre ([SAP Help](https://help.sap.com/SAPhelp_nw73/helpdata/en/4e/b103da37c125afe10000000a42189b/content.htm)) | [Fato]; o formato do manifesto é [Inferência] |
| **Carimbo do pacote** | O hash do manifesto pode ganhar o token RFC 3161, como a âncora ([RFC 3161](https://www.rfc-editor.org/rfc/rfc3161)) | [Fato] |

[Inferência] **Não dependa do ADS para a prova.** O ADS nem sempre está configurado, e assiná-lo pede conexão segura e credencial. A prova está no manifesto assinado, que vale para qualquer formato. O PDF é a leitura humana: sai pelo ADS quando existe e, sem ele, como uma página HTML dentro do ZIP.

### O pacote, por dentro

[Inferência] Um ZIP por norma, controle e período, gerado em lote (job ou bgRFC) para não travar a tela:

```
pacote-SOX-ITGC-03-2026T4.zip
  LEIA-ME.pdf (ou .html)   o índice: escopo, período, controles, quem validou, a assinatura do período
  manifesto.json           cada arquivo, o seu SHA-256, o bloco e a âncora da cadeia
  manifesto.json.p7s       a assinatura SSF do manifesto
  manifesto.tsr            o carimbo RFC 3161 (se o cliente aceitar)
  certificado.cer          a parte pública da PSE, para conferir a assinatura
  evidencias.xlsx          uma linha por evidência: o controle, a cláusula, a consulta, os parâmetros, a hora UTC, a contagem e o hash
  evidencias/EV-000123.json  o conteúdo de cada evidência
  como-conferir.txt        os passos para o auditor refazer os hashes e conferir a assinatura com o OpenSSL
```

O pacote também vira um registro no cofre, com o seu hash. Assim, o que o auditor baixou fica provado depois.

### O acesso do auditor

| O que | Como | Marca |
|---|---|---|
| **O usuário** | Usuário de diálogo no S/4 do cliente, criado pelo processo de identidade dele, com data de validade igual à janela da auditoria | [Inferência] |
| **O papel** | Um papel PFCG `Z_AIG_AUDITOR` com o catálogo do Cofre no launchpad e o objeto `ZAIG_EV` só com a atividade 03 (exibir), restrito por norma e por período. Segue a ideia do Purview, em que o acesso é dado a uma avaliação ou a uma norma ([Microsoft Learn](https://learn.microsoft.com/en-us/purview/compliance-manager-setup)) | [Inferência] e [Fato] |
| **O espaço** | Um espaço do launchpad só com o Cofre, para o auditor não ver os outros apps | [Inferência] |
| **O que ele pode fazer** | Ler, baixar o pacote, comentar e sinalizar a evidência, como na Vanta ([Vanta](https://help.vanta.com/en/articles/11345844-how-will-your-auditor-use-vanta)). O comentário é uma inclusão nova e nunca muda a evidência | [Fonte de fornecedor] e [Inferência] |
| **O registro do que ele viu** | Cada leitura pelo serviço OData do Cofre grava quem, o quê e quando numa tabela de só inclusão, mostrada ao compliance ("o auditor abriu 42 evidências e baixou 2 pacotes"). O Read Access Logging (RAL, o registro de leitura da SAP) pode cobrir o mesmo serviço, se o cliente o usar ([SAP Community](https://community.sap.com/t5/technology-blogs-by-sap/read-access-logging-in-gateway/ba-p/13410970), fonte já citada no projeto, não relida aqui) | [Inferência] e [Fórum] |

### Lacunas

- A licença SAP do usuário do auditor externo é assunto do contrato do cliente com a SAP. Não pesquisei.
- Não conferi se as KBAs da SAP sobre a assinatura do ADS (assina só a primeira página, erro de credencial) se aplicam à versão do S/4 da RIEVO. Elas aparecem na busca, mas só a prévia é aberta.

---

## 4. A ligação: um controle, várias normas

### O que existe

- **O SCF.** Mapeia mais de 200 leis, regulamentos e frameworks. Usa o STRM (*Set Theory Relationship Mapping*), tirado da NIST IR 8477, com cinco relações (Subset Of, Equal To, Superset Of, Intersects With, No Relationship) e uma força de 1 a 10. A planilha é gratuita, e os mapas STRM saem em PDF gratuito ou em Excel por US$ 25. Lista a LGPD e o AI Act. O rodapé diz "All rights reserved" ([SCF](https://securecontrolsframework.com/set-theory-relationship-mapping-strm)) [Fonte de fornecedor]. Há um mapa STRM para a ISO/IEC 42001:2023 (versão 2024.2) ([SCF](https://content.securecontrolsframework.com/strm/scf-2024-2-iso-42001-2023.pdf)) e um para o AI Act, versão 2026.1 ([SCF](https://content.securecontrolsframework.com/strm/scf-strm-emea-eu-ai-act-2024.pdf)) (trechos de busca) [Fonte de fornecedor].
- **O UCF.** O Unified Compliance Framework é comercial e licenciado. Junta mais de 200 mil obrigações de mais de 800 leis e normas em "common controls", e o mapeamento é feito por pessoas treinadas ([Unified Compliance](https://www.unifiedcompliance.com/commoncontrolshub); [ServiceNow](https://www.servicenow.com/docs/r/yokohama/governance-risk-compliance/policy-and-compliance-management/c_UCF.html)) [Fonte de fornecedor].
- **O NIST OLIR.** O programa de referências informativas da NIST define a forma padrão de dizer como dois documentos se relacionam ([NIST IR 8278r1](https://nvlpubs.nist.gov/nistpubs/ir/2024/NIST.IR.8278r1.pdf)) [Fato]. A NIST publica o cruzamento do AI RMF com a ISO/IEC 42001 ([NIST](https://airc.nist.gov/docs/NIST_AI_RMF_to_ISO_IEC_42001_Crosswalk.pdf)) [Fato].
- **O CSA AI Controls Matrix.** A versão 1.1 mapeia para a ISO 42001 e o AI Act e diz que o AI Act deixa a segurança de infraestrutura quase de fora ([CSA](https://cloudsecurityalliance.org/articles/ai-controls-matrix-v1-1-strengthening-the-foundation-for-trustworthy-ai)) [Fonte de fornecedor].
- **Os produtos.** A Hyperproof chama a ligação de "related requirements" e importa controles de um programa para outro com ela ([Hyperproof](https://intercom.help/hyperproofio/en/articles/14304819-hyperproof-crosswalks)) [Fonte de fornecedor]. O Purview sincroniza a ação comum entre avaliações do mesmo grupo ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato]. O Process Control liga a norma ao requisito e o requisito ao controle ([SAPinsider](https://sapinsider.org/manage-multiple-compliance-initiatives-using-the-multicompliance-framework-in-sap-process-control-10-0/)) [Fonte de fornecedor].

### O que não existe

- Não encontrei um mapa público e oficial que ligue **ISO 27001, SOX, LGPD, ISO 42001 e AI Act** de uma vez. O SCF chega perto, mas o mapa da SOX não aparece na lista que li [Fonte de fornecedor]. E a NIST não tem um mapa da ISO 27001 no catálogo de crosswalks de IA.
- [Inferência] A SOX não traz lista de controles de TI. Os ITGC (acesso, mudança, operação) saem da prática dos auditores e do COSO. O mapa para a SOX é sempre "o que o auditor costuma testar", e precisa da marca [Interpretação] que o catálogo já usa.

### O modelo para o produto

[Inferência] O produto tem o seu catálogo de controles, os controles AIG (por exemplo, "AIG-07: toda ação de IA que muda dado em produção tem um aprovador humano"). Cada um liga-se a cláusulas de várias normas por uma linha de mapa, que guarda:

- a norma, a versão e a cláusula (só o número e um título curto nosso, porque o texto da ISO tem direito autoral);
- a relação do STRM (igual, subconjunto, superconjunto, interseção) e a força;
- a origem: "SCF 2026.1", "nossa leitura" ou "parecer do cliente";
- a força jurídica: [Fato] quando o texto da norma manda, [Interpretação] quando é leitura.

O mapa vai como customizing com versão. A mudança dele gera documento de modificação. O cliente pode acrescentar a sua norma interna. É assim que a tela "uma evidência, várias normas" do catálogo ganha base.

### Lacunas

- Não confirmei a licença de redistribuição do SCF. "All rights reserved" pede a leitura dos termos antes de embutir os mapas no produto.
- Não pesquisei as normas harmonizadas do AI Act (CEN-CENELEC JTC 21), que vão dizer o que conta como presunção de conformidade.

---

## 5. A retenção por norma

| Norma | O que pede | Quem guarda | Prazo | Marca |
|---|---|---|---|---|
| **AI Act, art. 12** | O sistema de alto risco "shall technically allow for the automatic recording of events (logs) over the lifetime of the system" ([AI Act art. 12](https://artificialintelligenceact.eu/article/12/)) | O sistema | Durante a vida dele | [Fato] |
| **AI Act, art. 26(6)** | Quem usa guarda os logs que estão sob o seu controle "for a period appropriate to the intended purpose … of at least six months, unless provided otherwise in applicable Union or national law"; a instituição financeira guarda como parte da documentação da lei financeira ([AI Act art. 26](https://artificialintelligenceact.eu/article/26/)) | Quem usa (*deployer*) | ≥ 6 meses | [Fato] |
| **AI Act, art. 19** | O mesmo mínimo para quem fornece ([AI Act art. 19](https://artificialintelligenceact.eu/article/19/)) | Quem fornece (*provider*) | ≥ 6 meses | [Fato] |
| **Res. CMN 4.893, art. 23** | Ficam à disposição do BCB por cinco anos a política, a ata do conselho, o plano de ação e resposta, o relatório anual do art. 8, os contratos e "os dados, os registros e as informações relativas aos mecanismos de acompanhamento e de controle de que trata o art. 21" ([BCB](https://www.bcb.gov.br/content/about/legislation_norms_docs/CMN_Resolution_No_4,893_2021.pdf); redação do inciso VIII pela [Res. 5.274](https://normativos.bcb.gov.br/Votos/CMN/202588/Voto_do_CMN_88_2025.pdf)) | A instituição | 5 anos | [Fato] |
| **Res. CMN 4.893, art. 3º, § 7º (Res. 5.274/2025)** | A rastreabilidade inclui "trilhas de auditoria do processamento fim a fim", a "definição de tempo de retenção de informações de acordo com o tipo de processamento realizado" e a "retenção segura das trilhas de auditoria" ([Voto CMN 88/2025](https://normativos.bcb.gov.br/Votos/CMN/202588/Voto_do_CMN_88_2025.pdf)) | A instituição | Ela define | [Fato] |
| **Res. CMN 4.893, art. 8º** | O relatório anual tem data-base de 31/12 e vai ao conselho até 31/03 do ano seguinte ([BCB](https://www.bcb.gov.br/content/about/legislation_norms_docs/CMN_Resolution_No_4,893_2021.pdf)) | A instituição | — | [Fato] |
| **Res. BCB 85/2021 (alterada pela 538/2025)** | A versão das instituições de pagamento e das corretoras; a 538 foi publicada em 18/12/2025, com adequação até 01/03/2026 ([Baker McKenzie](https://www.bakermckenzie.com/en/insight/publications/alerts/2025/12/brazil-bcb-and-cmn-establish-additional-cyber-security-requirements)) | A instituição | Não conferido | [Fonte de fornecedor]; o texto consolidado ficou como lacuna |
| **Res. CD/ANPD 15/2024** | Manter "o registro dos incidentes de segurança com dados pessoais por ao menos cinco anos" ([ANPD](https://www.gov.br/anpd/pt-br/assuntos/noticias/anpd-aprova-o-regulamento-de-comunicacao-de-incidente-de-seguranca)) | O controlador | ≥ 5 anos | [Fato]; o número do artigo não foi conferido |
| **LGPD, arts. 15, 16 e 37** | O dado é eliminado depois do fim do tratamento, com a conservação permitida para "cumprimento de obrigação legal ou regulatória"; o controlador mantém o registro das operações ([Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)) | O controlador | Máximo pela finalidade | [Fato] |
| **SOX (lado do auditor)** | O auditor guarda os papéis de trabalho e os documentos da auditoria "for a period of seven years after an accountant concludes an audit or review" ([17 CFR 210.2-06](https://www.law.cornell.edu/cfr/text/17/210.2-06)) | O **auditor** | 7 anos | [Fato] |
| **PCI DSS 10.5.1** | Pelo que se sabe do v4.0, pelo menos 12 meses de histórico de log, com os 3 últimos disponíveis na hora | A empresa | 12 meses | [Inferência], não conferido no texto do PCI SSC |

### O que isso quer dizer para o produto

- [Inferência] **Os "5 anos do BCB" valem com certeza para os documentos do art. 23**, e para as trilhas a norma manda a instituição definir o prazo. Usar 5 anos também para o nosso log, no cliente do BCB, é uma escolha prudente e coerente com o inciso VIII. Mas é uma escolha, e a política de retenção precisa dizer isso.
- [Inferência] O art. 26(6) do AI Act só obriga quando o uso da IA é de alto risco e a lei europeia alcança o cliente. Para a maior parte do uso de IA no SAP de um cliente brasileiro, é referência de boa prática, não obrigação.
- [Inferência] O pacote entregue ao auditor da SOX vira papel de trabalho dele, que o guarda por 7 anos. Do nosso lado, guardar o pacote e a âncora pelo mesmo tempo permite responder a uma pergunta sobre ele mais tarde. Mas o pacote leva dado pessoal, e o prazo dele precisa de uma decisão.
- **A retenção tem mínimo e máximo.** O nosso log guarda quem chamou, o quê e às vezes o dado lido. A política por norma dá o **mínimo** (o maior entre as normas que valem para aquele cliente). A LGPD dá o **máximo**, depois do qual se elimina. A retenção legal (*legal hold*) suspende a eliminação ([SAP Help](https://help.sap.com/saphelp_qim100/helpdata/en/09/ec83476f0942bcaea4481bc02ddf23/content.htm)) [Fato].

### Lacunas

- O artigo da Res. ANPD 15/2024 que fixa os 5 anos (provavelmente o art. 10) não foi conferido no texto: o Diário Oficial não respondeu.
- O PCI DSS 10.5.1 e a PCAOB AS 1215 não foram lidos: o orçamento de buscas acabou e o site da PCAOB recusou a leitura.

---

## 6. O desenho do Cofre

### Os objetos e os estados

[Inferência] Os nomes seguem o prefixo ZAIG e o modelo dos oito objetos do [A025](../../plano/itens/A025-o-modelo-dos-objetos.md). A [decisão da tabela standard primeiro](../decisoes/2026-11-12-tabela-no-sap-a-standard-primeiro-a-z-so-se-for-o-caso.md) vale: o SAP não tem uma tabela standard de evidência fora do GRC, que o cliente pode não ter, então aqui a Z se justifica.

| Objeto | O que guarda | Estados |
|---|---|---|
| `ZAIG_EV_CONTROLE` | O controle AIG: título, dono, frequência, tipo (automático, manual ou atestação), o sinal do SAP que o prova | Ativo, Suspenso |
| `ZAIG_EV_NORMA` | A norma, a versão e a cláusula (número e título curto) | Vigente, Substituída |
| `ZAIG_EV_MAPA` | Controle para cláusula: a relação STRM, a força, a origem, [Fato] ou [Interpretação] | Vigente (versão) |
| `ZAIG_EV_PERIODO` | O período por escopo de norma: de, até, estado | Aberto → Em assinatura → Assinado → (Reaberto como versão nova, com motivo) |
| `ZAIG_EV_EVID` | A evidência: controle, período, tipo, a consulta e os parâmetros, a hora UTC, a contagem, o SHA-256 do conteúdo, o bloco da cadeia, quem coletou, quem validou, o veredito | Coletada → Em validação → Aprovada ou Reprovada → Congelada (período assinado) → Eliminada (marco de eliminação) |
| `ZAIG_EV_CONTEUDO` | O conteúdo da evidência (JSON compactado) ou a referência ao repositório de conteúdo | Segue a evidência |
| `ZAIG_EV_BLOCO` | O bloco da cadeia: a raiz de Merkle, a raiz anterior, a hora | Fechado |
| `ZAIG_EV_ANCORA` | A âncora diária: a raiz, a assinatura SSF, o token RFC 3161 opcional, para onde foi | Emitida, Conferida |
| `ZAIG_EV_ATEST` | A resposta do dono ao questionário: pergunta, resposta, comentário, hash | Respondida |
| `ZAIG_EV_ASSIN` | A assinatura do período: o nível (dono, gestor, diretoria), quem, quando, o comentário, a assinatura SSF do manifesto do período | Pendente → Assinada |
| `ZAIG_EV_PACOTE` | O pacote: escopo, quem gerou, o hash do ZIP, a assinatura, quem baixou | Gerado, Baixado |
| `ZAIG_EV_ACESSO` | O que o auditor abriu e baixou | Só inclusão |
| `ZAIG_EV_RETENCAO` | A política: por norma e categoria de registro, o mínimo, o máximo, a retenção legal | Vigente (versão) |

O registro de cada chamada da IA, a `ZAIG_CHAMADA`, entra na mesma cadeia de blocos. É a evidência mais usada do produto.

### As telas e os fluxos, passo a passo

**1. A entrada do Cofre.** No topo ficam o seletor de norma e de período e o estado do período (Aberto ou Assinado). Ao lado, o **selo da cadeia**: "íntegra até 25/11 03:00; âncora assinada e carimbada". Em seguida, quatro números: controles com evidência no período, evidências aprovadas, à espera de validação e atestações pendentes. No centro fica o diagrama "uma evidência, várias normas" do catálogo. Embaixo, os dois botões: **Gerar o pacote do auditor** e **Assinar o período**.

**2. A lista por controle.** Uma linha por controle AIG, com as normas em etiquetas, o tipo, a última evidência, a saúde em três cores, quem validou e o estado. O filtro por norma mostra só as cláusulas daquela norma e o que cobre cada uma.

**3. A ficha da evidência.** A ficha responde cinco perguntas: o que prova (o controle e as cláusulas), como foi tirada (a consulta, os parâmetros, a hora UTC, a contagem), se está íntegra (o hash, o bloco, a âncora, o resultado da última conferência), quem fez o quê (coletou, validou, veredito, data) e o que o auditor disse (os comentários). O conteúdo aparece em prévia, com o dado pessoal mascarado para quem não tem o papel de ver.

**4. Validar (o avaliador).** O avaliador aprova ou reprova, com motivo. A classe recusa a validação quando quem valida é quem coletou, e no controle automático o coletor é o job, com o dono como responsável. A reprovação abre uma pendência na Central de Ação. Depois do veredito, a evidência não se apaga, como no Purview ([Microsoft Learn](https://learn.microsoft.com/purview/compliance-manager-improvement-actions)) [Fato].

**5. A atestação do dono.** Para o controle manual, o dono recebe uma pendência com um questionário curto ("O controle operou neste trimestre? Houve exceção?"). A resposta grava quem, quando e o hash. A resposta "não" abre uma pendência. O modelo é a autoavaliação do Process Control ([SAP Learning](https://learning.sap.com/courses/discovering-the-key-functionalities-of-sap-process-control/exploring-surveys-and-assessments)) [Fato].

**6. Assinar o período.** A assinatura sobe do dono ao gestor e do gestor à diretoria, como no Process Control ([SAP Help](https://help.sap.com/doc/e2b9d153e8b34208e10000000a174cb4/1503%20SP%206/en-US/c6b9d153e8b34208e10000000a174cb4.html)) [Fato]. Ela pode sair com pendência aberta, mas o assinante comenta cada uma, e as abertas passam ao período seguinte. Ao assinar, a classe monta o **manifesto do período** (todas as evidências e os seus hashes) e o assina pela SSF. O período fica **Assinado** e as evidências, **Congeladas**. Reabrir não muda nada do que existe: cria uma versão nova do período, com o motivo e quem reabriu, e a assinatura antiga continua conferível [Inferência].

**7. Gerar o pacote do auditor.** Escolhem-se a norma, os controles e o período. O pacote é montado em lote (seção 3) e avisa quando fica pronto. Fica no cofre com o seu hash. Por padrão, ninguém manda o pacote por e-mail: o auditor o baixa no launchpad [Inferência].

**8. O auditor no launchpad.** O auditor entra com o papel `Z_AIG_AUDITOR`, no espaço só do Cofre, com o escopo da sua norma e do seu período. Ele lê, baixa, comenta e sinaliza. O compliance vê o que ele abriu e baixou (seção 3).

**9. A retenção.** Uma tela mostra a política por norma (o mínimo, o máximo, a retenção legal) e, para cada categoria, o que vence nos próximos 90 dias. Um job diário elimina o que passou do máximo e não está em retenção legal, e deixa o marco de eliminação na cadeia. A eliminação também é evidência.

**10. O relatório ao conselho.** No cliente do BCB, o relatório anual tem data-base de 31/12 e vai ao conselho até 31/03 ([BCB](https://www.bcb.gov.br/content/about/legislation_norms_docs/CMN_Resolution_No_4,893_2021.pdf)) [Fato]. O produto monta a parte de IA: a nota e a tendência, os incidentes relevantes do período, as pendências vencidas e o resultado das conferências da cadeia. O PDF sai assinado. Ele alimenta os incisos do art. 8º, § 1º, sem substituir o relatório da instituição [Inferência].

**11. O resumo da auditoria pela IA.** O agente do produto escreve o rascunho a partir das evidências e dos achados, e cada frase cita uma evidência pelo identificador e pelo hash (`[EV-000123 · 9f2c…]`). A classe ABAP confere que toda citação existe e está no escopo, e recusa o rascunho que cita o que não existe. Um humano revisa e aprova, e o resumo aprovado vira evidência. O agente é uma identidade do Inventário, sob as mesmas regras ([catálogo](../CATALOGO_DOS_APPS.md)). [A ESCLARECER: os agentes rodam no nosso servidor ([a decisão de 25/11](../decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)). Para o resumo, o servidor recebe os metadados e os achados, e não o conteúdo com dado pessoal. Isso precisa de OK, porque o argumento "a prova não sai do SAP" muda para "a prova não sai; o resumo dela sai".]

### O que roda onde

| Onde | O que |
|---|---|
| **S/4 do cliente (ABAP, pacote ZAIG)** | As tabelas, a classe do cofre, a cadeia, os jobs (bloco, âncora, conferência, retenção, pacote), a assinatura SSF, o serviço OData V4 (RAP) e os apps Fiori no launchpad |
| **Infraestrutura do cliente (opcional)** | A PSE do cofre no STRUST (o certificado pode vir da PKI dele), o ADS para o PDF, o SAP ILM com armazenamento certificado para a guarda longa |
| **Fora (opcional, só o hash)** | A autoridade de tempo do RFC 3161 |
| **O nosso servidor** | Só o agente do resumo, com metadados |

### O veredito por peça

| Peça | Possível? | Complexidade | Depende de |
|---|---|---|---|
| Corrigir o registro que perde linha (`sy-subrc`) | Sim | Baixa | — |
| Tabelas de só inclusão e objeto de autorização | Sim | Baixa | — |
| Cadeia de hash em blocos e conferência | Sim | Média | — |
| Âncora diária assinada pela SSF | Sim | Média | A PSE do cliente no STRUST |
| Carimbo RFC 3161 | Sim, com código nosso | Média | Aceite do cliente e uma TSA |
| Lista por controle e norma, com o mapa | Sim | Média | O conteúdo do mapa (seção 4) |
| Validação separada, com a evidência travada depois | Sim | Baixa | — |
| Atestação do dono | Sim | Baixa | A Central de Ação |
| Assinatura do período, com o manifesto assinado | Sim | Média | A hierarquia de quem assina |
| Pacote ZIP com manifesto assinado e XLSX | Sim | Média | abap2xlsx aceito, ou o ALV |
| PDF assinado pelo ADS | Depende | Média | O ADS configurado com conexão segura |
| Acesso de leitura do auditor e o registro do que viu | Sim | Baixa | O cliente cria o usuário |
| Retenção por norma, com eliminação e marco | Sim | Média | A política decidida |
| Guarda em WORM pelo SAP ILM | Depende | Alta | O ILM e o armazenamento do cliente |
| Relatório ao conselho | Sim | Média | A Torre de Controle (a nota) |
| Resumo pela IA com citações conferidas | Sim | Média | O OK sobre o que vai ao nosso servidor |

[Inferência] **A ordem, pela [decisão de que a sequência vale mais que a data](../decisoes/2026-11-25-a-sequencia-vale-mais-que-a-data.md):** primeiro o registro que não perde linha e a tabela de só inclusão. Depois a cadeia em blocos e a conferência, porque sem elas nada do resto prova. Em seguida a âncora assinada, a lista por controle e a validação separada. Por fim, a assinatura do período, o pacote e o acesso do auditor. O ILM, o ADS e o resumo pela IA entram quando o cliente pedir.

---

## 7. Perguntas para o Renato

1. **A trava por criptografia.** A decisão "nada de cofre de cripto" fala do código. O hash e a assinatura da evidência estão fora dela? (Sem isso, a integridade se apoia só em autorização, e o Basis do cliente pode mudar o log sem deixar rastro.)
2. **O carimbo de tempo.** Podemos mandar só o hash da âncora a uma autoridade de tempo externa? Se sim, uma ACT da ICP-Brasil ou outra?
3. **O certificado.** A PSE do cofre usa um certificado da PKI do cliente ou um autoassinado do produto? O auditor confia mais no primeiro.
4. **O ILM.** A primeira versão fica sem ILM (banco, cadeia e âncora) e deixa o WORM como opção do cliente?
5. **O mapa das normas.** Fazemos o nosso mapa, com a origem de cada ligação, ou licenciamos o SCF ou o UCF? O SCF diz "All rights reserved", e a redistribuição dentro do produto precisa dos termos dele.
6. **O prazo padrão.** O padrão é 5 anos para tudo no cliente do BCB e 6 meses no mínimo nos outros, com a LGPD dando o máximo? Ou o cliente escolhe na instalação?
7. **O resumo pela IA.** Aceita que o resumo saia para o nosso servidor só com os metadados e os achados, e que o texto do produto diga isso?
8. **Quem assina.** A hierarquia da assinatura é dono → gestor → diretoria, montada no cliente, ou um nível só na primeira versão?
9. **A reabertura.** Um período assinado pode ser reaberto? Se sim, por quem?
10. **O pacote por e-mail.** O pacote nunca sai por e-mail, só pelo download no launchpad?
11. **O AI Act.** Para clientes brasileiros, o AI Act entra como norma do Cofre ou só como boa prática?
12. **O auditor externo.** Quem cria o usuário do auditor e quem responde pela licença SAP dele: o cliente, sempre?

## Fontes que ficaram de fora

Não li ou não consegui ler: a página da Workiva (recusada), o texto integral da PCAOB AS 1105 e da AS 1215 (recusados), a Res. ANPD 15/2024 no Diário Oficial (sem resposta), o PCI DSS v4.0.1, a Res. BCB 85 consolidada com a 538 e a página do pacote de evidência e do manifesto da Drata. O orçamento de buscas acabou no fim da pesquisa. Uma nova rodada pode fechar esses pontos.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A pesquisa: mercado e auditor, integridade no SAP, pacote e acesso do auditor, a ligação entre normas, a retenção por norma, o desenho com o veredito por peça e as perguntas |

# Cyber Security por dentro

Como o app **Cyber Security** ("Meu SAP está blindado?") deve funcionar dentro do S/4HANA do cliente, peça por peça, e se cada peça é possível. O estudo de mercado já decidiu **o quê** ([CIBERSEGURANCA_NO_SAP.md](../CIBERSEGURANCA_NO_SAP.md)). Esta pesquisa trata do **como**: de onde vem a lista de notas, como o ABAP sabe se a nota entrou, se o objeto corrigido é usado, como ler a configuração, como fechar a porta sem o patch e como detectar o ataque. Pesquisa de 25/11/2026, para o S/4HANA do ambiente de teste da RIEVO e para o S/4 do cliente, no pacote ZAIG.

**Como ler as marcas.** [Fato]: documentação oficial da SAP ou da CISA, uma KBA ou nota da SAP, o código-fonte publicado pela própria SAP (o repositório SAP-samples), ou o que foi medido no S/4 da RIEVO. [Fonte de fornecedor]: o que um fornecedor diz do próprio produto ou da própria pesquisa (Onapsis, Microsoft, SecurityBridge, Layer Seven). [Fórum]: SAP Community, blogs, sites de referência de tabelas, projetos abertos de terceiros. [Inferência]: nossa conclusão a partir das fontes, a provar no S/4 da RIEVO antes de virar regra. Quando só o título ou o resumo da busca de uma página estava acessível (a SAP Community recusou a leitura direta, com erro 403), o texto diz "pelo resumo". Complexidade: baixa, média ou alta, sem estimativa de horas.

> **Limite desta rodada.** A cota de buscas na web acabou no meio da pesquisa. As perguntas 3 (estatística de OData e de apps Fiori), 6 (saída para a internet a partir do ABAP) e 7 (os números de evento do SAL e o conteúdo do ETD) ficaram com menos fonte externa do que as outras e se apoiam mais no código da SAP e no que o produto já mediu no S/4 da RIEVO. Cada lacuna está marcada.

---

## Em uma página

**Nenhuma peça central é impossível. Duas dependem do cliente, e uma depende de um conteúdo que só nós vamos escrever.**

1. **A lista de notas não tem API pública.** A SAP não publica feed em JSON nem RSS das notas de segurança. Clientes pediram isso na SAP Community em 2023 e de novo em 2026 ([Fórum](https://groups.community.sap.com:443/t5/technology-q-a/api-for-retrieving-sap-security-notes-in-a-machine-readable-format/qaq-p/12793379); [Fórum](https://community.sap.com/t5/technology-q-a/api-to-retrieve-sap-oss-notes/qaq-p/14367473), pelo resumo). O próprio time de segurança da SAP (CoE Security Services), em julho de 2025, publicou um relatório ABAP que **monta uma URL para o navegador** no SAP for Me, e não chama API nenhuma ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zsap4me_note_search.prog.abap)). O caminho limpo tem duas pernas. A primeira é o **boletim mensal público**, uma página HTML de estrutura estável: nota, CVE, produto, versões, prioridade e CVSS ([Fato](https://support.sap.com/en/my-support/knowledge-base/security-notes-news/november-2026.html)). A segunda é o **assistente de notas (SNOTE) do próprio cliente**. Com o processamento em lote, ele identifica e baixa as notas de segurança por tipo e data, num job agendado ([Fórum](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/batch-processing-automation-of-sap-notes/ba-p/13555395), pelo resumo; [Fato](https://support.sap.com/en/my-support/knowledge-base/note-assistant.html)). O produto nunca guarda o S-user: ele lê o que o SNOTE do cliente já trouxe.
2. **"Aplicada, faltando, passo pendente" sai das tabelas do SNOTE.** A `CWBNTCUST` guarda, por nota, o status de implementação e o de processamento. A `CWBCIHEAD` tem a marca de **atividade manual** em cada instrução de correção ([Fórum](https://leanx.eu/en/sap/table/cwbntcust.html); [Fórum](https://leanx.eu/en/sap/table/cwbcihead.html)). A Onapsis confirma o furo que o app fecha: o SNOTE só valida a correção automática, e o passo manual é uma caixa que o usuário marca. A nota aparece como "implementada por completo" e o sistema segue vulnerável ([Fonte de fornecedor](https://onapsis.com/blog/automated-sap-patch-validation-onapsis-assess/)). O estado "efetiva" é **nosso**: ele exige um item de conferência por nota (o parâmetro, o serviço, a fase do UCON), e esse conteúdo ninguém entrega pronto.
3. **"Usado ou só instalado" tem quatro fontes, com precisões diferentes.** Elas são:
   - o **monitor de chamadas ABAP (SCMON) com a agregação SUSG**: o objeto executado e o ponto de entrada (transação, job, URL, OData, RFC) ([Fórum](https://www.saptechnicalguru.com/system-usage-scmon-abap-call-monitor/));
   - as **estatísticas do UCON**: quem chama cada função remota de fora, por sistema ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap));
   - a **estatística de workload** de RFC e HTTP ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zrfc_statrecs_summary.prog.abap));
   - o **log HTTP do ICM**, que o produto já lê no S/4 da RIEVO ([Fato](../RAIOX_NO_S4.md)).

   A nota liga ao objeto pela lista de objetos da instrução de correção (`CWBCIOBJ`) ([Fórum](https://leanx.eu/en/sap/table/cwbcihead.html)). O caminho do objeto até a porta (a função remota, o serviço web) é preciso para o RFC e para o ICF, e fraco para a classe utilitária profunda ([Inferência]).
4. **A configuração se lê por API standard, sem arquivo do sistema operacional na maior parte.** Os parâmetros saem da classe `CL_SPFL_PROFILE_PARAMETER`, que a SAP pôs no lugar da chamada de kernel antiga ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_secpol.prog.abap)). As regras do gateway (secinfo, reginfo) saem da classe `CL_GW_MON` ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_gwmon_log.prog.abap)). O valor que a SAP recomenda para cada parâmetro sai do relatório standard `RSPFRECOMMENDED`, a partir do SAP_BASIS 7.58 ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zspfrecommended.prog.abap)).
5. **O patch virtual existe dentro do ABAP em três formas.** Elas são: desligar o serviço ICF ([Fato](https://help.sap.com/saphelp_em92/helpdata/en/48/d4029a1904154ee10000000a421937/content.htm)), pôr a função remota na fase final do UCON, fora do grupo liberado ([Fonte de fornecedor](https://onapsis.com/?p=3246)), e pôr na lista de bloqueio de RFC ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap)). Há uma quarta, fora do ABAP: o contorno que a própria nota dá (por exemplo, passar o tráfego por um Web Dispatcher corrigido). E há uma quinta, só nossa: cortar a ferramenta da IA na porta MCP. Duas das quatro notas de CVSS 10,0 de novembro de 2026 (o gateway e o SAML2) **não têm contorno** ([Fonte de fornecedor](https://erp.today/sap-security-patch-day-november-2026-shared-infrastructure/)). Nelas, o app só pode dizer "aplicar já".
6. **O KEV da CISA é o pedaço mais simples.** É um JSON aberto em domínio público (CC0), com esquema publicado ([Fato](https://www.cisa.gov/known-exploited-vulnerabilities-catalog); [Fato](https://github.com/cisagov/kev-data)). O problema não é técnico: é a política do cliente contra o S/4 sair para a internet. O desenho prevê três caminhos, e o padrão é a porta do produto, fora do SAP, empurrar só as linhas da SAP para dentro ([Inferência]).
7. **A detecção do SAPMAP pede uma regra que só existe de dentro.** O kit cria usuário **por SQL direto** na `USR02`, na `UST04` e na `USRBF2`, rodando o comando de sistema operacional pelo SAPXPG ([Fonte de fornecedor](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)). Por SQL direto, o SAL não registra nada e o documento de modificação do usuário não nasce. A regra forte é a **reconciliação**: usuário ou atribuição de SAP_ALL que existe na tabela, mas não tem documento de modificação ([Inferência]). O Sentinel e o ETD só veem o que o log entrega.
8. **O que o Basis precisa ligar é a parte crítica do projeto.** No S/4 da RIEVO, a configuração atual do SAL não registra o logon RFC nem a chamada de função RFC, e a estatística de workload voltou vazia ([Fato](../RAIOX_NO_S4.md)). A nossa própria Central de Agentes, no perfil CONSULTA, recusou ler as tabelas do SNOTE (`CWBNTCUST`, `CWBNTHEAD`, `CWBCIOBJ`, classe de entrega W) e a de textos do SAL (`TSL1T`) em 25/11/2026 ([Fato], medido nesta pesquisa). O usuário técnico do Cyber Security precisa de um papel de leitura de tabelas técnicas que hoje não existe no produto.

**O veredito por peça está na seção 8.** Em resumo:
- possível já, com o que existe: o boletim, o KEV, o estado da nota, o kernel, os parâmetros, o gateway, o ICF, os usuários padrão, as regras de ataque e o patch virtual como pendência;
- possível com o Basis ligando algo: o uso por objeto (SCMON e SUSG), o uso das funções remotas (UCON), o registro do RFC no SAL e o download das notas em lote;
- possível só com conteúdo nosso por nota: o "aplicada e efetiva" e o "possivelmente afetado" virando "afetado" antes de o cliente baixar a nota;
- fora do alcance de um app ABAP: Java, Portal, Web Dispatcher, HANA e BTP, que ficam no cartão "o que não enxergamos".

---

## 1. A lista das notas de segurança: de onde vem

### 1.1 Não há fonte oficial legível por máquina

| Fonte | O que é | Serve para o produto? |
|---|---|---|
| API de notas no SAP for Me ou no api.sap.com | Não encontrada. O pedido de "API em JSON para as notas de segurança" está na SAP Community desde 2023 ([Fórum](https://groups.community.sap.com:443/t5/technology-q-a/api-for-retrieving-sap-security-notes-in-a-machine-readable-format/qaq-p/12793379), pelo resumo). Em 2026 a pergunta voltou, e a resposta tratou das APIs públicas da SAP, não de um feed de notas ([Fórum](https://community.sap.com/t5/technology-q-a/api-to-retrieve-sap-oss-notes/qaq-p/14367473), pelo resumo) | Não |
| O canal oficial | A SAP diz que o portal SAP for Me é o ponto central, inclusive com a lista de todas as notas de segurança ([Fato](https://www.sap.com/africa/about/trust-center/security/incident-management.html)) | Só com login, pela tela |
| O boletim mensal (Security Patch Day) | Página HTML pública. Uma tabela com Note#, Title, Priority e CVSS. O CVE, o produto e as versões ficam **dentro** da célula do título. O CVSS é um link para a calculadora da FIRST, com o vetor na URL. A nota aponta para `https://me.sap.com/notes/<número>`. As notas revistas aparecem sob o título "Update to Security Note released on…" ([Fato](https://support.sap.com/en/my-support/knowledge-base/security-notes-news/november-2026.html)) | **Sim**, lida por um leitor de HTML. É raspagem: muda se a SAP mudar a página |
| O projeto aberto mcp-sap-notes | Servidor MCP que busca e lê notas com o S-user (senha ou certificado). O próprio README avisa que usa **APIs privadas da SAP atrás de login** e manda conferir se isso viola os termos ([Fórum](https://github.com/marianfoo/mcp-sap-notes)) | **Não**. Risco contratual, e guardaria a credencial do cliente |
| O relatório `ZSAP4ME_NOTE_SEARCH` do CoE de segurança da SAP (20/07/2025) | Monta a URL da busca avançada `me.sap.com/mynotes/expertsearch` com os filtros: termo, componente, componente de software, data, pacote de suporte maior que, prioridade e tipo (SECU, HOTNEWS). Depois abre a URL no navegador ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zsap4me_note_search.prog.abap)) | Como **atalho** para o Basis: "abrir as notas de novembro que valem para os meus componentes", com o login dele. O repositório foi desativado em 09/05/2026 e está só leitura ([Fato](https://github.com/SAP-samples/security-services-tools)) |
| System Recommendations, no Solution Manager 7.2 | Recomenda as notas ABAP e não ABAP a implementar "com base no status real do sistema e nas notas já implementadas". Separa código usado de não usado pelo UPL/SCMON ([Fato](https://support.sap.com/en/alm/solution-manager/processes-72/system-recommendations.html)). Um job semanal compara as notas novas com o sistema ([Fórum](https://www.saptechnicalguru.com/sysrec/)). Os dados ficam nas tabelas `AGSSR_*` (`AGSSR_SYSNOTES`, `AGSSR_STATUS`, `AGSSR_TNOTE`), com a função `AGSNO_API_GET_CHKED_SYSTEMS` ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/solman/zsysrec_notelist_72_sp08.prog.abap)) | Só para quem tem Solution Manager. A manutenção acaba em 31/12/2027 ([Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3463193)). Ler as `AGSSR_*` por RFC seria um conector opcional, não a base |
| Focused Run, Configuration & Security Analytics | O CoE da SAP publica uma **política por nota**: para a nota 3594142 (CVE-2025-31324), a matriz de versão, pacote de suporte e patch do componente VCFRAMEWORK, escrita à mão em XML sobre a base de configuração `COMP_LEVEL` ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/FRUN_Policies/Note_3594142.xml)) | A prova de que **a própria SAP escreve a regra de cada nota à mão**. É o modelo do nosso conteúdo por nota (seção 8) |
| Cloud ALM, Configuration & Security Analysis (CSA) | Registra a configuração do sistema gerenciado e a compara com a foto anterior ([Fato](https://support.sap.com/en/alm/sap-cloud-alm/operations/expert-portal/configuration-security-analysis.html)). Coleta as notas (`ABAP_NOTES`), os componentes (`ABAP_COMP_LEVEL`) e o kernel (estudo anterior). Há uma API de Analytics para tirar dados de configuração de segurança dos serviços de nuvem ([Fórum](https://groups.community.sap.com:443/t5/technology-blogs-by-sap/security-configuration-apis-for-major-cloud-products/ba-p/13590466), pelo resumo) | Não achei uma função de "notas de segurança recomendadas" no Cloud ALM. Fica como lacuna |

### 1.2 O que o cliente precisa ter para o SNOTE baixar as notas

- **Notas assinadas digitalmente.** Toda nota da SAP é um arquivo SAR assinado. O download e o upload só funcionam com o SNOTE habilitado para nota assinada. A nota **2836302** reúne todos os passos ([Fato](https://support.sap.com/en/my-support/knowledge-base/note-assistant.html)), com o relatório guiado `RCWB_TCI_DIGITSIGN_AUTOMATION` ([Fórum](https://community.sap.com/t5/technology-blog-posts-by-sap/enable-note-assistant-to-support-digitally-signed-sap-notes/ba-p/13337582), pelo resumo; [KBA 2851259](https://userapps.support.sap.com/sap/support/knowledge/en/2851259)).
- **A conexão com o SAP Support Backbone.** São duas conexões na SM59: `SAP-SUPPORT_PORTAL` (tipo H) e `SAP-SUPPORT_NOTE_DOWNLOAD` (tipo G, para `notesdownloads.sap.com:443`). As duas usam um **usuário técnico de comunicação**, não um S-user pessoal. Os erros típicos são a senha inconsistente, o usuário bloqueado (401), a falta de autorização (403) e o certificado não confiável na STRUST ([Fórum](https://community.sap.com/t5/devops-and-system-administration-blog-posts/step-by-step-guide-for-sap-support-backbone-update/ba-p/13451559), pelo resumo das KBAs de erro). A nota 2738426, citada no pedido, não apareceu nas fontes lidas e fica a confirmar.
- **O processamento em lote do SNOTE.** No menu Batch Processing > Batch Identification, o SNOTE acha as notas por tipo (inclusive segurança) e por data de lançamento, agora ou num job agendado. A implementação em lote aplica as instruções automáticas e as entregues por transporte (TCI). A referência oficial é a nota **3693201** ([Fórum](https://community.sap.com/t5/enterprise-resource-planning-blog-posts-by-sap/batch-processing-automation-of-sap-notes/ba-p/13555395), pelo resumo; [Fato](https://support.sap.com/en/my-support/knowledge-base/note-assistant.html)). O "ABAP Download Service" baixa os pacotes TCI junto com as notas ([Fato](https://support.sap.com/en/my-support/knowledge-base/note-assistant.html)).

### 1.3 Um programa ABAP pode baixar os metadados das notas?

**Tecnicamente sim, e não devemos.** O programa roda no mesmo sistema que já tem as conexões do backbone. Seria possível chamar as rotinas internas do SNOTE ([Inferência]). Mas isso usa o usuário técnico do cliente para um fim que ele não contratou, depende de API interna sem garantia e repete o risco que o README do mcp-sap-notes descreve ([Fórum](https://github.com/marianfoo/mcp-sap-notes)). O desenho certo é o cliente agendar a **identificação em lote do SNOTE**, que é ferramenta da SAP e canal licenciado, e o produto **ler o resultado nas tabelas** ([Inferência]). A diferença é de responsabilidade, não de técnica: quem baixa é o SNOTE do cliente, com o usuário do cliente.

### 1.4 Licença e termos

- **KEV:** CC0, domínio público ([Fato](https://github.com/cisagov/kev-data)).
- **Boletim mensal da SAP:** página pública, mas não achei os termos para leitura automática. [A ESCLARECER: os termos de uso do support.sap.com para um leitor automático do boletim, com o jurídico.]
- **SAP for Me:** só com login. O uso automatizado de API privada é o risco apontado pelo próprio projeto aberto ([Fórum](https://github.com/marianfoo/mcp-sap-notes)).
- **O texto das notas:** é conteúdo da SAP e não pode ser redistribuído. O nosso conteúdo por nota (seção 8) precisa ser escrito por nós, como a SAP faz nas políticas do Focused Run, sem copiar o texto ([Inferência]).

## 2. Aplicada, faltando ou aplicada com o passo manual pendente

### 2.1 As tabelas do assistente de notas

| Tabela | O que guarda | Marca |
|---|---|---|
| `CWBNTCUST` | Por nota: `NUMM` (número), `NTSTATUS` (status de processamento, valores na `CWBNTSTATV`), `PRSTATUS` (status de implementação, valores na `CWBPRSTATV`), `CWBUSER`, `REQID` (o pedido da API do assistente) e `IMPL_PROGRESS` | [Fórum](https://leanx.eu/en/sap/table/cwbntcust.html) |
| `CWBNTHEAD` | O cabeçalho da nota baixada | [Inferência], a ler na SE11 |
| `CWBNTCI` | Liga a nota às instruções de correção | [Fórum](https://leanx.eu/en/sap/table/cwbntci.html) |
| `CWBCIHEAD` | Por instrução de correção: o componente de software (`PAKID`), a versão, `INCOMPLETE` (branco = completa, X = só o cabeçalho, C = faltam objetos), **`MANUAL_ACTIVITY`** (marca de atividade manual) e `IS_TRANSPORTABLE` | [Fórum](https://leanx.eu/en/sap/table/cwbcihead.html) |
| `CWBCIOBJ` | A lista de objetos da instrução, pela chave da `TADIR` | [Fórum](https://leanx.eu/en/sap/table/cwbcihead.html), pela lista de tabelas relacionadas |

Os seis estados de implementação, segundo a SAP, são estes ([Fato](https://help.sap.com/saphelp_nwpi711/helpdata/en/48/b419cbfc096ff4e10000000a42189b/content.htm)):
- "implementada por completo";
- "implementada de forma incompleta" (reimplementar);
- "versão obsoleta implementada" (a SAP corrigiu a nota depois);
- "pode ser implementada";
- "não pode ser implementada";
- "obsoleta" (um pacote de suporte posterior já traz a correção).

As letras de cada estado em `PRSTATUS` não estão nas fontes lidas. O programa as lê da `CWBPRSTATV` no próprio sistema ([Inferência]).

### 2.2 Como o app decide o estado

| Estado do app | Regra | Força |
|---|---|---|
| Não se aplica | O componente do boletim não existe na lista de componentes instalados (`OCS_GET_INSTALLED_COMPS`), ou a nota está "não pode ser implementada" ou "obsoleta" | [Fato] a função existe e é usada pela SAP ([código](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_installed_comps.prog.abap)) |
| Possivelmente afetado | O componente existe e a versão bate com o boletim, mas a nota ainda não foi baixada. O boletim dá a versão do componente, não a faixa de pacote de suporte ([Fato](https://support.sap.com/en/my-support/knowledge-base/security-notes-news/november-2026.html)) | [Inferência] |
| Falta | A nota foi baixada e está "pode ser implementada", "incompleta" ou "versão obsoleta" | [Inferência] sobre o [Fato](https://help.sap.com/saphelp_nwpi711/helpdata/en/48/b419cbfc096ff4e10000000a42189b/content.htm) |
| Aplicada, passo pendente | "Implementada por completo", mas há instrução com `MANUAL_ACTIVITY`, ou o conteúdo da nota tem um item de conferência que falha (o parâmetro, o serviço, a fase do UCON) | [Fonte de fornecedor](https://onapsis.com/blog/automated-sap-patch-validation-onapsis-assess/): o SNOTE não valida o passo manual |
| Aplicada e efetiva | "Implementada por completo" e todos os itens de conferência passam | [Inferência] |

### 2.3 Pacote de suporte e kernel

- **Componentes e pacotes.** O CoE da SAP usa `OCS_GET_INSTALLED_COMPS`, e a `PAT03` para a idade do pacote ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_installed_comps.prog.abap)). A tabela por trás é a `CVERS` ([Inferência]). A faixa de pacote que corrige a nota só vem na nota completa. A política do Focused Run mostra o formato: componente, versão, pacote e patch mínimo ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/FRUN_Policies/Note_3594142.xml)).
- **Kernel.** A função `TH_SAPREL` (grupo THFB) devolve `KERN_REL`, `KERN_PATCHLEVEL`, `KERN_DBLIB` e a data de compilação ([Fórum](https://www.sapdatasheet.org/abap/func/th_saprel.html)). O CoE usa `OCS_GET_KERNEL_VERSION` ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zspfrecommended.prog.abap)). A `TH_SAPREL` está na lista de "funções sensíveis" do Sentinel ([Fonte de fornecedor](https://raw.githubusercontent.com/Azure/Azure-Sentinel/master/Solutions/SAP/Analytics/Watchlists/SAP%20-%20Sensitive%20Function%20Modules.csv)). Chamada por RFC, ela dispara o SIEM do cliente: o produto a chama localmente, em cada servidor ([Inferência]).
- **A nota de kernel não passa pelo SNOTE.** O boletim lista só a versão do kernel ("KERNEL 7.53, 7.54, 7.77, 7.93, 9.16…"), sem o patch mínimo ([Fato](https://support.sap.com/en/my-support/knowledge-base/security-notes-news/november-2026.html)). O patch mínimo é conteúdo por nota. Cada servidor de aplicação pode ter um kernel, e todos precisam ser lidos ([Inferência]).

### 2.4 Como o System Recommendations decide e onde erra

- Decide pelo status real do sistema e pelas notas já implementadas, e usa o UPL/SCMON para separar o usado ([Fato](https://support.sap.com/en/alm/solution-manager/processes-72/system-recommendations.html)).
- Por padrão, lista todas as versões de banco e de sistema operacional, inclusive as que o cliente não usa. A tabela `AGSSR_OSDB` filtra ([Fórum](https://www.saptechnicalguru.com/sysrec/)).
- Erros conhecidos: nota já implementada que continua listada (2913837), validade que não bate com o sistema (2930024), nota do HANA que não aparece (2933596), pré-requisito que falta (2938632) ([Fórum](https://www.saptechnicalguru.com/sysrec/)), nota de kernel aplicada ou não relevante listada ([KBA 2183079](https://userapps.support.sap.com/sap/support/knowledge/en/2183079)) e nota relevante que não aparece ([KBA 2546839](https://userapps.support.sap.com/sap/support/knowledge/en/2546839)) ([Fato], pelo título).
- O EarlyWatch tem o próprio verificador, o `RSECNOTE` (nota 888889), e sem ele checa só quatro notas fixas ([Fórum](https://www.stechies.com/security-checks-sap-earlywatch-alert/)).
- Para a nota independente de release, nem a SAP determina a relevância tecnicamente ([Fonte de fornecedor](https://www.slideshare.net/slideshow/sapsecuritynoteswebinar6pdf/266046775), via o estudo anterior).

A lição para o desenho: o estado "possivelmente afetado" precisa ser honesto, e a nota de kernel e a independente de release precisam de regra própria ([Inferência]).

## 3. Usado ou só instalado

### 3.1 As fontes de uso

| Fonte | O que dá | Limite | Marca |
|---|---|---|---|
| **SCMON (monitor de chamadas ABAP) + SUSG (agregação)** | O ponto de entrada (transação, job, URL, OData, RFC) e os objetos ABAP executados (função, método). A busca reversa responde "que transações usaram a classe X" | Os dados brutos ficam no máximo 7 dias. A SUSG agrega por períodos longos em tabelas próprias (`SUSG_DATA` e afins). A carga é parecida com a do UPL (notas 3098211 e 2657522). Não rodar UPL e SCMON juntos | [Fórum](https://www.saptechnicalguru.com/system-usage-scmon-abap-call-monitor/); [Fórum](https://community.sap.com/t5/application-development-and-automation-blog-posts/abap-call-monitor-scmon-analyze-usage-of-your-code/ba-p/13313572), pelo resumo |
| **Estatísticas do UCON** | Por função remota, os contadores de chamada externa do mesmo sistema (outro mandante) e de outros sistemas, na `UCONRFMCALLERATT`. A fase atual de cada função fica na `UCONRFCSTATEHEAD` | Exige `ucon/rfc/active = 1` e a configuração inicial na UCONCOCKPIT. A fase de registro padrão é de 90 dias. Só conta a chamada **externa** | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap); [Fonte de fornecedor](https://onapsis.com/?p=3246) |
| **Estatística de workload (ST03N, SWNC)** | O perfil de RFC servidor e cliente e o de HTTP, por período (dia, semana, mês), pela `SWNC_COLLECTOR_GET_AGGREGATES`, com o parâmetro `stat/rfcrec` | Agregado. No S/4 da RIEVO, a `SWNC_STATREC_READ` voltou vazia | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zrfc_statrecs_summary.prog.abap); [Fato](../RAIOX_NO_S4.md) |
| **Log HTTP do ICM** | Cada requisição com o mandante e o usuário, o IP e o caminho. O Raio-X já o lê no S/4 da RIEVO | É arquivo no servidor. Precisa estar ligado e ser lido em cada instância | [Fato](../RAIOX_NO_S4.md) |
| **Serviços ICF ativos** | `ICFSERVLOC-ICFACTIVE` = 'X' quer dizer ativo. A árvore fica na `ICFSERVICE`. O `RSICFCHK` (e a versão estendida do CoE) lista os serviços públicos e os que têm logon gravado (`ICFSECPASSWD`) | Ativo não quer dizer usado | [Fórum](https://leanx.eu/en/sap/table/icfservloc.html); [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zsicfchk.prog.abap) |
| **Painel do EarlyWatch** | A lista de serviços ICF sem uso, para baixar e desativar em massa com o `RS_ICF_SERV_MASS_PROCESSING` | Fica fora do sistema, no EWA Workspace | [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/2989913) |
| **Funções habilitadas para RFC** | `TFDIR`, com o modo de chamada remota | Habilitada não quer dizer chamada | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap) (o CoE lê a `TFDIR`) |
| **Serviços OData** (`/IWFND/MAINT_SERVICE`, `/IWFND/STATS`) | Os serviços registrados e as chamadas | Não li a fonte nesta rodada | [Inferência] |
| **Uso de apps Fiori** | — | Sem fonte nesta rodada | Lacuna |

Um alerta da própria SAP vale para o produto: o objeto que não é usado num sistema pode ser usado noutro ([Fórum](https://community.sap.com/t5/application-development-and-automation-blog-posts/abap-call-monitor-scmon-analyze-usage-of-your-code/ba-p/13313572), pelo resumo). No nosso caso, o uso medido é **por sistema**, e o PRD é o que conta para a urgência ([Inferência]). Há também um defeito conhecido no S/4HANA 2020: todo ponto de entrada sai com o tipo "Initial" e o nome "-" ([KBA 3475334](https://userapps.support.sap.com/sap/support/knowledge/en/3475334), pelo resumo).

### 3.2 Quão preciso é ir da nota ao objeto usado

O caminho em cinco passos é este ([Inferência]):

1. A nota baixada liga às instruções de correção (`CWBNTCI`).
2. A instrução lista os objetos que toca (`CWBCIOBJ`): o grupo de funções, a classe, o programa, o include.
3. O objeto vira **porta** de três jeitos:
   - a função com modo remoto na `TFDIR` vira **função RFC**;
   - a classe que é manipulador de um serviço ICF vira **serviço web**;
   - a classe de serviço OData vira **serviço OData**.
4. A porta cruza com o uso: o UCON e o workload para o RFC, o log do ICM para o ICF.
5. Quando a porta não é óbvia, a busca reversa do SCMON e da SUSG diz que ponto de entrada executou o objeto.

| Tipo de nota | Precisão | Por quê |
|---|---|---|
| Função RFC vulnerável (como o CVE-2025-42957, injeção de código por uma função exposta por RFC no S4CORE 102 a 108, [Fato](https://www.helpnetsecurity.com/2025/09/05/attackers-are-exploiting-critical-sap-s-4hana-vulnerability-cve-2025-42957/)) | Alta | A função está na instrução, e o UCON conta as chamadas externas a ela |
| Serviço ICF ou BSP | Alta | O caminho do serviço está no log do ICM |
| Serviço OData | Média | Depende de ler a estatística do gateway OData, ainda não provada |
| Classe utilitária usada por muitas transações | Baixa sem SCMON, média com SCMON | Só a busca reversa do SCMON diz quem chamou |
| Kernel (ICM, gateway, message server, SAML2 no kernel) | Não se aplica | Não há objeto ABAP. O uso é "sempre sim", e o que decide é a exposição |
| Nota entregue por transporte (TCI) | Média | Os objetos vêm no pacote. Ler a lista depois da importação ainda está por provar |

## 4. Ler a configuração de dentro do ABAP

| O que | Como ler | Precisa de arquivo do SO ou de autorização especial? | Marca |
|---|---|---|---|
| **Parâmetros de perfil** | A classe `CL_SPFL_PROFILE_PARAMETER`: `get_value`, `get_all_values`, `get_default_value`, `get_origin` (kernel, perfil padrão, perfil da instância ou mudança dinâmica) e `get_metadata`. Ela substitui o antigo `CALL 'C_SAPGPARAM'` (nota 3334028). A função `SPFL_PARAMETER_GET_VALUE` (grupo SPFL_PROFILE_PARAMETER) dá o valor de um parâmetro | Não. Mas o valor é **por instância**: o programa roda em cada servidor ou chama cada um ([Inferência]) | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zspfrecommended.prog.abap); [Fórum](https://www.sapdatasheet.org/abap/func/spfl_parameter_get_value.html) |
| **O valor recomendado pela SAP** | O relatório standard `RSPFRECOMMENDED` (SAP_BASIS 7.58), com o método `GET_ALL_RECOMMENDED_VALUES`, sobre a nota ECS 3250501 | Não | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zspfrecommended.prog.abap) |
| **Quem mudou um parâmetro dinâmico** | Os documentos de mudança na `PFL_INDX` | Não | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zrspfpar_dynamic_cd.prog.abap) |
| **Gateway: parâmetros e ACL** | A classe `CL_GW_MON`: `auth_check`, `get_parameter` (`gw/acl_mode`, `gw/sim_mode`, `gw/reg_no_conn_info`, `gw/sec_info`, `gw/reg_info`, `gw/prxy_info`, `gw/logging`) e `get_sec_info` e `get_reg_info`, que trazem as regras **carregadas na memória** do gateway | As regras, não: vêm da memória do gateway, com a autorização de monitor. **O log do gateway sim**: o CoE o lê com `OPEN DATASET` e `RZL_READ_DIR_LOCAL` | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_gwmon_log.prog.abap) |
| **Risco do gateway** | Com `gw/acl_mode = 0` e a ACL ruim, um anônimo roda comando de SO. Notas 1408081 e 821875 (ACL) e 1421005 (separar a porta interna do message server) | — | [Fato](https://www.cisa.gov/news-events/cybersecurity-advisories/aa19-122a) |
| **Message server** | `rdisp/msserv`, `rdisp/msserv_internal`, `ms/monitor`, `ms/admin_port`, `ms/acl_info` pela classe de parâmetros. O conteúdo do arquivo `ms/acl_info` só com `OPEN DATASET` | O arquivo sim | [Fórum](https://www.stechies.com/security-checks-sap-earlywatch-alert/); [Inferência] para o arquivo |
| **SNC e TLS** | Parâmetros (`snc/enable`, `ssl/ciphersuites`, que o CoE mudou para o S/4HANA 2025) e o estado SNC das sessões (o CoE tem um relatório para a SM04) | Não | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zspfrecommended.prog.abap); [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zsm04000_snc.prog.abap) |
| **Usuários padrão e senha** | A `USR02`: `CODVN` (o algoritmo do hash: B e F são antigos, H e I são genéricos, X é senha desativada), `PWDSTATE`, `PWDINITIAL`, `UFLAG` (32 e 64 = bloqueado pelo administrador, 128 = senha errada), `USTYP`, `TRDAT`. O EarlyWatch usa o `RSUSR003` para SAP*, DDIC, SAPCPIC, EARLYWATCH e TMSADM | O hash não precisa ser lido. Testar a senha padrão é com o `RSUSR003`, chamado por `SUBMIT`, nunca por um teste de senha nosso ([Inferência]) | [Fórum](https://leanx.eu/en/sap/table/usr02.html); [Fórum](https://www.stechies.com/security-checks-sap-earlywatch-alert/) |
| **Conexões RFC com senha e confiança** | A `RFCDES` e as tabelas de confiança `RFCSYSACL` (quem é confiável para este sistema) e `RFCTRUST` (quem confia neste). O CoE mostra também as conexões sem uso | A senha fica no armazenamento seguro e não se lê. Basta saber que há senha gravada ([Inferência]) | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zrfc_statrecs_summary.prog.abap) |
| **Autorizações críticas** | `AGR_1251` (os valores do papel), `AGR_USERS`, `UST04` e `UST12`, com a régua do EarlyWatch: mais de 75 usuários ou mais de 10% (mínimo de 11), e SAP_ALL em qualquer mandante | Não | [Fórum](https://www.stechies.com/security-checks-sap-earlywatch-alert/) |
| **SAL ligado e com filtros** | A configuração da RSAU_CONFIG vale sobre o `rsau/enable` | Não | [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3380209) |

**O que é arriscado.** Há quatro cuidados ([Inferência]):

- **O SIEM do cliente pode acusar o produto.** A lista de funções sensíveis do Sentinel inclui `RZL_READ_DIR_LOCAL`, `TH_SAPREL`, `RFC_READ_TABLE`, `SXPG_COMMAND_EXECUTE` e `RSAU_CLEAR_AUDIT_LOG` ([Fonte de fornecedor](https://raw.githubusercontent.com/Azure/Azure-Sentinel/master/Solutions/SAP/Analytics/Watchlists/SAP%20-%20Sensitive%20Function%20Modules.csv)). Usá-las por RFC faz o Sentinel abrir incidente. O produto lê localmente e declara o próprio usuário técnico nas exclusões do SOC.
- **Ler arquivo do servidor** exige a autorização `S_DATASET` e um caminho fixo. Nunca um caminho que venha de fora.
- **Testar senha** pode bloquear o usuário. Só o relatório da SAP faz isso.
- **A leitura das tabelas técnicas** (classe de entrega W e S) foi recusada pelo nosso próprio perfil CONSULTA no S/4 da RIEVO ([Fato], medido nesta pesquisa). O papel do Cyber Security precisa liberá-las pelo nome da tabela (`S_TABU_NAM`), uma a uma, e não por grupo amplo.

## 5. O patch virtual dentro do SAP

| Controle | Onde | O que fecha | Como provar que está ligado | Marca |
|---|---|---|---|---|
| **Desligar o serviço ICF** | SICF, ou em massa com o `RS_ICF_SERV_MASS_PROCESSING` | O serviço web vulnerável. Desativar não apaga o serviço. Os serviços entregues pela SAP nascem inativos, e o ativo não é risco em si quando o acesso é restrito | `ICFSERVLOC-ICFACTIVE` em branco, mais, no log do ICM, nenhuma resposta 200 para o caminho desde a data | [Fato](https://help.sap.com/saphelp_em92/helpdata/en/48/d4029a1904154ee10000000a421937/content.htm); [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/2989913); [Inferência] para a prova |
| **UCON na fase final** | UCONCOCKPIT (UCONPHTL até o 7.40 SP6) | A função remota fora do grupo liberado (Default CA) não pode ser chamada de fora. A fase nunca muda sozinha. A mudança vai por transporte (`R3TR RFST`). A Onapsis o cita como contorno logo depois do Patch Day | A `UCONRFCSTATEHEAD` com a fase da função, e a função fora do grupo liberado | [Fonte de fornecedor](https://onapsis.com/?p=3246); [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap) |
| **Lista de bloqueio de RFC** (a partir do 7.50) | A visão `V_RFCBL_SERVER` | A função ou o pacote bloqueado para chamada externa | A entrada na visão | [Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_ucon_rfc_data.prog.abap) |
| **Lista de liberação HTTP do UCON** (integrada ao UCON a partir do 7.51; existe downport pela nota 2573569) | UCONCOCKPIT, UCON_CHW | As URLs fora da lista | A lista | [Fato](https://userapps.support.sap.com/sap/support/knowledge/en/3290787), pelo resumo das KBAs |
| **O contorno da própria nota** | Parâmetro, serviço, rota | Em novembro de 2026, a SecurityBridge contou 15 notas com contorno e 5 com passo manual. Para o ICM2SHELL, o contorno é passar por um Web Dispatcher corrigido ou desligar o WebSocket, o que pode afetar as integrações. **O gateway (PROXYGATE) e o SAML2 não têm contorno** | O item de conferência da nota | [Fonte de fornecedor](https://erp.today/sap-security-patch-day-november-2026-shared-infrastructure/) |
| **Regra no ICM ou no Web Dispatcher** | A regra de modificação de requisição no ICM, ou o Web Dispatcher | O caminho bloqueado antes do ABAP | Para o ICM, o parâmetro e o arquivo de regras. O Web Dispatcher fica fora do alcance | [Inferência] |
| **Cortar a ferramenta da IA** | A porta MCP do produto | A ferramenta que alcança a função ou o serviço vulnerável | O registro da porta | [Inferência], é produto nosso |
| **Bloquear o usuário** | SU01 ou `BAPI_USER_LOCK` | O usuário comprometido ou o de comunicação abusado | `USR02-UFLAG` | [Fórum](https://leanx.eu/en/sap/table/usr02.html) |

**O estado "não corrigida, mas com contorno aplicado" já existe no mercado.** A Onapsis o mostra para o CVE-2025-31324 e baixa a gravidade quando valida o contorno (desligar o componente ou bloquear o ponto de entrada) ([Fonte de fornecedor](https://onapsis.com/blog/automated-sap-patch-validation-onapsis-assess/)). O nosso "Coberta por patch virtual" é o mesmo estado, com dono, data de fim e a prova no Cofre.

**O cuidado que o patch virtual pede.** Desligar um serviço ou travar uma função pode parar uma integração. Por isso o pedido mostra o uso real ao lado ("0 chamadas externas em 90 dias, pelo UCON") e nasce como pendência com aprovador ([Inferência]). O UCON traz um aviso da própria SAP: não ligar o "seguro por padrão" para funções novas, porque uma função necessária pode chegar num pacote de suporte ([Fonte de fornecedor](https://onapsis.com/?p=3246)).

## 6. O catálogo KEV da CISA e a saída para a internet

### 6.1 O feed

- **Endereços:** o JSON em `https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json`, o CSV e o **esquema** em `…/known_exploited_vulnerabilities_schema.json`, atualizado em 09/02/2026 ([Fato](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)). Há aviso por e-mail. Não achei RSS só do KEV ([Fato](https://www.cisa.gov/known-exploited-vulnerabilities-catalog)).
- **A estrutura** (versão 2026.11.25, com 1.805 entradas e cerca de 1,9 MB):
  - no topo: `title`, `catalogVersion`, `dateReleased`, `count`;
  - em cada vulnerabilidade: `cveID`, `vendorProject`, `product`, `vulnerabilityName`, `dateAdded`, `shortDescription`, `requiredAction`, `dueDate`, `knownRansomwareCampaignUse`, `forensicTriage`, `notes` e `cwes` ([Fato](https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json)).
- **O filtro:** `vendorProject = "SAP"`. A entrada SAP mais recente é o CVE-2025-42884 (NetWeaver, injeção em consulta), incluído em 20/11/2026 com prazo em 23/11/2026, três dias, e as notas citam a BOD 26-04 ([Fato](https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json)). Esse prazo é a régua natural do relógio para "explorada de verdade" ([Inferência]).
- **A cadência:** sem calendário fixo. O espelho no GitHub (`cisagov/kev-data`) acompanha a CISA em minutos, em geral em dias úteis, no horário comercial do leste dos EUA. A licença é CC0. O esquema muda "algumas vezes por ano" ([Fato](https://github.com/cisagov/kev-data)).

### 6.2 Buscar de dentro do ABAP

**É possível ([Inferência], é o padrão do ABAP):**
- uma conexão SM59 do tipo G para `www.cisa.gov:443`, com SSL ativo;
- a cadeia de certificados no PSE de cliente SSL da STRUST;
- o proxy da empresa na própria conexão;
- a leitura com `CL_HTTP_CLIENT=>CREATE_BY_DESTINATION` e o JSON com `/UI2/CL_JSON`;
- um job diário que grava só as linhas com `vendorProject = "SAP"`.

O SNOTE já exige uma saída parecida, para `notesdownloads.sap.com` ([Fórum](https://community.sap.com/t5/devops-and-system-administration-blog-posts/step-by-step-guide-for-sap-support-backbone-update/ba-p/13451559), pelo resumo). Mas abrir outro host é outra aprovação.

**A política do cliente.** O mais provável é o S/4 de produção não sair para a internet fora do canal da SAP ([Inferência], sem pesquisa de política de cliente). Os caminhos, em ordem de preferência:

| Caminho | Como | A favor | Contra |
|---|---|---|---|
| **A porta do produto empurra** (padrão) | O serviço do produto, fora do SAP, baixa o KEV e o boletim e chama uma API nossa no S/4 com só as linhas da SAP | O S/4 não abre saída nova. É o mesmo canal que a porta MCP já usa | Depende da porta estar instalada |
| Conexão SM59 direta | Como acima | Sem peça fora | Um host novo para o firewall aprovar |
| Arquivo carregado | O Basis carrega o JSON na tela do app | Funciona em sistema fechado | Manual, e envelhece |
| O conteúdo mensal do produto | O transporte de conteúdo do mês já traz o recorte SAP do KEV | Funciona sempre | Atrasa até o próximo transporte. Não serve para a inclusão no meio do mês |

## 7. Regras de detecção do SAPMAP e de exploits conhecidos

### 7.1 O que o SAPMAP faz e o rastro que deixa

O kit tem exploits sem login para:
- o ICMAD (CVE-2022-22536);
- o Visual Composer (CVE-2025-31324);
- a cadeia 10KBlaze;
- o RECON (CVE-2020-6287);
- a execução remota pelo SXPG;
- o ConfigServlet do Java;
- o OVERPASS (CVE-2026-44756);
- o S4GET (CVE-2026-58240).

Depois do login, ele cria usuário por **injeção de SQL na `USR02`, na `UST04` e na `USRBF2`, pela linha de comando do SO, através do SAPXPG**, o que contorna o IdM, o GRC e a segregação de funções. Ele também espalha um transporte malicioso por todos os sistemas e traz um protótipo de ransomware. Tudo isso fica exposto como ferramenta num servidor MCP com mais de 30 ferramentas. As notas citadas são 3123396, 3594142, 2934135, 1408081, 1589525, 821875, 1421005, 3747649 e 3759472 ([Fonte de fornecedor](https://sapinsider.org/articles/onapsis-research-labs-threat-advisory-the-new-sap-exploitation-toolkit-sapmap?hs-embed-af=t)). A Onapsis não publica os eventos de log a monitorar.

### 7.2 O conteúdo publicado que inspira o nosso

O Sentinel tem regras prontas para o SAP sobre o SAL e os documentos de modificação ([Fonte de fornecedor](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)):
- **log mexido:** desativação do SAL e mudança na configuração do SAL;
- **função e programa:** execução remota não autorizada de função sensível, teste de função na SE37 e programa ABAP dinâmico;
- **web e conexões:** novo manipulador de serviço ICF e conexão RFC dinâmica;
- **mudança no sistema:** debug, dado mudado no debug, mudança no mandante (SCC4), mudança na opção de sistema (SE06) e transação destravada (SM01);
- **logon:** força bruta por RFC, logon de rede inesperada, usuário que cria e usa outro usuário, logon de usuário privilegiado e atribuição de perfil ou papel sensível.

A lista de funções sensíveis do Sentinel traz:
- `SXPG_CALL_SYSTEM`, `SXPG_COMMAND_EXECUTE` e `SXPG_COMMAND_EXECUTE_LONG`;
- `RFC_ABAP_INSTALL_AND_RUN`;
- `BAPI_USER_CREATE1` e `BAPI_USER_PROFILES_ASSIGN`;
- `RSAU_CLEAR_AUDIT_LOG`;
- `TH_REMOTE_TRANSACTION` e `TMS_CI_START_SERVICE`;
- `RFC_READ_TABLE` ([Fonte de fornecedor](https://raw.githubusercontent.com/Azure/Azure-Sentinel/master/Solutions/SAP/Analytics/Watchlists/SAP%20-%20Sensitive%20Function%20Modules.csv)).

As regras ABAP do Sentinel não estão no repositório aberto. Lá ficam só as de BTP, ETD Cloud e LogServ ([Fato], lido no repositório `Azure/Azure-Sentinel` nesta pesquisa). Não consegui ler os padrões do ETD (a página da SAP Help veio vazia): lacuna.

### 7.3 As regras do Cyber Security

O Raio-X já lê no S/4 da RIEVO os eventos do SAL `AU1`, `AU2`, `AU5`, `AU6`, `AUM`, `BU1`, `BUJ`, `DU9`, `CUZ`, `CUK` a `CUP`, `FUJ`, `FUK`, `FUM`, `AUE`, `AUF`, `AUI`, `AUJ`, `AU7` a `AUD`, `AUY` e `AU3` ([Fato](../../tecnico/raiox-s4/zcl_aig_rx_regras.clas.abap)). As regras novas se apoiam neles e em três fontes a mais:

| Regra | O que olha | Fonte | Marca |
|---|---|---|---|
| **Usuário fantasma** (o rastro do SAPMAP) | Um usuário na `USR02`, ou uma atribuição de SAP_ALL na `UST04`, sem o documento de modificação correspondente. A criação por SQL não passa pelo ABAP | `USR02` e `UST04` contra os documentos de modificação de usuário | [Inferência]. É a regra que só existe de dentro |
| Comando de SO pelo SAP | A SM49 ou a SM69 iniciadas (`AU3`), a chamada às funções `SXPG_*` e o início do SAPXPG no log do gateway | SAL, log do gateway (`gw/logging`) | [Fato] o log se lê ([código](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/ABAP/basis/zshow_gwmon_log.prog.abap)); [Inferência] os eventos exatos |
| Chamada remota a função sensível | As funções da lista acima, chamadas por RFC | SAL de chamada RFC, que **hoje não grava no S/4 da RIEVO**, e as estatísticas do UCON | [Fato](../RAIOX_NO_S4.md) o furo |
| Transporte fora da janela | Importação fora da janela de mudança, ou transporte que nasce em produção | O histórico de importação do sistema de transporte | [Inferência] |
| Log mexido | Configuração do SAL mudada, arquivo apagado (`RSAU_CLEAR_AUDIT_LOG`) | SAL (`AUE`, `AUF`, `AUI`, `AUJ`) | [Fato] já está no Raio-X |
| Varredura de serviços web | Muitas respostas 404 e 403 de um mesmo IP, em caminhos diferentes | Log HTTP do ICM | [Inferência] |
| Tentativa contra porta com nota aberta | Requisição ao serviço ICF ou à função RFC que tem nota aberta | Log do ICM, SAL e UCON contra o estado da nota | [Inferência]. É o cruzamento do estudo |
| IA nova entrando por fora | Uma sessão com o padrão de um cliente MCP que não passou pela porta | SAL e log do ICM contra o registro da porta | [Inferência] |

Toda regra passa pela simulação no histórico antes de ligar, como as outras regras do Raio-X ([Inferência], é a regra do catálogo).

## 8. O nosso desenho

### 8.1 Onde roda cada peça

| Peça | Onde | Por quê |
|---|---|---|
| A leitura do boletim e do KEV | **Fora do SAP**, no serviço da porta do produto | O S/4 não precisa sair para a internet. A raspagem do boletim pode quebrar e precisa de manutenção nossa |
| O conteúdo por nota (a faixa de pacote, o patch mínimo de kernel, os itens de conferência) | Escrito por nós a cada Patch Day e entregue por transporte de conteúdo | É o modelo das políticas do Focused Run, que o CoE da SAP escreve à mão por nota ([Fato](https://github.com/SAP-samples/security-services-tools/blob/45018d1457436590940744e7f173bd854ef59488/FRUN_Policies/Note_3594142.xml)) |
| O download das notas | O **SNOTE do cliente**, em lote, com o usuário técnico dele | O canal licenciado ([Fato](https://support.sap.com/en/my-support/knowledge-base/note-assistant.html)) |
| O estado, o uso, a configuração e a detecção | **Dentro do S/4**, no pacote ZAIG, em jobs | É o diferencial do produto |
| O patch virtual na IA | Na porta MCP | É produto nosso |
| A tela | Um app UI5 no launchpad do cliente | Como os outros apps |

### 8.2 Os objetos

Pela decisão de 12/11/2026, a tabela standard vem primeiro e a Z só entra quando nenhuma standard serve ([a decisão](../decisoes/2026-11-12-tabela-no-sap-a-standard-primeiro-a-z-so-se-for-o-caso.md)). Aqui a Z se justifica em três lugares: nenhuma tabela da SAP guarda o estado "efetiva" ou "coberta por patch virtual", nem o conteúdo por nota, nem o KEV.

| Objeto | Tipo | O que faz |
|---|---|---|
| `ZAIG_CS_BOLETIM` | Tabela Z (conteúdo) | Uma linha por nota do boletim: número, CVE, componente, versões, prioridade, CVSS, data e se foi revista |
| `ZAIG_CS_REGRA` | Tabela Z (conteúdo) | Por nota: a faixa de pacote por componente, o patch mínimo de kernel e os itens de conferência (o parâmetro e o valor, o serviço que deve estar inativo, a função que deve estar na fase final) |
| `ZAIG_CS_KEV` | Tabela Z | O recorte SAP do KEV: CVE, data de inclusão, prazo, uso por ransomware |
| `ZAIG_CS_NOTA` | Tabela Z | Por sistema e nota: o estado do app, o uso medido (a janela e a fonte), a exposição, a prioridade e o vínculo com a pendência |
| `ZCL_AIG_CS_NOTAS` | Classe | Lê `CWBNTCUST`, `CWBNTCI`, `CWBCIHEAD`, `CWBCIOBJ`, `OCS_GET_INSTALLED_COMPS` e o kernel de cada instância |
| `ZCL_AIG_CS_USO` | Classe | Junta SUSG, SCMON, UCON (`UCONRFMCALLERATT`), workload, `ICFSERVLOC` e o log do ICM. Resolve o objeto até a porta |
| `ZCL_AIG_CS_CONFIG` | Classe | Parâmetros por `CL_SPFL_PROFILE_PARAMETER`, gateway por `CL_GW_MON`, usuários padrão por `RSUSR003`, RFC, autorizações, SAL. Executa os itens de conferência |
| `ZCL_AIG_CS_PROVA` | Classe | Tira a foto do antes e do depois e grava no Cofre de Evidências |
| As regras novas | Classes de regra do Raio-X | As regras da seção 7.3, no mesmo motor e na mesma simulação |
| A API de entrada | Serviço OData do RAP | Recebe da porta o boletim, o KEV e o conteúdo de regra |
| A pendência | Objeto da Central de Ação | A correção e o patch virtual, com dono, prazo, data de fim e prova |

### 8.3 O ciclo mensal do Patch Day

1. **Dia 0, segunda terça do mês:**
   - a porta lê o boletim e o KEV e empurra para a `ZAIG_CS_BOLETIM` e a `ZAIG_CS_KEV`;
   - o app passa cada nota por um primeiro filtro: componente instalado e versão. O resultado é "não se aplica" ou "possivelmente afetado";
   - o relógio do mês começa.
2. **Dia 0 ou 1:**
   - o job de identificação em lote do SNOTE, agendado pelo Basis, baixa as notas de segurança novas;
   - o app relê as tabelas do SNOTE. A nota baixada passa de "possivelmente afetado" para "falta" ou "não se aplica", pelo próprio status do SNOTE.
3. **Dia 1 a 3:**
   - nós publicamos o transporte de conteúdo do mês, a `ZAIG_CS_REGRA`;
   - o app confirma a faixa de pacote e o kernel e liga os itens de conferência.
4. **A triagem.** Para cada nota que falta:
   - o uso: há chamada em 30 dias? de fora da rede?
   - a exposição: o serviço é público? a função está no grupo liberado do UCON?
   - o KEV;
   - o dado pessoal, pelo Escudo LGPD;
   - o caminho da IA, pela porta.

   Sai uma fila em quatro faixas: **explorada e exposta**, **usada e vulnerável**, **instalada sem uso** e **o resto**.
5. **A decisão**, em três saídas, cada uma uma pendência na Central de Ação:
   - **aplicar**, com a data da janela;
   - **patch virtual**, com o controle, o dono, o aprovador e a data de fim;
   - **aceitar o risco**, com o motivo e a validade.
6. **A execução.** Na onda 1, o Basis executa e o app só confere. Na onda 3, o produto executa o patch virtual depois da aprovação.
7. **A prova.** O app relê o estado:
   - o `PRSTATUS` "implementada por completo";
   - os itens de conferência passando em **todas** as instâncias;
   - para o patch virtual, o controle ativo (`ICFACTIVE` em branco, a fase na `UCONRFCSTATEHEAD`, a entrada na `V_RFCBL_SERVER`).

   A foto do antes e do depois vai ao Cofre. Quem aplicou não fecha a pendência.
8. **A vigília.** Toda hora, as regras de ataque rodam no Raio-X, com o estado da nota ao lado. O patch virtual que vence reabre a pendência. A nota "revista" no boletim do mês seguinte reabre a nota.

### 8.4 O veredito por peça

| Peça | Veredito | O que falta | Complexidade |
|---|---|---|---|
| Ler o boletim mensal | **Possível já**, fora do SAP | Os termos de uso. A manutenção da raspagem | Baixa |
| Ler o KEV | **Possível já** | O caminho de saída (seção 6.2) | Baixa |
| API oficial de notas | **Não existe** | — | — |
| Baixar as notas pelo produto | **Possível, mas não devemos** | — | — |
| Baixar as notas pelo SNOTE do cliente, em lote | **Precisa do Basis**: nota assinada (2836302), usuário técnico, job de identificação em lote (3693201) | A configuração no cliente | Baixa para nós |
| O estado da nota baixada | **Possível já** | O papel de leitura das tabelas técnicas. As letras do `PRSTATUS` lidas no sistema | Baixa |
| Aplicada com o passo manual pendente | **Possível já** pela marca `MANUAL_ACTIVITY`. **Precisa de conteúdo nosso** para a conferência | Um item por nota com passo manual | Média |
| "Possivelmente afetado" antes do download | **Possível já** por componente e versão | — | Baixa |
| A faixa exata de pacote e o patch de kernel | **Precisa de conteúdo nosso** ou do download da nota | O transporte de conteúdo do mês | Média |
| O kernel de cada instância | **Possível já** | Rodar em cada servidor | Baixa |
| O uso por função RFC | **Precisa do Basis**: o UCON configurado, ou o RFC no SAL e no workload | Ligar o UCON no onboarding | Média |
| O uso por serviço ICF | **Possível já** pelo log do ICM, que já é lido no S/4 da RIEVO | Ler em todas as instâncias | Baixa |
| O uso pelo objeto exato | **Precisa do Basis**: SCMON e SUSG ligados | A carga no PRD. A prova da busca reversa | Alta |
| O uso por OData e por app Fiori | **A provar** | A fonte não foi lida nesta rodada | Média |
| Os parâmetros, com o recomendado | **Possível já** (`RSPFRECOMMENDED` a partir do 7.58; o CoE fez o downport para o 7.40) | — | Baixa |
| A ACL do gateway | **Possível já** por `CL_GW_MON` | A autorização de monitor do gateway | Média |
| O message server, os arquivos do SO | **Possível, com cuidado** | `S_DATASET`, caminho fixo | Média |
| Os usuários padrão | **Possível já** pelo `RSUSR003` | — | Baixa |
| As conexões RFC e a confiança | **Possível já** | — | Baixa |
| As autorizações críticas | **Possível já** | — | Média |
| O patch virtual: ICF, UCON, lista de bloqueio | **Possível já** como pendência. **Onda 3** para o produto executar | A aprovação, o executor, o desfazer | Média e alta |
| O patch virtual na IA | **Possível já** | — | Baixa |
| A prova do patch | **Possível já** | — | Média |
| A regra do usuário fantasma | **Possível já** | A prova contra um ataque simulado no S/4 da RIEVO | Média |
| As regras de comando de SO e de RFC sensível | **Precisa do Basis**: os filtros do SAL para o RFC, `gw/logging` | Mudança de configuração do SAL | Média |
| Java, Portal, Web Dispatcher, HANA, BTP | **Não é possível** de dentro do ABAP | Fica no cartão "o que não enxergamos" | — |

### 8.5 O que o Basis do cliente precisa configurar

1. **O SNOTE para nota assinada** (nota 2836302), as conexões `SAP-SUPPORT_PORTAL` e `SAP-SUPPORT_NOTE_DOWNLOAD` com o usuário técnico de comunicação, e o **job de identificação em lote das notas de segurança** (nota 3693201).
2. **O UCON:** `ucon/rfc/active = 1`, a configuração inicial na UCONCOCKPIT e a fase de registro ligada no PRD, para as estatísticas de chamada externa.
3. **O SCMON e a SUSG** no PRD, com a agregação agendada. É opcional, para o uso pelo objeto exato.
4. **Os filtros do SAL** para o logon RFC, a chamada de função RFC e as transações e programas de comando de SO. Hoje o S/4 da RIEVO não os grava ([Fato](../RAIOX_NO_S4.md)).
5. **O log HTTP do ICM** e o **log do gateway** (`gw/logging`) ligados em todas as instâncias.
6. **O usuário técnico do Cyber Security**, com leitura nominal (`S_TABU_NAM`) das tabelas: `CWB*`, `ICF*`, `UCON*`, `USR02`, `UST04`, `UST12`, `AGR_1251`, `AGR_USERS`, `RFCDES`, `RFCSYSACL`, `RFCTRUST`, `TFDIR`, `PFL_INDX`. Ele também precisa de:
   - a leitura dos parâmetros;
   - o monitor do gateway;
   - `S_DATASET` para os logs, em caminho fixo;
   - o `RSUSR003`.

   As autorizações exatas de cada classe estão por provar no S/4 da RIEVO ([Inferência]).
7. **A saída para o KEV**, só se o cliente não usar a porta: a SM59 do tipo G, o certificado na STRUST e o proxy.
8. **As exclusões no SIEM do cliente** para o usuário técnico do produto, se o cliente tiver Sentinel ou ETD.

## 9. Perguntas ao dono

1. **O conteúdo por nota é nosso?** O "aplicada e efetiva" e a faixa exata antes do download dependem de alguém ler cada nota de segurança no Patch Day e escrever a regra, como faz o CoE da SAP no Focused Run. Isso cria uma operação mensal (um analista nosso com S-user) e a pergunta jurídica de derivar regra do texto da SAP. Fazemos, terceirizamos ou ficamos só com o que o SNOTE do cliente traz?
2. **Ler o boletim público da SAP** de forma automática pede conferir os termos com o jurídico. Seguimos com a leitura automática ou com a carga manual do boletim no primeiro cliente?
3. **A saída para a internet:** a porta do produto (fora do SAP) pode ser o único caminho do KEV e do boletim para dentro do S/4? Isso faz da porta um pré-requisito do Cyber Security.
4. **O Basis do cliente vai ligar o UCON e o RFC no SAL?** Sem isso, o "usado ou não" do RFC fica cego, e o RFC é a porta do CVE-2025-42957 e do SAPXPG. Entra no onboarding como obrigatório ou como recomendado?
5. **O SCMON no PRD:** pedimos ao cliente, com a carga parecida com a do UPL, ou o uso pelo objeto exato fica para a onda 2?
6. **O papel do usuário técnico** precisa ler tabelas técnicas que o perfil CONSULTA da nossa Central de Agentes hoje recusa. Criamos um perfil "SEGURANCA" na Central, com a lista nominal de tabelas, e o testamos no S/4 da RIEVO?
7. **A regra do usuário fantasma** pede simular o ataque (criar um usuário direto na tabela) no S/4 da RIEVO. Isso fura o próprio cadastro do sistema de treinamento. Fazemos num mandante isolado?
8. **Quem tem Solution Manager:** lemos o System Recommendations dele (`AGSSR_*`) como fonte a mais até 2027, ou ignoramos e mantemos uma fonte só?
9. **O cliente com Sentinel ou ETD:** o Cyber Security envia o caso enriquecido ao SIEM (onda 3), ou já na onda 1 entregamos a lista de exclusões para o SOC não acusar o produto?

## O que esta pesquisa não conseguiu ler

- A SAP Community recusou a leitura direta (403). As respostas dos fóruns sobre a API de notas e o blog do processamento em lote vêm do resumo da busca.
- Não li as notas da SAP (2836302, 3693201, 2738426, 3098211, 2643357): só os títulos e os resumos.
- As letras do `PRSTATUS` e do `NTSTATUS`, a estrutura da `CWBNTHEAD` e da `CWBCIOBJ` e as tabelas de validade da nota baixada ficaram sem fonte, e a nossa Central de Agentes recusou lê-las no S/4 da RIEVO.
- A estatística do gateway OData (`/IWFND/`), o uso de apps Fiori, a regra de modificação do ICM, os números de evento do SAL para a chamada RFC e o comando de SO, e os padrões do ETD ficaram sem fonte, porque a cota de buscas acabou.
- Não achei função de notas de segurança no Cloud ALM nem a página de System Recommendations do Focused Run (404).
- Os termos de uso do support.sap.com e do SAP for Me para a leitura automática não foram encontrados.

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A primeira versão: a fonte das notas, o estado, o uso, a configuração, o patch virtual, o KEV, a detecção, o desenho com o veredito por peça e as perguntas ao dono |

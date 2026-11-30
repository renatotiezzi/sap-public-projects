# Raio-X por dentro

Versão 1.0 · 25/11/2026

Entregável: A002

Como o app **Raio-X** ("O que aconteceu?": casos, investigação, linha do tempo) do AI Governance for SAP deve funcionar **dentro do S/4HANA do cliente**, e se cada peça é possível. É a pesquisa que sustenta o desenho; o que já existe está em [Os objetos do Raio-X no S/4](../RAIOX_OBJETOS_NO_S4.md), o histórico das rodadas em [O plano de melhoria](../RAIOX_PLANO_DE_MELHORIA.md) e o lugar do app no produto em [O catálogo dos apps](../CATALOGO_DOS_APPS.md).

**Como ler as marcas.** Cada afirmação traz a origem:

- **[Fato]**: documentação da SAP sobre o comportamento do próprio sistema, lei publicada, ou prova feita por nós no S/4 da RIEVO.
- **[Fonte de fornecedor]**: o que um fornecedor diz do próprio produto ou da própria pesquisa (SAP sobre o ETD, Microsoft, Splunk, Onapsis, SecurityBridge, o projeto SAPMAP).
- **[Fórum]**: SAP Community, blogs de consultoria, artigos de imprensa técnica, escritórios de advocacia.
- **[Inferência]**: conclusão nossa a partir do que foi lido ou do conhecimento técnico, sem fonte que a confirme nesta pesquisa.

"(trecho de busca)" quer dizer que só o resumo do buscador foi lido; a página não abriu (a SAP Community e as notas SAP recusam leitura automática).

---

## Em uma página

**O que o Raio-X é.** Um detetive que mora no S/4 do cliente. De hora em hora ele lê o que o próprio SAP já registra (o Security Audit Log, a estatística de carga e o cadastro de usuários), aplica as regras L00 a L18 e entrega uma lista curta de **casos**: uma pessoa ou IA num dia, com a pior gravidade e as evidências. O mercado faz o mesmo **fora** do SAP: o SAP ETD numa nuvem HANA própria, o Microsoft Sentinel e o Splunk num SIEM (o sistema central de eventos de segurança da empresa), a Onapsis num servidor à parte. Só a SecurityBridge roda dentro do ABAP, como nós, e não governa IA [Fonte de fornecedor] ([SecurityBridge](https://securitybridge.com/products/threat-detection-for-sap/)).

**O que as fontes do SAP permitem.** O Security Audit Log (SAL) é a fonte principal e a mais completa: logon, transação, programa, função RFC, mudança de usuário, depuração, mudança de configuração, cada evento com usuário, terminal e programa [Fonte de fornecedor] ([Google SecOps](https://docs.cloud.google.com/sap/docs/secops/sap-security-audit-udm-mapping)). A estatística de carga (STAD) dá o caminho HTTP, o IP e a função RFC, mas some em cerca de 48 horas [Fórum] ([SAP Community](https://archive.sap.com/discussions/thread/268406)); por isso já guardamos os achados em tabela própria. O log de leitura (RAL), o log de tabelas (DBTABLOG) e os documentos de modificação completam a faixa "mudanças na produção". **O limite que não muda:** o que acontece fora do ABAP (o comando no sistema operacional, o SQL direto no banco, o ataque à pilha Java) não aparece nesses logs, e o atacante bom apaga ou desliga o que aparece [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)).

**O que os melhores fazem e nós devemos copiar.**
1. **Somar sinais fracos antes de abrir caso** (o "risk-based alerting" do Splunk: cada sinal soma pontos no usuário, o caso só nasce acima de um limiar, por exemplo 100 pontos em 24 horas) [Fonte de fornecedor] ([Splunk](https://docs.splunk.com/Documentation/ES/7.3.1/RBA/Usedefaultriskincidentrules)).
2. **Limiar por tipo de evento e por sistema** (o Sentinel aceita, por evento do SAL, a gravidade e o limite por hora diferentes em produção e fora dela; o padrão do modelo é 60 por hora em produção e 10 fora) [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)).
3. **Fechar com classificação obrigatória** (verdadeiro positivo, benigno esperado, falso positivo por lógica, falso positivo por dado, indeterminado) e **exceção que expira** (24 horas por padrão no Sentinel) [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/incident-navigate-triage), [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/false-positives)).
4. **Pseudonimizar o usuário** e só revelar com autorização especial quando há indício de ataque, como o ETD [Fonte de fornecedor] ([SAP, Feature Scope Description](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)).
5. **A IA que investiga trabalha em passos pequenos, com saída estruturada e rastreável**, porque a SAP testou e achou alucinação, leitura truncada e resposta diferente para a mesma pergunta [Fonte de fornecedor] ([SAP, webcast de 18/12/2025](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)).

**O SAPMAP.** Kit aberto de ataque ao SAP, lançado em 15/09/2026, GPL 3.0, com servidor MCP que deixa um agente de IA disparar o ataque sozinho (o "AutoPwn") e um módulo de sequestro de dados ("RanSAPware") [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)). A parte antes da senha (rede, pilha Java, Message Server) não se vê de dentro do ABAP. **A parte depois da senha deixa rastro que o Raio-X pode ler**: `RFC_ABAP_INSTALL_AND_RUN` com programa `ZSAPMAP_*`, `RFC_READ_TABLE` em `RSECTAB`, `RFCDES` e `OA2C_*`, usuário novo seguido de logon, `SAP_ALL` dado a quem não é administrador, destino RFC novo, parâmetro de log mudado na memória [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)).

**O veredito.** Todas as peças pedidas pelo catálogo são possíveis dentro do S/4, com três ressalvas: (1) a "lupa" automática muda a configuração de segurança e precisa da decisão do dono e do Basis; (2) o "Pergunte ao Investigador" depende de um modelo de linguagem fora do S/4 e só é confiável se responder só com o que está no caso, citando a linha; (3) a detecção do SAPMAP é parcial por natureza (só o pós-logon). A ordem sugerida: o caso persistido com ciclo de vida e soma de sinais (média), a faixa da produção na linha do tempo (média), o fechamento em um clique com medição de falso positivo (baixa), a pseudonimização (média), as regras de pós-exploração tipo SAPMAP (média), o envio ao SOC por HTTP (média) e, por último, o Investigador (alta).

---

## 1. O que cada fonte do SAP registra, e o que o atacante escapa

### 1.1 Security Audit Log (SAL)

O SAL é o diário de segurança do servidor ABAP: o núcleo do SAP (o "kernel") grava cada evento que passa por um filtro configurado.

**Configuração e versões.**
- Desde o SAP_BASIS 7.50 a configuração é na `RSAU_CONFIG` e a leitura na `RSAU_READ_LOG` (antes `SM19` e `SM20`); a partir do 7.50 SP02 cabem 90 filtros [Fórum] ([SAP Community, DOC-60743](https://scn.sap.com/docs/DOC-60743), trecho de busca). As FAQs são as notas 539404 e 2191612 e a recomendação de filtros é a nota 2676384 [Fórum] (idem).
- Os parâmetros clássicos são `rsau/enable` (liga) e `rsau/selection_slots` (quantos filtros); o perfil estático fica no banco, e os arquivos de log vão para o sistema de arquivos (`DIR_AUDIT`, `FN_AUDIT`) [Fato] ([SAP Help](https://help.sap.com/doc/saphelp_nw73ehp1/7.31.19/en-US/97/51acc340474445ade287ff397706b9/content.htm)). A partir do 7.52, a ativação é a marca "Static security audit active" na `RSAU_CONFIG` [Fórum] ([Rackspace](https://docs.rackspace.com/blog/introduction-to-sap-security-audit-log/)).
- Desde o 7.50 SP03 o destino pode ser **o banco**, nas tabelas `RSAU_BUF_DATA` ou `RSAU_LOG`, que então precisam de arquivamento e limpeza [Fato] ([KBA 3137004](https://userapps.support.sap.com/sap/support/knowledge/en/3137004), trecho de busca).
- Existe proteção de integridade dos arquivos (`rsau/integrity`, notas 2033317 e 1810913) [Fórum] ([DOC-60743](https://scn.sap.com/docs/DOC-60743), trecho de busca).
- O relatório `RSAU_INFO_SYAG` (nota 1970644) lista todos os eventos e quais estão ativos; o `RSAU_SYNC_EVENTS` atualiza as definições de evento [Fórum] (idem).
- Uma KBA registra que o log pode continuar ativo depois de `rsau/enable = 0` e reinício, ou seja, desligar pelo parâmetro não é garantido [Fato] ([KBA 3380209](https://userapps.support.sap.com/sap/support/knowledge/en/3380209), trecho de busca).

**O que cada registro traz.** Usuário e alias, classe do usuário, terminal (IP ou nome, inclusive IPv6), transação, programa, mandante, o identificador da mensagem (por exemplo `AU1`) e até quatro parâmetros [Fonte de fornecedor] ([Google SecOps](https://docs.cloud.google.com/sap/docs/secops/sap-security-audit-udm-mapping)).

**Os eventos que importam ao Raio-X.** O significado vem do uso nas regras públicas do Sentinel para SAP, que as nomeiam [Fonte de fornecedor] ([Azure-Sentinel, Scheduled.json](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/SAP/Analytics/Alerts/Scheduled.json); [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)), salvo outra marca:

| Família | IDs | O que é | Uso no Raio-X |
|---|---|---|---|
| Logon | `AU1` (diálogo, sucesso), `AU2` (falha), `AU5` (logon RFC), `AU6`, `AUO`, `BU1` (as falhas usadas na regra de força bruta) | Quem entrou, por onde, de que IP | L00 a L02, rede inesperada, vários IPs (L12) |
| Logon privilegiado | `AUM` (tentativa de logon de diálogo de usuário privilegiado, como o Sentinel descreve) | Usuário sensível entrando | Usuário técnico usado por pessoa |
| Transação e programa | `AU3` (transação iniciada), `AUW` (programa iniciado; também o teste de função na `SE37`) | O que a pessoa abriu | Transação sensível, `SE16`/`SE16N`, programa obsoleto |
| Função remota | `AUK` (chamada RFC de função) | Qual função foi chamada de fora | `RFC_READ_TABLE` (L11), código por RFC (L15) |
| Usuário e autorização | `AU7`, `AU8`, `AU9`, `AUA`, `AUD` (mudanças no usuário), `AUB` (autorizações mudadas), `AUR`, `AUT` (valor de autorização crítica novo), `BU2` (senha mudada), `BUV`, `BUW`, `DUH` | Quem mexeu em quem | Usuário criado e usado, `SAP_ALL` dado |
| Configuração do próprio log | `AUE`, `AUF`, `AUI`, `AUJ` (o `AUJ` é a desativação), `FU0` | Alguém mexeu no SAL | L00, a "fonte cega" |
| Transação destravada | `AUQ` | `SM01` liberou transação | Faixa da produção |
| Depuração | `CUK` (depuração em C), `CUL` (**valor mudado no depurador**), `CUM` a `CUP` (outras ações de depuração) | Debug, e debug com mudança de valor | Faixa da produção |
| Tabela | `DU9` (acesso genérico a tabela em diálogo) | `SE16` e parecidas | L03 |
| Sistema e mandante | `EU1` (opções de mudança do sistema, `SE06`), `EU2` (configuração do mandante, `SCC4`) | **Mandante aberto para mudança** | Faixa da produção |
| Transporte | `BU4` (ordem com objeto crítico de segurança) [Fórum] ([Rackspace](https://docs.rackspace.com/blog/introduction-to-sap-security-audit-log/), trecho de busca) | Ordem perigosa | Faixa da produção |
| Callback RFC | `DUI`, `DUJ`, `DUK` (simulação e recusa do callback) [Fonte de fornecedor] ([Pathlock](https://pathlock.com/sap-security-audit-log-recommendations-for-optimal-monitoring/)) | Sistema chamado devolvendo chamada | Movimento lateral |
| Tabela por RFC | `CUZ` (acesso genérico a tabela por RFC) [Inferência]: usado pela nossa lupa, sem fonte nesta pesquisa | Leitura de tabela de fora | L11 |

**Filtros recomendados.** Um filtro com tudo para `SAP*` e usuários de suporte em todos os mandantes; um com todos os eventos "só críticos" para todos; um com tudo para usuários de emergência (`NOTFALL*`, `FF*`); logon e transação para `DDIC`; e os eventos de callback RFC quando se protege o callback [Fonte de fornecedor] ([Pathlock](https://pathlock.com/sap-security-audit-log-recommendations-for-optimal-monitoring/)). A classe 32 (mudança de usuário) pode ficar desligada porque o mesmo dado está nos documentos de modificação de usuário [Fonte de fornecedor] (idem).

**Volume e desempenho.** Um perfil de exemplo exclui `AUW`, `AU5`, `AUK`, `CUV`, `DUR` e `EUE` do filtro geral, justamente os de maior volume [Fórum] ([Rackspace](https://docs.rackspace.com/blog/introduction-to-sap-security-audit-log/)). Consequência [Inferência]: no cliente real, o Raio-X **não pode contar com `AUK` e `AU5` ligados para todos**; por isso a função RFC vem também da estatística, e a lupa liga esses eventos só para o suspeito.

**Retenção.** O SAL em arquivo fica até alguém apagar; o tamanho por arquivo e por dia é parâmetro e a limpeza é administrativa [Inferência]: o comportamento do `RSAU_FILE_ADMIN` e dos limites de disco não foi confirmado nesta pesquisa. Em banco, exige arquivamento [Fato] ([KBA 3137004](https://userapps.support.sap.com/sap/support/knowledge/en/3137004), trecho de busca).

**Como lemos hoje.** Pela API standard `RSAU_API_GET_LOG_DATA`, de hora em hora [Fato] ([os objetos do Raio-X](../RAIOX_OBJETOS_NO_S4.md)). A mesma API é a que o projeto SAPMAP recomenda ao defensor para levar o SAL ao SIEM [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)).

### 1.2 Read Access Logging (RAL)

O RAL registra **quem leu** um campo sensível (não quem mudou). Canais: RFC, Dynpro, Web Dynpro e serviços web [Fato] ([SAP Help](https://help.sap.com/saphelp_nwpi711/helpdata/en/c8/747a52e97b9f11e10000000a441470/content.htm), trecho de busca), e o Gateway (OData), configurado pela `SRALMANAGER` com o nome e a versão do serviço [Fórum] ([SAP Community](https://community.sap.com/t5/technology-blogs-by-sap/read-access-logging-in-gateway/ba-p/13410970), trecho de busca). O canal RFC exige `sec/ral_enabled_for_rfc = 1` [Fórum] ([SAP Community](https://blogs.sap.com/2015/05/15/read-access-logging-dynpro-configuration-step-by-step-guide/), trecho de busca). Cada registro pertence a uma **finalidade** ("logging purpose"), e o arquivamento (objeto `SRAL`, programa `SRAL_WRI`) e a retenção são definidos por finalidade [Fato] ([SAP Help](https://help.sap.com/SAPHELP_SCM700_EHP02/helpdata/EN/6c/29a1540a5a45c2b7d6763a183e2788/content.htm), trecho de busca).

**Limites.** O RAL só registra o que foi configurado, campo a campo e canal a canal [Inferência]. Não encontramos fonte que diga se o console SQL do ADT ou a prévia de dados passam pelo RAL; nossas rodadas mostram que o **ADT deixa rastro na estatística** (o caminho `/sap/bc/adt/datapreview/...`), que é como a L10 os pega [Fato] ([o plano de melhoria](../RAIOX_PLANO_DE_MELHORIA.md)). Desde 18/11/2026 o Raio-X não mexeu no RAL do S/4 da RIEVO [Fato] ([os objetos](../RAIOX_OBJETOS_NO_S4.md)).

### 1.3 Estatística de carga (STAD, ST03, `SWNC_STATREC_READ`)

A estatística é feita para medir desempenho, não segurança, mas cada passo de diálogo, RFC e HTTP vira um registro com usuário, terminal, transação ou programa e tempos.

- Os arquivos de estatística são horários; `stat/max_files` define quantos ficam, padrão 48 (cerca de 48 horas), máximo 99 [Fórum] ([SAP Community](https://archive.sap.com/discussions/thread/268406), trecho de busca). Para mais tempo, o job `SAP_COLLECTOR_FOR_PERFMONITOR` agrega para a ST03, que perde o detalhe por passo [Fórum] ([SAP Community](https://community.sap.com/t5/technology-blog-posts-by-sap/stat-files-for-transaction-stad/ba-p/13166326), trecho de busca).
- `stat/rfcrec` limita os sub-registros RFC por passo, padrão 5; subir enche o disco [Fórum] (idem).
- No S/4 da RIEVO provamos que a estatística traz **o caminho HTTP** (o sub-registro), **o IP de origem** no registro principal RFC e **o nome da função RFC** quando o sub-registro existe [Fato] ([o plano de melhoria](../RAIOX_PLANO_DE_MELHORIA.md)).
- **Limite:** a estatística é por instância (cada servidor de aplicação tem os seus arquivos) [Inferência]; num cliente com vários servidores, a leitura tem de passar por todos. Ela pode ser reduzida pelo Basis (`stat/level`) [Inferência]. Por isso o Raio-X grava o que achou em `ZRIEVO_ACHADO`, a memória que sobrevive às 48 horas [Fato] ([os objetos](../RAIOX_OBJETOS_NO_S4.md)).

### 1.4 SCMON e SUSG (uso de código)

O SCMON registra **que código rodou** (função, método, classe) e qual transação ou processo chamou, sem dado de desempenho; guarda 7 dias por padrão, até 365 recomendados; a SUSG agrega esse uso por período e tira fotografias [Fórum] ([SAP Community](https://community.sap.com/t5/abap-blog-posts/scmon-setup-and-execution-guide/ba-p/14363378), [SAP Community](https://blogs.sap.com/2019/02/27/aggregate-usage-data-in-your-production-system-with-susg-transaction/), trechos de busca). O dado agregado não é exibível nem na SUSG nem no SCMON [Fórum] (idem). **Uso no Raio-X** [Inferência]: não diz quem; serve para a linha de base de "o que este sistema costuma executar" (um programa `Z` que nunca rodou e roda às 3h é sinal) e não para o caso da pessoa.

### 1.5 Log de tabelas (DBTABLOG, `rec/client`, SCU3)

- O registro de mudança em tabela depende de três coisas: o parâmetro `rec/client` (que mandantes; o S/4HANA traz `ALL`), o parâmetro do transporte `RECCLIENT` (mudanças importadas) e a marca "Log data changes" de cada tabela; os registros vão para a `DBTABLOG` e se leem na `SCU3` [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/value-table-change-logging-sap-customizing-data/)).
- **Não registra:** tabelas de aplicação (classe de entrega A, de alto volume), tabelas sem a marca, e o código pode desligar o registro explicitamente, o que serve de desvio [Fonte de fornecedor] (idem).
- Desempenho: tabela muito alterada com registro ligado causa problema sério de volume; a limpeza é pela `SCU3`, `RSTBPDEL` ou o objeto de arquivamento `BC_DBLOGS` [Fonte de fornecedor] (idem).
- **Uso no Raio-X:** a faixa "mudanças na produção" (customizing alterado direto em produção). O SAPMAP recomenda ligar a `DBTABLOG` para `USR02`, `USR04`, `USRBF2`, `UST04`, `RFCDES`, `RFCTRUST`, `USREFUS` [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)).

### 1.6 Documentos de modificação (CDHDR, CDPOS) e mudanças de usuário

- Os documentos de modificação são o "antes e depois" dos objetos de negócio (pedido, fornecedor, usuário), gravados pela aplicação; o Sentinel usa esse log para a atribuição de perfil e papel sensíveis e para o valor de autorização crítico novo [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)).
- As mudanças de usuário ficam nos documentos de modificação de usuário, consultados pela SUIM [Fonte de fornecedor] ([Pathlock](https://pathlock.com/sap-security-audit-log-recommendations-for-optimal-monitoring/)); as tabelas `USH02`, `USH04`, `USH10` e `USH12` são as de histórico [Inferência]: nome das tabelas não confirmado nesta pesquisa.
- **Limite:** só registram o que passa pela aplicação (SU01, PFCG, BAPI). A inserção direta no banco não deixa documento [Inferência], e é exatamente o que o SAPMAP faz [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)).

### 1.7 Log do sistema (SM21), log do gateway, log HTTP do ICM, transportes, banco

| Fonte | O que dá | Marca |
|---|---|---|
| SM21 | As recusas do UCON ("UCON RFC Rejected"); o **sumiço** de recusas que eram frequentes é sinal de que o UCON foi desligado | [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |
| Gateway RFC (`gw/logging`, `reg_info`, `sec_info`) | O gateway é a porta das chamadas RFC e dos programas registrados. Com `sec_info` aberto, um sistema do atacante executa comando do sistema operacional pelo `sapxpg` sem passar por autorização; com `reg_info` aberto, um programa falso se registra. `gw/sim_mode = 1` registra mas deixa passar | [Fórum] ([E3 Magazine](https://e3mag.com/en/importance-of-the-sap-gateway-for-security/)); [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |
| Log HTTP do ICM e do Web Dispatcher | O pedido HTTP com caminho, método e agente; o SAPMAP se identifica com `SAPMAP/1.0` ou o `urllib` do Python | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)). O ETD recebe pelo kernel os logs HTTP do servidor, do cliente e do Web Dispatcher [Fonte de fornecedor] ([SAP, FSD](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)). O formato do log (`icm/HTTP/logging_0`) não foi confirmado nesta pesquisa [Inferência] |
| Transportes (`E070`, `E071`, log do TMS) | O que foi importado, quando e por quem. O SAPMAP propaga uma ordem maliciosa entre sistemas como um verme | [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)); as tabelas [Inferência] |
| Histórico de parâmetros (`RSPFL_HISTORY_DISPLAY`) | Cada mudança dinâmica de parâmetro; vigiar `gw/logging`, `rdisp/TRACE`, `rec/client`, `rsau/*` | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |
| Auditoria do HANA | O que é feito direto no banco (apagar `DBTABLOG`, inserir em `USR02`). O Sentinel tem regras para mudança e desativação da trilha do HANA, lidas por syslog do Linux | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense); [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)) |

### 1.8 O que o atacante escapa

| Desvio | Rastro que fica | O que o Raio-X pode fazer | Marca |
|---|---|---|---|
| Desligar um filtro do SAL direto na memória (`RSAU_UPD_AUDIT_CONFIG`), sem atualizar o "alterado por" | Nenhum no SAL | Ler `RSAU_API_GET_CONFIG` de tempos em tempos e comparar com o perfil gravado (`RSAUPROF`); diferença é caso crítico | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |
| Desativar o SAL pelo caminho normal | `AUJ` e os eventos de configuração | Já é a L00 ("fonte cega") | [Fonte de fornecedor] ([Sentinel](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/SAP/Analytics/Alerts/Scheduled.json)) |
| Mudar parâmetro na memória (`TH_CHANGE_PARAMETER`), por exemplo `ucon/rfc/active = 0` | Sem evento do SAL; fica no histórico de parâmetros | Fotografar os parâmetros críticos a cada coleta | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |
| Apagar linhas da `DBTABLOG` | Nada no ABAP (a tabela é classe L) | Buraco na numeração por processo e servidor; auditoria do HANA | [Fonte de fornecedor] (idem) |
| Criar usuário por SQL direto em `USR02`/`UST04`/`USRBF2` via `sapxpg` | Sem documento de modificação | Usuário que aparece no cadastro sem `AU7` correspondente, seguido de logon | [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)); a regra [Inferência] |
| Esperar a estatística girar | Some em cerca de 48 h | Já gravamos a cada hora | [Fato] ([os objetos](../RAIOX_OBJETOS_NO_S4.md)) |
| Usar um usuário técnico de interface | O ruído normal da interface | A linha de base por usuário (L17) e a marca "usuário técnico" na L11 | [Fato] ([o plano de melhoria](../RAIOX_PLANO_DE_MELHORIA.md)) |
| Ataque antes da senha (rede, Java, Message Server) | Só na rede, no SO e nos logs Java | Fora do alcance de dentro do ABAP; dizer isso ao cliente | [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |

---

## 2. Como os outros fazem

### 2.1 SAP Enterprise Threat Detection (ETD)

- **Arquitetura.** Os logs saem dos sistemas, são **pseudonimizados**, enriquecidos e normalizados num modelo semântico e carregados no HANA [Fonte de fornecedor] ([SAP Learning](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/investigating-sap-enterprise-threat-detection-cloud-edition_b4d807e6-9872-4a47-9418-05b5f201a2cc)). A edição em nuvem roda no BTP com HANA Cloud e lê ABAP, HANA e Java; uma API no kernel do ABAP envia direto o SAL, o RAL e os logs HTTP do servidor, do cliente e do Web Dispatcher [Fonte de fornecedor] ([SAP, FSD 2026](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)).
- **Modelo semântico e "log learning".** Mensagens de várias fontes são normalizadas para buscar através de logs; o modelo descreve atores que fazem ações, e o "log learning" aprende os tipos de linha de um log novo para ligá-los a eventos e atributos semânticos [Fórum] ([SAP Community](https://blogs.sap.com/2016/12/29/sap-enterprise-threat-detection-semantic-events-and-attributes/), trecho de busca).
- **Padrões.** Regras que comparam o log e levantam alerta, agrupadas por tema em "workspaces"; vieram do guia de auditoria ERP da DSAG, do laboratório de anomalias e das notas de segurança; exemplos: força bruta, logon suspeito, recurso crítico, depuração não autorizada, manipulação de dado [Fonte de fornecedor] ([SAP Learning](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/investigating-sap-enterprise-threat-detection-cloud-edition_b4d807e6-9872-4a47-9418-05b5f201a2cc)). São cerca de 150 casos de uso prontos, executados por job, e o cliente cria os seus do zero ou a partir dos da SAP [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)); criar padrão não exige código [Fonte de fornecedor] ([SAP, FSD](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)).
- **Alerta, agregação e investigação.** Alertas parecidos são agregados numa investigação, hoje por critério "muito estrito", com plano de similaridade mais flexível; a recomendação é gerada por modelo com lacunas preenchidas pelo cabeçalho, pelo detalhe e pelos eventos do alerta; o modelo de recomendação pode ser escrito com ajuda de IA; o raciocínio sobre usuário e ambiente (UEBA) estava em desenvolvimento a partir do 1º e 2º trimestres de 2026 [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)). O relatório da investigação traz o que aconteceu e quando, as conclusões do investigador, a mitigação e os eventos que dispararam [Fonte de fornecedor] ([SAP Learning](https://learning.sap.com/courses/exploring-the-principles-of-sap-governance-risk-and-compliance/investigating-sap-enterprise-threat-detection-cloud-edition_b4d807e6-9872-4a47-9418-05b5f201a2cc)).
- **A proporção que importa.** Os analistas da própria SAP tratavam cerca de 15.000 alertas e 700 investigações por mês [Fonte de fornecedor] ([SAP Community](https://blogs.sap.com/t5/technology-blogs-by-sap/security-for-the-intelligent-enterprise-how-sap-leverages-its-own-cyber/ba-p/13383328), trecho de busca). Isso dá cerca de 1 investigação para 21 alertas [Inferência]: é a razão para o Raio-X mostrar casos, não achados.
- **Pseudonimização e laboratório forense.** O dado de usuário é pseudonimizado; quem tem a autorização faz a "resolução de identidade" quando há indício de ataque ou abuso; há análise forense básica para descobrir variantes desconhecidas; o sistema registra o que cada usuário do ETD fez; a SAP ajusta a retenção [Fonte de fornecedor] ([SAP, FSD](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)). No serviço gerenciado, a equipe da SAP separa verdadeiro de falso positivo e manda um relatório por mês [Fonte de fornecedor] (idem). Há um job que regenera os pseudônimos [Fato] ([KBA 3461764](https://userapps.support.sap.com/sap/support/knowledge/en/3461764), trecho de busca).
- **A lição sobre IA.** A SAP pesquisou perguntar a um modelo de linguagem "quão crítico é este objeto" e achou: resposta diferente a cada vez, leitura truncada de documento grande, alucinação de objeto inexistente, formato instável e falta de rastreio. O que funcionou: **prompts pequenos sem contexto, a saída de um passo como entrada do próximo, pedir que diga "não sei", exemplo de JSON obrigatório e um humano conferindo cada passo**; três respostas agregadas pela mediana da nota [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)).

### 2.2 Microsoft Sentinel para SAP

- **Dados.** O conector sem agente coleta `ABAPAuditLog`, `ABAPAuthorizationDetails`, `ABAPChangeDocsLog` e `ABAPUserDetails`; spool, ordens de transporte, log de tabelas e Java ficam numa extensão da comunidade [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-log-reference), [Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)).
- **Monitor dinâmico do SAL.** Duas regras: a **determinística** (a cada 10 minutos, para os eventos fáceis de definir) e a **de anomalia** (a cada hora, com aprendizado de máquina não supervisionado para tirar o ruído). Uma lista de configuração diz, por ID de mensagem, a gravidade em produção e fora, o limite por hora em produção e fora, os papéis, perfis ou etiquetas a excluir e se o evento vai para a regra determinística ou de anomalia [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)).
- **Exclusão sem depender do Basis.** A etiqueta do SOC (por exemplo `GenericTablebyRFCOK` no usuário de serviço) tira o usuário de um tipo de evento; uma função sugere as etiquetas a aplicar [Fonte de fornecedor] (idem).
- **Regras prontas** com correlação: "usuário cria e usa usuário novo" (criar na SU01 e logar com ele do mesmo IP), "usuário destravado e usado por outro", "dado mudado durante a depuração", "logon de rede inesperada", "execução remota não autorizada de função sensível" (compara com o perfil de autorização, ignorando autorização mudada há pouco), "mudança de configuração do mandante", "desativação do SAL" [Fonte de fornecedor] (idem).
- **Resposta.** Playbooks que travam o usuário com aprovação no Teams, inclusive pela SAP Integration Suite, e que religam o SAL se alguém desligar, sem aprovação, pela gravidade [Fonte de fornecedor] (idem).

### 2.3 Splunk

- **Risk-based alerting (RBA).** Cada detecção grava uma atribuição de risco num índice de risco, sem alertar; o "notable" (o caso) só nasce no limiar. Regras padrão: risco acima de 100 por objeto em 24 horas; mais de 3 táticas MITRE ATT&CK em 7 dias; usuário mais de dois desvios-padrão acima dos pares [Fonte de fornecedor] ([Splunk](https://docs.splunk.com/Documentation/ES/7.3.1/RBA/Usedefaultriskincidentrules)). O ajuste é pelo limiar, pelos modificadores de risco e pela janela; RBA sem curadoria gera tanto alerta quanto o tradicional [Fonte de fornecedor] ([Splunk](https://docs.splunk.com/Documentation/ES/7.1.1/RBA/AdjustRiskThreshold)). O próprio Splunk diz que clientes reduzem de 30% a 80% o volume de alertas [Fonte de fornecedor] ([Splunk](https://www.splunk.com/en_us/pdfs/resources/solution-guide/embark-on-your-risk-based-alerting-journey-with-splunk.pdf), trecho de busca).
- **SAP.** Para a falha do Visual Composer, a história de detecção do Splunk usa rede (Suricata) e processo do sistema operacional (Sysmon), não log do SAP [Fonte de fornecedor] ([Splunk Research](https://research.splunk.com/stories/sap_netweaver_exploitation/)). Não encontramos documentação pública do "Splunk for SAP" que descreva o modelo de caso (lacuna desta pesquisa).

### 2.4 SecurityBridge

Roda dentro da pilha ABAP, num namespace próprio, com um controlador central e agentes; analisa os logs em tempo real, procura padrões de ataque e anomalias de comportamento, e encaminha ao SOC o evento enriquecido (Splunk, ArcSight, LogRhythm, QRadar, Sentinel), com o argumento de que mandar o SAL cru ao SIEM afoga o SOC [Fonte de fornecedor] ([SecurityBridge](https://securitybridge.com/products/threat-detection-for-sap/)). Tem linha do tempo de eventos contra uma linha de base [Fonte de fornecedor] (idem, trecho de busca). O conector do Sentinel para a SecurityBridge aparece como descontinuado [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/fi-fi/azure/sentinel/data-connectors/securitybridge-threat-detection-for-sap), trecho de busca). Não há documentação pública do algoritmo da linha de base (lacuna desta pesquisa).

### 2.5 Onapsis Defend

O alerta traz gravidade, nota de anomalia, causa raiz e passos de correção, com usuário e destino [Fonte de fornecedor] ([Onapsis](https://onapsis.com/resources/datasheets/defend-onapsis/), trecho de busca). A Onapsis diz ter mais de 2.600 regras; um revendedor fala em mais de 2.500 regras e mais de 60 modelos de alerta (os números não batem) [Fonte de fornecedor] (idem; [SoftwareOne](https://platform.softwareone.com/product/onapsis-defend/PCP-9337-9044), trecho de busca). Exporta para SIEM, syslog e SOAR, e se integrou ao Sentinel em 30/09/2025 [Fonte de fornecedor] ([Business Wire](https://www.businesswire.com/news/home/20250930275075/en/Onapsis-Partners-with-Microsoft-to-Boost-Enterprise-Defense-with-End-to-End-SAP-Security-Monitoring)). Tem regras para as falhas do SAPMAP, inclusive durante a aplicação das notas [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)).

### 2.6 UEBA no SAP: as técnicas

UEBA ("user and entity behavior analytics") é comparar o que alguém faz com o normal dele e dos pares. As técnicas que aparecem nas fontes:

| Técnica | Quem usa | Como vale no Raio-X |
|---|---|---|
| Linha de base por usuário e hora | Nossa L17, 30 dias em `ZRIEVO_PERFIL` [Fato] ([os objetos](../RAIOX_OBJETOS_NO_S4.md)) | Estender para "o normal da própria IA": ferramenta, volume, hora, tabela |
| Desvio sobre os pares | Splunk, dois desvios-padrão [Fonte de fornecedor] ([Splunk](https://docs.splunk.com/Documentation/ES/7.3.1/RBA/Usedefaultriskincidentrules)) | Pares = mesmo papel ou mesma IA em outro sistema |
| Limiar de volume por evento | Sentinel, por hora e por tipo de sistema [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)) | Tabela de limiares por regra e papel do sistema |
| Anomalia sem supervisão | Sentinel [Fonte de fornecedor] (idem) | Não no ABAP, de início [Inferência]: estatística simples (média e desvio) cobre o piloto |
| "O que fez antes do alerta" | ETD, pesquisa de UEBA [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)) | É o dossiê: a linha do tempo das horas anteriores |
| Pode fazer contra fez | Sentinel compara a função chamada com o perfil de autorização [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)) | A autorização existe no S/4; o Raio-X lê de dentro |

---

## 3. SAPMAP e as técnicas conhecidas: o rastro e a regra escrevível de dentro

### 3.1 O SAPMAP

- Lançado em 15/09/2026 no GitHub, GPL 3.0; a Onapsis não via exploração ativa na data do artigo [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)). O projeto se descreve como "o BloodHound do SAP": descobre sistemas, mapeia as ligações RFC, explora o gateway e a configuração fraca e desenha o movimento lateral [Fonte de fornecedor] ([GitHub](https://github.com/SecuritySilverbacks/SAPMAP)). Passou para o guarda-chuva OWASP CBAS [Fonte de fornecedor] ([SecurityBridge](https://securitybridge.com/press/sapmap-owasp-attack-path-mapping/), trecho de busca).
- **O servidor MCP:** mais de 30 ferramentas e recursos, com o AutoPwn (varrer, explorar, enriquecer, propagar) e o RanSAPware (cifrar dado de negócio por funções do SAP e mandar o pedido de resgate) expostos para um agente chamar direto [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)). Outro resumo fala em 29 ferramentas mais uma de passagem [Fórum] (trecho de busca sobre o [GitHub](https://github.com/SecuritySilverbacks/SAPMAP)); os números não batem.
- **As falhas que ele usa:** ICMAD (CVE-2022-22536, nota 3123396), Visual Composer (CVE-2025-31324, nota 3594142), 10KBlaze (notas 821875, 1421005, 1408081), RECON (CVE-2020-6287, nota 2934135), execução remota pelo `SXPG`, a `ConfigServlet` do Java, OVERPASS (CVE-2026-44756, nota 3747649) e S4GET (CVE-2026-58240, nota 3759472), as duas últimas corrigidas em 08/09/2026 [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)). O próprio projeto descreve a CVE-2026-58240 como o registro falso no gateway do ASCS do Message Server [Fonte de fornecedor] ([GitHub](https://github.com/SecuritySilverbacks/SAPMAP)); a ligação entre o nome "S4GET" e essa CVE não está clara nas fontes.
- **Depois do logon:** criação de usuário por injeção SQL em `USR02`, `UST04` e `USRBF2` via `SAPXPG` (passando por fora da gestão de identidade, do GRC e da segregação de funções), propagação por transporte e o RanSAPware [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/sapmap/)).

### 3.2 As outras técnicas e onde ficam

| Técnica | Onde roda | Rastro | Visível de dentro do S/4 ABAP? |
|---|---|---|---|
| Visual Composer (CVE-2025-31324) | Pilha **Java** | `POST /developmentserver/metadatauploader`, JSP novo em `irj/root` (`helper.jsp`, `cache.jsp`), acesso depois a `/irj/<nome>.jsp`; o log de acesso HTTP do Java e o `defaultTrace` [Fonte de fornecedor] ([Onapsis e Mandiant](https://github.com/Onapsis/Onapsis-Mandiant-CVE-2025-31324-Vuln-Compromise-Assessment); [Rapid7](https://www.rapid7.com/blog/post/2025/04/28/etr-active-exploitation-of-sap-netweaver-visual-composer-cve-2025-31324/)) | **Não.** O S/4 é ABAP; o Java é outro servidor [Inferência] |
| RECON (CVE-2020-6287) | Pilha Java | `POST /CTCWebService/CTCWebServiceBean` [Fonte de fornecedor] ([SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) | Não |
| ICMAD (CVE-2022-22536) | ICM, presente também no ABAP | Difícil separar o pedido malicioso do normal; explorável com proxy na frente; o rastro está no proxy [Fórum] ([Tenable](https://tenable.com/blog/cve-2022-22536-sap-patches-internet-communication-manager-advanced-desync-icmad), trecho de busca; [CERT-EU](https://cert.europa.eu/publications/security-advisories/2022-011/)) | Pouco: o S/4 pode só dizer "o kernel está sem a nota" [Inferência] |
| Gateway `sapxpg` e `reg_info` | Gateway RFC | Comando do SO pelo `sapxpg` sem autorização; programa registrado falso [Fórum] ([E3 Magazine](https://e3mag.com/en/importance-of-the-sap-gateway-for-security/)) | Parcial: o ABAP lê a configuração (`sec_info`, `reg_info`, `gw/sim_mode`) e o que vier depois no SAL [Inferência] |

### 3.3 As regras que o Raio-X pode escrever de dentro

As linhas abaixo vêm do guia de defesa do próprio SAPMAP [Fonte de fornecedor] ([SAPMAP, Detection & Defense](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)), das regras do Sentinel [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)) e do que já temos; a fonte de leitura e a complexidade são [Inferência].

| Regra proposta | Fonte de leitura | Já temos? | Complexidade |
|---|---|---|---|
| Código instalado e rodado por RFC (`RFC_ABAP_INSTALL_AND_RUN`, `SXPG_*`, `RPY_PROGRAM_INSERT`), com destaque para programa `ZSAPMAP_*` | SAL `AUK`, estatística RFC | Sim, a L15 | Baixa (só o destaque do nome) |
| Leitura genérica de tabela de segredo: `RSECTAB`, `RFCDES`, `OA2C_*`, `USR02` | SAL `DU9`/`CUZ`/`AUK`, estatística | Em parte (L03, L11): falta a lista de "tabelas de segredo" com peso maior | Baixa |
| Usuário novo seguido de logon (o mesmo IP do criador) | SAL `AU7` + `AU1`/`AU5` | Não | Baixa |
| **Usuário que existe sem `AU7`** (criado por fora: injeção em `USR02`) | Comparar o cadastro (`USR02`, data de criação) com o SAL do período | Não | Média |
| `SAP_ALL` ou `SAP_NEW` dado a quem não é administrador | Documentos de modificação de usuário, SAL `AUB` | Não | Baixa |
| Destino RFC novo (TCP/IP ou HTTP) | `RFCDES` com `DBTABLOG`, ou fotografia a cada coleta | Não | Baixa |
| Filtro do SAL na memória diferente do perfil gravado | `RSAU_API_GET_CONFIG` contra `RSAUPROF` | Não | Média |
| Parâmetro crítico mudado na memória (`gw/logging`, `rec/client`, `rsau/*`, `ucon/rfc/active`) | Fotografia dos parâmetros a cada coleta, ou o histórico de parâmetros | Não | Média |
| Recusas do UCON que somem | SM21 | Não | Média |
| Short dump com programa `ZSAPMAP_*` ou `SDIFRUNTIME` | ST22 (tabela de dumps) | Não | Baixa |
| Ordem importada fora da janela de mudança | Log do TMS, `E070` | Não | Média |
| Agente HTTP `SAPMAP/1.0` ou `python-urllib` | Estatística HTTP só se o agente vier no registro; senão log do ICM no SO | Não | Alta: o campo do agente na estatística não foi confirmado |
| Gateway aberto (`sec_info`/`reg_info` permissivos, `gw/sim_mode = 1`) | Leitura da configuração | Não (é postura, cabe no app Cyber Security) | Média |

**Atenção à fonte:** o guia do SAPMAP associa `EU2` e `EU3` à leitura de tabela sensível; no Sentinel, `EU2` é mudança de configuração do mandante [Fonte de fornecedor] ([Sentinel](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/SAP/Analytics/Alerts/Scheduled.json)). Antes de usar, conferir o texto do evento no próprio S/4 pelo `RSAU_INFO_SYAG` [Inferência].

---

## 4. Boas práticas de caso (SOC) e pseudonimização

### 4.1 O ciclo de vida do caso

- **Estados, dono, gravidade.** O Sentinel trabalha com Novo, Ativo e Fechado; o caso tem dono (pessoa ou grupo), gravidade alterável, etiquetas, comentários e tarefas; a regra de automação atribui o dono na chegada [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/incident-navigate-triage)).
- **Fechamento com classificação obrigatória:** Verdadeiro positivo (atividade suspeita), Benigno positivo (suspeito mas esperado), Falso positivo (lógica da regra errada), Falso positivo (dado errado), Indeterminado, mais o comentário [Fonte de fornecedor] (idem).
- **Exceção com prazo.** Do caso fechado nasce uma exceção que fecha automaticamente os próximos iguais, com motivo e comentário, e expira em 24 horas por padrão; a exceção permanente vai na regra, de preferência numa lista central [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/false-positives)). Nossa `ZAIG_RX_EXC` já tem motivo e validade [Fato] ([os objetos](../RAIOX_OBJETOS_NO_S4.md)).
- **Juntar sinais num caso.** O RBA soma pontos por objeto (usuário, IP) numa janela [Fonte de fornecedor] ([Splunk](https://docs.splunk.com/Documentation/ES/7.3.1/RBA/Usedefaultriskincidentrules)); o ETD agrega alertas parecidos numa investigação [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)).
- **Por que medir o falso positivo.** 73% das organizações põem o falso positivo como o maior desafio de detecção [Fórum] ([Stamus, sobre a pesquisa SANS 2025](https://www.stamus-networks.com/blog/what-the-2025-sans-detection-response-survey-reveals-false-positives-alert-fatigue-are-worsening)).
- **Os números do caso** [Inferência]: MTTA (tempo até alguém pegar o caso), MTTR (tempo até fechar), taxa de falso positivo por regra (casos fechados como "falso positivo" sobre casos fechados) e taxa de "benigno esperado" por regra (o candidato a virar exceção). A classificação obrigatória é o que torna esses números possíveis.

### 4.2 Pseudonimização: o que a lei e o mercado pedem

- **LGPD.** Pseudonimização é o tratamento pelo qual o dado perde a associação a um indivíduo, senão por informação adicional mantida separadamente pelo controlador em ambiente controlado e seguro (art. 13, § 4º, dentro do artigo sobre estudos em saúde pública) [Fato] ([LGPD, Planalto](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/l13709.htm)). É reversível, ao contrário da anonimização; a lei não diz expressamente que o dado pseudonimizado deixa de ser pessoal e a doutrina o trata como pessoal [Fórum] ([Migalhas](https://www.migalhas.com.br/coluna/migalhas-de-protecao-de-dados/332299/o-dado-pseudonimizado-e-um-dado-protegido-pela-lei-geral-de-protecao-de-dados), trecho de busca). A ANPD tem estudo preliminar e minuta de guia sobre o tema [Fato] ([ANPD](https://www.gov.br/anpd/pt-br/assuntos/regulacao/agenda-regulatoria-1/cp-estudo-preliminar_anonimizacao_e_pseudon.pdf/@@display-file/file), trecho de busca). **Consequência** [Inferência]: o pseudônimo no caso não dispensa a base legal nem a retenção limitada; ele reduz quem vê o nome.
- **Alemanha.** O § 87 (1) nº 6 da BetrVG dá ao conselho de empresa ("Betriebsrat") codeterminação sobre equipamento técnico capaz de vigiar conduta ou desempenho, e a jurisprudência lê isso de forma ampla: quase todo sistema que registra dado de usuário entra [Fórum] ([Luther](https://www.luther-lawfirm.com/en/newsroom/blog/detail/dauerbrenner-software-vs-mitbestimmung-87-abs-1-nr-6-betrvg), trecho de busca). Um tribunal do trabalho de Hessen entendeu que não há codeterminação exigível sobre proteção de dados em si [Fórum] ([Görg](https://www.goerg.de/en/insights/publications/05-11-2025/no-mandatory-co-determination-in-relation-to-data-protection), trecho de busca), e o TJUE decidiu que o acordo de empresa não pode descer abaixo do RGPD [Fórum] ([CMS](https://cms.law/en/deu/legal-updates/european-court-of-justice-no-deviation-from-gdpr-standards-via-works-agreements), trecho de busca). Na prática [Inferência]: um cliente alemão vai pedir acordo com o conselho antes de ligar o Raio-X, e o pseudônimo com revelação controlada e registrada é o argumento.
- **Como o ETD faz.** Pseudonimiza na entrada e resolve a identidade só com autorização, quando há indício [Fonte de fornecedor] ([SAP, FSD](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)); a pseudonimização pode ser ajustada por região e a retenção dos usuários monitorados é configurável [Fórum] (trecho de busca sobre a [SAP Community](https://community.sap.com/t5/b-technology-blog-sap/SAP+Enterprise+Threat+Detection/pd-p/67837800100800007359)). Na Microsoft, a revelação do nome pseudonimizado exige justificativa de negócio e fica registrada [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/cloud-app-security/cloud-discovery-anonymizer), trecho de busca).

---

## 5. Integração para fora: o caso no SOC da empresa

| Destino | Como recebe | Dá para mandar do ABAP? | Marca |
|---|---|---|---|
| Microsoft Sentinel | **Logs Ingestion API**: `POST` HTTP numa regra de coleta de dados (DCR) com tabela própria, autenticação OAuth do Entra; TLS 1.2 obrigatório desde 01/03/2026; a API antiga (Data Collector) acaba em 14/09/2026 | Sim, por HTTP com destino SM59 tipo G e OAuth do cliente [Inferência] | [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/azure-monitor/logs/logs-ingestion-api-overview)) |
| Sentinel, pelo caminho da Microsoft | O conector sem agente lê o próprio SAL do S/4; os playbooks usam a Integration Suite | O cliente com Sentinel já pode ter o SAL lá; mandamos o **caso**, não o log [Inferência] | [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)) |
| ServiceNow Security Incident Response | `POST` na tabela de importação `sn_si_incident_import`, que a transformação leva a `sn_si_incident` | Sim, por HTTP [Inferência] | [Fonte de fornecedor] ([ServiceNow](https://www.servicenow.com/docs/bundle/zurich-security-management/page/product/security-incident-response/concept/c_3rdPartyAlertMonToolInteg.html)); o Elastic usa o mesmo caminho [Fonte de fornecedor] ([Elastic](https://www.elastic.co/guide/en/kibana/current/servicenow-sir-action-type.html)) |
| Splunk | HTTP Event Collector (HEC) | Sim, por HTTP [Inferência]: o HEC não foi pesquisado aqui | [Inferência] |
| Syslog e CEF (QRadar, ArcSight) | Mensagem syslog em UDP ou TCP, formato CEF (texto com cabeçalho fixo e pares chave-valor) | Não há syslog nativo no ABAP [Inferência]; caminhos: um coletor HTTP do cliente, a Integration Suite, ou arquivo lido por agente no SO | O ETD ingere CEF [Fórum] ([SAP Community](https://blogs.sap.com/2016/11/28/ingesting-logs-in-cef-format-in-sap-enterprise-threat-detection/), trecho de busca) |

**O princípio** [Inferência], na linha da SecurityBridge [Fonte de fornecedor] ([SecurityBridge](https://securitybridge.com/products/threat-detection-for-sap/)): o Raio-X manda **o caso enriquecido** (quem, pseudônimo, regras, pontos, gravidade, linha do tempo resumida, link para o app), não o log cru. O envio fica numa fila com nova tentativa e registro, e o nome real só sai se o cliente configurar.

---

## 6. Nosso desenho

### 6.1 O que roda onde

Pela decisão de 25/11/2026, o produto roda todo no SAP do cliente e só os agentes rodam fora ([a decisão](../decisoes/2026-11-25-o-produto-roda-todo-no-sap-do-cliente-so-os-agentes-rodam-fo.md)).

| Peça | Onde | Por quê |
|---|---|---|
| Coleta (SAL, estatística, cadastro, fotografias de configuração) | Job no S/4, de hora em hora (hoje, aos 5 minutos) | Já existe ([os objetos](../RAIOX_OBJETOS_NO_S4.md)) |
| Coleta rápida das regras críticas (L00, L15, desativação do SAL) | Job a cada 10 ou 15 minutos, só esses eventos | O Sentinel roda o determinístico a cada 10 minutos [Fonte de fornecedor] ([Microsoft Learn](https://learn.microsoft.com/en-us/azure/sentinel/sap/sap-solution-security-content)); o crítico não deve esperar a hora [Inferência] |
| Motor de regras, pontos e casos | Classe ABAP no S/4 | Dentro do S/4 |
| App (lista, caso, linha do tempo) | Fiori no FLP do cliente | Já existe na versão 1.2.0 |
| Pseudônimo e revelação | S/4, tabela separada com autorização própria | O "ambiente controlado" da LGPD |
| Pergunte ao Investigador | Modelo de linguagem **fora** do S/4, chamado do S/4 por HTTP, só com o caso pseudonimizado | A única peça fora |
| Envio ao SOC | S/4, fila e HTTP | Dentro do S/4 |

### 6.2 Os objetos

O que existe e o que falta [Inferência sobre o que falta; o que existe é Fato, de [os objetos](../RAIOX_OBJETOS_NO_S4.md)]:

| Objeto | Existe? | Para quê |
|---|---|---|
| `ZRIEVO_ACHADO` | Sim | Um achado por regra, usuário, IP e hora |
| `ZRIEVO_PERFIL` | Sim | A linha de base de 30 dias |
| `ZAIG_RX_EXC` | Sim | A exceção com motivo e validade |
| `ZAIG_RX_I_CASO` | Sim, **calculado** | O caso hoje é uma visão (usuário e dia): não tem estado, dono nem fechamento |
| `ZAIG_RX_ACESSO` | Sim | Quem abriu o dossiê de quem: é a base do registro de revelação |
| `ZAIG_RX_CASO` (novo) | Não | O caso **persistido**: número, pseudônimo, janela, pontos, gravidade, estado (novo, em análise, escalado, fechado), dono, classificação de fechamento, comentário, datas para MTTA e MTTR |
| `ZAIG_RX_CASO_SINAL` (novo) | Não | Que achados e eventos compõem o caso, com os pontos de cada um |
| `ZAIG_RX_EVENTO` (novo) | Não | O evento normalizado (quando, quem, origem, canal, objeto, ação, fonte, chave da linha original) das três faixas: IA, usuário, produção. É a base da linha do tempo e das citações do Investigador. O plano de melhoria já pede o evento normalizado ([item 2](../RAIOX_PLANO_DE_MELHORIA.md)) |
| `ZAIG_RX_PSEUDO` (novo) | Não | O pseudônimo de cada usuário, com troca periódica, em tabela de autorização separada |
| `ZAIG_RX_PESO` (novo) | Não | Os pontos por regra, por tipo de sistema (produção ou não) e o limiar do caso |
| `ZAIG_RX_ENVIO` (novo) | Não | A fila do envio ao SOC: destino, carga, tentativas, resposta |
| `ZAIG_RX_LUPA` (novo) | Não | Cada lupa: suspeito, caso, quem pediu, quem aprovou, início e fim |
| `ZAIG_RX_PERGUNTA` (novo) | Não | Cada pergunta ao Investigador, a resposta e as citações, para auditoria |

### 6.3 As telas e os fluxos, passo a passo

**Tela 1, a lista de casos.**
1. No topo: casos abertos por gravidade, novos hoje, MTTA e MTTR da semana, taxa de falso positivo dos últimos 30 dias.
2. A lista: pseudônimo (não o nome), sistema, janela, regras que somaram, pontos, gravidade, estado, dono, e a marca "IA" quando a identidade é de agente.
3. Filtros: estado, gravidade, dono, regra, "só IA", "só produção".
4. Ação em massa: atribuir dono, fechar com a mesma classificação.

**Tela 2, o caso.**
1. Cabeçalho: pseudônimo, gravidade, pontos e a frase do porquê ("3 sinais fracos somaram 140 pontos: leitura de `RSECTAB` por RFC, IP novo, horário fora do normal").
2. **A linha do tempo única**, com o eixo das horas e três faixas: as chamadas da IA (da porta e do registro do agente), as ações do usuário (SAL e estatística) e as mudanças na produção. Cada ponto abre a linha original.
3. As abas: sinais (os achados, com os pontos), objetos tocados, dados pessoais lidos, "pode fazer contra fez" (a autorização dele contra o que usou), histórico do caso (quem fez o quê).
4. Os botões: "Ligar a lupa", "Perguntar ao Investigador", "Fechar", "Escalar", "Revelar identidade" (só com a autorização).

**Fluxo de fechamento em um clique.**
1. "Fechar" abre um seletor com as cinco classificações do Sentinel em português (verdadeiro positivo, benigno esperado, falso positivo por regra, falso positivo por dado, indeterminado) e um comentário obrigatório em caso de "benigno esperado".
2. Para "benigno esperado" e "falso positivo por regra", o app oferece "criar exceção" já preenchida (usuário, regra, validade padrão curta), na `ZAIG_RX_EXC`.
3. O fechamento grava data, quem e classificação: alimenta o MTTR e a taxa de falso positivo por regra, mostrada no app Guardrails ("quanto do que esta regra disparou foi fechado como esperado").

**Fluxo da lupa.**
1. "Ligar a lupa" monta o pedido: um filtro do SAL só para o suspeito, todos os eventos (inclusive `AUK`, `AU5` e `CUZ`), por até 7 dias, como hoje ([o plano](../RAIOX_PLANO_DE_MELHORIA.md)).
2. Hoje o Basis liga pelo manual; o automático depende da decisão do dono (pergunta 1).
3. A lupa ligada aparece no caso com a contagem regressiva; no fim, desliga e o caso recebe o dossiê completo.
4. A própria lupa gera evento de configuração do SAL (`AUE` e similares) [Inferência], então o Raio-X deve reconhecer a sua lupa para não abrir caso contra si mesmo.

**Fluxo do Investigador, com citações.**
1. O usuário pergunta em linguagem natural ("o que ele fez antes da leitura da `RSECTAB`?").
2. O S/4 monta o pacote do caso: os eventos normalizados da janela, **pseudonimizados**, cada um com o seu identificador.
3. O modelo recebe o pacote e uma instrução fixa: responder só com o pacote, citar o identificador de cada afirmação, dizer "não está no caso" quando não estiver, devolver JSON num formato dado. É o método que a SAP achou confiável: passos pequenos, sem conversa longa, formato com exemplo, humano conferindo [Fonte de fornecedor] ([SAP, webcast](https://assets.dm.ux.sap.com/sap-user-groups/pdfs/251218_sap_enterprise_threat_detection.pdf)).
4. O S/4 confere cada citação contra o pacote; afirmação sem citação válida aparece marcada como "não comprovada". A pergunta, a resposta e as citações vão para `ZAIG_RX_PERGUNTA`.
5. O app mostra o resumo com os números das citações clicáveis, que abrem o ponto na linha do tempo.

**Fluxo de escalar.**
1. "Escalar" escolhe o destino configurado (Sentinel, ServiceNow, Splunk, e-mail).
2. Monta o caso enriquecido sem o nome real, salvo se o cliente configurar o contrário.
3. Grava na fila `ZAIG_RX_ENVIO`; o job envia, tenta de novo se falhar e guarda o número do incidente devolvido, que aparece no caso.

**Fluxo da revelação de identidade.**
1. Só para quem tem a autorização de revelar (separada da de ler casos).
2. Pede o motivo; grava em `ZAIG_RX_ACESSO` quem revelou quem, quando e por quê.
3. O registro aparece na aba Registro e pode ser mostrado ao DPO e ao conselho de empresa.

### 6.4 A soma dos sinais fracos

[Inferência, no modelo do RBA do Splunk e do monitor dinâmico do Sentinel]
- Cada regra tem pontos (`ZAIG_RX_PESO`), diferentes em produção e fora; exemplo inicial: L15 = 100 (abre caso sozinha), L11 em tabela de segredo = 60, IP novo = 20, horário fora da linha de base = 20, leitura de tabela comum = 10.
- O caso nasce quando a identidade passa do limiar (por exemplo 100) numa janela (24 horas), ou quando uma regra crítica dispara.
- Multiplicadores: identidade de IA, usuário privilegiado, sistema de produção, dado pessoal.
- O peso inicial passa pela simulação no histórico antes de valer, como o catálogo já exige ("nenhuma regra liga sem passar pela simulação") ([o catálogo](../CATALOGO_DOS_APPS.md)).

### 6.5 A faixa "mudanças na produção"

| Mudança | Fonte | Marca |
|---|---|---|
| Mandante aberto para mudança | SAL `EU2`; a tabela `T000` com log de tabela | `EU2` [Fonte de fornecedor] ([Sentinel](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/SAP/Analytics/Alerts/Scheduled.json)); a `T000` [Inferência] |
| Opção de mudança do sistema (`SE06`) | SAL `EU1` | [Fonte de fornecedor] (idem) |
| Edição direta de dado | `DBTABLOG` para tabelas com registro; a edição pela `SE16N` tem log próprio | `DBTABLOG` [Fonte de fornecedor] ([Onapsis](https://onapsis.com/blog/value-table-change-logging-sap-customizing-data/)); o log da `SE16N` [Inferência]: não confirmado nesta pesquisa |
| Depuração com mudança de valor | SAL `CUL` | [Fonte de fornecedor] ([Sentinel](https://github.com/Azure/Azure-Sentinel/blob/master/Solutions/SAP/Analytics/Alerts/Scheduled.json)) |
| Transação destravada | SAL `AUQ` | [Fonte de fornecedor] (idem) |
| Ordem importada | Log do TMS, `E070` | [Inferência] |
| Usuário ou autorização mudados | SAL `AU7` a `AUD`, documentos de modificação | [Fonte de fornecedor] (idem) |
| Configuração do SAL mudada | SAL `AUE`, `AUF`, `AUI`, `AUJ` e a comparação memória contra perfil | [Fonte de fornecedor] (idem; [SAPMAP](https://github.com/SecuritySilverbacks/SAPMAP/wiki/Detection-and-Defense)) |

### 6.6 Retenção

[Inferência, para decidir com o dono e o DPO]

| Dado | Retenção proposta | Por quê |
|---|---|---|
| Evento normalizado (`ZAIG_RX_EVENTO`) | 90 dias, configurável | Linha de base (30 dias) com folga, e a investigação que chega atrasada |
| Achado (`ZRIEVO_ACHADO`) | 365 dias | A auditoria anual |
| Caso fechado (`ZAIG_RX_CASO`) | 365 dias ou o prazo do cliente | Prova do controle; o ETD também deixa a retenção configurável [Fonte de fornecedor] ([SAP, FSD](https://help.sap.com/doc/0af1bf505dd34931aaf1535bae415161/SHIP/en-US/74e7c52eef3843148a9fddd9b1a540c2.pdf)) |
| Registro de revelação e de perguntas | 365 dias | Já é o prazo da `ZAIG_RX_ACESSO` |
| Pseudônimo | Troca periódica; a tabela de ligação vive o tempo do caso mais antigo | Sem ligação, o caso velho fica anônimo de fato |

### 6.7 Desempenho

[Inferência]
- A leitura do SAL pela API por hora é limitada pelo volume; ler só a janela nova e só as classes usadas.
- A estatística é por servidor de aplicação: ler cada um, em paralelo controlado, fora do horário de pico quando possível.
- O evento normalizado é uma tabela que cresce rápido: chave por data e hora, limpeza diária por job, consultas da linha do tempo sempre com a janela do caso.
- O Investigador manda só a janela do caso (centenas de linhas, não milhares); o dossiê do teste de 13/11 tinha 930 linhas em 30 minutos [Fato] ([o plano](../RAIOX_PLANO_DE_MELHORIA.md)), o que já pede resumo antes de mandar ao modelo.

### 6.8 O veredito por peça

| Peça | Possível? | Complexidade | O que decide |
|---|---|---|---|
| Lista de casos por pessoa e dia | Sim, já existe (calculada) | Baixa | — |
| Caso persistido com ciclo de vida, dono, MTTA e MTTR | Sim | Média | O modelo de estados |
| Soma de sinais fracos com limiar | Sim | Média | Os pesos iniciais, passados pela simulação |
| Linha do tempo única (IA, usuário, produção) | Sim | Média | O evento normalizado; a faixa da IA depende do registro da porta |
| Faixa da produção | Sim para o que tem evento no SAL; parcial para edição direta (depende do log de tabela ligado) | Média | O `rec/client` e as tabelas com registro no cliente |
| Anomalia contra o normal da própria IA | Sim, com estatística simples sobre `ZRIEVO_PERFIL` | Média | 30 dias de histórico antes de valer |
| Fechar com motivo em um clique | Sim | Baixa | As classificações |
| Medição de falso positivo por regra | Sim, sai do fechamento | Baixa | — |
| Pseudônimo no caso e revelação registrada | Sim, na apresentação e no envio. O log de origem do SAP continua com o nome | Média | Quem pode revelar |
| Lupa automática | Possível tecnicamente; muda a configuração de segurança | Média | A decisão do dono e do Basis |
| Pergunte ao Investigador com citações | Sim, com modelo fora do S/4 | Alta | Qual modelo, onde, e o contrato de dados |
| Envio ao SIEM e ao ServiceNow por HTTP | Sim | Média | Os destinos do cliente |
| Envio por syslog/CEF direto | Não nativo no ABAP | Alta | Se o cliente aceita coletor HTTP ou a Integration Suite |
| Regras de pós-exploração tipo SAPMAP | Sim, a maioria | Média | A lista de tabelas de segredo, as fotografias de configuração |
| Detecção do ataque antes da senha, Java e SO | Não de dentro do S/4 ABAP | — | Dizer o limite; o app Cyber Security mostra a postura (nota aplicada, gateway fechado) |
| Tempo quase real como o ETD | Não: o ETD usa uma API do kernel própria; nós lemos por job | — | A coleta rápida de 10 a 15 minutos para o crítico |

---

## 7. Perguntas para o dono

1. **A lupa automática:** o Raio-X pode ligar sozinho o filtro do SAL para o suspeito (com regra aprovada uma vez pelo Basis), ou continua o pedido pronto para o Basis ligar?
2. **O Investigador:** que modelo e onde (SAP AI Core e o generative AI hub do cliente, a nuvem do cliente, a nossa)? O dado do caso pode sair do S/4 só pseudonimizado?
3. **Quem pode revelar o nome:** um papel separado (por exemplo segurança mais DPO), com motivo obrigatório? Revelação com dois aprovadores?
4. **O caso é por pessoa e dia, ou por janela de 24 horas corridas com soma de pontos?** A segunda é a do mercado, mas muda a lista que o cliente já viu.
5. **Os pesos e o limiar iniciais:** aceitamos a tabela de exemplo (L15 abre caso sozinha, limiar 100 em 24 horas) como ponto de partida para a simulação?
6. **A retenção:** 90 dias de evento, 365 de caso e achado. O cliente pode encurtar? Alongar?
7. **Os destinos do envio:** quais o piloto precisa primeiro (Sentinel, ServiceNow, Splunk, e-mail)? Mandamos o nome real ao SOC quando o cliente pedir?
8. **A coleta rápida:** aceitamos um segundo job a cada 10 ou 15 minutos só para as regras críticas, com o custo no sistema do cliente?
9. **As regras tipo SAPMAP:** entram no Raio-X agora (pós-logon) e a postura (gateway, notas) vai para o Cyber Security, como o estudo da cibersegurança sugere ([o estudo](../CIBERSEGURANCA_NO_SAP.md))?
10. **O log de tabelas:** o Raio-X pede ao cliente para ligar a `DBTABLOG` nas tabelas de usuário e de destino RFC, ou só lê o que já estiver ligado?
11. **Cliente alemão ou com sindicato:** queremos um pacote para o conselho de empresa (o que é lido, quem vê, pseudônimo, retenção, registro de revelação) desde já?
12. **O normal da IA:** o "normal" de um agente é por agente, por ferramenta ou por papel? E quanto tempo de histórico antes de a regra valer?

---

## Fontes consultadas e lacunas

- **Lacunas abertas:** o formato do log HTTP do ICM e do log do gateway (não houve leitura das páginas da SAP); o significado oficial de cada ID do SAL (lido das regras do Sentinel, não da tabela `TSL1D` do sistema: conferir com o `RSAU_INFO_SYAG` no S/4 da RIEVO); o log de edição da `SE16N`; as tabelas de histórico de usuário (`USH*`); o comportamento do `RSAU_FILE_ADMIN`; o modelo de caso do "Splunk for SAP" e da SecurityBridge; os nomes das ferramentas do servidor MCP do SAPMAP.
- **Por que ficaram:** a SAP Community e as notas SAP recusaram a leitura automática (HTTP 403 ou login), e o limite de buscas desta rodada acabou antes do fim. Uma segunda rodada pode fechar essas lacunas, de preferência lendo no próprio S/4 (`RSAU_INFO_SYAG`, `TSL1D`) o que é do sistema.

---

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 25/11/2026 | A pesquisa: as fontes do SAP e os seus limites, como o ETD, o Sentinel, o Splunk, a SecurityBridge e a Onapsis fazem, o SAPMAP e as regras escrevíveis de dentro, o ciclo do caso e a pseudonimização, a integração para fora, o desenho e o veredito por peça, e as perguntas para o dono |

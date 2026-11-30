# O app Fiori do Raio-X: o desenho

> Desde 25/11/2026 as regras do Raio-X estão no catálogo único com o ID **L** (L00 a L18; eram R0 a R18, o mesmo número): o de/para está em [REGRAS_DE_GOVERNANCA.md](REGRAS_DE_GOVERNANCA.md), "Um catálogo só". Este documento já usa o ID novo; os arquivos de rodada guardados em `tecnico/raiox-s4/rodadas/` ficam com o ID do dia.

Entregável: A002

O app que o cliente abre no FLP do S/4 dele para ver quem acessou o SAP fora do comum. Ele segue a régua das skills de Fiori do Speed Up (`fiori-desenho-do-app`, `fiori-anotacoes`, `fiori-aparencia`, `fiori-testes`, `fiori-entrega`). Substitui o primeiro app (`ZRIEVO_RAIOX`, List Report em OData V2, escrito à mão em 13/11/2026, abaixo da régua).

## O usuário e a tarefa

- **Quem:** o analista de segurança ou o Basis do cliente, com a autorização da SM20 (`S_ADMI_FCD` = `AUDD`).
- **A tarefa:**
  1. ver de uma vez onde está o fora do padrão (que regra, que hora, que usuário);
  2. filtrar até o suspeito;
  3. abrir o achado e ver o dossiê;
  4. levar ao Basis o pedido da lupa.
- **O que o app não faz:** não barra, não alerta e não muda configuração. Ele só mostra o que o Raio-X gravou.

## O floorplan: Analytical List Page

| Opção | Por que sim ou não |
|---|---|
| **Analytical List Page (escolhido)** | A tarefa é "achar o que está fora do padrão": o gráfico (achados por regra e por hora) e a tabela juntos, com os filtros visuais (gravidade, regra, usuário). Clicar numa barra filtra a tabela. É o que a skill indica para analisar e agir |
| List Report / Object Page (o app de 13/11) | Serve para achar e abrir, mas não mostra o pico. Com centenas de achados por dia, a pessoa não vê o padrão |
| Overview Page | É a vitrine do papel, com cartões que levam aos apps. Fica para a fase seguinte, como entrada do papel de segurança, levando a este ALP |
| Worklist | Não há fila de trabalho a tratar: o Raio-X não muda estado |

O achado abre num **Object Page** com:
- o achado inteiro;
- a lupa, com o pedido do filtro do SAL;
- o dossiê, com tudo o que o S/4 registrou do usuário na janela.

## As entidades

| Entidade | O que é | De onde vem |
|---|---|---|
| `ZI_RIEVO_RAIOX_ACHADOS` (view entity) | Um achado por regra, usuário e IP em cada hora | A tabela `ZRIEVO_ACHADO`, gravada pela coleta de hora em hora (30 dias) |
| As medidas | `Quantidade` (soma) e `Achados` (contagem) | `@Aggregation.default` na view: o framework da SAP faz o `$apply` |
| As dimensões | Dia, hora, regra, nome da regra, gravidade, usuário e IP | A mesma view |
| `ZC_RIEVO_RAIOX_ACHADOS` (projeção) | A projeção do serviço, com a autorização | A view acima |
| `ZI_RIEVO_RAIOX_DOSSIE` (custom entity, já existe) | O dossiê do usuário, lido na hora | O motor `ZCL_RIEVO_RAIOX=>dossie` |

A view entity pode ter associação para a custom entity do dossiê no OData V4: provado em 23/11/2026, o dossiê abre dentro da página do caso (seção "A versão 1.2").

O que muda em relação ao app de 13/11:
- a hora corrente ao vivo sai do app analítico, porque o `$apply` exige dado gravado;
- o app mostra "coletado até HH:MM";
- o ao vivo fica no relatório `ZRIEVO_RAIOX` e no dossiê.

## A régua, item por item

| Item | Como |
|---|---|
| OData V4 | O binding `ODATA_V4_UI`, publicado pela `/IWFND/V4_ADMIN`, porque o S/4 não anuncia a rota de publicação do V4 ao Speed Up. Esse passo precisa do login no S/4 no navegador |
| Anotações no backend | Uma metadata extension (`DDLX`) sobre a projeção: `HeaderInfo`, `LineItem` com criticidade e importância, `SelectionFields`, `Chart`, `PresentationVariant`, `Facets` e `FieldGroup` |
| Gerado pelo gerador oficial | `sap.fiori.app.generate` com o floorplan `alp`, a UI5 1.148 (LTS) e o tema Horizon |
| Portão | `sap.fiori.app.check`: UI5 linter zerado, ESLint, build, OPA e capturas nos temas e tamanhos |
| Entrega | `sap.ui5.app.deploy` com plano e releitura, o inbound `RievoRaioX-analyze`, o tile num catálogo e numa página do FLP, e a prova de que abre |
| Autorização | `@AccessControl.authorizationCheck: #CHECK` com o DCL sobre `S_ADMI_FCD` = `AUDD` |

## O que depende do Renato (uma vez)

- **Speed Up:**
  - criar a conexão "Pasta de apps Fiori" (tipo `fiori-project`) apontando para `RIEVO/AI Governance for SAP/tecnico/raiox-s4/app`;
  - habilitar, no painel, `sap.rap.service.metadata`, `sap.fiori.app.generate`, `sap.fiori.app.install` e `sap.fiori.app.check`.
- **S/4:** fazer o login no navegador do Claude (`ndc-s4hana.opus-idc.com.br`, mandante 250), para eu publicar o V4 e criar o tile.

## Onde está (16/11/2026)

- **No ar no S/4, aberto e conferido no Chrome:**
  - o app `ZRIEVO_RAIOXA` (`rievo.raiox.analise`), Fiori elements V4, List Report e Object Page, tema Horizon;
  - ele mostra os 961 achados gravados, com filtros por dia, usuário, regra e gravidade.
  - Endereço: `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui5_ui5/sap/zrievo_raioxa/index.html?sap-client=250`.
- **O serviço V4:** publicado à mão, com o login do Renato, em dois passos:
  - na `/IWFND/V4_ADMIN`, o grupo `ZUI_RIEVO_RAIOX_ANALISE_O4` no alias `LOCAL`;
  - na `/IWBEP/V4_ADMIN`, o serviço `ZUI_RIEVO_RAIOX_ANALISE` (SRVD) atribuído ao grupo. Esse é o passo que o "Publish" do ADT faria e que faltava.
- **O gráfico (o ALP) ficou de fora.** O UI5 deste S/4 é o 1.114, e o Fiori elements dele não aceita o `ApplySupported` no lugar em que o RAP publica, no container, mesmo com a anotação local. Tirei as medidas (`@Aggregation.default`) e o gráfico das anotações, e o app virou List Report. [A ESCLARECER: o gráfico volta com um UI5 mais novo no S/4 (1.120 ou mais), ou como um cartão de Overview Page; qual caminho.]
- **Ainda fora da régua:**
  - o app foi escrito à mão, no formato do gerador, porque o Speed Up não tem a conexão "Pasta de apps Fiori";
  - não passou pelo portão (lint, OPA, capturas);
  - não tem tile no FLP: o FLP recusa abrir app sem target mapping, e por isso o app abre pelo `index.html`.
- **O app antigo** (`ZRIEVO_RAIOX`, V2) abre, mas sem colunas: o S/4 não expõe as anotações de tela daquele serviço V2. Ele fica para apagar quando o novo tiver o tile.

## O tile no FLP (16/11/2026)

- **Criado pela API de configuração do launchpad** (`/UI2/PAGE_BUILDER_CUST`), com o login do Renato:
  - o catálogo `ZRIEVO_RAIOX` ("RIEVO Raio-X");
  - o target mapping `RievoRaioX-analyze`, que aponta para o app SAPUI5 `rievo.raiox.analise` em `/sap/bc/ui5_ui5/sap/zrievo_raioxa`;
  - o tile estático, com o ícone de escudo.
  - O formato da configuração foi conferido contra um catálogo Z que funciona (`ZBC_SAP_BASIS_TCR_T`): `form_factors.app_default`, `wcf` e `url_template`.
- **O papel `ZRIEVO_RAIOX_FLP`** (PFCG), com só o catálogo no menu e nenhuma autorização de dado, foi atribuído ao `RXTIEZZI` com o OK do Renato.
- **Os caches limpos:** `/UI2/INVALIDATE_CLIENT_CACHES` para o `RXTIEZZI` e `/UI2/INVALIDATE_GLOBAL_CACHES`.
- **Ainda não abre pelo FLP:**
  - o usuário já vê o catálogo (`PAGE_BUILDER_PERS`), mas o `start_up` não devolve o target mapping `RievoRaioX`;
  - **novo login (16/11):** não resolveu;
  - **o papel:** depois disso, ganhou o perfil vazio gerado e a comparação de usuários ("Usuário ajustado completamente");
  - **o registro no papel** (`AGR_BUFFI`): `X-SAP-UI2-CATALOGPAGE:ZRIEVO_RAIOX`, igual ao de um catálogo Z que aparece (`ZBC_SAP_BASIS_TCR_T`, no papel `ZSAP_BASIS_TCR_T`);
  - **o app index** (`/sap/bc/ui2/app_index`) tem o `rievo.raiox.analise`.
  - Resolvido em 23/11/2026: a causa e o conserto estão na seção seguinte.

## O tile resolvido (23/11/2026)

- **A causa:** a configuração do atalho (target mapping) gravada em 16/11 trazia a chave `client` dentro de `web_dynpro`. O launchpad não aceita essa chave:
  - a classe que monta o índice dos atalhos (`/UI2/CL_FDM_PARSE_CONF`) dá erro nela, e o erro é engolido (`/UI2/CL_CONFIG_TOOL=>FILL_TM_TAB_FROM_CHIP`);
  - a linha do índice (`/UI2/PB_C_TMM`) fica sem o intent, e o launchpad descarta atalho sem intent (`/UI2/CL_TM_PB_ACCESS=>GET_TM_JOIN`);
  - por isso o papel, o catálogo e os caches estavam certos e o atalho não aparecia.
- **O conserto**, pela classe `ZCL_AIG_FLP_INSTALAR` (console; pode rodar de novo):
  - regravou a configuração do atalho do Raio-X sem a chave, pela API de configuração do launchpad (`/UI2/PAGE_BUILDER_CUST`), chamada de dentro do SAP;
  - pôs a Central de Agentes no mesmo catálogo: o atalho `AigCentralAgentes-manage` e o tile;
  - trocou o nome do catálogo para "AI Governance" e o do tile para "Raio-X" (o id do catálogo segue `ZRIEVO_RAIOX` até a troca dos nomes da fundação, A008).
- **A prova** (`ZCL_AIG_FLP_PROVA`, que pergunta ao serviço `start_up` do launchpad como o usuário que roda):
  - antes: nenhum dos dois atalhos resolvia, e o índice tinha uma linha sem intent;
  - depois: o índice tem `RievoRaioX-analyze` e `AigCentralAgentes-manage`, e o launchpad resolve os dois para o `RXTIEZZI`, com o app certo de cada um.
- **Não provado:** abrir pelo launchpad na tela (o login do Chrome expirou). Os endereços:
  - `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#RievoRaioX-analyze`
  - `https://ndc-s4hana.opus-idc.com.br:8100/sap/bc/ui2/flp?sap-client=250#AigCentralAgentes-manage`
- **O que falta no launchpad:** os tiles estão no catálogo (aparecem no localizador de apps). Para já nascerem na página inicial falta um grupo, ou uma página de um espaço, no papel. [A ESCLARECER: o cliente usa grupos ou espaços e páginas? Disso depende como o produto entrega a página inicial.]

## O spool cheio e a tela em branco (18/11/2026)

- **O que houve:**
  - o spool do S/4 encheu ("spool overflow") com 25.252 ordens do RXDOUGLAS, de 26/09/2025 a 15/11/2026, geradas pelos jobs `ZCA_ENVIAR_PENDENTES` (a cada 1 minuto) e `ZCA_SYNC_PESSOAS` (programa `ZCA_SYNC`, a cada 30 minutos);
  - todo job que gera saída passou a abortar, inclusive a coleta `ZRIEVO_RAIOX_COLETA` (canceladas de 00h05 a 07h05 de 18/11), e o serviço V4 do app ficou sem responder.
- **O que foi feito, com o OK do Renato** (a classe `ZCL_RIEVO_LIMPA_SPOOL`, em `$TMP`):
  - os dois jobs saíram do agendamento: a próxima execução de cada um foi apagada. Para reagendar, na SM36: o programa `ZCA_ENVIAR_PENDENTES` e o `ZCA_SYNC`, sem variante;
  - as 25.252 ordens de spool do RXDOUGLAS anteriores a 17/11 foram apagadas, sem erro.
- **A tela em branco do app:**
  - a caixa do componente no `index.html` nascia com altura zero, e os dados carregavam sem aparecer;
  - corrigido com `#content > div { height: 100% }` e publicado. O app abre com os 1.808 achados.
- [A ESCLARECER: avisar o RXDOUGLAS para os jobs dele não gerarem spool a cada execução antes de reagendar.]

## As abas por tipo de usuário (18/11/2026)

Pela [decisão de 18/11](decisoes/2026-11-18-o-raio-x-separa-usuario-de-pessoa-usuario-tecnico-e-usuario.md), a view `ZI_RIEVO_RAIOX_ACHADOS` cruza o achado com a `USR02` e dá o campo `TipoUsuario`. O app ganhou uma aba para cada tipo (`@UI.selectionVariant` na DDLX e `views` no manifest):

| Aba | Regra | Achados em 18/11 |
|---|---|---|
| Pessoas | `USTYP` = A (diálogo) | 1.040 |
| Usuários técnicos | sistema, comunicação, serviço ou referência | 1 (`ZKA_CAP_NF`) |
| Usuário inexistente | o nome não está na `USR02` (ex.: `PISUPER`, o superusuário padrão do PO, e um usuário apagado) | 5 |
| Sem usuário (rede) | o achado não tem usuário (logon sem criptografia, vários usuários) | 457 |
| Usuários da SAP | `SAP*`, `DDIC`, `TMSADM`, `EARLYWATCH`, `BGRRFDEST` | 305 |

- O `SAP_WFRT` e o `SAP_SYSTEM` saíram da lista principal e ficam na aba dos usuários da SAP.
- **O cache do navegador:** o S/4 serve o `manifest.json` com `max-age` de um ano. Depois de publicar uma versão nova, quem abre pelo `index.html` precisa recarregar com Ctrl+Shift+R. Pelo FLP o cache-buster resolve isso.

## A versão 1.2: casos, exceções, saúde, registro e configuração (23/11/2026)

O que a [revisão 3](revisao-fable/revisao-3-produto-e-roadmap-2026-11-20.md) pediu para o Raio-X ficar utilizável. Tudo construído e provado no S/4 de teste, no pacote `ZAIG` e na ordem `S4HK914263`; os fontes estão em `tecnico/raiox-s4/`.

### As abas do app

| Aba | O que mostra | De onde vem |
|---|---|---|
| **Casos** (a primeira) | Um caso = um usuário num dia, com a pior gravidade, quantas regras diferentes ele acendeu e quantas vezes. Ordenado pelo risco | `ZAIG_RX_C_CASO` sobre `ZAIG_RX_I_CASO`, só com os achados abertos |
| Pessoas, Usuários técnicos, Usuário inexistente, Sem usuário, Usuários da SAP | Os achados, linha a linha, por tipo de usuário | `ZC_RIEVO_RAIOX_ACHADOS` |
| **Aceitos** | Os achados cobertos por uma exceção que vale | O campo `Situacao` = Aceito |
| **Exceções** | O risco aceito: a regra, o usuário, o motivo e até quando vale. Cria, edita e apaga | `ZC_AIG_RX_EXC` (RAP com rascunho) sobre a tabela `ZAIG_RX_EXC` |
| **Saúde** | Oito linhas, lidas na hora: a coleta, as horas sem coleta, o job, a licença, o aviso, as exceções, a guarda e o dossiê | `ZAIG_RX_C_SAUDE` (custom entity), pela classe `ZCL_AIG_RX_VIGIA` |
| **Registro** | Cada aviso (enviado ou simulado) e cada abertura de dossiê: quem, quando, sobre quem | `ZAIG_RX_C_REGISTRO`, a união das tabelas `ZAIG_RX_AVISO` e `ZAIG_RX_ACESSO` |
| **Configuração** | O aviso por e-mail (desligado, simular, enviar), a partir de qual gravidade, quem recebe e com quantas horas avisar a coleta parada | `ZC_AIG_RX_CFG` (RAP com rascunho, só alterar) sobre `ZAIG_RX_CFG` |

A página do caso tem três partes: o caso, os achados do dia e **o dossiê do usuário no dia** (o que o S/4 registrou dele).

### As regras de cada parte

- **A exceção:**
  - vale para uma regra e um usuário; a regra `*` vale para todas as regras do usuário, e aí o usuário é obrigatório;
  - o motivo tem de ter pelo menos 10 letras;
  - a validade vai de hoje até um ano; vencida, o achado volta a contar como caso sozinho;
  - criar, alterar e apagar pede `S_ADMI_FCD` = `AUDA`; ver pede `AUDD`.
- **O aviso por e-mail:**
  - desligado por padrão; no modo simular, grava no registro o que enviaria e não envia nada;
  - junta num e-mail só os casos novos de ontem e de hoje, da gravidade escolhida para cima, e a coleta parada;
  - cada caso avisa uma vez por gravidade; a coleta parada, uma vez por dia;
  - roda no fim do job da coleta, de hora em hora (programa `ZRIEVO_RAIOX_COLETA`).
- **A vigia da coleta:**
  - conta as horas fechadas sem coleta pela marca que a coleta grava a cada hora;
  - a aba Saúde mostra "em dia", "atrasada" ou "parada", e as horas sem coleta das últimas 24;
  - [A ESCLARECER: se o job morrer de vez, ninguém manda o e-mail da coleta parada, porque é o próprio job que avisa. A aba Saúde mostra; o aviso por um segundo job, ou pelo Cockpit, fica para a fundação (A008).]
- **O registro do dossiê (LGPD):**
  - cada abertura grava quem abriu, quando, de quem e quantas linhas viu, numa conexão própria do banco (grava mesmo sendo uma leitura);
  - se o registro falhar, o dossiê não é mostrado;
  - o dossiê só abre para quem tem `S_ADMI_FCD` = `AUDD`;
  - os avisos e as aberturas ficam 365 dias (constante `c_dias_registro`); o job da coleta apaga o que passa disso.

### A prova (23/11/2026)

| O que | Como | Resultado |
|---|---|---|
| Os casos e as exceções | `ZCL_AIG_RX_PROVA` | 3 exceções inválidas recusadas e 4 gravadas; as linhas abertas caíram de 3.332 para 2.110 (1.222 aceitas) e os casos de 554 para 519; 22 casos no dia, 10 de gravidade alta ou crítica |
| O serviço do app, de dentro do SAP | `ZCL_AIG_RX_PROVA_APP` | Casos, Achados aceitos e Exceções respondem (HTTP 200) |
| O aviso, a configuração, o dossiê e as telas novas | `ZCL_AIG_RX_PROVA_VIGIA` | O aviso simulado listou os 2 casos críticos e não repetiu na segunda vez; a configuração recusou 4 valores errados e gravou 2 certos, voltando ao padrão; o dossiê aberto pela página do caso trouxe 54 linhas e a abertura ficou no registro; Saúde, Registro e Configuração respondem; o programa do job rodou inteiro, coletou a última hora (12 achados) e chamou o aviso ("desligado: nada a fazer") |
| A vigia e o aviso, com dublês | ABAP Unit de `ZCL_AIG_RX_VIGIA` (8 testes) | 8 de 8: nunca coletou, em dia, horas contadas, desligado não avisa, simulado avisa uma vez, só crítica ignora alta, alta entra se configurada, coleta parada vira aviso |
| A saúde ao vivo | `ZCL_AIG_RX_VIGIA` (classe de console) | Coleta em dia, 24 de 24 horas, job agendado, licença válida até 31/12/2027 |

### O que não foi provado

- **A tela.** O app 1.2.0 foi publicado, mas ninguém abriu as abas novas: o login do S/4 no Chrome expirou. O serviço que a tela usa foi chamado de dentro do SAP, entidade por entidade.
- **O envio de verdade.** Nenhum e-mail saiu, por decisão: só o modo simular e o desligado rodaram. O envio usa o BCS do SAP e depende do SCOT do cliente.
- **A regra L18 de cadência e o C12** seguem sem prova.

### O que falta de acabamento

- **Os acentos.** Os textos que vêm do ABAP (as linhas da aba Saúde, o corpo do e-mail e as mensagens de validação da configuração) estão sem acento. Acertar junto com a conferência na tela.
- **O job grava uma ordem de spool por hora** (a saída do programa). Trocar a saída por mensagem no log do job, para não repetir o spool cheio de 18/11.

### As escolhas desta construção

| Escolha | Por quê |
|---|---|
| O caso é o usuário no dia, e não o usuário na semana | É o que cabe numa leitura diária; o dia separa o que já foi visto do que é novo |
| A exceção não apaga o achado: ele vai para a aba Aceitos | O risco aceito continua à vista, e volta a contar quando a exceção vence |
| Um e-mail só, com todos os casos novos | Um e-mail por caso vira ruído em uma hora |
| O registro do dossiê fecha a porta quando falha | Dado pessoal sem registro de acesso é o que a LGPD não aceita |
| A saúde é uma custom entity lida na hora | Não precisa de job nem de tabela; mostra o estado no instante em que a pessoa olha |
| A configuração nasce pela classe `ZCL_AIG_RX_VIGIA` (console) | A tela só altera; a linha padrão, com tudo desligado, é gravada na instalação |

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1.0 | 15/11/2026 | O desenho: Analytical List Page sobre os achados gravados, Object Page com a lupa e o dossiê, a régua e os passos do Renato |
| 1.1 | 23/11/2026 | A versão 1.2 do app: os casos por usuário e dia, as exceções com validade, o aviso por e-mail em simulação, a vigia da coleta, o registro do dossiê e a configuração; o dossiê dentro da página do caso |
| 1.2 | 23/11/2026 | O tile resolvido: a causa (a chave `client` na configuração do atalho), o conserto pela `ZCL_AIG_FLP_INSTALAR` e a prova pelo `start_up` |

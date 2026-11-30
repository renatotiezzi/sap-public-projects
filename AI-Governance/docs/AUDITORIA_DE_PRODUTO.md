# Auditoria de produto

Entregável: A013

A nota do AI Governance como produto, dada por quem não construiu: o que é real, o que é casca e o que corrigir. É sobre o código e a entrega; a licença fica fora ([a decisão](decisoes/2026-11-25-a-licenca-fica-fora-da-nota-do-produto-por-agora.md)). Como cheguei em cada nota, com a régua, a prova de cada célula e o que ficou fora por decisão do Renato: [como cheguei na nota](AUDITORIA_COMO_CHEGUEI_NA_NOTA.md).

Versão 3 · 26/11/2026 (a nota medida de novo depois das correções; a versão 2, de 25/11, ficou no histórico).

## A nota: 5,3 de 10 (versão 3, 26/11/2026)

Medida de novo depois das correções. Só conta o que a revisora viu passar no S/4 pelo Speed Up. Na versão 2 (25/11), a nota era 4,25.

| O que foi construído | Front end | API | Back end | Dados | Segurança | Testes | Instalação | Média | Na v2 |
|---|---|---|---|---|---|---|---|---|---|
| Porta MCP | — | 7 | 6 | 7 | 4 | 8 | 5 | **6,2** | 5,7 |
| Regras (app e motor) | 5 | 4 | 7 | 6 | 5 | 8 | 4 | **5,6** | 3,3 |
| Categorias de dado | — | — | 7 | 7 | 6 | 7 | 5 | **6,4** | 6,4 |
| Os oito objetos (novo) | — | 6 | 7 | 7 | 7 | 8 | 4 | **6,5** | — |
| IAs e agentes (as telas) | 5 | 4 | 6 | 5 | 5 | 6 | 4 | **5,0** | 3,3 |
| Agentes de IA | — | 3 | 2 | 4 | 2 | 0 | 5 | **2,7** | 2,7 |
| Investigação | 5 | 4 | 3 | 5 | 4 | 6 | 4 | **4,4** | 3,3 |
| Raio-X | 6 | 6 | 7 | 7 | 6 | 4 | 5 | **5,9** | 5,6 |
| Painel e Monitor | 5 | 3 | 5 | 6 | 4 | 6 | 4 | **4,7** | 3,7 |
| **Média da camada** | **5,2** | **4,6** | **5,6** | **6,0** | **4,8** | **5,9** | **4,4** | **5,3** | 4,25 |

**O que subiu, com a prova:**
- **O motor de regras** (o back end das Regras foi de 3 para 7). A regra é uma classe Z, encontrada pelo dicionário do SAP, sem o `CASE` e sem BAdI. A regra do cliente age numa chamada real, pela função e não por lista de tabelas. O observar e o simular existem. Validado CA01 a CA08 da [EF do motor](../funcional/EF_MOTOR_DE_REGRAS.md).
- **Os oito objetos** entraram com 6,5: o caso por pontos, a pendência que fecha com a prova, a evidência que só inclui, a saúde do controle calculada, a retenção pelo job e o alerta de quem mexe no registro. Validado em 10 dos 11 critérios da [EF dos objetos](../funcional/EF_OS_OITO_OBJETOS.md).
- **Os testes** foram de 2,5 para 5,9:
  - a porta, 29 de 29;
  - as regras, 19 + 9;
  - as APIs de Regras e Guardrails, 20 e 12;
  - a Investigação, 14; o Monitor, 12; o Painel, 7;
  - os objetos, 13;
  - todos rodados pela revisora em 26/11 (`evi_f5364b49…`, `evi_0a3e5215…`, `evi_ce2ac137…`, `evi_5d250904…`, `evi_176addd7…`).
- **A segurança** foi de 3,6 para 4,8: mudar pede AUDA (item 3), o CPF em qualquer formato no ar (item 5) e a integridade do registro pelo log de tabela.
- **O front end** foi de 4,3 para 5,2: o i18n completo, em pt e en.

**O que segura a nota em 5:**
- **A porta presa numa reserva do Speed Up.** Seguem abertos:
  - a busca de objeto com a `S_DEVELOP` em `DUMMY` (item 4);
  - o registro que se perde em silêncio (item 6);
  - a limpeza no `initialize` (item 6);
  - o humano no próprio registro (CA04 dos objetos).
  
  O problema não é do produto: é a ferramenta que trava a entrega.
- **Os agentes não rodam** (2,7). Nenhum rodou com modelo. O caminho 1 espera a chave da Anthropic do Renato, e o caminho 2 espera as notas e a conta BTP.
- **As telas ainda são as quatro de antes,** com `fetch()` nos handlers próprios. As lentes do mapa, sobre os objetos novos, ainda não começaram (o passo 6).
- **A instalação** (4,4): o papel do launchpad ainda se chama `ZRIEVO_RAIOX_FLP` (item 7), há as sobras da R20 e a tabela `ZAIG_RISCOS` com o nome provisório.
- **O uso real é zero.** São 639 chamadas, todas de IAs de prova (`evi_47f7b830…`).
- **As 41 regras L do Raio-X** têm teste, mas ele está preso numa reserva.

## O que corrigir, em ordem

Cada item passou pela conferência tripla e não contraria nenhuma decisão do Renato. Só vale com prova no S/4: teste verde, chamada real na `ZAIG_CHAMADA` ou evidência do Speed Up.

1. **Os testes da porta verdes (29 de 29)** e as linhas R01 a R19 fora do estado das regras. O de/para guarda o histórico. Apagar linha é com o OK do Renato.
2. **O motor de regras por classe.**
   - Criar o enhancement spot `ZAIG_REGRAS` com a interface `ZIF_AIG_REGRA`:
     - DESCREVER: ID, título, porquê, parâmetros, efeitos e momento;
     - AVALIAR(contexto): o agente, a ferramenta, os objetos tocados com a categoria, o sistema, a hora, as linhas, o histórico e, no momento DEPOIS, o texto da resposta.
   - Transformar as P01 a P18 em classes de uma implementação do produto. O `CASE` sai, e o comportamento não muda.
   - Fazer uma regra de cliente só por classe, que aparece sozinha na tela "Regras" e barra (ou alerta) uma chamada real.
   - Pôr no "Criar uma regra" a opção "Regra por código".
3. **Mudar pede outra autorização, não a de ver.** As APIs de Regras e Guardrails conferem só `S_ADMI_FCD AUDD`, inclusive para gravar. Correção: seguir a Central (RAP), que já pede `AUDA` para mudar.
4. **A `BUSCAR_OBJETO` confere a `S_DEVELOP` com o pacote, o tipo e o nome de cada objeto, e não com `DUMMY`.** Sem isso, a proteção do pacote ZAIG pela `S_DEVELOP`, que o Renato escolheu em 25/11, não vale pela porta (`zcl_aig_ferramentas`, linha 433).
5. **O CPF e o CNPJ em qualquer formato,** como decidido em 24/11. Hoje "123 456 789 09" escapa (`zcl_aig_politica`, linha 137). O mesmo vale para o telefone da P12, que só é pego com hífen (`zcl_aig_regras`, linha 434).
6. **O registro nunca se perde em silêncio.** Hoje o INSERT da `ZAIG_CHAMADA` não confere o `sy-subrc`, e a falha do UUID sai sem registrar (`zcl_aig_porta`, linhas 148 a 161). Correção: a falha vira um aviso visível (SLG1 ou o Painel). A porta não passa a barrar por isso.
7. **O papel do FLP com o nome ZAIG e criado pelo caminho standard,** não por `INSERT` direto na AGR_HIER, AGR_BUFFI e AGR_HIERT. Hoje ele se chama `ZRIEVO_RAIOX_FLP` (`zcl_aig_flp_area`, linhas 9 e 82 a 86). Os 3 auxiliares no `$TMP` (ZCL_AIG_PACOTE, ZCL_AIG_TMP_FONTES, ZCL_AIG_TMP_ATIV) saem com o OK do Renato.
8. **Os testes que faltam:**
   - as 22 regras L do Raio-X;
   - as APIs de Regras e Guardrails;
   - a Investigação, o Painel e o Monitor;
   - um OPA por app no fluxo principal.
9. **O front end:**
   - o i18n de verdade (383 textos fixos);
   - o modelo OData V4 sobre o RAP que já existe, mantendo os apps freestyle.
10. **O desempenho:** `ligadas()` roda três vezes por chamada, cada vez com três SELECTs. Correção: guardar o resultado durante a chamada.

## A correção, item a item

A sessão de correção marca aqui cada item com a data e a prova, porque a mensagem para a sessão revisora pode ficar retida.

- [ ] **1. Os testes da porta e as linhas R:** em aberto (25/11).
  - O include de testes da `ZCL_AIG_PORTA` segue preso na reserva `int_1c956c37…` do Speed Up. A reserva prende a classe inteira para gravar, então os itens 6 e 10 também esperam por ela.
  - **As linhas R:** feito em 25/11, com o OK do Renato ([a decisão](decisoes/2026-11-25-as-linhas-r01-a-r19-saem-da-zaig-rg-est.md)). A `ZCL_AIG_RG_LIMPAR_R` apagou da `ZAIG_RG_EST` só a lista exata R01 a R19: 19 linhas antes, 19 apagadas, 0 depois, e as 39 linhas P, L, F e E ficaram (`evi_47789b2f6f2842029d087daf99bb5b96`). O histórico do ID antigo segue no de/para.
  - **Validado pela sessão revisora em 25/11 (as linhas R):** li a `ZAIG_RG_EST` no S/4, e são 39 linhas, nenhuma R: E01, P01 a P18, F01 e L00 a L18 (`evi_09532343129444e69c3854c0c55fe8ac`). O OK do Renato está na decisão gravada. A outra metade (a porta em 29 de 29) segue em aberto.
- [ ] **2. O motor de regras por classe** (EF do motor 1.3, sem BAdI): no ar desde 25/11.
  - A `ZCL_AIG_REGRAS` acha as regras pela interface `ZIF_AIG_REGRA`, lida da `SEOMETAREL`, sem o `CASE`, e cada regra é uma classe.
  - Provados, como está em [a entrega da EF](../funcional/EF_MOTOR_DE_REGRAS.md): CA01, CA02, CA03, CA05, CA07 e CA08.
  - A CA04 e a CA06 estão provadas no motor e esperam a tela (a `ZCL_AIG_RG_API`, presa numa reserva).
- [x] **3. Mudar pede AUDA:** feito em 25/11.
  - Nas APIs de Regras e de Guardrails, todo POST que grava pede `S_ADMI_FCD AUDA`, como a Central. Ver e o que só calcula (o montar das Regras; o montar e o simular do Guardrails) seguem com AUDD.
  - Prova: `ZCL_AIG_TESTE_AUTORIZ`, 6 de 6 verdes no S/4, evidência `evi_d86c69b44a6e4e7a9278fffd34cd345f`. O dublê de autorização do ABAP Unit prova que só AUDD vê e não muda, que AUDA muda e que sem nada não vê.
  - **Validado pela sessão revisora em 25/11:**
    - **O teste:** rodei de novo a `ZCL_AIG_TESTE_AUTORIZ` no S/4, 6 de 6 verdes (`evi_bdfeaa7e582d43e99b72a9dfbf65e889`).
    - **O S/4 igual ao repositório:** li no S/4 o fonte dos dois handlers, e a trava está lá, antes de qualquer rota (`evi_238a39e9…` e `evi_e35f8629…`).
    - **A lista é fechada por padrão:** o `muda()` trata todo POST como gravação, menos o que só calcula (`montar` e `simular`). Uma rota nova que grave nasce travada.
    - **As rotas GET só leem:** catalogo, quebras, categorias, classificar, resumo, tabelas e usuario.
    - **Nenhuma decisão contrariada.**
    - **Limite da prova:** o teste confere a lógica, não o pedido HTTP inteiro com um usuário sem AUDA. Abrir uma regra no app com um usuário só de AUDD e ver o 403 fecha essa última milha.

- [ ] **4. A `S_DEVELOP` por objeto na busca:** pronto no repositório (25/11), sem subir.
  - Na `BUSCAR_OBJETO`, cada objeto passa pela `S_DEVELOP` com o pacote, o tipo e o nome dele, e não aparece se ela negar. A resposta diz quantos ficaram de fora (`semAutorizacao`). A `DESCREVER_TABELA` também passou a conferir o pacote.
  - Preso: o primeiro envio voltou 409 (a classe está na ordem S4HK914283) sem gravar nada, e o Speed Up prendeu a `ZCL_AIG_FERRAMENTAS` na reserva `int_a7d17494…`.
- [x] **5. CPF, CNPJ e telefone em qualquer formato:** feito em 25/11.
  - **CPF e CNPJ:** a política (`ZCL_AIG_POLITICA=>TRECHOS_DOCUMENTOS`, que a P07 e o perfil usam) pega 11 ou 14 dígitos juntos ou separados por espaço, ponto, hífen ou barra, sempre com o dígito verificador conferido. "529 982 247 25" agora é pego. Está no ar: o motor de hoje já chama a política.
  - **Telefone (a P12):** pega o telefone com DDD em qualquer formatação: parênteses, espaço, ponto, hífen e +55. O número cru de 10 ou 11 dígitos fica de fora de propósito, porque é o formato do número de documento do SAP (o pedido 4500012345). A P12 nova já está na classe `ZCL_AIG_REGRA_P12`, mas só age nas chamadas reais quando o motor por classe (item 2) subir.
  - **Prova:** `ZCL_AIG_TESTE_DOCUMENTOS`, 9 de 9 verdes no S/4, evidência `evi_093aed248a64413cb750afd21c5d5719`. São 7 formatos de CPF, 4 de CNPJ e 9 de telefone; o dígito errado, o número colado e o pedido do SAP não contam; a máscara guarda o formato; a P07 e a P12 pela interface da interface de regra; e a regra desligada não conta.
  - **Validado pela sessão revisora em 25/11: o CPF e o CNPJ, sim; o telefone, em parte.**
    - **O teste:** rodei de novo a `ZCL_AIG_TESTE_DOCUMENTOS` no S/4, 9 de 9 verdes (`evi_873d2bcde7684c74bdacf9bfd10d6d9c`).
    - **O CPF e o CNPJ estão no ar:** li no S/4 o fonte da `ZCL_AIG_POLITICA` (`evi_340710f8…`) e o motor de hoje (`ZCL_AIG_REGRAS`, método `depois`, linha 395, `evi_f1834bc0…`), que chama o `mascarar_documentos`. A decisão de 24/11 ("em qualquer campo, em qualquer formato") está cumprida.
    - **O telefone está certo na classe, mas ainda não age:** a porta segue com a P12 antiga, que só pega o telefone com hífen, até o motor por classe (item 2) subir. Fica validado de vez com o CA01 da [EF do motor](../funcional/EF_MOTOR_DE_REGRAS.md).
    - **O número cru de 10 ou 11 dígitos fora do telefone:** aceito. O número de documento do SAP (o pedido 4500012345) daria alarme falso em toda leitura.
    - **Limite da prova:** o teste confere a lógica. Uma chamada real pela porta, com um CPF com espaços numa tabela de teste, fecha a última milha quando o include da porta sair da reserva.

- [ ] **7. O papel do FLP pelo caminho standard:** o código foi feito e está ativo no S/4 em 25/11; os passos que mexem em papel ou apagam objeto esperam o OK do Renato.
  - **O código:** o menu do papel vai pela `PRGN_SAVE_ROLE_MENU`, a função com que a própria PFCG grava o menu, com o bloqueio do papel, a conferência de autorização, o documento de alteração e a ordem de transporte (`ZCL_AIG_PAPEL_MENU`). Nenhuma classe do produto grava mais na AGR_HIER, AGR_BUFFI ou AGR_HIERT.
  - **O papel:** é o `ZAIG_GOVERNANCA`, criado pela `PRGN_RFC_CREATE_ACTIVITY_GROUP` e já atribuído ao RXTIEZZI pela `BAPI_USER_ACTGROUPS_ASSIGN`. A `ZCL_AIG_FLP_AREA`, a `ZCL_AIG_FLP_CATALOGO` e a `ZCL_AIG_PAPEL_GOVERNANCA` deixaram o `ZRIEVO_RAIOX_FLP`, que não está em nenhum usuário (AGR_USERS).
  - **O papel antigo:** feito em 25/11, com o OK do Renato ([a decisão](decisoes/2026-11-25-o-papel-zrievo-raiox-flp-e-os-tres-auxiliares-do-tmp-saem.md)). A `ZCL_AIG_PAPEL_APAGAR_ANTIGO` apagou o `ZRIEVO_RAIOX_FLP` pela `PRGN_ACTIVITY_GROUP_DELETE`, depois de conferir que nenhum usuário e nenhum papel composto o tinha (`evi_9881a2347f2546d19085cb3f2c1b57a6`). Ficaram o `ZAIG_GOVERNANCA` e o `ZAIG_MCP_CONSULTA`.
  - **Os 3 do `$TMP`:** o Renato deu o OK. Esperam a aprovação dele no Speed Up desktop, que o `sap.abap.object.delete` pede mesmo com o OK na conversa. As 3 classes só se referem a si mesmas.
  - **Espera o OK:** regravar pela PFCG o menu do `ZAIG_GOVERNANCA`, que nasceu por INSERT, com o mesmo conteúdo.

- [ ] **8. Os testes que faltam:** quase feito em 25/11; só as regras L esperam.
  - **ABAP, verdes no S/4:**
    - `ZCL_AIG_TESTE_RG_API`: 20, `evi_5ee3d6ef…`;
    - `ZCL_AIG_TESTE_GR_API`: 12, `evi_201a9334…`;
    - `ZCL_AIG_TESTE_INVEST`: 14, `evi_9af9dd97…`;
    - `ZCL_AIG_TESTE_MONITOR`: 12, `evi_e2074f2e…`;
    - `ZCL_AIG_TESTE_PAINEL`: 7, `evi_33128fab…`;
    - `ZCL_AIG_TESTE_BADI`: 19, `evi_d21a406a…`;
    - `ZCL_AIG_TESTE_DOCUMENTOS`: 9;
    - `ZCL_AIG_TESTE_AUTORIZ`: 6.
  - **As regras L:** os 41 testes estão prontos em `tecnico/testes/zcl_aig_teste_regras_l.clas.abap`, mas a classe está presa na reserva `int_519c88e5…`. As L10 a L15 leem a estatística do kernel e não têm dublê.
  - **OPA:** um por app, com o fluxo principal, em `<app>/app/webapp/test/opa/`. Os 6 deram verde no navegador sobre as views com o i18n: 10 testes e 32 asserções. Os testes simulam os métodos de dados do controller, e não a rede.
  - **Os defeitos que os testes acharam:** cada um tem um teste na `ZCL_AIG_TESTE_DEFEITOS`, vermelho hoje de propósito e verde quando o código for corrigido (`evi_797ad19aec0a44069df02b01891e9197`). A correção espera as reservas do Speed Up, porque as classes estão presas.
    - **D01** `d01_criar_registra_ligou`: o rastro de criar uma regra grava PARAMETROS, e não LIGOU (`ZCL_AIG_RG_API`, `criar` e `gravar_estado`).
    - **D02** `d02_efeito_recusa_inexistente`: o `efeito` aceita e grava a regra X99, que não existe.
    - **D03** `d03_modelo_liga_sem_estado`: ativar um modelo pula a regra sem linha na `ZAIG_RG_EST`, porque a variável do SELECT não é limpa.
    - **D04** `d04_simulador_meia_noite`: o simulador do Guardrails barra a faixa que vira a meia-noite, que a porta deixa passar (`ZCL_AIG_GR_API`, `simular_politica`).
    - **D05** `d05_anomalia_so_tools_call`: o "Uso acima do normal" da Investigação conta o aperto de mão do MCP (`ZCL_AIG_INV_ANOMALIA`).
    - **D06** `d06_serie_do_monitor_sem_erros`: a série do Monitor soma o erro às permitidas, e o cartão não (`ZCL_AIG_MON_API`, `resumo`).
- [x] **9. O i18n e o modelo OData V4:** feito em 25/11, com os 6 apps no S/4.
  - **O i18n:** nos 6 apps, 682 chaves, com o `i18n_pt` e o `i18n_en`. Nenhum texto visível ficou fixo nas views.
  - **O modelo OData V4:** a Central, o Guardrails, a Investigação e o Painel leem e gravam pelo `sap.ui.model.odata.v4.ODataModel` do manifest, sobre os serviços RAP. As Regras e o Monitor não têm RAP por trás e seguem pelo handler.
  - **A prova no S/4, pelo Chrome:**
    - os 6 apps abrem com os dados reais e sem erro no console;
    - a Investigação lê pelo modelo (`Trabalhos` e `Evidencias`, com `$skip`/`$top`, HTTP 200);
    - na Central, o código publicado reativou e suspendeu a IA de teste `COPILOT-VENDAS` e fez o rascunho (Edit, PATCH e Activate). A IA ficou como estava: suspensa, com o mesmo nome e sem rascunho.
  - **Um defeito achado e corrigido antes do uso:** a ação ligada por caminho absoluto ia sem a ETag, e o RAP exige o If-Match. Agora a ação vai ligada à entidade já lida.
  - **Os deploys:** `evi_a0da3e1e…` (Investigação), `evi_b628cfb1…` (Painel), `evi_e731aded…` (Regras), `evi_e754ab5b…` (Monitor), `evi_1e73384e…` (Guardrails) e `evi_8b66da60…` (Central).
  - **Validado pela sessão revisora em 25/11: o i18n, sim; o OData, em parte.**
    - **O i18n:** conferi nos 6 apps do repositório. São 700 chaves em pt e o mesmo número em en, nenhum texto fixo nas views e 751 referências `{i18n>}`. Cada app tem os testes OPA.
    - **O OData V4:** a Central, o Guardrails, a Investigação e o Painel declaram o modelo V4. As **Regras e o Monitor seguem só pelo `fetch()`** no handler próprio, e o Guardrails, a Investigação e o Painel ainda misturam os dois. A troca completa fica para quando cada app for refeito como lente do mapa, pela EF dele.
    - **Uma nota de sequência:** pela proposta da revisora ([o que temos e o que o mapa pede](../funcional/TEMOS_X_MAPA.md)), os itens 8 e 9 viraram regra de toda EF de app, porque os apps de hoje serão refeitos. O trabalho não se perde: as chaves de i18n e os OPA passam para as lentes novas. Daqui em diante, mudança de tela só com EF.
  - **O cache do launchpad:** o índice dos apps é recalculado pelo job periódico `/UI5/APP_INDEX_CALCULATE` do próprio SAP. A `ZCL_AIG_UI5_INDICE` está presa numa reserva de outra sessão.

- [x] **10. As regras uma vez por chamada:** feito em 25/11, no motor por classe que está no ar.
  - O ANTES lê as regras e guarda; o DEPOIS e o REGISTRAR da mesma chamada usam o guardado.
  - As classes de regra são instanciadas uma vez por sessão (RF12).
  - Prova: o atacante seguiu em 24 de 24 e 14 de 14 (`evi_ac1f170de5f94488a7e0c11dc06dc32d`).

**Para quando a reserva da `ZCL_AIG_PORTA` sair** (pedidos da EF dos oito objetos, A025, 25/11):
- gravar o humano (o dono da `ZAIG_AGENTE` naquele momento) no INSERT da `ZAIG_CHAMADA`, junto com o item 6;
- tirar o `limpar()` do initialize, porque a retenção agora é do job `ZAIG_LIMPEZA`. A `ZAIG_CONFIG-GUARDA_DIAS` está em 365, então hoje ele não apaga nada dentro da retenção.

Fora da lista por decisão do Renato: a R20, os agentes no ISLM, a chave num cofre, barrar por padrão, trocar o freestyle, os 30 dias do Raio-X, juntar apps, horas e a licença. A lista completa, com cada decisão, está no [como cheguei na nota](AUDITORIA_COMO_CHEGUEI_NA_NOTA.md).

[A ESCLARECER: os agentes rodam fora (a decisão de 25/11) ou no ISLM (o passo 4 da revisão do produto, ao qual o Renato disse "Sim, começa")?]

## Histórico de versões

| Versão | Data | O que mudou |
|---|---|---|
| 1 | 25/11/2026 | A primeira auditoria: nota 4, as 10 falhas |
| 3 | 26/11/2026 | A nota medida de novo: 5,3 de 10. Sobem o motor de regras, os oito objetos (novos), os testes, a segurança e o front end. Seguram a porta presa no Speed Up, os agentes parados, as telas antigas, a instalação e o uso real zero |
| 2 | 25/11/2026 | A conferência tripla: saem a licença (decisão), "nada é instalável" e o `$TMP` (eram objetos de outra pessoa), o cofre da chave, o ISLM, o barrar por falha, a tabela Z nova e o teto de linhas; entra o score por camada; a nota segue 4 |

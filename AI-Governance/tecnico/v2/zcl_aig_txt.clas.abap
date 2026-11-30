"! Os textos que o ABAP do AI Governance manda as telas, em portugues e ingles
CLASS zcl_aig_txt DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (item 7, o i18n): cada frase que uma rota devolve a tela sai daqui, pelo idioma da
* sessao (sy-langu E = ingles; o resto, portugues). Os marcadores &1 a &4 recebem os valores. O dado gravado
* (motivo do caso, conteudo da evidencia) fica no idioma em que nasceu, como todo dado.
* A escolha: a classe de mensagens (T100) pede a traducao pela SE63, mensagem a mensagem; aqui as duas linguas
* ficam juntas, sobem pelo Speed Up e o ABAP Unit confere que nenhuma frase ficou sem traducao.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_texto,
             id TYPE string,
             pt TYPE string,
             en TYPE string,
           END OF ty_texto.
    TYPES ty_t_texto TYPE STANDARD TABLE OF ty_texto WITH EMPTY KEY.
    "! A frase pelo id, no idioma da sessao (ou no iv_langu), com &1 a &4 trocados
    CLASS-METHODS t
      IMPORTING iv_id     TYPE clike
                iv_1      TYPE any OPTIONAL
                iv_2      TYPE any OPTIONAL
                iv_3      TYPE any OPTIONAL
                iv_4      TYPE any OPTIONAL
                iv_langu  TYPE sylangu DEFAULT sy-langu
      RETURNING VALUE(rv) TYPE string.
    "! Todas as frases (para o teste)
    CLASS-METHODS todas
      RETURNING VALUE(rt) TYPE ty_t_texto.
ENDCLASS.

CLASS zcl_aig_txt IMPLEMENTATION.
  METHOD t.
    DATA(lt) = todas( ).
    DATA(lv_id) = to_upper( iv_id ).
    READ TABLE lt INTO DATA(ls) WITH KEY id = lv_id.
    IF sy-subrc <> 0.
      rv = lv_id.
      RETURN.
    ENDIF.
    rv = COND #( WHEN iv_langu = 'E' THEN ls-en ELSE ls-pt ).
    IF iv_1 IS SUPPLIED.
      rv = replace( val = rv sub = `&1` with = |{ iv_1 }| occ = 0 ).
    ENDIF.
    IF iv_2 IS SUPPLIED.
      rv = replace( val = rv sub = `&2` with = |{ iv_2 }| occ = 0 ).
    ENDIF.
    IF iv_3 IS SUPPLIED.
      rv = replace( val = rv sub = `&3` with = |{ iv_3 }| occ = 0 ).
    ENDIF.
    IF iv_4 IS SUPPLIED.
      rv = replace( val = rv sub = `&4` with = |{ iv_4 }| occ = 0 ).
    ENDIF.
  ENDMETHOD.

  METHOD todas.
    rt = VALUE #(
      " O caso
      ( id = `CASO_SO_NOVO`     pt = `So o caso novo entra em analise.`
                                en = `Only a new case can go into analysis.` )
      ( id = `CASO_FECHADO`     pt = `O caso ja esta fechado.`
                                en = `The case is already closed.` )
      ( id = `CASO_CLASSIF`     pt = `Fechar o caso pede a classificacao: esperado, falso positivo, tratado, virou pendencia ou escalado.`
                                en = `Closing the case needs a classification: expected, false positive, handled, became an action item or escalated.` )
      ( id = `CASO_NAO_EXISTE`  pt = `O caso nao existe.`
                                en = `The case does not exist.` )
      " A pendencia
      ( id = `PEND_SO_ABERTA`   pt = `So a pendencia aberta entra em correcao.`
                                en = `Only an open action item can go into correction.` )
      ( id = `PEND_SO_CORR`     pt = `So a pendencia aberta ou em correcao recebe a correcao.`
                                en = `Only an open or in-correction action item can receive the correction.` )
      ( id = `PEND_PROVA`       pt = `A correcao pede a prova (o que foi feito e onde conferir).`
                                en = `The correction needs proof (what was done and where to check it).` )
      ( id = `PEND_FECHADA`     pt = `A pendencia ja esta fechada.`
                                en = `The action item is already closed.` )
      ( id = `PEND_FECHAR_PROVA` pt = `Fechar exige a prova: anexe o que mostra que foi corrigido.`
                                en = `Closing requires proof: attach what shows it was fixed.` )
      ( id = `PEND_OUTRA_ANTES` pt = `Outra pessoa confere: registre a correcao antes, para outra pessoa fechar.`
                                en = `Someone else checks: record the correction first, so another person can close it.` )
      ( id = `PEND_OUTRA`       pt = `Outra pessoa confere: &1 corrigiu; quem fecha e outra pessoa.`
                                en = `Someone else checks: &1 made the correction, so another person must close it.` )
      ( id = `PEND_NAO_EXISTE`  pt = `A pendencia nao existe.`
                                en = `The action item does not exist.` )
      " A evidencia
      ( id = `EVID_SO_COLETADA` pt = `So a evidencia coletada ou em validacao se valida.`
                                en = `Only collected or in-validation evidence can be validated.` )
      ( id = `EVID_QUEM_COLETOU` pt = `Quem coletou nao valida: &1 coletou esta evidencia.`
                                en = `Whoever collected it cannot validate it: &1 collected this evidence.` )
      ( id = `EVID_SO_VALIDADA` pt = `So a evidencia validada se congela no periodo.`
                                en = `Only validated evidence can be frozen in the period.` )
      ( id = `EVID_SO_INCLUI`   pt = `A evidencia so inclui: nao se altera nem se apaga (so o job de retencao apaga o vencido).`
                                en = `Evidence is append-only: it is never changed or deleted (only the retention job deletes what expired).` )
      ( id = `EVID_ACAO`        pt = `A acao &1 nao existe na evidencia.`
                                en = `The action &1 does not exist for evidence.` )
      ( id = `EVID_NAO_EXISTE`  pt = `A evidencia nao existe.`
                                en = `The evidence does not exist.` )
      " A saude do controle
      ( id = `SAUDE_SEM_REGRA`  pt = `Critico: nenhuma regra mantem este controle.`
                                en = `Critical: no rule keeps this control.` )
      ( id = `SAUDE_DESLIGADAS` pt = `Critico: as &1 regras deste controle estao desligadas.`
                                en = `Critical: the &1 rules of this control are switched off.` )
      ( id = `SAUDE_PQ_DESLIG`  pt = `&1 de &2 regras desligadas`
                                en = `&1 of &2 rules switched off` )
      ( id = `SAUDE_PQ_ACHADOS` pt = `&1 achado(s) sem tratamento`
                                en = `&1 finding(s) not handled` )
      ( id = `SAUDE_PQ_SEM_EVID` pt = `nenhuma evidencia coletada`
                                en = `no evidence collected` )
      ( id = `SAUDE_PQ_EVID_VELHA` pt = `a ultima evidencia tem &1 dias (o esperado e ate &2)`
                                en = `the latest evidence is &1 days old (expected: up to &2)` )
      ( id = `SAUDE_OK`         pt = `Saudavel: &1 regra(s) ligada(s), nenhum achado sem tratamento e evidencia de &2 dia(s).`
                                en = `Healthy: &1 rule(s) on, no finding left unhandled and evidence from &2 day(s) ago.` )
      ( id = `SAUDE_RISCO`      pt = `Em risco: &1.`
                                en = `At risk: &1.` )
      ( id = `CONTROLE_NAO_EXISTE` pt = `O controle nao existe.`
                                en = `The control does not exist.` )
      ( id = `RISCO_NAO_EXISTE` pt = `O risco nao existe.`
                                en = `The risk does not exist.` )
      " O prazo
      ( id = `PRAZO_SEM`        pt = `Sem prazo`          en = `No due date` )
      ( id = `PRAZO_VENCIDA`    pt = `Vencida`            en = `Overdue` )
      ( id = `PRAZO_SEMANA`     pt = `Vence esta semana`  en = `Due this week` )
      ( id = `PRAZO_OK`         pt = `No prazo`           en = `On time` )
      " Guardrails: pedem atencao
      ( id = `RG_ALERTA_1`      pt = `O alerta passou &1 vez nesta semana e nenhum caso foi aberto`
                                en = `The alert fired &1 time this week and no case was opened` )
      ( id = `RG_ALERTA_N`      pt = `O alerta passou &1 vezes nesta semana e nenhum caso foi aberto`
                                en = `The alert fired &1 times this week and no case was opened` )
      ( id = `RG_EXC_1`         pt = `&1 exceção vencida`     en = `&1 expired exception` )
      ( id = `RG_EXC_N`         pt = `&1 exceções vencidas`   en = `&1 expired exceptions` )
      ( id = `RG_MODELO`        pt = `Um modelo ativo pede esta regra, e ela foi desligada à mão`
                                en = `An active model requires this rule, and it was switched off by hand` )
      " IA & Agentes: por onde a IA entra
      ( id = `IA_ENTRA_AMBOS`   pt = `pela porta e por fora`  en = `through the gateway and around it` )
      ( id = `IA_ENTRA_FORA`    pt = `por fora`               en = `around the gateway` )
      ( id = `IA_ENTRA_PORTA`   pt = `pela porta`             en = `through the gateway` )
      ( id = `IA_ENTRA_SEM`     pt = `sem uso em 7 dias`      en = `no use in 7 days` )
      " A configuracao (SCC4)
      ( id = `CUST_REQUEST`     pt = `Este sistema grava a configuração numa request de customizing: escolha uma nova ou uma sua.`
                                en = `This system records configuration in a customizing request: choose a new one or one of yours.` )
      ( id = `CUST_FECHADO`     pt = `Este sistema não aceita mudança de configuração. Ajuste no DEV e suba por request.`
                                en = `This system does not accept configuration changes. Change it in DEV and move it with a request.` )
      ( id = `CUST_LIVRE`       pt = `Gravado só neste sistema, sem request.`
                                en = `Saved in this system only, without a request.` )
      ( id = `CUST_SEM_CRIAR`   pt = `Você não pode criar request: peça ao Basis.`
                                en = `You cannot create a request: ask Basis.` )
      ( id = `CUST_NAO_CRIOU`   pt = `O SAP não criou a request (código &1).`
                                en = `SAP did not create the request (code &1).` )
      ( id = `CUST_SEM_TAREFA`  pt = `Você não tem uma tarefa aberta na &1.`
                                en = `You have no open task in &1.` )
      ( id = `CUST_NAO_ACEITOU` pt = `O SAP não aceitou as chaves na request &1 (código &2).`
                                en = `SAP did not accept the keys in request &1 (code &2).` )
      " A autorizacao (ZAIG_GOV)
      ( id = `GOV_CONF`         pt = `Mudar pede a autorização ZAIG_GOV com CONF (o papel ZAIG_GOV_CONFIGURA). Peça ao administrador de segurança.`
                                en = `Changing needs authorization ZAIG_GOV with CONF (role ZAIG_GOV_CONFIGURA). Ask your security administrator.` )
      ( id = `GOV_CASO`         pt = `Decidir o caso pede a autorização ZAIG_GOV com CASO (o papel ZAIG_GOV_INVESTIGA). Peça ao administrador de segurança.`
                                en = `Deciding the case needs authorization ZAIG_GOV with CASO (role ZAIG_GOV_INVESTIGA). Ask your security administrator.` )
      ( id = `GOV_PEND`         pt = `Tratar pendência pede a autorização ZAIG_GOV com PEND (o papel ZAIG_GOV_INVESTIGA). Peça ao administrador de segurança.`
                                en = `Handling action items needs authorization ZAIG_GOV with PEND (role ZAIG_GOV_INVESTIGA). Ask your security administrator.` )
      ( id = `GOV_VER`          pt = `Ver pede a autorização ZAIG_GOV com VER (o papel ZAIG_GOV_OLHA). Peça ao administrador de segurança.`
                                en = `Viewing needs authorization ZAIG_GOV with VER (role ZAIG_GOV_OLHA). Ask your security administrator.` ) ).
  ENDMETHOD.
ENDCLASS.

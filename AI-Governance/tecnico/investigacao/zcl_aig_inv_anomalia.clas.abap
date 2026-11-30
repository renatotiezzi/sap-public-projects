CLASS zcl_aig_inv_anomalia DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: o gatilho de uso anormal (a F4 do plano da nota 9).
* De hora em hora (job ZAIG_INV_ANOMALIA): para cada agente da Central, as chamadas pela porta MCP nas ultimas
* 24 horas contra a media por dia dos 14 dias anteriores; para cada usuario, os achados do Raio-X do mesmo jeito.
* Passou do normal (3 vezes a media e acima de um minimo absoluto): poe o sujeito na fila do Investigador
* (uma vez por dia por sujeito) e roda na hora o tema deterministico (ZCL_AIG_INV_TEMA), com o alerta em cima.
* O segundo gatilho (F6, 25/11): o agente barrado ao tentar tabela sensivel (USR02, BSEG, PA0008...) pelo menos
* c_min_sensivel vezes em 24 horas, mesmo com pouco volume. Volume sozinho deixava passar a IA curiosa.
* Rodar a classe pelo Eclipse agenda o job (se faltar) e mostra o que passaria do normal agora, sem investigar.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_job        TYPE btcjob VALUE 'ZAIG_INV_ANOMALIA',
               c_min_agente TYPE i VALUE 30,
               c_min_user   TYPE i VALUE 20,
               c_fator      TYPE i VALUE 3,
               c_min_sensivel TYPE i VALUE 2,
               " A janela do normal (27/11/2026): os dias antes que dao a media; o Raio-X V2 usa a mesma
               c_dias_base  TYPE i VALUE 14.
    TYPES: BEGIN OF ty_alerta,
             tipo    TYPE string,
             sujeito TYPE string,
             atual   TYPE i,
             media   TYPE decfloat16,
             novo    TYPE abap_bool,
             motivo  TYPE string,
           END OF ty_alerta,
           ty_t_alerta TYPE STANDARD TABLE OF ty_alerta WITH EMPTY KEY.
    "! Uma rodada: acha quem passou do normal; com iv_investigar, enfileira e investiga
    CLASS-METHODS rodar
      IMPORTING iv_investigar TYPE abap_bool DEFAULT abap_true
      RETURNING VALUE(rt)     TYPE ty_t_alerta.
    "! Agenda o job de hora em hora, se ainda nao houver um liberado
    CLASS-METHODS agendar
      RETURNING VALUE(rv) TYPE string.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_uso,
             sujeito TYPE string,
             dia     TYPE d,
             hora    TYPE t,
             qtd     TYPE i,
           END OF ty_uso,
           ty_t_uso TYPE STANDARD TABLE OF ty_uso WITH EMPTY KEY.
    CLASS-METHODS avaliar
      IMPORTING iv_tipo TYPE string
                it_uso  TYPE ty_t_uso
                iv_min  TYPE i
      CHANGING  ct      TYPE ty_t_alerta.
ENDCLASS.

CLASS zcl_aig_inv_anomalia IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( agendar( ) ).
    DATA(lt) = rodar( iv_investigar = abap_false ).
    out->write( |Acima do normal agora: { lines( lt ) }| ).
    LOOP AT lt INTO DATA(ls).
      out->write( COND string( WHEN ls-motivo IS NOT INITIAL THEN |  { ls-tipo } { ls-sujeito }: { ls-motivo }|
                               ELSE |  { ls-tipo } { ls-sujeito }: { ls-atual } nas últimas 24 h, média { ls-media DECIMALS = 1 } por dia| ) ).
    ENDLOOP.
  ENDMETHOD.

  METHOD rodar.
    DATA(lv_de) = CONV d( sy-datum - 15 ).
    DATA lt_uso TYPE ty_t_uso.
    SELECT agente_id AS sujeito, dia, hora, COUNT(*) AS qtd FROM zaig_chamada
      WHERE agente_id <> @space AND dia >= @lv_de
      GROUP BY agente_id, dia, hora
      INTO CORRESPONDING FIELDS OF TABLE @lt_uso.
    avaliar( EXPORTING iv_tipo = `AGENTE` it_uso = lt_uso iv_min = c_min_agente CHANGING ct = rt ).

    " O segundo gatilho: tentou tabela sensivel e a porta barrou, nas ultimas 24 horas
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    SELECT agente_id, alvo, dia, hora FROM zaig_chamada
      WHERE agente_id <> @space AND resultado = 'B' AND dia >= @lv_ontem
        AND motivo IN ('ALVO_FORA_DA_LISTA', 'CATEGORIA_FORA_DO_ACESSO', 'CAMPO_MASCARADO', 'FERRAMENTA_FORA_DO_PERFIL')
      ORDER BY agente_id
      INTO TABLE @DATA(lt_barr).
    LOOP AT lt_barr INTO DATA(ls_barr) GROUP BY ls_barr-agente_id INTO DATA(lv_ag).
      DATA(lv_n) = 0.
      DATA(lv_tabs) = ``.
      LOOP AT GROUP lv_ag INTO DATA(ls_m).
        CHECK ls_m-dia = sy-datum OR ls_m-hora >= sy-uzeit.
        CHECK zcl_aig_gr_porque=>sensivel( ls_m-alvo ) IS NOT INITIAL.  " a categoria sensivel (RH, pagamento, credencial...)
        lv_n = lv_n + 1.
        IF find( val = lv_tabs sub = condense( CONV string( ls_m-alvo ) ) ) < 0.
          lv_tabs = lv_tabs && COND string( WHEN lv_tabs IS NOT INITIAL THEN `, ` ) && condense( CONV string( ls_m-alvo ) ).
        ENDIF.
      ENDLOOP.
      DATA(lv_suj) = condense( CONV string( lv_ag ) ).
      IF lv_n >= c_min_sensivel AND NOT line_exists( rt[ tipo = `AGENTE` sujeito = lv_suj ] ).
        APPEND VALUE #( tipo = `AGENTE` sujeito = lv_suj atual = lv_n
                        motivo = |Tentou ler tabela sensível { lv_n } vezes nas últimas 24 horas ({ lv_tabs }), e a porta barrou| ) TO rt.
      ENDIF.
    ENDLOOP.
    CLEAR lt_uso.
    SELECT usuario AS sujeito, dia, hora, COUNT(*) AS qtd FROM zaig_rx_achado
      WHERE dia >= @lv_de
      GROUP BY usuario, dia, hora
      INTO CORRESPONDING FIELDS OF TABLE @lt_uso.
    avaliar( EXPORTING iv_tipo = `USUARIO` it_uso = lt_uso iv_min = c_min_user CHANGING ct = rt ).
    IF iv_investigar = abap_false.
      RETURN.
    ENDIF.
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<ls>).
      DATA(lv_motivo) = COND string( WHEN <ls>-motivo IS NOT INITIAL THEN <ls>-motivo
        ELSE |Uso acima do normal: { <ls>-atual } nas últimas 24 horas, contra a média de { <ls>-media DECIMALS = 1 } por dia nos 14 dias anteriores| ).
      <ls>-novo = zcl_aig_ag_motor=>pedir( iv_agente_id = 'INVESTIGADOR' iv_objeto_tipo = 'SUJEITO'
                                           iv_objeto_id = CONV #( |{ <ls>-tipo }:{ <ls>-sujeito }@{ sy-datum }| )
                                           iv_motivo = CONV #( lv_motivo ) iv_origem = 'ANOMALIA' iv_repetir = abap_false ).
      COMMIT WORK.
      IF <ls>-novo = abap_true.
        zcl_aig_inv_tema=>investigar( iv_sujeito_tipo = <ls>-tipo iv_sujeito = <ls>-sujeito iv_alerta = lv_motivo ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD avaliar.
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    DATA(lv_base_ate) = CONV d( sy-datum - 2 ).
    TYPES: BEGIN OF ty_soma,
             sujeito TYPE string,
             atual   TYPE i,
             base    TYPE i,
           END OF ty_soma.
    DATA lt_soma TYPE STANDARD TABLE OF ty_soma WITH EMPTY KEY.
    LOOP AT it_uso INTO DATA(ls_u).
      READ TABLE lt_soma ASSIGNING FIELD-SYMBOL(<ls_s>) WITH KEY sujeito = ls_u-sujeito.
      IF sy-subrc <> 0.
        APPEND VALUE #( sujeito = ls_u-sujeito ) TO lt_soma ASSIGNING <ls_s>.
      ENDIF.
      IF ls_u-dia = sy-datum OR ( ls_u-dia = lv_ontem AND ls_u-hora >= sy-uzeit ).
        <ls_s>-atual = <ls_s>-atual + ls_u-qtd.
      ELSEIF ls_u-dia <= lv_base_ate.
        <ls_s>-base = <ls_s>-base + ls_u-qtd.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_soma INTO DATA(ls_s).
      DATA(lv_media) = ls_s-base / CONV decfloat16( c_dias_base ).
      IF ls_s-atual >= iv_min AND ls_s-atual > c_fator * lv_media.
        APPEND VALUE #( tipo = iv_tipo sujeito = condense( ls_s-sujeito ) atual = ls_s-atual media = lv_media ) TO ct.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD agendar.
    SELECT SINGLE jobcount FROM tbtco WHERE jobname = @c_job AND status IN ('S','P','Z','R') INTO @DATA(lv_tem).
    IF sy-subrc = 0.
      rv = |Job { c_job }: já agendado ({ lv_tem })|.
      RETURN.
    ENDIF.
    DATA lv_num TYPE btcjobcnt.
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING jobname = c_job
      IMPORTING jobcount = lv_num
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      rv = |Job { c_job }: JOB_OPEN falhou|.
      RETURN.
    ENDIF.
    SUBMIT zaig_inv_anomalia VIA JOB c_job NUMBER lv_num AND RETURN.
    DATA(lv_ini) = CONV t( sy-uzeit + 60 ).
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_num jobname = c_job
                sdlstrtdt = sy-datum sdlstrttm = lv_ini prdhours = 1
      EXCEPTIONS OTHERS = 1.
    rv = COND #( WHEN sy-subrc = 0 THEN |Job { c_job } { lv_num }: de hora em hora, a partir de { lv_ini TIME = ISO }|
                 ELSE |Job { c_job }: JOB_CLOSE falhou| ).
  ENDMETHOD.
ENDCLASS.


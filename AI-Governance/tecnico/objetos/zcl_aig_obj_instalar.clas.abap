CLASS zcl_aig_obj_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, A025): a instalacao dos oito objetos.
* 1. O log de alteracao de tabela ligado (DD09L-PROTOKOLL) na ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO
*    (CA12, a decisao da integridade da evidencia), e o parametro rec/client lido (ligar o parametro e do Basis).
* 2. O job ZAIG_LIMPEZA, todo dia as 02:00 (CA06).
* Roda de novo sem efeito colateral: o que ja esta feito fica.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS log_de_tabela
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
    CLASS-METHODS parametro
      IMPORTING iv_nome     TYPE clike
      RETURNING VALUE(rv)   TYPE string.
    CLASS-METHODS agendar
      IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.



CLASS zcl_aig_obj_instalar IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    log_de_tabela( out ).
    out->write( |rec/client = "{ parametro( 'rec/client' ) }" (vazio ou OFF: o log de tabela nao grava; ligar e do Basis)| ).
    agendar( out ).
  ENDMETHOD.

  METHOD parametro.
    DATA lv_nome TYPE c LENGTH 60.
    DATA lv_valor TYPE c LENGTH 255.
    lv_nome = iv_nome.
    CALL 'C_SAPGPARAM' ID 'NAME' FIELD lv_nome ID 'VALUE' FIELD lv_valor.
    rv = condense( lv_valor ).
  ENDMETHOD.

  METHOD log_de_tabela.
    DATA lt_tab TYPE STANDARD TABLE OF tabname WITH EMPTY KEY.
    lt_tab = VALUE #( ( 'ZAIG_EVID' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_CH_FATO' ) ( 'ZAIG_CH_ACHADO' ) ).
    LOOP AT lt_tab INTO DATA(lv_tab).
      DATA ls_dd09 TYPE dd09v.
      CLEAR ls_dd09.
      CALL FUNCTION 'DDIF_TABT_GET'
        EXPORTING name = lv_tab state = 'A'
        IMPORTING dd09v_wa = ls_dd09
        EXCEPTIONS OTHERS = 1.
      IF sy-subrc <> 0 OR ls_dd09-tabname IS INITIAL.
        io_out->write( |{ lv_tab }: as configuracoes tecnicas nao foram lidas| ).
        CONTINUE.
      ENDIF.
      IF ls_dd09-protokoll = abap_true.
        io_out->write( |{ lv_tab }: o log de tabela ja estava ligado| ).
        CONTINUE.
      ENDIF.
      ls_dd09-protokoll = abap_true.
      CALL FUNCTION 'DDIF_TABT_PUT'
        EXPORTING name = lv_tab dd09v_wa = ls_dd09
        EXCEPTIONS OTHERS = 1.
      IF sy-subrc <> 0.
        io_out->write( |{ lv_tab }: a gravacao das configuracoes tecnicas falhou ({ sy-subrc })| ).
        CONTINUE.
      ENDIF.
      DATA lv_rc TYPE sysubrc.
      CALL FUNCTION 'DDIF_TABL_ACTIVATE'
        EXPORTING name = lv_tab auth_chk = abap_false
        IMPORTING rc = lv_rc
        EXCEPTIONS OTHERS = 1.
      io_out->write( |{ lv_tab }: o log de tabela ligado (ativacao rc { lv_rc }, subrc { sy-subrc })| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD agendar.
    SELECT SINGLE jobname FROM tbtco WHERE jobname = 'ZAIG_LIMPEZA' AND status IN ('S','P','Z')
      INTO @DATA(lv_ja).
    IF sy-subrc = 0.
      io_out->write( `O job ZAIG_LIMPEZA ja esta agendado.` ).
      RETURN.
    ENDIF.
    DATA lv_count TYPE btcjobcnt.
    DATA lv_job TYPE btcjob VALUE 'ZAIG_LIMPEZA'.
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING jobname = lv_job
      IMPORTING jobcount = lv_count
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      io_out->write( `JOB_OPEN falhou.` ).
      RETURN.
    ENDIF.
    SUBMIT zaig_limpeza VIA JOB lv_job NUMBER lv_count AND RETURN.
    DATA(lv_dia) = CONV d( sy-datum + 1 ).
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_count jobname = lv_job sdlstrtdt = lv_dia sdlstrttm = '020000' prddays = 1
      EXCEPTIONS OTHERS = 1.
    io_out->write( |O job ZAIG_LIMPEZA agendado todo dia as 02:00, a partir de { lv_dia DATE = ISO } (JOB_CLOSE subrc { sy-subrc }, numero { lv_count })| ).
  ENDMETHOD.

ENDCLASS.

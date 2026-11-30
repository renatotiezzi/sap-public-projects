CLASS zcl_aig_obj_logtab DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, CA12): o log de alteracao de tabela do SAP ligado
* (DD09L-PROTOKOLL, "registrar mudancas de dados") na ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO, e o
* parametro rec/client lido. Ligar o parametro e do Basis (configuracao do sistema), nunca deste produto.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS parametro
      IMPORTING iv_nome   TYPE clike
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.



CLASS zcl_aig_obj_logtab IMPLEMENTATION.

  METHOD parametro.
    DATA lv_valor TYPE string.
    TRY.
        CALL METHOD ('CL_SPFL_PROFILE_PARAMETER')=>('GET_VALUE')
          EXPORTING name = iv_nome
          IMPORTING value = lv_valor.
        rv = lv_valor.
      CATCH cx_root INTO DATA(lx).
        rv = |(nao lido: { lx->get_text( ) })|.
    ENDTRY.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    out->write( |rec/client = "{ parametro( 'rec/client' ) }"| ).
    DATA lt_tab TYPE STANDARD TABLE OF ddobjname WITH EMPTY KEY.
    lt_tab = VALUE #( ( 'ZAIG_EVID' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_CH_FATO' ) ( 'ZAIG_CH_ACHADO' ) ).
    LOOP AT lt_tab INTO DATA(lv_tab).
      DATA ls_dd09 TYPE dd09l.
      CLEAR ls_dd09.
      CALL FUNCTION 'DDIF_TABT_GET'
        EXPORTING name = lv_tab state = 'A'
        IMPORTING dd09l_wa = ls_dd09
        EXCEPTIONS OTHERS = 1.
      IF sy-subrc <> 0 OR ls_dd09-tabname IS INITIAL.
        out->write( |{ lv_tab }: as configuracoes tecnicas nao foram lidas ({ sy-subrc })| ).
        CONTINUE.
      ENDIF.
      IF ls_dd09-protokoll = abap_true.
        out->write( |{ lv_tab }: o log de tabela ja estava ligado| ).
        CONTINUE.
      ENDIF.
      ls_dd09-protokoll = abap_true.
      CALL FUNCTION 'DDIF_TABT_PUT'
        EXPORTING name = lv_tab dd09l_wa = ls_dd09
        EXCEPTIONS OTHERS = 1.
      IF sy-subrc <> 0.
        out->write( |{ lv_tab }: a gravacao das configuracoes tecnicas falhou ({ sy-subrc })| ).
        CONTINUE.
      ENDIF.
      DATA lv_rc TYPE sysubrc.
      CALL FUNCTION 'DDIF_TABL_ACTIVATE'
        EXPORTING name = lv_tab auth_chk = abap_false
        IMPORTING rc = lv_rc
        EXCEPTIONS OTHERS = 1.
      out->write( |{ lv_tab }: o log de tabela ligado (ativacao rc { lv_rc }, subrc { sy-subrc })| ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

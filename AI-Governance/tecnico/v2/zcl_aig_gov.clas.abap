"! A autorizacao propria do AI Governance: o objeto ZAIG_GOV, campo ZAIG_ACAO
CLASS zcl_aig_gov DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (P1): quem pode o que nas telas do produto. VER ver as telas e os numeros; CASO
* analisar e decidir caso; PEND criar e tratar pendencia; CONF configurar regras, IAs e modelos. Os papeis
* modelo sao ZAIG_GOV_OLHA (VER), ZAIG_GOV_INVESTIGA (VER, CASO, PEND) e ZAIG_GOV_CONFIGURA (VER, CONF).
* Transicao: enquanto o usuario nao recebe um desses papeis, vale o S_ADMI_FCD de antes (AUDA para CONF e
* PEND, que ja pediam AUDA; AUDD para VER e CASO). Quando todos tiverem o papel, o S_ADMI_FCD sai daqui.
  PUBLIC SECTION.
    CONSTANTS c_ver  TYPE c LENGTH 4 VALUE 'VER'.
    CONSTANTS c_caso TYPE c LENGTH 4 VALUE 'CASO'.
    CONSTANTS c_pend TYPE c LENGTH 4 VALUE 'PEND'.
    CONSTANTS c_conf TYPE c LENGTH 4 VALUE 'CONF'.
    "! O usuario pode a acao (VER, CASO, PEND ou CONF)?
    CLASS-METHODS pode
      IMPORTING iv_acao   TYPE clike
      RETURNING VALUE(rv) TYPE abap_bool.
    "! A mensagem do 403, a mesma em todas as rotas
    CLASS-METHODS sem
      IMPORTING iv_acao   TYPE clike
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_gov IMPLEMENTATION.
  METHOD pode.
    DATA(lv_acao) = CONV zaig_acao( to_upper( iv_acao ) ).
    AUTHORITY-CHECK OBJECT 'ZAIG_GOV' ID 'ZAIG_ACAO' FIELD lv_acao.
    IF sy-subrc = 0.
      rv = abap_true.
      RETURN.
    ENDIF.
    " A transicao: a regra de antes do P1
    DATA lv_fcd TYPE c LENGTH 4.
    lv_fcd = COND #( WHEN lv_acao = c_conf OR lv_acao = c_pend THEN 'AUDA' ELSE 'AUDD' ).
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD lv_fcd.
    rv = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD sem.
    " O texto no idioma da sessao (item 7): GOV_VER, GOV_CASO, GOV_PEND ou GOV_CONF na ZCL_AIG_TXT
    DATA(lv_acao) = to_upper( iv_acao ).
    rv = zcl_aig_txt=>t( SWITCH string( lv_acao WHEN c_conf THEN `GOV_CONF` WHEN c_caso THEN `GOV_CASO`
                                                WHEN c_pend THEN `GOV_PEND` ELSE `GOV_VER` ) ).
  ENDMETHOD.
ENDCLASS.

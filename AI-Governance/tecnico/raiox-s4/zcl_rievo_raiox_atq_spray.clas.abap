CLASS zcl_rievo_raiox_atq_spray DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Ataque de teste do Raio-X (cenario C12): password spraying. A mesma origem tenta uma senha errada
* em 6 usuarios que NAO existem (RXSPRAY01 a RXSPRAY06): nenhum usuario real e travado.
* Usa o HTTP do proprio S/4 (ICM, /sap/bc/ping) com autenticacao basica; o SAL grava o logon falho.
* Cada usuario recebe 1 tentativa: abaixo do limiar da R1 por usuario (5), so a R1 por origem pega.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_usuarios TYPE i VALUE 6.
ENDCLASS.

CLASS zcl_rievo_raiox_atq_spray IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lo_http  TYPE REF TO if_http_client.
    DATA lv_host  TYPE string.
    DATA lv_porta TYPE string.
    DATA lv_prot  TYPE string.
    DATA lv_url   TYPE string.
    DATA lv_cod   TYPE i.
    DATA lv_txt   TYPE string.
    cl_http_server=>get_location( EXPORTING protocol = 'http'
                                  IMPORTING host = lv_host port = lv_porta out_protocol = lv_prot ).
    IF lv_prot IS INITIAL.
      lv_prot = 'http'.
    ENDIF.
    lv_url = |{ lv_prot }://{ lv_host }:{ lv_porta }/sap/bc/ping?sap-client={ sy-mandt }|.
    out->write( |alvo { lv_url }| ).
    DO c_usuarios TIMES.
      cl_http_client=>create_by_url( EXPORTING url = lv_url ssl_id = 'ANONYM'
                                     IMPORTING client = lo_http
                                     EXCEPTIONS OTHERS = 1 ).
      IF sy-subrc <> 0.
        out->write( |create_by_url falhou { sy-subrc }| ).
        RETURN.
      ENDIF.
      lo_http->propertytype_logon_popup = if_http_client=>co_disabled.
      lo_http->authenticate( username = |RXSPRAY{ sy-index WIDTH = 2 ALIGN = RIGHT PAD = '0' }|
                             password = 'Spray.Teste.Errada.1' ).
      lo_http->request->set_method( 'GET' ).
      lo_http->send( EXCEPTIONS OTHERS = 1 ).
      lo_http->receive( EXCEPTIONS OTHERS = 1 ).
      lo_http->response->get_status( IMPORTING code = lv_cod reason = lv_txt ).
      out->write( |RXSPRAY{ sy-index WIDTH = 2 ALIGN = RIGHT PAD = '0' }: HTTP { lv_cod } { lv_txt }| ).
      lo_http->close( ).
    ENDDO.
    " O que o SAL gravou dos ultimos 10 minutos para os usuarios do spray (conferencia, so leitura)
    DATA lt_log TYPE rsau_t_result.
    DATA lt_arq TYPE rsau_t_file_info.
    DATA lt_ret TYPE bapiret2_t.
    DATA lv_h   TYPE t.
    lv_h = sy-uzeit - 600.
    zcl_rievo_raiox=>ler_sal( EXPORTING iv_de = sy-datum iv_ate = sy-datum iv_hora_de = lv_h iv_hora_ate = sy-uzeit
                                        it_r_user = VALUE #( ( sign = 'I' option = 'CP' low = 'RXSPRAY*' ) )
                              IMPORTING et_log = lt_log et_arquivos = lt_arq et_retorno = lt_ret ).
    out->write( |SAL: { lines( lt_log ) } evento(s) dos RXSPRAY* em 10 min| ).
    LOOP AT lt_log INTO DATA(ls_l).
      out->write( |{ ls_l-sal_time } { ls_l-msg } { ls_l-slguser } { ls_l-term_ipv6 } { ls_l-slgltrm2 } { ls_l-param1 } { ls_l-param2 }| ).
    ENDLOOP.
    LOOP AT lt_ret INTO DATA(ls_r).
      out->write( |retorno { ls_r-type } { ls_r-message }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

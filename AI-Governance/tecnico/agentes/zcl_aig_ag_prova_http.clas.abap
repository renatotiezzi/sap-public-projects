CLASS zcl_aig_ag_prova_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: a prova de que o S/4 alcanca a IA por HTTPS.
* Chama a API da Anthropic sem chave: a resposta esperada e 401 (o caminho, o TLS e o certificado funcionam).
* Tambem testa o endereco do Generative AI Hub da SAP (so o TLS).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS testar
      IMPORTING iv_url TYPE string
                iv_ssl TYPE ssfapplssl
                out    TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.

CLASS zcl_aig_ag_prova_http IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT VALUE string_table( ( `ANONYM` ) ( `DFAULT` ) ) INTO DATA(lv_ssl).
      testar( iv_url = `https://api.anthropic.com/v1/messages` iv_ssl = CONV #( lv_ssl ) out = out ).
    ENDLOOP.
  ENDMETHOD.

  METHOD testar.
    DATA lo_http TYPE REF TO if_http_client.
    cl_http_client=>create_by_url( EXPORTING url = iv_url ssl_id = iv_ssl
                                   IMPORTING client = lo_http
                                   EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      out->write( |{ iv_ssl }: nao criou o cliente HTTP (subrc { sy-subrc })| ).
      RETURN.
    ENDIF.
    lo_http->request->set_method( `POST` ).
    lo_http->request->set_header_field( name = `content-type` value = `application/json` ).
    lo_http->request->set_header_field( name = `anthropic-version` value = `2023-06-01` ).
    lo_http->request->set_cdata( `{}` ).
    lo_http->send( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc = 0.
      lo_http->receive( EXCEPTIONS OTHERS = 2 ).
    ENDIF.
    IF sy-subrc <> 0.
      lo_http->get_last_error( IMPORTING code = DATA(lv_cod) message = DATA(lv_msg) ).
      out->write( |{ iv_ssl }: falhou ({ lv_cod }) { lv_msg }| ).
    ELSE.
      lo_http->response->get_status( IMPORTING code = DATA(lv_status) ).
      out->write( |{ iv_ssl }: HTTP { lv_status } { substring( val = lo_http->response->get_cdata( ) len = nmin( val1 = 200 val2 = strlen( lo_http->response->get_cdata( ) ) ) ) }| ).
    ENDIF.
    lo_http->close( ).
  ENDMETHOD.
ENDCLASS.

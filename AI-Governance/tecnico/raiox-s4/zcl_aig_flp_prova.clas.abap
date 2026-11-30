CLASS zcl_aig_flp_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 23/11/2026: a prova do tile. Pergunta ao launchpad (o servico start_up), como o usuario
* que roda a classe, se ele resolve o atalho (intent) de cada app do produto. So le.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS perguntar
      IMPORTING io_out    TYPE REF TO if_oo_adt_classrun_out
                iv_objeto TYPE string
                iv_acao   TYPE string.
ENDCLASS.

CLASS zcl_aig_flp_prova IMPLEMENTATION.
  METHOD perguntar.
    DATA lo_http TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    cl_http_client=>create_internal( IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      io_out->write( |{ iv_objeto }-{ iv_acao }: nao criou o cliente HTTP| ).
      RETURN.
    ENDIF.
    cl_http_utility=>set_request_uri( request = lo_http->request
      uri = |/sap/bc/ui2/start_up?so={ iv_objeto }&action={ iv_acao }&systemAliasesFormat=object&formFactor=desktop&shellType=FLP&depth=0| ).
    lo_http->request->set_method( 'GET' ).
    lo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    lo_http->send( EXCEPTIONS OTHERS = 1 ).
    lo_http->receive( EXCEPTIONS OTHERS = 1 ).
    lo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_corpo) = lo_http->response->get_cdata( ).
    lo_http->close( ).
    DATA(lv_pos) = find( val = lv_corpo sub = `"targetMappings"` ).
    DATA(lv_tm) = COND string( WHEN lv_pos < 0 THEN substring( val = lv_corpo len = nmin( val1 = 600 val2 = strlen( lv_corpo ) ) )
                               ELSE substring( val = lv_corpo off = lv_pos len = nmin( val1 = 700 val2 = strlen( lv_corpo ) - lv_pos ) ) ).
    io_out->write( |{ iv_objeto }-{ iv_acao }: HTTP { lv_code }, { strlen( lv_corpo ) } letras; resolve: { COND string( WHEN lv_corpo CS |{ iv_objeto }-{ iv_acao }| THEN `SIM` ELSE `NAO` ) }| ).
    io_out->write( lv_tm ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    perguntar( io_out = out iv_objeto = `RievoRaioX` iv_acao = `analyze` ).
    perguntar( io_out = out iv_objeto = `AigCentralAgentes` iv_acao = `manage` ).
  ENDMETHOD.
ENDCLASS.

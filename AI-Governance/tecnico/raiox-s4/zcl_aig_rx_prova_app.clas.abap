CLASS zcl_aig_rx_prova_app DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Raio-X (AI Governance), 23/11/2026: chama o servico OData V4 do app de dentro do SAP (sem senha, pelo ICF)
* e mostra o que cada entidade devolve: os casos, os achados aceitos, as excecoes e o $metadata.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_base TYPE string VALUE '/sap/opu/odata4/sap/zui_aig_monitor_o4/srvd/sap/zui_aig_monitor/0001/'.
    METHODS pedir IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out iv_o_que TYPE string iv_caminho TYPE string iv_mostrar TYPE i DEFAULT 300.
ENDCLASS.

CLASS zcl_aig_rx_prova_app IMPLEMENTATION.
  METHOD pedir.
    DATA lo_http TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    DATA lv_t0 TYPE timestampl.
    DATA lv_t1 TYPE timestampl.
    cl_http_client=>create_internal( IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      io_out->write( |{ iv_o_que }: nao criou o cliente HTTP| ).
      RETURN.
    ENDIF.
    cl_http_utility=>set_request_uri( request = lo_http->request uri = c_base && iv_caminho ).
    lo_http->request->set_method( 'GET' ).
    lo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    GET TIME STAMP FIELD lv_t0.
    lo_http->send( EXCEPTIONS OTHERS = 1 ).
    lo_http->receive( EXCEPTIONS OTHERS = 1 ).
    GET TIME STAMP FIELD lv_t1.
    lo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_corpo) = lo_http->response->get_cdata( ).
    lo_http->close( ).
    DATA(lv_ms) = cl_abap_tstmp=>subtract( tstmp1 = lv_t1 tstmp2 = lv_t0 ) * 1000.
    io_out->write( |{ iv_o_que }: HTTP { lv_code }, { lv_ms DECIMALS = 0 } ms, { strlen( lv_corpo ) } letras| ).
    IF iv_mostrar > 0.
      io_out->write( substring( val = lv_corpo len = nmin( val1 = iv_mostrar val2 = strlen( lv_corpo ) ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    pedir( io_out = out iv_o_que = `metadata` iv_caminho = `$metadata` iv_mostrar = 0 ).
    pedir( io_out = out iv_o_que = `casos` iv_caminho = `Casos?$top=2&$count=true&$orderby=Dia%20desc,Risco%20desc&$select=Dia,TipoUsuario,Gravidade,Regras,Linhas,Vezes` iv_mostrar = 420 ).
    pedir( io_out = out iv_o_que = `achados aceitos` iv_caminho = `Achados?$top=1&$count=true&$filter=Situacao%20eq%20'Aceito'&$select=Regra,Situacao,Quantidade` iv_mostrar = 260 ).
    pedir( io_out = out iv_o_que = `excecoes` iv_caminho = `Excecoes?$count=true&$select=Regra,Usuario,ValidoAte,Situacao&$filter=IsActiveEntity%20eq%20true` iv_mostrar = 600 ).
  ENDMETHOD.
ENDCLASS.


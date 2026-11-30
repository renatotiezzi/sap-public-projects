CLASS zcl_aig_mon_flp DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP (AI Governance), 25/11/2026: o atalho do Monitor no catalogo "Governanca de IA" (ZAIG_GOVERNANCA)
* aponta para o app novo ZAIG_MONITOR (componente aig.monitor), no lugar do app do primeiro Raio-X.
* Os dois atalhos (AigMonitor-analyze e o antigo RievoRaioX-analyze, que fica para os links salvos) abrem o app novo.
* Depois recalcula o indice UI5 dos apps do produto e invalida os caches do launchpad. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_servico  TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    CONSTANTS c_catalogo TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA'.
    CONSTANTS c_cat_url  TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE%3AZAIG_GOVERNANCA'.
ENDCLASS.

CLASS zcl_aig_mon_flp IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lo_http TYPE REF TO if_http_client.
    DATA lv_code TYPE i.
    cl_http_client=>create_internal( IMPORTING client = lo_http ).
    lo_http->propertytype_accept_cookie = if_http_client=>co_enabled.
    cl_http_utility=>set_request_uri( request = lo_http->request uri = c_servico ).
    lo_http->request->set_method( 'GET' ).
    lo_http->request->set_header_field( name = 'x-csrf-token' value = 'Fetch' ).
    lo_http->send( ).
    lo_http->receive( ).
    DATA(lv_token) = lo_http->response->get_header_field( 'x-csrf-token' ).

    SELECT domainid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @c_catalogo AND basechipid = 'X-SAP-UI2-CHIP:/UI2/ACTION'
           INTO TABLE @DATA(lt_chips).
    LOOP AT lt_chips INTO DATA(ls_chip).
      DATA(lv_novo) = CONV string( ls_chip-configuration ).
      REPLACE ALL OCCURRENCES OF `/sap/bc/ui5_ui5/sap/zrievo_raioxa` IN lv_novo WITH `/sap/bc/ui5_ui5/sap/zaig_monitor`.
      REPLACE ALL OCCURRENCES OF `rievo.raiox.analise` IN lv_novo WITH `aig.monitor`.
      IF lv_novo = ls_chip-configuration.
        CONTINUE.
      ENDIF.
      lo_http->refresh_request( ).
      cl_http_utility=>set_request_uri( request = lo_http->request
        uri = c_servico && `PageChipInstances(pageId='` && c_cat_url && `',instanceId='` && ls_chip-domainid && `')` ).
      lo_http->request->set_method( 'POST' ).
      lo_http->request->set_header_field( name = 'X-HTTP-Method' value = 'MERGE' ).
      lo_http->request->set_header_field( name = 'x-csrf-token' value = lv_token ).
      lo_http->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
      lo_http->request->set_cdata( `{"configuration":"` && escape( val = lv_novo format = cl_abap_format=>e_json_string ) && `"}` ).
      lo_http->send( ).
      lo_http->receive( ).
      lo_http->response->get_status( IMPORTING code = lv_code ).
      out->write( |Atalho { ls_chip-domainid }: aponta para o ZAIG_MONITOR (HTTP { lv_code })| ).
    ENDLOOP.
    lo_http->close( ).

    LOOP AT VALUE string_table( ( `ZAIG_MONITOR` ) ( `ZAIG_VISAO` ) ( `ZAIG_INVEST` ) ( `ZAIG_GUARDRAILS` ) ) INTO DATA(lv_app).
      SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = lv_app AND RETURN.
      out->write( |{ lv_app }: indice UI5 recalculado| ).
    ENDLOOP.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

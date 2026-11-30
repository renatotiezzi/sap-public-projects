CLASS zcl_aig_inv_flp DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: o tile "Investigacoes" (app ZAIG_INVEST, #AigInvestigacao-display) no catalogo
* do produto, e o indice UI5 do app recalculado. Mesma API e metodos da ZCL_AIG_FLP_INSTALAR (copiados para
* nao mexer na classe do catalogo, que e de outra frente). Pode rodar de novo: so grava o que falta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_catalogo     TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZRIEVO_RAIOX'.
    CONSTANTS c_catalogo_url TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE%3AZRIEVO_RAIOX'.
  PRIVATE SECTION.
    CONSTANTS c_servico TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    DATA mo_http  TYPE REF TO if_http_client.
    DATA mv_token TYPE string.
    DATA mo_out   TYPE REF TO if_oo_adt_classrun_out.
    METHODS abrir
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS gravar
      IMPORTING iv_metodo  TYPE string
                iv_caminho TYPE string
                iv_corpo   TYPE string
                iv_o_que   TYPE string.
    METHODS chip_novo
      IMPORTING iv_chip   TYPE string
                iv_config TYPE string
                iv_o_que  TYPE string.
    METHODS indice.
ENDCLASS.

CLASS zcl_aig_inv_flp IMPLEMENTATION.
  METHOD abrir.
    DATA lv_code TYPE i.
    cl_http_client=>create_internal( IMPORTING client = mo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      mo_out->write( `Nao criou o cliente HTTP.` ).
      RETURN.
    ENDIF.
    mo_http->propertytype_accept_cookie = if_http_client=>co_enabled.
    cl_http_utility=>set_request_uri( request = mo_http->request uri = c_servico ).
    mo_http->request->set_method( 'GET' ).
    mo_http->request->set_header_field( name = 'x-csrf-token' value = 'Fetch' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mo_http->response->get_status( IMPORTING code = lv_code ).
    mv_token = mo_http->response->get_header_field( 'x-csrf-token' ).
    mo_out->write( |API do launchpad: HTTP { lv_code }, token { COND string( WHEN mv_token IS INITIAL THEN `nao veio` ELSE `ok` ) }| ).
    rv_ok = xsdbool( mv_token IS NOT INITIAL ).
  ENDMETHOD.

  METHOD gravar.
    DATA lv_code TYPE i.
    mo_http->refresh_request( ).
    cl_http_utility=>set_request_uri( request = mo_http->request uri = c_servico && iv_caminho ).
    mo_http->request->set_method( 'POST' ).
    IF iv_metodo <> 'POST'.
      mo_http->request->set_header_field( name = 'X-HTTP-Method' value = iv_metodo ).
    ENDIF.
    mo_http->request->set_header_field( name = 'x-csrf-token' value = mv_token ).
    mo_http->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->request->set_cdata( iv_corpo ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_resp) = mo_http->response->get_cdata( ).
    IF lv_code >= 300.
      mo_out->write( |{ iv_o_que }: HTTP { lv_code } - { substring( val = lv_resp len = nmin( val1 = 400 val2 = strlen( lv_resp ) ) ) }| ).
    ELSE.
      mo_out->write( |{ iv_o_que }: gravado (HTTP { lv_code })| ).
    ENDIF.
  ENDMETHOD.

  METHOD chip_novo.
    DATA(lv_cfg) = `{"tileConfiguration":"` && escape( val = iv_config format = cl_abap_format=>e_json_string ) && `"}`.
    gravar( iv_metodo = `POST` iv_caminho = `PageChipInstances` iv_o_que = iv_o_que
            iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"","chipId":"` && iv_chip && `","title":"","configuration":"`
                       && escape( val = lv_cfg format = cl_abap_format=>e_json_string ) && `","layoutData":""}` ).
  ENDMETHOD.

  METHOD indice.
    SELECT sem_obj, sem_act, app_type, ui5_component_id FROM /ui2/pb_c_tmm
           WHERE parentid = @c_catalogo INTO TABLE @DATA(lt_tm).
    mo_out->write( |O indice dos atalhos do catalogo: { lines( lt_tm ) } linha(s)| ).
    LOOP AT lt_tm INTO DATA(ls_tm).
      mo_out->write( |  { COND string( WHEN ls_tm-sem_obj IS INITIAL THEN `(sem intent: o launchpad descarta)` ELSE |{ ls_tm-sem_obj }-{ ls_tm-sem_act }| ) } { ls_tm-app_type } { ls_tm-ui5_component_id }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    SELECT SINGLE @abap_true FROM /ui2/pb_c_chipm
      WHERE parentid = @c_catalogo AND configuration LIKE '%AigInvestigacao%' INTO @DATA(lv_tem).
    IF lv_tem = abap_true.
      out->write( `Investigacoes: ja esta no catalogo` ).
    ELSEIF abrir( ) = abap_true.
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/ACTION` iv_o_que = `atalho das Investigacoes`
        iv_config = `{"semantic_object":"AigInvestigacao","semantic_action":"display","display_title_text":"Investigações",`
                 && `"url":"/sap/bc/ui5_ui5/sap/zaig_invest","ui5_component":"aig.investigacao","navigation_provider":"SAPUI5",`
                 && `"navigation_provider_role":"","navigation_provider_instance":"","target_application_id":"","target_application_alias":"",`
                 && `"transaction":{"code":""},"web_dynpro":{"application":"","configuration":""},"target_system_alias":"","display_info_text":"",`
                 && `"form_factors":{"app_default":false,"manual":{"desktop":true,"tablet":true,"phone":true}},"mapping_signature":"*=*",`
                 && `"signature":{"parameters":{},"additional_parameters":"allowed"}}` ).
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER` iv_o_que = `tile das Investigacoes`
        iv_config = `{"display_icon_url":"sap-icon://detail-view","display_info_text":"","display_title_text":"Investigações",`
                 && `"display_subtitle_text":"O que cada IA e cada pessoa está construindo","navigation_use_semantic_object":true,"navigation_semantic_object":"AigInvestigacao",`
                 && `"navigation_semantic_action":"display","navigation_semantic_parameters":"","navigation_target_url":"#AigInvestigacao-display",`
                 && `"display_search_keywords":"AI Governance investigacao investigador agente dossie MCP"}` ).
      mo_http->close( ).
    ENDIF.
    indice( ).
    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_INVEST'
           AND RETURN.
    out->write( `ZAIG_INVEST: indice UI5 recalculado` ).
  ENDMETHOD.
ENDCLASS.

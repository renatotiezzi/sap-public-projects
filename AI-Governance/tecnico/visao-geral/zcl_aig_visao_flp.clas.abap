CLASS zcl_aig_visao_flp DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a Visao geral no launchpad.
* Poe o atalho (AigVisao-display) e o tile "Visao geral" no catalogo do produto, como a ZCL_AIG_FLP_INSTALAR
* (pela API /UI2/PAGE_BUILDER_CUST), e recalcula o indice UI5 do app ZAIG_VISAO.
* Pode rodar de novo: so grava o que falta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_catalogo TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZRIEVO_RAIOX'.
  PRIVATE SECTION.
    CONSTANTS c_servico TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    DATA mo_http  TYPE REF TO if_http_client.
    DATA mv_token TYPE string.
    DATA mo_out   TYPE REF TO if_oo_adt_classrun_out.
    METHODS abrir
      RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS chip_novo
      IMPORTING iv_chip   TYPE string
                iv_config TYPE string
                iv_o_que  TYPE string.
ENDCLASS.

CLASS zcl_aig_visao_flp IMPLEMENTATION.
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
    mo_out->write( |API do launchpad: HTTP { lv_code }| ).
    rv_ok = xsdbool( mv_token IS NOT INITIAL ).
  ENDMETHOD.

  METHOD chip_novo.
    DATA lv_code TYPE i.
    DATA(lv_cfg) = `{"tileConfiguration":"` && escape( val = iv_config format = cl_abap_format=>e_json_string ) && `"}`.
    DATA(lv_corpo) = `{"pageId":"` && c_catalogo && `","instanceId":"","chipId":"` && iv_chip && `","title":"","configuration":"`
                     && escape( val = lv_cfg format = cl_abap_format=>e_json_string ) && `","layoutData":""}`.
    mo_http->refresh_request( ).
    cl_http_utility=>set_request_uri( request = mo_http->request uri = c_servico && `PageChipInstances` ).
    mo_http->request->set_method( 'POST' ).
    mo_http->request->set_header_field( name = 'x-csrf-token' value = mv_token ).
    mo_http->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->request->set_cdata( lv_corpo ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_resp) = mo_http->response->get_cdata( ).
    mo_out->write( COND string( WHEN lv_code < 300 THEN |{ iv_o_que }: gravado (HTTP { lv_code })|
                                ELSE |{ iv_o_que }: HTTP { lv_code } - { substring( val = lv_resp len = nmin( val1 = 400 val2 = strlen( lv_resp ) ) ) }| ) ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    SELECT COUNT(*) FROM /ui2/pb_c_chipm
           WHERE parentid = @c_catalogo AND configuration LIKE '%AigVisao%' INTO @DATA(lv_tem).
    IF lv_tem >= 2.
      out->write( `Visao geral: atalho e tile ja estao no catalogo` ).
    ELSEIF abrir( ) = abap_true.
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/ACTION` iv_o_que = `atalho da Visao geral`
        iv_config = `{"semantic_object":"AigVisao","semantic_action":"display","display_title_text":"Visão geral",`
                 && `"url":"/sap/bc/ui5_ui5/sap/zaig_visao","ui5_component":"aig.visao","navigation_provider":"SAPUI5",`
                 && `"navigation_provider_role":"","navigation_provider_instance":"","target_application_id":"","target_application_alias":"",`
                 && `"transaction":{"code":""},"web_dynpro":{"application":"","configuration":""},"target_system_alias":"","display_info_text":"",`
                 && `"form_factors":{"app_default":false,"manual":{"desktop":true,"tablet":true,"phone":true}},"mapping_signature":"*=*",`
                 && `"signature":{"parameters":{},"additional_parameters":"allowed"}}` ).
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER` iv_o_que = `tile da Visao geral`
        iv_config = `{"display_icon_url":"sap-icon://business-objects-experience","display_info_text":"","display_title_text":"Visão geral",`
                 && `"display_subtitle_text":"A IA no SAP: quem está fora da política","navigation_use_semantic_object":true,"navigation_semantic_object":"AigVisao",`
                 && `"navigation_semantic_action":"display","navigation_semantic_parameters":"","navigation_target_url":"#AigVisao-display",`
                 && `"display_search_keywords":"AI Governance visao geral graficos politica IA MCP"}` ).
      mo_http->close( ).
    ENDIF.

    SELECT sem_obj, sem_act, ui5_component_id FROM /ui2/pb_c_tmm
           WHERE parentid = @c_catalogo AND sem_obj = 'AigVisao' INTO TABLE @DATA(lt_tm).
    out->write( |Indice dos atalhos: { lines( lt_tm ) } linha(s) do AigVisao| ).

    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_VISAO'
           EXPORTING LIST TO MEMORY AND RETURN.
    out->write( `ZAIG_VISAO: indice UI5 recalculado` ).
  ENDMETHOD.
ENDCLASS.

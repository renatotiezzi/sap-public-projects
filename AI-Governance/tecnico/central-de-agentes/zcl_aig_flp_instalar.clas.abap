CLASS zcl_aig_flp_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 23/11/2026: o catalogo do launchpad com os apps do produto.
* 24/11/2026: os tres apps (a decisao de 24/11): o Monitor MCP (o antigo Raio-X), a Central de Agentes e o Guardrails MCP.
* Usa a API de configuracao do launchpad (/UI2/PAGE_BUILDER_CUST), como o usuario que roda a classe.
* Pode rodar de novo: so grava o que falta ou o que esta errado.
* O que conserta: a configuracao do atalho do Raio-X trazia "client" dentro de web_dynpro. O launchpad
* nao aceita essa chave, grava o indice (/UI2/PB_C_TMM) sem o intent e descarta o atalho.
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

CLASS zcl_aig_flp_instalar IMPLEMENTATION.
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
    DATA lv_tem_central TYPE abap_bool.
    DATA lv_tem_guard   TYPE abap_bool.
    mo_out = out.
    out->write( `--- antes ---` ).
    indice( ).
    IF abrir( ) = abap_false.
      RETURN.
    ENDIF.

    " 1. Os chips que ja existem: tira a chave que o launchpad nao aceita e o nome antigo
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @c_catalogo INTO TABLE @DATA(lt_chips).
    LOOP AT lt_chips INTO DATA(ls_chip).
      DATA(lv_novo) = ls_chip-configuration.
      REPLACE ALL OCCURRENCES OF `,\"client\":\"\"` IN lv_novo WITH ``.
      REPLACE ALL OCCURRENCES OF `RIEVO Raio-X` IN lv_novo WITH `Raio-X`.
      REPLACE ALL OCCURRENCES OF `Raio-X RIEVO IA` IN lv_novo WITH `Raio-X AI Governance IA`.
      REPLACE ALL OCCURRENCES OF `display_title_text\":\"Raio-X\"` IN lv_novo WITH `display_title_text\":\"Monitor MCP\"`.
      REPLACE ALL OCCURRENCES OF `Quem acessou o SAP fora do comum` IN lv_novo WITH `O que cada IA e cada pessoa está fazendo no SAP`.
      IF ls_chip-configuration CS `AigGuardrails`.
        lv_tem_guard = abap_true.
      ENDIF.
      IF ls_chip-configuration CS `AigCentralAgentes`.
        lv_tem_central = abap_true.
      ENDIF.
      IF lv_novo = ls_chip-configuration.
        out->write( |chip { ls_chip-domainid } ({ ls_chip-basechipid }): ja esta certo| ).
        CONTINUE.
      ENDIF.
      gravar( iv_metodo = `MERGE`
              iv_caminho = `PageChipInstances(pageId='` && c_catalogo_url && `',instanceId='` && ls_chip-domainid && `')`
              iv_corpo = `{"configuration":"` && escape( val = lv_novo format = cl_abap_format=>e_json_string ) && `"}`
              iv_o_que = |chip { ls_chip-domainid } ({ ls_chip-basechipid })| ).
    ENDLOOP.

    " 2. A Central de Agentes: o atalho e o tile, se ainda nao estiverem no catalogo
    IF lv_tem_central = abap_false.
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/ACTION` iv_o_que = `atalho da Central de Agentes`
        iv_config = `{"semantic_object":"AigCentralAgentes","semantic_action":"manage","display_title_text":"Central de Agentes",`
                 && `"url":"/sap/bc/ui5_ui5/sap/zaig_central","ui5_component":"aig.central.agentes","navigation_provider":"SAPUI5",`
                 && `"navigation_provider_role":"","navigation_provider_instance":"","target_application_id":"","target_application_alias":"",`
                 && `"transaction":{"code":""},"web_dynpro":{"application":"","configuration":""},"target_system_alias":"","display_info_text":"",`
                 && `"form_factors":{"app_default":false,"manual":{"desktop":true,"tablet":true,"phone":true}},"mapping_signature":"*=*",`
                 && `"signature":{"parameters":{},"additional_parameters":"allowed"}}` ).
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER` iv_o_que = `tile da Central de Agentes`
        iv_config = `{"display_icon_url":"sap-icon://key-user-settings","display_info_text":"","display_title_text":"Central de Agentes",`
                 && `"display_subtitle_text":"O caminho da IA no SAP","navigation_use_semantic_object":true,"navigation_semantic_object":"AigCentralAgentes",`
                 && `"navigation_semantic_action":"manage","navigation_semantic_parameters":"","navigation_target_url":"#AigCentralAgentes-manage",`
                 && `"display_search_keywords":"AI Governance agentes MCP IA"}` ).
    ELSE.
      out->write( `Central de Agentes: ja esta no catalogo` ).
    ENDIF.

    " 2b. O Guardrails MCP: o atalho e o tile, se ainda nao estiverem no catalogo
    IF lv_tem_guard = abap_false.
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/ACTION` iv_o_que = `atalho do Guardrails MCP`
        iv_config = `{"semantic_object":"AigGuardrails","semantic_action":"manage","display_title_text":"Guardrails MCP",`
                 && `"url":"/sap/bc/ui5_ui5/sap/zaig_guardrails","ui5_component":"aig.guardrails","navigation_provider":"SAPUI5",`
                 && `"navigation_provider_role":"","navigation_provider_instance":"","target_application_id":"","target_application_alias":"",`
                 && `"transaction":{"code":""},"web_dynpro":{"application":"","configuration":""},"target_system_alias":"","display_info_text":"",`
                 && `"form_factors":{"app_default":false,"manual":{"desktop":true,"tablet":true,"phone":true}},"mapping_signature":"*=*",`
                 && `"signature":{"parameters":{},"additional_parameters":"allowed"}}` ).
      chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER` iv_o_que = `tile do Guardrails MCP`
        iv_config = `{"display_icon_url":"sap-icon://shield","display_info_text":"","display_title_text":"Guardrails MCP",`
                 && `"display_subtitle_text":"O que cada IA pode e não pode","navigation_use_semantic_object":true,"navigation_semantic_object":"AigGuardrails",`
                 && `"navigation_semantic_action":"manage","navigation_semantic_parameters":"","navigation_target_url":"#AigGuardrails-manage",`
                 && `"display_search_keywords":"AI Governance guardrails regras perfis MCP"}` ).
    ELSE.
      out->write( `Guardrails MCP: ja esta no catalogo` ).
    ENDIF.

    " 3. O nome do catalogo
    gravar( iv_metodo = `MERGE` iv_caminho = `Pages('` && c_catalogo_url && `')`
            iv_corpo = `{"title":"AI Governance"}` iv_o_que = `nome do catalogo` ).
    mo_http->close( ).

    out->write( `--- depois ---` ).
    indice( ).
  ENDMETHOD.
ENDCLASS.

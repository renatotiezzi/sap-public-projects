CLASS zcl_aig_rg_publicar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: publica o app Regras neste sistema. Pode rodar de novo.
*   1. o no SICF /sap/bc/zaig/regras (handler ZCL_AIG_RG_HTTP);
*   2. o indice UI5 do app ZAIG_REGRAS;
*   3. no catalogo X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA, pela API do launchpad (PAGE_BUILDER_CUST), o atalho
*      (target mapping AigRegras-manage) e o tile "Regras" / "O que vale para toda IA no SAP", com o texto
*      tambem nas propriedades do tile (bag tileProperties, de onde o modo de espacos le). So cria o que falta.
* A pagina do launchpad (a secao e o tile na pagina ZAIG_GOVERNANCA) NAO e tocada: fica com a sessao principal.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_ordem    TYPE trkorr VALUE 'S4HK914348',
               c_pacote   TYPE devclass VALUE 'ZAIG',
               c_catalogo TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA',
               c_titulo   TYPE string VALUE 'Regras',
               c_sub      TYPE string VALUE 'O que vale para toda IA no SAP'.
  PRIVATE SECTION.
    CONSTANTS c_servico TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    DATA mo_http  TYPE REF TO if_http_client.
    DATA mv_token TYPE string.
    DATA mo_out   TYPE REF TO if_oo_adt_classrun_out.
    METHODS abrir RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS gravar
      IMPORTING iv_caminho     TYPE string
                iv_corpo       TYPE string
                iv_o_que       TYPE string
      RETURNING VALUE(rv_code) TYPE i.
    METHODS sicf.
    METHODS flp.
ENDCLASS.

CLASS zcl_aig_rg_publicar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    sicf( ).
    " A lista do relatorio vai para a memoria: sem isso, a saida de tela quebra a chamada (DYNPRO_SEND_IN_BACKGROUND)
    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_REGRAS'
           EXPORTING LIST TO MEMORY AND RETURN.
    CALL FUNCTION 'LIST_FREE_MEMORY'.
    out->write( `Indice UI5 do ZAIG_REGRAS recalculado.` ).
    flp( ).
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.

  METHOD sicf.
    DATA lv_guid  TYPE icfnodguid.
    DATA lv_nome  TYPE icfname.
    DATA lv_ativo TYPE char1.
    DATA lv_resto TYPE string.
    DATA ls_docu  TYPE icfdocu.
    DATA lt_hand  TYPE icfhndlist.
    DATA lv_ordem TYPE trkorr.
    cl_icf_tree=>if_icf_tree~service_from_url(
      EXPORTING url = `/sap/bc/zaig/regras` hostnumber = 0 authority_check = space
      IMPORTING icfnodguid = lv_guid icf_name = lv_nome
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      mo_out->write( |SICF: nao achei /sap/bc/zaig (rc { sy-subrc })| ).
      RETURN.
    ENDIF.
    lv_nome = to_upper( lv_nome ).
    IF lv_nome = 'ZAIG'.
      ls_docu-icf_docu = 'Regras de governanca da IA'.
      APPEND 'ZCL_AIG_RG_HTTP' TO lt_hand.
      lv_ordem = c_ordem.
      cl_icf_tree=>if_icf_tree~insert_node(
        EXPORTING icf_name = 'REGRAS' icfparguid = lv_guid icfdocu = ls_docu doculang = sy-langu
                  icfhandlst = lt_hand icfactive = 'X' package = c_pacote application = space i_dark_transport = abap_true
        IMPORTING icfnodguid = lv_guid
        CHANGING  transport = lv_ordem
        EXCEPTIONS OTHERS = 1 ).
      mo_out->write( |SICF: criar REGRAS rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
    ELSEIF lv_nome = 'REGRAS'.
      mo_out->write( `SICF: /sap/bc/zaig/regras ja existe` ).
    ELSE.
      mo_out->write( |SICF: no inesperado { lv_nome }| ).
    ENDIF.
    cl_icf_tree=>if_icf_tree~check_service_active(
      EXPORTING url = `/sap/bc/zaig/regras` hostnr = 0
      IMPORTING active = lv_ativo urlsuffix = lv_resto
      EXCEPTIONS OTHERS = 1 ).
    mo_out->write( |SICF: ativo = "{ lv_ativo }"| ).
  ENDMETHOD.

  METHOD abrir.
    cl_http_client=>create_internal( IMPORTING client = mo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    mo_http->propertytype_accept_cookie = if_http_client=>co_enabled.
    cl_http_utility=>set_request_uri( request = mo_http->request uri = c_servico ).
    mo_http->request->set_method( 'GET' ).
    mo_http->request->set_header_field( name = 'x-csrf-token' value = 'Fetch' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mv_token = mo_http->response->get_header_field( 'x-csrf-token' ).
    rv_ok = xsdbool( mv_token IS NOT INITIAL ).
  ENDMETHOD.

  METHOD gravar.
    mo_http->refresh_request( ).
    cl_http_utility=>set_request_uri( request = mo_http->request uri = c_servico && iv_caminho ).
    mo_http->request->set_method( 'POST' ).
    mo_http->request->set_header_field( name = 'x-csrf-token' value = mv_token ).
    mo_http->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->request->set_cdata( iv_corpo ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mo_http->response->get_status( IMPORTING code = rv_code ).
    DATA(lv_resp) = mo_http->response->get_cdata( ).
    mo_out->write( |{ iv_o_que }: HTTP { rv_code }|
      && COND string( WHEN rv_code >= 300 THEN | - { substring( val = lv_resp len = nmin( val1 = 250 val2 = strlen( lv_resp ) ) ) }| ) ).
  ENDMETHOD.

  METHOD flp.
    " O atalho e o tile, no mesmo formato dos do catalogo (copiados da Investigacao, com o app das Regras)
    DATA(lv_tm) = `{"tileConfiguration":"{\"semantic_object\":\"AigRegras\",\"semantic_action\":\"manage\",`
      && `\"display_title_text\":\"` && c_titulo && `\",\"url\":\"/sap/bc/ui5_ui5/sap/zaig_regras\",\"ui5_component\":\"aig.regras\",`
      && `\"navigation_provider\":\"SAPUI5\",\"navigation_provider_role\":\"\",\"navigation_provider_instance\":\"\",`
      && `\"target_application_id\":\"\",\"target_application_alias\":\"\",\"transaction\":{\"code\":\"\"},`
      && `\"web_dynpro\":{\"application\":\"\",\"configuration\":\"\"},\"target_system_alias\":\"\",\"display_info_text\":\"\",`
      && `\"form_factors\":{\"app_default\":false,\"manual\":{\"desktop\":true,\"tablet\":true,\"phone\":true}},`
      && `\"mapping_signature\":\"*=*\",\"signature\":{\"parameters\":{},\"additional_parameters\":\"allowed\"}}"}`.
    DATA(lv_tile) = `{"tileConfiguration":"{\"display_icon_url\":\"sap-icon://shield\",\"display_info_text\":\"\",`
      && `\"display_title_text\":\"` && c_titulo && `\",\"display_subtitle_text\":\"` && c_sub && `\",`
      && `\"navigation_use_semantic_object\":true,\"navigation_semantic_object\":\"AigRegras\",`
      && `\"navigation_semantic_action\":\"manage\",\"navigation_semantic_parameters\":\"\",`
      && `\"navigation_target_url\":\"#AigRegras-manage\",`
      && `\"display_search_keywords\":\"AI Governance regras governanca catalogo LGPD SOX modelo excecao\"}"}`.

    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm WHERE parentid = @c_catalogo INTO TABLE @DATA(lt_chips).
    DATA(lv_tem_tm)   = abap_false.
    DATA(lv_tem_tile) = abap_false.
    LOOP AT lt_chips INTO DATA(ls_c) WHERE configuration CS 'AigRegras'.
      IF ls_c-basechipid CS 'ACTION'.
        lv_tem_tm = abap_true.
      ELSEIF ls_c-basechipid CS 'STATIC_APPLAUNCHER'.
        lv_tem_tile = abap_true.
      ENDIF.
    ENDLOOP.
    IF lv_tem_tm = abap_true AND lv_tem_tile = abap_true.
      mo_out->write( `FLP: o atalho e o tile das Regras ja estao no catalogo.` ).
    ELSE.
      IF abrir( ) = abap_false.
        mo_out->write( `FLP: sem o token da API do launchpad.` ).
        RETURN.
      ENDIF.
      IF lv_tem_tm = abap_false.
        gravar( iv_caminho = `PageChipInstances` iv_o_que = `FLP: atalho AigRegras-manage`
                iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"","chipId":"X-SAP-UI2-CHIP:/UI2/ACTION","title":"`
                           && c_titulo && `","configuration":"` && escape( val = lv_tm format = cl_abap_format=>e_json_string )
                           && `","layoutData":""}` ).
      ENDIF.
      IF lv_tem_tile = abap_false.
        gravar( iv_caminho = `PageChipInstances` iv_o_que = `FLP: tile Regras`
                iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"","chipId":"X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER","title":"`
                           && c_titulo && `","configuration":"` && escape( val = lv_tile format = cl_abap_format=>e_json_string )
                           && `","layoutData":""}` ).
      ENDIF.
      COMMIT WORK AND WAIT.
      SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm WHERE parentid = @c_catalogo INTO TABLE @lt_chips.
      " O texto nas propriedades do tile novo (o modo de espacos le daqui)
      LOOP AT lt_chips INTO ls_c WHERE configuration CS 'AigRegras' AND basechipid CS 'STATIC_APPLAUNCHER'.
        DATA(lv_inst) = CONV string( ls_c-domainid ).
        gravar( iv_caminho = `ChipInstanceBags` iv_o_que = `FLP: bag do tile`
                iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"` && lv_inst && `","id":"tileProperties"}` ).
        LOOP AT VALUE string_table( ( |display_title_text\|{ c_titulo }| ) ( |display_subtitle_text\|{ c_sub }| ) ) INTO DATA(lv_par).
          SPLIT lv_par AT '|' INTO DATA(lv_nome) DATA(lv_valor).
          gravar( iv_caminho = `ChipInstanceProperties` iv_o_que = |FLP:   { lv_nome }|
                  iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"` && lv_inst && `","bagId":"tileProperties","name":"`
                             && lv_nome && `","value":"` && escape( val = lv_valor format = cl_abap_format=>e_json_string ) && `","translatable":"X"}` ).
        ENDLOOP.
      ENDLOOP.
      mo_http->close( ).
    ENDIF.
    LOOP AT lt_chips INTO ls_c WHERE configuration CS 'AigRegras'.
      mo_out->write( |FLP: { COND string( WHEN ls_c-basechipid CS 'ACTION' THEN `atalho` ELSE `tile` ) } { ls_c-domainid } ({ ls_c-basechipid })| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

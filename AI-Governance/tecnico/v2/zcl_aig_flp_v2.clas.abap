CLASS zcl_aig_flp_v2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026 (docs/decisoes/2026-11-26-as-telas-mudam-por-versao-a-v1-fica-a-v2-nasce-ao-lado.md):
* os apps V2 no launchpad, ao lado da V1. Para cada app da lista: o atalho e o tile no catalogo ZAIG_GOVERNANCA
* (API PAGE_BUILDER_CUST, o caminho da ZCL_AIG_INV_FLP), o indice UI5 do BSP recalculado e o tile na secao
* "Versao 2" da pagina ZAIG_GOVERNANCA, abaixo dos quatro tiles de hoje. A V1 (a secao 1 e os tiles dela) nao muda.
* Pode rodar de novo: so grava o que falta. Um app novo da V2 entra como mais uma linha em APPS.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_app,
             so        TYPE string,
             bsp       TYPE string,
             comp      TYPE string,
             titulo    TYPE string,
             subtitulo TYPE string,
             icone     TYPE string,
             busca     TYPE string,
           END OF ty_app,
           ty_t_app TYPE STANDARD TABLE OF ty_app WITH EMPTY KEY.
    CLASS-METHODS apps RETURNING VALUE(rt) TYPE ty_t_app.
  PRIVATE SECTION.
    CONSTANTS c_catalogo TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA'.
    CONSTANTS c_cat      TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_pagina   TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_servico  TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    DATA mo_http  TYPE REF TO if_http_client.
    DATA mv_token TYPE string.
    DATA mo_out   TYPE REF TO if_oo_adt_classrun_out.
    METHODS abrir RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS gravar
      IMPORTING iv_caminho TYPE string
                iv_corpo   TYPE string
                iv_o_que   TYPE string
      RETURNING VALUE(rv_resp) TYPE string.
    METHODS chip_novo
      IMPORTING iv_chip      TYPE string
                iv_config    TYPE string
                iv_o_que     TYPE string
                iv_titulo    TYPE string OPTIONAL
                iv_subtitulo TYPE string OPTIONAL.
    METHODS no_catalogo IMPORTING is TYPE ty_app.
    METHODS na_pagina.
ENDCLASS.

CLASS zcl_aig_flp_v2 IMPLEMENTATION.
  METHOD apps.
    " A ordem da secao Versao 2 e a ordem do paragrafo 5 da aprovacao: Raio-X, Torre, IA & Agentes, Guardrails
    rt = VALUE #(
      ( so = `AigRaioXV2` bsp = `ZAIG_RAIOX_V2` comp = `aig.raioxv2` titulo = `Raio-X V2` subtitulo = `O que aconteceu?`
        icone = `sap-icon://inspection` busca = `AI Governance raio-x investigacao caso V2` )
      ( so = `AigTorreV2` bsp = `ZAIG_TORRE_V2` comp = `aig.torrev2` titulo = `Torre de Controle V2` subtitulo = `Estou bem?`
        icone = `sap-icon://radar-chart` busca = `AI Governance torre controle painel visao geral V2` )
      ( so = `AigIasV2` bsp = `ZAIG_IAS_V2` comp = `aig.iasv2` titulo = `IA & Agentes V2` subtitulo = `O que existe e quem entra?`
        icone = `sap-icon://da-2` busca = `AI Governance IA agentes conexao MCP usuario tecnico V2` ) ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    LOOP AT apps( ) INTO DATA(ls).
      no_catalogo( ls ).
    ENDLOOP.
    IF mo_http IS BOUND.
      mo_http->close( ).
    ENDIF.
    na_pagina( ).
    COMMIT WORK.
    " Sem SUBMIT /UI5/APP_INDEX_CALCULATE: pela chamada do ADT ele tenta abrir tela e cai em DYNPRO_SEND_IN_BACKGROUND
    " (26/11/2026). O deploy do BSP ja recalcula o indice UI5 do app.
    LOOP AT apps( ) INTO ls.
      SELECT sem_obj, sem_act, app_type FROM /ui2/pb_c_tmm
        WHERE parentid = @c_catalogo AND sem_obj = @ls-so INTO TABLE @DATA(lt_tm).
      out->write( |{ ls-so }: { lines( lt_tm ) } linha(s) no indice dos atalhos { COND string( WHEN lt_tm IS INITIAL THEN `(o launchpad nao acha)` ELSE `(ok)` ) }| ).
    ENDLOOP.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.

  METHOD no_catalogo.
    DATA(lv_like) = |%{ is-so }%|.
    SELECT SINGLE @abap_true FROM /ui2/pb_c_chipm
      WHERE parentid = @c_catalogo AND configuration LIKE @lv_like INTO @DATA(lv_tem).
    IF lv_tem = abap_true.
      mo_out->write( |{ is-titulo }: ja esta no catalogo| ).
      RETURN.
    ENDIF.
    IF mo_http IS NOT BOUND AND abrir( ) = abap_false.
      RETURN.
    ENDIF.
    chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/ACTION` iv_o_que = |atalho { is-titulo }|
      iv_config = `{"semantic_object":"` && is-so && `","semantic_action":"display","display_title_text":"` && is-titulo && `",`
               && `"url":"/sap/bc/ui5_ui5/sap/` && to_lower( is-bsp ) && `","ui5_component":"` && is-comp && `","navigation_provider":"SAPUI5",`
               && `"navigation_provider_role":"","navigation_provider_instance":"","target_application_id":"","target_application_alias":"",`
               && `"transaction":{"code":""},"web_dynpro":{"application":"","configuration":""},"target_system_alias":"","display_info_text":"",`
               && `"form_factors":{"app_default":false,"manual":{"desktop":true,"tablet":true,"phone":true}},"mapping_signature":"*=*",`
               && `"signature":{"parameters":{},"additional_parameters":"allowed"}}` ).
    chip_novo( iv_chip = `X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER` iv_o_que = |tile { is-titulo }| iv_titulo = is-titulo iv_subtitulo = is-subtitulo
      iv_config = `{"display_icon_url":"` && is-icone && `","display_info_text":"Versão 2","display_title_text":"` && is-titulo && `",`
               && `"display_subtitle_text":"` && is-subtitulo && `","navigation_use_semantic_object":true,"navigation_semantic_object":"` && is-so && `",`
               && `"navigation_semantic_action":"display","navigation_semantic_parameters":"","navigation_target_url":"#` && is-so && `-display",`
               && `"display_search_keywords":"` && is-busca && `"}` ).
  ENDMETHOD.

  METHOD na_pagina.
    " A secao "Versao 2" vem logo depois da secao dos quatro tiles de hoje
    SELECT SINGLE s~id FROM /ui2/pgsecc AS s INNER JOIN /ui2/pgsecct AS t ON t~page_id = s~page_id AND t~id = s~id
      WHERE s~page_id = @c_pagina AND t~title LIKE 'Versão 2%' INTO @DATA(lv_sec).
    IF lv_sec IS INITIAL.
      SELECT MAX( idx ) FROM /ui2/pgsecc WHERE page_id = @c_pagina INTO @DATA(lv_max).
      lv_sec = zcl_aig_flp_ids=>id_limpo( ).  " sem { }: o UI5 le { como binding
      INSERT /ui2/pgsecc FROM @( VALUE #( page_id = c_pagina id = lv_sec idx = lv_max + 1 ) ).
      INSERT /ui2/pgsecct FROM @( VALUE #( langu = 'P' page_id = c_pagina id = lv_sec
                                           title = 'Versão 2: as quatro telas novas, para comparar com as de cima' ) ).
      INSERT /ui2/pgsecct FROM @( VALUE #( langu = 'E' page_id = c_pagina id = lv_sec
                                           title = 'Version 2: the four new screens, to compare with the ones above' ) ).
      mo_out->write( |Secao Versao 2 criada: { lv_sec }| ).
    ENDIF.

    SELECT i~id, i~idx, r~tile_id FROM /ui2/pgsecaic AS i
      INNER JOIN /ui2/pgsecaitic AS r ON r~page_id = i~page_id AND r~id = i~id
      WHERE i~page_id = @c_pagina AND i~section_id = @lv_sec INTO TABLE @DATA(lt_itens).

    DATA(lv_idx) = 0.
    LOOP AT apps( ) INTO DATA(ls).
      lv_idx += 1.
      DATA(lv_like) = |%{ ls-so }%|.
      DATA lv_tile TYPE string.
      DATA lv_tm   TYPE string.
      CLEAR: lv_tile, lv_tm.
      SELECT domainid, basechipid FROM /ui2/pb_c_chipm
        WHERE parentid = @c_catalogo AND configuration LIKE @lv_like INTO TABLE @DATA(lt_chips).
      LOOP AT lt_chips INTO DATA(ls_c).
        IF ls_c-basechipid CS 'STATIC_APPLAUNCHER'.
          lv_tile = ls_c-domainid.
        ELSEIF ls_c-basechipid CS 'ACTION'.
          lv_tm = ls_c-domainid.
        ENDIF.
      ENDLOOP.
      IF lv_tile IS INITIAL OR lv_tm IS INITIAL.
        mo_out->write( |{ ls-titulo }: o tile ou o atalho nao esta no catalogo; nao entra na pagina| ).
        CONTINUE.
      ENDIF.
      READ TABLE lt_itens INTO DATA(ls_i) WITH KEY tile_id = lv_tile.
      IF sy-subrc = 0.
        UPDATE /ui2/pgsecaic SET idx = @lv_idx WHERE page_id = @c_pagina AND id = @ls_i-id.
        mo_out->write( |{ ls-titulo }: ja na secao Versao 2, posicao { lv_idx }| ).
        CONTINUE.
      ENDIF.
      DATA(lv_id) = zcl_aig_flp_ids=>id_limpo( ).  " sem { }: o UI5 le { como binding
      INSERT /ui2/pgsecaic FROM @( VALUE #( page_id = c_pagina section_id = lv_sec id = lv_id type = 'TI' idx = lv_idx ) ).
      INSERT /ui2/pgsecaitic FROM @( VALUE #( page_id = c_pagina id = lv_id
                                              tile_catalog_id = c_cat tile_catalog_type = 'CAT' tile_id = lv_tile
                                              tm_catalog_id = c_cat tm_catalog_type = 'CAT' tm_id = lv_tm ) ).
      mo_out->write( |{ ls-titulo }: tile na secao Versao 2, posicao { lv_idx } (tile { lv_tile }, atalho { lv_tm })| ).
    ENDLOOP.
  ENDMETHOD.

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
    mo_http->request->set_header_field( name = 'x-csrf-token' value = mv_token ).
    mo_http->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
    mo_http->request->set_header_field( name = 'Accept' value = 'application/json' ).
    mo_http->request->set_cdata( iv_corpo ).
    mo_http->send( EXCEPTIONS OTHERS = 1 ).
    mo_http->receive( EXCEPTIONS OTHERS = 1 ).
    mo_http->response->get_status( IMPORTING code = lv_code ).
    DATA(lv_resp) = mo_http->response->get_cdata( ).
    rv_resp = lv_resp.
    IF lv_code >= 300.
      mo_out->write( |{ iv_o_que }: HTTP { lv_code } - { substring( val = lv_resp len = nmin( val1 = 400 val2 = strlen( lv_resp ) ) ) }| ).
    ELSE.
      mo_out->write( |{ iv_o_que }: gravado (HTTP { lv_code })| ).
    ENDIF.
  ENDMETHOD.

  METHOD chip_novo.
    DATA(lv_cfg) = `{"tileConfiguration":"` && escape( val = iv_config format = cl_abap_format=>e_json_string ) && `"}`.
    DATA(lv_r) = gravar( iv_caminho = `PageChipInstances` iv_o_que = iv_o_que
            iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"","chipId":"` && iv_chip && `","title":"","configuration":"`
                       && escape( val = lv_cfg format = cl_abap_format=>e_json_string ) && `","layoutData":""}` ).
    " O launchpad tira o titulo e o subtitulo do tile do saco tileProperties, nao da configuracao:
    " sem ele o tile chega vazio na pagina (26/11/2026)
    IF iv_titulo IS INITIAL.
      RETURN.
    ENDIF.
    DATA lv_inst TYPE string.
    FIND REGEX `"instanceId"\s*:\s*"([^"]+)"` IN lv_r SUBMATCHES lv_inst.
    IF lv_inst IS INITIAL.
      mo_out->write( |{ iv_o_que }: sem o ID do tile, os textos nao foram gravados| ).
      RETURN.
    ENDIF.
    LOOP AT VALUE string_table( ( `display_title_text` ) ( `display_subtitle_text` ) ) INTO DATA(lv_nome).
      DATA(lv_valor) = COND string( WHEN lv_nome = `display_title_text` THEN iv_titulo ELSE iv_subtitulo ).
      gravar( iv_caminho = `ChipInstanceProperties` iv_o_que = |{ iv_o_que }: { lv_nome }|
              iv_corpo = `{"pageId":"` && c_catalogo && `","instanceId":"` && lv_inst && `","bagId":"tileProperties","name":"` && lv_nome
                         && `","value":"` && escape( val = lv_valor format = cl_abap_format=>e_json_string ) && `","translatable":"X"}` ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

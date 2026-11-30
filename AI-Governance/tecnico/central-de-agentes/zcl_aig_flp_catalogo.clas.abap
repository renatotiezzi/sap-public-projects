CLASS zcl_aig_flp_catalogo DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (plano da nota 9, F0): o catalogo do produto com o nome do produto.
* O catalogo ZAIG_GOVERNANCA ("Governanca de IA") recebe os atalhos e os tiles do catalogo antigo
* (ZRIEVO_RAIOX, do primeiro Raio-X; RIEVO e so o ambiente de teste), com:
*  - o titulo e o subtitulo tambem nas propriedades do tile (bag tileProperties), que e de onde o
*    launchpad no modo de espacos le o texto; sem isso o tile aparece so com o icone;
*  - o Monitor MCP no intent AigMonitor-analyze (o RievoRaioX-analyze fica como atalho extra, para os links antigos).
* Depois: o papel aponta para o catalogo novo e a pagina ZAIG_GOVERNANCA usa os tiles novos.
* Pode rodar de novo: so cria o que falta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_novo       TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_antigo     TYPE string VALUE 'ZRIEVO_RAIOX'.
    CONSTANTS c_papel      TYPE agr_name VALUE zcl_aig_papel_menu=>c_papel.
    CONSTANTS c_ordem      TYPE trkorr VALUE 'S4HK914348'.
    CONSTANTS c_pagina     TYPE string VALUE 'ZAIG_GOVERNANCA'.
  PRIVATE SECTION.
    CONSTANTS c_servico TYPE string VALUE '/sap/opu/odata/UI2/PAGE_BUILDER_CUST/'.
    DATA mo_http  TYPE REF TO if_http_client.
    DATA mv_token TYPE string.
    DATA mo_out   TYPE REF TO if_oo_adt_classrun_out.
    METHODS abrir RETURNING VALUE(rv_ok) TYPE abap_bool.
    METHODS gravar
      IMPORTING iv_metodo      TYPE string
                iv_caminho     TYPE string
                iv_corpo       TYPE string
                iv_o_que       TYPE string
      EXPORTING ev_resposta    TYPE string
      RETURNING VALUE(rv_code) TYPE i.
    METHODS texto
      IMPORTING iv_config      TYPE string
                iv_chave       TYPE string
      RETURNING VALUE(rv_txt)  TYPE string.
ENDCLASS.

CLASS zcl_aig_flp_catalogo IMPLEMENTATION.
  METHOD abrir.
    DATA lv_code TYPE i.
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
    mo_http->response->get_status( IMPORTING code = lv_code ).
    mv_token = mo_http->response->get_header_field( 'x-csrf-token' ).
    rv_ok = xsdbool( mv_token IS NOT INITIAL ).
  ENDMETHOD.

  METHOD gravar.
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
    mo_http->response->get_status( IMPORTING code = rv_code ).
    ev_resposta = mo_http->response->get_cdata( ).
    IF rv_code >= 300.
      mo_out->write( |{ iv_o_que }: HTTP { rv_code } - { substring( val = ev_resposta len = nmin( val1 = 250 val2 = strlen( ev_resposta ) ) ) }| ).
    ELSE.
      mo_out->write( |{ iv_o_que }: ok (HTTP { rv_code })| ).
    ENDIF.
  ENDMETHOD.

  METHOD texto.
    " A configuracao guarda o JSON do tile como texto escapado: \"chave\":\"valor\"
    DATA(lv_cfg) = replace( val = iv_config sub = `\"` with = `"` occ = 0 ).
    FIND PCRE |"{ iv_chave }":"([^"]*)"| IN lv_cfg SUBMATCHES rv_txt.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    IF abrir( ) = abap_false.
      out->write( `Sem o token da API do launchpad.` ).
      RETURN.
    ENDIF.
    DATA(lv_novo)   = |X-SAP-UI2-CATALOGPAGE:{ c_novo }|.
    DATA(lv_antigo) = |X-SAP-UI2-CATALOGPAGE:{ c_antigo }|.
    DATA lv_resp TYPE string.

    " 1. O catalogo novo
    SELECT SINGLE id FROM /ui2/pb_c_page WHERE id = @lv_novo INTO @DATA(lv_tem).
    IF sy-subrc <> 0.
      gravar( EXPORTING iv_metodo = `POST` iv_caminho = `Catalogs` iv_o_que = `catalogo Governanca de IA`
                        iv_corpo = `{"domainId":"` && c_novo && `","title":"Governança de IA","type":"CATALOG_PAGE"}` ).
    ENDIF.

    " 2. Os atalhos e os tiles que faltam no catalogo novo
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm WHERE parentid = @lv_antigo
           INTO TABLE @DATA(lt_antigos).
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm WHERE parentid = @lv_novo
           INTO TABLE @DATA(lt_novos).
    LOOP AT lt_antigos INTO DATA(ls_chip).
      DATA(lv_cfg) = CONV string( ls_chip-configuration ).
      REPLACE ALL OCCURRENCES OF `\"semantic_object\":\"RievoRaioX\"` IN lv_cfg WITH `\"semantic_object\":\"AigMonitor\"`.
      REPLACE ALL OCCURRENCES OF `\"navigation_semantic_object\":\"RievoRaioX\"` IN lv_cfg WITH `\"navigation_semantic_object\":\"AigMonitor\"`.
      REPLACE ALL OCCURRENCES OF `#RievoRaioX-analyze` IN lv_cfg WITH `#AigMonitor-analyze`.
      DATA(lt_cfgs) = VALUE string_table( ( lv_cfg ) ).
      " o atalho antigo do Monitor continua valendo no catalogo novo, para os links que ainda usam RievoRaioX
      IF ls_chip-basechipid CS 'ACTION' AND ls_chip-configuration CS `RievoRaioX`.
        APPEND CONV string( ls_chip-configuration ) TO lt_cfgs.
      ENDIF.
      LOOP AT lt_cfgs INTO DATA(lv_c).
        IF line_exists( lt_novos[ configuration = lv_c ] ).
          CONTINUE.
        ENDIF.
        DATA(lv_titulo) = texto( iv_config = lv_c iv_chave = `display_title_text` ).
        DATA(lv_code) = gravar(
          EXPORTING iv_metodo = `POST` iv_caminho = `PageChipInstances`
                    iv_o_que = |{ COND string( WHEN ls_chip-basechipid CS 'ACTION' THEN `atalho` ELSE `tile` ) } { lv_titulo }|
                    iv_corpo = `{"pageId":"` && lv_novo && `","instanceId":"","chipId":"` && ls_chip-basechipid
                               && `","title":"` && lv_titulo && `","configuration":"`
                               && escape( val = lv_c format = cl_abap_format=>e_json_string ) && `","layoutData":""}`
          IMPORTING ev_resposta = lv_resp ).
      ENDLOOP.
    ENDLOOP.

    " 2b. O texto de cada tile nas propriedades (o modo de espacos le daqui), so onde falta
    SELECT domainid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @lv_novo AND basechipid = 'X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER'
           INTO TABLE @DATA(lt_tiles).
    LOOP AT lt_tiles INTO DATA(ls_tile).
      DATA(lv_tit) = texto( iv_config = CONV #( ls_tile-configuration ) iv_chave = `display_title_text` ).
      DATA(lv_sub) = texto( iv_config = CONV #( ls_tile-configuration ) iv_chave = `display_subtitle_text` ).
      DATA(lv_inst) = CONV string( ls_tile-domainid ).
      gravar( iv_metodo = `POST` iv_caminho = `ChipInstanceBags` iv_o_que = |bag do tile { lv_tit }|
              iv_corpo = `{"pageId":"` && lv_novo && `","instanceId":"` && lv_inst && `","id":"tileProperties"}` ).
      LOOP AT VALUE string_table( ( |display_title_text\|{ lv_tit }| ) ( |display_subtitle_text\|{ lv_sub }| ) ) INTO DATA(lv_par).
        SPLIT lv_par AT '|' INTO DATA(lv_nome) DATA(lv_valor).
        gravar( iv_metodo = `POST` iv_caminho = `ChipInstanceProperties` iv_o_que = |  { lv_nome }: { lv_valor }|
                iv_corpo = `{"pageId":"` && lv_novo && `","instanceId":"` && lv_inst && `","bagId":"tileProperties","name":"`
                           && lv_nome && `","value":"` && escape( val = lv_valor format = cl_abap_format=>e_json_string ) && `","translatable":"X"}` ).
      ENDLOOP.
    ENDLOOP.
    mo_http->close( ).

    " 3. O papel aponta para o catalogo novo
    DATA lv_url_antiga TYPE agr_buffi-url.
    DATA lv_url_nova   TYPE agr_buffi-url.
    lv_url_antiga = |{ lv_antigo }?AUTH_DEFAULTS=X&DEST_FES=|.
    lv_url_nova   = |{ lv_novo }?AUTH_DEFAULTS=X&DEST_FES=|.
    " Pela PRGN_SAVE_ROLE_MENU, a funcao da PFCG, e nao por UPDATE na AGR_BUFFI (item 7 da auditoria v2)
    LOOP AT zcl_aig_papel_menu=>garantir( iv_papel = c_papel iv_ordem = c_ordem
                                          iv_de_url = lv_url_antiga iv_para_url = lv_url_nova ) INTO DATA(lv_log).
      out->write( lv_log ).
    ENDLOOP.

    " 4. A pagina do espaco usa os tiles do catalogo novo (pelo objeto semantico de cada secao)
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm WHERE parentid = @lv_novo
           INTO TABLE @lt_novos.
    DATA(lt_apps) = VALUE string_table( ( `AigVisao` ) ( `AigGuardrails` ) ( `AigCentralAgentes` )
                                        ( `AigInvestigacao` ) ( `AigMonitor` ) ).
    SELECT id, idx FROM /ui2/pgsecc WHERE page_id = @c_pagina ORDER BY idx INTO TABLE @DATA(lt_secoes).
    LOOP AT lt_secoes INTO DATA(ls_secao).
      DATA(lv_app) = VALUE string( lt_apps[ ls_secao-idx ] OPTIONAL ).
      DATA lv_tile TYPE string.
      DATA lv_tm   TYPE string.
      CLEAR: lv_tile, lv_tm.
      LOOP AT lt_novos INTO DATA(ls_n) WHERE configuration CS |semantic_object\\":\\"{ lv_app }\\"|.
        IF ls_n-basechipid CS 'STATIC_APPLAUNCHER'.
          lv_tile = ls_n-domainid.
        ELSEIF ls_n-basechipid CS 'ACTION'.
          lv_tm = ls_n-domainid.
        ENDIF.
      ENDLOOP.
      IF lv_tile IS INITIAL OR lv_tm IS INITIAL.
        out->write( |Secao { ls_secao-idx } ({ lv_app }): sem tile no catalogo novo| ).
        CONTINUE.
      ENDIF.
      SELECT id FROM /ui2/pgsecaic WHERE page_id = @c_pagina AND section_id = @ls_secao-id INTO TABLE @DATA(lt_itens).
      LOOP AT lt_itens INTO DATA(ls_item).
        UPDATE /ui2/pgsecaitic SET tile_catalog_id = @c_novo, tile_catalog_type = 'CAT', tile_id = @lv_tile,
                                   tm_catalog_id = @c_novo, tm_catalog_type = 'CAT', tm_id = @lv_tm
               WHERE page_id = @c_pagina AND id = @ls_item-id.
      ENDLOOP.
      out->write( |Secao { ls_secao-idx } ({ lv_app }): tile { lv_tile }| ).
    ENDLOOP.
    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_flp_area DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (plano da nota 9, F0): a area "Governanca de IA" no launchpad.
* Um grupo (ZAIG_GOVERNANCA) com todos os tiles do catalogo do produto, ligado ao papel do produto,
* e o catalogo com o nome "Governanca de IA". O papel e o ZAIG_GOVERNANCA (era o ZRIEVO_RAIOX_FLP; 25/11/2026). Pode rodar de novo: so acrescenta o tile que falta
* (os apps novos das fases F1 a F3 entram assim).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_grupo        TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_papel        TYPE agr_name VALUE zcl_aig_papel_menu=>c_papel.
    CONSTANTS c_ordem        TYPE trkorr VALUE 'S4HK914348'.
    CONSTANTS c_catalogo     TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZRIEVO_RAIOX'.
    CONSTANTS c_catalogo_url TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE%3AZRIEVO_RAIOX'.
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
      RETURNING VALUE(rv_code) TYPE i.
    METHODS papel
      IMPORTING iv_report TYPE agr_hier-report
                iv_url    TYPE agr_buffi-url
                iv_sort   TYPE agr_hier-sort_order.
ENDCLASS.

CLASS zcl_aig_flp_area IMPLEMENTATION.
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
    mo_out->write( |API do launchpad: HTTP { lv_code }| ).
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
    DATA(lv_resp) = mo_http->response->get_cdata( ).
    IF rv_code >= 300.
      mo_out->write( |{ iv_o_que }: HTTP { rv_code } - { substring( val = lv_resp len = nmin( val1 = 300 val2 = strlen( lv_resp ) ) ) }| ).
    ELSE.
      mo_out->write( |{ iv_o_que }: gravado (HTTP { rv_code })| ).
    ENDIF.
  ENDMETHOD.

  METHOD papel.
    " O grupo (modo classico) ou o espaco (modo de espacos) no menu do papel do produto, como nos papeis standard:
    " GROUP_PROVIDER com sap-ui2-group:<id>, SPACE_PROVIDER com o id do espaco. Pela PRGN_SAVE_ROLE_MENU, a
    " funcao da PFCG (ZCL_AIG_PAPEL_MENU), e nao por INSERT na AGR_* (item 7 da auditoria v2, 25/11/2026)
    LOOP AT zcl_aig_papel_menu=>garantir( iv_papel = c_papel iv_ordem = c_ordem
                                          it_nos = VALUE #( ( report = iv_report url = iv_url ordem = iv_sort ) ) ) INTO DATA(lv).
      mo_out->write( lv ).
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    IF abrir( ) = abap_false.
      out->write( `Sem o token da API do launchpad.` ).
      RETURN.
    ENDIF.

    " 1. O grupo
    SELECT SINGLE id FROM /ui2/pb_c_page WHERE id = @c_grupo INTO @DATA(lv_pagina).
    IF sy-subrc <> 0.
      gravar( iv_metodo = `POST` iv_caminho = `Pages` iv_o_que = `grupo Governança de IA`
              iv_corpo = `{"id":"` && c_grupo && `","title":"Governança de IA","catalogId":"/UI2/FLPD_CATALOG","layout":""}` ).
    ELSE.
      out->write( `Grupo: ja existe` ).
    ENDIF.

    " 2. Os tiles do catalogo que ainda nao estao no grupo
    SELECT domainid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @c_catalogo AND basechipid = 'X-SAP-UI2-CHIP:/UI2/STATIC_APPLAUNCHER'
           INTO TABLE @DATA(lt_tiles).
    SELECT basechipid FROM /ui2/pb_c_chipm WHERE parentid = @c_grupo INTO TABLE @DATA(lt_no_grupo).
    LOOP AT lt_tiles INTO DATA(ls_tile).
      DATA(lv_ref) = |X-SAP-UI2-PAGE:{ c_catalogo }:{ ls_tile-domainid }|.
      IF line_exists( lt_no_grupo[ basechipid = lv_ref ] ).
        CONTINUE.
      ENDIF.
      FIND PCRE `display_title_text\\?":\\?"([^"\\]+)` IN ls_tile-configuration SUBMATCHES DATA(lv_titulo).
      gravar( iv_metodo = `POST` iv_caminho = `PageChipInstances` iv_o_que = |tile { lv_titulo } no grupo|
              iv_corpo = `{"pageId":"` && c_grupo && `","instanceId":"","chipId":"` && lv_ref
                         && `","title":"","configuration":"","layoutData":""}` ).
    ENDLOOP.

    " 3. O nome do catalogo
    gravar( iv_metodo = `MERGE` iv_caminho = `Pages('` && c_catalogo_url && `')`
            iv_corpo = `{"title":"Governança de IA"}` iv_o_que = `nome do catalogo` ).
    mo_http->close( ).

    " 4. O papel e os caches
    " O espaco ZAIG_GOVERNANCA e a pagina dele sao criados pela API de espacos (FDM_SPACE_REPOSITORY_CUST_SRV);
    " este S/4 roda o launchpad no modo de espacos, onde o grupo nao aparece
    papel( iv_report = 'GROUP_PROVIDER' iv_url = |sap-ui2-group:{ c_grupo }| iv_sort = 5 ).
    papel( iv_report = 'SPACE_PROVIDER' iv_url = CONV #( c_grupo ) iv_sort = 1 ).
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).

    SELECT COUNT(*) FROM /ui2/pb_c_chipm WHERE parentid = @c_grupo INTO @DATA(lv_n).
    out->write( |Grupo { c_grupo }: { lv_n } tile(s)| ).
  ENDMETHOD.
ENDCLASS.

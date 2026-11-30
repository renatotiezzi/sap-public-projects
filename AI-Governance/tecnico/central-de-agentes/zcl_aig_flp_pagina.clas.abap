CLASS zcl_aig_flp_pagina DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (plano da nota 9, F0): os tiles da pagina ZAIG_GOVERNANCA, do espaco "Governanca de IA".
* Cada secao da pagina (na ordem) aponta para o tile e o atalho do app dela no catalogo do produto,
* achados pelo objeto semantico. A API de paginas (FDM_PAGE_REPOSITORY_CUST_SRV) nao atualiza o tile de
* uma pagina ja atribuida a um espaco; por isso o acerto e direto na tabela da referencia (/UI2/PGSECAITIC).
* Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_pagina   TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_catalogo TYPE string VALUE 'ZRIEVO_RAIOX'.
ENDCLASS.

CLASS zcl_aig_flp_pagina IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " A secao (pela ordem) e o app dela
    DATA(lt_apps) = VALUE string_table( ( `AigVisao` ) ( `AigGuardrails` ) ( `AigCentralAgentes` )
                                        ( `AigInvestigacao` ) ( `RievoRaioX` ) ).
    DATA(lv_cat_page) = |X-SAP-UI2-CATALOGPAGE:{ c_catalogo }|.
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm
           WHERE parentid = @lv_cat_page INTO TABLE @DATA(lt_chips).

    SELECT id, idx FROM /ui2/pgsecc WHERE page_id = @c_pagina ORDER BY idx INTO TABLE @DATA(lt_secoes).
    LOOP AT lt_secoes INTO DATA(ls_secao).
      DATA(lv_app) = VALUE string( lt_apps[ ls_secao-idx ] OPTIONAL ).
      IF lv_app IS INITIAL.
        CONTINUE.
      ENDIF.
      DATA lv_tile TYPE string.
      DATA lv_tm   TYPE string.
      CLEAR: lv_tile, lv_tm.
      LOOP AT lt_chips INTO DATA(ls_chip) WHERE configuration CS |semantic_object\\":\\"{ lv_app }\\"|
                                             OR configuration CS |navigation_semantic_object\\":\\"{ lv_app }\\"|.
        IF ls_chip-basechipid CS 'STATIC_APPLAUNCHER'.
          lv_tile = ls_chip-domainid.
        ELSEIF ls_chip-basechipid CS 'ACTION'.
          lv_tm = ls_chip-domainid.
        ENDIF.
      ENDLOOP.
      IF lv_tile IS INITIAL OR lv_tm IS INITIAL.
        out->write( |Secao { ls_secao-idx } ({ lv_app }): o app ainda nao esta no catalogo| ).
        CONTINUE.
      ENDIF.
      SELECT id FROM /ui2/pgsecaic WHERE page_id = @c_pagina AND section_id = @ls_secao-id INTO TABLE @DATA(lt_itens).
      LOOP AT lt_itens INTO DATA(ls_item).
        UPDATE /ui2/pgsecaitic SET tile_catalog_id = @c_catalogo, tile_catalog_type = 'CAT', tile_id = @lv_tile,
                                   tm_catalog_id = @c_catalogo, tm_catalog_type = 'CAT', tm_id = @lv_tm
               WHERE page_id = @c_pagina AND id = @ls_item-id.
        out->write( |Secao { ls_secao-idx } ({ lv_app }): tile { lv_tile } ({ sy-dbcnt } linha)| ).
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

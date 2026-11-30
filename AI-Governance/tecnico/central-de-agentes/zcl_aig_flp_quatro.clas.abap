CLASS zcl_aig_flp_quatro DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md): o tile "Regras" entra na pagina ZAIG_GOVERNANCA,
* na segunda posicao: Painel, Regras, IAs e agentes, Investigacao. O tile e o atalho do app ZAIG_REGRAS
* estao no catalogo ZAIG_GOVERNANCA (achados pelo objeto semantico AigRegras). A pagina ja esta atribuida a um
* espaco, e a API nao a muda; por isso o item entra direto nas tabelas de customizing da pagina.
* Pode rodar de novo: se o tile ja estiver na pagina, so acerta a ordem.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_pagina TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_cat    TYPE string VALUE 'ZAIG_GOVERNANCA'.
ENDCLASS.

CLASS zcl_aig_flp_quatro IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_tile TYPE string.
    DATA lv_tm   TYPE string.
    SELECT domainid, basechipid FROM /ui2/pb_c_chipm
           WHERE parentid = 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA' AND configuration LIKE '%AigRegras%'
           INTO TABLE @DATA(lt_chips).
    LOOP AT lt_chips INTO DATA(ls_c).
      IF ls_c-basechipid CS 'STATIC_APPLAUNCHER'.
        lv_tile = ls_c-domainid.
      ELSEIF ls_c-basechipid CS 'ACTION'.
        lv_tm = ls_c-domainid.
      ENDIF.
    ENDLOOP.
    IF lv_tile IS INITIAL OR lv_tm IS INITIAL.
      out->write( `O app Regras ainda nao esta no catalogo ZAIG_GOVERNANCA.` ).
      RETURN.
    ENDIF.

    SELECT SINGLE id FROM /ui2/pgsecc WHERE page_id = @c_pagina AND idx = 1 INTO @DATA(lv_sec).
    SELECT i~id, i~idx, r~tile_id FROM /ui2/pgsecaic AS i
           INNER JOIN /ui2/pgsecaitic AS r ON r~page_id = i~page_id AND r~id = i~id
           WHERE i~page_id = @c_pagina AND i~section_id = @lv_sec
           ORDER BY i~idx INTO TABLE @DATA(lt_itens).

    IF NOT line_exists( lt_itens[ tile_id = lv_tile ] ).
      DATA(lv_id) = CONV string( cl_system_uuid=>create_uuid_c22_static( ) ).
      INSERT /ui2/pgsecaic FROM @( VALUE #( page_id = c_pagina section_id = lv_sec id = lv_id type = 'TI' idx = 99 ) ).
      INSERT /ui2/pgsecaitic FROM @( VALUE #( page_id = c_pagina id = lv_id
                                              tile_catalog_id = c_cat tile_catalog_type = 'CAT' tile_id = lv_tile
                                              tm_catalog_id = c_cat tm_catalog_type = 'CAT' tm_id = lv_tm ) ).
      out->write( |Tile Regras incluido: item { lv_id }, tile { lv_tile }, atalho { lv_tm }| ).
      APPEND VALUE #( id = lv_id idx = 99 tile_id = lv_tile ) TO lt_itens.
    ENDIF.

    " A ordem: Painel, Regras, o resto como estava
    DATA lv_n TYPE i VALUE 2.
    LOOP AT lt_itens INTO DATA(ls_i).
      DATA(lv_idx) = COND i( WHEN sy-tabix = 1 THEN 1 WHEN ls_i-tile_id = lv_tile THEN 2 ELSE 0 ).
      IF lv_idx = 0.
        lv_n += 1.
        lv_idx = lv_n.
      ENDIF.
      UPDATE /ui2/pgsecaic SET idx = @lv_idx WHERE page_id = @c_pagina AND id = @ls_i-id.
      out->write( |  posicao { lv_idx }: tile { ls_i-tile_id }| ).
    ENDLOOP.
    UPDATE /ui2/pgsecct SET title = 'Comece pelo Painel: quatro perguntas sobre a IA no SAP'
           WHERE page_id = @c_pagina AND id = @lv_sec.
    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

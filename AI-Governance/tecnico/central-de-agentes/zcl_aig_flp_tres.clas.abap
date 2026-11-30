CLASS zcl_aig_flp_tres DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (docs/TRES_APPS.md): a pagina ZAIG_GOVERNANCA passa de cinco secoes para tres,
* uma por pergunta: Painel (o app da Visao geral), Regras e agentes (o app do Guardrails) e Investigacao.
* Saem as secoes Agentes (a Central) e Operacao (o Monitor): os dois apps continuam no catalogo e por tras
* do Painel e do Regras e agentes. A API de paginas nao muda pagina atribuida a espaco; por isso o acerto e
* direto nas tabelas de customizing da pagina (/UI2/PGSEC*C*) e nas propriedades do tile no catalogo
* (/UI2/PB_C_PROPM e /UI2/PB_C_PROPMT, de onde o modo de espacos le o titulo). Escreve antes o que havia.
* Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_pagina TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CONSTANTS c_cat    TYPE string VALUE 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA'.
ENDCLASS.

CLASS zcl_aig_flp_tres IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    TYPES: BEGIN OF ty_s,
             idx_velho TYPE i,
             idx_novo  TYPE i,
             titulo    TYPE string,
             tile      TYPE string,
             sub       TYPE string,
           END OF ty_s,
           ty_t TYPE STANDARD TABLE OF ty_s WITH EMPTY KEY.
    " Secao antiga (pela ordem) -> nova ordem, o titulo da secao e o texto do tile; idx_novo 0 = sai
    DATA(lt_s) = VALUE ty_t(
      ( idx_velho = 1 idx_novo = 1 titulo = `Painel`           tile = `Painel`           sub = `Está tudo bem? Números, gráficos e o que aconteceu` )
      ( idx_velho = 2 idx_novo = 2 titulo = `Regras e agentes` tile = `Regras e agentes` sub = `Quem pode o quê: as regras e as IAs` )
      ( idx_velho = 3 idx_novo = 0 )
      ( idx_velho = 4 idx_novo = 3 titulo = `Investigação`     tile = `Investigação`     sub = `O que cada IA está fazendo e construindo` )
      ( idx_velho = 5 idx_novo = 0 ) ).

    SELECT id, idx FROM /ui2/pgsecc WHERE page_id = @c_pagina ORDER BY idx INTO TABLE @DATA(lt_sec).
    " Segunda etapa (25/11): os tres tiles lado a lado numa secao so, na ordem das perguntas
    IF lines( lt_sec ) = 3.
      DATA(lv_sec1) = lt_sec[ 1 ]-id.
      LOOP AT lt_sec INTO DATA(ls_junta) FROM 2.
        UPDATE /ui2/pgsecaic SET section_id = @lv_sec1, idx = @ls_junta-idx
               WHERE page_id = @c_pagina AND section_id = @ls_junta-id.
        DELETE FROM /ui2/pgsecct WHERE page_id = @c_pagina AND id = @ls_junta-id.
        DELETE FROM /ui2/pgsecc WHERE page_id = @c_pagina AND id = @ls_junta-id.
        out->write( |secao { ls_junta-idx }: o tile foi para a secao 1, na posicao { ls_junta-idx }| ).
      ENDLOOP.
      UPDATE /ui2/pgsecct SET title = 'Comece pelo Painel: três perguntas sobre a IA no SAP'
             WHERE page_id = @c_pagina AND id = @lv_sec1.
      COMMIT WORK.
      /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
      out->write( `Uma secao, tres tiles. Caches do launchpad invalidados.` ).
      RETURN.
    ENDIF.
    IF lines( lt_sec ) = 1.
      out->write( `A pagina ja tem uma secao com os tres tiles.` ).
      RETURN.
    ENDIF.
    IF lines( lt_sec ) = 3.
      out->write( `A pagina ja tem tres secoes: so os textos sao reaplicados.` ).
    ENDIF.

    LOOP AT lt_sec INTO DATA(ls_sec).
      DATA(ls_s) = VALUE ty_s( ).
      IF lines( lt_sec ) = 3.
        ls_s = VALUE #( lt_s[ idx_novo = ls_sec-idx ] OPTIONAL ).
      ELSE.
        ls_s = VALUE #( lt_s[ idx_velho = ls_sec-idx ] OPTIONAL ).
      ENDIF.
      SELECT SINGLE title FROM /ui2/pgsecct WHERE page_id = @c_pagina AND id = @ls_sec-id AND langu = 'P' INTO @DATA(lv_tit_velho).
      SELECT SINGLE i~id, r~tile_id FROM /ui2/pgsecaic AS i
             INNER JOIN /ui2/pgsecaitic AS r ON r~page_id = i~page_id AND r~id = i~id
             WHERE i~page_id = @c_pagina AND i~section_id = @ls_sec-id INTO @DATA(ls_item).
      out->write( |antes: secao { ls_sec-idx } "{ lv_tit_velho }" id { ls_sec-id } item { ls_item-id } tile { ls_item-tile_id }| ).

      IF ls_s-idx_novo = 0 AND lines( lt_sec ) <> 3.
        DELETE FROM /ui2/pgsecaitic WHERE page_id = @c_pagina AND id = @ls_item-id.
        DELETE FROM /ui2/pgsecaic WHERE page_id = @c_pagina AND section_id = @ls_sec-id.
        DELETE FROM /ui2/pgsecct WHERE page_id = @c_pagina AND id = @ls_sec-id.
        DELETE FROM /ui2/pgsecc WHERE page_id = @c_pagina AND id = @ls_sec-id.
        out->write( |  saiu| ).
        CONTINUE.
      ENDIF.
      IF ls_s-idx_novo IS INITIAL.
        CONTINUE.
      ENDIF.

      UPDATE /ui2/pgsecc SET idx = @ls_s-idx_novo WHERE page_id = @c_pagina AND id = @ls_sec-id.
      UPDATE /ui2/pgsecct SET title = @ls_s-titulo WHERE page_id = @c_pagina AND id = @ls_sec-id.

      " O texto do tile no catalogo (traduzivel em PROPMT; o valor base em PROPM)
      DATA(lv_parent) = |X-SAP-UI2-PAGE:{ c_cat }:{ ls_item-tile_id }|.
      LOOP AT VALUE string_table( ( |display_title_text\|{ ls_s-tile }| ) ( |display_subtitle_text\|{ ls_s-sub }| ) ) INTO DATA(lv_par).
        SPLIT lv_par AT '|' INTO DATA(lv_nome) DATA(lv_valor).
        " Dinamico: o campo VALUE dessas tabelas colide com a palavra VALUE na sintaxe estatica
        DATA(lv_set) = |value = '{ replace( val = lv_valor sub = `'` with = `''` occ = 0 ) }'|.
        DATA(lv_where) = |bag_parentid = '{ lv_parent }' AND bag_parentid2 = '{ c_cat }' AND bag_id = 'tileProperties' AND name = '{ lv_nome }'|.
        UPDATE ('/UI2/PB_C_PROPMT') SET (lv_set) WHERE (lv_where).
        DATA(lv_t) = sy-dbcnt.
        UPDATE ('/UI2/PB_C_PROPM') SET (lv_set) WHERE (lv_where).
        out->write( |  { lv_nome } = { lv_valor } (PROPMT { lv_t }, PROPM { sy-dbcnt })| ).
      ENDLOOP.
      out->write( |  agora: secao { ls_s-idx_novo } "{ ls_s-titulo }"| ).
    ENDLOOP.

    COMMIT WORK.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

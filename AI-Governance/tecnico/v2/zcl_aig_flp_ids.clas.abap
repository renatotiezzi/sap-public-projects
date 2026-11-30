CLASS zcl_aig_flp_ids DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: conserta os IDs da pagina ZAIG_GOVERNANCA que a ZCL_AIG_FLP_V2 e a ZCL_AIG_FLP_GR2
* criaram com { ou } (o create_uuid_c22 usa essas letras). O launchpad le { como binding do UI5 e a pagina inteira
* cai com "no closing braces found". Troca cada ID com { ou } por um ID novo sem essas letras, nas tabelas da pagina:
* /UI2/PGSECC e /UI2/PGSECCT (a secao), /UI2/PGSECAIC (a secao e o item) e /UI2/PGSECAITIC (o item).
* Roda quantas vezes quiser: sem ID com { ou }, nao faz nada.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_pagina TYPE string VALUE 'ZAIG_GOVERNANCA'.
    CLASS-METHODS id_limpo RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_flp_ids IMPLEMENTATION.
  METHOD id_limpo.
    DO 50 TIMES.
      TRY.
          rv = cl_system_uuid=>create_uuid_c22_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
      IF rv NA '{}'.
        RETURN.
      ENDIF.
    ENDDO.
    CLEAR rv.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA lv_n TYPE i.
    " As secoes
    SELECT id FROM /ui2/pgsecc WHERE page_id = @c_pagina INTO TABLE @DATA(lt_sec).
    LOOP AT lt_sec INTO DATA(ls_sec) WHERE id CA '{}'.
      DATA(lv_novo) = id_limpo( ).
      IF lv_novo IS INITIAL.
        out->write( `Nao gerou um ID limpo.` ).
        RETURN.
      ENDIF.
      UPDATE /ui2/pgsecc   SET id = @lv_novo WHERE page_id = @c_pagina AND id = @ls_sec-id.
      UPDATE /ui2/pgsecct  SET id = @lv_novo WHERE page_id = @c_pagina AND id = @ls_sec-id.
      UPDATE /ui2/pgsecaic SET section_id = @lv_novo WHERE page_id = @c_pagina AND section_id = @ls_sec-id.
      out->write( |Secao { ls_sec-id } -> { lv_novo }| ).
      lv_n += 1.
    ENDLOOP.
    " Os itens (os tiles)
    SELECT id FROM /ui2/pgsecaic WHERE page_id = @c_pagina INTO TABLE @DATA(lt_it).
    LOOP AT lt_it INTO DATA(ls_it) WHERE id CA '{}'.
      lv_novo = id_limpo( ).
      IF lv_novo IS INITIAL.
        out->write( `Nao gerou um ID limpo.` ).
        RETURN.
      ENDIF.
      UPDATE /ui2/pgsecaic   SET id = @lv_novo WHERE page_id = @c_pagina AND id = @ls_it-id.
      UPDATE /ui2/pgsecaitic SET id = @lv_novo WHERE page_id = @c_pagina AND id = @ls_it-id.
      out->write( |Item { ls_it-id } -> { lv_novo }| ).
      lv_n += 1.
    ENDLOOP.
    COMMIT WORK.
    " A conferencia: nenhum ID com { ou } sobra
    SELECT COUNT( * ) FROM /ui2/pgsecc WHERE page_id = @c_pagina AND ( id LIKE '%{%' OR id LIKE '%}%' ) INTO @DATA(lv_s).
    SELECT COUNT( * ) FROM /ui2/pgsecaic WHERE page_id = @c_pagina
      AND ( id LIKE '%{%' OR id LIKE '%}%' OR section_id LIKE '%{%' OR section_id LIKE '%}%' ) INTO @DATA(lv_i).
    SELECT COUNT( * ) FROM /ui2/pgsecaitic WHERE page_id = @c_pagina AND ( id LIKE '%{%' OR id LIKE '%}%' ) INTO @DATA(lv_r).
    out->write( |Trocados: { lv_n }. Sobram com chave: secoes { lv_s }, itens { lv_i }, referencias { lv_r }.| ).
    " O cache do launchpad
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Cache do launchpad invalidado.` ).
  ENDMETHOD.
ENDCLASS.

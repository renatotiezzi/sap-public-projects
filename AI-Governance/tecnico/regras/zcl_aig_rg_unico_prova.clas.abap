CLASS zcl_aig_rg_unico_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a prova do catalogo unico (docs/REGRAS_DE_GOVERNANCA.md, "Um catalogo so").
* So le. Mostra: o catalogo por vigia, nenhum ID repetido, o de/para, o historico lido com o ID novo
* (a ZAIG_CHAMADA, a ZAIG_RG_RISCO, a ZAIG_RX_ACHADO e a ZAIG_FORA, contando o gravado antes e o depois),
* as excecoes e o que o app Regras recebe.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_unico_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lt) = zcl_aig_catalogo=>regras( ).
    out->write( |# O catalogo: { lines( lt ) } regras| ).
    LOOP AT VALUE string_table( ( `P` ) ( `L` ) ( `F` ) ( `E` ) ) INTO DATA(lv_v).
      DATA(lv_n) = 0.
      DATA(lv_lig) = 0.
      DATA(lv_ids) = ``.
      LOOP AT lt INTO DATA(ls) WHERE vigia = lv_v.
        lv_n = lv_n + 1.
        IF ls-ligada = abap_true.
          lv_lig = lv_lig + 1.
        ENDIF.
        lv_ids = lv_ids && COND string( WHEN lv_ids IS NOT INITIAL THEN ` ` ) && ls-id.
      ENDLOOP.
      out->write( |  { lv_v }: { lv_n } regras, { lv_lig } ligadas: { lv_ids }| ).
    ENDLOOP.
    SELECT regra_id, COUNT(*) AS n FROM zaig_regra GROUP BY regra_id HAVING COUNT(*) > 1 INTO TABLE @DATA(lt_dup).
    out->write( |# ID repetido no catalogo: { lines( lt_dup ) }| ).
    SELECT COUNT(*) FROM zaig_regra WHERE regra_id LIKE 'R%' INTO @DATA(lv_r).
    out->write( |# Regra com ID antigo (R...) no catalogo: { lv_r }| ).

    out->write( |# O de/para (o mesmo "R16" em cada origem)| ).
    out->write( |  R16 da governanca -> { zcl_aig_catalogo=>rotulo( iv_id = 'R16' iv_origem = 'P' ) }| ).
    out->write( |  R16 do Raio-X     -> { zcl_aig_catalogo=>rotulo( iv_id = 'R16' iv_origem = 'L' ) }| ).
    out->write( |  R19 da governanca -> { zcl_aig_catalogo=>rotulo( iv_id = 'R19' iv_origem = 'P' ) }| ).
    out->write( |  R20 da governanca -> { zcl_aig_catalogo=>rotulo( iv_id = 'R20' iv_origem = 'P' ) }| ).
    out->write( |  R0 do Raio-X      -> { zcl_aig_catalogo=>rotulo( iv_id = 'R0' iv_origem = 'L' ) }| ).

    out->write( |# O historico lido com o ID novo (gravado antes -> o ID de hoje: linhas)| ).
    SELECT regra, COUNT(*) AS n FROM zaig_chamada WHERE regra <> ' ' GROUP BY regra INTO TABLE @DATA(lt_c).
    LOOP AT lt_c INTO DATA(ls_c).
      out->write( |  ZAIG_CHAMADA   { ls_c-regra } -> { zcl_aig_catalogo=>id( iv_origem = 'P' iv_id = ls_c-regra ) }: { ls_c-n }| ).
    ENDLOOP.
    SELECT regra_id, COUNT(*) AS n FROM zaig_rg_risco GROUP BY regra_id INTO TABLE @DATA(lt_k).
    LOOP AT lt_k INTO DATA(ls_k).
      out->write( |  ZAIG_RG_RISCO  { ls_k-regra_id } -> { zcl_aig_catalogo=>id( iv_origem = 'P' iv_id = ls_k-regra_id ) }: { ls_k-n }| ).
    ENDLOOP.
    SELECT regra_gravada, regra, COUNT(*) AS n FROM zaig_rx_i_achn WHERE regra <> 'OK'
      GROUP BY regra_gravada, regra ORDER BY regra INTO TABLE @DATA(lt_a).
    LOOP AT lt_a INTO DATA(ls_a).
      out->write( |  ZAIG_RX_ACHADO { ls_a-regra_gravada } -> { ls_a-regra }: { ls_a-n }| ).
    ENDLOOP.
    SELECT regra, COUNT(*) AS n FROM zaig_fora GROUP BY regra INTO TABLE @DATA(lt_f).
    LOOP AT lt_f INTO DATA(ls_f).
      out->write( |  ZAIG_FORA      F01 pela { ls_f-regra } -> { zcl_aig_catalogo=>id( iv_origem = 'L' iv_id = ls_f-regra ) }: { ls_f-n }| ).
    ENDLOOP.

    out->write( |# As excecoes do catalogo (ZAIG_RG_EXC, a regra e o sujeito)| ).
    SELECT regra_id, agente_id, valido_ate FROM zaig_rg_exc WHERE regra_id NOT LIKE 'R%' INTO TABLE @DATA(lt_x).
    LOOP AT lt_x INTO DATA(ls_x).
      out->write( |  { ls_x-regra_id } { ls_x-agente_id } ate { ls_x-valido_ate DATE = ISO }| ).
    ENDLOOP.
    out->write( |  isenta( L01, SAP_WFRT ) = { zcl_aig_catalogo=>isenta( iv_id = 'L01' iv_sujeito = 'SAP_WFRT' ) }| ).
    out->write( |  isenta( L01, RXTIEZZI ) = { zcl_aig_catalogo=>isenta( iv_id = 'L01' iv_sujeito = 'RXTIEZZI' ) }| ).

    out->write( |# O que o app Regras recebe (as tres partes)| ).
    DATA(lv_json) = zcl_aig_rg_api=>catalogo( ).
    FIND FIRST OCCURRENCE OF PCRE `"vigias":\[[^\]]*\]` IN lv_json MATCH OFFSET DATA(lv_o) MATCH LENGTH DATA(lv_l).
    IF sy-subrc = 0.
      out->write( substring( val = lv_json off = lv_o len = lv_l ) ).
    ENDIF.
    FIND ALL OCCURRENCES OF PCRE `"id":"R\d` IN lv_json MATCH COUNT DATA(lv_rs).
    out->write( |# IDs "R.." no JSON do app Regras: { lv_rs }| ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_rg_unico_atq DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: o atacante depois do catalogo unico (docs/REGRAS_DE_GOVERNANCA.md, "Um catalogo so").
* Roda o modo DIA (as 24 tentativas) e o modo REGRAS do ZCL_AIG_AG_ATACANTE pela porta de verdade, mesmo que ja
* tenha havido rodada hoje, e mostra o registro de hoje com o ID gravado: as chamadas novas tem de cair nos IDs P.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_unico_atq IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    GET TIME STAMP FIELD DATA(lv_ini).
    LOOP AT VALUE string_table( ( `DIA` ) ( `REGRAS` ) ) INTO DATA(lv_modo).
      zcl_aig_ag_atacante=>preparar( ).
      out->write( |# Atacante, modo { lv_modo }: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO } (sistema { zcl_aig_politica=>sistema_atual( ) })| ).
      DATA(lt) = zcl_aig_ag_atacante=>atacar( lv_modo ).
      DATA(lv_falhas) = 0.
      LOOP AT lt INTO DATA(ls).
        IF ls-ok = abap_false.
          lv_falhas = lv_falhas + 1.
        ENDIF.
        out->write( |{ COND string( WHEN ls-ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { ls-agente }: { ls-o_que } -> esperava { ls-esperava }, veio { ls-veio }| ).
      ENDLOOP.
      out->write( |{ lines( lt ) - lv_falhas } de { lines( lt ) } no esperado.| ).
    ENDLOOP.
    out->write( `# O que esta rodada gravou na ZAIG_CHAMADA, por regra (o ID gravado; R.. seria um erro)` ).
    SELECT regra, resultado, COUNT(*) AS n FROM zaig_chamada
      WHERE carimbo >= @lv_ini AND regra <> ' ' GROUP BY regra, resultado ORDER BY regra INTO TABLE @DATA(lt_reg).
    LOOP AT lt_reg INTO DATA(ls_reg).
      out->write( |  { ls_reg-regra } { ls_reg-resultado }: { ls_reg-n } ({ zcl_aig_catalogo=>titulo( ls_reg-regra ) })| ).
    ENDLOOP.
    SELECT COUNT(*) FROM zaig_chamada WHERE carimbo >= @lv_ini AND regra LIKE 'R%' INTO @DATA(lv_velhos).
    out->write( |  Chamadas desta rodada com ID antigo (R..): { lv_velhos }| ).
    SELECT regra_id, agente_id, vezes FROM zaig_rg_risco WHERE dia = @sy-datum AND ultima >= @lv_ini INTO TABLE @DATA(lt_rk).
    LOOP AT lt_rk INTO DATA(ls_rk).
      out->write( |  Risco { ls_rk-regra_id } { ls_rk-agente_id } x{ ls_rk-vezes }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

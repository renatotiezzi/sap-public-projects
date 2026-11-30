CLASS zcl_aig_rg_tirar_r20 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca, 25/11/2026: tira a R20 do catalogo e do estado (decisao do Renato). Uso unico.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.
CLASS zcl_aig_rg_tirar_r20 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls_log TYPE zaig_rg_log.
    DELETE FROM zaig_regra WHERE regra_id = 'R20'.
    out->write( |ZAIG_REGRA: { sy-dbcnt }| ).
    DELETE FROM zaig_rg_est WHERE regra_id = 'R20'.
    out->write( |ZAIG_RG_EST: { sy-dbcnt }| ).
    DELETE FROM zaig_rg_par WHERE regra_id = 'R20'.
    out->write( |ZAIG_RG_PAR: { sy-dbcnt }| ).
    DELETE FROM zaig_modelo_rg WHERE regra_id = 'R20'.
    out->write( |ZAIG_MODELO_RG: { sy-dbcnt }| ).
    DELETE FROM zaig_rg_exc WHERE regra_id = 'R20'.
    out->write( |ZAIG_RG_EXC: { sy-dbcnt }| ).
    TRY.
        ls_log-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
    ENDTRY.
    GET TIME STAMP FIELD ls_log-carimbo.
    ls_log-usuario = sy-uname.
    ls_log-regra_id = 'R20'.
    ls_log-acao = 'REMOVIDA'.
    ls_log-texto = 'A R20 saiu do catalogo, por decisao do Renato: regra que nao trava o MCP de ADT nao serve.'.
    INSERT zaig_rg_log FROM @ls_log.
    COMMIT WORK AND WAIT.
    SELECT COUNT(*) FROM zaig_rg_est WHERE ligada = 'X' INTO @DATA(lv_lig).
    SELECT COUNT(*) FROM zaig_regra INTO @DATA(lv_cat).
    out->write( |Catalogo: { lv_cat } regras; ligadas: { lv_lig }| ).
  ENDMETHOD.
ENDCLASS.

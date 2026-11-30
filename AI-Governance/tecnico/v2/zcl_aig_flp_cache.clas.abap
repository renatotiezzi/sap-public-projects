CLASS zcl_aig_flp_cache DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: so invalida os caches do launchpad, para a pagina ZAIG_GOVERNANCA mostrar os tiles novos.
* Separada da ZCL_AIG_FLP_V2 para ser rodada sozinha, sem regravar o catalogo e a pagina.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_flp_cache IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

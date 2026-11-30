CLASS zcl_aig_apps_indice DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (F5; substitui a ZCL_AIG_UI5_INDICE, que caia com HTTP 500): recalcula o indice de apps UI5 (o cache que o navegador usa) dos apps do
* produto, depois de um deploy. Sem isso, o app atualizado abre com o manifest e os textos antigos.
* A lista do relatorio vai para a memoria (sem isso, a saida de tela quebra a chamada, DYNPRO_SEND_IN_BACKGROUND);
* os cinco apps da area Governanca de IA; e os caches do launchpad no fim.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_apps_indice IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT VALUE string_table( ( `ZAIG_CENTRAL` ) ( `ZAIG_GUARDRAILS` ) ( `ZAIG_VISAO` ) ( `ZAIG_INVEST` )
                                ( `ZRIEVO_RAIOXA` ) ) INTO DATA(lv_app).
      SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = lv_app
             EXPORTING LIST TO MEMORY AND RETURN.
      CALL FUNCTION 'LIST_FREE_MEMORY'.
      out->write( |{ lv_app }: indice recalculado| ).
    ENDLOOP.
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

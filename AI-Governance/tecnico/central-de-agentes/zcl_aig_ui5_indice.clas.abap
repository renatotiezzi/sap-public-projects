CLASS zcl_aig_ui5_indice DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 24/11/2026: recalcula o indice de apps UI5 (o cache que o navegador usa) so dos apps do
* produto, depois de um deploy. Sem isso, o app atualizado abre com o manifest e os textos antigos.
* E a /UI5/APP_INDEX_CALCULATE na aba "um app", rodada para cada app. 25/11/2026: os seis apps do produto.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_ui5_indice IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT VALUE string_table( ( `ZAIG_CENTRAL` ) ( `ZAIG_GUARDRAILS` ) ( `ZAIG_INVEST` ) ( `ZAIG_VISAO` )
                                     ( `ZAIG_MONITOR` ) ( `ZAIG_REGRAS` ) ( `ZRIEVO_RAIOXA` ) ) INTO DATA(lv_app).
      SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = lv_app
             AND RETURN.
      out->write( |{ lv_app }: indice recalculado| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_modelo_migrar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (aprovação 2.8): o "ativo" do modelo sai da ZAIG_RG_MODELO (de fábrica, classe S) e vai
* para a ZAIG_MODELO_EST (configuração do cliente, classe C). Esta classe copia o estado de hoje, uma vez, só onde a
* configuração ainda não tem a linha. Rodar de novo não muda nada. A ZAIG_RG_MODELO não é alterada.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_modelo_migrar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT modelo_id, ativo, ativado_por, ativado_em FROM zaig_rg_modelo INTO TABLE @DATA(lt_m).
    SELECT modelo_id FROM zaig_modelo_est INTO TABLE @DATA(lt_ja).
    DATA lv_n TYPE i.
    LOOP AT lt_m INTO DATA(ls).
      IF line_exists( lt_ja[ modelo_id = ls-modelo_id ] ).
        CONTINUE.
      ENDIF.
      INSERT zaig_modelo_est FROM @( VALUE #( modelo_id = ls-modelo_id ativo = ls-ativo
                                              ativado_por = ls-ativado_por ativado_em = ls-ativado_em ) ).
      lv_n = lv_n + 1.
      out->write( |{ ls-modelo_id }: ativo = { COND string( WHEN ls-ativo = abap_true THEN `sim` ELSE `não` ) }| ).
    ENDLOOP.
    COMMIT WORK.
    SELECT COUNT(*) FROM zaig_modelo_est INTO @DATA(lv_tot).
    out->write( |Copiados { lv_n }; a ZAIG_MODELO_EST tem { lv_tot } de { lines( lt_m ) } modelos.| ).
  ENDMETHOD.
ENDCLASS.

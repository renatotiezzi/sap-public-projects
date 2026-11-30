CLASS zcl_aig_regra_p03 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P03 Validade de no máximo 12 meses (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p03 IMPLEMENTATION.
  METHOD id.
    rv = 'P03'.
  ENDMETHOD.

  METHOD aplicar.
    DATA(lv_meses) = CONV i( io->par( iv_regra = id( ) iv_nome = `MESES` ) ).
    IF lv_meses > 0 AND ( io->agente-valido_ate IS INITIAL OR io->agente-valido_ate - sy-datum > lv_meses * 31 ).
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |a validade da IA passa de { lv_meses } meses.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

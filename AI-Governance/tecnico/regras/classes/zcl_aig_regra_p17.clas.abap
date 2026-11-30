CLASS zcl_aig_regra_p17 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P17 Fora do expediente, só com liberação (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p17 IMPLEMENTATION.
  METHOD id.
    rv = 'P17'.
  ENDMETHOD.

  METHOD aplicar.
    DATA(lv_de)  = CONV t( io->par( iv_regra = id( ) iv_nome = `DE` ) ).
    DATA(lv_ate) = CONV t( io->par( iv_regra = id( ) iv_nome = `ATE` ) ).
    IF zcl_aig_rg_contexto=>dentro( iv_de = lv_de iv_ate = lv_ate iv_agora = io->hora ) = abap_false.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |chamou às { zcl_aig_rg_contexto=>hhmm( io->hora ) }; o expediente é das {
                 zcl_aig_rg_contexto=>hhmm( lv_de ) } às { zcl_aig_rg_contexto=>hhmm( lv_ate ) }.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_regra_p11 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P11 No máximo 500 linhas por chamada (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p11 IMPLEMENTATION.
  METHOD id.
    rv = 'P11'.
  ENDMETHOD.

  METHOD aplicar.
    DATA(lv_max) = CONV i( io->par( iv_regra = id( ) iv_nome = `LINHAS` ) ).
    IF lv_max > 0 AND io->linhas > lv_max.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |pediu { io->linhas } linhas; o teto é { lv_max } por chamada.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

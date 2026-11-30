CLASS zcl_aig_regra_p16 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P16 Teto de chamadas por dia e por hora (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p16 IMPLEMENTATION.
  METHOD id.
    rv = 'P16'.
  ENDMETHOD.

  METHOD aplicar.
    DATA(lv_dia)  = CONV i( io->par( iv_regra = id( ) iv_nome = `DIA` ) ).
    DATA(lv_hora) = CONV i( io->par( iv_regra = id( ) iv_nome = `HORA` ) ).
    IF lv_dia > 0.
      DATA(lv_hoje) = io->chamadas( 0 ).
      IF lv_hoje >= lv_dia.
        io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |já foram { lv_hoje } chamadas hoje; o teto é { lv_dia } por dia.| ).
        RETURN.
      ENDIF.
    ENDIF.
    IF lv_hora > 0.
      DATA(lv_ult) = io->chamadas( 3600 ).
      IF lv_ult >= lv_hora.
        io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |já foram { lv_ult } chamadas na última hora; o teto é { lv_hora }.| ).
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

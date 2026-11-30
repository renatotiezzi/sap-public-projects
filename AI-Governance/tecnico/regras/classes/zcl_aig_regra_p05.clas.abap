CLASS zcl_aig_regra_p05 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P05 Em produção, só leitura e só no horário comercial (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p05 IMPLEMENTATION.
  METHOD id.
    rv = 'P05'.
  ENDMETHOD.

  METHOD aplicar.
    IF zcl_aig_rg_contexto=>na_lista( iv_nome = io->sistema iv_lista = io->par( iv_regra = id( ) iv_nome = `SISTEMAS` ) ) = abap_true
       AND zcl_aig_rg_contexto=>dentro( iv_de  = CONV t( io->par( iv_regra = id( ) iv_nome = `DE` ) )
                                        iv_ate = CONV t( io->par( iv_regra = id( ) iv_nome = `ATE` ) ) iv_agora = io->hora ) = abap_false.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |em { io->sistema } a IA só entra no horário comercial.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_regra_p04 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P04 IA não entra em produção, a não ser as liberadas uma a uma (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p04 IMPLEMENTATION.
  METHOD id.
    rv = 'P04'.
  ENDMETHOD.

  METHOD aplicar.
    IF zcl_aig_rg_contexto=>na_lista( iv_nome = io->sistema iv_lista = io->par( iv_regra = id( ) iv_nome = `SISTEMAS` ) ) = abap_true.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |este sistema é { io->sistema }, e IA não entra aqui sem ser liberada uma a uma.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

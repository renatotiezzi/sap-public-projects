CLASS zcl_aig_regra_p01 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P01 Só entra IA cadastrada, com dono e dentro da validade (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p01 IMPLEMENTATION.
  METHOD id.
    rv = 'P01'.
  ENDMETHOD.

  METHOD aplicar.
    " A IA sem dono nao entra
    DATA(lv_dono) = condense( CONV string( io->agente-dono ) ).
    IF lv_dono IS INITIAL.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |a IA { io->agente-agente_id } não tem dono cadastrado.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

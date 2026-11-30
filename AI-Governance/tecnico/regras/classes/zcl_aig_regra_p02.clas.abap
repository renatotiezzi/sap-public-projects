CLASS zcl_aig_regra_p02 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P02 Cada IA com o seu usuário técnico (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.

    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p02 IMPLEMENTATION.
  METHOD id.
    rv = 'P02'.
  ENDMETHOD.

  METHOD aplicar.
    " O usuario SAP de mais de uma IA: o log nao separa quem fez o que; senao, o usuario de pessoa
    DATA(lv_irmas) = io->ias_do_usuario( ).
    IF lv_irmas > 1.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |o usuário { io->agente-usuario } é de { lv_irmas } IAs: o log não separa quem fez o quê.| ).
      RETURN.
    ENDIF.
    DATA(lv_tipo) = io->tipo_do_usuario( ).
    DATA(lv_tipos) = io->par( iv_regra = id( ) iv_nome = `TIPOS` ).
    IF lv_tipo IS NOT INITIAL AND lv_tipos IS NOT INITIAL
       AND zcl_aig_rg_contexto=>na_lista( iv_nome = lv_tipo iv_lista = lv_tipos ) = abap_false.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |o usuário { io->agente-usuario } é do tipo { lv_tipo } (de pessoa), não técnico.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

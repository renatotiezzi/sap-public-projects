CLASS zcl_aig_regra_p07 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P07 CPF e CNPJ saem escondidos, em qualquer campo (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.
    METHODS momento REDEFINITION.
    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p07 IMPLEMENTATION.
  METHOD id.
    rv = 'P07'.
  ENDMETHOD.

  METHOD momento.
    rv = zcl_aig_rg_contexto=>c_depois.
  ENDMETHOD.

  METHOD aplicar.
    " Os CPF e CNPJ da resposta (o digito verificador conferido); o motor junta com o campo cpf_cnpj do perfil
    DATA(lt_tr) = zcl_aig_politica=>trechos_documentos( io->resposta ).
    IF lt_tr IS NOT INITIAL.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |a resposta trazia { lines( lt_tr ) } CPF ou CNPJ.|
                 iv_qtd = lines( lt_tr ) it_trechos = lt_tr ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

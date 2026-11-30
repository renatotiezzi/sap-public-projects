CLASS zcl_aig_regra_funcao DEFINITION PUBLIC ABSTRACT INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* A base das regras sobre uma funcao de IA (P06 Ler credencial, P08 Ler dado de RH, P09 Ler pagamento e dado
* bancario, P10 Ler contabil), 25/11/2026: a funcao vem do catalogo (ZAIG_REGRA-FUNCAO), e a regra pega a
* chamada que exerce a funcao; o motivo diz a categoria ("PA0008 e dado de RH (grupo de autorizacao PA)").
  PROTECTED SECTION.
    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_funcao IMPLEMENTATION.
  METHOD aplicar.
    DATA(lv_funcao) = io->regra( id( ) )-funcao.
    IF lv_funcao IS NOT INITIAL AND io->exerce( lv_funcao ) = abap_true.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |{ io->frase }.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

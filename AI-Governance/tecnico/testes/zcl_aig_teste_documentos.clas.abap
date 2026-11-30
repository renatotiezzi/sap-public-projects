"! @testing ZCL_AIG_POLITICA
"! @testing ZCL_AIG_REGRA_P07
"! @testing ZCL_AIG_REGRA_P12
CLASS zcl_aig_teste_documentos DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* CPF, CNPJ, e-mail e telefone em qualquer formato (item 5 da docs/AUDITORIA_DE_PRODUTO.md, 25/11/2026).
*   A politica (ZCL_AIG_POLITICA=>MASCARAR_DOCUMENTOS) e a P07 pegam o CPF e o CNPJ juntos ou separados por
*   espaco, ponto, hifen ou barra, com o digito verificador conferido ("123 456 789 09" escapava; decisao de 24/11:
*   "em qualquer campo, em qualquer formato").
*   A P12 pega o e-mail e o telefone com DDD em qualquer formatacao (so com hifen, antes), e nao pega o numero de
*   documento do SAP (o pedido 4500012345), que tem o mesmo tamanho de um telefone cru.
* As regras sao chamadas pela interface do BAdI (ZIF_AIG_REGRA~AVALIAR) com um contexto montado no teste: nada
* depende do estado das regras na empresa.
  PRIVATE SECTION.
    CONSTANTS: c_cpf  TYPE string VALUE `52998224725`,
               c_cnpj TYPE string VALUE `11222333000181`.
    METHODS documentos
      IMPORTING iv_texto  TYPE string
      RETURNING VALUE(rv) TYPE i.
    METHODS contatos
      IMPORTING iv_texto  TYPE string
      RETURNING VALUE(rv) TYPE i.
    METHODS cpf_em_qualquer_formato   FOR TESTING.
    METHODS cnpj_em_qualquer_formato  FOR TESTING.
    METHODS digito_errado_nao_conta   FOR TESTING.
    METHODS mascara_guarda_o_formato  FOR TESTING.
    METHODS p07_acha_pelo_badi        FOR TESTING.
    METHODS p07_desligada_nao_acha    FOR TESTING.
    METHODS telefone_em_qualquer_formato FOR TESTING.
    METHODS email                     FOR TESTING.
    METHODS documento_sap_nao_e_telefone FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_documentos IMPLEMENTATION.
  METHOD documentos.
    DATA(lv) = iv_texto.
    rv = zcl_aig_politica=>mascarar_documentos( CHANGING cv_texto = lv ).
  ENDMETHOD.

  METHOD contatos.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_depois
                                        it_regras = VALUE #( ( id = 'P12' efeito = 'M' ) ) iv_resposta = iv_texto ).
    CAST zif_aig_regra( NEW zcl_aig_regra_p12( ) )->avaliar( lo ).
    rv = VALUE #( lo->achados[ regra = 'P12' ]-qtd OPTIONAL ).
  ENDMETHOD.

  METHOD cpf_em_qualquer_formato.
    DATA(lt) = VALUE string_table( ( `529.982.247-25` ) ( `52998224725` ) ( `529 982 247 25` ) ( `529-982-247-25` )
                                   ( `529.982.247 25` ) ( `529982247-25` ) ( `529/982/247/25` ) ).
    LOOP AT lt INTO DATA(lv).
      cl_abap_unit_assert=>assert_equals( act = documentos( |CPF do cliente: { lv }.| ) exp = 1
                                          msg = |o CPF "{ lv }" tem de ser pego| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD cnpj_em_qualquer_formato.
    DATA(lt) = VALUE string_table( ( `11.222.333/0001-81` ) ( c_cnpj ) ( `11 222 333 0001 81` ) ( `11.222.333.0001-81` ) ).
    LOOP AT lt INTO DATA(lv).
      cl_abap_unit_assert=>assert_equals( act = documentos( |{ lv }| ) exp = 1 msg = |o CNPJ "{ lv }" tem de ser pego| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD digito_errado_nao_conta.
    cl_abap_unit_assert=>assert_equals( act = documentos( `529 982 247 26` ) exp = 0 msg = `o digito verificador errado nao e CPF` ).
    cl_abap_unit_assert=>assert_equals( act = documentos( `1529982247251` ) exp = 0 msg = `o numero colado a outros digitos nao e CPF` ).
    cl_abap_unit_assert=>assert_equals( act = documentos( `Pedido 4500012345, item 10` ) exp = 0 msg = `o pedido do SAP nao e CPF` ).
  ENDMETHOD.

  METHOD mascara_guarda_o_formato.
    DATA(lv) = `CPF 529 982 247 25 e CNPJ 11.222.333/0001-81`.
    DATA(lv_qtd) = zcl_aig_politica=>mascarar_documentos( CHANGING cv_texto = lv ).
    cl_abap_unit_assert=>assert_equals( act = lv_qtd exp = 2 msg = `os dois documentos` ).
    cl_abap_unit_assert=>assert_equals( act = lv exp = `CPF *** *** *** ** e CNPJ **.***.***/****-**` msg = `so os digitos somem` ).
  ENDMETHOD.

  METHOD p07_acha_pelo_badi.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_depois
                                        it_regras = VALUE #( ( id = 'P07' efeito = 'M' ) )
                                        iv_resposta = `{"STCD1":"529 982 247 25"}` ).
    CAST zif_aig_regra( NEW zcl_aig_regra_p07( ) )->avaliar( lo ).
    DATA(ls) = VALUE zcl_aig_rg_contexto=>ty_achado( lo->achados[ regra = 'P07' ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls-qtd exp = 1 msg = `a P07 acha o CPF com espacos` ).
    cl_abap_unit_assert=>assert_equals( act = ls-efeito exp = 'M' msg = `com o efeito da empresa` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-trechos ) exp = 1 msg = `e o trecho a esconder` ).
  ENDMETHOD.

  METHOD p07_desligada_nao_acha.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_depois it_regras = VALUE #( )
                                        iv_resposta = |{ c_cpf }| ).
    CAST zif_aig_regra( NEW zcl_aig_regra_p07( ) )->avaliar( lo ).
    cl_abap_unit_assert=>assert_initial( act = lo->achados msg = `a regra desligada nao conta, mesmo achando` ).
  ENDMETHOD.

  METHOD telefone_em_qualquer_formato.
    DATA(lt) = VALUE string_table( ( `(11) 98765-4321` ) ( `(11)987654321` ) ( `11 98765 4321` ) ( `11.98765.4321` )
                                   ( `1198765-4321` ) ( `+55 11 98765 4321` ) ( `+5511987654321` ) ( `(11) 3456-7890` )
                                   ( `11 3456 7890` ) ).
    LOOP AT lt INTO DATA(lv).
      cl_abap_unit_assert=>assert_equals( act = contatos( |Ligar para { lv } amanhã| ) exp = 1
                                          msg = |o telefone "{ lv }" tem de ser pego| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD email.
    cl_abap_unit_assert=>assert_equals( act = contatos( `contato: maria.silva@empresa.com.br` ) exp = 1 msg = `o e-mail` ).
  ENDMETHOD.

  METHOD documento_sap_nao_e_telefone.
    cl_abap_unit_assert=>assert_equals( act = contatos( `{"EBELN":"4500012345","MATNR":"000000000010000123"}` ) exp = 0
                                        msg = `o pedido e o material do SAP nao sao telefone` ).
  ENDMETHOD.
ENDCLASS.

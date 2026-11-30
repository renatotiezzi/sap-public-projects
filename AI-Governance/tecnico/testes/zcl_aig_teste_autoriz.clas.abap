"! @testing ZCL_AIG_RG_API
"! @testing ZCL_AIG_GR_API
"! @testing ZCL_AIG_GOV
CLASS zcl_aig_teste_autoriz DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes da autorizacao das APIs de Regras (ZCL_AIG_RG_API) e de Guardrails (ZCL_AIG_GR_API), 25/11/2026
* (item 3 da docs/AUDITORIA_DE_PRODUTO.md): ver pede S_ADMI_FCD AUDD; mudar pede AUDA, como a Central (RAP).
*   Regras: ligar, efeito, parametros, excecao, modelo, criar, apagar, excecao de categoria e funcao gravam; o
*   montar do assistente so calcula. Guardrails: salvar, config e apagar gravam; montar e simular so calculam.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
* A autorizacao do usuario e trocada pelo duble de AUTHORITY-CHECK do ABAP Unit: nada depende de quem roda.
* Desde 27/11/2026 (P1): o ZAIG_GOV (VER, CASO, PEND, CONF) vale primeiro; o S_ADMI_FCD fica como transicao.
  PRIVATE SECTION.
    METHODS so_com
      IMPORTING iv_valor TYPE string.
    METHODS regras_rotas_que_gravam   FOR TESTING.
    METHODS guardrails_rotas_que_gravam FOR TESTING.
    METHODS get_nunca_grava           FOR TESTING.
    METHODS audd_ve_nao_muda          FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS auda_muda                 FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS sem_nada                  FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS so_gov
      IMPORTING it_valores TYPE string_table.
    METHODS gov_olha_ve_nao_muda      FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS gov_investiga_decide      FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS gov_configura_muda        FOR TESTING RAISING cx_abap_auth_check_exception.
ENDCLASS.

CLASS zcl_aig_teste_autoriz IMPLEMENTATION.
  METHOD so_com.
    " O usuario do teste passa a ter so este valor de S_ADMI_FCD (vazio = nenhuma autorizacao)
    DATA lt_auth TYPE cl_aunit_auth_check_types_def=>role_auth_objects.
    IF iv_valor IS NOT INITIAL.
      lt_auth = VALUE #( ( object = 'S_ADMI_FCD'
                           authorizations = VALUE #( ( VALUE #( ( fieldname = 'S_ADMI_FCD'
                                                                  fieldvalues = VALUE #( ( lower_value = iv_valor ) ) ) ) ) ) ) ).
    ENDIF.
    cl_aunit_authority_check=>get_controller( )->restrict_authorizations_to(
      cl_aunit_authority_check=>create_auth_object_set( VALUE #( ( role_authorizations = lt_auth ) ) ) ).
  ENDMETHOD.

  METHOD regras_rotas_que_gravam.
    DATA(lt) = VALUE string_table( ( `ligar` ) ( `efeito` ) ( `parametros` ) ( `excecao` ) ( `modelo` ) ( `criar` )
                                   ( `apagar` ) ( `excecao_categoria` ) ( `funcao` ) ).
    LOOP AT lt INTO DATA(lv).
      cl_abap_unit_assert=>assert_true( act = zcl_aig_rg_api=>muda( iv_metodo = `POST` iv_rota = lv )
                                        msg = |Regras: POST { lv } grava e pede AUDA| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>muda( iv_metodo = `POST` iv_rota = `montar` )
                                       msg = `Regras: o montar so calcula e segue com AUDD` ).
  ENDMETHOD.

  METHOD guardrails_rotas_que_gravam.
    DATA(lt) = VALUE string_table( ( `salvar` ) ( `config` ) ( `apagar` ) ).
    LOOP AT lt INTO DATA(lv).
      cl_abap_unit_assert=>assert_true( act = zcl_aig_gr_api=>muda( iv_metodo = `POST` iv_rota = lv )
                                        msg = |Guardrails: POST { lv } grava e pede AUDA| ).
    ENDLOOP.
    lt = VALUE #( ( `montar` ) ( `simular` ) ).
    LOOP AT lt INTO lv.
      cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>muda( iv_metodo = `POST` iv_rota = lv )
                                         msg = |Guardrails: o { lv } so calcula e segue com AUDD| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD get_nunca_grava.
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>muda( iv_metodo = `GET` iv_rota = `apagar` ) msg = `Regras: GET nunca grava` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>muda( iv_metodo = `GET` iv_rota = `salvar` ) msg = `Guardrails: GET nunca grava` ).
  ENDMETHOD.

  METHOD audd_ve_nao_muda.
    so_com( `AUDD` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_rg_api=>pode_ler( ) msg = `Regras: AUDD ve` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Regras: AUDD nao muda (a regressao da auditoria)` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gr_api=>pode_ler( ) msg = `Guardrails: AUDD ve` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>pode_mudar( ) msg = `Guardrails: AUDD nao muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gov=>pode( `PEND` ) msg = `AUDD nao trata pendencia (a pendencia ja pedia AUDA)` ).
  ENDMETHOD.

  METHOD auda_muda.
    so_com( `AUDA` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Regras: AUDA muda` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gr_api=>pode_mudar( ) msg = `Guardrails: AUDA muda` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gov=>pode( `PEND` ) msg = `AUDA trata pendencia (a transicao do RAP)` ).
  ENDMETHOD.

  METHOD sem_nada.
    so_com( `` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>pode_ler( ) msg = `Regras: sem S_ADMI_FCD nao ve` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Regras: sem S_ADMI_FCD nao muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>pode_ler( ) msg = `Guardrails: sem S_ADMI_FCD nao ve` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>pode_mudar( ) msg = `Guardrails: sem S_ADMI_FCD nao muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gov=>pode( `CASO` ) msg = `Sem nada nao decide caso` ).
  ENDMETHOD.

  METHOD so_gov.
    " O usuario do teste passa a ter so estes valores de ZAIG_GOV ZAIG_ACAO, e nenhum S_ADMI_FCD
    DATA(lt_auth) = VALUE cl_aunit_auth_check_types_def=>role_auth_objects(
      ( object = 'ZAIG_GOV'
        authorizations = VALUE #( ( VALUE #( ( fieldname = 'ZAIG_ACAO'
                                               fieldvalues = VALUE #( FOR v IN it_valores ( lower_value = v ) ) ) ) ) ) ) ).
    cl_aunit_authority_check=>get_controller( )->restrict_authorizations_to(
      cl_aunit_authority_check=>create_auth_object_set( VALUE #( ( role_authorizations = lt_auth ) ) ) ).
  ENDMETHOD.

  METHOD gov_olha_ve_nao_muda.
    " O papel ZAIG_GOV_OLHA
    so_gov( VALUE #( ( `VER` ) ) ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_rg_api=>pode_ler( ) msg = `Regras: VER ve` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gr_api=>pode_ler( ) msg = `Guardrails: VER ve` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_mon_api=>pode_ler( ) msg = `Monitor: VER ve` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Regras: VER nao muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gr_api=>pode_mudar( ) msg = `Guardrails: VER nao muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gov=>pode( `CASO` ) msg = `VER nao decide caso` ).
  ENDMETHOD.

  METHOD gov_investiga_decide.
    " O papel ZAIG_GOV_INVESTIGA
    so_gov( VALUE #( ( `VER` ) ( `CASO` ) ( `PEND` ) ) ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gov=>pode( `CASO` ) msg = `Investiga decide caso` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gov=>pode( `PEND` ) msg = `Investiga trata pendencia` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Investiga nao muda regra` ).
  ENDMETHOD.

  METHOD gov_configura_muda.
    " O papel ZAIG_GOV_CONFIGURA
    so_gov( VALUE #( ( `VER` ) ( `CONF` ) ) ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_rg_api=>pode_mudar( ) msg = `Regras: CONF muda` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_gr_api=>pode_mudar( ) msg = `Guardrails: CONF muda` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_gov=>pode( `CASO` ) msg = `Configura nao decide caso` ).
  ENDMETHOD.
ENDCLASS.

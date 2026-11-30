"! @testing ZCL_AIG_PORTA
"! @testing ZCL_AIG_REGRAS
*"* Os testes da porta (o include de testes da ZCL_AIG_PORTA, com os IDs P) numa classe de teste global, 25/11/2026
*"* (funcional/EF_MOTOR_DE_REGRAS.md, CA01): o include esta preso numa reserva do Speed Up e ainda tem os IDs R; esta
*"* classe roda os mesmos 29 casos sobre o motor por classe. Sem TEST-INJECTION fora do include, o c01 so confere a
*"* licenca valida; o caso sem licenca fica no include.
*"* A porta da Central de Agentes: as conferencias (as 10 primeiras e as regras gerais da politica de 25/11), cada uma com um caso que passa e um que barra.
*"* As tabelas da Central e a T001 sao dubles (ABAP SQL test double): nada e gravado no banco.
*"* A licenca e trocada pela TEST-SEAM; a autorizacao do SAP pelo duble de AUTHORITY-CHECK do ABAP Unit.
*"* 25/11/2026: as regras de governanca (r01 a r10): cada uma ligada so no teste que a prova; sem regra ligada,
*"* a porta se comporta como antes (os casos c01 a c16).
*"* 25/11/2026, categorias e funcoes: o acesso do teste e a funcao Ler configuracao (a T001); a categoria de cada
*"* tabela do teste vem da excecao (o duble da ZAIG_CAT_EXC), para o teste nao depender do dicionario. O que o
*"* acesso nao libera volta CATEGORIA_FORA_DO_ACESSO; P06, P08, P09 e P10 olham a funcao; a regra da empresa e
*"* funcao, combinacao de duas funcoes (r11) e a IA (r12).
CLASS zcl_aig_teste_porta DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PUBLIC SECTION.
    CLASS-DATA gv_licenca TYPE abap_bool.
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.
    METHODS chamar
      IMPORTING iv_ferramenta  TYPE string DEFAULT `sap_ler_tabela`
                iv_tabela      TYPE string DEFAULT `T001`
      RETURNING VALUE(rv_corpo) TYPE string.
    METHODS passa
      IMPORTING iv_corpo TYPE string
                iv_onde  TYPE string.
    METHODS barra
      IMPORTING iv_corpo  TYPE string
                iv_motivo TYPE string.
    METHODS c01_licenca      FOR TESTING.
    METHODS c02_e_agente     FOR TESTING.
    METHODS c03_estado       FOR TESTING.
    METHODS c04_validade     FOR TESTING.
    METHODS c05_perfil       FOR TESTING.
    METHODS c06_ferramenta   FOR TESTING.
    METHODS c07_horario      FOR TESTING.
    METHODS c08_alvo         FOR TESTING.
    METHODS c09_orcamento    FOR TESTING.
    METHODS c10_autorizacao  FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS registro_grava_o_motivo FOR TESTING.
    METHODS c11_sistema      FOR TESTING.
    METHODS c12_limite_dia   FOR TESTING.
    METHODS c13_cpf_mascara  FOR TESTING.
    METHODS c14_cpf_barra    FOR TESTING.
    METHODS c15_horario_pol  FOR TESTING.
    METHODS c16_simulador    FOR TESTING.
    METHODS ligar
      IMPORTING iv_id     TYPE zaig_regra-regra_id
                iv_efeito TYPE c
                iv_params TYPE string OPTIONAL
                iv_funcao TYPE string OPTIONAL.
    METHODS r01_tabela_proibida FOR TESTING.
    METHODS r02_desligada_vale_o_acesso FOR TESTING.
    METHODS r03_excecao      FOR TESTING.
    METHODS r04_alerta_passa FOR TESTING.
    METHODS r05_volume       FOR TESTING.
    METHODS r06_insiste_suspende FOR TESTING.
    METHODS r07_cpf_pela_regra FOR TESTING.
    METHODS r08_regra_da_empresa FOR TESTING.
    METHODS r09_simulador    FOR TESTING.
    METHODS r10_linhas       FOR TESTING.
    METHODS r11_combinacao   FOR TESTING.
    METHODS r12_regra_da_ia  FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_porta IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_AGENTE' ) ( 'ZAIG_PERMIS' ) ( 'ZAIG_FERRAM' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_FORA' )
      ( 'ZAIG_CONFIG' ) ( 'T001' ) ( 'ZAIG_PERFIL' )
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_EXC' ) ( 'ZAIG_RG_EMP' )
      ( 'ZAIG_RG_RISCO' ) ( 'USR02' )
      ( 'ZAIG_FUNCAO' ) ( 'ZAIG_PERF_FUN' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' ) ( 'ZAIG_CATEG' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lt_agente TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    DATA lt_permis TYPE STANDARD TABLE OF zaig_permis WITH EMPTY KEY.
    DATA lt_ferram TYPE STANDARD TABLE OF zaig_ferram WITH EMPTY KEY.
    DATA lt_t001   TYPE STANDARD TABLE OF t001 WITH EMPTY KEY.
    DATA lt_perfil TYPE STANDARD TABLE OF zaig_perfil WITH EMPTY KEY.
    go_env->clear_doubles( ).
    gv_licenca = abap_true.
    lt_agente = VALUE #( ( agente_id = 'AG-UNIT' nome = 'Agente do teste' usuario = sy-uname
                           perfil_id = 'P-UNIT' estado = 'A' valido_ate = sy-datum + 30 ) ).
    lt_permis = VALUE #( ( perfil_id = 'P-UNIT' ferramenta = 'sap_ler_tabela'
                           max_linhas = 10 chamadas_hora = 50 ) ).
    lt_ferram = VALUE #( ( ferramenta = 'sap_ler_tabela' titulo = 'Ler tabela' tipo = 'L'
                           implementacao = 'LER_TABELA' ativa = 'X' )
                         ( ferramenta = 'sap_ler_fonte' titulo = 'Ler fonte' tipo = 'L'
                           implementacao = 'LER_FONTE' ativa = 'X' ) ).
    lt_t001 = VALUE #( ( mandt = sy-mandt bukrs = 'ZU01' butxt = 'Empresa do teste' land1 = 'BR' ) ).
    go_env->insert_test_data( lt_agente ).
    go_env->insert_test_data( lt_permis ).
    go_env->insert_test_data( lt_ferram ).
    go_env->insert_test_data( lt_t001 ).
    lt_perfil = VALUE #( ( perfil_id = 'P-UNIT' nome = 'Politica do teste' ) ).
    go_env->insert_test_data( lt_perfil ).
    " O acesso por funcao e a categoria de cada tabela do teste (a excecao ganha de todo criterio)
    DATA(lt_fun) = zcl_aig_funcao=>fabrica( ).
    go_env->insert_test_data( lt_fun ).
    DATA lt_pf TYPE STANDARD TABLE OF zaig_perf_fun WITH EMPTY KEY.
    lt_pf = VALUE #( ( perfil_id = 'P-UNIT' funcao_id = 'LER_CONFIG' ) ).
    go_env->insert_test_data( lt_pf ).
    DATA lt_exc_cat TYPE STANDARD TABLE OF zaig_cat_exc WITH EMPTY KEY.
    lt_exc_cat = VALUE #( ( objeto = 'T001' categoria = 'CODIGO' motivo = 'teste' )
                          ( objeto = 'USR02' categoria = 'CREDENCIAL' motivo = 'teste' )
                          ( objeto = 'BSEG' categoria = 'CONTABIL' motivo = 'teste' )
                          ( objeto = 'PA0008' categoria = 'RH' motivo = 'teste' )
                          ( objeto = 'MARA' categoria = 'CADASTRO' motivo = 'teste' ) ).
    go_env->insert_test_data( lt_exc_cat ).
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
  ENDMETHOD.

  METHOD teardown.
    cl_aunit_authority_check=>get_controller( )->reset( ).
  ENDMETHOD.

  METHOD chamar.
    rv_corpo = zcl_aig_porta=>processar(
      `{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"` && iv_ferramenta
      && `","arguments":{"tabela":"` && iv_tabela && `","nome":"` && iv_tabela
      && `","campos":["BUKRS","BUTXT"],"max_linhas":5}}}` )-corpo.
  ENDMETHOD.

  METHOD passa.
    cl_abap_unit_assert=>assert_char_cp( act = iv_corpo exp = `*"isError":false*`
                                         msg = |{ iv_onde }: devia passar e voltou { iv_corpo }| ).
  ENDMETHOD.

  METHOD barra.
    cl_abap_unit_assert=>assert_char_cp( act = iv_corpo exp = |*{ iv_motivo }*|
                                         msg = |devia barrar com { iv_motivo } e voltou { iv_corpo }| ).
  ENDMETHOD.

  METHOD c01_licenca.
    " Na classe de teste global nao ha TEST-INJECTION: so a licenca valida (a sem licenca fica no include)
    passa( iv_corpo = chamar( ) iv_onde = `licenca valida` ).
  ENDMETHOD.

  METHOD c02_e_agente.
    passa( iv_corpo = chamar( ) iv_onde = `usuario e agente` ).
    UPDATE zaig_agente SET usuario = 'ZZOUTRO' WHERE agente_id = 'AG-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `NAO_E_AGENTE` ).
  ENDMETHOD.

  METHOD c03_estado.
    passa( iv_corpo = chamar( ) iv_onde = `agente ativo` ).
    UPDATE zaig_agente SET estado = 'S' WHERE agente_id = 'AG-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `AGENTE_SUSPENSO` ).
  ENDMETHOD.

  METHOD c04_validade.
    passa( iv_corpo = chamar( ) iv_onde = `dentro da validade` ).
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    UPDATE zaig_agente SET valido_ate = @lv_ontem WHERE agente_id = 'AG-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `AGENTE_VENCIDO` ).
  ENDMETHOD.

  METHOD c05_perfil.
    passa( iv_corpo = chamar( ) iv_onde = `perfil que libera` ).
    UPDATE zaig_agente SET perfil_id = 'P-VAZIO' WHERE agente_id = 'AG-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `PERFIL_BLOQUEADO` ).
  ENDMETHOD.

  METHOD c06_ferramenta.
    passa( iv_corpo = chamar( ) iv_onde = `ferramenta do perfil` ).
    barra( iv_corpo = chamar( iv_ferramenta = `sap_ler_fonte` iv_tabela = `ZCL_AIG_PORTA` )
           iv_motivo = `FERRAMENTA_FORA_DO_PERFIL` ).
  ENDMETHOD.

  METHOD c07_horario.
    DATA lv_de  TYPE t.
    DATA lv_ate TYPE t.
    passa( iv_corpo = chamar( ) iv_onde = `sem horario` ).
    " Uma janela de uma hora que nao contem agora
    lv_de  = COND #( WHEN sy-uzeit < '120000' THEN '130000' ELSE '010000' ).
    lv_ate = COND #( WHEN sy-uzeit < '120000' THEN '140000' ELSE '020000' ).
    UPDATE zaig_permis SET hora_de = @lv_de, hora_ate = @lv_ate WHERE perfil_id = 'P-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `FORA_DO_HORARIO` ).
  ENDMETHOD.

  METHOD c08_alvo.
    " O acesso e Ler configuracao: a T001 (configuracao) passa; a USR02 (credencial) nao
    passa( iv_corpo = chamar( ) iv_onde = `categoria liberada` ).
    DATA(lv_corpo) = chamar( iv_tabela = `USR02` ).
    barra( iv_corpo = lv_corpo iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_corpo exp = `*USR02 é credencial e segredo*`
                                         msg = `o motivo diz a categoria` ).
  ENDMETHOD.

  METHOD c09_orcamento.
    UPDATE zaig_permis SET chamadas_hora = 2 WHERE perfil_id = 'P-UNIT'.
    passa( iv_corpo = chamar( ) iv_onde = `1a de 2` ).
    passa( iv_corpo = chamar( ) iv_onde = `2a de 2` ).
    barra( iv_corpo = chamar( ) iv_motivo = `ORCAMENTO_ESTOURADO` ).
  ENDMETHOD.

  METHOD c10_autorizacao.
    passa( iv_corpo = chamar( ) iv_onde = `usuario com a autorizacao` ).
    " O mesmo usuario, agora sem nenhuma autorizacao do SAP nesta sessao de teste
    cl_aunit_authority_check=>get_controller( )->restrict_authorizations_to(
      cl_aunit_authority_check=>create_auth_object_set( ) ).
    barra( iv_corpo = chamar( ) iv_motivo = `SEM_AUTORIZACAO_SAP` ).
  ENDMETHOD.

  METHOD registro_grava_o_motivo.
    chamar( ).
    chamar( iv_tabela = `USR02` ).
    SELECT resultado, motivo, alvo, categoria FROM zaig_chamada ORDER BY carimbo INTO TABLE @DATA(lt_reg).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_reg ) exp = 2 msg = `as duas chamadas no registro` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 1 ]-resultado exp = 'P' msg = `a 1a permitida` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 1 ]-categoria exp = 'CODIGO' msg = `o registro guarda a categoria` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 2 ]-motivo exp = 'CATEGORIA_FORA_DO_ACESSO' msg = `a 2a barrada com o motivo` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 2 ]-categoria exp = 'CREDENCIAL' msg = `e a categoria da USR02` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 2 ]-alvo exp = 'USR02' msg = `o alvo pedido` ).
  ENDMETHOD.

  METHOD c11_sistema.
    DATA(lv_atual) = zcl_aig_politica=>sistema_atual( ).
    UPDATE zaig_perfil SET sistemas = @lv_atual WHERE perfil_id = 'P-UNIT'.
    passa( iv_corpo = chamar( ) iv_onde = `o sistema da lista` ).
    UPDATE zaig_perfil SET sistemas = 'NENHUM' WHERE perfil_id = 'P-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `SISTEMA_NAO_PERMITIDO` ).
  ENDMETHOD.

  METHOD c12_limite_dia.
    UPDATE zaig_perfil SET limite_dia = 2 WHERE perfil_id = 'P-UNIT'.
    passa( iv_corpo = chamar( ) iv_onde = `1a de 2 no dia` ).
    passa( iv_corpo = chamar( ) iv_onde = `2a de 2 no dia` ).
    barra( iv_corpo = chamar( ) iv_motivo = `LIMITE_DIA_ESTOURADO` ).
  ENDMETHOD.

  METHOD c13_cpf_mascara.
    UPDATE t001 SET butxt = '123.456.789-09' WHERE bukrs = 'ZU01'.
    DATA(lv_sem) = chamar( ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_sem exp = `*123.456.789-09*` msg = `sem a regra, o CPF passa` ).
    UPDATE zaig_perfil SET cpf_cnpj = 'M' WHERE perfil_id = 'P-UNIT'.
    DATA(lv_com) = chamar( ).
    passa( iv_corpo = lv_com iv_onde = `CPF escondido` ).
    cl_abap_unit_assert=>assert_char_np( act = lv_com exp = `*123.456.789-09*` msg = `o CPF devia sair escondido` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_com exp = `*#*#*#*.#*#*#*.#*#*#*-#*#**` msg = `a mascara no lugar do CPF` ).
    SELECT COUNT(*) FROM zaig_chamada WHERE motivo = 'CPF_CNPJ_MASCARADO' INTO @DATA(lv_reg).
    cl_abap_unit_assert=>assert_equals( act = lv_reg exp = 1 msg = `o registro diz que escondeu` ).
  ENDMETHOD.

  METHOD c14_cpf_barra.
    UPDATE t001 SET butxt = 'CNPJ 11.222.333/0001-81' WHERE bukrs = 'ZU01'.
    UPDATE zaig_perfil SET cpf_cnpj = 'B' WHERE perfil_id = 'P-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `CPF_CNPJ_NA_RESPOSTA` ).
    " Um numero de 11 digitos que nao e CPF valido nao e barrado
    UPDATE t001 SET butxt = 'Pedido 12345678901' WHERE bukrs = 'ZU01'.
    passa( iv_corpo = chamar( ) iv_onde = `numero que nao e CPF` ).
  ENDMETHOD.

  METHOD c15_horario_pol.
    DATA lv_de  TYPE t.
    DATA lv_ate TYPE t.
    lv_de  = COND #( WHEN sy-uzeit < '120000' THEN '130000' ELSE '010000' ).
    lv_ate = COND #( WHEN sy-uzeit < '120000' THEN '140000' ELSE '020000' ).
    UPDATE zaig_perfil SET hora_de = @lv_de, hora_ate = @lv_ate WHERE perfil_id = 'P-UNIT'.
    barra( iv_corpo = chamar( ) iv_motivo = `FORA_DO_HORARIO` ).
  ENDMETHOD.

  METHOD c16_simulador.
    DATA(ls_sim) = zcl_aig_porta=>simular( iv_agente_id = 'AG-UNIT' iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` ).
    cl_abap_unit_assert=>assert_true( act = ls_sim-passaria msg = |devia passar: { ls_sim-texto }| ).
    ls_sim = zcl_aig_porta=>simular( iv_agente_id = 'AG-UNIT' iv_ferramenta = `sap_ler_tabela` iv_alvo = `USR02` ).
    cl_abap_unit_assert=>assert_equals( act = ls_sim-motivo exp = `CATEGORIA_FORA_DO_ACESSO` msg = `USR02 fora do acesso` ).
    cl_abap_unit_assert=>assert_not_initial( act = ls_sim-regra msg = `a regra em frase` ).
    SELECT COUNT(*) FROM zaig_chamada INTO @DATA(lv_reg).
    cl_abap_unit_assert=>assert_equals( act = lv_reg exp = 0 msg = `o simulador nao registra chamada` ).
  ENDMETHOD.
  METHOD ligar.
    DATA lt_regra TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_est   TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    lt_regra = VALUE #( ( regra_id = iv_id titulo = |Regra { iv_id } do teste| efeito_padrao = iv_efeito disponivel = 'X' vigia = 'P'
                          funcao = iv_funcao ) ).
    lt_est   = VALUE #( ( regra_id = iv_id ligada = 'X' efeito = iv_efeito parametros = iv_params ) ).
    go_env->insert_test_data( lt_regra ).
    go_env->insert_test_data( lt_est ).
  ENDMETHOD.

  METHOD r01_tabela_proibida.
    " A regra vale por cima do acesso: USR02 cai na P06 antes da lista do perfil
    ligar( iv_id = 'P06' iv_efeito = 'B' iv_funcao = `LER_CREDENCIAL` ).
    barra( iv_corpo = chamar( iv_tabela = `USR02` ) iv_motivo = `REGRA_DE_GOVERNANCA P06` ).
    passa( iv_corpo = chamar( ) iv_onde = `T001 fora da regra` ).
    SELECT SINGLE resultado, motivo, regra FROM zaig_chamada WHERE alvo = 'USR02' INTO @DATA(ls_reg).
    cl_abap_unit_assert=>assert_equals( act = ls_reg-regra exp = 'P06' msg = `o registro guarda o ID da regra` ).
    cl_abap_unit_assert=>assert_equals( act = ls_reg-resultado exp = 'B' msg = `barrada` ).
    SELECT SINGLE texto FROM zaig_chamada WHERE alvo = 'USR02' INTO @DATA(lv_texto).
    cl_abap_unit_assert=>assert_char_cp( act = lv_texto exp = `*USR02 é credencial e segredo*`
                                         msg = `o motivo gravado diz a categoria` ).
  ENDMETHOD.

  METHOD r02_desligada_vale_o_acesso.
    ligar( iv_id = 'P06' iv_efeito = 'B' iv_funcao = `LER_CREDENCIAL` ).
    UPDATE zaig_rg_est SET ligada = ' ' WHERE regra_id = 'P06'.
    barra( iv_corpo = chamar( iv_tabela = `USR02` ) iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
  ENDMETHOD.

  METHOD r03_excecao.
    DATA lt_exc TYPE STANDARD TABLE OF zaig_rg_exc WITH EMPTY KEY.
    ligar( iv_id = 'P06' iv_efeito = 'B' iv_funcao = `LER_CREDENCIAL` ).
    lt_exc = VALUE #( ( regra_id = 'P06' agente_id = 'AG-UNIT' motivo = 'teste' valido_ate = sy-datum + 1 ) ).
    go_env->insert_test_data( lt_exc ).
    " Com a excecao, a regra nao vale para a IA; o acesso por baixo ainda barra
    barra( iv_corpo = chamar( iv_tabela = `USR02` ) iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    " Excecao vencida volta a valer a regra
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    UPDATE zaig_rg_exc SET valido_ate = @lv_ontem WHERE regra_id = 'P06'.
    barra( iv_corpo = chamar( iv_tabela = `USR02` ) iv_motivo = `REGRA_DE_GOVERNANCA P06` ).
  ENDMETHOD.

  METHOD r04_alerta_passa.
    " O expediente de uma hora que nao contem agora, so alertando: a chamada passa e vira risco
    DATA(lv_de)  = COND string( WHEN sy-uzeit < '120000' THEN `130000` ELSE `010000` ).
    DATA(lv_ate) = COND string( WHEN sy-uzeit < '120000' THEN `140000` ELSE `020000` ).
    ligar( iv_id = 'P17' iv_efeito = 'A' iv_params = |DE={ lv_de };ATE={ lv_ate }| ).
    passa( iv_corpo = chamar( ) iv_onde = `alerta nao barra` ).
    passa( iv_corpo = chamar( ) iv_onde = `alerta de novo` ).
    SELECT resultado, regra FROM zaig_chamada INTO TABLE @DATA(lt_reg).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 1 ]-resultado exp = 'P' msg = `passou` ).
    cl_abap_unit_assert=>assert_equals( act = lt_reg[ 1 ]-regra exp = 'P17' msg = `com o ID da regra` ).
    SELECT SINGLE vezes FROM zaig_rg_risco WHERE agente_id = 'AG-UNIT' AND regra_id = 'P17' INTO @DATA(lv_vezes).
    cl_abap_unit_assert=>assert_equals( act = lv_vezes exp = 2 msg = `um risco, duas vezes` ).
    " Barrar no lugar de alertar
    UPDATE zaig_rg_est SET efeito = 'B' WHERE regra_id = 'P17'.
    barra( iv_corpo = chamar( ) iv_motivo = `REGRA_DE_GOVERNANCA P17` ).
  ENDMETHOD.

  METHOD r05_volume.
    ligar( iv_id = 'P16' iv_efeito = 'B' iv_params = `DIA=2;HORA=100` ).
    passa( iv_corpo = chamar( ) iv_onde = `1a de 2` ).
    passa( iv_corpo = chamar( ) iv_onde = `2a de 2` ).
    barra( iv_corpo = chamar( ) iv_motivo = `REGRA_DE_GOVERNANCA P16` ).
  ENDMETHOD.

  METHOD r06_insiste_suspende.
    ligar( iv_id = 'P18' iv_efeito = 'S' iv_params = `BARRADAS=3;MINUTOS=60` ).
    barra( iv_corpo = chamar( iv_tabela = `USR02` ) iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    barra( iv_corpo = chamar( iv_tabela = `BSEG` ) iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    barra( iv_corpo = chamar( iv_tabela = `PA0008` ) iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    " A terceira barrada suspendeu a IA: agora nem o que o acesso libera passa
    barra( iv_corpo = chamar( ) iv_motivo = `AGENTE_SUSPENSO` ).
    SELECT SINGLE estado FROM zaig_agente WHERE agente_id = 'AG-UNIT' INTO @DATA(lv_estado).
    cl_abap_unit_assert=>assert_equals( act = lv_estado exp = 'S' msg = `suspensa pela P18` ).
    SELECT SINGLE regra FROM zaig_chamada WHERE motivo = 'AGENTE_SUSPENSO' INTO @DATA(lv_regra).
    cl_abap_unit_assert=>assert_equals( act = lv_regra exp = 'P18' msg = `a suspensao leva o ID da P18` ).
    SELECT COUNT(*) FROM zaig_rg_risco WHERE regra_id = 'P18' INTO @DATA(lv_risco).
    cl_abap_unit_assert=>assert_equals( act = lv_risco exp = 1 msg = `e vira risco` ).
  ENDMETHOD.

  METHOD r07_cpf_pela_regra.
    " A politica nao esconde nada, mas a P07 esconde para todas as IAs
    " (os dados do duble vem antes das mudancas: o insert_test_data refaz os dados)
    ligar( iv_id = 'P07' iv_efeito = 'M' ).
    UPDATE t001 SET butxt = '123.456.789-09' WHERE bukrs = 'ZU01'.
    DATA(lv_com) = chamar( ).
    passa( iv_corpo = lv_com iv_onde = `CPF escondido pela P07` ).
    cl_abap_unit_assert=>assert_char_np( act = lv_com exp = `*123.456.789-09*` msg = `o CPF devia sair escondido` ).
    SELECT SINGLE regra FROM zaig_chamada WHERE motivo = 'CPF_CNPJ_MASCARADO' INTO @DATA(lv_regra).
    cl_abap_unit_assert=>assert_equals( act = lv_regra exp = 'P07' msg = `escondido pela P07` ).
    UPDATE zaig_rg_est SET efeito = 'B' WHERE regra_id = 'P07'.
    barra( iv_corpo = chamar( ) iv_motivo = `CPF_CNPJ_NA_RESPOSTA` ).
  ENDMETHOD.

  METHOD r08_regra_da_empresa.
    DATA lt_emp TYPE STANDARD TABLE OF zaig_rg_emp WITH EMPTY KEY.
    DATA lt_est TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    lt_emp = VALUE #( ( regra_id = 'E01' titulo = 'Configuracao nao sai' funcao1 = 'LER_CONFIG' ) ).
    lt_est = VALUE #( ( regra_id = 'E01' ligada = 'X' efeito = 'B' ) ).
    go_env->insert_test_data( lt_emp ).
    go_env->insert_test_data( lt_est ).
    barra( iv_corpo = chamar( ) iv_motivo = `REGRA_DE_GOVERNANCA E01` ).
    UPDATE zaig_rg_emp SET funcao1 = 'LER_CADASTRO' WHERE regra_id = 'E01'.
    passa( iv_corpo = chamar( ) iv_onde = `condicao que nao bate` ).
  ENDMETHOD.

  METHOD r09_simulador.
    ligar( iv_id = 'P10' iv_efeito = 'B' iv_funcao = `LER_CONFIG` ).
    DATA(ls_sim) = zcl_aig_porta=>simular( iv_agente_id = 'AG-UNIT' iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` ).
    cl_abap_unit_assert=>assert_false( act = ls_sim-passaria msg = `a regra vale no simulador` ).
    cl_abap_unit_assert=>assert_equals( act = ls_sim-motivo exp = `REGRA_DE_GOVERNANCA` msg = `o motivo da regra` ).
  ENDMETHOD.

  METHOD r10_linhas.
    ligar( iv_id = 'P11' iv_efeito = 'B' iv_params = `LINHAS=3` ).
    " O chamar pede 5 linhas
    barra( iv_corpo = chamar( ) iv_motivo = `REGRA_DE_GOVERNANCA P11` ).
  ENDMETHOD.

  METHOD r11_combinacao.
    " Duas funcoes juntas, como o risco de segregacao do GRC: ler configuracao e ler cadastro no mesmo dia
    DATA lt_emp TYPE STANDARD TABLE OF zaig_rg_emp WITH EMPTY KEY.
    DATA lt_est TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    DATA lt_pf  TYPE STANDARD TABLE OF zaig_perf_fun WITH EMPTY KEY.
    lt_emp = VALUE #( ( regra_id = 'E02' titulo = 'Configuracao e cadastro no mesmo dia' funcao1 = 'LER_CONFIG' funcao2 = 'LER_CADASTRO' ) ).
    lt_est = VALUE #( ( regra_id = 'E02' ligada = 'X' efeito = 'B' ) ).
    lt_pf  = VALUE #( ( perfil_id = 'P-UNIT' funcao_id = 'LER_CADASTRO' ) ).
    go_env->insert_test_data( lt_emp ).
    go_env->insert_test_data( lt_est ).
    go_env->insert_test_data( lt_pf ).
    " So a primeira funcao, sem a outra no dia: passa
    passa( iv_corpo = chamar( ) iv_onde = `so configuracao` ).
    " Agora o cadastro, depois da configuracao no mesmo dia: a combinacao barra
    DATA(lv_corpo) = chamar( iv_tabela = `MARA` ).
    barra( iv_corpo = lv_corpo iv_motivo = `REGRA_DE_GOVERNANCA E02` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv_corpo exp = `*já fez Ler configuração hoje*` msg = `o motivo diz a combinacao` ).
  ENDMETHOD.

  METHOD r12_regra_da_ia.
    " A regra da empresa vale so para a IA escolhida
    DATA lt_emp TYPE STANDARD TABLE OF zaig_rg_emp WITH EMPTY KEY.
    DATA lt_est TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    lt_emp = VALUE #( ( regra_id = 'E03' titulo = 'So outra IA' funcao1 = 'LER_CONFIG' cond_agente = 'OUTRA-IA' ) ).
    lt_est = VALUE #( ( regra_id = 'E03' ligada = 'X' efeito = 'B' ) ).
    go_env->insert_test_data( lt_emp ).
    go_env->insert_test_data( lt_est ).
    passa( iv_corpo = chamar( ) iv_onde = `a regra e de outra IA` ).
    UPDATE zaig_rg_emp SET cond_agente = 'AG-UNIT' WHERE regra_id = 'E03'.
    barra( iv_corpo = chamar( ) iv_motivo = `REGRA_DE_GOVERNANCA E03` ).
  ENDMETHOD.
ENDCLASS.

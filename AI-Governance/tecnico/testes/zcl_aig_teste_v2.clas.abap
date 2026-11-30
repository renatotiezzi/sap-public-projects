"! @testing ZCL_AIG_RG2
"! @testing ZCL_AIG_IA2
"! @testing ZCL_AIG_RX2
"! @testing ZCL_AIG_CUST
"! @testing ZCL_AIG_OBJETOS
CLASS zcl_aig_teste_v2 DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes das classes novas da V2 (AI Governance, 27/11/2026, item 8 da aprovacao, P9): o que pede atencao no Guardrails
* (ZCL_AIG_RG2), a IA & Agentes (ZCL_AIG_IA2), o nivel e o normal do Raio-X (ZCL_AIG_RX2), o modo da SCC4 e a conferencia
* da request (ZCL_AIG_CUST) e a gravidade pela pior janela de 24 h (ZCL_AIG_OBJETOS=>CALC_PIOR_JANELA). Cada classe com o
* caso vazio (o dia 1, sem dado) e o caso que conta. Todas as tabelas e a view de casos abertos sao dubles: nada e lido nem
* gravado no banco real. A conta da Torre (as views com parametro) tem o teste dela: ZCL_AIG_TESTE_TORRE2.
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS rg2_vazio               FOR TESTING.
    METHODS rg2_excecao_vencida     FOR TESTING.
    METHODS rg2_alerta_sem_caso     FOR TESTING.
    METHODS rg2_p02_conta_ias       FOR TESTING.
    METHODS rg2_modelo_desligada    FOR TESTING.
    METHODS ia2_vazio               FOR TESTING.
    METHODS ia2_conta_e_caso        FOR TESTING.
    METHODS rx2_nivel_vazio         FOR TESTING.
    METHODS rx2_nivel_pelo_caso     FOR TESTING.
    METHODS rx2_normal_sem_historico FOR TESTING.
    METHODS cust_modo_pela_scc4     FOR TESTING.
    METHODS cust_conferir_request   FOR TESTING.
    METHODS pior_janela             FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_v2 IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_EXC' ) ( 'ZAIG_MODELO_RG' ) ( 'ZAIG_MODELO_EST' ) ( 'ZAIG_CH_ACHADO' )
      ( 'ZAIG_CASO_ACH' ) ( 'ZAIG_RX_ACHADO' ) ( 'ZAIG_RG_DEPARA' ) ( 'ZAIG_RG_TXV2' )
      ( 'ZAIG_AGENTE' ) ( 'ZAIG_PERMIS' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_FORA' ) ( 'USR02' ) ( 'ZAIG_PEND' )
      ( 'ZI_AIG_V2_CASO_ABERTO' ) ( 'ZAIG_CASO' ) ( 'ZAIG_INV_TRAB' ) ( 'E070' ) ( 'E071' ) ( 'E07T' ) ( 'T000' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
  ENDMETHOD.

  " ---------- Guardrails V2: o que pede atencao ----------

  METHOD rg2_vazio.
    " O dia 1: sem regra nenhuma, nada pede atencao (e nao quebra)
    DATA(lv) = zcl_aig_rg2=>atencao( ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"pedemAtencao":0*` msg = `sem regra, nada pede atenção` ).
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_rg2=>calcular( ) msg = `sem regra, a lista é vazia` ).
  ENDMETHOD.

  METHOD rg2_excecao_vencida.
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_ex TYPE STANDARD TABLE OF zaig_rg_exc WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'P02' vigia = 'P' ) ).
    lt_ex = VALUE #( ( regra_id = 'P02' agente_id = 'AG-UNIT' valido_ate = sy-datum - 1 ) ).
    go_env->insert_test_data( lt_rg ).
    go_env->insert_test_data( lt_ex ).
    DATA(ls) = zcl_aig_rg2=>calcular( )[ 1 ].
    cl_abap_unit_assert=>assert_true( act = ls-atencao msg = `a exceção vencida pede atenção` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-motivos[ table_line = `X` ] ) ) msg = `pelo motivo X` ).
  ENDMETHOD.

  METHOD rg2_alerta_sem_caso.
    " Ligada em Alertar, quebrou na semana e nenhum caso recebeu o achado: o alerta passou e ninguem olhou
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_es TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    DATA lt_ac TYPE STANDARD TABLE OF zaig_ch_achado WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'P05' vigia = 'P' ) ).
    lt_es = VALUE #( ( regra_id = 'P05' ligada = abap_true efeito = 'A' ) ).
    lt_ac = VALUE #( ( chamada_id = '01' regra_id = 'P05' agente_id = 'AG-UNIT' dia = sy-datum )
                     ( chamada_id = '02' regra_id = 'P05' agente_id = 'AG-UNIT' dia = sy-datum ) ).
    go_env->insert_test_data( lt_rg ).
    go_env->insert_test_data( lt_es ).
    go_env->insert_test_data( lt_ac ).
    DATA(ls) = zcl_aig_rg2=>calcular( )[ 1 ].
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-motivos[ table_line = `A` ] ) ) msg = `o alerta sem caso pede atenção` ).
    cl_abap_unit_assert=>assert_equals( act = ls-semana exp = 2 msg = `2 quebras na semana` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-serie ) exp = 7 msg = `a série tem os 7 dias` ).
  ENDMETHOD.

  METHOD rg2_p02_conta_ias.
    " Na P02, a serie conta as IAs diferentes do dia (a calibracao da D3), nao as chamadas
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_ac TYPE STANDARD TABLE OF zaig_ch_achado WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'P02' vigia = 'P' ) ).
    lt_ac = VALUE #( ( chamada_id = '01' regra_id = 'P02' agente_id = 'AG-A' dia = sy-datum )
                     ( chamada_id = '02' regra_id = 'P02' agente_id = 'AG-A' dia = sy-datum )
                     ( chamada_id = '03' regra_id = 'P02' agente_id = 'AG-B' dia = sy-datum ) ).
    go_env->insert_test_data( lt_rg ).
    go_env->insert_test_data( lt_ac ).
    DATA(ls) = zcl_aig_rg2=>calcular( )[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 7 ] exp = `2` msg = `hoje: 2 IAs, não 3 chamadas` ).
  ENDMETHOD.

  METHOD rg2_modelo_desligada.
    " Um modelo ativo pede a regra e ela foi desligada a mao
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_es TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    DATA lt_mr TYPE STANDARD TABLE OF zaig_modelo_rg WITH EMPTY KEY.
    DATA lt_me TYPE STANDARD TABLE OF zaig_modelo_est WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'P06' vigia = 'P' ) ).
    lt_es = VALUE #( ( regra_id = 'P06' ligada = abap_false efeito = 'B' ) ).
    lt_mr = VALUE #( ( modelo_id = 'M-UNIT' regra_id = 'P06' ) ).
    lt_me = VALUE #( ( modelo_id = 'M-UNIT' ativo = abap_true ) ).
    go_env->insert_test_data( lt_rg ).
    go_env->insert_test_data( lt_es ).
    go_env->insert_test_data( lt_mr ).
    go_env->insert_test_data( lt_me ).
    DATA(ls) = zcl_aig_rg2=>calcular( )[ 1 ].
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-motivos[ table_line = `M` ] ) ) msg = `o modelo ativo pede a regra desligada` ).
  ENDMETHOD.

  " ---------- IA & Agentes V2 ----------

  METHOD ia2_vazio.
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_ia2=>ias( ) exp = `*"ias":[]*` msg = `sem IA, a lista é vazia` ).
  ENDMETHOD.

  METHOD ia2_conta_e_caso.
    DATA lt_ag TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    DATA lt_us TYPE STANDARD TABLE OF usr02 WITH EMPTY KEY.
    DATA lt_ch TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    DATA lt_ca TYPE STANDARD TABLE OF zi_aig_v2_caso_aberto WITH EMPTY KEY.
    lt_ag = VALUE #( ( agente_id = 'AG-UNIT' nome = 'IA do teste' usuario = 'PESSOA' ) ).
    lt_us = VALUE #( ( bname = 'PESSOA' ustyp = 'A' ) ).
    lt_ch = VALUE #( ( id = '01' agente_id = 'AG-UNIT' dia = sy-datum metodo = 'tools/call' resultado = 'P' alvo = 'MARA' ferramenta = 'sap_ler_tabela' )
                     ( id = '02' agente_id = 'AG-UNIT' dia = sy-datum metodo = 'tools/call' resultado = 'P' alvo = 'KNA1' ferramenta = 'sap_ler_tabela' )
                     ( id = '03' agente_id = 'AG-UNIT' dia = sy-datum metodo = 'tools/call' resultado = 'B' alvo = 'USR02' ferramenta = 'sap_ler_tabela' ) ).
    lt_ca = VALUE #( ( casoid = '01' agenteid = 'AG-UNIT' estado = 'N' gravidade = 'MEDIA' pontos = 15 ) ).
    go_env->insert_test_data( lt_ag ).
    go_env->insert_test_data( lt_us ).
    go_env->insert_test_data( lt_ch ).
    go_env->insert_test_data( lt_ca ).
    DATA(lv) = zcl_aig_ia2=>ias( ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"chamadas7":3*` msg = `3 chamadas em 7 dias` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"barradas7":1*` msg = `1 barrada` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"tabelasUsou":2*` msg = `2 tabelas diferentes, sem a barrada` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"usuarioPessoa":true*` msg = `o usuário é de pessoa` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"casoAberto":true*` msg = `o caso aberto vem da view` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"casoPontos":15*` msg = `com os pontos do caso` ).
  ENDMETHOD.

  " ---------- Raio-X V2 ----------

  METHOD rx2_nivel_vazio.
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_rx2=>nivel( ) exp = `*"abertos":0*` msg = `sem caso, nada aberto` ).
  ENDMETHOD.

  METHOD rx2_nivel_pelo_caso.
    DATA lt_ca TYPE STANDARD TABLE OF zi_aig_v2_caso_aberto WITH EMPTY KEY.
    lt_ca = VALUE #( ( casoid = '01' agenteid = 'AG-UNIT' estado = 'N' gravidade = 'CRITICA' pontos = 75 limiar = 10 numero = 'CASO-UNIT' ) ).
    go_env->insert_test_data( lt_ca ).
    DATA(lv) = zcl_aig_rx2=>nivel( ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"sujeito":"AG-UNIT"*` msg = `o nível é do sujeito do caso` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"gravidade":"CRITICA"*` msg = `pela gravidade do caso` ).
  ENDMETHOD.

  METHOD rx2_normal_sem_historico.
    " Sem chamada nos 14 dias antes da foto, nao ha normal para comparar (o produto e novo neste SAP)
    DATA lt_ch TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    lt_ch = VALUE #( ( id = '01' agente_id = 'AG-UNIT' dia = sy-datum metodo = 'tools/call' resultado = 'P' alvo = 'MARA' ) ).
    go_env->insert_test_data( lt_ch ).
    DATA(lv) = zcl_aig_rx2=>normal( iv_tipo = `AGENTE` iv_sujeito = `AG-UNIT` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"historico":false*` msg = `sem histórico` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"diasBase":14*` msg = `a janela do gatilho, 14 dias` ).
  ENDMETHOD.

  " ---------- A configuracao na request (a SCC4) ----------

  METHOD cust_modo_pela_scc4.
    DATA lt_t000 TYPE STANDARD TABLE OF t000 WITH EMPTY KEY.
    lt_t000 = VALUE #( ( mandt = sy-mandt cccoractiv = '1' ) ).
    go_env->insert_test_data( lt_t000 ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_cust=>modo( ) exp = zcl_aig_cust=>c_request msg = `1 = gravação automática` ).
    go_env->clear_doubles( ).
    lt_t000 = VALUE #( ( mandt = sy-mandt cccoractiv = '2' ) ).
    go_env->insert_test_data( lt_t000 ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_cust=>modo( ) exp = zcl_aig_cust=>c_fechado msg = `2 = não permite mudança` ).
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_cust=>frase( zcl_aig_cust=>c_fechado ) exp = `*Ajuste no DEV*` msg = `a frase do fechado` ).
    go_env->clear_doubles( ).
    lt_t000 = VALUE #( ( mandt = sy-mandt cccoractiv = ' ' ) ).
    go_env->insert_test_data( lt_t000 ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_cust=>modo( ) exp = zcl_aig_cust=>c_livre msg = `vazio = sem gravação` ).
  ENDMETHOD.

  METHOD cust_conferir_request.
    DATA lt_e070 TYPE STANDARD TABLE OF e070 WITH EMPTY KEY.
    lt_e070 = VALUE #( ( trkorr = 'UNITK900001' trfunction = 'K' trstatus = 'D' as4user = sy-uname )
                       ( trkorr = 'UNITK900002' trfunction = 'W' trstatus = 'R' as4user = sy-uname )
                       ( trkorr = 'UNITK900003' trfunction = 'W' trstatus = 'D' as4user = sy-uname )
                       ( trkorr = 'UNITK900004' trfunction = 'Q' trstatus = 'D' as4user = sy-uname strkorr = 'UNITK900003' ) ).
    go_env->insert_test_data( lt_e070 ).
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_cust=>conferir( 'UNITK999999' ) exp = `*não existe*` msg = `a request que não existe` ).
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_cust=>conferir( 'UNITK900001' ) exp = `*não é uma request de customizing*` msg = `a de workbench` ).
    cl_abap_unit_assert=>assert_char_cp( act = zcl_aig_cust=>conferir( 'UNITK900002' ) exp = `*já foi liberada*` msg = `a liberada` ).
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_cust=>conferir( 'UNITK900003' ) msg = `a de customizing aberta, com tarefa do usuário, serve` ).
  ENDMETHOD.

  " ---------- A gravidade pela pior janela de 24 h ----------

  METHOD pior_janela.
    DATA lv_t0 TYPE timestampl VALUE '20261126163400'.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_objetos=>calc_pior_janela( VALUE #( ) ) exp = 0 msg = `sem achado, 0` ).
    cl_abap_unit_assert=>assert_equals( exp = 15 msg = `15 e 3 com 30 h entre eles: a pior janela é 15`
      act = zcl_aig_objetos=>calc_pior_janela( VALUE #( ( momento = lv_t0 pontos = 15 )
                                                        ( momento = cl_abap_tstmp=>add( tstmp = lv_t0 secs = 30 * 3600 ) pontos = 3 ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 30 msg = `18 e 12 com 15 h entre eles: 30`
      act = zcl_aig_objetos=>calc_pior_janela( VALUE #( ( momento = cl_abap_tstmp=>add( tstmp = lv_t0 secs = 15 * 3600 ) pontos = 12 )
                                                        ( momento = lv_t0 pontos = 18 ) ) ) ).
  ENDMETHOD.
ENDCLASS.

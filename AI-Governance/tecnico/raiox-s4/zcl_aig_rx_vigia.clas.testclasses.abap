*"* use this source file for your ABAP unit test classes
* Raio-X, 23/11/2026: os testes da vigia e do aviso. As tabelas e a view dos casos sao dubles:
* nada do sistema e lido nem gravado, e nenhum e-mail sai (so o modo simular e o desligado).
CLASS ltc_vigia DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CLASS-DATA go_sql TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS marca IMPORTING iv_horas_atras TYPE i.
    METHODS caso IMPORTING iv_usuario TYPE string iv_grav TYPE i.
    METHODS avisos IMPORTING iv_tipo TYPE string RETURNING VALUE(rv) TYPE i.
    METHODS sem_marca_nunca_coletou FOR TESTING.
    METHODS hora_passada_esta_em_dia FOR TESTING.
    METHODS marca_velha_conta_horas FOR TESTING.
    METHODS desligado_nao_avisa FOR TESTING.
    METHODS simulado_avisa_uma_vez FOR TESTING.
    METHODS so_critica_ignora_alta FOR TESTING.
    METHODS alta_entra_se_configurada FOR TESTING.
    METHODS coleta_parada_vira_aviso FOR TESTING.
ENDCLASS.

CLASS ltc_vigia IMPLEMENTATION.
  METHOD class_setup.
    go_sql = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_RX_ACHADO' ) ( 'ZAIG_RX_CFG' ) ( 'ZAIG_RX_AVISO' ) ( 'ZAIG_RX_ACESSO' ) ( 'ZAIG_RX_I_CASO' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_sql->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_sql->clear_doubles( ).
  ENDMETHOD.

  METHOD marca.
    " A marca da coleta da hora fechada de N horas atras
    DATA lv_ts TYPE timestamp.
    DATA lv_d  TYPE d.
    DATA lv_t  TYPE t.
    DATA lt    TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    GET TIME STAMP FIELD lv_ts.
    lv_ts = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = iv_horas_atras * 3600 ).
    CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_d TIME lv_t.
    lv_t = lv_t(2) && '0000'.
    lt = VALUE #( ( client = sy-mandt dia = lv_d hora = lv_t regra = 'OK' usuario = '(coleta)' ) ).
    go_sql->insert_test_data( lt ).
  ENDMETHOD.

  METHOD caso.
    DATA lt TYPE STANDARD TABLE OF zaig_rx_i_caso WITH EMPTY KEY.
    lt = VALUE #( ( Dia = sy-datum Usuario = iv_usuario TipoUsuario = 'Pessoa' GravidadeNum = iv_grav
                    Regras = 2 Linhas = 3 Vezes = 10 ) ).
    go_sql->insert_test_data( lt ).
  ENDMETHOD.

  METHOD avisos.
    SELECT COUNT(*) FROM zaig_rx_aviso WHERE tipo = @iv_tipo INTO @rv.
  ENDMETHOD.

  METHOD sem_marca_nunca_coletou.
    cl_abap_unit_assert=>assert_equals( exp = 9999 act = zcl_aig_rx_vigia=>horas_sem_coleta( ) ).
  ENDMETHOD.

  METHOD hora_passada_esta_em_dia.
    marca( 1 ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = zcl_aig_rx_vigia=>horas_sem_coleta( ) ).
  ENDMETHOD.

  METHOD marca_velha_conta_horas.
    marca( 5 ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = zcl_aig_rx_vigia=>horas_sem_coleta( ) ).
  ENDMETHOD.

  METHOD desligado_nao_avisa.
    " Sem configuracao gravada vale o padrao: desligado. Nem o caso critico avisa.
    marca( 1 ).
    caso( iv_usuario = `U_CRITICO` iv_grav = 3 ).
    DATA(lt_msg) = zcl_aig_rx_vigia=>avisar( ).
    cl_abap_unit_assert=>assert_equals( exp = `Aviso desligado: nada a fazer.` act = lt_msg[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = avisos( `CASO` ) ).
  ENDMETHOD.

  METHOD simulado_avisa_uma_vez.
    marca( 1 ).
    caso( iv_usuario = `U_CRITICO` iv_grav = 3 ).
    zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = avisos( `CASO` ) ).
    SELECT SINGLE modo, usuario, gravidade, resultado FROM zaig_rx_aviso WHERE tipo = 'CASO' INTO @DATA(ls_a).
    cl_abap_unit_assert=>assert_equals( exp = 'S' act = ls_a-modo ).
    cl_abap_unit_assert=>assert_equals( exp = 'U_CRITICO' act = ls_a-usuario ).
    cl_abap_unit_assert=>assert_equals( exp = 'CRITICA' act = ls_a-gravidade ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'Simulado: nada enviado*' act = ls_a-resultado ).
    " O mesmo caso nao avisa de novo
    DATA(lt_msg) = zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = `Nada novo para avisar.` act = lt_msg[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = avisos( `CASO` ) ).
  ENDMETHOD.

  METHOD so_critica_ignora_alta.
    marca( 1 ).
    caso( iv_usuario = `U_ALTA` iv_grav = 2 ).
    DATA(lt_msg) = zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = `Nada novo para avisar.` act = lt_msg[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = avisos( `CASO` ) ).
  ENDMETHOD.

  METHOD alta_entra_se_configurada.
    DATA lt_cfg TYPE STANDARD TABLE OF zaig_rx_cfg WITH EMPTY KEY.
    lt_cfg = VALUE #( ( client = sy-mandt id = zcl_aig_rx_vigia=>c_id aviso_modo = 'S' aviso_gravidade = 'A' vigia_horas = 3 ) ).
    go_sql->insert_test_data( lt_cfg ).
    marca( 1 ).
    caso( iv_usuario = `U_ALTA` iv_grav = 2 ).
    zcl_aig_rx_vigia=>avisar( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = avisos( `CASO` ) ).
    SELECT SINGLE gravidade FROM zaig_rx_aviso WHERE tipo = 'CASO' INTO @DATA(lv_grav).
    cl_abap_unit_assert=>assert_equals( exp = 'ALTA' act = lv_grav ).
  ENDMETHOD.

  METHOD coleta_parada_vira_aviso.
    " A ultima coleta ha 6 horas: 5 horas fechadas sem coleta, acima das 3 do padrao
    marca( 6 ).
    zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = avisos( `COLETA` ) ).
    " No mesmo dia, nao repete
    zcl_aig_rx_vigia=>avisar( iv_simular = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = avisos( `COLETA` ) ).
  ENDMETHOD.
ENDCLASS.

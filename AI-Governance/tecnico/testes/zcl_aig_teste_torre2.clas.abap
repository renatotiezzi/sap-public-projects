"! @testing ZCL_AIG_TORRE2
CLASS zcl_aig_teste_torre2 DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes da conta da Torre V2 no banco (AI Governance, 27/11/2026, P3 e P9): as views ZI_AIG_V2_KPI_DIA e
* ZI_AIG_V2_KPI_HORA somam a ZAIG_KPI_DIA por dia (ou hora), tipo e IA, sem o motivo, so dentro do periodo; a
* ZI_AIG_V2_CASO_ABERTO so tem o caso N ou A. As dependencias das tres views sao dubles (o ambiente de teste de CDS).
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_cds_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS kpi_vazio          FOR TESTING.
    METHODS kpi_soma_por_dia   FOR TESTING.
    METHODS kpi_por_hora       FOR TESTING.
    METHODS casos_so_abertos   FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_torre2 IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_cds_test_environment=>create_for_multiple_cds( i_for_entities = VALUE #(
      ( i_for_entity = 'ZI_AIG_V2_KPI_DIA' )
      ( i_for_entity = 'ZI_AIG_V2_KPI_HORA' )
      ( i_for_entity = 'ZI_AIG_V2_CASO_ABERTO' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
  ENDMETHOD.

  METHOD kpi_vazio.
    " O dia 1: sem numero nenhum, a lista vem vazia (e nao quebra)
    DATA(lv) = zcl_aig_torre2=>kpi( iv_de = sy-datum iv_ate = sy-datum iv_por_hora = abap_false ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"linhas":[]*` msg = `sem numero, a lista vazia` ).
  ENDMETHOD.

  METHOD kpi_soma_por_dia.
    " Duas horas e dois motivos do mesmo dia, tipo e IA viram uma linha; o dia fora do periodo nao entra
    DATA lt TYPE STANDARD TABLE OF zaig_kpi_dia WITH EMPTY KEY.
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    DATA(lv_velho) = CONV d( sy-datum - 30 ).
    lt = VALUE #( ( dia = sy-datum hora = '09' tipo = 'BARRADA' agente = 'AG-UNIT' motivo = 'M1' qtd = 2 )
                  ( dia = sy-datum hora = '10' tipo = 'BARRADA' agente = 'AG-UNIT' motivo = 'M2' qtd = 3 )
                  ( dia = lv_ontem hora = '10' tipo = 'BARRADA' agente = 'AG-UNIT' motivo = 'M1' qtd = 1 )
                  ( dia = lv_velho hora = '10' tipo = 'BARRADA' agente = 'AG-UNIT' motivo = 'M1' qtd = 50 ) ).
    go_env->insert_test_data( i_data = lt ).
    DATA(lv) = zcl_aig_torre2=>kpi( iv_de = lv_ontem iv_ate = sy-datum iv_por_hora = abap_false ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"qtd":5*` msg = `hoje: 2 + 3 numa linha so` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"qtd":1*` msg = `ontem: 1` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv NS `"qtd":50` ) msg = `o dia fora do periodo nao entra` ).
  ENDMETHOD.

  METHOD kpi_por_hora.
    DATA lt TYPE STANDARD TABLE OF zaig_kpi_dia WITH EMPTY KEY.
    lt = VALUE #( ( dia = sy-datum hora = '09' tipo = 'CHAMADA' agente = 'AG-UNIT' motivo = 'M1' qtd = 2 )
                  ( dia = sy-datum hora = '09' tipo = 'CHAMADA' agente = 'AG-UNIT' motivo = 'M2' qtd = 4 )
                  ( dia = sy-datum hora = '10' tipo = 'CHAMADA' agente = 'AG-UNIT' motivo = 'M1' qtd = 7 ) ).
    go_env->insert_test_data( i_data = lt ).
    DATA(lv) = zcl_aig_torre2=>kpi( iv_de = sy-datum iv_ate = sy-datum iv_por_hora = abap_true ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"porHora":true*` msg = `por hora` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"hora":"09"*"qtd":6*` msg = `as 9h: 2 + 4 sem o motivo` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"qtd":7*` msg = `as 10h: 7` ).
  ENDMETHOD.

  METHOD casos_so_abertos.
    " A view de casos abertos so tem N (novo) e A (em analise); o fechado nao conta
    DATA lt TYPE STANDARD TABLE OF zaig_caso WITH EMPTY KEY.
    lt = VALUE #( ( caso_id = '01' agente_id = 'AG-A' estado = 'N' gravidade = 'MEDIA' pontos = 15 )
                  ( caso_id = '02' agente_id = 'AG-B' estado = 'A' gravidade = 'CRITICA' pontos = 40 )
                  ( caso_id = '03' agente_id = 'AG-C' estado = 'F' gravidade = 'MEDIA' pontos = 12 ) ).
    go_env->insert_test_data( i_data = lt ).
    SELECT COUNT(*) FROM zi_aig_v2_caso_aberto INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 2 msg = `2 abertos, o fechado fora` ).
  ENDMETHOD.
ENDCLASS.

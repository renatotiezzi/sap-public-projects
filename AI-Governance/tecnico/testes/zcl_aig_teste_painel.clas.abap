"! @testing ZCL_AIG_KPI_AGREGAR
CLASS zcl_aig_teste_painel DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes do Painel (a Visao geral, app visao-geral), 25/11/2026. O app soma no navegador a ZAIG_KPI_DIA, pelo
* servico OData ZUI_AIG_VISAO; quem enche a tabela e a ZCL_AIG_KPI_AGREGAR=>RECALCULAR. Aqui se trava a conta dela:
*   CHAMADA, BARRADA e ERRO pela regra unica (tools/call mais o aperto de mao barrado);
*   a barrada sem licenca no grupo "(sem licenca)", fora da % fora da politica;
*   a barrada sem agente ganha o agente do usuario SAP quando ha um so; com dois, fica o usuario;
*   FORA com a regra do log que a pegou ("F01 pela L10 ..."); CASO com a pior gravidade e a hora do 1o achado;
*   a barrada por regra com o ID e o nome do catalogo ("P06 ...").
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
* Nada toca o banco real: todas as tabelas, a ZAIG_KPI_DIA inclusive, sao dubles (ABAP SQL test double).
* Sem teste aqui: a conta da porcentagem e do grafico, que o navegador faz (Main.controller.js).
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    DATA mt_ch TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    DATA mv_dia TYPE d.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS ch
      IMPORTING iv_hora      TYPE t
                iv_agente    TYPE csequence OPTIONAL
                iv_usuario   TYPE csequence OPTIONAL
                iv_metodo    TYPE csequence DEFAULT `tools/call`
                iv_resultado TYPE c
                iv_motivo    TYPE csequence OPTIONAL
                iv_regra     TYPE csequence OPTIONAL.
    METHODS qtd
      IMPORTING iv_tipo   TYPE csequence
                iv_agente TYPE csequence OPTIONAL
      RETURNING VALUE(rv) TYPE i.
    METHODS chamadas_regra_unica    FOR TESTING.
    METHODS sem_licenca_a_parte     FOR TESTING.
    METHODS agente_pelo_usuario     FOR TESTING.
    METHODS motivo_pelo_catalogo    FOR TESTING.
    METHODS fora_e_casos            FOR TESTING.
    METHODS so_recalcula_o_periodo  FOR TESTING.
    METHODS vazio                   FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_painel IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_CHAMADA' ) ( 'ZAIG_AGENTE' ) ( 'ZAIG_FORA' ) ( 'ZAIG_RX_ACHADO' ) ( 'ZAIG_RX_I_CASO' ) ( 'ZAIG_KPI_DIA' )
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_DEPARA' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
    zcl_aig_catalogo=>limpar( ).
    CLEAR mt_ch.
    mv_dia = sy-datum - 1.
    " AG-UM e o unico agente do ZUSR1; o ZPESSOA tem dois agentes de prova (a pessoa nao vira agente)
    DATA lt_ag TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    lt_ag = VALUE #( ( agente_id = 'AG-UM' nome = 'Agente Um' usuario = 'ZUSR1' estado = 'A' )
                     ( agente_id = 'AG-PROVA1' nome = 'Prova 1' usuario = 'ZPESSOA' estado = 'A' )
                     ( agente_id = 'AG-PROVA2' nome = 'Prova 2' usuario = 'ZPESSOA' estado = 'A' ) ).
    go_env->insert_test_data( lt_ag ).
  ENDMETHOD.

  METHOD ch.
    DATA ls TYPE zaig_chamada.
    DATA lv_x TYPE x LENGTH 16.
    lv_x = |{ lines( mt_ch ) + 1 WIDTH = 32 ALIGN = RIGHT PAD = '0' }|.
    ls-id = lv_x.
    ls-dia = mv_dia.
    ls-hora = iv_hora.
    ls-agente_id = iv_agente.
    ls-usuario = iv_usuario.
    ls-metodo = iv_metodo.
    ls-ferramenta = COND #( WHEN iv_metodo = `tools/call` THEN `sap_ler_tabela` ).
    ls-resultado = iv_resultado.
    ls-motivo = iv_motivo.
    ls-regra = iv_regra.
    APPEND ls TO mt_ch.
  ENDMETHOD.

  METHOD qtd.
    IF iv_agente IS SUPPLIED.
      SELECT SUM( qtd ) FROM zaig_kpi_dia WHERE tipo = @iv_tipo AND agente = @iv_agente INTO @rv.
    ELSE.
      SELECT SUM( qtd ) FROM zaig_kpi_dia WHERE tipo = @iv_tipo INTO @rv.
    ENDIF.
  ENDMETHOD.

  METHOD chamadas_regra_unica.
    ch( iv_hora = '100000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'P' ).
    ch( iv_hora = '100100' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'P' ).
    ch( iv_hora = '100200' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_hora = '100300' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_metodo = `initialize` iv_resultado = 'P' ).
    ch( iv_hora = '100400' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_metodo = `tools/list` iv_resultado = 'P' ).
    ch( iv_hora = '100500' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_metodo = `tools/list` iv_resultado = 'B' iv_motivo = `AGENTE_SUSPENSO` ).
    ch( iv_hora = '110000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'E' ).
    go_env->insert_test_data( mt_ch ).
    DATA(lv_linhas) = zcl_aig_kpi_agregar=>recalcular( 35 ).
    cl_abap_unit_assert=>assert_equals( act = qtd( `CHAMADA` ) exp = 2 msg = `2 permitidas: o aperto de mao permitido nao conta` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( `BARRADA` ) exp = 2 msg = `2 barradas: o tools/list barrado conta` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( `ERRO` ) exp = 1 msg = `1 com erro` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `CHAMADA` iv_agente = `AG-UM` ) exp = 2 msg = `as permitidas sao do AG-UM` ).
    SELECT SINGLE hora FROM zaig_kpi_dia WHERE tipo = 'ERRO' INTO @DATA(lv_hora).
    cl_abap_unit_assert=>assert_equals( act = lv_hora exp = '11' msg = `a hora da linha` ).
    SELECT COUNT(*) FROM zaig_kpi_dia INTO @DATA(lv_db).
    cl_abap_unit_assert=>assert_equals( act = lv_linhas exp = lv_db msg = `o retorno e o numero de linhas gravadas` ).
  ENDMETHOD.

  METHOD sem_licenca_a_parte.
    ch( iv_hora = '090000' iv_resultado = 'B' iv_motivo = `SEM_LICENCA` ).
    ch( iv_hora = '090500' iv_usuario = `ZUSR1` iv_resultado = 'B' iv_motivo = `SEM_LICENCA` ).
    ch( iv_hora = '091000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'B' iv_motivo = `SEM_LICENCA` ).
    go_env->insert_test_data( mt_ch ).
    zcl_aig_kpi_agregar=>recalcular( 35 ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `BARRADA` iv_agente = `(sem licença)` ) exp = 3
                                        msg = `toda barrada sem licenca vai para o grupo (sem licenca), mesmo com agente` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `BARRADA` iv_agente = `AG-UM` ) exp = 0
                                        msg = `a falta de licenca nao pesa no agente` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( `BARRADA` ) exp = 3 msg = `o cartao de barradas continua contando as 3` ).
  ENDMETHOD.

  METHOD agente_pelo_usuario.
    ch( iv_hora = '080000' iv_usuario = `ZUSR1` iv_metodo = `initialize` iv_resultado = 'B' iv_motivo = `NAO_E_AGENTE` ).
    ch( iv_hora = '080100' iv_usuario = `ZPESSOA` iv_metodo = `initialize` iv_resultado = 'B' iv_motivo = `NAO_E_AGENTE` ).
    ch( iv_hora = '080200' iv_resultado = 'B' iv_motivo = `NAO_E_AGENTE` ).
    go_env->insert_test_data( mt_ch ).
    zcl_aig_kpi_agregar=>recalcular( 35 ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `BARRADA` iv_agente = `AG-UM` ) exp = 1
                                        msg = `o usuario com um agente so: a barrada vai para o agente` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `BARRADA` iv_agente = `ZPESSOA` ) exp = 1
                                        msg = `o usuario com dois agentes: fica o usuario` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `BARRADA` iv_agente = `(sem agente)` ) exp = 1
                                        msg = `sem agente e sem usuario: (sem agente)` ).
  ENDMETHOD.

  METHOD motivo_pelo_catalogo.
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'P06' titulo = 'Senha e credencial' vigia = 'P' gravidade = 'CRITICA' ) ).
    go_env->insert_test_data( lt_rg ).
    DATA lt_dp TYPE STANDARD TABLE OF zaig_rg_depara WITH EMPTY KEY.
    lt_dp = VALUE #( ( origem = 'P' id_antigo = 'R06' regra_id = 'P06' onde = 'Senha' ) ).
    go_env->insert_test_data( lt_dp ).
    ch( iv_hora = '100000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'B' iv_motivo = `REGRA_DE_GOVERNANCA` iv_regra = `R06` ).
    ch( iv_hora = '100100' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'B' iv_motivo = `REGRA_DE_GOVERNANCA` iv_regra = `P06` ).
    ch( iv_hora = '100200' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'P' iv_regra = `P06` ).
    go_env->insert_test_data( mt_ch ).
    zcl_aig_kpi_agregar=>recalcular( 35 ).
    SELECT SINGLE qtd FROM zaig_kpi_dia WHERE tipo = 'BARRADA' AND motivo = 'P06 Senha e credencial' INTO @DATA(lv_q).
    cl_abap_unit_assert=>assert_equals( act = lv_q exp = 2 msg = `o ID antigo e o novo somam na mesma linha "P06 Senha e credencial"` ).
    SELECT SINGLE motivo FROM zaig_kpi_dia WHERE tipo = 'CHAMADA' INTO @DATA(lv_m).
    cl_abap_unit_assert=>assert_equals( act = lv_m exp = '-' msg = `a permitida com regra (alerta) nao leva o rotulo de barrada` ).
  ENDMETHOD.

  METHOD fora_e_casos.
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'L10' titulo = 'SQL livre pelo Eclipse' vigia = 'L' gravidade = 'ALTA' ) ).
    go_env->insert_test_data( lt_rg ).
    DATA lt_fo TYPE STANDARD TABLE OF zaig_fora WITH EMPTY KEY.
    lt_fo = VALUE #( ( agente_id = 'AG-UM' dia = mv_dia hora = '140000' regra = 'L10' ip = '10.0.0.1' qtd = 3 )
                     ( agente_id = 'AG-UM' dia = mv_dia hora = '143000' regra = 'L10' ip = '10.0.0.2' qtd = 1 ) ).
    go_env->insert_test_data( lt_fo ).
    DATA lt_caso TYPE STANDARD TABLE OF zaig_rx_i_caso WITH EMPTY KEY.
    lt_caso = VALUE #( ( dia = mv_dia usuario = 'ZUSR1' gravidadenum = 3 regras = 2 vezes = 9 )
                       ( dia = mv_dia usuario = 'ZPESSOA' gravidadenum = 1 regras = 1 vezes = 2 ) ).
    go_env->insert_test_data( lt_caso ).
    DATA lt_ach TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    lt_ach = VALUE #( ( dia = mv_dia hora = '070000' regra = 'OK' usuario = 'ZUSR1' ip = '' )
                      ( dia = mv_dia hora = '083000' regra = 'L10' usuario = 'ZUSR1' ip = '' )
                      ( dia = mv_dia hora = '150000' regra = 'L08' usuario = 'ZUSR1' ip = '' ) ).
    go_env->insert_test_data( lt_ach ).
    zcl_aig_kpi_agregar=>recalcular( 35 ).
    SELECT SINGLE qtd FROM zaig_kpi_dia WHERE tipo = 'FORA' AND agente = 'AG-UM' AND motivo = 'F01 pela L10 SQL livre pelo Eclipse'
      INTO @DATA(lv_fora).
    cl_abap_unit_assert=>assert_equals( act = lv_fora exp = 2 msg = `FORA: uma por entrada (nao a qtd), com a regra do log que pegou` ).
    SELECT SINGLE hora, motivo FROM zaig_kpi_dia WHERE tipo = 'CASO' AND agente = 'AG-UM' INTO @DATA(ls_caso).
    cl_abap_unit_assert=>assert_equals( act = ls_caso-motivo exp = 'CRITICA' msg = `CASO: a pior gravidade` ).
    cl_abap_unit_assert=>assert_equals( act = ls_caso-hora exp = '08' msg = `CASO: a hora do 1o achado (o OK nao conta)` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `CASO` iv_agente = `ZPESSOA` ) exp = 1
                                        msg = `o caso da pessoa com dois agentes fica no usuario` ).
    SELECT SINGLE hora FROM zaig_kpi_dia WHERE tipo = 'CASO' AND agente = 'ZPESSOA' INTO @DATA(lv_h0).
    cl_abap_unit_assert=>assert_equals( act = lv_h0 exp = '00' msg = `CASO sem achado gravado: hora 00` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( `CASO` ) exp = 2 msg = `2 casos` ).
  ENDMETHOD.

  METHOD so_recalcula_o_periodo.
    DATA lt_k TYPE STANDARD TABLE OF zaig_kpi_dia WITH EMPTY KEY.
    lt_k = VALUE #( ( dia = sy-datum - 100 hora = '10' tipo = 'CHAMADA' agente = 'AG-VELHO' motivo = '-' qtd = 7 )
                    ( dia = mv_dia hora = '10' tipo = 'CHAMADA' agente = 'AG-UM' motivo = '-' qtd = 99 ) ).
    go_env->insert_test_data( lt_k ).
    ch( iv_hora = '100000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_resultado = 'P' ).
    go_env->insert_test_data( mt_ch ).
    zcl_aig_kpi_agregar=>recalcular( 35 ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `CHAMADA` iv_agente = `AG-VELHO` ) exp = 7
                                        msg = `o dia fora da janela fica como estava` ).
    cl_abap_unit_assert=>assert_equals( act = qtd( iv_tipo = `CHAMADA` iv_agente = `AG-UM` ) exp = 1
                                        msg = `o dia dentro da janela e refeito do log (nao soma ao velho)` ).
  ENDMETHOD.

  METHOD vazio.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_kpi_agregar=>recalcular( 35 ) exp = 0 msg = `sem log: 0 linhas` ).
    SELECT COUNT(*) FROM zaig_kpi_dia INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 0 msg = `sem log: a tabela fica vazia` ).
  ENDMETHOD.
ENDCLASS.

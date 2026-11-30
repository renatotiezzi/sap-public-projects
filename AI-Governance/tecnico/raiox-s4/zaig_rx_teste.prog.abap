REPORT zaig_rx_teste.
* Os testes do Monitor MCP (o antigo Raio-X) (ABAP Unit; o Speed Up dispara pelo ADT).
* LTC_CANARIO: o Speed Up faz acessos de teste com o usuario RXTIEZZI (SQL livre e previa do ADT,
* RFC_READ_TABLE); o teste roda o Raio-X sobre as fontes reais dos ultimos 30 minutos e falha
* se algum acesso passou sem ser identificado. A mensagem de falha lista o que foi achado.

CLASS ltc_canario DEFINITION FINAL FOR TESTING
  DURATION MEDIUM
  RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CONSTANTS c_usuario TYPE xubname VALUE 'RXTIEZZI'.
    METHODS acessos_de_teste_identificados FOR TESTING.
    METHODS lupa_monta_o_dossie FOR TESTING.
    METHODS origem_e_sistema FOR TESTING.
    METHODS app_mostra_os_achados FOR TESTING.
    METHODS chamar_o_app IMPORTING iv_caminho TYPE string EXPORTING ev_status TYPE i ev_corpo TYPE string.
ENDCLASS.

CLASS ltc_canario IMPLEMENTATION.
  METHOD acessos_de_teste_identificados.
    DATA lt_ach   TYPE zcl_aig_rx_regras=>ty_t_achados.
    DATA ls_a     TYPE zcl_aig_rx_regras=>ty_achado.
    DATA lt_ret   TYPE bapiret2_t.
    DATA lv_n     TYPE i.
    DATA lv_hora  TYPE t.
    DATA lt_r_user TYPE susr_t_range_4_xubname.
    DATA lv_lista TYPE string.
    DATA lv_falta TYPE string.

    lv_hora = sy-uzeit - 1800.
    IF lv_hora > sy-uzeit.
      lv_hora = '000000'.
    ENDIF.
    APPEND VALUE #( sign = 'I' option = 'EQ' low = c_usuario ) TO lt_r_user.
    zcl_aig_rx_regras=>executar( EXPORTING iv_de = sy-datum iv_hora_de = lv_hora
                                         iv_ate = sy-datum iv_hora_ate = sy-uzeit
                                         it_r_user = lt_r_user
                               IMPORTING et_achados = lt_ach ev_eventos = lv_n et_retorno = lt_ret ).
    LOOP AT lt_ach INTO ls_a.
      lv_lista = |{ lv_lista } ## { ls_a-regra } { ls_a-gravidade } u={ ls_a-usuario } ip={ ls_a-ip } n={ ls_a-qtd } { ls_a-primeiro }-{ ls_a-ultimo } det={ ls_a-detalhe }|.
    ENDLOOP.

    IF NOT line_exists( lt_ach[ regra = 'L10' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L10(SQL livre/previa ADT)|.
    ENDIF.
    IF NOT line_exists( lt_ach[ regra = 'L11' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L11(RFC_READ_TABLE)|.
    ENDIF.
    IF NOT line_exists( lt_ach[ regra = 'L13' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L13(codigo pelo ADT)|.
    ENDIF.
    IF NOT line_exists( lt_ach[ regra = 'L14' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L14(ativacao pelo ADT)|.
    ENDIF.
    IF NOT line_exists( lt_ach[ regra = 'L16' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L16(OData)|.
    ENDIF.
    IF NOT line_exists( lt_ach[ regra = 'L17' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L17(fora da linha de base)|.
    ENDIF.
    " Negativo: o Speed Up roda de um PC so (IP publico + rede local): L12 nao pode aparecer
    IF line_exists( lt_ach[ regra = 'L12' usuario = c_usuario ] ).
      lv_falta = |{ lv_falta } L12-falso(um PC so)|.
    ENDIF.

    cl_abap_unit_assert=>assert_initial(
      act  = lv_falta
      msg  = |Acesso de teste sem identificacao:{ lv_falta }|
      quit = if_aunit_constants=>no ).
    " Registro do que foi achado (aparece como aviso, sem falhar o teste)
    cl_abap_unit_assert=>fail( msg = |ACHADOS registros={ lv_n } achados={ lines( lt_ach ) }|
                               detail = lv_lista
                               level = if_aunit_constants=>tolerable
                               quit = if_aunit_constants=>no ).
  ENDMETHOD.

  METHOD origem_e_sistema.
    " Sem filtro de usuario: a L01 por origem (spray em usuarios que nao existem) e a L18 de configuracao
    " (o scripting no perfil) nao sao de um usuario so. Lista as L01 de origem e as L18 dos ultimos 30 minutos.
    DATA lt_ach   TYPE zcl_aig_rx_regras=>ty_t_achados.
    DATA ls_a     TYPE zcl_aig_rx_regras=>ty_achado.
    DATA lt_ret   TYPE bapiret2_t.
    DATA lv_n     TYPE i.
    DATA lv_hora  TYPE t.
    DATA lv_lista TYPE string.
    lv_hora = sy-uzeit - 1800.
    IF lv_hora > sy-uzeit.
      lv_hora = '000000'.
    ENDIF.
    zcl_aig_rx_regras=>executar( EXPORTING iv_de = sy-datum iv_hora_de = lv_hora
                                         iv_ate = sy-datum iv_hora_ate = sy-uzeit
                               IMPORTING et_achados = lt_ach ev_eventos = lv_n et_retorno = lt_ret ).
    LOOP AT lt_ach INTO ls_a WHERE ( regra = 'L01' AND ( usuario = '(varios)' OR ip = '(varias)' ) ) OR regra = 'L18' OR regra = 'L00'.
      lv_lista = |{ lv_lista } ## { ls_a-regra } { ls_a-gravidade } u={ ls_a-usuario } ip={ ls_a-ip } n={ ls_a-qtd } { ls_a-primeiro }-{ ls_a-ultimo } det={ ls_a-detalhe }|.
    ENDLOOP.
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_ach[ regra = 'L01' usuario = '(varios)' ] ) )
                                      msg = 'L01 por origem (spray) nao apareceu' quit = if_aunit_constants=>no ).
    cl_abap_unit_assert=>fail( msg = |ORIGEM registros={ lv_n } achados={ lines( lt_ach ) }|
                               detail = lv_lista
                               level = if_aunit_constants=>tolerable
                               quit = if_aunit_constants=>no ).
  ENDMETHOD.

  METHOD chamar_o_app.
    " O app do FLP pelo mesmo caminho que a tela usa: o OData V4 do servico ZUI_AIG_MONITOR
    DATA lo_http TYPE REF TO if_http_client.
    DATA lv_reason TYPE string.
    cl_http_client=>create_internal( IMPORTING client = lo_http ).
    cl_http_utility=>set_request_uri( request = lo_http->request uri = iv_caminho ).
    lo_http->request->set_method( 'GET' ).
    lo_http->send( ).
    lo_http->receive( ).
    lo_http->response->get_status( IMPORTING code = ev_status reason = lv_reason ).
    ev_corpo = lo_http->response->get_cdata( ).
    lo_http->close( ).
  ENDMETHOD.

  METHOD app_mostra_os_achados.
    DATA lv_status TYPE i.
    DATA lv_corpo  TYPE string.
    DATA lv_status2 TYPE i.
    DATA lv_corpo2  TYPE string.
    DATA lv_falta  TYPE string.
    chamar_o_app( EXPORTING iv_caminho = |/sap/opu/odata4/sap/zui_aig_monitor_o4/srvd/sap/zui_aig_monitor/0001/Achados?$filter=Usuario%20eq%20'{ c_usuario }'&$count=true|
                  IMPORTING ev_status = lv_status ev_corpo = lv_corpo ).
    IF lv_status <> 200.
      lv_falta = |{ lv_falta } achados-HTTP{ lv_status }|.
    ENDIF.
    IF lv_corpo NS '"L10"' OR lv_corpo NS '"L11"'.
      lv_falta = |{ lv_falta } achados-sem-R10-R11|.
    ENDIF.
    chamar_o_app( EXPORTING iv_caminho = |/sap/opu/odata4/sap/zui_aig_monitor_o4/srvd/sap/zui_aig_monitor/0001/Dossie?$filter=Usuario%20eq%20'{ c_usuario }'&$top=5&$count=true|
                  IMPORTING ev_status = lv_status2 ev_corpo = lv_corpo2 ).
    IF lv_status2 <> 200.
      lv_falta = |{ lv_falta } dossie-HTTP{ lv_status2 }|.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( act = lv_falta msg = |App sem:{ lv_falta }| quit = if_aunit_constants=>no ).
    cl_abap_unit_assert=>fail( msg = |APP achados={ lv_status } dossie={ lv_status2 }|
                               detail = |{ substring( val = lv_corpo len = nmin( val1 = 900 val2 = strlen( lv_corpo ) ) ) } ## { substring( val = lv_corpo2 len = nmin( val1 = 500 val2 = strlen( lv_corpo2 ) ) ) }|
                               level = if_aunit_constants=>tolerable quit = if_aunit_constants=>no ).
  ENDMETHOD.

  METHOD lupa_monta_o_dossie.
    DATA lt_lin   TYPE zcl_aig_rx_regras=>ty_t_dossie.
    DATA ls_lin   TYPE zcl_aig_rx_regras=>ty_linha_dossie.
    DATA lv_filtro TYPE string.
    DATA lv_hora  TYPE t.
    DATA lv_falta TYPE string.
    DATA lv_amostra TYPE string.
    DATA lv_k     TYPE i.
    lv_hora = sy-uzeit - 1800.
    IF lv_hora > sy-uzeit.
      lv_hora = '000000'.
    ENDIF.
    zcl_aig_rx_regras=>dossie( EXPORTING iv_usuario = c_usuario iv_de = sy-datum iv_hora_de = lv_hora
                                       iv_ate = sy-datum iv_hora_ate = sy-uzeit
                             IMPORTING et_linhas = lt_lin ev_filtro_sal = lv_filtro ).
    LOOP AT lt_lin INTO ls_lin WHERE fonte = 'HTTP' OR fonte = 'RFC'.
      lv_k = lv_k + 1.
      IF lv_k > 12.
        EXIT.
      ENDIF.
      lv_amostra = |{ lv_amostra } ## { ls_lin-quando } { ls_lin-fonte } { ls_lin-ip } { ls_lin-o_que }|.
    ENDLOOP.
    IF NOT line_exists( lt_lin[ fonte = 'STAT' ] ).
      lv_falta = |{ lv_falta } passos|.
    ENDIF.
    LOOP AT lt_lin TRANSPORTING NO FIELDS WHERE fonte = 'HTTP' AND o_que CS 'datapreview'.
      EXIT.
    ENDLOOP.
    IF sy-subrc <> 0.
      lv_falta = |{ lv_falta } HTTP-datapreview|.
    ENDIF.
    LOOP AT lt_lin TRANSPORTING NO FIELDS WHERE fonte = 'RFC' AND o_que CS 'READ_TABLE'.
      EXIT.
    ENDLOOP.
    IF sy-subrc <> 0.
      lv_falta = |{ lv_falta } RFC_READ_TABLE|.
    ENDIF.
    IF lv_filtro NS c_usuario.
      lv_falta = |{ lv_falta } filtro_SAL|.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( act = lv_falta msg = |Dossie sem:{ lv_falta }| quit = if_aunit_constants=>no ).
    cl_abap_unit_assert=>fail( msg = |DOSSIE linhas={ lines( lt_lin ) } filtro={ lv_filtro }| detail = lv_amostra
                               level = if_aunit_constants=>tolerable quit = if_aunit_constants=>no ).
  ENDMETHOD.
ENDCLASS.

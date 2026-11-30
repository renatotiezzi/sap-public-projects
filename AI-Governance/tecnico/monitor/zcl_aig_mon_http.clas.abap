CLASS zcl_aig_mon_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP 3.0 (AI Governance), 25/11/2026: o servico SICF /sap/bc/zaig/monitor, que o app Monitor usa.
*   GET /resumo?de=&ate=          os numeros, a serie, a linha do tempo e os casos do periodo
*   GET /frase?dia=&usuario=      a frase das atividades de um caso (para o cartao)
*   GET /caso?dia=&usuario=       o caso aberto: atividades, achados com o porque, chamadas e parecer
*   GET /dossie?dia=&usuario=     o detalhe tecnico (o dossie cru), ate 500 linhas
*   GET /chamadas?de=&ate=        as chamadas pela porta: por hora, por agente e a lista
*   GET /saude                    a saude da coleta, as excecoes e as regras com o porque
* So quem tem ZAIG_GOV VER (desde 27/11/2026, P1, ZCL_AIG_GOV). Abrir atividades e dossie fica registrado.
  PUBLIC SECTION.
    INTERFACES if_http_extension.
  PRIVATE SECTION.
    CLASS-METHODS responder
      IMPORTING io_server TYPE REF TO if_http_server iv_status TYPE i iv_json TYPE string.
ENDCLASS.

CLASS zcl_aig_mon_http IMPLEMENTATION.
  METHOD if_http_extension~handle_request.
    DATA(lv_metodo) = to_upper( server->request->get_header_field( '~request_method' ) ).
    DATA(lv_rota)   = to_lower( server->request->get_header_field( '~path_info' ) ).
    SHIFT lv_rota LEFT DELETING LEADING '/'.

    IF zcl_aig_mon_api=>pode_ler( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":"{ zcl_aig_gov=>sem( zcl_aig_gov=>c_ver ) }"\}| ).
      RETURN.
    ENDIF.
    IF lv_metodo <> 'GET'.
      responder( io_server = server iv_status = 405 iv_json = `{"ok":false,"mensagem":"O Monitor só lê."}` ).
      RETURN.
    ENDIF.

    TRY.
        DATA(lv_de)  = zcl_aig_mon_api=>data_de( iv = server->request->get_form_field( 'de' ) iv_padrao = sy-datum ).
        DATA(lv_ate) = zcl_aig_mon_api=>data_de( iv = server->request->get_form_field( 'ate' ) iv_padrao = lv_de ).
        DATA(lv_dia) = zcl_aig_mon_api=>data_de( iv = server->request->get_form_field( 'dia' ) iv_padrao = sy-datum ).
        DATA(lv_usr) = to_upper( server->request->get_form_field( 'usuario' ) ).
        IF lv_ate < lv_de.
          lv_ate = lv_de.
        ENDIF.
        IF lv_ate - lv_de > 92.
          lv_de = lv_ate - 92.
        ENDIF.
        CASE lv_rota.
          WHEN `resumo` OR ``.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>resumo( iv_de = lv_de iv_ate = lv_ate ) ).
          WHEN `frase`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>frase( iv_dia = lv_dia iv_usuario = lv_usr ) ).
          WHEN `caso`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>caso( iv_dia = lv_dia iv_usuario = lv_usr ) ).
          WHEN `dossie`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>dossie( iv_dia = lv_dia iv_usuario = lv_usr ) ).
          WHEN `chamadas`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>chamadas( iv_de = lv_de iv_ate = lv_ate ) ).
          WHEN `saude`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_mon_api=>saude( ) ).
          " A V2 (27/11/2026, P3/P4): a conta da Torre no banco; a V1 nao chama estas rotas
          WHEN `v2/kpi`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_torre2=>kpi(
              iv_de = lv_de iv_ate = lv_ate iv_por_hora = xsdbool( to_upper( server->request->get_form_field( 'hora' ) ) = 'X' )
              iv_pior_de = zcl_aig_mon_api=>data_de( iv = server->request->get_form_field( 'pde' ) iv_padrao = lv_de ) ) ).
          WHEN `v2/pedem`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_torre2=>pedem( ) ).
          WHEN `v2/casos`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_torre2=>casos( iv_de = lv_de iv_ate = lv_ate ) ).
          WHEN OTHERS.
            responder( io_server = server iv_status = 404 iv_json = `{"ok":false,"mensagem":"Rota desconhecida."}` ).
        ENDCASE.
      CATCH cx_root INTO DATA(lx).
        responder( io_server = server iv_status = 500
                   iv_json = `{"ok":false,"mensagem":` && zcl_aig_mon_api=>json( lx->get_text( ) ) && `}` ).
    ENDTRY.
  ENDMETHOD.

  METHOD responder.
    io_server->response->set_status( code = iv_status reason = COND #( WHEN iv_status = 200 THEN `OK` ELSE `Erro` ) ).
    io_server->response->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
    io_server->response->set_header_field( name = 'Cache-Control' value = 'no-store' ).
    io_server->response->set_cdata( iv_json ).
  ENDMETHOD.
ENDCLASS.

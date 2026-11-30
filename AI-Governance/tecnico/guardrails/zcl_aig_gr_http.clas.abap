CLASS zcl_aig_gr_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (Guardrails 3.0): o servico SICF /sap/bc/zaig/guardrails, que o app Guardrails usa.
*   GET  /resumo            as politicas (com o porque de cada regra), quem ficou fora, as ferramentas, o bloqueio
*   GET  /tabelas?q=        busca de tabela no dicionario, com a area e o aviso de sensivel
*   POST /montar            a politica do assistente em frases e blocos (sem gravar)
*   POST /simular           esta chamada passaria? (o agente cadastrado ou a politica em edicao)
*   POST /salvar            grava a politica (o perfil da porta) e liga os agentes
*   POST /config            o modo do bloqueio e a simulacao
*   POST /apagar            apaga um acesso da empresa sem IA ligada (Regras e agentes, 25/11)
*   GET  /usuario?u=        o usuario SAP de uma IA: existe, de pessoa ou tecnico, de outra IA (IAs e agentes, 25/11)
* Ver pede ZAIG_GOV VER; mudar (salvar, config, apagar) pede ZAIG_GOV CONF, desde 27/11/2026 (P1, ZCL_AIG_GOV)
* (item 3 da docs/AUDITORIA_DE_PRODUTO.md). Gravacao pede o cabecalho
* X-Requested-With (um site de fora nao consegue mandar sem o navegador perguntar antes).
  PUBLIC SECTION.
    INTERFACES if_http_extension.
  PRIVATE SECTION.
    CLASS-METHODS responder
      IMPORTING io_server TYPE REF TO if_http_server iv_status TYPE i iv_json TYPE string.
ENDCLASS.

CLASS zcl_aig_gr_http IMPLEMENTATION.
  METHOD if_http_extension~handle_request.
    DATA(lv_metodo) = to_upper( server->request->get_header_field( '~request_method' ) ).
    DATA(lv_rota)   = to_lower( server->request->get_header_field( '~path_info' ) ).
    SHIFT lv_rota LEFT DELETING LEADING '/'.

    IF zcl_aig_gr_api=>pode_ler( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":"{ zcl_aig_gov=>sem( zcl_aig_gov=>c_ver ) }"\}| ).
      RETURN.
    ENDIF.
    IF zcl_aig_gr_api=>muda( iv_metodo = lv_metodo iv_rota = lv_rota ) = abap_true AND zcl_aig_gr_api=>pode_mudar( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":"{ zcl_aig_gov=>sem( zcl_aig_gov=>c_conf ) }"\}| ).
      RETURN.
    ENDIF.
    IF lv_metodo = 'POST' AND server->request->get_header_field( 'x-requested-with' ) IS INITIAL.
      responder( io_server = server iv_status = 403 iv_json = `{"ok":false,"mensagem":"Pedido sem o cabeçalho do app."}` ).
      RETURN.
    ENDIF.

    " P2 (27/11/2026, §9.5): na V2 (cabecalho x-aig-v2), as rotas que gravam configuracao (o acesso e a configuracao)
    " seguem a SCC4 pela ZCL_AIG_CUST; a V1 nao manda o cabecalho e segue igual
    DATA(lv_cfg) = xsdbool( server->request->get_header_field( 'x-aig-v2' ) = 'X' AND lv_metodo = 'POST'
                            AND ( lv_rota = `salvar` OR lv_rota = `apagar` OR lv_rota = `config` ) ).
    DATA: lv_modo TYPE string, lv_req TYPE string, lv_st TYPE i, lv_recusa TYPE string.
    IF lv_cfg = abap_true.
      zcl_aig_cust=>antes( EXPORTING io_request = server->request
                                     it_chaves = COND #( WHEN lv_rota = `config`
                                       THEN VALUE #( ( tabela = 'ZAIG_CONFIG' chave = `*` ) )
                                       ELSE VALUE #( ( tabela = 'ZAIG_PERFIL' chave = `*` ) ( tabela = 'ZAIG_PERMIS' chave = `*` )
                                                     ( tabela = 'ZAIG_PERF_FUN' chave = `*` ) ) )
                           IMPORTING ev_modo = lv_modo ev_request = lv_req ev_status = lv_st ev_json = lv_recusa ).
      IF lv_st <> 0.
        responder( io_server = server iv_status = lv_st iv_json = lv_recusa ).
        RETURN.
      ENDIF.
    ENDIF.

    TRY.
        DATA(lv_corpo) = server->request->get_cdata( ).
        IF lv_cfg = abap_true.
          DATA(lv_json) = SWITCH string( lv_rota
            WHEN `salvar` THEN zcl_aig_gr_api=>salvar( lv_corpo )
            WHEN `apagar` THEN zcl_aig_gr_api=>apagar( lv_corpo )
            WHEN `config` THEN zcl_aig_gr_api=>config( lv_corpo ) ).
          zcl_aig_cust=>depois( EXPORTING iv_modo = lv_modo iv_request = lv_req it_chaves = VALUE #( )
                                CHANGING cv_json = lv_json ).
          responder( io_server = server iv_status = 200 iv_json = lv_json ).
          RETURN.
        ENDIF.
        CASE lv_metodo && ` ` && lv_rota.
          WHEN `GET resumo` OR `GET `.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>resumo( ) ).
          WHEN `GET tabelas`.
            responder( io_server = server iv_status = 200
                       iv_json = zcl_aig_gr_api=>tabelas( server->request->get_form_field( 'q' ) ) ).
          WHEN `GET usuario`.
            responder( io_server = server iv_status = 200
                       iv_json = zcl_aig_gr_api=>usuario( server->request->get_form_field( 'u' ) ) ).
          WHEN `POST montar`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>montar( lv_corpo ) ).
          WHEN `POST simular`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>simular( lv_corpo ) ).
          WHEN `POST salvar`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>salvar( lv_corpo ) ).
          WHEN `POST apagar`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>apagar( lv_corpo ) ).
          WHEN `GET v2/ias`.
            " So a IA & Agentes V2 usa (26/11/2026); a logica mora na ZCL_AIG_IA2
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_ia2=>ias( ) ).
          WHEN `GET v2/cust`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_cust=>estado( ) ).
          WHEN `POST v2/cust/nova`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_cust=>nova_json( lv_corpo ) ).
          WHEN `POST v2/pedir-usuarios`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_ia2=>pedir_usuarios( ) ).
          WHEN `POST config`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_gr_api=>config( lv_corpo ) ).
          WHEN OTHERS.
            responder( io_server = server iv_status = 404 iv_json = `{"ok":false,"mensagem":"Rota desconhecida."}` ).
        ENDCASE.
      CATCH cx_root INTO DATA(lx).
        responder( io_server = server iv_status = 500
                   iv_json = `{"ok":false,"mensagem":` && zcl_aig_gr_api=>json( lx->get_text( ) ) && `}` ).
    ENDTRY.
  ENDMETHOD.

  METHOD responder.
    io_server->response->set_status( code = iv_status reason = COND #( WHEN iv_status = 200 THEN `OK` ELSE `Erro` ) ).
    io_server->response->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
    io_server->response->set_header_field( name = 'Cache-Control' value = 'no-store' ).
    io_server->response->set_cdata( iv_json ).
  ENDMETHOD.
ENDCLASS.

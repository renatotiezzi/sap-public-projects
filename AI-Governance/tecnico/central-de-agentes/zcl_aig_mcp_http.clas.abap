CLASS zcl_aig_mcp_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: o servidor MCP dentro do SAP.
* Handler do servico SICF /sap/bc/zaig/mcp. Fala MCP por HTTP (JSON-RPC 2.0), um pedido por POST, sem sessao.
* O SAP autentica o usuario antes; quem decide e a porta (ZCL_AIG_PORTA).
  PUBLIC SECTION.
    INTERFACES if_http_extension.
ENDCLASS.

CLASS zcl_aig_mcp_http IMPLEMENTATION.
  METHOD if_http_extension~handle_request.
    DATA(lv_metodo) = server->request->get_header_field( '~request_method' ).
    IF lv_metodo <> 'POST'.
      " Sem fluxo SSE nesta versao: o MCP por HTTP aceita o 405 no GET
      server->response->set_status( code = 405 reason = 'Method Not Allowed' ).
      server->response->set_header_field( name = 'Allow' value = 'POST' ).
      RETURN.
    ENDIF.

    DATA(lv_corpo) = server->request->get_cdata( ).
    DATA(lv_ip)    = server->request->get_header_field( '~remote_addr' ).
    DATA(ls_resposta) = zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = lv_ip ).
    COMMIT WORK.

    IF ls_resposta-status = 202.
      server->response->set_status( code = 202 reason = 'Accepted' ).
      RETURN.
    ENDIF.
    server->response->set_status( code = ls_resposta-status reason = 'OK' ).
    server->response->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
    server->response->set_header_field( name = 'Cache-Control' value = 'no-store' ).
    server->response->set_cdata( ls_resposta-corpo ).
  ENDMETHOD.
ENDCLASS.

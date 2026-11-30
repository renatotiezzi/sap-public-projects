CLASS zcl_aig_rg_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: o servico SICF /sap/bc/zaig/regras, que o app Regras usa.
*   GET  /catalogo          os modelos, as regras por grupo (estado, efeito, parametros, excecoes, quebras em 7 dias)
*   GET  /quebras?regra=    as quebras da regra nos ultimos 7 dias e o rastro das mudancas
*   POST /ligar             {regra, ligada}
*   POST /efeito            {regra, efeito}            B barrar, A alertar, M esconder, S alertar e suspender
*   POST /parametros        {regra, params:[{param, valor}]}
*   POST /excecao           {regra, agente, motivo, validoAte, remover}
*   POST /modelo            {modelo, ativar}
*   POST /montar            o assistente: a frase e quantas chamadas de 7 dias a regra pegaria (sem gravar)
*   POST /criar             a regra da empresa (E01...), ligada ao nascer
*   POST /apagar            {regra} so a regra da empresa
*   GET  /categorias        as categorias de dado: os criterios, as excecoes, as funcoes e o uso em 7 dias (25/11)
*   GET  /classificar?objeto= em que categoria cai o objeto (so para conferir) e por que
*   POST /excecao_categoria {objeto, categoria, motivo, remover} a excecao da empresa
*   POST /funcao            {titulo, descricao, categorias[], ferramentas[]} ou {funcao, remover}: a funcao da empresa
*   (montar e criar recebem {funcao1, funcao2, agente, sistema, horaDe, horaAte, volume, efeito}: nenhuma tabela)
* Ver pede ZAIG_GOV VER; mudar (todo POST menos o montar) pede ZAIG_GOV CONF (desde 27/11/2026, P1, ZCL_AIG_GOV),
* como a Central (RAP), desde 25/11/2026 (item 3 da docs/AUDITORIA_DE_PRODUTO.md). Gravacao pede o cabecalho
* X-Requested-With (um site de fora nao consegue mandar sem o navegador perguntar antes).
  PUBLIC SECTION.
    INTERFACES if_http_extension.
  PRIVATE SECTION.
    CLASS-METHODS responder
      IMPORTING io_server TYPE REF TO if_http_server iv_status TYPE i iv_json TYPE string.
    "! P2 (27/11/2026): as chaves que uma rota de configuracao grava, para a request (so a V2)
    CLASS-METHODS chaves
      IMPORTING iv_rota TYPE string iv_corpo TYPE string
      RETURNING VALUE(rt) TYPE zcl_aig_cust=>ty_t_chave.
ENDCLASS.

CLASS zcl_aig_rg_http IMPLEMENTATION.
  METHOD if_http_extension~handle_request.
    DATA(lv_metodo) = to_upper( server->request->get_header_field( '~request_method' ) ).
    DATA(lv_rota)   = to_lower( server->request->get_header_field( '~path_info' ) ).
    SHIFT lv_rota LEFT DELETING LEADING '/'.

    IF zcl_aig_rg_api=>pode_ler( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":"{ zcl_aig_gov=>sem( zcl_aig_gov=>c_ver ) }"\}| ).
      RETURN.
    ENDIF.
    IF zcl_aig_rg_api=>muda( iv_metodo = lv_metodo iv_rota = lv_rota ) = abap_true AND zcl_aig_rg_api=>pode_mudar( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":"{ zcl_aig_gov=>sem( zcl_aig_gov=>c_conf ) }"\}| ).
      RETURN.
    ENDIF.
    IF lv_metodo = 'POST' AND server->request->get_header_field( 'x-requested-with' ) IS INITIAL.
      responder( io_server = server iv_status = 403 iv_json = `{"ok":false,"mensagem":"Pedido sem o cabeçalho do app."}` ).
      RETURN.
    ENDIF.

    " P2 (27/11/2026, aprovação 2.7, §9.5): na V2 (cabeçalho x-aig-v2), a rota que grava configuração segue a SCC4.
    " FECHADO recusa; REQUEST pede a request (cabeçalho x-aig-request) e grava as chaves nela; LIVRE grava e avisa.
    " A V1 não manda o cabeçalho e segue como estava.
    DATA(lv_v2) = xsdbool( server->request->get_header_field( 'x-aig-v2' ) = 'X' ).
    DATA(lv_cfg) = xsdbool( lv_v2 = abap_true AND lv_metodo = 'POST' AND (
      lv_rota = `ligar` OR lv_rota = `efeito` OR lv_rota = `parametros` OR lv_rota = `modelo` OR lv_rota = `criar`
      OR lv_rota = `apagar` OR lv_rota = `excecao_categoria` OR lv_rota = `funcao` ) ).
    DATA: lv_modo TYPE string, lv_req TYPE string, lv_st TYPE i, lv_recusa TYPE string.
    IF lv_cfg = abap_true.
      zcl_aig_cust=>antes( EXPORTING io_request = server->request
                                     it_chaves = chaves( iv_rota = lv_rota iv_corpo = server->request->get_cdata( ) )
                           IMPORTING ev_modo = lv_modo ev_request = lv_req ev_status = lv_st ev_json = lv_recusa ).
      IF lv_st <> 0.
        responder( io_server = server iv_status = lv_st iv_json = lv_recusa ).
        RETURN.
      ENDIF.
    ENDIF.

    TRY.
        DATA(lv_corpo) = server->request->get_cdata( ).
        DATA(lv_json) = SWITCH string( lv_metodo && ` ` && lv_rota
          WHEN `GET catalogo` OR `GET ` THEN zcl_aig_rg_api=>catalogo( )
          WHEN `GET quebras`   THEN zcl_aig_rg_api=>quebras( server->request->get_form_field( 'regra' ) )
          WHEN `POST ligar`    THEN zcl_aig_rg_api=>ligar( lv_corpo )
          WHEN `POST efeito`   THEN zcl_aig_rg_api=>efeito( lv_corpo )
          WHEN `POST parametros` THEN zcl_aig_rg_api=>parametros( lv_corpo )
          WHEN `POST excecao`  THEN zcl_aig_rg_api=>excecao( lv_corpo )
          WHEN `POST modelo`   THEN zcl_aig_rg_api=>modelo( lv_corpo )
          WHEN `POST montar`   THEN zcl_aig_rg_api=>montar( lv_corpo )
          WHEN `POST criar`    THEN zcl_aig_rg_api=>criar( lv_corpo )
          WHEN `POST apagar`   THEN zcl_aig_rg_api=>apagar( lv_corpo )
          WHEN `GET categorias` THEN zcl_aig_rg_api=>categorias( )
          WHEN `GET classificar` THEN zcl_aig_rg_api=>classificar( server->request->get_form_field( 'objeto' ) )
          WHEN `POST excecao_categoria` THEN zcl_aig_rg_api=>excecao_categoria( lv_corpo )
          WHEN `POST funcao`   THEN zcl_aig_rg_api=>funcao( lv_corpo )
          " A V2 do Guardrails (26/11/2026): "pede atencao" e a serie dos 7 dias; a V1 nao chama
          WHEN `GET v2/atencao` THEN zcl_aig_rg2=>atencao( )
          " P2: o modo da SCC4 e as requests do usuario, e a request nova (o dialogo da V2)
          WHEN `GET v2/cust` THEN zcl_aig_cust=>estado( )
          WHEN `POST v2/cust/nova` THEN zcl_aig_cust=>nova_json( lv_corpo ) ).
        IF lv_cfg = abap_true.
          zcl_aig_cust=>depois( EXPORTING iv_modo = lv_modo iv_request = lv_req it_chaves = VALUE #( )
                                CHANGING cv_json = lv_json ).
        ENDIF.
        IF lv_json IS INITIAL.
          responder( io_server = server iv_status = 404 iv_json = `{"ok":false,"mensagem":"Rota desconhecida."}` ).
        ELSE.
          responder( io_server = server iv_status = 200 iv_json = lv_json ).
        ENDIF.
      CATCH cx_root INTO DATA(lx).
        responder( io_server = server iv_status = 500
                   iv_json = `{"ok":false,"mensagem":` && zcl_aig_rg_api=>json( lx->get_text( ) ) && `}` ).
    ENDTRY.
  ENDMETHOD.

  METHOD chaves.
    " A chave da linha que a rota grava (generica com *, que a E071K aceita); sem a regra no corpo, a tabela inteira
    TYPES: BEGIN OF ty_c,
             regra  TYPE string,
             modelo TYPE string,
             objeto TYPE string,
           END OF ty_c.
    DATA ls TYPE ty_c.
    /ui2/cl_json=>deserialize( EXPORTING json = iv_corpo CHANGING data = ls ).
    DATA(lv_regra) = to_upper( condense( ls-regra ) ).
    CASE iv_rota.
      WHEN `ligar` OR `efeito` OR `parametros`.
        APPEND VALUE #( tabela = 'ZAIG_RG_EST' chave = COND #( WHEN lv_regra IS INITIAL THEN `*` ELSE lv_regra && `*` ) ) TO rt.
      WHEN `modelo`.
        " A linha do modelo (ZAIG_MODELO_EST) e o estado das regras que ele liga ou desliga, nao a ZAIG_RG_EST inteira
        DATA(lv_mod) = to_upper( condense( ls-modelo ) ).
        APPEND VALUE #( tabela = 'ZAIG_MODELO_EST' chave = COND #( WHEN lv_mod IS INITIAL THEN `*` ELSE lv_mod && `*` ) ) TO rt.
        SELECT regra_id FROM zaig_modelo_rg WHERE modelo_id = @lv_mod INTO TABLE @DATA(lt_rm).
        LOOP AT lt_rm INTO DATA(ls_rm).
          APPEND VALUE #( tabela = 'ZAIG_RG_EST' chave = condense( CONV string( ls_rm-regra_id ) ) && `*` ) TO rt.
        ENDLOOP.
      WHEN `criar` OR `apagar`.
        APPEND VALUE #( tabela = 'ZAIG_RG_EMP' chave = COND #( WHEN lv_regra IS INITIAL THEN `*` ELSE lv_regra && `*` ) ) TO rt.
        APPEND VALUE #( tabela = 'ZAIG_RG_EST' chave = COND #( WHEN lv_regra IS INITIAL THEN `*` ELSE lv_regra && `*` ) ) TO rt.
      WHEN `excecao_categoria`.
        DATA(lv_obj) = to_upper( condense( ls-objeto ) ).
        APPEND VALUE #( tabela = 'ZAIG_CAT_EXC' chave = COND #( WHEN lv_obj IS INITIAL THEN `*` ELSE lv_obj && `*` ) ) TO rt.
      WHEN `funcao`.
        APPEND VALUE #( tabela = 'ZAIG_FUNCAO' chave = `*` ) TO rt.
    ENDCASE.
  ENDMETHOD.

  METHOD responder.
    io_server->response->set_status( code = iv_status reason = COND #( WHEN iv_status = 200 THEN `OK` ELSE `Erro` ) ).
    io_server->response->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
    io_server->response->set_header_field( name = 'Cache-Control' value = 'no-store' ).
    io_server->response->set_cdata( iv_json ).
  ENDMETHOD.
ENDCLASS.

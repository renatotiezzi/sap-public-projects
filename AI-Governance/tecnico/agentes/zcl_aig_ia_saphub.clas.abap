CLASS zcl_aig_ia_saphub DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: o adaptador do Generative AI Hub da SAP (SAP AI Core,
* servico de orquestracao, formato v2 com ferramentas no padrao OpenAI).
* De ZAIG_AG_CHAVE (adaptador SAPHUB): endereco = a URL de completion do deployment de orquestracao;
* token_url, cliente_id e segredo = o service key do AI Core (OAuth client credentials); grupo = o resource group.
* NAO PROVADO: falta um BTP com o AI Core no plano extended para testar.
  PUBLIC SECTION.
    INTERFACES zif_aig_ia.
    CONSTANTS c_adaptador TYPE zaig_ag_chave-adaptador VALUE 'SAPHUB'.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_funcao,
             name      TYPE string,
             arguments TYPE string,
           END OF ty_funcao,
           BEGIN OF ty_tool_call,
             id       TYPE string,
             function TYPE ty_funcao,
           END OF ty_tool_call,
           BEGIN OF ty_mensagem,
             content    TYPE string,
             tool_calls TYPE STANDARD TABLE OF ty_tool_call WITH EMPTY KEY,
           END OF ty_mensagem,
           BEGIN OF ty_escolha,
             message       TYPE ty_mensagem,
             finish_reason TYPE string,
           END OF ty_escolha,
           BEGIN OF ty_uso,
             prompt_tokens     TYPE i,
             completion_tokens TYPE i,
           END OF ty_uso,
           BEGIN OF ty_final,
             choices TYPE STANDARD TABLE OF ty_escolha WITH EMPTY KEY,
             usage   TYPE ty_uso,
           END OF ty_final,
           BEGIN OF ty_erro,
             message TYPE string,
           END OF ty_erro,
           BEGIN OF ty_resp,
             final_result         TYPE ty_final,
             orchestration_result TYPE ty_final,
             error                TYPE ty_erro,
           END OF ty_resp,
           BEGIN OF ty_token,
             access_token TYPE string,
           END OF ty_token.
    METHODS token
      IMPORTING iv_url        TYPE string
                iv_cliente    TYPE string
                iv_segredo    TYPE string
      EXPORTING ev_token      TYPE string
                ev_erro       TYPE string.
    CLASS-METHODS j
      IMPORTING iv        TYPE string
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_ia_saphub IMPLEMENTATION.
  METHOD zif_aig_ia~conversar.
    SELECT SINGLE endereco, token_url, cliente_id, segredo, grupo FROM zaig_ag_chave
      WHERE adaptador = @c_adaptador INTO @DATA(ls_conta).
    IF sy-subrc <> 0 OR ls_conta-segredo IS INITIAL OR ls_conta-endereco IS INITIAL.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = `A conta do Generative AI Hub não está cadastrada (programa ZAIG_AG_CONTA).`.
      RETURN.
    ENDIF.
    token( EXPORTING iv_url = CONV #( ls_conta-token_url ) iv_cliente = CONV #( ls_conta-cliente_id )
                     iv_segredo = CONV #( ls_conta-segredo )
           IMPORTING ev_token = DATA(lv_token) ev_erro = DATA(lv_erro) ).
    IF lv_erro IS NOT INITIAL.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = lv_erro.
      RETURN.
    ENDIF.

    " As mensagens no formato OpenAI (o da orquestracao)
    DATA lt_m TYPE string_table.
    APPEND |\{"role":"system","content":{ j( iv_sistema ) }\}| TO lt_m.
    LOOP AT it_mensagens INTO DATA(ls_msg).
      LOOP AT ls_msg-resultados INTO DATA(ls_res).
        APPEND |\{"role":"tool","tool_call_id":{ j( ls_res-id ) },"content":{ j( ls_res-conteudo ) }\}| TO lt_m.
      ENDLOOP.
      IF ls_msg-papel = `assistant`.
        DATA lt_tc TYPE string_table.
        CLEAR lt_tc.
        LOOP AT ls_msg-chamadas INTO DATA(ls_c).
          APPEND |\{"id":{ j( ls_c-id ) },"type":"function","function":\{"name":{ j( ls_c-nome ) },"arguments":{ j( ls_c-entrada ) }\}\}| TO lt_tc.
        ENDLOOP.
        APPEND |\{"role":"assistant","content":{ j( ls_msg-texto ) }| &&
               COND string( WHEN lt_tc IS NOT INITIAL THEN |,"tool_calls":[{ concat_lines_of( table = lt_tc sep = `,` ) }]| ) &&
               `}` TO lt_m.
      ELSEIF ls_msg-texto IS NOT INITIAL.
        APPEND |\{"role":"user","content":{ j( ls_msg-texto ) }\}| TO lt_m.
      ENDIF.
    ENDLOOP.
    DATA lt_f TYPE string_table.
    LOOP AT it_ferramentas INTO DATA(ls_f).
      APPEND |\{"type":"function","function":\{"name":{ j( ls_f-nome ) },"description":{ j( ls_f-descricao ) },"parameters":{ ls_f-esquema }\}\}| TO lt_f.
    ENDLOOP.
    DATA(lv_corpo) = |\{"config":\{"modules":\{"prompt_templating":\{"prompt":\{"template":[{ concat_lines_of( table = lt_m sep = `,` ) }]| &&
                     COND string( WHEN lt_f IS NOT INITIAL THEN |,"tools":[{ concat_lines_of( table = lt_f sep = `,` ) }]| ) &&
                     |\},"model":\{"name":{ j( iv_modelo ) },"params":\{"max_tokens":{ iv_max_tokens }\}\}\}\}\}\}|.

    DATA lo_http TYPE REF TO if_http_client.
    cl_http_client=>create_by_url( EXPORTING url = CONV #( ls_conta-endereco ) ssl_id = 'ANONYM'
                                   IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = `Não criou o cliente HTTP para o Generative AI Hub.`.
      RETURN.
    ENDIF.
    lo_http->request->set_method( `POST` ).
    lo_http->request->set_header_field( name = `content-type`      value = `application/json` ).
    lo_http->request->set_header_field( name = `authorization`     value = |Bearer { lv_token }| ).
    lo_http->request->set_header_field( name = `ai-resource-group` value = COND string(
      WHEN ls_conta-grupo IS INITIAL THEN `default` ELSE CONV string( ls_conta-grupo ) ) ).
    lo_http->request->set_cdata( lv_corpo ).
    lo_http->send( EXPORTING timeout = 180 EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc = 0.
      lo_http->receive( EXCEPTIONS OTHERS = 2 ).
    ENDIF.
    IF sy-subrc <> 0.
      lo_http->get_last_error( IMPORTING message = DATA(lv_msg) ).
      lo_http->close( ).
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = |A chamada ao Generative AI Hub falhou: { lv_msg }|.
      RETURN.
    ENDIF.
    lo_http->response->get_status( IMPORTING code = DATA(lv_status) ).
    DATA(lv_json) = lo_http->response->get_cdata( ).
    lo_http->close( ).

    DATA ls_resp TYPE ty_resp.
    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = lv_json CHANGING data = ls_resp ).
      CATCH cx_root.
        CLEAR ls_resp.
    ENDTRY.
    IF lv_status <> 200.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = |Generative AI Hub HTTP { lv_status }: { ls_resp-error-message }|.
      RETURN.
    ENDIF.
    DATA(ls_final) = COND ty_final( WHEN ls_resp-final_result-choices IS NOT INITIAL THEN ls_resp-final_result
                                    ELSE ls_resp-orchestration_result ).
    rs_resposta-tokens_entrada = ls_final-usage-prompt_tokens.
    rs_resposta-tokens_saida   = ls_final-usage-completion_tokens.
    IF ls_final-choices IS INITIAL.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = `O Generative AI Hub respondeu sem escolha.`.
      RETURN.
    ENDIF.
    DATA(ls_esc) = ls_final-choices[ 1 ].
    rs_resposta-texto = ls_esc-message-content.
    LOOP AT ls_esc-message-tool_calls INTO DATA(ls_tc).
      APPEND VALUE #( id = ls_tc-id nome = ls_tc-function-name
                      entrada = COND #( WHEN ls_tc-function-arguments IS INITIAL THEN `{}`
                                        ELSE ls_tc-function-arguments ) ) TO rs_resposta-chamadas.
    ENDLOOP.
    rs_resposta-parada = COND #( WHEN rs_resposta-chamadas IS NOT INITIAL THEN `ferramenta`
                                 WHEN ls_esc-finish_reason = `length` THEN `limite`
                                 ELSE `fim` ).
  ENDMETHOD.

  METHOD token.
    DATA lo_http TYPE REF TO if_http_client.
    cl_http_client=>create_by_url( EXPORTING url = |{ iv_url }?grant_type=client_credentials| ssl_id = 'ANONYM'
                                   IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      ev_erro = `Não criou o cliente HTTP para o token do AI Core.`.
      RETURN.
    ENDIF.
    lo_http->request->set_method( `POST` ).
    lo_http->authenticate( username = iv_cliente password = iv_segredo ).
    lo_http->send( EXPORTING timeout = 60 EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc = 0.
      lo_http->receive( EXCEPTIONS OTHERS = 2 ).
    ENDIF.
    IF sy-subrc <> 0.
      lo_http->get_last_error( IMPORTING message = DATA(lv_msg) ).
      ev_erro = |O token do AI Core falhou: { lv_msg }|.
      lo_http->close( ).
      RETURN.
    ENDIF.
    DATA ls_tok TYPE ty_token.
    /ui2/cl_json=>deserialize( EXPORTING json = lo_http->response->get_cdata( ) CHANGING data = ls_tok ).
    lo_http->close( ).
    ev_token = ls_tok-access_token.
    IF ev_token IS INITIAL.
      ev_erro = `O AI Core não devolveu o token.`.
    ENDIF.
  ENDMETHOD.

  METHOD j.
    rv = /ui2/cl_json=>serialize( data = iv ).
    IF rv IS INITIAL.
      rv = `""`.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

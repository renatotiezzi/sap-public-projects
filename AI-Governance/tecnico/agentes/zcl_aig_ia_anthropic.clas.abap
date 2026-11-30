CLASS zcl_aig_ia_anthropic DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: o adaptador da Anthropic (a API de mensagens).
* A chave e o endereco vem de ZAIG_AG_CHAVE (adaptador ANTHROPIC), gravados pelo programa ZAIG_AG_CONTA,
* em que o proprio cliente digita a chave. A chamada sai por HTTPS com o PSE anonimo (STRUST).
  PUBLIC SECTION.
    INTERFACES zif_aig_ia.
    CONSTANTS c_adaptador TYPE zaig_ag_chave-adaptador VALUE 'ANTHROPIC'.
    CONSTANTS c_endereco  TYPE string VALUE `https://api.anthropic.com/v1/messages`.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_bloco,
             type  TYPE string,
             text  TYPE string,
             id    TYPE string,
             name  TYPE string,
             input TYPE REF TO data,
           END OF ty_bloco,
           BEGIN OF ty_uso,
             input_tokens  TYPE i,
             output_tokens TYPE i,
           END OF ty_uso,
           BEGIN OF ty_erro,
             type    TYPE string,
             message TYPE string,
           END OF ty_erro,
           BEGIN OF ty_resp,
             content     TYPE STANDARD TABLE OF ty_bloco WITH EMPTY KEY,
             stop_reason TYPE string,
             usage       TYPE ty_uso,
             error       TYPE ty_erro,
           END OF ty_resp.
    METHODS corpo
      IMPORTING iv_sistema     TYPE string
                it_mensagens   TYPE zif_aig_ia=>ty_t_msg
                it_ferramentas TYPE zif_aig_ia=>ty_t_ferramenta
                iv_modelo      TYPE string
                iv_max_tokens  TYPE i
      RETURNING VALUE(rv)      TYPE string.
    CLASS-METHODS j
      IMPORTING iv        TYPE string
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS cru
      IMPORTING iv        TYPE string
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_ia_anthropic IMPLEMENTATION.
  METHOD zif_aig_ia~conversar.
    SELECT SINGLE endereco, segredo FROM zaig_ag_chave WHERE adaptador = @c_adaptador
      INTO @DATA(ls_conta).
    IF sy-subrc <> 0 OR ls_conta-segredo IS INITIAL.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = `A conta da Anthropic não está cadastrada (programa ZAIG_AG_CONTA).`.
      RETURN.
    ENDIF.
    DATA(lv_url) = COND string( WHEN ls_conta-endereco IS INITIAL THEN c_endereco
                                ELSE CONV string( ls_conta-endereco ) ).

    DATA lo_http TYPE REF TO if_http_client.
    cl_http_client=>create_by_url( EXPORTING url = lv_url ssl_id = 'ANONYM'
                                   IMPORTING client = lo_http
                                   EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = |Não criou o cliente HTTP para { lv_url }.|.
      RETURN.
    ENDIF.
    lo_http->request->set_method( `POST` ).
    lo_http->request->set_header_field( name = `content-type`      value = `application/json` ).
    lo_http->request->set_header_field( name = `anthropic-version` value = `2023-06-01` ).
    lo_http->request->set_header_field( name = `x-api-key`         value = CONV string( ls_conta-segredo ) ).
    lo_http->request->set_cdata( corpo( iv_sistema = iv_sistema it_mensagens = it_mensagens
                                        it_ferramentas = it_ferramentas iv_modelo = iv_modelo
                                        iv_max_tokens = iv_max_tokens ) ).
    lo_http->send( EXPORTING timeout = 180 EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc = 0.
      lo_http->receive( EXCEPTIONS OTHERS = 2 ).
    ENDIF.
    IF sy-subrc <> 0.
      lo_http->get_last_error( IMPORTING message = DATA(lv_msg) ).
      lo_http->close( ).
      rs_resposta-parada = `erro`.
      rs_resposta-erro   = |A chamada à Anthropic falhou: { lv_msg }|.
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
      rs_resposta-erro   = |Anthropic HTTP { lv_status }: { ls_resp-error-type } { ls_resp-error-message }|.
      RETURN.
    ENDIF.

    rs_resposta-tokens_entrada = ls_resp-usage-input_tokens.
    rs_resposta-tokens_saida   = ls_resp-usage-output_tokens.
    LOOP AT ls_resp-content INTO DATA(ls_bloco).
      CASE ls_bloco-type.
        WHEN `text`.
          rs_resposta-texto = rs_resposta-texto && ls_bloco-text.
        WHEN `tool_use`.
          DATA(lv_entrada) = COND string( WHEN ls_bloco-input IS BOUND
            THEN /ui2/cl_json=>serialize( data = ls_bloco-input pretty_name = /ui2/cl_json=>pretty_mode-low_case )
            ELSE `{}` ).
          IF lv_entrada IS INITIAL OR lv_entrada = `null`.
            lv_entrada = `{}`.
          ENDIF.
          APPEND VALUE #( id = ls_bloco-id nome = ls_bloco-name entrada = lv_entrada ) TO rs_resposta-chamadas.
      ENDCASE.
    ENDLOOP.
    rs_resposta-parada = SWITCH #( ls_resp-stop_reason
                                   WHEN `tool_use`   THEN `ferramenta`
                                   WHEN `max_tokens` THEN `limite`
                                   ELSE `fim` ).
  ENDMETHOD.

  METHOD corpo.
    DATA lt_msgs TYPE string_table.
    LOOP AT it_mensagens INTO DATA(ls_msg).
      DATA lt_blocos TYPE string_table.
      CLEAR lt_blocos.
      LOOP AT ls_msg-resultados INTO DATA(ls_res).
        APPEND |\{"type":"tool_result","tool_use_id":{ j( ls_res-id ) },"content":{ j( ls_res-conteudo ) }| &&
               COND string( WHEN ls_res-erro = abap_true THEN `,"is_error":true` ) && `}` TO lt_blocos.
      ENDLOOP.
      IF ls_msg-texto IS NOT INITIAL.
        APPEND |\{"type":"text","text":{ j( ls_msg-texto ) }\}| TO lt_blocos.
      ENDIF.
      LOOP AT ls_msg-chamadas INTO DATA(ls_cham).
        APPEND |\{"type":"tool_use","id":{ j( ls_cham-id ) },"name":{ j( ls_cham-nome ) },"input":{ cru( ls_cham-entrada ) }\}| TO lt_blocos.
      ENDLOOP.
      APPEND |\{"role":{ j( ls_msg-papel ) },"content":[{ concat_lines_of( table = lt_blocos sep = `,` ) }]\}| TO lt_msgs.
    ENDLOOP.

    DATA lt_ferr TYPE string_table.
    LOOP AT it_ferramentas INTO DATA(ls_f).
      APPEND |\{"name":{ j( ls_f-nome ) },"description":{ j( ls_f-descricao ) },"input_schema":{ cru( ls_f-esquema ) }\}| TO lt_ferr.
    ENDLOOP.

    rv = |\{"model":{ j( iv_modelo ) },"max_tokens":{ iv_max_tokens },"system":{ j( iv_sistema ) },| &&
         COND string( WHEN lt_ferr IS NOT INITIAL THEN |"tools":[{ concat_lines_of( table = lt_ferr sep = `,` ) }],| ) &&
         |"messages":[{ concat_lines_of( table = lt_msgs sep = `,` ) }]\}|.
  ENDMETHOD.

  METHOD j.
    rv = /ui2/cl_json=>serialize( data = iv ).
    IF rv IS INITIAL.
      rv = `""`.
    ENDIF.
  ENDMETHOD.

  METHOD cru.
    rv = condense( iv ).
    IF rv IS INITIAL.
      rv = `{}`.
    ELSE.
      rv = iv.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

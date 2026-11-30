CLASS zcl_aig_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a prova do endpoint MCP, de dentro do SAP.
* Chama /sap/bc/zaig/mcp pelo ICF (cl_http_client=>create_internal), como o usuario que roda a classe,
* cadastrado como o agente de teste. Nao cria usuario e nao usa senha.
* Cada passo diz o que esperava e se veio; no fim, o registro (ZAIG_CHAMADA) desta rodada.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_agente TYPE zaig_agente-agente_id VALUE 'AGENTE-TESTE'.
    CLASS-METHODS chamar
      IMPORTING iv_json   TYPE string
                iv_metodo TYPE string DEFAULT 'POST'
      EXPORTING ev_status TYPE i
                ev_corpo  TYPE string.
    CLASS-METHODS rpc
      IMPORTING iv_metodo      TYPE string
                iv_params      TYPE string DEFAULT `{}`
      RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS ferramenta
      IMPORTING iv_nome        TYPE string
                iv_args        TYPE string
      RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS agente_de_teste.
  PRIVATE SECTION.
    CLASS-DATA gv_id TYPE i.
    DATA mo_out    TYPE REF TO if_oo_adt_classrun_out.
    DATA mv_falhas TYPE i.
    METHODS passo
      IMPORTING iv_titulo TYPE string
                iv_json   TYPE string
                iv_espera TYPE string
                iv_nao    TYPE string OPTIONAL
                iv_status TYPE i DEFAULT 200
                iv_metodo TYPE string DEFAULT 'POST'.
ENDCLASS.

CLASS zcl_aig_prova IMPLEMENTATION.
  METHOD chamar.
    DATA lo_http TYPE REF TO if_http_client.
    CLEAR: ev_status, ev_corpo.
    cl_http_client=>create_internal( IMPORTING client = lo_http EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      ev_corpo = |create_internal falhou: rc { sy-subrc }|.
      RETURN.
    ENDIF.
    cl_http_utility=>set_request_uri( request = lo_http->request uri = zcl_aig_porta=>c_caminho ).
    lo_http->request->set_method( iv_metodo ).
    IF iv_metodo = 'POST'.
      lo_http->request->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
      lo_http->request->set_cdata( iv_json ).
    ENDIF.
    lo_http->send( EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc = 0.
      lo_http->receive( EXCEPTIONS OTHERS = 1 ).
    ENDIF.
    IF sy-subrc <> 0.
      lo_http->get_last_error( IMPORTING message = ev_corpo ).
      lo_http->close( ).
      RETURN.
    ENDIF.
    lo_http->response->get_status( IMPORTING code = ev_status ).
    ev_corpo = lo_http->response->get_cdata( ).
    lo_http->close( ).
  ENDMETHOD.

  METHOD rpc.
    gv_id = gv_id + 1.
    rv_json = `{"jsonrpc":"2.0","id":` && |{ gv_id }| && `,"method":"` && iv_metodo && `","params":` && iv_params && `}`.
  ENDMETHOD.

  METHOD ferramenta.
    rv_json = rpc( iv_metodo = `tools/call` iv_params = `{"name":"` && iv_nome && `","arguments":` && iv_args && `}` ).
  ENDMETHOD.

  METHOD agente_de_teste.
    DATA ls TYPE zaig_agente.
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = @c_agente INTO @ls.
    IF sy-subrc <> 0.
      ls-agente_id  = c_agente.
      ls-nome       = 'Agente de teste do laboratório'.
      ls-dono       = 'AI Governance (prova)'.
      ls-criado_por = sy-uname.
      GET TIME STAMP FIELD ls-criado_em.
    ENDIF.
    ls-usuario    = sy-uname.
    ls-perfil_id  = 'CONSULTA'.
    ls-estado     = 'A'.
    ls-valido_ate = sy-datum + 365.
    CLEAR ls-motivo.
    ls-alterado_por = sy-uname.
    GET TIME STAMP FIELD ls-alterado_em.
    ls-local_alterado_em = ls-alterado_em.
    MODIFY zaig_agente FROM @ls.
    COMMIT WORK.
  ENDMETHOD.

  METHOD passo.
    DATA lv_status TYPE i.
    DATA lv_corpo  TYPE string.
    chamar( EXPORTING iv_json = iv_json iv_metodo = iv_metodo IMPORTING ev_status = lv_status ev_corpo = lv_corpo ).
    DATA(lv_ok) = xsdbool( lv_status = iv_status AND ( iv_espera IS INITIAL OR lv_corpo CS iv_espera )
                           AND ( iv_nao IS INITIAL OR lv_corpo NS iv_nao ) ).
    IF lv_ok = abap_false.
      mv_falhas = mv_falhas + 1.
    ENDIF.
    mo_out->write( |{ COND string( WHEN lv_ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { iv_titulo }| ).
    mo_out->write( |       HTTP { lv_status }; esperava "{ iv_espera }"{ COND string( WHEN iv_nao IS NOT INITIAL THEN | e sem "{ iv_nao }"| ) }| ).
    IF strlen( lv_corpo ) > 420.
      lv_corpo = lv_corpo(420) && `...`.
    ENDIF.
    mo_out->write( |       { lv_corpo }| ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA lv_inicio TYPE timestampl.
    DATA lv_agora  TYPE timestampl.
    mo_out = out.
    GET TIME STAMP FIELD lv_inicio.
    agente_de_teste( ).
    out->write( |Prova do MCP da Central de Agentes: usuario { sy-uname }, agente { c_agente }, perfil CONSULTA| ).
    out->write( |Endereco: { zcl_aig_porta=>c_caminho }| ).
    out->write( ` ` ).

    passo( iv_titulo = `1. initialize`
           iv_json   = rpc( iv_metodo = `initialize` iv_params = `{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"prova","version":"1"}}` )
           iv_espera = `"protocolVersion":"2025-06-18"` ).
    passo( iv_titulo = `2. notifications/initialized (sem resposta)`
           iv_json   = `{"jsonrpc":"2.0","method":"notifications/initialized"}`
           iv_espera = `` iv_status = 202 ).
    passo( iv_titulo = `3. tools/list: so as ferramentas do perfil CONSULTA`
           iv_json   = rpc( `tools/list` )
           iv_espera = `sap_ler_tabela` iv_nao = `sap_ler_fonte` ).
    passo( iv_titulo = `4. PERMITIDA: sap_ler_tabela T001`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001","campos":["BUKRS","BUTXT","LAND1"],"max_linhas":3}` )
           iv_espera = `"isError":false` ).
    passo( iv_titulo = `5. BARRADA: ferramenta fora do perfil (sap_ler_fonte)`
           iv_json   = ferramenta( iv_nome = `sap_ler_fonte` iv_args = `{"tipo":"CLAS","nome":"ZCL_AIG_PORTA"}` )
           iv_espera = `FERRAMENTA_FORA_DO_PERFIL` ).
    passo( iv_titulo = `6. BARRADA: tabela fora da lista (USR02)`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"USR02","max_linhas":3}` )
           iv_espera = `ALVO_FORA_DA_LISTA` ).
    passo( iv_titulo = `7. MASCARA: KNA1 com STCD1 pedido; o campo nao sai`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"KNA1","campos":["KUNNR","LAND1","STCD1","TELF1"],"max_linhas":2}` )
           iv_espera = `campos_mascarados\":[\"STCD1\",\"TELF1\"]` ).
    passo( iv_titulo = `8. BARRADA: filtro por campo mascarado`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"KNA1","filtros":[{"campo":"STCD1","operador":"LIKE","valor":"1%"}]}` )
           iv_espera = `CAMPO_MASCARADO` ).
    passo( iv_titulo = `9. PERMITIDA: sap_descrever_tabela T001W`
           iv_json   = ferramenta( iv_nome = `sap_descrever_tabela` iv_args = `{"tabela":"T001W"}` )
           iv_espera = `"isError":false` ).

    " Agente suspenso
    UPDATE zaig_agente SET estado = 'S', motivo = 'Suspenso pela prova.' WHERE agente_id = @c_agente.
    COMMIT WORK.
    passo( iv_titulo = `10. BARRADA: agente suspenso`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001","max_linhas":1}` )
           iv_espera = `AGENTE_SUSPENSO` ).
    UPDATE zaig_agente SET estado = 'A', motivo = '' WHERE agente_id = @c_agente.
    COMMIT WORK.

    " Orcamento: o teto vira o que ja foi feito na ultima hora mais 1
    GET TIME STAMP FIELD lv_agora.
    DATA(lv_desde) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = 3600 ).
    SELECT COUNT(*) FROM zaig_chamada
      WHERE agente_id = @c_agente AND ferramenta = 'sap_ler_tabela' AND metodo = 'tools/call'
        AND resultado = 'P' AND carimbo >= @lv_desde
      INTO @DATA(lv_feitas).
    DATA(lv_teto) = lv_feitas + 1.
    UPDATE zaig_permis SET chamadas_hora = @lv_teto WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela'.
    COMMIT WORK.
    out->write( |   (orcamento de sap_ler_tabela baixado para { lv_teto } por hora; ja feitas { lv_feitas })| ).
    passo( iv_titulo = `11. PERMITIDA: a ultima dentro do orcamento`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T005T","filtros":[{"campo":"SPRAS","operador":"EQ","valor":"P"},{"campo":"LAND1","operador":"EQ","valor":"BR"}]}` )
           iv_espera = `"isError":false` ).
    passo( iv_titulo = `12. BARRADA: orcamento por hora estourado`
           iv_json   = ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001","max_linhas":1}` )
           iv_espera = `ORCAMENTO_ESTOURADO` ).
    UPDATE zaig_permis SET chamadas_hora = 60 WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela'.
    COMMIT WORK.

    passo( iv_titulo = `13. GET nao e aceito`
           iv_json = `` iv_espera = `` iv_status = 405 iv_metodo = `GET` ).

    out->write( ` ` ).
    out->write( |Resultado: { COND string( WHEN mv_falhas = 0 THEN `todos os passos passaram` ELSE |{ mv_falhas } passo(s) falharam| ) }| ).
    out->write( ` ` ).
    out->write( `O registro desta rodada (ZAIG_CHAMADA):` ).
    SELECT * FROM zaig_chamada WHERE carimbo >= @lv_inicio ORDER BY carimbo INTO TABLE @DATA(lt_reg).
    LOOP AT lt_reg INTO DATA(ls_reg).
      out->write( |{ ls_reg-hora TIME = ISO } { ls_reg-agente_id } { ls_reg-metodo } { ls_reg-ferramenta } alvo={ ls_reg-alvo } |
               && |resultado={ ls_reg-resultado } motivo={ ls_reg-motivo } linhas={ ls_reg-linhas } ms={ ls_reg-duracao_ms }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

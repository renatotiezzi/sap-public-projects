CLASS zcl_aig_prova_dev DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a prova do perfil Desenvolvedor e das recusas de entrada.
* Troca por instantes o perfil, a validade, o usuario e o horario do agente de teste, chama o MCP de dentro do
* SAP e devolve tudo ao estado da prova (perfil CONSULTA, ativo, valido) ao fim.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    DATA mo_out    TYPE REF TO if_oo_adt_classrun_out.
    DATA mv_falhas TYPE i.
    METHODS passo
      IMPORTING iv_titulo TYPE string
                iv_json   TYPE string
                iv_espera TYPE string
                iv_nao    TYPE string OPTIONAL.
ENDCLASS.

CLASS zcl_aig_prova_dev IMPLEMENTATION.
  METHOD passo.
    DATA lv_status TYPE i.
    DATA lv_corpo  TYPE string.
    zcl_aig_prova=>chamar( EXPORTING iv_json = iv_json IMPORTING ev_status = lv_status ev_corpo = lv_corpo ).
    DATA(lv_ok) = xsdbool( lv_status = 200 AND lv_corpo CS iv_espera AND ( iv_nao IS INITIAL OR lv_corpo NS iv_nao ) ).
    IF lv_ok = abap_false.
      mv_falhas = mv_falhas + 1.
    ENDIF.
    IF strlen( lv_corpo ) > 300.
      lv_corpo = lv_corpo(300) && `...`.
    ENDIF.
    mo_out->write( |{ COND string( WHEN lv_ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { iv_titulo } (esperava "{ iv_espera }"{ COND string( WHEN iv_nao IS NOT INITIAL THEN | e sem "{ iv_nao }"| ) })| ).
    mo_out->write( |       { lv_corpo }| ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA lv_de  TYPE t.
    DATA lv_ate TYPE t.
    mo_out = out.
    DATA(lv_agente) = zcl_aig_prova=>c_agente.
    zcl_aig_prova=>agente_de_teste( ).

    " --- O perfil Desenvolvedor em DEV ---
    UPDATE zaig_agente SET perfil_id = 'DESENVOLVEDOR' WHERE agente_id = @lv_agente.
    COMMIT WORK.
    out->write( `Perfil DESENVOLVEDOR:` ).
    passo( iv_titulo = `1. tools/list: codigo e dicionario, sem leitura de dado`
           iv_json   = zcl_aig_prova=>rpc( `tools/list` )
           iv_espera = `sap_ler_fonte` iv_nao = `sap_ler_tabela` ).
    passo( iv_titulo = `2. PERMITIDA: sap_ler_fonte da classe ZCL_AIG_MCP_HTTP`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_fonte` iv_args = `{"tipo":"CLAS","nome":"ZCL_AIG_MCP_HTTP","max_linhas":8}` )
           iv_espera = `linhas 1 a 8 de` ).
    passo( iv_titulo = `3. PERMITIDA: sap_ler_fonte do programa ZAIG_CENTRAL_RONDA`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_fonte` iv_args = `{"nome":"ZAIG_CENTRAL_RONDA","max_linhas":3}` )
           iv_espera = `REPORT zaig_central_ronda` ).
    passo( iv_titulo = `4. BARRADA: codigo da SAP (CL_HTTP_CLIENT) fora da lista Z*, Y*`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_fonte` iv_args = `{"tipo":"CLAS","nome":"CL_HTTP_CLIENT"}` )
           iv_espera = `ALVO_FORA_DA_LISTA` ).
    passo( iv_titulo = `5. PERMITIDA: sap_buscar_objeto ZCL_AIG*`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_buscar_objeto` iv_args = `{"consulta":"ZCL_AIG*","tipo":"CLAS"}` )
           iv_espera = `ZCL_AIG_PORTA` ).
    passo( iv_titulo = `6. sap_buscar_objeto CL_HTTP*: nada volta, a lista so tem Z*, Y*`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_buscar_objeto` iv_args = `{"consulta":"CL_HTTP*"}` )
           iv_espera = `objetos\":[]` ).
    passo( iv_titulo = `7. BARRADA: o desenvolvedor nao le dado (sap_ler_tabela)`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001"}` )
           iv_espera = `FERRAMENTA_FORA_DO_PERFIL` ).

    " --- As recusas de entrada ---
    out->write( ` ` ).
    out->write( `Recusas de entrada:` ).
    UPDATE zaig_agente SET perfil_id = 'BLOQUEADO' WHERE agente_id = @lv_agente.
    COMMIT WORK.
    passo( iv_titulo = `8. perfil BLOQUEADO: nem o initialize passa`
           iv_json   = zcl_aig_prova=>rpc( iv_metodo = `initialize` iv_params = `{"protocolVersion":"2025-06-18"}` )
           iv_espera = `PERFIL_BLOQUEADO` ).

    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    UPDATE zaig_agente SET perfil_id = 'CONSULTA', valido_ate = @lv_ontem WHERE agente_id = @lv_agente.
    COMMIT WORK.
    passo( iv_titulo = `9. agente com a validade vencida ontem`
           iv_json   = zcl_aig_prova=>rpc( `tools/list` )
           iv_espera = `AGENTE_VENCIDO` ).

    zcl_aig_prova=>agente_de_teste( ).
    UPDATE zaig_agente SET usuario = 'ZZNAOEXISTE' WHERE agente_id = @lv_agente.
    COMMIT WORK.
    passo( iv_titulo = `10. usuario que nao e de nenhum agente`
           iv_json   = zcl_aig_prova=>rpc( `tools/list` )
           iv_espera = `NAO_E_AGENTE` ).
    zcl_aig_prova=>agente_de_teste( ).

    " --- O horario do perfil: uma janela de uma hora que nao contem agora ---
    IF sy-uzeit < '120000'.
      lv_de  = '130000'.
      lv_ate = '140000'.
    ELSE.
      lv_de  = '010000'.
      lv_ate = '020000'.
    ENDIF.
    UPDATE zaig_permis SET hora_de = @lv_de, hora_ate = @lv_ate
      WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela'.
    COMMIT WORK.
    passo( iv_titulo = |11. BARRADA: fora do horario do perfil ({ lv_de TIME = ISO } a { lv_ate TIME = ISO })|
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001","max_linhas":1}` )
           iv_espera = `FORA_DO_HORARIO` ).
    lv_de  = '000000'.
    lv_ate = '000000'.
    UPDATE zaig_permis SET hora_de = @lv_de, hora_ate = @lv_ate
      WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela'.
    COMMIT WORK.
    passo( iv_titulo = `12. PERMITIDA: de volta ao estado da prova (CONSULTA, sem horario)`
           iv_json   = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_tabela` iv_args = `{"tabela":"T001","max_linhas":1}` )
           iv_espera = `"isError":false` ).

    out->write( ` ` ).
    out->write( |Resultado: { COND string( WHEN mv_falhas = 0 THEN `todos os passos passaram` ELSE |{ mv_falhas } passo(s) falharam| ) }| ).
  ENDMETHOD.
ENDCLASS.

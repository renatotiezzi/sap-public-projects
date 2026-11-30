CLASS zcl_aig_prova_v2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 23/11/2026: a prova de SEM_LICENCA ao vivo.
* A chave instalada e trocada por uma invalida por um instante, o MCP e chamado e a chave original volta
* na hora. Roda SOZINHA, numa sessao nova: a chamada interna (create_internal) roda nesta mesma sessao, e a
* conferencia da licenca guarda o resultado na sessao (gv_lida). Se algo nesta sessao ja conferiu a licenca,
* a chamada ve o resultado guardado e a prova nao vale. Por isso o modo avisar foi para ZCL_AIG_PROVA_AVISO.
* Nao roda nos minutos 00 a 10 de cada hora, quando a coleta do Raio-X confere a licenca.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_prova_v2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_status TYPE i.
    DATA lv_corpo  TYPE string.
    DATA lv_falhas TYPE i.
    DATA lv_ok     TYPE abap_bool.

    " --- Sem licenca ---
    IF sy-uzeit+2(2) <= '10'.
      out->write( |2. SEM_LICENCA: nao rodou (minuto { sy-uzeit+2(2) }; a coleta do Raio-X roda entre 00 e 10)| ).
      lv_falhas = lv_falhas + 1.
    ELSE.
      SELECT SINGLE chave FROM zaig_licenca WHERE id = 'ATUAL' INTO @DATA(lv_original).
      IF sy-subrc <> 0 OR lv_original IS INITIAL.
        out->write( `2. SEM_LICENCA: nao rodou (nao ha licenca instalada para trocar)` ).
        lv_falhas = lv_falhas + 1.
      ELSE.
        DATA(lv_invalida) = `AAAA` && lv_original.
        TRY.
            UPDATE zaig_licenca SET chave = @lv_invalida WHERE id = 'ATUAL'.
            COMMIT WORK AND WAIT.
            zcl_aig_prova=>chamar( EXPORTING iv_json = zcl_aig_prova=>rpc( `tools/list` )
                                   IMPORTING ev_status = lv_status ev_corpo = lv_corpo ).
          CLEANUP.
            UPDATE zaig_licenca SET chave = @lv_original WHERE id = 'ATUAL'.
            COMMIT WORK AND WAIT.
        ENDTRY.
        UPDATE zaig_licenca SET chave = @lv_original WHERE id = 'ATUAL'.
        COMMIT WORK AND WAIT.
        SELECT SINGLE chave FROM zaig_licenca WHERE id = 'ATUAL' INTO @DATA(lv_depois).
        lv_ok = xsdbool( lv_corpo CS `SEM_LICENCA` AND lv_depois = lv_original ).
        IF lv_ok = abap_false.
          lv_falhas = lv_falhas + 1.
        ENDIF.
        out->write( |{ COND string( WHEN lv_ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } 2. sem licenca valida, o MCP barra (esperava SEM_LICENCA)| ).
        out->write( |       { lv_corpo }| ).
        out->write( |       a chave original voltou: { xsdbool( lv_depois = lv_original ) }| ).
      ENDIF.
    ENDIF.

    out->write( ` ` ).
    out->write( |Resultado: { COND string( WHEN lv_falhas = 0 THEN `todos os passos passaram` ELSE |{ lv_falhas } passo(s) falharam ou nao rodaram| ) }| ).
  ENDMETHOD.
ENDCLASS.


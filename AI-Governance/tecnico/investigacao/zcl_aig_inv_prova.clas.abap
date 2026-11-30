CLASS zcl_aig_inv_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a prova da investigacao sem IA. O chamado no texto da ordem, o sujeito de um pedido
* da fila e a gravacao dos "trabalhos" que o Investigador devolve (com um JSON de exemplo, apagado no fim, para
* a tela nunca mostrar parecer inventado como se fosse da IA).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_inv_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_ok TYPE i.
    DATA(lv_t1) = zcl_aig_inv_tema=>ticket( `Ajuste do pedido INC0012345 no faturamento` ).
    DATA(lv_t2) = zcl_aig_inv_tema=>ticket( `PROJ-42: nova tela` ).
    DATA(lv_t3) = zcl_aig_inv_tema=>ticket( `AI Governance: o motor dos agentes (A013)` ).
    out->write( |1. Chamado no texto: "{ lv_t1 }", "{ lv_t2 }", "{ lv_t3 }" (tem de ser INC0012345, PROJ-42 e vazio)| ).
    IF lv_t1 = `INC0012345` AND lv_t2 = `PROJ-42` AND lv_t3 IS INITIAL. lv_ok = lv_ok + 1. ENDIF.

    zcl_aig_inv_tema=>sujeito_do_objeto( EXPORTING iv_objeto_id = `AGENTE:CLAUDE-CODE-TESTE@20261125`
                                         IMPORTING ev_tipo = DATA(lv_tp) ev_sujeito = DATA(lv_sj) ev_de = DATA(lv_de) ev_ate = DATA(lv_ate) ).
    out->write( |2. Sujeito: { lv_tp } { lv_sj } { lv_de DATE = ISO } a { lv_ate DATE = ISO }| ).
    IF lv_tp = `AGENTE` AND lv_sj = `CLAUDE-CODE-TESTE` AND lv_ate = '20261125' AND lv_de = '20261119'. lv_ok = lv_ok + 1. ENDIF.

    DATA lv_exec TYPE sysuuid_x16.
    TRY.
        lv_exec = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
    ENDTRY.
    zcl_aig_inv_tema=>gravar_ia( iv_objeto_id = `USUARIO:ZPROVA_INV@20261125` iv_exec = lv_exec
      iv_json = `Texto antes {"veredito":"PESSOA","trabalhos":[{"tema":"Formulário Adobe do pedido","tipo":"ORDEM","confianca":80,` &&
                `"risco":"MEDIO","resumo":"r","porque":"p","ticket":"INC1","evidencias":[{"tipo":"ORDEM","chave":"S4HK1","descricao":"d","origem":"E070"},` &&
                `{"tipo":"OBJETO","chave":"PROG Z1","descricao":"","origem":"E071"}]}]} texto depois` ).
    SELECT SINGLE id, risco, tema FROM zaig_inv_trab WHERE sujeito = 'ZPROVA_INV' AND origem = 'IA' INTO @DATA(ls_w).
    SELECT COUNT(*) FROM zaig_inv_evid WHERE trabalho_id = @ls_w-id INTO @DATA(lv_n).
    out->write( |3. Trabalho da IA gravado: "{ ls_w-tema }", risco { ls_w-risco }, { lv_n } evidência(s) (tem de ser 2)| ).
    IF ls_w-tema = `Formulário Adobe do pedido` AND ls_w-risco = `Médio` AND lv_n = 2. lv_ok = lv_ok + 1. ENDIF.
    DELETE FROM zaig_inv_evid WHERE trabalho_id = @ls_w-id.
    DELETE FROM zaig_inv_trab WHERE sujeito = 'ZPROVA_INV'.
    COMMIT WORK.
    out->write( |Resultado: { lv_ok } de 3| ).
  ENDMETHOD.
ENDCLASS.

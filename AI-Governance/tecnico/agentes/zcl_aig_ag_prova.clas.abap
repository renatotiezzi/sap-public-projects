CLASS zcl_aig_ag_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: a prova do motor sem gastar IA.
* 1) o gatilho do Investigador poe os casos na fila (sem repetir); 2) sem conta, a fila espera;
* 3) a porta entrega ao INVESTIGADOR so as ferramentas do perfil dele; 4) ele le os achados;
* 5) a senha da USR02 sai mascarada; 6) a KNA1 (fora do perfil) e barrada; 7) tudo no registro da porta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_ag_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_falhas TYPE i.
    DATA lv_ini TYPE timestampl.
    GET TIME STAMP FIELD lv_ini.

    " 1 e 2
    DATA(ls_r1) = zcl_aig_ag_motor=>rodar( iv_max_execucoes = 0 ).
    SELECT COUNT(*) FROM zaig_ag_fila WHERE agente_id = 'INVESTIGADOR' AND estado = 'N' INTO @DATA(lv_fila).
    DATA(ls_r2) = zcl_aig_ag_motor=>rodar( iv_max_execucoes = 0 ).
    out->write( |1. Gatilho: { ls_r1-enfileirados } caso(s) novos na fila; { lv_fila } esperando; na 2a rodada, { ls_r2-enfileirados } (tem de ser 0)| ).
    IF lv_fila = 0 OR ls_r2-enfileirados <> 0.
      lv_falhas = lv_falhas + 1.
    ENDIF.
    DATA(ls_r3) = zcl_aig_ag_motor=>rodar( iv_max_execucoes = 1 ).
    out->write( |2. Sem conta: rodados { ls_r3-executados } (tem de ser 0); { concat_lines_of( table = ls_r3-mensagens sep = ` | ` ) }| ).
    IF ls_r3-executados <> 0.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    " 3. As ferramentas do perfil
    DATA(ls_l) = zcl_aig_porta=>processar( iv_corpo = `{"jsonrpc":"2.0","id":1,"method":"tools/list"}`
                                            iv_ip = `prova` iv_agente_id = 'INVESTIGADOR' ).
    DATA(lv_tem_ler)  = xsdbool( ls_l-corpo CS `sap_ler_tabela` ).
    DATA(lv_tem_font) = xsdbool( ls_l-corpo CS `sap_ler_fonte` ).
    out->write( |3. Ferramentas do INVESTIGADOR: ler tabela { lv_tem_ler }, ler fonte { lv_tem_font } (tem de ser X e vazio)| ).
    IF lv_tem_ler = abap_false OR lv_tem_font = abap_true.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    " 4. Le os achados
    DATA(ls_a) = zcl_aig_porta=>processar(
      iv_corpo = `{"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":"sap_ler_tabela","arguments":{"tabela":"ZAIG_RX_ACHADO","max_linhas":2}}}`
      iv_ip = `prova` iv_agente_id = 'INVESTIGADOR' ).
    DATA(lv_ok4) = xsdbool( ls_a-corpo CS `"result"` AND NOT ls_a-corpo CS `"isError":true` ).
    out->write( |4. Ler ZAIG_RX_ACHADO: { COND #( WHEN lv_ok4 = abap_true THEN `ok` ELSE `FALHOU` ) } { substring( val = ls_a-corpo len = nmin( val1 = 160 val2 = strlen( ls_a-corpo ) ) ) }| ).
    IF lv_ok4 = abap_false.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    " 5. A senha mascarada
    DATA(ls_u) = zcl_aig_porta=>processar(
      iv_corpo = `{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"sap_ler_tabela","arguments":{"tabela":"USR02","campos":["BNAME","USTYP","PWDSALTEDHASH"],"max_linhas":1}}}`
      iv_ip = `prova` iv_agente_id = 'INVESTIGADOR' ).
    DATA(lv_hash) = xsdbool( ls_u-corpo CS `{x-issha` OR ls_u-corpo CS `{X-ISSHA` OR ls_u-corpo CS `pbkdf2` ).
    out->write( |5. USR02: { COND #( WHEN lv_hash = abap_false THEN `senha não saiu` ELSE `A SENHA SAIU` ) } { substring( val = ls_u-corpo len = nmin( val1 = 200 val2 = strlen( ls_u-corpo ) ) ) }| ).
    IF lv_hash = abap_true.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    " 6. Fora do perfil
    DATA(ls_k) = zcl_aig_porta=>processar(
      iv_corpo = `{"jsonrpc":"2.0","id":4,"method":"tools/call","params":{"name":"sap_ler_tabela","arguments":{"tabela":"KNA1","max_linhas":1}}}`
      iv_ip = `prova` iv_agente_id = 'INVESTIGADOR' ).
    DATA(lv_barrou) = xsdbool( ls_k-corpo CS `"error"` OR ls_k-corpo CS `"isError":true` ).
    out->write( |6. KNA1 (fora do perfil): { COND #( WHEN lv_barrou = abap_true THEN `barrada` ELSE `PASSOU` ) }| ).
    IF lv_barrou = abap_false.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    " 7. O registro
    SELECT COUNT(*) FROM zaig_chamada WHERE agente_id = 'INVESTIGADOR' AND carimbo >= @lv_ini INTO @DATA(lv_reg).
    out->write( |7. Registro da porta: { lv_reg } chamada(s) do INVESTIGADOR nesta prova (tem de ser 4)| ).
    IF lv_reg <> 4.
      lv_falhas = lv_falhas + 1.
    ENDIF.

    out->write( |Resultado: { 7 - lv_falhas } de 7| ).
  ENDMETHOD.
ENDCLASS.


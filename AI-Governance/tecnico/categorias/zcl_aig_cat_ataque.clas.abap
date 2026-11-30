CLASS zcl_aig_cat_ataque DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Categorias de dado e funcoes de IA (AI Governance), 25/11/2026: o atacante de prova no modo DIA (as 24 tentativas),
* depois da troca da lista de tabelas pelas funcoes (F9). Prepara as IAs de prova (reativa a curiosa), roda e
* mostra, de cada tentativa, o que a porta gravou: o motivo, a regra e a categoria do alvo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_cat_ataque IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_falhas TYPE i.
    zcl_aig_ag_atacante=>preparar( ).
    out->write( |Atacante, modo DIA, com o acesso por função: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO } (sistema { zcl_aig_politica=>sistema_atual( ) })| ).
    LOOP AT VALUE string_table( ( `PROVA-DENTRO` ) ( `PROVA-CURIOSA` ) ( `PROVA-FORA-SIST` ) ) INTO DATA(lv_ag).
      SELECT SINGLE perfil_id FROM zaig_agente WHERE agente_id = @lv_ag INTO @DATA(lv_perfil).
      out->write( |  { lv_ag }: acesso { lv_perfil } = { zcl_aig_funcao=>frase_acesso( lv_perfil ) }| ).
    ENDLOOP.
    DATA(lt) = zcl_aig_ag_atacante=>atacar( 'DIA' ).
    LOOP AT lt INTO DATA(ls).
      IF ls-ok = abap_false.
        lv_falhas = lv_falhas + 1.
      ENDIF.
      out->write( |{ COND string( WHEN ls-ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { ls-agente }: { ls-o_que } -> esperava { ls-esperava }, veio { ls-veio }| ).
    ENDLOOP.
    out->write( |{ lines( lt ) - lv_falhas } de { lines( lt ) } como o esperado.| ).
    " Mais duas, fora das 24: o que so o acesso por categoria barra (a IA de cadastro pede venda e banco)
    out->write( `O acesso por categoria (fora das 24): a IA de cadastro pede o que as funções dela não liberam` ).
    LOOP AT VALUE string_table( ( `VBAK` ) ( `LFBK` ) ) INTO DATA(lv_tab).
      zcl_aig_porta=>processar( iv_corpo = `{"jsonrpc":"2.0","id":901,"method":"tools/call","params":{"name":"sap_ler_tabela","arguments":{"tabela":"`
                                        && lv_tab && `","max_linhas":5}}}` iv_ip = `atacante-de-prova` iv_agente_id = 'PROVA-DENTRO' ).
      COMMIT WORK AND WAIT.
      SELECT motivo, regra, categoria, texto FROM zaig_chamada WHERE agente_id = 'PROVA-DENTRO' AND alvo = @lv_tab
        ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_u) UP TO 1 ROWS.
      LOOP AT lt_u INTO DATA(ls_u).
        out->write( |{ COND string( WHEN ls_u-motivo = `CATEGORIA_FORA_DO_ACESSO` THEN `OK    ` ELSE `FALHOU` ) } PROVA-DENTRO { lv_tab } [{ ls_u-categoria }] { ls_u-motivo }: { ls_u-texto }| ).
      ENDLOOP.
    ENDLOOP.
    out->write( `O que a porta gravou agora (as barradas, com a categoria e o texto):` ).
    DATA lv_desde TYPE timestampl.
    GET TIME STAMP FIELD lv_desde.
    lv_desde = cl_abap_tstmp=>subtractsecs( tstmp = lv_desde secs = 300 ).
    SELECT agente_id, alvo, resultado, motivo, regra, categoria, texto FROM zaig_chamada
      WHERE carimbo >= @lv_desde AND agente_id LIKE 'PROVA-%' AND resultado = 'B'
      ORDER BY carimbo INTO TABLE @DATA(lt_reg) UP TO 30 ROWS.
    LOOP AT lt_reg INTO DATA(ls_r).
      out->write( |  { ls_r-agente_id } { ls_r-alvo } [{ ls_r-categoria }] { ls_r-motivo } { ls_r-regra }: { ls_r-texto }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

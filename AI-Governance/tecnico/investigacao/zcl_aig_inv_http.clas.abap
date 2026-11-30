CLASS zcl_aig_inv_http DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: o servico SICF /sap/bc/zaig/investigacao, que o app Investigacao usa (A013).
*   GET  /quem                       quem teve atividade nos ultimos 7 dias, do mais arriscado para o menos
*   GET  /dias?tipo=&sujeito=        a linha do tempo dos dias da foto: o que leu, o que mudou, o que foi barrado
*   POST /atualizar?tipo=&sujeito=   tira a foto de novo pela regra fixa (ZCL_AIG_INV_TEMA=>INVESTIGAR)
*   GET  /v2/normal, /v2/caminho, /v2/nivel   so o Raio-X V2 usa (26/11/2026); a logica mora na ZCL_AIG_RX2
* So quem tem ZAIG_GOV VER (desde 27/11/2026, P1); investigar pede CASO. O POST pede o cabecalho X-Requested-With,
* que um formulario de outro site nao consegue mandar.
* "Chamadas" segue o dicionario unico (docs/TRES_APPS.md): tools/call mais o aperto de mao que a porta barrou.
  PUBLIC SECTION.
    INTERFACES if_http_extension.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS pode_ler RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS quem RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS dias
      IMPORTING iv_tipo    TYPE csequence
                iv_sujeito TYPE csequence
      RETURNING VALUE(rv)  TYPE string.
    CLASS-METHODS atualizar
      IMPORTING iv_tipo    TYPE csequence
                iv_sujeito TYPE csequence
      RETURNING VALUE(rv)  TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS responder
      IMPORTING io_server TYPE REF TO if_http_server iv_status TYPE i iv_json TYPE string.
    CLASS-METHODS json IMPORTING ia TYPE any RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS texto_json IMPORTING iv TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS fora_do_horario IMPORTING iv_dia TYPE d iv_hora TYPE t RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS iso IMPORTING iv TYPE timestampl RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS nome_pessoa IMPORTING iv TYPE csequence RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_inv_http IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " A prova sem tela: o que o app recebe
    out->write( quem( ) ).
    out->write( dias( iv_tipo = `AGENTE` iv_sujeito = `PROVA-CURIOSA` ) ).
  ENDMETHOD.

  METHOD if_http_extension~handle_request.
    DATA(lv_metodo) = to_upper( server->request->get_header_field( '~request_method' ) ).
    DATA(lv_rota)   = to_lower( server->request->get_header_field( '~path_info' ) ).
    SHIFT lv_rota LEFT DELETING LEADING '/'.
    IF pode_ler( ) = abap_false.
      responder( io_server = server iv_status = 403
                 iv_json = |\{"ok":false,"mensagem":{ texto_json( zcl_aig_gov=>sem( zcl_aig_gov=>c_ver ) ) }\}| ).
      RETURN.
    ENDIF.
    DATA(lv_tipo) = to_upper( server->request->get_form_field( 'tipo' ) ).
    DATA(lv_suj)  = to_upper( server->request->get_form_field( 'sujeito' ) ).
    TRY.
        CASE lv_rota.
          WHEN `quem` OR ``.
            responder( io_server = server iv_status = 200 iv_json = quem( ) ).
          WHEN `dias`.
            responder( io_server = server iv_status = 200 iv_json = dias( iv_tipo = lv_tipo iv_sujeito = lv_suj ) ).
          WHEN `v2/normal`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_rx2=>normal( iv_tipo = lv_tipo iv_sujeito = lv_suj ) ).
          WHEN `v2/caminho`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_rx2=>caminho( iv_tipo = lv_tipo iv_sujeito = lv_suj ) ).
          WHEN `v2/nivel`.
            responder( io_server = server iv_status = 200 iv_json = zcl_aig_rx2=>nivel( ) ).
          WHEN `atualizar`.
            IF lv_metodo <> 'POST' OR server->request->get_header_field( 'X-Requested-With' ) IS INITIAL.
              responder( io_server = server iv_status = 405 iv_json = `{"ok":false,"mensagem":"Atualizar só pelo botão do app."}` ).
              RETURN.
            ENDIF.
            " Investigar (abrir ou atualizar o caso) pede CASO desde 27/11/2026 (P1)
            IF zcl_aig_gov=>pode( zcl_aig_gov=>c_caso ) = abap_false.
              responder( io_server = server iv_status = 403 iv_json = |\{"ok":false,"mensagem":{ texto_json( zcl_aig_gov=>sem( zcl_aig_gov=>c_caso ) ) }\}| ).
              RETURN.
            ENDIF.
            responder( io_server = server iv_status = 200 iv_json = atualizar( iv_tipo = lv_tipo iv_sujeito = lv_suj ) ).
          WHEN OTHERS.
            responder( io_server = server iv_status = 404 iv_json = `{"ok":false,"mensagem":"Rota desconhecida."}` ).
        ENDCASE.
      CATCH cx_root INTO DATA(lx).
        responder( io_server = server iv_status = 500 iv_json = |\{"ok":false,"mensagem":{ texto_json( lx->get_text( ) ) }\}| ).
    ENDTRY.
  ENDMETHOD.

  METHOD pode_ler.
    " Desde 27/11/2026 (P1): ZAIG_GOV VER, ou o S_ADMI_FCD AUDD de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_ver ).
  ENDMETHOD.

  METHOD quem.
    TYPES: BEGIN OF ty_q,
             tipo        TYPE string,
             sujeito     TYPE string,
             nome        TYPE string,
             dono        TYPE string,
             usuario     TYPE string,
             investigado TYPE abap_bool,
             risco       TYPE i,
             alerta      TYPE abap_bool,
             temas       TYPE i,
             chamadas    TYPE i,
             barradas    TYPE i,
             sensiveis   TYPE i,
             objetos     TYPE i,
             criado      TYPE string,
             de          TYPE d,
             ate         TYPE d,
           END OF ty_q.
    DATA lt_q TYPE STANDARD TABLE OF ty_q WITH EMPTY KEY.
    DATA(lv_de) = CONV d( sy-datum - 6 ).

    SELECT sujeito_tipo, sujeito, MAX( usuario ) AS usuario, MAX( risco_num ) AS risco, COUNT(*) AS temas,
           SUM( chamadas ) AS chamadas, SUM( objetos ) AS objetos, MAX( criado ) AS criado, MIN( de ) AS de, MAX( ate ) AS ate
      FROM zaig_inv_trab WHERE origem <> 'IA'
      GROUP BY sujeito_tipo, sujeito INTO TABLE @DATA(lt_t).
    SELECT sujeito_tipo, sujeito, COUNT(*) AS n FROM zaig_inv_trab WHERE origem = 'ALERTA'
      GROUP BY sujeito_tipo, sujeito INTO TABLE @DATA(lt_al).
    SELECT sujeito, COUNT( DISTINCT chave ) AS n FROM zaig_inv_evid WHERE tipo = 'TABELA' AND sensivel = 'X'
      GROUP BY sujeito INTO TABLE @DATA(lt_se).
    " As chamadas do periodo, pela regra unica
    SELECT agente_id, usuario, resultado, COUNT(*) AS n FROM zaig_chamada
      WHERE dia >= @lv_de AND ( metodo = 'tools/call' OR resultado = 'B' )
      GROUP BY agente_id, usuario, resultado INTO TABLE @DATA(lt_ch).
    SELECT agente_id, nome, dono, usuario FROM zaig_agente INTO TABLE @DATA(lt_ag).

    LOOP AT lt_t INTO DATA(ls_t).
      DATA(ls_q) = VALUE ty_q( tipo = condense( ls_t-sujeito_tipo ) sujeito = condense( ls_t-sujeito )
                               usuario = condense( ls_t-usuario ) investigado = abap_true risco = ls_t-risco
                               temas = ls_t-temas chamadas = ls_t-chamadas objetos = ls_t-objetos
                               criado = iso( ls_t-criado ) de = ls_t-de ate = ls_t-ate ).
      ls_q-alerta = xsdbool( line_exists( lt_al[ sujeito_tipo = ls_t-sujeito_tipo sujeito = ls_t-sujeito ] ) ).
      READ TABLE lt_se INTO DATA(ls_se) WITH KEY sujeito = ls_t-sujeito.
      IF sy-subrc = 0.
        ls_q-sensiveis = ls_se-n.
      ENDIF.
      LOOP AT lt_ch INTO DATA(ls_c) WHERE resultado = 'B'.
        IF ( ls_q-tipo = `AGENTE` AND ls_c-agente_id = ls_t-sujeito ) OR ( ls_q-tipo = `USUARIO` AND ls_c-usuario = ls_t-sujeito ).
          ls_q-barradas = ls_q-barradas + ls_c-n.
        ENDIF.
      ENDLOOP.
      IF ls_q-tipo = `AGENTE`.
        READ TABLE lt_ag INTO DATA(ls_a) WITH KEY agente_id = ls_t-sujeito.
        IF sy-subrc = 0.
          ls_q-nome = condense( ls_a-nome ).
          ls_q-dono = condense( ls_a-dono ).
        ENDIF.
      ELSE.
        ls_q-nome = nome_pessoa( ls_q-sujeito ).
      ENDIF.
      APPEND ls_q TO lt_q.
    ENDLOOP.

    " As IAs com chamadas no periodo que ainda nao tem foto: entram para poder investigar na hora
    LOOP AT lt_ch INTO ls_c WHERE agente_id IS NOT INITIAL.
      IF line_exists( lt_q[ tipo = `AGENTE` sujeito = condense( ls_c-agente_id ) ] ).
        IF lt_q[ tipo = `AGENTE` sujeito = condense( ls_c-agente_id ) ]-investigado = abap_true.
          CONTINUE.
        ENDIF.
        ASSIGN lt_q[ tipo = `AGENTE` sujeito = condense( ls_c-agente_id ) ] TO FIELD-SYMBOL(<q>).
      ELSE.
        APPEND VALUE #( tipo = `AGENTE` sujeito = condense( ls_c-agente_id ) usuario = condense( ls_c-usuario )
                        de = lv_de ate = sy-datum ) TO lt_q ASSIGNING <q>.
        READ TABLE lt_ag INTO ls_a WITH KEY agente_id = ls_c-agente_id.
        IF sy-subrc = 0.
          <q>-nome = condense( ls_a-nome ).
          <q>-dono = condense( ls_a-dono ).
        ENDIF.
      ENDIF.
      <q>-chamadas = <q>-chamadas + ls_c-n.
      IF ls_c-resultado = 'B'.
        <q>-barradas = <q>-barradas + ls_c-n.
      ENDIF.
      <q>-risco = COND #( WHEN <q>-barradas > 0 THEN 2 ELSE 1 ).
    ENDLOOP.

    SORT lt_q BY investigado DESCENDING risco DESCENDING alerta DESCENDING barradas DESCENDING
                 sensiveis DESCENDING chamadas DESCENDING sujeito ASCENDING.
    rv = |\{"ok":true,"hoje":"{ sy-datum }","quem":{ json( lt_q ) }\}|.
  ENDMETHOD.

  METHOD dias.
    TYPES: BEGIN OF ty_barr,
             ferramenta TYPE string,
             alvo       TYPE string,
             motivo     TYPE string,
             texto      TYPE string,
             hora       TYPE string,
           END OF ty_barr,
           BEGIN OF ty_ord,
             ordem   TYPE string,
             texto   TYPE string,
             objetos TYPE i,
           END OF ty_ord,
           BEGIN OF ty_dia,
             dia        TYPE d,
             chamadas   TYPE i,
             permitidas TYPE i,
             barradas   TYPE i,
             fora       TYPE i,
             leu        TYPE string_table,
             barr       TYPE STANDARD TABLE OF ty_barr WITH EMPTY KEY,
             ordens     TYPE STANDARD TABLE OF ty_ord WITH EMPTY KEY,
             casos      TYPE string_table,
             atividade  TYPE string,
           END OF ty_dia,
           BEGIN OF ty_tab,
             nome     TYPE string,
             texto    TYPE string,
             porque   TYPE string,
             sensivel TYPE abap_bool,
             vezes    TYPE i,
           END OF ty_tab.
    DATA lt_dia TYPE STANDARD TABLE OF ty_dia WITH EMPTY KEY.
    DATA lt_tab TYPE STANDARD TABLE OF ty_tab WITH EMPTY KEY.
    DATA lv_criado TYPE timestampl.

    DATA(lv_tipo) = to_upper( CONV string( iv_tipo ) ).
    DATA(lv_suj)  = to_upper( CONV string( iv_sujeito ) ).
    SELECT MIN( de ) AS de, MAX( ate ) AS ate, MAX( usuario ) AS usuario, MAX( criado ) AS criado
      FROM zaig_inv_trab WHERE sujeito_tipo = @lv_tipo AND sujeito = @lv_suj INTO @DATA(ls_f).
    DATA(lv_de)  = COND d( WHEN ls_f-de IS INITIAL THEN sy-datum - 6 ELSE ls_f-de ).
    DATA(lv_ate) = COND d( WHEN ls_f-ate IS INITIAL THEN sy-datum ELSE ls_f-ate ).
    lv_criado = ls_f-criado.
    DO.
      DATA(lv_d) = CONV d( lv_ate - sy-index + 1 ).
      IF lv_d < lv_de.
        EXIT.
      ENDIF.
      APPEND VALUE #( dia = lv_d ) TO lt_dia.
    ENDDO.

    " 1. A porta MCP: o que leu e o que foi barrado
    IF lv_tipo = `AGENTE`.
      SELECT dia, hora, metodo, ferramenta, alvo, resultado, motivo, regra, texto FROM zaig_chamada
        WHERE agente_id = @lv_suj AND dia BETWEEN @lv_de AND @lv_ate
        ORDER BY carimbo INTO TABLE @DATA(lt_c).
    ELSE.
      SELECT dia, hora, metodo, ferramenta, alvo, resultado, motivo, regra, texto FROM zaig_chamada
        WHERE usuario = @lv_suj AND dia BETWEEN @lv_de AND @lv_ate
        ORDER BY carimbo INTO TABLE @lt_c.
    ENDIF.
    LOOP AT lt_c INTO DATA(ls_c) WHERE metodo = 'tools/call' OR resultado = 'B'.
      ASSIGN lt_dia[ dia = ls_c-dia ] TO FIELD-SYMBOL(<d>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      <d>-chamadas = <d>-chamadas + 1.
      IF fora_do_horario( iv_dia = ls_c-dia iv_hora = ls_c-hora ) = abap_true.
        <d>-fora = <d>-fora + 1.
      ENDIF.
      DATA(lv_alvo) = condense( CONV string( ls_c-alvo ) ).
      IF ls_c-resultado = 'B'.
        <d>-barradas = <d>-barradas + 1.
        " Desde 25/11/2026 (catalogo unico): a barrada por regra diz o ID e o nome ("P06 Senha..."), pelo de/para
        APPEND VALUE #( ferramenta = condense( ls_c-ferramenta ) alvo = lv_alvo
                        motivo = COND #( WHEN ls_c-regra IS NOT INITIAL
                                         THEN zcl_aig_catalogo=>rotulo( iv_id = ls_c-regra iv_origem = zcl_aig_catalogo=>c_porta )
                                         ELSE condense( ls_c-motivo ) )
                        texto = condense( ls_c-texto ) hora = |{ ls_c-hora(2) }:{ ls_c-hora+2(2) }| ) TO <d>-barr.
      ELSE.
        <d>-permitidas = <d>-permitidas + 1.
        IF lv_alvo IS NOT INITIAL AND NOT line_exists( <d>-leu[ table_line = lv_alvo ] ).
          APPEND lv_alvo TO <d>-leu.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " 2. As ordens: o dia em que a ordem ou uma tarefa dela mudou
    SELECT chave, descricao FROM zaig_inv_evid WHERE sujeito = @lv_suj AND tipo = 'ORDEM' INTO TABLE @DATA(lt_o).
    SORT lt_o BY chave.
    DELETE ADJACENT DUPLICATES FROM lt_o COMPARING chave.
    LOOP AT lt_o INTO DATA(ls_o).
      DATA(lv_ord) = CONV trkorr( ls_o-chave ).
      SELECT SINGLE SUM( objetos ) FROM zaig_inv_trab
        WHERE sujeito_tipo = @lv_tipo AND sujeito = @lv_suj AND chave = @ls_o-chave AND origem <> 'IA' INTO @DATA(lv_obj).
      SELECT DISTINCT as4date FROM e070 WHERE ( trkorr = @lv_ord OR strkorr = @lv_ord )
        AND as4date BETWEEN @lv_de AND @lv_ate INTO TABLE @DATA(lt_dt).
      LOOP AT lt_dt INTO DATA(ls_dt).
        ASSIGN lt_dia[ dia = ls_dt-as4date ] TO <d>.
        IF sy-subrc = 0.
          APPEND VALUE #( ordem = condense( ls_o-chave ) texto = condense( ls_o-descricao ) objetos = lv_obj ) TO <d>-ordens.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

    " 3. Os casos do Raio-X (a chave e o dia)
    SELECT chave, descricao FROM zaig_inv_evid WHERE sujeito = @lv_suj AND tipo = 'CASO' INTO TABLE @DATA(lt_cs).
    LOOP AT lt_cs INTO DATA(ls_cs).
      DATA(lv_dc) = replace( val = condense( CONV string( ls_cs-chave ) ) sub = `-` with = `` occ = 0 ).
      IF strlen( lv_dc ) = 8 AND lv_dc CO '0123456789'.
        ASSIGN lt_dia[ dia = CONV d( lv_dc ) ] TO <d>.
        IF sy-subrc = 0.
          APPEND condense( CONV string( ls_cs-descricao ) ) TO <d>-casos.
        ENDIF.
      ENDIF.
    ENDLOOP.

    " 4. Pessoa: a frase do dia que o Monitor ja calculou (nao recalcula o dossie aqui)
    IF lv_tipo = `USUARIO`.
      SELECT dia, frase FROM zaig_mon_ativ WHERE usuario = @lv_suj AND dia BETWEEN @lv_de AND @lv_ate INTO TABLE @DATA(lt_at).
      LOOP AT lt_at INTO DATA(ls_at).
        ASSIGN lt_dia[ dia = ls_at-dia ] TO <d>.
        IF sy-subrc = 0.
          <d>-atividade = condense( ls_at-frase ).
        ENDIF.
      ENDLOOP.
    ENDIF.

    " 5. As tabelas da foto, com o nome em portugues e o porque de serem sensiveis
    SELECT chave, sensivel, SUM( vezes ) AS vezes FROM zaig_inv_evid WHERE sujeito = @lv_suj AND tipo = 'TABELA'
      GROUP BY chave, sensivel INTO TABLE @DATA(lt_tb).
    LOOP AT lt_tb INTO DATA(ls_tb).
      DATA(lv_nome) = condense( CONV string( ls_tb-chave ) ).
      IF line_exists( lt_tab[ nome = lv_nome ] ).
        CONTINUE.
      ENDIF.
      DATA(lv_tn) = CONV tabname( lv_nome ).
      SELECT SINGLE ddtext FROM dd02t WHERE tabname = @lv_tn AND ddlanguage = 'P' AND as4local = 'A' INTO @DATA(lv_tx).
      IF sy-subrc <> 0.
        SELECT SINGLE ddtext FROM dd02t WHERE tabname = @lv_tn AND ddlanguage = 'E' AND as4local = 'A' INTO @lv_tx.
      ENDIF.
      DATA(lv_pq) = zcl_aig_gr_porque=>sensivel( lv_nome ).
      DATA(lv_sens) = xsdbool( ls_tb-sensivel = 'X' OR lv_pq IS NOT INITIAL ).
      IF lv_sens = abap_true AND lv_pq IS INITIAL.
        lv_pq = `Guarda dado pessoal, de acesso ou de segurança.`.
      ENDIF.
      APPEND VALUE #( nome = lv_nome texto = condense( lv_tx ) porque = lv_pq sensivel = lv_sens vezes = ls_tb-vezes ) TO lt_tab.
      CLEAR lv_tx.
    ENDLOOP.
    SORT lt_tab BY sensivel DESCENDING vezes DESCENDING.

    rv = |\{"ok":true,"de":"{ lv_de }","ate":"{ lv_ate }","criado":"{ iso( lv_criado ) }",| &&
         |"dias":{ json( lt_dia ) },"tabelas":{ json( lt_tab ) }\}|.
  ENDMETHOD.

  METHOD atualizar.
    DATA(lv_tipo) = to_upper( CONV string( iv_tipo ) ).
    DATA(lv_suj)  = to_upper( CONV string( iv_sujeito ) ).
    IF lv_tipo = `AGENTE`.
      SELECT SINGLE @abap_true FROM zaig_agente WHERE agente_id = @lv_suj INTO @DATA(lv_ok).
    ELSEIF lv_tipo = `USUARIO`.
      SELECT SINGLE @abap_true FROM usr02 WHERE bname = @lv_suj INTO @lv_ok.
    ENDIF.
    IF lv_ok <> abap_true.
      rv = |\{"ok":false,"mensagem":{ texto_json( |Não achei { COND string( WHEN lv_tipo = `AGENTE` THEN `a IA` ELSE `o usuário` ) } { lv_suj }.| ) }\}|.
      RETURN.
    ENDIF.
    " O alerta de uso anormal de hoje, se o gatilho achou (o mesmo que a regra fixa faz quando roda pelo Eclipse)
    DATA(lv_obj) = CONV zaig_ag_fila-objeto_id( |{ lv_tipo }:{ lv_suj }@{ sy-datum }| ).
    SELECT SINGLE motivo FROM zaig_ag_fila WHERE objeto_tipo = 'SUJEITO' AND objeto_id = @lv_obj INTO @DATA(lv_motivo).
    DATA(lt_t) = zcl_aig_inv_tema=>investigar( iv_sujeito_tipo = lv_tipo iv_sujeito = lv_suj iv_alerta = CONV #( lv_motivo ) ).
    COMMIT WORK AND WAIT.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    rv = |\{"ok":true,"temas":{ lines( lt_t ) },"criado":"{ iso( lv_agora ) }"\}|.
  ENDMETHOD.

  METHOD fora_do_horario.
    " Fora do horario: antes das 7h, depois das 20h ou no fim de semana (a hora da porta ja e a de Brasilia)
    DATA(lv_dow) = ( iv_dia - CONV d( '19000101' ) ) MOD 7. " 0 = segunda ... 5 = sabado, 6 = domingo
    rv = xsdbool( lv_dow >= 5 OR iv_hora < '070000' OR iv_hora >= '200000' ).
  ENDMETHOD.

  METHOD iso.
    " timestampl UTC -> AAAA-MM-DDThh:mm:ssZ (o navegador mostra na hora local)
    IF iv IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv) = |{ iv TIMESTAMP = ISO TIMEZONE = 'UTC   ' }|.
    rv = |{ substring( val = lv len = 19 ) }Z|.
  ENDMETHOD.

  METHOD nome_pessoa.
    DATA(lv_b) = CONV xubname( iv ).
    SELECT SINGLE p~name_text FROM usr21 AS u INNER JOIN adrp AS p ON p~persnumber = u~persnumber
      WHERE u~bname = @lv_b INTO @DATA(lv_n).
    rv = condense( lv_n ).
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.

  METHOD texto_json.
    rv = /ui2/cl_json=>serialize( data = CONV string( iv ) ).
  ENDMETHOD.

  METHOD responder.
    io_server->response->set_status( code = iv_status reason = COND #( WHEN iv_status = 200 THEN `OK` ELSE `Erro` ) ).
    io_server->response->set_header_field( name = 'Content-Type' value = 'application/json; charset=utf-8' ).
    io_server->response->set_header_field( name = 'Cache-Control' value = 'no-store' ).
    io_server->response->set_cdata( iv_json ).
  ENDMETHOD.
ENDCLASS.

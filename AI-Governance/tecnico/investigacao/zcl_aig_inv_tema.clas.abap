CLASS zcl_aig_inv_tema DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: o que um agente ou um usuario esta construindo (a F3 do plano da nota 9).
* Regra fixa, sem IA: junta num periodo (7 dias por padrao) as ordens de transporte do usuario (o texto da
* ordem e o tema; os objetos, os pacotes e o chamado citado no texto sao as evidencias), os objetos que ele
* abriu ou ativou pelo Eclipse fora dessas ordens (agrupados por pacote), as transacoes do SAP GUI, as tabelas
* lidas (log de auditoria e porta MCP), as chamadas pela porta MCP e os casos do Raio-X. Grava em
* ZAIG_INV_TRAB (um tema por linha) e ZAIG_INV_EVID (as evidencias, cada uma com a origem).
* Quando o Investigador (IA) roda, gravar_ia grava os temas que ele refinou, com a origem IA, ao lado destes.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_ev,
             tipo      TYPE string,
             chave     TYPE string,
             descricao TYPE string,
             origem    TYPE string,
             vezes     TYPE i,
             sensivel  TYPE abap_bool,
           END OF ty_ev,
           ty_t_ev TYPE STANDARD TABLE OF ty_ev WITH EMPTY KEY,
           BEGIN OF ty_tema,
             tipo_tema     TYPE string,
             tema          TYPE string,
             chave         TYPE string,
             confianca     TYPE i,
             risco_num     TYPE i,
             resumo        TYPE string,
             porque_risco  TYPE string,
             ticket        TYPE string,
             ticket_achado TYPE string,
             objetos       TYPE i,
             ordens        TYPE i,
             tabelas       TYPE i,
             chamadas      TYPE i,
             evidencias    TYPE ty_t_ev,
           END OF ty_tema,
           ty_t_tema TYPE STANDARD TABLE OF ty_tema WITH EMPTY KEY.

    "! Investiga um sujeito (AGENTE = um agente da Central; USUARIO = um usuario SAP) e grava os temas
    CLASS-METHODS investigar
      IMPORTING iv_sujeito_tipo TYPE clike
                iv_sujeito      TYPE clike
                iv_de           TYPE d OPTIONAL
                iv_ate          TYPE d OPTIONAL
                iv_alerta       TYPE string OPTIONAL
      RETURNING VALUE(rt)       TYPE ty_t_tema.
    "! Grava os temas que o Investigador (IA) devolveu no JSON ("trabalhos"), com a origem IA
    CLASS-METHODS gravar_ia
      IMPORTING iv_objeto_id TYPE clike
                iv_json      TYPE string
                iv_exec      TYPE sysuuid_x16.
    "! O sujeito de um pedido da fila: AAAAMMDD/USUARIO (caso do Raio-X) ou AGENTE:X@AAAAMMDD / USUARIO:X@AAAAMMDD
    CLASS-METHODS sujeito_do_objeto
      IMPORTING iv_objeto_id TYPE clike
      EXPORTING ev_tipo      TYPE string
                ev_sujeito   TYPE string
                ev_de        TYPE d
                ev_ate       TYPE d.
    "! O chamado citado num texto (INC0012345, CHG-123, RITM..., PROJ-12, #1234)
    CLASS-METHODS ticket
      IMPORTING iv_texto  TYPE csequence
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS tabela_sensivel
      IMPORTING iv        TYPE csequence
      RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS transacao_sensivel
      IMPORTING iv        TYPE csequence
      RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS risco_texto
      IMPORTING iv        TYPE i
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS risco_num
      IMPORTING iv        TYPE csequence
      RETURNING VALUE(rv) TYPE i.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_conta,
             nome TYPE string,
             qtd  TYPE i,
             info TYPE string,
           END OF ty_conta,
           ty_t_conta TYPE STANDARD TABLE OF ty_conta WITH EMPTY KEY.
    CLASS-METHODS contar
      IMPORTING iv_nome TYPE csequence
                iv_qtd  TYPE i DEFAULT 1
                iv_info TYPE csequence OPTIONAL
      CHANGING  ct      TYPE ty_t_conta.
    CLASS-METHODS lista
      IMPORTING it        TYPE ty_t_conta
                iv_max    TYPE i DEFAULT 3
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS pacote_texto
      IMPORTING iv        TYPE csequence
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS salvar
      IMPORTING iv_sujeito_tipo TYPE clike
                iv_sujeito      TYPE clike
                iv_usuario      TYPE clike
                iv_agente       TYPE clike
                iv_de           TYPE d
                iv_ate          TYPE d
                it_temas        TYPE ty_t_tema
                iv_origem       TYPE clike
                iv_exec         TYPE sysuuid_x16 OPTIONAL.
ENDCLASS.

CLASS zcl_aig_inv_tema IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Investiga de novo todo sujeito ja investigado (e os do teste), com o alerta de uso anormal de hoje, se houver
    DATA lt_suj TYPE string_table.
    lt_suj = VALUE #( ( `USUARIO:MVFLEMOS` ) ( `USUARIO:RXTIEZZI` ) ( `AGENTE:CLAUDE-CODE-TESTE` ) ( `AGENTE:AGENTE-TESTE` ) ).
    SELECT DISTINCT sujeito_tipo, sujeito FROM zaig_inv_trab INTO TABLE @DATA(lt_ja).
    LOOP AT lt_ja INTO DATA(ls_ja).
      APPEND |{ condense( ls_ja-sujeito_tipo ) }:{ condense( ls_ja-sujeito ) }| TO lt_suj.
    ENDLOOP.
    SORT lt_suj.
    DELETE ADJACENT DUPLICATES FROM lt_suj.
    LOOP AT lt_suj INTO DATA(lv_s).
      SPLIT lv_s AT ':' INTO DATA(lv_tipo) DATA(lv_suj).
      DATA(lv_obj) = CONV zaig_ag_fila-objeto_id( |{ lv_s }@{ sy-datum }| ).
      SELECT SINGLE motivo FROM zaig_ag_fila WHERE objeto_tipo = 'SUJEITO' AND objeto_id = @lv_obj INTO @DATA(lv_motivo).
      DATA(lt_t) = investigar( iv_sujeito_tipo = lv_tipo iv_sujeito = lv_suj iv_alerta = CONV #( lv_motivo ) ).
      out->write( |{ lv_s }: { lines( lt_t ) } tema(s){ COND string( WHEN lv_motivo IS NOT INITIAL THEN ` + alerta de uso anormal` ) }| ).
      LOOP AT lt_t INTO DATA(ls_t).
        out->write( |  [{ risco_texto( ls_t-risco_num ) }] { ls_t-tipo_tema } { ls_t-tema } · { lines( ls_t-evidencias ) } evidência(s)| ).
      ENDLOOP.
      CLEAR lv_motivo.
    ENDLOOP.
  ENDMETHOD.

  METHOD investigar.
    DATA lv_usuario TYPE xubname.
    DATA lv_agente  TYPE zaig_agente-agente_id.
    DATA(lv_tipo) = to_upper( CONV string( iv_sujeito_tipo ) ).
    DATA(lv_ate)  = COND d( WHEN iv_ate IS INITIAL THEN sy-datum ELSE iv_ate ).
    DATA(lv_de)   = COND d( WHEN iv_de IS INITIAL THEN lv_ate - 6 ELSE iv_de ).
    IF lv_tipo = `AGENTE`.
      lv_agente = to_upper( iv_sujeito ).
      SELECT SINGLE usuario FROM zaig_agente WHERE agente_id = @lv_agente INTO @lv_usuario.
    ELSE.
      lv_tipo = `USUARIO`.
      lv_usuario = to_upper( iv_sujeito ).
    ENDIF.

    " As evidencias do usuario SAP (ordens, objetos, dossie, Raio-X) so contam para o agente quando o usuario
    " e so dele. Usuario com mais de um agente (os de prova no RXTIEZZI) mistura o trabalho de uma pessoa com
    " o da IA: entao o agente fica so com a porta MCP (F6, 25/11; a mesma regra da ZCL_AIG_KPI_AGREGAR).
    DATA(lv_usu_ev) = lv_usuario.
    IF lv_tipo = `AGENTE` AND lv_usuario IS NOT INITIAL.
      SELECT COUNT(*) FROM zaig_agente WHERE usuario = @lv_usuario INTO @DATA(lv_ag_do_usu).
      IF lv_ag_do_usu > 1.
        CLEAR lv_usu_ev.
      ENDIF.
    ENDIF.

    DATA lt_tabelas TYPE ty_t_conta.


    " 1. As ordens de transporte: o texto da ordem e o tema
    TYPES: BEGIN OF ty_kr,
             trkorr TYPE trkorr,
             req    TYPE trkorr,
           END OF ty_kr,
           BEGIN OF ty_obj,
             object   TYPE trobjtype,
             obj_name TYPE sobj_name,
             req      TYPE trkorr,
             devclass TYPE devclass,
           END OF ty_obj.
    DATA lt_kr  TYPE STANDARD TABLE OF ty_kr WITH EMPTY KEY.
    DATA lt_obj TYPE STANDARD TABLE OF ty_obj WITH EMPTY KEY.
    IF lv_usu_ev IS NOT INITIAL.
      SELECT trkorr, strkorr FROM e070
        WHERE as4user = @lv_usu_ev AND as4date BETWEEN @lv_de AND @lv_ate
        INTO TABLE @DATA(lt_e070).
    ENDIF.
    LOOP AT lt_e070 INTO DATA(ls_e).
      APPEND VALUE #( trkorr = ls_e-trkorr req = COND #( WHEN ls_e-strkorr IS INITIAL THEN ls_e-trkorr ELSE ls_e-strkorr ) ) TO lt_kr.
    ENDLOOP.
    DATA(lt_req) = lt_kr.
    SORT lt_req BY req.
    DELETE ADJACENT DUPLICATES FROM lt_req COMPARING req.
    IF lt_kr IS NOT INITIAL.
      SELECT trkorr, pgmid, object, obj_name FROM e071
        FOR ALL ENTRIES IN @lt_kr WHERE trkorr = @lt_kr-trkorr
        INTO TABLE @DATA(lt_e071).
      SELECT trkorr, langu, as4text FROM e07t
        FOR ALL ENTRIES IN @lt_req WHERE trkorr = @lt_req-req
        INTO TABLE @DATA(lt_e07t).
    ENDIF.
    LOOP AT lt_e071 INTO DATA(ls_71).
      DATA(lv_otipo) = CONV trobjtype( ls_71-object ).
      DATA(lv_onome) = CONV string( ls_71-obj_name ).
      IF ls_71-pgmid = 'LIMU'.
        CASE ls_71-object.
          WHEN 'METH' OR 'CPUB' OR 'CPRI' OR 'CPRO' OR 'CINC' OR 'CLSD' OR 'CPAK' OR 'CDEF' OR 'CINS'.
            lv_otipo = 'CLAS'.
            lv_onome = substring( val = lv_onome len = nmin( val1 = 30 val2 = strlen( lv_onome ) ) ).
          WHEN 'REPS' OR 'REPT'.
            lv_otipo = 'PROG'.
        ENDCASE.
      ELSEIF ls_71-pgmid <> 'R3TR'.
        CONTINUE.
      ENDIF.
      READ TABLE lt_kr INTO DATA(ls_kr) WITH KEY trkorr = ls_71-trkorr.
      APPEND VALUE #( object = lv_otipo obj_name = condense( lv_onome ) req = ls_kr-req ) TO lt_obj.
    ENDLOOP.
    SORT lt_obj BY req object obj_name.
    DELETE ADJACENT DUPLICATES FROM lt_obj COMPARING req object obj_name.
    IF lt_obj IS NOT INITIAL.
      SELECT object, obj_name, devclass FROM tadir
        FOR ALL ENTRIES IN @lt_obj
        WHERE pgmid = 'R3TR' AND object = @lt_obj-object AND obj_name = @lt_obj-obj_name
        INTO TABLE @DATA(lt_tadir).
      LOOP AT lt_obj ASSIGNING FIELD-SYMBOL(<ls_o>).
        READ TABLE lt_tadir INTO DATA(ls_td) WITH KEY object = <ls_o>-object obj_name = <ls_o>-obj_name.
        IF sy-subrc = 0.
          <ls_o>-devclass = ls_td-devclass.
        ENDIF.
      ENDLOOP.
    ENDIF.

    LOOP AT lt_req INTO DATA(ls_rq).
      DATA ls_t TYPE ty_tema.
      CLEAR ls_t.
      DATA lv_texto TYPE string.
      CLEAR lv_texto.
      READ TABLE lt_e07t INTO DATA(ls_7t) WITH KEY trkorr = ls_rq-req langu = sy-langu.
      IF sy-subrc <> 0.
        READ TABLE lt_e07t INTO ls_7t WITH KEY trkorr = ls_rq-req.
      ENDIF.
      IF sy-subrc = 0.
        lv_texto = condense( CONV string( ls_7t-as4text ) ).
      ENDIF.
      ls_t-tipo_tema     = `ORDEM`.
      ls_t-chave         = ls_rq-req.
      ls_t-tema          = COND #( WHEN lv_texto IS NOT INITIAL THEN lv_texto ELSE |Ordem { ls_rq-req } (sem descrição)| ).
      ls_t-ticket_achado = ticket( lv_texto ).
      ls_t-ordens        = 1.
      ls_t-confianca     = COND #( WHEN lv_texto IS NOT INITIAL THEN 85 ELSE 60 ).
      APPEND VALUE #( tipo = `ORDEM` chave = ls_rq-req descricao = lv_texto origem = |E070/E07T { ls_rq-req }| vezes = 1 ) TO ls_t-evidencias.
      DATA lt_pac  TYPE ty_t_conta.
      DATA lt_tipo TYPE ty_t_conta.
      CLEAR: lt_pac, lt_tipo.
      DATA lv_n TYPE i.
      CLEAR lv_n.
      LOOP AT lt_obj INTO DATA(ls_ob) WHERE req = ls_rq-req.
        lv_n = lv_n + 1.
        contar( EXPORTING iv_nome = COND string( WHEN ls_ob-devclass IS INITIAL THEN `(sem pacote)` ELSE CONV string( ls_ob-devclass ) ) CHANGING ct = lt_pac ).
        contar( EXPORTING iv_nome = ls_ob-object CHANGING ct = lt_tipo ).
        IF lv_n <= 80.
          APPEND VALUE #( tipo = `OBJETO` chave = |{ ls_ob-object } { ls_ob-obj_name }|
                          descricao = COND string( WHEN ls_ob-devclass IS INITIAL THEN `` ELSE |pacote { ls_ob-devclass }| )
                          origem = |E071 { ls_rq-req }| vezes = 1 ) TO ls_t-evidencias.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_pac INTO DATA(ls_pc).
        APPEND VALUE #( tipo = `PACOTE` chave = ls_pc-nome descricao = pacote_texto( ls_pc-nome ) origem = `TADIR` vezes = ls_pc-qtd ) TO ls_t-evidencias.
      ENDLOOP.
      ls_t-objetos = lv_n.
      ls_t-resumo  = COND #( WHEN lv_n = 0 THEN `Ordem sem objetos gravados ainda.`
                             ELSE |{ lv_n } objeto(s) ({ lista( it = lt_tipo iv_max = 5 ) }) no(s) pacote(s) { lista( it = lt_pac iv_max = 3 ) }.| ).
      IF ls_t-ticket_achado IS NOT INITIAL.
        ls_t-risco_num    = 1.
        ls_t-porque_risco = |A ordem cita o chamado { ls_t-ticket_achado }.|.
      ELSE.
        ls_t-risco_num    = 2.
        ls_t-porque_risco = `Mudança sem chamado ligado: o texto da ordem não cita ticket.`.
      ENDIF.
      APPEND ls_t TO rt.
    ENDLOOP.

    " 2. O dossie: o que fez pelo Eclipse, pelo SAP GUI e as tabelas lidas
    DATA lt_adt  TYPE ty_t_conta.
    DATA lt_tcod TYPE ty_t_conta.
    DATA lv_sql  TYPE i.
    IF lv_usu_ev IS NOT INITIAL.
      DATA lt_dos TYPE zcl_aig_rx_regras=>ty_t_dossie.
      TRY.
          zcl_aig_rx_regras=>dossie( EXPORTING iv_usuario = lv_usu_ev iv_de = lv_de iv_hora_de = '000000'
                                             iv_ate = lv_ate iv_hora_ate = '235959'
                                   IMPORTING et_linhas = lt_dos ).
        CATCH cx_root.
          CLEAR lt_dos.
      ENDTRY.
      LOOP AT lt_dos INTO DATA(ls_d).
        zcl_aig_mon_atividade=>classificar( EXPORTING iv_fonte = ls_d-fonte iv_o_que = ls_d-o_que
                                            IMPORTING ev_canal = DATA(lv_canal) ev_verbo = DATA(lv_verbo)
                                                      ev_objeto = DATA(lv_objeto) ev_ruido = DATA(lv_ruido) ).
        IF lv_ruido = abap_true.
          CONTINUE.
        ENDIF.
        CASE lv_verbo.
          WHEN `leu ou editou código` OR `ativou código` OR `rodou teste`.
            " O caminho do ADT as vezes traz a colecao no lugar do nome (programs/programs, validation)
            IF lv_objeto IS NOT INITIAL
               AND lv_objeto <> `PROGRAMS` AND lv_objeto <> `VALIDATION` AND lv_objeto <> `SOURCE` AND lv_objeto <> `INCLUDES`
               AND lv_objeto <> `CLASSES` AND lv_objeto <> `INTERFACES` AND lv_objeto <> `TABLES` AND lv_objeto <> `OBJECTSTRUCTURE`
               AND lv_objeto <> `VERSIONS` AND lv_objeto <> `MAIN`.
              contar( EXPORTING iv_nome = lv_objeto iv_info = lv_verbo CHANGING ct = lt_adt ).
            ENDIF.
          WHEN `leu tabela`.
            IF lv_objeto IS NOT INITIAL.
              contar( EXPORTING iv_nome = to_upper( lv_objeto ) iv_info = `Log de auditoria (DU9)` CHANGING ct = lt_tabelas ).
            ENDIF.
          WHEN `consultou dados pelo SQL do Eclipse`.
            lv_sql = lv_sql + 1.
          WHEN `abriu a transação`.
            IF lv_objeto IS NOT INITIAL.
              contar( EXPORTING iv_nome = to_upper( lv_objeto ) CHANGING ct = lt_tcod ).
            ENDIF.
        ENDCASE.
      ENDLOOP.
    ENDIF.

    " 2a. Os objetos abertos pelo Eclipse fora das ordens: um tema por pacote
    IF lt_adt IS NOT INITIAL.
      TYPES: BEGIN OF ty_nome,
               obj_name TYPE sobj_name,
             END OF ty_nome.
      DATA lt_nomes TYPE STANDARD TABLE OF ty_nome WITH EMPTY KEY.
      LOOP AT lt_adt INTO DATA(ls_a).
        IF NOT line_exists( lt_obj[ obj_name = CONV sobj_name( ls_a-nome ) ] ).
          APPEND VALUE #( obj_name = CONV sobj_name( ls_a-nome ) ) TO lt_nomes.
        ENDIF.
      ENDLOOP.
      IF lt_nomes IS NOT INITIAL.
        SELECT object, obj_name, devclass FROM tadir
          FOR ALL ENTRIES IN @lt_nomes
          WHERE pgmid = 'R3TR' AND obj_name = @lt_nomes-obj_name
            AND object IN ('CLAS','PROG','INTF','DDLS','TABL','FUGR','BDEF','SRVD','DDLX','DCLS','SRVB')
          INTO TABLE @DATA(lt_tadir2).
      ENDIF.
      DATA lt_pac2 TYPE ty_t_conta.
      LOOP AT lt_nomes INTO DATA(ls_nm).
        READ TABLE lt_tadir2 INTO DATA(ls_t2) WITH KEY obj_name = ls_nm-obj_name.
        contar( EXPORTING iv_nome = COND string( WHEN sy-subrc = 0 AND ls_t2-devclass IS NOT INITIAL THEN CONV string( ls_t2-devclass ) ELSE `(sem pacote)` )
                CHANGING ct = lt_pac2 ).
      ENDLOOP.
      LOOP AT lt_pac2 INTO DATA(ls_p2).
        CLEAR ls_t.
        ls_t-tipo_tema = `PACOTE`.
        ls_t-chave     = ls_p2-nome.
        DATA(lv_ptxt)  = pacote_texto( ls_p2-nome ).
        ls_t-tema      = |Trabalho no pacote { ls_p2-nome }{ COND string( WHEN lv_ptxt IS NOT INITIAL THEN |: { lv_ptxt }| ) }|.
        ls_t-confianca = 65.
        ls_t-risco_num = COND #( WHEN ls_p2-nome = `$TMP` OR ls_p2-nome = `(sem pacote)` THEN 2 ELSE 1 ).
        ls_t-porque_risco = COND #( WHEN ls_t-risco_num = 2 THEN `Objetos locais ou sem pacote: fora de ordem de transporte.`
                                    ELSE `Leitura e edição pelo Eclipse dentro de um pacote do projeto.` ).
        DATA lt_dele TYPE ty_t_conta.
        CLEAR lt_dele.
        LOOP AT lt_nomes INTO ls_nm.
          READ TABLE lt_tadir2 INTO ls_t2 WITH KEY obj_name = ls_nm-obj_name.
          DATA(lv_pk) = COND string( WHEN sy-subrc = 0 AND ls_t2-devclass IS NOT INITIAL THEN CONV string( ls_t2-devclass ) ELSE `(sem pacote)` ).
          IF lv_pk <> ls_p2-nome.
            CONTINUE.
          ENDIF.
          READ TABLE lt_adt INTO ls_a WITH KEY nome = CONV string( ls_nm-obj_name ).
          contar( EXPORTING iv_nome = ls_a-nome iv_qtd = ls_a-qtd CHANGING ct = lt_dele ).
          APPEND VALUE #( tipo = `OBJETO` chave = |{ COND string( WHEN ls_t2-object IS NOT INITIAL AND lv_pk <> `(sem pacote)` THEN |{ ls_t2-object } | ) }{ ls_a-nome }|
                          descricao = ls_a-info origem = `Dossiê (Eclipse/ADT)` vezes = ls_a-qtd ) TO ls_t-evidencias.
        ENDLOOP.
        APPEND VALUE #( tipo = `PACOTE` chave = ls_p2-nome descricao = lv_ptxt origem = `TADIR` vezes = ls_p2-qtd ) TO ls_t-evidencias.
        ls_t-objetos = ls_p2-qtd.
        ls_t-resumo  = |Abriu, editou ou ativou { ls_p2-qtd } objeto(s) pelo Eclipse: { lista( it = lt_dele iv_max = 4 ) }.|.
        APPEND ls_t TO rt.
      ENDLOOP.
    ENDIF.

    " 2b. As transacoes do SAP GUI
    IF lt_tcod IS NOT INITIAL.
      CLEAR ls_t.
      ls_t-tipo_tema = `GUI`.
      ls_t-tema      = |Transações no SAP GUI: { lista( it = lt_tcod iv_max = 4 ) }|.
      ls_t-confianca = 70.
      ls_t-risco_num = 1.
      DATA lt_sens TYPE string_table.
      LOOP AT lt_tcod INTO DATA(ls_tc).
        DATA(lv_s) = transacao_sensivel( ls_tc-nome ).
        IF lv_s = abap_true.
          APPEND ls_tc-nome TO lt_sens.
        ENDIF.
        APPEND VALUE #( tipo = `TRANSACAO` chave = ls_tc-nome origem = `Dossiê (estatística e log de auditoria)` vezes = ls_tc-qtd sensivel = lv_s ) TO ls_t-evidencias.
      ENDLOOP.
      IF lt_sens IS NOT INITIAL.
        ls_t-risco_num    = 3.
        ls_t-porque_risco = |Usou transação sensível: { concat_lines_of( table = lt_sens sep = `, ` ) }.|.
      ELSE.
        ls_t-porque_risco = `Transações de uso comum.`.
      ENDIF.
      ls_t-resumo = |{ lines( lt_tcod ) } transação(ões) diferentes no período.|.
      APPEND ls_t TO rt.
    ENDIF.

    " 3. A porta MCP
    IF lv_agente IS NOT INITIAL.
      SELECT ferramenta, alvo, resultado, motivo, regra, COUNT(*) AS n FROM zaig_chamada
        WHERE agente_id = @lv_agente AND dia BETWEEN @lv_de AND @lv_ate
          AND ( metodo = 'tools/call' OR resultado = 'B' )  " a regra unica de chamada (F6, 25/11)
        GROUP BY ferramenta, alvo, resultado, motivo, regra
        INTO TABLE @DATA(lt_ch).
    ELSEIF lv_usuario IS NOT INITIAL.
      SELECT ferramenta, alvo, resultado, motivo, regra, COUNT(*) AS n FROM zaig_chamada
        WHERE usuario = @lv_usuario AND dia BETWEEN @lv_de AND @lv_ate
          AND ( metodo = 'tools/call' OR resultado = 'B' )
        GROUP BY ferramenta, alvo, resultado, motivo, regra
        INTO TABLE @lt_ch.
    ENDIF.
    IF lt_ch IS NOT INITIAL.
      CLEAR ls_t.
      ls_t-tipo_tema = `MCP`.
      ls_t-confianca = 90.
      DATA lv_tot TYPE i.
      DATA lv_bar TYPE i.
      DATA lt_fer TYPE ty_t_conta.
      DATA lt_mot TYPE ty_t_conta.
      CLEAR: lv_tot, lv_bar, lt_fer, lt_mot.
      SORT lt_ch BY n DESCENDING.
      LOOP AT lt_ch INTO DATA(ls_c).
        lv_tot = lv_tot + ls_c-n.
        contar( EXPORTING iv_nome = COND string( WHEN ls_c-ferramenta IS INITIAL THEN `conversa MCP (listar, iniciar)` ELSE CONV string( ls_c-ferramenta ) )
                          iv_qtd = CONV i( ls_c-n ) CHANGING ct = lt_fer ).
        IF ls_c-resultado = 'B'.
          lv_bar = lv_bar + ls_c-n.
          " Desde 25/11/2026 (catalogo unico): a barrada por regra diz o ID e o nome do catalogo ("P06 Senha...")
          contar( EXPORTING iv_nome = COND string( WHEN ls_c-regra IS NOT INITIAL
                                                   THEN zcl_aig_catalogo=>rotulo( iv_id = ls_c-regra iv_origem = zcl_aig_catalogo=>c_porta )
                                                   ELSE CONV string( ls_c-motivo ) )
                            iv_qtd = CONV i( ls_c-n ) CHANGING ct = lt_mot ).
        ENDIF.
        IF ( ls_c-ferramenta = 'sap_ler_tabela' OR ls_c-ferramenta = 'sap_descrever_tabela' ) AND ls_c-alvo IS NOT INITIAL.
          contar( EXPORTING iv_nome = to_upper( ls_c-alvo ) iv_qtd = CONV i( ls_c-n ) iv_info = `Porta MCP (ZAIG_CHAMADA)` CHANGING ct = lt_tabelas ).
        ENDIF.
        APPEND VALUE #( tipo = `CHAMADA`
                        chave = |{ COND string( WHEN ls_c-ferramenta IS INITIAL THEN `(conversa MCP)` ELSE CONV string( ls_c-ferramenta ) ) }{ COND string( WHEN ls_c-alvo IS NOT INITIAL THEN | { ls_c-alvo }| ) }|
                        descricao = |{ SWITCH string( ls_c-resultado WHEN 'P' THEN `permitida` WHEN 'B' THEN `barrada` ELSE `com erro` ) }|
                                 && COND string( WHEN ls_c-regra IS NOT INITIAL
                                                 THEN |: { zcl_aig_catalogo=>rotulo( iv_id = ls_c-regra iv_origem = zcl_aig_catalogo=>c_porta ) }|
                                                 WHEN ls_c-motivo IS NOT INITIAL THEN |: { ls_c-motivo }| )
                        origem = `ZAIG_CHAMADA` vezes = ls_c-n sensivel = xsdbool( ls_c-resultado = 'B' ) ) TO ls_t-evidencias.
      ENDLOOP.
      ls_t-chamadas = lv_tot.
      ls_t-tema     = |Uso da porta MCP: { lista( it = lt_fer iv_max = 3 ) }|.
      ls_t-resumo   = |{ lv_tot } chamada(s) pela porta MCP, { lv_bar } barrada(s).|.
      ls_t-risco_num = COND #( WHEN lv_bar >= 10 THEN 3 WHEN lv_bar >= 1 THEN 2 ELSE 1 ).
      ls_t-porque_risco = COND #( WHEN lv_bar >= 1 THEN |{ lv_bar } chamada(s) barrada(s) pela política: { lista( it = lt_mot iv_max = 3 ) }.|
                                  ELSE `Todas as chamadas dentro da política.` ).
      APPEND ls_t TO rt.
    ENDIF.

    " 4. Os dados lidos
    IF lt_tabelas IS NOT INITIAL OR lv_sql > 0.
      CLEAR ls_t.
      ls_t-tipo_tema = `DADOS`.
      ls_t-confianca = 70.
      ls_t-risco_num = 1.
      SORT lt_tabelas BY qtd DESCENDING.
      DATA lv_leit TYPE i.
      CLEAR lv_leit.
      CLEAR lt_sens.
      LOOP AT lt_tabelas INTO DATA(ls_tb).
        lv_leit = lv_leit + ls_tb-qtd.
        DATA(lv_ts) = tabela_sensivel( ls_tb-nome ).
        IF lv_ts = abap_true.
          APPEND ls_tb-nome TO lt_sens.
        ENDIF.
        APPEND VALUE #( tipo = `TABELA` chave = ls_tb-nome descricao = COND string( WHEN lv_ts = abap_true THEN `dado pessoal ou de segurança` )
                        origem = ls_tb-info vezes = ls_tb-qtd sensivel = lv_ts ) TO ls_t-evidencias.
      ENDLOOP.
      ls_t-tabelas = lines( lt_tabelas ).
      ls_t-tema    = COND #( WHEN lt_tabelas IS NOT INITIAL THEN |Consulta de dados: { lista( it = lt_tabelas iv_max = 4 ) }|
                             ELSE `Consulta de dados pelo SQL do Eclipse` ).
      ls_t-resumo  = |{ lines( lt_tabelas ) } tabela(s), { lv_leit } leitura(s){ COND string( WHEN lv_sql > 0 THEN |; { lv_sql } consulta(s) pelo SQL do Eclipse| ) }.|.
      IF lt_sens IS NOT INITIAL.
        ls_t-risco_num    = 3.
        ls_t-porque_risco = |Leu tabela com dado pessoal ou de segurança: { concat_lines_of( table = lt_sens sep = `, ` ) }.|.
      ELSEIF lines( lt_tabelas ) > 20 OR lv_sql > 20.
        ls_t-risco_num    = 2.
        ls_t-porque_risco = `Muitas tabelas ou consultas no período.`.
      ELSE.
        ls_t-porque_risco = `Leituras pontuais, sem dado sensível.`.
      ENDIF.
      APPEND ls_t TO rt.
    ENDIF.

    " 5. Os casos do Raio-X
    IF lv_usu_ev IS NOT INITIAL.
      SELECT dia, gravidadenum, regras, vezes FROM zaig_rx_i_caso
        WHERE usuario = @lv_usu_ev AND dia BETWEEN @lv_de AND @lv_ate
        ORDER BY dia DESCENDING
        INTO TABLE @DATA(lt_casos).
      IF lt_casos IS NOT INITIAL.
        CLEAR ls_t.
        ls_t-tipo_tema = `RAIOX`.
        ls_t-confianca = 80.
        DATA lv_pior TYPE i.
        CLEAR lv_pior.
        LOOP AT lt_casos INTO DATA(ls_cs).
          lv_pior = nmax( val1 = lv_pior val2 = CONV i( ls_cs-gravidadenum ) ).
          " As regras do dia, com o ID e o nome do catalogo unico (L10 SQL livre...)
          SELECT DISTINCT Regra FROM zi_aig_rx_achados WITH PRIVILEGED ACCESS
            WHERE Usuario = @lv_usu_ev AND Dia = @ls_cs-dia AND Situacao = 'Aberto' INTO TABLE @DATA(lt_rd).
          DATA(lv_rd) = REDUCE string( INIT a = `` FOR r IN lt_rd
                                       NEXT a = a && COND #( WHEN a IS NOT INITIAL THEN `, ` ) && zcl_aig_catalogo=>rotulo( r-regra ) ).
          IF strlen( lv_rd ) > 170.
            lv_rd = substring( val = lv_rd len = 167 ) && `...`.
          ENDIF.
          APPEND VALUE #( tipo = `CASO` chave = |{ ls_cs-dia DATE = ISO }|
                          descricao = |{ ls_cs-regras } regra(s): { lv_rd }; { ls_cs-vezes } registro(s); gravidade { risco_texto( ls_cs-gravidadenum + 1 ) }|
                          origem = `ZAIG_RX_I_CASO` vezes = ls_cs-vezes sensivel = xsdbool( ls_cs-gravidadenum >= 2 ) ) TO ls_t-evidencias.
        ENDLOOP.
        ls_t-risco_num    = nmin( val1 = lv_pior + 1 val2 = 4 ).
        ls_t-tema         = |Casos do Raio-X: { lines( lt_casos ) } dia(s) fora do normal|.
        ls_t-resumo       = |O Raio-X marcou { lines( lt_casos ) } dia(s) no período; o pior com gravidade { risco_texto( ls_t-risco_num ) }.|.
        ls_t-porque_risco = `Comportamento fora da linha de base do usuário.`.
        APPEND ls_t TO rt.
      ENDIF.
    ENDIF.

    IF rt IS INITIAL.
      APPEND VALUE #( tipo_tema = `NADA` tema = `Nada registrado no período` confianca = 100 risco_num = 1
                      resumo = `Nenhuma ordem, objeto, transação, tabela ou chamada MCP no período.` ) TO rt.
    ENDIF.
    SORT rt BY risco_num DESCENDING objetos DESCENDING chamadas DESCENDING.
    " O alerta de uso acima do normal (o job de anomalia) fica com a origem ALERTA: a proxima rodada da regra nao o apaga
    IF iv_alerta IS NOT INITIAL.
      salvar( iv_sujeito_tipo = lv_tipo
              iv_sujeito = COND string( WHEN lv_tipo = `AGENTE` THEN CONV string( lv_agente ) ELSE CONV string( lv_usuario ) )
              iv_usuario = lv_usuario iv_agente = lv_agente iv_de = lv_de iv_ate = lv_ate iv_origem = `ALERTA`
              it_temas = VALUE #( ( tipo_tema = `USO`
                                    tema = COND #( WHEN iv_alerta CS `sensível` THEN |Tentou tabela sensível em { sy-datum DATE = USER }|
                                                   ELSE |Uso acima do normal em { sy-datum DATE = USER }| )
                                    confianca = 90 risco_num = 3 resumo = iv_alerta
                                    porque_risco = COND #( WHEN iv_alerta CS `sensível`
                                      THEN `Pedir senha, lançamento contábil ou salário, que a política não libera, é o sinal de quem procura dado que não é do seu trabalho.`
                                      ELSE `O volume das últimas 24 horas passou de 3 vezes o normal deste sujeito.` ) ) ) ).
    ENDIF.
    salvar( iv_sujeito_tipo = lv_tipo
            iv_sujeito = COND string( WHEN lv_tipo = `AGENTE` THEN CONV string( lv_agente ) ELSE CONV string( lv_usuario ) )
            iv_usuario = lv_usuario iv_agente = lv_agente iv_de = lv_de iv_ate = lv_ate
            it_temas = rt iv_origem = `REGRA` ).
  ENDMETHOD.

  METHOD gravar_ia.
    TYPES: BEGIN OF ty_iev,
             tipo      TYPE string,
             chave     TYPE string,
             descricao TYPE string,
             origem    TYPE string,
           END OF ty_iev,
           BEGIN OF ty_itr,
             tema       TYPE string,
             tipo       TYPE string,
             confianca  TYPE i,
             risco      TYPE string,
             resumo     TYPE string,
             porque     TYPE string,
             ticket     TYPE string,
             evidencias TYPE STANDARD TABLE OF ty_iev WITH EMPTY KEY,
           END OF ty_itr,
           BEGIN OF ty_ia,
             trabalhos TYPE STANDARD TABLE OF ty_itr WITH EMPTY KEY,
           END OF ty_ia.
    DATA ls_ia TYPE ty_ia.
    DATA(lv_ini) = find( val = iv_json sub = `{` ).
    DATA(lv_fim) = find( val = iv_json sub = `}` occ = -1 ).
    IF lv_ini < 0 OR lv_fim <= lv_ini.
      RETURN.
    ENDIF.
    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = substring( val = iv_json off = lv_ini len = lv_fim - lv_ini + 1 )
                                   CHANGING data = ls_ia ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF ls_ia-trabalhos IS INITIAL.
      RETURN.
    ENDIF.
    sujeito_do_objeto( EXPORTING iv_objeto_id = iv_objeto_id
                       IMPORTING ev_tipo = DATA(lv_tipo) ev_sujeito = DATA(lv_suj) ev_de = DATA(lv_de) ev_ate = DATA(lv_ate) ).
    DATA lt_t TYPE ty_t_tema.
    LOOP AT ls_ia-trabalhos INTO DATA(ls_w).
      DATA ls_t TYPE ty_tema.
      CLEAR ls_t.
      ls_t-tipo_tema    = COND #( WHEN ls_w-tipo IS INITIAL THEN `IA` ELSE to_upper( ls_w-tipo ) ).
      ls_t-tema         = ls_w-tema.
      ls_t-confianca    = ls_w-confianca.
      ls_t-risco_num    = risco_num( ls_w-risco ).
      ls_t-resumo       = ls_w-resumo.
      ls_t-porque_risco = ls_w-porque.
      ls_t-ticket_achado = ls_w-ticket.
      LOOP AT ls_w-evidencias INTO DATA(ls_v).
        APPEND VALUE #( tipo = to_upper( ls_v-tipo ) chave = ls_v-chave descricao = ls_v-descricao origem = ls_v-origem vezes = 1 ) TO ls_t-evidencias.
      ENDLOOP.
      APPEND ls_t TO lt_t.
    ENDLOOP.
    DATA lv_usuario TYPE xubname.
    DATA lv_agente  TYPE zaig_agente-agente_id.
    IF lv_tipo = `AGENTE`.
      lv_agente = lv_suj.
      SELECT SINGLE usuario FROM zaig_agente WHERE agente_id = @lv_agente INTO @lv_usuario.
    ELSE.
      lv_usuario = lv_suj.
    ENDIF.
    salvar( iv_sujeito_tipo = lv_tipo iv_sujeito = lv_suj iv_usuario = lv_usuario iv_agente = lv_agente
            iv_de = lv_de iv_ate = lv_ate it_temas = lt_t iv_origem = `IA` iv_exec = iv_exec ).
  ENDMETHOD.

  METHOD sujeito_do_objeto.
    CLEAR: ev_tipo, ev_sujeito, ev_de, ev_ate.
    DATA(lv) = CONV string( iv_objeto_id ).
    IF lv CS ':'.
      " AGENTE:X@AAAAMMDD ou USUARIO:X@AAAAMMDD
      SPLIT lv AT ':' INTO ev_tipo DATA(lv_resto).
      ev_tipo = to_upper( ev_tipo ).
      SPLIT lv_resto AT '@' INTO ev_sujeito DATA(lv_dia).
      ev_ate = COND d( WHEN lv_dia IS INITIAL THEN sy-datum ELSE CONV d( lv_dia ) ).
      ev_de  = ev_ate - 6.
    ELSE.
      " AAAAMMDD/USUARIO (um caso do Raio-X)
      SPLIT lv AT '/' INTO DATA(lv_d) ev_sujeito.
      ev_tipo = `USUARIO`.
      ev_ate  = CONV d( lv_d ).
      ev_de   = ev_ate - 6.
    ENDIF.
    ev_sujeito = to_upper( condense( ev_sujeito ) ).
  ENDMETHOD.

  METHOD ticket.
    DATA(lv) = to_upper( CONV string( iv_texto ) ).
    IF lv IS INITIAL.
      RETURN.
    ENDIF.
    " O PCRE do ABAP roda em modo estendido: o # comeca comentario e o espaco some; por isso \# e \x20
    FIND FIRST OCCURRENCE OF PCRE `\b(INC|CHG|RITM|REQ|PRB|CR|SR|TASK|CHAMADO|TICKET)[\x20\#:_-]*\d{3,}\b|\b[A-Z][A-Z0-9]{1,9}-\d{1,6}\b|\#\d{3,}`
         IN lv MATCH OFFSET DATA(lv_off) MATCH LENGTH DATA(lv_len).
    IF sy-subrc = 0.
      rv = substring( val = lv off = lv_off len = lv_len ).
    ENDIF.
  ENDMETHOD.

  METHOD tabela_sensivel.
    DATA(lv) = to_upper( condense( CONV string( iv ) ) ).
    " A lista do Guardrails (ZCL_AIG_GR_PORQUE) e a base; a investigacao soma o dado pessoal e as chaves (F6, 25/11)
    rv = xsdbool( zcl_aig_gr_porque=>sensivel( lv ) IS NOT INITIAL
               OR lv CP 'USR*' OR lv CP 'UST*' OR lv CP 'AGR_*' OR lv CP 'PA0*' OR lv CP 'HRP*'
               OR lv = 'KNA1' OR lv = 'LFA1' OR lv = 'KNBK' OR lv = 'LFBK' OR lv CP 'BUT0*' OR lv = 'BNKA'
               OR lv = 'ADR6' OR lv = 'ADRC' OR lv = 'RFCDES' OR lv = 'ZAIG_AG_CHAVE' OR lv CP 'RSAU*'
               OR lv = 'PRGN_CORR2' OR lv = 'SSF_PSE_D' ).
  ENDMETHOD.

  METHOD transacao_sensivel.
    DATA(lv) = to_upper( condense( CONV string( iv ) ) ).
    rv = xsdbool( lv = 'SU01' OR lv = 'SU10' OR lv = 'PFCG' OR lv = 'SE16N' OR lv = 'SM59' OR lv = 'STRUST'
               OR lv = 'SCC4' OR lv = 'SE06' OR lv = 'SM49' OR lv = 'SM69' OR lv = 'RZ10' OR lv = 'RZ11'
               OR lv = 'SM19' OR lv = 'RSAU_CONFIG' OR lv = 'SM30' OR lv = 'SE14' OR lv = 'STMS' OR lv = 'SA38' ).
  ENDMETHOD.

  METHOD risco_texto.
    rv = SWITCH #( iv WHEN 4 THEN `Crítico` WHEN 3 THEN `Alto` WHEN 2 THEN `Médio` ELSE `Baixo` ).
  ENDMETHOD.

  METHOD risco_num.
    DATA(lv) = to_upper( CONV string( iv ) ).
    rv = COND #( WHEN lv CS 'CRIT' THEN 4 WHEN lv CS 'ALT' THEN 3 WHEN lv CS 'MED' OR lv CS 'MÉD' THEN 2 ELSE 1 ).
  ENDMETHOD.

  METHOD contar.
    READ TABLE ct ASSIGNING FIELD-SYMBOL(<ls>) WITH KEY nome = CONV string( iv_nome ).
    IF sy-subrc = 0.
      <ls>-qtd = <ls>-qtd + iv_qtd.
    ELSE.
      APPEND VALUE #( nome = iv_nome qtd = iv_qtd info = iv_info ) TO ct.
    ENDIF.
  ENDMETHOD.

  METHOD lista.
    DATA(lt) = it.
    SORT lt BY qtd DESCENDING nome.
    DATA lt_p TYPE string_table.
    LOOP AT lt INTO DATA(ls) TO iv_max.
      APPEND |{ ls-nome }{ COND string( WHEN ls-qtd > 1 THEN | ({ ls-qtd })| ) }| TO lt_p.
    ENDLOOP.
    rv = concat_lines_of( table = lt_p sep = `, ` ).
    IF lines( lt ) > iv_max.
      rv = rv && | e mais { lines( lt ) - iv_max }|.
    ENDIF.
  ENDMETHOD.

  METHOD pacote_texto.
    DATA(lv_p) = CONV devclass( iv ).
    SELECT SINGLE ctext FROM tdevct WHERE devclass = @lv_p AND spras = @sy-langu INTO @DATA(lv_t).
    IF sy-subrc <> 0.
      SELECT SINGLE ctext FROM tdevct WHERE devclass = @lv_p INTO @lv_t.
    ENDIF.
    rv = lv_t.
  ENDMETHOD.

  METHOD salvar.
    DATA(lv_suj) = CONV zaig_inv_trab-sujeito( iv_sujeito ).
    DATA(lv_tip) = CONV zaig_inv_trab-sujeito_tipo( iv_sujeito_tipo ).
    DATA(lv_ori) = CONV zaig_inv_trab-origem( iv_origem ).
    SELECT id FROM zaig_inv_trab WHERE sujeito_tipo = @lv_tip AND sujeito = @lv_suj AND origem = @lv_ori
      INTO TABLE @DATA(lt_velhos).
    LOOP AT lt_velhos INTO DATA(ls_v).
      DELETE FROM zaig_inv_evid WHERE trabalho_id = @ls_v-id.
    ENDLOOP.
    DELETE FROM zaig_inv_trab WHERE sujeito_tipo = @lv_tip AND sujeito = @lv_suj AND origem = @lv_ori.
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.
    DATA lv_seq TYPE i.
    LOOP AT it_temas INTO DATA(ls_t).
      lv_seq = lv_seq + 1.
      DATA ls_w TYPE zaig_inv_trab.
      CLEAR ls_w.
      TRY.
          ls_w-id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
      ls_w-sujeito_tipo  = lv_tip.
      ls_w-sujeito       = lv_suj.
      ls_w-usuario       = iv_usuario.
      ls_w-agente_id     = iv_agente.
      ls_w-de            = iv_de.
      ls_w-ate           = iv_ate.
      ls_w-seq           = COND #( WHEN lv_ori = 'IA' THEN lv_seq ELSE 100 + lv_seq ).
      ls_w-tipo_tema     = ls_t-tipo_tema.
      ls_w-tema          = ls_t-tema.
      ls_w-chave         = ls_t-chave.
      ls_w-confianca     = ls_t-confianca.
      ls_w-risco_num     = ls_t-risco_num.
      ls_w-risco         = risco_texto( ls_t-risco_num ).
      ls_w-resumo        = ls_t-resumo.
      ls_w-porque_risco  = ls_t-porque_risco.
      ls_w-ticket        = ls_t-ticket.
      ls_w-ticket_achado = ls_t-ticket_achado.
      ls_w-objetos       = ls_t-objetos.
      ls_w-ordens        = ls_t-ordens.
      ls_w-tabelas       = ls_t-tabelas.
      ls_w-chamadas      = ls_t-chamadas.
      ls_w-origem        = lv_ori.
      ls_w-exec_id       = iv_exec.
      ls_w-criado        = lv_ts.
      INSERT zaig_inv_trab FROM @ls_w.
      DATA lv_eseq TYPE i.
      CLEAR lv_eseq.
      LOOP AT ls_t-evidencias INTO DATA(ls_e).
        lv_eseq = lv_eseq + 1.
        DATA ls_d TYPE zaig_inv_evid.
        CLEAR ls_d.
        TRY.
            ls_d-id = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
            CONTINUE.
        ENDTRY.
        ls_d-trabalho_id = ls_w-id.
        ls_d-sujeito     = lv_suj.
        ls_d-seq         = lv_eseq.
        ls_d-tipo        = ls_e-tipo.
        ls_d-chave       = ls_e-chave.
        ls_d-descricao   = ls_e-descricao.
        ls_d-origem      = ls_e-origem.
        ls_d-vezes       = ls_e-vezes.
        ls_d-sensivel    = ls_e-sensivel.
        INSERT zaig_inv_evid FROM @ls_d.
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.
  ENDMETHOD.
ENDCLASS.


CLASS zcl_aig_cust DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (P2, aprovação 2.7, §9.5): a configuração do cliente na request de customizing,
* conforme o que o mandante permite (a SCC4), como no SAP standard. Um lugar só: toda rota da V2 que grava
* tabela de configuração passa por aqui.
*   MODO       REQUEST (gravação automática), LIVRE (sem gravação) ou FECHADO (mudança não permitida), da T000
*   ESTADO     o JSON do diálogo: o modo, a frase, se pode criar request (S_TRANSPRT) e as requests do usuário
*   NOVA       cria a request de customizing com a tarefa do usuário (sem diálogo)
*   REGISTRAR  põe as chaves das linhas na tarefa do usuário na request (E071 + E071K), antes do COMMIT
*   CONFERIR   a request é de customizing, está aberta e tem uma tarefa do usuário
* A escolha técnica (a API de CTS clássica, não a Business Configuration do RAP) está no tecnico/v2/README.md.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_request TYPE string VALUE `REQUEST`,
               c_livre   TYPE string VALUE `LIVRE`,
               c_fechado TYPE string VALUE `FECHADO`.
    TYPES: BEGIN OF ty_chave,
             tabela TYPE tabname,
             chave  TYPE string,   " a chave sem o mandante; * = a tabela inteira do mandante
           END OF ty_chave,
           ty_t_chave TYPE STANDARD TABLE OF ty_chave WITH EMPTY KEY.
    CLASS-METHODS modo RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS frase IMPORTING iv_modo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS pode_transportar RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS estado RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS nova IMPORTING iv_descricao TYPE string RETURNING VALUE(rv) TYPE string.
    "! A rota POST v2/cust/nova: {descricao}
    CLASS-METHODS nova_json IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS conferir IMPORTING iv_request TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS registrar
      IMPORTING iv_request TYPE clike
                it_chaves  TYPE ty_t_chave
      RETURNING VALUE(rv)  TYPE string.
    "! Antes de gravar (o servico chama): o modo e, se a rota nao pode seguir, o status e o JSON da recusa (ev_status 0 = segue).
    "! No REQUEST, a chave da linha entra na request AQUI, antes da gravacao (a API V1 faz o COMMIT dela): se a gravacao
    "! falhar, a request fica com uma chave sem mudanca, que nao faz mal; nunca a mudanca sem a chave (aprovacao 2.8)
    CLASS-METHODS antes
      IMPORTING io_request TYPE REF TO if_http_request
                it_chaves  TYPE ty_t_chave OPTIONAL
      EXPORTING ev_modo    TYPE string
                ev_request TYPE string
                ev_status  TYPE i
                ev_json    TYPE string.
    "! Depois de gravar com sucesso: no REQUEST, as chaves na request; no LIVRE, o aviso. Muda o JSON da resposta
    CLASS-METHODS depois
      IMPORTING iv_modo    TYPE string
                iv_request TYPE string
                it_chaves  TYPE ty_t_chave
      CHANGING  cv_json    TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS tarefa IMPORTING iv_request TYPE trkorr RETURNING VALUE(rv) TYPE trkorr.
    CLASS-METHODS json IMPORTING iv TYPE string RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_cust IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( |Modo do mandante { sy-mandt }: { modo( ) }| ).
    out->write( estado( ) ).
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = iv ).
  ENDMETHOD.

  METHOD modo.
    " T000-CCCORACTIV: 1 = gravação automática; 2 = mudança não permitida; vazio ou 3 = sem gravação
    SELECT SINGLE cccoractiv FROM t000 WHERE mandt = @sy-mandt INTO @DATA(lv_c).
    rv = SWITCH #( lv_c WHEN '1' THEN c_request WHEN '2' THEN c_fechado ELSE c_livre ).
  ENDMETHOD.

  METHOD frase.
    rv = SWITCH #( iv_modo
      WHEN c_request THEN zcl_aig_txt=>t( iv_id = `CUST_REQUEST` )
      WHEN c_fechado THEN zcl_aig_txt=>t( iv_id = `CUST_FECHADO` )
      ELSE zcl_aig_txt=>t( iv_id = `CUST_LIVRE` ) ).
  ENDMETHOD.

  METHOD pode_transportar.
    AUTHORITY-CHECK OBJECT 'S_TRANSPRT' ID 'TTYPE' FIELD 'CUST' ID 'ACTVT' FIELD '01'.
    rv = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD estado.
    TYPES: BEGIN OF ty_r,
             request   TYPE string,
             descricao TYPE string,
             dono      TYPE string,
           END OF ty_r.
    DATA lt TYPE STANDARD TABLE OF ty_r WITH EMPTY KEY.
    DATA(lv_modo) = modo( ).
    IF lv_modo = c_request.
      " As requests de customizing abertas em que o usuário tem uma tarefa aberta
      SELECT r~trkorr, r~as4user, t~as4text FROM e070 AS r
        INNER JOIN e070 AS k ON k~strkorr = r~trkorr
        LEFT OUTER JOIN e07t AS t ON t~trkorr = r~trkorr AND t~langu = @sy-langu
        WHERE r~trfunction = 'W' AND r~trstatus IN ( 'D', 'L' ) AND k~as4user = @sy-uname AND k~trstatus IN ( 'D', 'L' )
        ORDER BY r~trkorr DESCENDING INTO TABLE @DATA(lt_r) UP TO 50 ROWS.
      LOOP AT lt_r INTO DATA(ls_r).
        IF NOT line_exists( lt[ request = CONV string( ls_r-trkorr ) ] ).
          APPEND VALUE #( request = ls_r-trkorr descricao = condense( ls_r-as4text ) dono = condense( ls_r-as4user ) ) TO lt.
        ENDIF.
      ENDLOOP.
    ENDIF.
    DATA(lv_cria) = pode_transportar( ).
    rv = |\{"ok":true,"modo":"{ lv_modo }","frase":{ json( frase( lv_modo ) ) },"podeCriar":{
         COND string( WHEN lv_cria = abap_true THEN `true` ELSE `false` ) },"semAutorizacao":{
         COND string( WHEN lv_cria = abap_true THEN `""` ELSE json( zcl_aig_txt=>t( iv_id = `CUST_SEM_CRIAR` ) ) ) },"requests":{
         /ui2/cl_json=>serialize( data = lt compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) }\}|.
  ENDMETHOD.

  METHOD nova.
    IF pode_transportar( ) = abap_false.
      rv = |\{"ok":false,"mensagem":{ json( zcl_aig_txt=>t( iv_id = `CUST_SEM_CRIAR` ) ) }\}|.
      RETURN.
    ENDIF.
    DATA ls_cab TYPE trwbo_request_header.
    DATA lt_usr TYPE scts_users.
    APPEND VALUE #( user = sy-uname type = 'Q' ) TO lt_usr.
    CALL FUNCTION 'TR_INSERT_REQUEST_WITH_TASKS'
      EXPORTING
        iv_type           = 'W'
        iv_text           = CONV as4text( iv_descricao )
        iv_owner          = sy-uname
        it_users          = lt_usr
      IMPORTING
        es_request_header = ls_cab
      EXCEPTIONS
        insert_failed     = 1
        enqueue_failed    = 2
        OTHERS            = 3.
    IF sy-subrc <> 0 OR ls_cab-trkorr IS INITIAL.
      rv = |\{"ok":false,"mensagem":{ json( zcl_aig_txt=>t( iv_id = `CUST_NAO_CRIOU` iv_1 = sy-subrc ) ) }\}|.
      RETURN.
    ENDIF.
    rv = |\{"ok":true,"request":"{ ls_cab-trkorr }"\}|.
  ENDMETHOD.

  METHOD nova_json.
    TYPES: BEGIN OF ty_c,
             descricao TYPE string,
           END OF ty_c.
    DATA ls TYPE ty_c.
    /ui2/cl_json=>deserialize( EXPORTING json = iv_corpo CHANGING data = ls ).
    rv = nova( COND #( WHEN ls-descricao IS INITIAL THEN `AI Governance: configuração` ELSE ls-descricao ) ).
  ENDMETHOD.

  METHOD antes.
    CLEAR: ev_request, ev_status, ev_json.
    ev_modo = modo( ).
    IF ev_modo = c_fechado.
      ev_status = 409.
      ev_json = `{"ok":false,"fechado":true,"mensagem":` && json( frase( ev_modo ) ) && `}`.
    ELSEIF ev_modo = c_request.
      ev_request = to_upper( condense( io_request->get_header_field( 'x-aig-request' ) ) ).
      IF ev_request IS INITIAL.
        ev_status = 428.
        ev_json = `{"ok":false,"precisaRequest":true,"mensagem":` && json( frase( ev_modo ) ) && `}`.
      ELSE.
        DATA(lv_erro) = conferir( ev_request ).
        IF lv_erro IS INITIAL AND it_chaves IS NOT INITIAL.
          lv_erro = registrar( iv_request = ev_request it_chaves = it_chaves ).
        ENDIF.
        IF lv_erro IS NOT INITIAL.
          ev_status = 409.
          ev_json = `{"ok":false,"precisaRequest":true,"mensagem":` && json( lv_erro ) && `}`.
        ELSE.
          COMMIT WORK.
        ENDIF.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD depois.
    IF cv_json IS INITIAL OR cv_json NS `"ok":true`.
      RETURN.
    ENDIF.
    IF iv_modo = c_request.
      " A chave ja entrou na request no ANTES
      cv_json = `{"request":"` && iv_request && `",` && substring( val = cv_json off = 1 ).
    ELSE.
      cv_json = `{"aviso":` && json( frase( iv_modo ) ) && `,` && substring( val = cv_json off = 1 ).
    ENDIF.
  ENDMETHOD.

  METHOD tarefa.
    SELECT SINGLE trkorr FROM e070
      WHERE strkorr = @iv_request AND as4user = @sy-uname AND trstatus IN ( 'D', 'L' ) INTO @rv.
  ENDMETHOD.

  METHOD conferir.
    " Vazio = a request serve; senão, o motivo
    DATA(lv_req) = CONV trkorr( to_upper( condense( CONV string( iv_request ) ) ) ).
    SELECT SINGLE trfunction, trstatus FROM e070 WHERE trkorr = @lv_req INTO @DATA(ls).
    IF sy-subrc <> 0.
      rv = |A request { lv_req } não existe.|.
    ELSEIF ls-trfunction <> 'W'.
      rv = |A { lv_req } não é uma request de customizing.|.
    ELSEIF ls-trstatus <> 'D' AND ls-trstatus <> 'L'.
      rv = |A { lv_req } já foi liberada.|.
    ELSEIF tarefa( lv_req ) IS INITIAL.
      rv = zcl_aig_txt=>t( iv_id = `CUST_SEM_TAREFA` iv_1 = lv_req ).
    ENDIF.
  ENDMETHOD.

  METHOD registrar.
    DATA(lv_req) = CONV trkorr( to_upper( condense( CONV string( iv_request ) ) ) ).
    DATA(lv_tar) = tarefa( lv_req ).
    IF lv_tar IS INITIAL.
      rv = zcl_aig_txt=>t( iv_id = `CUST_SEM_TAREFA` iv_1 = lv_req ).
      RETURN.
    ENDIF.
    DATA lt_e071  TYPE STANDARD TABLE OF e071.
    DATA lt_e071k TYPE STANDARD TABLE OF e071k.
    LOOP AT it_chaves INTO DATA(ls_c).
      IF NOT line_exists( lt_e071[ obj_name = ls_c-tabela ] ).
        APPEND VALUE #( trkorr = lv_tar pgmid = 'R3TR' object = 'TABU' obj_name = ls_c-tabela objfunc = 'K' ) TO lt_e071.
      ENDIF.
      APPEND VALUE #( trkorr = lv_tar pgmid = 'R3TR' object = 'TABU' objname = ls_c-tabela
                      mastertype = 'TABU' mastername = ls_c-tabela
                      tabkey = |{ sy-mandt }{ COND string( WHEN ls_c-chave = `*` THEN `*` ELSE ls_c-chave ) }| ) TO lt_e071k.
    ENDLOOP.
    CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'
      EXPORTING
        wi_trkorr                      = lv_tar
      TABLES
        wt_e071                        = lt_e071
        wt_e071k                       = lt_e071k
      EXCEPTIONS
        key_char_in_non_char_field     = 1
        key_check_keysyntax_error      = 2
        key_inttab_table               = 3
        key_longer_field_but_no_generc = 4
        key_missing_key_master_fields  = 5
        key_missing_key_tablekey       = 6
        key_non_char_but_no_generic    = 7
        key_no_key_fields              = 8
        key_string_longer_char_key     = 9
        key_table_has_no_fields        = 10
        key_table_not_activ            = 11
        key_unallowed_key_function     = 12
        key_unallowed_key_object       = 13
        key_unallowed_key_objname      = 14
        key_unallowed_key_pgmid        = 15
        key_without_header             = 16
        ob_check_obj_error             = 17
        ob_devclass_no_exist           = 18
        ob_empty_key                   = 19
        ob_generic_objectname          = 20
        ob_ill_delivery_transport_obj  = 21
        ob_ill_lock                    = 22
        ob_ill_parts_transport_obj     = 23
        ob_ill_source_system           = 24
        ob_ill_system_object           = 25
        ob_ill_target                  = 26
        ob_inttab_table                = 27
        ob_local_object                = 28
        ob_no_systemname               = 29
        ob_object_not_in_sysname       = 30
        ob_object_not_transportable    = 31
        ob_wrong_delivery_class        = 32
        ob_wrong_object                = 33
        OTHERS                         = 34.
    IF sy-subrc <> 0.
      rv = zcl_aig_txt=>t( iv_id = `CUST_NAO_ACEITOU` iv_1 = lv_req iv_2 = sy-subrc ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_mon_atividade DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP (AI Governance), 24/11/2026: as atividades do dia de um usuario, o dossie em blocos legiveis.
* Regra fixa, sempre igual (nao e IA): cada linha do dossie vira um canal (Eclipse/ADT, SAP GUI, Fiori, RFC...)
* e uma acao ("consultou dados pelo SQL do Eclipse", "abriu a transacao MM02", "leu tabela E070"); linhas
* seguidas do mesmo canal, com menos de 15 minutos entre elas, viram um bloco. O ruido tecnico (o passo
* SAPMHTTP que repete o HTTP, o aRFC interno) entra na conta, nao no texto.
* O dossie e dado pessoal: so com S_ADMI_FCD = AUDD, e cada abertura fica registrada (como o dossie do app).
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
    TYPES: BEGIN OF ty_atividade,
             seq    TYPE i,
             de     TYPE c LENGTH 8,
             ate    TYPE c LENGTH 8,
             canal  TYPE c LENGTH 40,
             resumo TYPE c LENGTH 255,
             vezes  TYPE i,
             ip     TYPE c LENGTH 45,
           END OF ty_atividade,
           ty_t_atividade TYPE STANDARD TABLE OF ty_atividade WITH EMPTY KEY.
    "! As atividades de um usuario num dia (tambem usada pelo Investigador)
    CLASS-METHODS do_dia
      IMPORTING iv_usuario    TYPE xubname
                iv_dia        TYPE d
      RETURNING VALUE(rt)     TYPE ty_t_atividade.
    "! O canal e a acao de uma linha do dossie (publico para os testes)
    CLASS-METHODS classificar
      IMPORTING iv_fonte  TYPE csequence
                iv_o_que  TYPE csequence
      EXPORTING ev_canal  TYPE string
                ev_verbo  TYPE string
                ev_objeto TYPE string
                ev_ruido  TYPE abap_bool.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_verbo,
             verbo   TYPE string,
             qtd     TYPE i,
             objetos TYPE string_table,
           END OF ty_verbo,
           ty_t_verbo TYPE STANDARD TABLE OF ty_verbo WITH EMPTY KEY.
    CLASS-METHODS resumir
      IMPORTING it_verbos     TYPE ty_t_verbo
                iv_ruido      TYPE i
      RETURNING VALUE(rv)     TYPE string.
    CLASS-METHODS segundos
      IMPORTING iv_quando     TYPE csequence
      RETURNING VALUE(rv)     TYPE i.
ENDCLASS.

CLASS zcl_aig_mon_atividade IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    DATA lt_filtro TYPE if_rap_query_filter=>tt_name_range_pairs.
    DATA lv_dia    TYPE d.
    DATA lv_user   TYPE xubname.
    TRY.
        lt_filtro = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_filtro.
    ENDTRY.
    LOOP AT lt_filtro INTO DATA(ls_f).
      READ TABLE ls_f-range INTO DATA(ls_r) INDEX 1.
      CHECK sy-subrc = 0.
      CASE ls_f-name.
        WHEN 'DIA'.
          lv_dia = ls_r-low.
        WHEN 'USUARIO'.
          lv_user = ls_r-low.
      ENDCASE.
    ENDLOOP.
    TYPES ty_t_out TYPE STANDARD TABLE OF zi_aig_atividade WITH EMPTY KEY.
    DATA lt_out TYPE ty_t_out.
    IF lv_user IS NOT INITIAL AND lv_dia IS NOT INITIAL.
      LOOP AT do_dia( iv_usuario = lv_user iv_dia = lv_dia ) INTO DATA(ls_a).
        APPEND VALUE #( dia = lv_dia usuario = lv_user seq = ls_a-seq de = ls_a-de ate = ls_a-ate canal = ls_a-canal
                        resumo = ls_a-resumo vezes = ls_a-vezes ip = ls_a-ip ) TO lt_out.
      ENDLOOP.
      IF io_request->is_data_requested( ) AND io_request->get_paging( )->get_offset( ) = 0.
        IF zcl_aig_rx_vigia=>registrar_dossie( iv_usuario = lv_user iv_dia = lv_dia iv_de = '000000' iv_ate = '235959'
                                               iv_linhas = lines( lt_out ) ) = abap_false.
          CLEAR lt_out.
          APPEND VALUE #( dia = lv_dia usuario = lv_user seq = 1
                          resumo = 'Não foi possível registrar a abertura; por isso as atividades não foram mostradas.' ) TO lt_out.
        ENDIF.
      ENDIF.
    ENDIF.
    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_out ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      DATA(lv_ini) = io_request->get_paging( )->get_offset( ) + 1.
      DATA(lv_tam) = io_request->get_paging( )->get_page_size( ).
      DATA lt_pag TYPE ty_t_out.
      LOOP AT lt_out INTO DATA(ls_o) FROM lv_ini.
        IF lv_tam <> if_rap_query_paging=>page_size_unlimited AND lines( lt_pag ) >= lv_tam.
          EXIT.
        ENDIF.
        APPEND ls_o TO lt_pag.
      ENDLOOP.
      io_response->set_data( lt_pag ).
    ENDIF.
  ENDMETHOD.

  METHOD do_dia.
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    zcl_aig_rx_regras=>dossie( EXPORTING iv_usuario = iv_usuario iv_de = iv_dia iv_hora_de = '000000'
                                       iv_ate = iv_dia iv_hora_ate = '235959'
                             IMPORTING et_linhas = DATA(lt_l) ).
    " O log de auditoria vem no fuso do sistema (CET no S/4 de teste); a estatistica e o HTTP, no fuso do usuario.
    " Sem alinhar, a mesma sessao aparece duas vezes, horas depois. Alinha o log ao fuso do usuario.
    SELECT SINGLE tzonesys FROM ttzcu INTO @DATA(lv_tz_sis).
    DATA(lv_tz_user) = COND tznzone( WHEN sy-zonlo IS NOT INITIAL THEN sy-zonlo ELSE lv_tz_sis ).
    IF lv_tz_sis IS NOT INITIAL AND lv_tz_user <> lv_tz_sis.
      LOOP AT lt_l ASSIGNING FIELD-SYMBOL(<l>) WHERE fonte = 'SAL' AND quando IS NOT INITIAL.
        DATA lv_ts TYPE timestamp.
        DATA(lv_d) = CONV d( <l>-quando(8) ).
        DATA(lv_t) = CONV t( <l>-quando+8(6) ).
        CONVERT DATE lv_d TIME lv_t INTO TIME STAMP lv_ts TIME ZONE lv_tz_sis.
        CONVERT TIME STAMP lv_ts TIME ZONE lv_tz_user INTO DATE lv_d TIME lv_t.
        <l>-quando = |{ lv_d }{ lv_t }|.
      ENDLOOP.
      " Convertida, a linha de outro dia sai: o dia e o do fuso do usuario
      DATA(lv_dia_c) = CONV string( iv_dia ).
      DELETE lt_l WHERE fonte = 'SAL' AND quando(8) <> lv_dia_c.
    ENDIF.
    SORT lt_l BY quando.

    " Um bloco = uma sessao de trabalho: o mesmo IP, sem pausa de mais de 15 minutos. Dentro dele, os canais
    " (Eclipse, SAP GUI, Fiori...) e as acoes somadas. O ruido tecnico so entra na conta.
    TYPES: BEGIN OF ty_canal, canal TYPE string, qtd TYPE i, END OF ty_canal.
    DATA ls_bloco  TYPE ty_atividade.
    DATA lt_verbos TYPE ty_t_verbo.
    DATA lt_canais TYPE STANDARD TABLE OF ty_canal WITH EMPTY KEY.
    DATA lv_ruido  TYPE i.
    DATA lv_ult    TYPE i VALUE -1.
    DATA lv_seq    TYPE i.
    DATA lv_ip     TYPE string.
    DATA lv_aberto TYPE abap_bool.

    LOOP AT lt_l INTO DATA(ls_l).
      classificar( EXPORTING iv_fonte = ls_l-fonte iv_o_que = ls_l-o_que
                   IMPORTING ev_canal = DATA(lv_canal) ev_verbo = DATA(lv_verbo)
                             ev_objeto = DATA(lv_obj) ev_ruido = DATA(lv_eh_ruido) ).
      DATA(lv_seg) = segundos( ls_l-quando ).
      DATA(lv_hora) = |{ ls_l-quando+8(2) }:{ ls_l-quando+10(2) }:{ ls_l-quando+12(2) }|.
      DATA(lv_ip_l) = CONV string( ls_l-ip ).
      " A linha sem IP (o log de auditoria as vezes) fica na sessao aberta
      " So a pausa corta a sessao: o "IP" do dossie e ora o computador, ora o nome do terminal, ora o servidor
      IF lv_aberto = abap_false OR lv_seg - lv_ult > 900.
        IF lv_aberto = abap_true.
          SORT lt_canais BY qtd DESCENDING.
          DELETE lt_canais FROM 4.
          ls_bloco-canal  = concat_lines_of( table = VALUE string_table( FOR c IN lt_canais ( c-canal ) ) sep = ` + ` ).
          ls_bloco-resumo = resumir( it_verbos = lt_verbos iv_ruido = lv_ruido ).
          ls_bloco-ip     = lv_ip.
          APPEND ls_bloco TO rt.
        ENDIF.
        lv_seq = lv_seq + 1.
        CLEAR: ls_bloco, lt_verbos, lt_canais, lv_ruido, lv_ip.
        ls_bloco-seq = lv_seq.
        ls_bloco-de  = lv_hora.
        lv_aberto = abap_true.
      ENDIF.
      IF lv_ip_l IS NOT INITIAL AND lv_ip NS lv_ip_l AND strlen( lv_ip ) < 40.
        lv_ip = COND #( WHEN lv_ip IS INITIAL THEN lv_ip_l ELSE |{ lv_ip }, { lv_ip_l }| ).
      ENDIF.
      ls_bloco-ate   = lv_hora.
      ls_bloco-vezes = ls_bloco-vezes + 1.
      lv_ult = lv_seg.
      IF lv_eh_ruido = abap_true.
        lv_ruido = lv_ruido + 1.
        CONTINUE.
      ENDIF.
      READ TABLE lt_canais ASSIGNING FIELD-SYMBOL(<c>) WITH KEY canal = lv_canal.
      IF sy-subrc <> 0.
        APPEND VALUE #( canal = lv_canal ) TO lt_canais ASSIGNING <c>.
      ENDIF.
      <c>-qtd = <c>-qtd + 1.
      READ TABLE lt_verbos ASSIGNING FIELD-SYMBOL(<v>) WITH KEY verbo = lv_verbo.
      IF sy-subrc <> 0.
        APPEND VALUE #( verbo = lv_verbo ) TO lt_verbos ASSIGNING <v>.
      ENDIF.
      <v>-qtd = <v>-qtd + 1.
      IF lv_obj IS NOT INITIAL AND NOT line_exists( <v>-objetos[ table_line = lv_obj ] ).
        APPEND lv_obj TO <v>-objetos.
      ENDIF.
    ENDLOOP.
    IF lv_aberto = abap_true.
      SORT lt_canais BY qtd DESCENDING.
      DELETE lt_canais FROM 4.
      ls_bloco-canal  = concat_lines_of( table = VALUE string_table( FOR c IN lt_canais ( c-canal ) ) sep = ` + ` ).
      ls_bloco-resumo = resumir( it_verbos = lt_verbos iv_ruido = lv_ruido ).
      ls_bloco-ip     = lv_ip.
      APPEND ls_bloco TO rt.
    ENDIF.
    " A sessao so de ruido (nada que conte a historia) nao vira bloco
    DELETE rt WHERE canal IS INITIAL.
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<b>).
      <b>-seq = sy-tabix.
    ENDLOOP.
  ENDMETHOD.

  METHOD classificar.
    CLEAR: ev_canal, ev_verbo, ev_objeto, ev_ruido.
    DATA(lv) = condense( CONV string( iv_o_que ) ).
    SPLIT lv AT space INTO TABLE DATA(lt_t).
    DELETE lt_t WHERE table_line IS INITIAL.
    CASE iv_fonte.
      WHEN 'HTTP'.
        DATA(lv_p) = to_lower( lv ).
        IF lv_p CS '/sap/bc/adt/'.
          ev_canal = `Eclipse (ADT)`.
          ev_verbo = COND #(
            WHEN lv_p CS '/datapreview' THEN `consultou dados pelo SQL do Eclipse`
            WHEN lv_p CS '/activation' THEN `ativou código`
            WHEN lv_p CS '/abapunit' THEN `rodou teste`
            WHEN lv_p CS '/cts/' THEN `mexeu em ordem de transporte`
            WHEN lv_p CS '/oo/' OR lv_p CS '/programs/' OR lv_p CS '/functions/' OR lv_p CS '/ddic/' THEN `leu ou editou código`
            WHEN lv_p CS '/repository/' THEN `procurou objetos`
            ELSE `` ).
          IF ev_verbo IS INITIAL.
            " discovery, core, apireleases, system, sessao: o proprio Eclipse conversando com o SAP
            ev_ruido = abap_true.
            RETURN.
          ENDIF.
          " O objeto: o nome logo depois do tipo (classes/ZCL_X, programs/ZPROG)
          FIND PCRE '/(classes|interfaces|programs|groups|includes|ddl/sources|tables)/([^/?]+)' IN lv_p SUBMATCHES DATA(lv_tipo) DATA(lv_nome).
          IF sy-subrc = 0.
            ev_objeto = to_upper( lv_nome ).
          ENDIF.
        ELSEIF lv_p CS '/sap/bc/soap/rfc'.
          ev_canal = `RFC`.
          ev_verbo = `chamou função remota por SOAP`.
        ELSEIF lv_p CS '/sap/bc/cts_abapvcs' OR lv_p CS '/sap/bc/abapgit'.
          ev_canal = `Eclipse (ADT)`.
          ev_verbo = `usou o abapGit ou gCTS`.
        ELSEIF lv_p CS 'abap_repository_srv'.
          ev_canal = `Fiori e OData`.
          ev_verbo = `publicou ou leu app Fiori no repositório`.
        ELSEIF lv_p CS 'page_builder'.
          ev_canal = `Fiori e OData`.
          ev_verbo = `mexeu na configuração do launchpad`.
        ELSEIF lv_p CS '/iwngw/notification' OR lv_p CS 'esh_search' OR lv_p CS '/ui2/interop' OR lv_p CS '/sap/bc/ui2/' OR lv_p CS '/sap/public/'.
          " O proprio launchpad: notificacoes, busca, perfil
          ev_ruido = abap_true.
          RETURN.
        ELSEIF lv_p CS '/sap/opu/odata'.
          ev_canal = `Fiori e OData`.
          ev_verbo = `usou serviço OData`.
          SPLIT lv_p AT '/' INTO TABLE DATA(lt_p).
          DELETE lt_p WHERE table_line IS INITIAL.
          " /sap/opu/odata/sap/X ou /sap/opu/odata4/sap/x/srvd/...: o 5o pedaco e o servico
          IF lines( lt_p ) >= 5.
            ev_objeto = to_upper( lt_p[ 5 ] ).
            IF lt_p[ 3 ] = 'odata4' AND lines( lt_p ) >= 4.
              ev_objeto = to_upper( lt_p[ 4 ] ).
            ENDIF.
          ENDIF.
        ELSEIF lv_p CS '/sap/bc/ui5_ui5' OR lv_p CS '/sap/bc/ui2'.
          ev_canal = `Fiori e OData`.
          ev_verbo = `abriu o launchpad ou um app`.
        ELSEIF lv_p CS '/sap/bc/gui/'.
          ev_canal = `SAP GUI no navegador`.
          ev_verbo = `usou o SAP GUI pelo navegador`.
        ELSEIF lv_p CS '/sap/bc/zaig/mcp'.
          ev_canal = `Porta MCP (IA cadastrada)`.
          ev_verbo = `chamou a porta MCP`.
        ELSE.
          ev_canal = `HTTP`.
          ev_verbo = `chamou endereço HTTP`.
          ev_objeto = substring( val = lv_p len = nmin( val1 = 40 val2 = strlen( lv_p ) ) ).
        ENDIF.
      WHEN 'STAT'.
        " passo PROGRAMA TRANSACAO tipo NN gui G
        DATA(lv_prog) = COND string( WHEN lines( lt_t ) >= 2 THEN lt_t[ 2 ] ).
        IF lv_prog = 'SAPMHTTP' OR lv_prog = 'RFC'.
          ev_ruido = abap_true.
          RETURN.
        ENDIF.
        DATA(lv_gui) = COND string( WHEN lines( lt_t ) >= 1 THEN lt_t[ lines( lt_t ) ] ).
        DATA(lv_tcode) = COND string( WHEN lines( lt_t ) >= 3 AND lt_t[ 3 ] <> 'tipo' THEN lt_t[ 3 ] ).
        IF lv_gui = '1'.
          ev_canal = `SAP GUI`.
          ev_verbo = `abriu a transação`.
          ev_objeto = COND #( WHEN lv_tcode IS NOT INITIAL THEN lv_tcode ELSE lv_prog ).
        ELSE.
          ev_canal = `Processo em fundo`.
          ev_verbo = `rodou o programa`.
          ev_objeto = lv_prog.
        ENDIF.
      WHEN 'SAL'.
        DATA(lv_ev) = COND string( WHEN lines( lt_t ) >= 1 THEN lt_t[ 1 ] ).
        ev_canal = `Log de auditoria`.
        CASE lv_ev.
          WHEN 'DU9'.
            ev_verbo = `leu tabela`.
            " DU9 [S000] PROGRAMA TABELA 03: a tabela e o penultimo pedaco
            IF lines( lt_t ) >= 2.
              ev_objeto = lt_t[ lines( lt_t ) - 1 ].
            ENDIF.
          WHEN 'AU1' OR 'AUM' OR 'AUC'.
            ev_verbo = `entrou no SAP (logon)`.
          WHEN 'AU2' OR 'AU4' OR 'AUN'.
            ev_verbo = `errou o logon`.
          WHEN 'AU3'.
            ev_verbo = `abriu transação`.
          WHEN 'CUI'.
            ev_verbo = `chamou serviço`.
            IF lines( lt_t ) >= 2.
              ev_objeto = lt_t[ lines( lt_t ) ].
            ENDIF.
          WHEN 'BU4' OR 'FU9'.
            " Evento tecnico do proprio SAP (geracao de codigo, upload interno): conta, nao conta a historia
            ev_ruido = abap_true.
            RETURN.
          WHEN OTHERS.
            ev_verbo = |evento { lv_ev } do log|.
        ENDCASE.
      WHEN 'RFC'.
        DATA(lv_func) = COND string( WHEN lines( lt_t ) >= 2 THEN lt_t[ 2 ] ELSE lv ).
        IF lv_func CP 'ARFC_*' OR lv_func = 'RFC_PING' OR lv_func CP '_SATC_*'.
          ev_ruido = abap_true.
          RETURN.
        ENDIF.
        ev_canal = `RFC`.
        ev_verbo = COND #( WHEN lv_func CP '*READ_TABLE*' THEN `leu tabela por RFC` ELSE `chamou função` ).
        ev_objeto = lv_func.
      WHEN OTHERS.
        ev_canal = CONV #( iv_fonte ).
        ev_verbo = substring( val = lv len = nmin( val1 = 60 val2 = strlen( lv ) ) ).
    ENDCASE.
  ENDMETHOD.

  METHOD resumir.
    DATA(lt_v) = it_verbos.
    SORT lt_v BY qtd DESCENDING.
    DATA lt_partes TYPE string_table.
    LOOP AT lt_v INTO DATA(ls_v) TO 4.
      DATA(lt_tres) = ls_v-objetos.
      DELETE lt_tres FROM 4.
      DATA(lv_obj) = COND string( WHEN lt_tres IS NOT INITIAL THEN
        |: { concat_lines_of( table = lt_tres sep = `, ` ) }| &&
        COND string( WHEN lines( ls_v-objetos ) > 3 THEN | e mais { lines( ls_v-objetos ) - 3 }| ) ).
      APPEND |{ ls_v-verbo } ({ ls_v-qtd }){ lv_obj }| TO lt_partes.
    ENDLOOP.
    IF lines( lt_v ) > 4.
      APPEND |mais { lines( lt_v ) - 4 } tipo(s) de ação| TO lt_partes.
    ENDIF.
    rv = concat_lines_of( table = lt_partes sep = `; ` ).
    IF iv_ruido > 0.
      rv = rv && | · { iv_ruido } registro(s) técnico(s)|.
    ENDIF.
  ENDMETHOD.

  METHOD segundos.
    " AAAAMMDDhhmmss -> segundos do dia
    IF strlen( iv_quando ) < 14.
      RETURN.
    ENDIF.
    rv = CONV i( iv_quando+8(2) ) * 3600 + CONV i( iv_quando+10(2) ) * 60 + CONV i( iv_quando+12(2) ).
  ENDMETHOD.
ENDCLASS.


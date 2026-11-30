CLASS zcl_aig_mon_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (Monitor MCP 3.0): o servico SICF /sap/bc/zaig/monitor (handler ZCL_AIG_MON_HTTP),
* o indice UI5 do app ZAIG_MONITOR e os caches do launchpad. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_ordem  TYPE trkorr VALUE 'S4HK914348'.
    CONSTANTS c_pacote TYPE devclass VALUE 'ZAIG'.
ENDCLASS.

CLASS zcl_aig_mon_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_guid  TYPE icfnodguid.
    DATA lv_nome  TYPE icfname.
    DATA lv_ativo TYPE char1.
    DATA lv_resto TYPE string.
    DATA ls_docu  TYPE icfdocu.
    DATA lt_hand  TYPE icfhndlist.
    DATA lv_ordem TYPE trkorr.

    " 1. O no /sap/bc/zaig/monitor
    cl_icf_tree=>if_icf_tree~service_from_url(
      EXPORTING url = `/sap/bc/zaig/monitor` hostnumber = 0 authority_check = space
      IMPORTING icfnodguid = lv_guid icf_name = lv_nome
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      out->write( |SICF: nao achei /sap/bc/zaig (rc { sy-subrc })| ).
      RETURN.
    ENDIF.
    lv_nome = to_upper( lv_nome ).
    IF lv_nome = 'ZAIG'.
      ls_docu-icf_docu = 'Monitor MCP: o que acontece'.
      APPEND 'ZCL_AIG_MON_HTTP' TO lt_hand.
      lv_ordem = c_ordem.
      cl_icf_tree=>if_icf_tree~insert_node(
        EXPORTING icf_name = 'MONITOR' icfparguid = lv_guid icfdocu = ls_docu doculang = sy-langu
                  icfhandlst = lt_hand icfactive = 'X' package = c_pacote application = space i_dark_transport = abap_true
        IMPORTING icfnodguid = lv_guid
        CHANGING  transport = lv_ordem
        EXCEPTIONS OTHERS = 1 ).
      out->write( |SICF: criar MONITOR rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
    ELSEIF lv_nome = 'MONITOR'.
      out->write( `SICF: /sap/bc/zaig/monitor ja existe` ).
    ELSE.
      out->write( |SICF: no inesperado { lv_nome }| ).
    ENDIF.
    cl_icf_tree=>if_icf_tree~check_service_active(
      EXPORTING url = `/sap/bc/zaig/monitor` hostnr = 0
      IMPORTING active = lv_ativo urlsuffix = lv_resto
      EXCEPTIONS OTHERS = 1 ).
    out->write( |SICF: ativo = "{ lv_ativo }"| ).

    " 2. O indice UI5 do app e os caches do launchpad
    " A lista do relatorio vai para a memoria: sem isso, a saida de tela quebra a chamada (DYNPRO_SEND_IN_BACKGROUND)
    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_MONITOR'
           EXPORTING LIST TO MEMORY AND RETURN.
    CALL FUNCTION 'LIST_FREE_MEMORY'.
    out->write( `Indice UI5 do ZAIG_MONITOR recalculado.` ).
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).

    " 3. O job ZAIG_MON_AQUECER, de hora em hora (as atividades dos casos ja calculadas)
    DATA lv_num TYPE tbtcjob-jobcount.
    SELECT COUNT(*) FROM tbtco WHERE jobname = 'ZAIG_MON_AQUECER' AND status IN ('S','R') INTO @DATA(lv_tem).
    IF lv_tem > 0.
      out->write( `ZAIG_MON_AQUECER: ja agendado` ).
    ELSE.
      CALL FUNCTION 'JOB_OPEN' EXPORTING jobname = 'ZAIG_MON_AQUECER' IMPORTING jobcount = lv_num EXCEPTIONS OTHERS = 1.
      IF sy-subrc = 0.
        SUBMIT zaig_mon_aquecer WITH p_max = 60 VIA JOB 'ZAIG_MON_AQUECER' NUMBER lv_num AND RETURN.
        DATA(lv_dt) = sy-datum.
        DATA(lv_hr) = CONV t( sy-uzeit + 120 ).
        CALL FUNCTION 'JOB_CLOSE'
          EXPORTING jobcount = lv_num jobname = 'ZAIG_MON_AQUECER' sdlstrtdt = lv_dt sdlstrttm = lv_hr prdhours = 1
          EXCEPTIONS OTHERS = 1.
        out->write( |ZAIG_MON_AQUECER { lv_num }: agendado (rc { sy-subrc })| ).
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

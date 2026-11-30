CLASS zcl_aig_inv_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (A013, Investigacao): o servico SICF /sap/bc/zaig/investigacao (handler ZCL_AIG_INV_HTTP),
* o indice UI5 do app ZAIG_INVEST e os caches do launchpad. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CONSTANTS c_ordem  TYPE trkorr VALUE 'S4HK914348'.
    CONSTANTS c_pacote TYPE devclass VALUE 'ZAIG'.
ENDCLASS.

CLASS zcl_aig_inv_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_guid  TYPE icfnodguid.
    DATA lv_nome  TYPE icfname.
    DATA lv_ativo TYPE char1.
    DATA lv_resto TYPE string.
    DATA ls_docu  TYPE icfdocu.
    DATA lt_hand  TYPE icfhndlist.
    DATA lv_ordem TYPE trkorr.

    " 1. O no /sap/bc/zaig/investigacao
    cl_icf_tree=>if_icf_tree~service_from_url(
      EXPORTING url = `/sap/bc/zaig/investigacao` hostnumber = 0 authority_check = space
      IMPORTING icfnodguid = lv_guid icf_name = lv_nome
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      out->write( |SICF: nao achei /sap/bc/zaig (rc { sy-subrc })| ).
      RETURN.
    ENDIF.
    lv_nome = to_upper( lv_nome ).
    IF lv_nome = 'ZAIG'.
      ls_docu-icf_docu = 'Investigacao: o que a IA faz'.
      APPEND 'ZCL_AIG_INV_HTTP' TO lt_hand.
      lv_ordem = c_ordem.
      cl_icf_tree=>if_icf_tree~insert_node(
        EXPORTING icf_name = 'INVESTIGACAO' icfparguid = lv_guid icfdocu = ls_docu doculang = sy-langu
                  icfhandlst = lt_hand icfactive = 'X' package = c_pacote application = space i_dark_transport = abap_true
        IMPORTING icfnodguid = lv_guid
        CHANGING  transport = lv_ordem
        EXCEPTIONS OTHERS = 1 ).
      out->write( |SICF: criar INVESTIGACAO rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
    ELSEIF lv_nome = 'INVESTIGACAO'.
      out->write( `SICF: /sap/bc/zaig/investigacao ja existe` ).
    ELSE.
      out->write( |SICF: no inesperado { lv_nome }| ).
    ENDIF.
    cl_icf_tree=>if_icf_tree~check_service_active(
      EXPORTING url = `/sap/bc/zaig/investigacao` hostnr = 0
      IMPORTING active = lv_ativo urlsuffix = lv_resto
      EXCEPTIONS OTHERS = 1 ).
    out->write( |SICF: ativo = "{ lv_ativo }"| ).

    " 2. O indice UI5 do app e os caches do launchpad
    " A lista do relatorio vai para a memoria: sem isso, a saida de tela quebra a chamada (DYNPRO_SEND_IN_BACKGROUND)
    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_INVEST'
           EXPORTING LIST TO MEMORY AND RETURN.
    CALL FUNCTION 'LIST_FREE_MEMORY'.
    out->write( `Indice UI5 do ZAIG_INVEST recalculado.` ).
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
  ENDMETHOD.
ENDCLASS.

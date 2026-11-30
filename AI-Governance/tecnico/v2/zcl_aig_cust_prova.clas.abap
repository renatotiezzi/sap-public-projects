CLASS zcl_aig_cust_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (P2): a prova do modo LIVRE pelo serviço de verdade (/sap/bc/zaig/regras), no mandante
* sem gravação automática. Grava o efeito que a P02 já tem (nada muda) duas vezes: como a V2 (cabeçalho x-aig-v2), que
* tem de receber o aviso "Gravado só neste sistema, sem request", e como a V1 (sem o cabeçalho), que segue igual.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CLASS-METHODS chamar
      IMPORTING iv_metodo TYPE string iv_rota TYPE string iv_corpo TYPE string OPTIONAL iv_v2 TYPE abap_bool
                iv_servico TYPE string DEFAULT `regras`
      EXPORTING ev_codigo TYPE i ev_resposta TYPE string.
ENDCLASS.

CLASS zcl_aig_cust_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT SINGLE efeito FROM zaig_rg_est WHERE regra_id = 'P02' INTO @DATA(lv_ef).
    DATA(lv_corpo) = |\{"regra":"P02","efeito":"{ lv_ef }"\}|.
    out->write( |Modo do mandante { sy-mandt }: { zcl_aig_cust=>modo( ) }; o efeito da P02 hoje: { lv_ef }| ).
    chamar( EXPORTING iv_metodo = `GET` iv_rota = `v2/cust` iv_v2 = abap_true IMPORTING ev_codigo = DATA(lv_c0) ev_resposta = DATA(lv_r0) ).
    out->write( |GET v2/cust: HTTP { lv_c0 } { lv_r0 }| ).
    chamar( EXPORTING iv_metodo = `POST` iv_rota = `efeito` iv_corpo = lv_corpo iv_v2 = abap_true IMPORTING ev_codigo = DATA(lv_c1) ev_resposta = DATA(lv_r1) ).
    out->write( |V2, POST efeito: HTTP { lv_c1 } { substring( val = lv_r1 len = nmin( val1 = 300 val2 = strlen( lv_r1 ) ) ) }| ).
    out->write( |  o aviso veio: { COND string( WHEN lv_r1 CS `Gravado só neste sistema` THEN `OK` ELSE `FALHOU` ) }| ).
    chamar( EXPORTING iv_metodo = `POST` iv_rota = `efeito` iv_corpo = lv_corpo iv_v2 = abap_false IMPORTING ev_codigo = DATA(lv_c2) ev_resposta = DATA(lv_r2) ).
    out->write( |V1, POST efeito: HTTP { lv_c2 } { substring( val = lv_r2 len = nmin( val1 = 300 val2 = strlen( lv_r2 ) ) ) }| ).
    out->write( |  a V1 sem aviso: { COND string( WHEN lv_r2 CS `"aviso"` THEN `FALHOU` ELSE `OK` ) }| ).
    SELECT SINGLE efeito FROM zaig_rg_est WHERE regra_id = 'P02' INTO @DATA(lv_ef2).
    out->write( |O efeito da P02 depois: { lv_ef2 } { COND string( WHEN lv_ef2 = lv_ef THEN `(igual, nada mudou)` ELSE `(MUDOU)` ) }| ).
    " O servico da IA & Agentes (/sap/bc/zaig/guardrails): a configuracao do bloqueio, com os valores de hoje
    SELECT SINGLE modo_bloqueio, simulacao FROM zaig_config INTO @DATA(ls_cf).
    DATA(lv_cf) = |\{"modoBloqueio":"{ ls_cf-modo_bloqueio }","simulacao":{ COND string( WHEN ls_cf-simulacao = abap_true THEN `true` ELSE `false` ) }\}|.
    chamar( EXPORTING iv_metodo = `POST` iv_rota = `config` iv_corpo = lv_cf iv_v2 = abap_true iv_servico = `guardrails`
            IMPORTING ev_codigo = DATA(lv_c3) ev_resposta = DATA(lv_r3) ).
    out->write( |V2, POST guardrails/config: HTTP { lv_c3 } { substring( val = lv_r3 len = nmin( val1 = 300 val2 = strlen( lv_r3 ) ) ) }| ).
    out->write( |  o aviso veio: { COND string( WHEN lv_r3 CS `Gravado só neste sistema` THEN `OK` ELSE `FALHOU` ) }| ).
    SELECT SINGLE modo_bloqueio, simulacao FROM zaig_config INTO @DATA(ls_cf2).
    out->write( |A configuracao depois: { ls_cf2-modo_bloqueio }/{ ls_cf2-simulacao } { COND string( WHEN ls_cf2 = ls_cf THEN `(igual)` ELSE `(MUDOU)` ) }| ).
  ENDMETHOD.

  METHOD chamar.
    cl_http_client=>create_internal( IMPORTING client = DATA(lo) EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      ev_resposta = `sem cliente HTTP`.
      RETURN.
    ENDIF.
    cl_http_utility=>set_request_uri( request = lo->request uri = |/sap/bc/zaig/{ iv_servico }/{ iv_rota }| ).
    lo->request->set_method( iv_metodo ).
    lo->request->set_header_field( name = 'Accept' value = 'application/json' ).
    lo->request->set_header_field( name = 'x-requested-with' value = 'XMLHttpRequest' ).
    IF iv_v2 = abap_true.
      lo->request->set_header_field( name = 'x-aig-v2' value = 'X' ).
    ENDIF.
    IF iv_corpo IS NOT INITIAL.
      lo->request->set_header_field( name = 'Content-Type' value = 'application/json' ).
      lo->request->set_cdata( iv_corpo ).
    ENDIF.
    lo->send( EXCEPTIONS OTHERS = 1 ).
    lo->receive( EXCEPTIONS OTHERS = 1 ).
    lo->response->get_status( IMPORTING code = ev_codigo ).
    ev_resposta = lo->response->get_cdata( ).
    lo->close( ).
  ENDMETHOD.
ENDCLASS.

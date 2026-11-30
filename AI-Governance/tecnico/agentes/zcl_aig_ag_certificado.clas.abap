CLASS zcl_aig_ag_certificado DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: poe a raiz GTS Root R4 (Google Trust Services) no PSE
* SSL client Anonimo (STRUST), para o S/4 confiar em api.anthropic.com. Autorizado pelo Renato em 24/11/2026.
* SHA-256 do certificado: 34:9D:FA:40:58:C5:E2:63:12:3B:39:8A:E7:95:57:3C:4E:13:13:C8:3F:E6:8F:93:55:6C:D5:E8:03:1B:3C:7D
* (o publicado pelo Google em pki.goog). Roda de novo sem duplicar: se ja esta la, nao mexe.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_ag_certificado IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_b64) =
      `MIICCTCCAY6gAwIBAgINAgPlwGjvYxqccpBQUjAKBggqhkjOPQQDAzBHMQswCQYDVQQGEwJVUzEiMCAGA1UEChMZR29vZ2xlIFRy` &&
      `dXN0IFNlcnZpY2VzIExMQzEUMBIGA1UEAxMLR1RTIFJvb3QgUjQwHhcNMTYwNjIyMDAwMDAwWhcNMzYwNjIyMDAwMDAwWjBHMQsw` &&
      `CQYDVQQGEwJVUzEiMCAGA1UEChMZR29vZ2xlIFRydXN0IFNlcnZpY2VzIExMQzEUMBIGA1UEAxMLR1RTIFJvb3QgUjQwdjAQBgcq` &&
      `hkjOPQIBBgUrgQQAIgNiAATzdHOnaItgrkO4NcWBMHtLSZ37wWHO5t5GvWvVYRg1rkDdc/eJkTBa6zzuhXyiQHY7qca4R9gq55KR` &&
      `anPpsXI5nymfopjTX15YhmUPoYRlBtHci8nHc8iMai/lxKvRHYqjQjBAMA4GA1UdDwEB/wQEAwIBhjAPBgNVHRMBAf8EBTADAQH/` &&
      `MB0GA1UdDgQWBBSATNbrdP9JNqPV2Py1PsVq8JQdjDAKBggqhkjOPQQDAwNpADBmAjEA6ED/g94D9J+uHXqnLrmvT/aDHQ4thQEd` &&
      `0dlq7A/Cr8deVl5c1RxYIigL9zC2L7F8AjEA8GE8p/SgguMh1YQdc4acLa/KNJvxn7kjNuK8YAOdgLOaVsjh4rsUecrNIdSUtUlD`.
    DATA(lv_cert) = cl_http_utility=>decode_x_base64( lv_b64 ).
    DATA(lv_hash) = VALUE string( ).
    TRY.
        cl_abap_message_digest=>calculate_hash_for_raw( EXPORTING if_algorithm = 'SHA256' if_data = lv_cert
                                                        IMPORTING ef_hashstring = lv_hash ).
      CATCH cx_abap_message_digest.
        out->write( 'Nao calculou o hash do certificado.' ).
        RETURN.
    ENDTRY.
    IF to_upper( lv_hash ) <> '349DFA4058C5E263123B398AE795573C4E1313C83FE68F93556CD5E8031B3C7D'.
      out->write( |O certificado nao e o esperado (SHA-256 { lv_hash }). Nada foi importado.| ).
      RETURN.
    ENDIF.
    TRY.
        DATA(lo_pse) = NEW cl_abap_pse( iv_context = 'SSLC' iv_application = 'ANONYM' ).
        lo_pse->get_trusted_certificates( IMPORTING et_certificate_list = DATA(lt_certs) ).
        IF line_exists( lt_certs[ table_line = lv_cert ] ).
          out->write( |O GTS Root R4 ja esta no SSL client Anonimo ({ lines( lt_certs ) } certificados). Nada mudou.| ).
          RETURN.
        ENDIF.
        lo_pse->add_trusted_certificate( lv_cert ).
        lo_pse->save( iv_context = 'SSLC' iv_application = 'ANONYM' ).
        out->write( |GTS Root R4 importado no SSL client Anonimo (eram { lines( lt_certs ) } certificados) e distribuido.| ).
      CATCH cx_abap_pse INTO DATA(lx).
        out->write( |Falhou: { lx->get_text( ) }| ).
        RETURN.
    ENDTRY.
    CALL FUNCTION 'ICM_SSL_PSE_CHANGED'
      EXCEPTIONS OTHERS = 1.
    out->write( COND #( WHEN sy-subrc = 0 THEN 'O ICM recarregou os PSEs.' ELSE |O ICM nao confirmou a recarga (subrc { sy-subrc }).| ) ).
  ENDMETHOD.
ENDCLASS.

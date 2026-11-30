CLASS zcl_aig_licenca DEFINITION PUBLIC FINAL CREATE PUBLIC.
* A licenca do Raio-X (18/11/2026). A chave e um texto assinado pelo fornecedor do produto (PKCS#7, RSA 3072):
*   AIG-GOV|v1|  (ou o formato antigo RIEVO-RAIOX|v1|, das chaves ja emitidas)|cliente=<nome>|instalacao=<numero>|sid=<SID>|validade=<AAAAMMDD>|marca=<marca>
* A assinatura e conferida pelo SSF do proprio SAP contra um PSE de conferencia montado so com o
* certificado publico do fornecedor (arquivo temporario, apagado em seguida): nao muda a STRUST do cliente.
* A chave so vale neste numero de instalacao e neste SID, dentro da validade, e com a marca desta entrega.
* Sem licenca valida, a coleta e o relatorio nao rodam. A licenca nao protege a leitura do codigo:
* veja docs/RAIOX_PRODUTO_NO_SAP.md.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    "! A marca desta entrega: cada cliente recebe a sua, e a chave dele traz a mesma (esta e a do S/4 de teste)
    CONSTANTS c_marca TYPE string VALUE `RIEVO-LAB-0001`.
    CONSTANTS c_id    TYPE char10 VALUE 'ATUAL'.
    "! Por quantos dias vale o resultado guardado para quem nao consegue rodar o SSF
    CONSTANTS c_dias_conf TYPE i VALUE 7.
    TYPES: BEGIN OF ty_estado,
             valida     TYPE abap_bool,
             motivo     TYPE string,
             cliente    TYPE string,
             instalacao TYPE string,
             sid        TYPE string,
             validade   TYPE d,
             marca      TYPE string,
           END OF ty_estado.
    "! A licenca instalada neste mandante, conferida (uma vez por sessao)
    CLASS-METHODS conferir
      RETURNING VALUE(rs_estado) TYPE ty_estado.
    "! Confere uma chave (base64), sem gravar
    CLASS-METHODS conferir_chave
      IMPORTING iv_chave         TYPE string
      RETURNING VALUE(rs_estado) TYPE ty_estado.
    "! Confere e, se valida, grava a chave como a licenca deste mandante
    CLASS-METHODS instalar
      IMPORTING iv_chave         TYPE string
      RETURNING VALUE(rs_estado) TYPE ty_estado.
  PRIVATE SECTION.
    CLASS-DATA gs_cache TYPE ty_estado.
    CLASS-DATA gv_lida  TYPE abap_bool.
    "! A ultima conferencia falhou no ambiente (PSE ou arquivo), nao na chave
    CLASS-DATA gv_falha_ambiente TYPE abap_bool.
    CLASS-METHODS certificado
      RETURNING VALUE(rv_cert64) TYPE string.
    CLASS-METHODS verificar_assinatura
      IMPORTING iv_bin      TYPE xstring
      EXPORTING ev_ok       TYPE abap_bool
                ev_conteudo TYPE string
                ev_motivo   TYPE string.
ENDCLASS.

CLASS zcl_aig_licenca IMPLEMENTATION.
  METHOD certificado.
    " O certificado publico do fornecedor (hoje O=RIEVO, a trocar quando a empresa dona do produto for definida; SHA-256 72:ED:E4:04:...:8C:E7)
    rv_cert64 = rv_cert64 && 'MIIEPzCCAqegAwIBAgIUVN4EI1bNdzCTT/BDwAPPquqlMF8wDQYJKoZIhvcNAQELBQAwLzEOMAwGA1UECgwFUklFVk8xHTAbBgNVBAMMFFJJRVZPIFJhaW8tWCBMaWNlbmNhMB4XDTI2MTExODExMjEyMVoXDTM2MTExNTExMjEyMVowLzEOMAwGA1UECgwFUklFVk8x'.
    rv_cert64 = rv_cert64 && 'HTAbBgNVBAMMFFJJRVZPIFJhaW8tWCBMaWNlbmNhMIIBojANBgkqhkiG9w0BAQEFAAOCAY8AMIIBigKCAYEApdRMLiX7zTgsUSdsD/qNo9AlZQzZCuaBSQ5GQnKJq3exJhNAW7pEjPxMHI/ys/R+Vs9yRcDmR+CnF05OVNV1uziIQV1AuJEAaiHe0me9l2L/b0gycd2m'.
    rv_cert64 = rv_cert64 && 'f1Utkl5LMUXCu3lnn0jqgtUTtr3PF+CqqbYMYUpPehbJhvvQGclbmMZGFP0QQ9wZ+9xLxmKjbBi+bFDmXyYLo46ecDORWiYz4llIprtKXMUNFio82fo2ZDErxX4n3BU2SBiaZUVULOWI3gplsKDDCD3+AgPEkvSvjcvfvXSRVthnUDT8imnIXcYQSZfIppzdy9CrxJxz'.
    rv_cert64 = rv_cert64 && '6aO8jVyL61XFsJCtMLiMZTktOkD8KKaAoJVEBgdzcUca/Het7pqsV79BANEZdEvsjyvkzTlk0SxhQ6t3Vk7dRoOn6klvvKa6w043p7JKzqid8xcIdYM2yLbRLNNRdmaxf0jPSjv0kz6lq3/7di5prqScwrpNRNYTw4qNbo3Am7Lc0NVxKcsb7FlC8ECsmrp7Zn5jAgMB'.
    rv_cert64 = rv_cert64 && 'AAGjUzBRMB0GA1UdDgQWBBTM4P5v7ynmKcJ2L+rX15xBPrSvKjAfBgNVHSMEGDAWgBTM4P5v7ynmKcJ2L+rX15xBPrSvKjAPBgNVHRMBAf8EBTADAQH/MA0GCSqGSIb3DQEBCwUAA4IBgQBFMz0IzoKW8btaH+HXludJSuPSkQmarAnRV8eN/U6aVsd7Oads/NdmRlSf'.
    rv_cert64 = rv_cert64 && 'SddlJMq2gq2VNOO2OEHd5unUehfLqT1xQ5OU/VvEsG27pA7jY0AA/Q2kjkrAfU6RgDbLMdZSG4At/veqBLYdBtOjXq7rLvID+rroBmUzU+m1EV6EIA1P/XPDNIlbLlixg5MBKx69/GfVXOeuyUHk1GyH8KI0XR8ETKhCPEWjvJ9mbVS7sPmLHZmBdKNSIH4YPBJiizVW'.
    rv_cert64 = rv_cert64 && 'u3K/mGaevfBuo0k7UlBKkjv1DY3+i2AbJ3mgGWDfTR5ZfGMmYz4pYvYhYDJv3qB5zkgwrDrdhMtlQQ0llKYZkCTDpHyuGMnb9DMsexJLqxkMWNsVlii36pc+h08AT46GIIMwVi9e296yhae5d2nCZXsNzxMUVhZvKRN0qWmbt2ty5zHTR42HaoBzKKcIluvEAYsDaQLl'.
    rv_cert64 = rv_cert64 && 'aqznOi1E6u2Fcateuj/pg2s62MGRIjr2IG25oTMFFt0ioS7xH5xAe08='.
  ENDMETHOD.

  METHOD conferir.
    " 24/11/2026: a conferencia pelo SSF grava um PSE temporario e pede autorizacao de arquivo (S_DATASET), que o
    " usuario tecnico de um agente de IA nao tem nem deve ter. Por isso o resultado de uma conferencia completa fica
    " gravado (conf_*), e quem nao consegue rodar o SSF usa esse resultado se ele tem ate c_dias_conf dias e a
    " validade da chave nao passou. Quem tem o SSF (o job do Raio-X, o administrador) renova o resultado.
    IF gv_lida = abap_true.
      rs_estado = gs_cache.
      RETURN.
    ENDIF.
    SELECT SINGLE * FROM zaig_licenca WHERE id = @c_id INTO @DATA(ls_lic).
    IF sy-subrc <> 0 OR ls_lic-chave IS INITIAL.
      rs_estado-motivo = `Nenhuma licenca instalada (programa ZAIG_LICENCA_JOB)`.
    ELSE.
      rs_estado = conferir_chave( ls_lic-chave ).
      DATA lv_agora TYPE timestampl.
      GET TIME STAMP FIELD lv_agora.
      IF rs_estado-valida = abap_true.
        " Renova o resultado guardado (no maximo uma vez por hora)
        IF ls_lic-conf_valida <> abap_true OR ls_lic-conf_validade <> rs_estado-validade
           OR cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = ls_lic-conf_em ) > 3600.
          UPDATE zaig_licenca SET conf_valida = @abap_true, conf_validade = @rs_estado-validade,
                                    conf_cliente = @rs_estado-cliente, conf_em = @lv_agora
            WHERE id = @c_id.
        ENDIF.
      ELSEIF gv_falha_ambiente = abap_true
         AND ls_lic-conf_valida = abap_true
         AND ls_lic-conf_validade >= sy-datum
         AND ls_lic-conf_em IS NOT INITIAL
         AND cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = ls_lic-conf_em ) <= c_dias_conf * 86400.
        rs_estado-valida   = abap_true.
        rs_estado-cliente  = ls_lic-conf_cliente.
        rs_estado-validade = ls_lic-conf_validade.
        rs_estado-sid      = sy-sysid.
        rs_estado-marca    = c_marca.
        rs_estado-motivo   = |Licenca valida para { rs_estado-cliente } ate { rs_estado-validade DATE = ISO } | &&
                             |(conferida pelo SSF em { ls_lic-conf_em TIMESTAMP = ISO } por um usuario com acesso)|.
      ENDIF.
    ENDIF.
    gs_cache = rs_estado.
    gv_lida = abap_true.
  ENDMETHOD.

  METHOD conferir_chave.
    DATA lv_bin TYPE xstring.
    DATA lv_ok TYPE abap_bool.
    DATA lv_conteudo TYPE string.
    DATA lv_motivo TYPE string.
    gv_falha_ambiente = abap_false.
    DATA(lv_chave) = iv_chave.
    CONDENSE lv_chave NO-GAPS.
    TRY.
        lv_bin = cl_http_utility=>decode_x_base64( lv_chave ).
      CATCH cx_root.
        rs_estado-motivo = `A chave nao e um texto base64 valido`.
        RETURN.
    ENDTRY.
    IF lv_bin IS INITIAL.
      rs_estado-motivo = `A chave esta vazia`.
      RETURN.
    ENDIF.
    verificar_assinatura( EXPORTING iv_bin = lv_bin IMPORTING ev_ok = lv_ok ev_conteudo = lv_conteudo ev_motivo = lv_motivo ).
    IF lv_ok = abap_false.
      rs_estado-motivo = lv_motivo.
      RETURN.
    ENDIF.
    SPLIT lv_conteudo AT '|' INTO TABLE DATA(lt_partes).
    IF lines( lt_partes ) < 3 OR ( lt_partes[ 1 ] <> `AIG-GOV` AND lt_partes[ 1 ] <> `RIEVO-RAIOX` ) OR lt_partes[ 2 ] <> `v1`.
      rs_estado-motivo = `A chave nao e uma licenca do Raio-X`.
      RETURN.
    ENDIF.
    LOOP AT lt_partes INTO DATA(lv_p) FROM 3.
      SPLIT lv_p AT '=' INTO DATA(lv_k) DATA(lv_v).
      CASE lv_k.
        WHEN `cliente`.    rs_estado-cliente = lv_v.
        WHEN `instalacao`. rs_estado-instalacao = lv_v.
        WHEN `sid`.        rs_estado-sid = lv_v.
        WHEN `validade`.   rs_estado-validade = lv_v.
        WHEN `marca`.      rs_estado-marca = lv_v.
      ENDCASE.
    ENDLOOP.
    DATA lv_inst TYPE char10.
    CALL FUNCTION 'SLIC_GET_LICENCE_NUMBER' IMPORTING license_number = lv_inst EXCEPTIONS OTHERS = 1.
    DATA(lv_inst_s) = condense( CONV string( lv_inst ) ).
    IF rs_estado-instalacao <> lv_inst_s.
      rs_estado-motivo = |A chave e da instalacao { rs_estado-instalacao }; este sistema e { lv_inst_s }|.
      RETURN.
    ENDIF.
    IF rs_estado-sid <> CONV string( sy-sysid ).
      rs_estado-motivo = |A chave e do sistema { rs_estado-sid }; este e { sy-sysid }|.
      RETURN.
    ENDIF.
    IF rs_estado-validade IS INITIAL OR rs_estado-validade < sy-datum.
      rs_estado-motivo = |A licenca venceu em { rs_estado-validade DATE = ISO }|.
      RETURN.
    ENDIF.
    IF rs_estado-marca <> c_marca.
      rs_estado-motivo = `A chave nao e desta entrega do Raio-X`.
      RETURN.
    ENDIF.
    rs_estado-valida = abap_true.
    rs_estado-motivo = |Licenca valida para { rs_estado-cliente } ate { rs_estado-validade DATE = ISO }|.
  ENDMETHOD.

  METHOD instalar.
    rs_estado = conferir_chave( iv_chave ).
    IF rs_estado-valida = abap_false.
      RETURN.
    ENDIF.
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.
    DATA(lv_chave) = iv_chave.
    CONDENSE lv_chave NO-GAPS.
    DATA ls_lic TYPE zaig_licenca.
    ls_lic-client = sy-mandt.
    ls_lic-id = c_id.
    ls_lic-chave = lv_chave.
    ls_lic-gravada_em = lv_ts.
    ls_lic-gravada_por = sy-uname.
    MODIFY zaig_licenca FROM @ls_lic.
    COMMIT WORK.
    gs_cache = rs_estado.
    gv_lida = abap_true.
  ENDMETHOD.

  METHOD verificar_assinatura.
    DATA lt_pse TYPE STANDARD TABLE OF ssfbin.
    DATA lt_in  TYPE STANDARD TABLE OF ssfbin.
    DATA lt_out TYPE STANDARD TABLE OF ssfbin.
    DATA lt_res TYPE STANDARD TABLE OF ssfinfo.
    DATA lv_pselen TYPE i.
    DATA lv_len TYPE i.
    DATA lv_outlen TYPE i.
    DATA lv_crc TYPE i.
    DATA lv_dir TYPE spfl_parameter_value.
    DATA lv_pab TYPE ssfparms-pab.
    DATA lv_cert TYPE xstring.
    ev_ok = abap_false.
    gv_falha_ambiente = abap_false.
    " 1) O PSE de conferencia, so com o certificado do fornecedor
    lv_cert = cl_http_utility=>decode_x_base64( certificado( ) ).
    CALL FUNCTION 'SSFC_CREATE_VERIFYPSE'
      EXPORTING
        rootcert  = lv_cert
      IMPORTING
        pselength = lv_pselen
      TABLES
        verifypse = lt_pse
      EXCEPTIONS
        OTHERS    = 1.
    IF sy-subrc <> 0 OR lv_pselen = 0.
      ev_motivo = |O SSF nao montou o PSE de conferencia ({ sy-subrc })|.
      gv_falha_ambiente = abap_true.
      RETURN.
    ENDIF.
    cl_spfl_profile_parameter=>get_value( EXPORTING name = 'DIR_TEMP' IMPORTING value = lv_dir ).
    DATA(lv_file) = |{ lv_dir }/aig_licenca_{ cl_system_uuid=>create_uuid_c32_static( ) }.pse|.
    TRY.
        OPEN DATASET lv_file FOR OUTPUT IN BINARY MODE.
        DATA(lv_resta) = lv_pselen.
        LOOP AT lt_pse INTO DATA(ls_pse).
          DATA(lv_parte) = nmin( val1 = 255 val2 = lv_resta ).
          IF lv_parte <= 0.
            EXIT.
          ENDIF.
          TRANSFER ls_pse-bindata(lv_parte) TO lv_file.
          lv_resta = lv_resta - lv_parte.
        ENDLOOP.
        CLOSE DATASET lv_file.
      CATCH cx_root INTO DATA(lx_arq).
        ev_motivo = |Nao foi possivel gravar o PSE temporario: { lx_arq->get_text( ) }|.
        gv_falha_ambiente = abap_true.
        RETURN.
    ENDTRY.
    lv_pab = lv_file.
    " 2) A conferencia da assinatura
    lv_len = xstrlen( iv_bin ).
    DATA(lv_pos) = 0.
    WHILE lv_pos < lv_len.
      DATA(lv_n) = nmin( val1 = 255 val2 = lv_len - lv_pos ).
      APPEND VALUE #( bindata = iv_bin+lv_pos(lv_n) ) TO lt_in.
      lv_pos = lv_pos + lv_n.
    ENDWHILE.
    CALL FUNCTION 'SSF_KRN_VERIFY'
      EXPORTING
        ssftoolkit         = 'SAPSECULIB'
        str_format         = 'PKCS7'
        b_inc_certs        = 'X'
        b_inenc            = ' '
        io_spec            = 'T'
        ostr_signed_data_l = lv_len
        str_pab            = lv_pab
        str_pab_password   = ''
      IMPORTING
        ostr_output_data_l = lv_outlen
        crc                = lv_crc
      TABLES
        ostr_signed_data   = lt_in
        ostr_output_data   = lt_out
        signer_result_list = lt_res
      EXCEPTIONS
        OTHERS             = 1.
    DATA(lv_rc) = sy-subrc.
    DELETE DATASET lv_file.
    " So vale com um assinante, a assinatura conferida (resultado 0) e o SSF sem erro
    DATA lv_res TYPE i.
    IF lt_res IS NOT INITIAL.
      lv_res = lt_res[ 1 ]-result.
    ELSE.
      lv_res = -1.
    ENDIF.
    IF lv_rc <> 0 OR lv_crc <> 0 OR lines( lt_res ) <> 1 OR lv_res <> 0.
      ev_motivo = |A assinatura da chave nao confere com o fornecedor (SSF { lv_rc }/{ lv_crc }/{ lv_res })|.
      RETURN.
    ENDIF.
    DATA lv_x TYPE xstring.
    DATA(lv_falta) = lv_outlen.
    LOOP AT lt_out INTO DATA(ls_out).
      DATA(lv_k) = nmin( val1 = 255 val2 = lv_falta ).
      IF lv_k <= 0.
        EXIT.
      ENDIF.
      CONCATENATE lv_x ls_out-bindata(lv_k) INTO lv_x IN BYTE MODE.
      lv_falta = lv_falta - lv_k.
    ENDLOOP.
    ev_conteudo = cl_abap_codepage=>convert_from( lv_x ).
    ev_ok = abap_true.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(ls) = conferir( ).
    out->write( |valida: { ls-valida }| ).
    out->write( |motivo: { ls-motivo }| ).
    out->write( |cliente: { ls-cliente } / instalacao: { ls-instalacao } / sid: { ls-sid } / marca: { ls-marca }| ).
  ENDMETHOD.
ENDCLASS.

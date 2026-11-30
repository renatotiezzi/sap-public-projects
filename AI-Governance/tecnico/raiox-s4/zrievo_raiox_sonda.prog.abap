REPORT zrievo_raiox_sonda.
* Sonda do Raio-X (diagnostico; e lixo no fim). Hoje: confere a ligacao dos sub-registros RFC
* da estatistica com o passo (registro principal) a que pertencem.

CLASS ltc_sonda DEFINITION FINAL FOR TESTING
  DURATION MEDIUM
  RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS ligacao_rfc FOR TESTING.
ENDCLASS.

CLASS ltc_sonda IMPLEMENTATION.
  METHOD ligacao_rfc.
    DATA lt_main TYPE swnc_t_mainrec.
    DATA lt_rfcs TYPE swnc_t_subrfcs.
    DATA lt_idx  TYPE swnc_t_statindex.
    DATA ls_m    TYPE swncmainrec.
    DATA ls_i    TYPE swncstatindex.
    DATA ls_r    TYPE swncsubrfcs.
    DATA lv      TYPE string.
    DATA lv_ts   TYPE timestamp.
    DATA lv_ts0  TYPE timestamp.
    DATA lv_d    TYPE d.
    DATA lv_t    TYPE t.
    DATA lv_d0   TYPE d.
    DATA lv_t0   TYPE t.
    DATA lv_rec  TYPE c LENGTH 14.
    DATA lv_k    TYPE i.
    DATA lv_j    TYPE i.
    DATA lv_dono TYPE i.
    DATA lv_b    TYPE i.
    DATA lv_e    TYPE i.

    GET TIME STAMP FIELD lv_ts.
    CONVERT TIME STAMP lv_ts TIME ZONE 'UTC' INTO DATE lv_d TIME lv_t.
    lv_ts0 = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = 21600 ).
    CONVERT TIME STAMP lv_ts0 TIME ZONE 'UTC' INTO DATE lv_d0 TIME lv_t0.
    lv_ts0 = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = 300 ).
    CONVERT TIME STAMP lv_ts0 TIME ZONE 'UTC' INTO DATE lv_d TIME lv_t.
    lv_rec = |{ lv_d }{ lv_t }|.
    CONVERT TIME STAMP lv_ts TIME ZONE 'UTC' INTO DATE lv_d TIME lv_t.

    CALL FUNCTION 'SWNC_STATREC_READ'
      EXPORTING
        read_timezone      = 'UTC'
        read_start_date    = lv_d0
        read_start_time    = lv_t0
        read_end_date      = lv_d
        read_end_time      = lv_t
      IMPORTING
        normal_records     = lt_main
        rfc_server_records = lt_rfcs
        subrecord_index    = lt_idx
      EXCEPTIONS
        OTHERS             = 1.
    lv = |main={ lines( lt_main ) } idx={ lines( lt_idx ) } rfcs={ lines( lt_rfcs ) } desde={ lv_rec }|.

    " A. Os passos RFC do RXTIEZZI nos ultimos 5 min e o que o indice liga a eles
    LOOP AT lt_main INTO ls_m WHERE account = 'RXTIEZZI' AND report = 'RFC'.
      lv_j = sy-tabix.
      IF |{ ls_m-startdate }{ ls_m-starttime }| < lv_rec.
        CONTINUE.
      ENDIF.
      READ TABLE lt_idx INTO ls_i INDEX lv_j.
      lv = |{ lv } ## A{ lv_j } { ls_m-starttime } term={ ls_m-terminalid } rfccnt={ ls_m-rfccnt } idx.rec={ ls_i-recordno } m.rec={ ls_m-recno } serv={ ls_i-rfc_serv_b }-{ ls_i-rfc_serv_e } servd={ ls_i-rfc_servdb }-{ ls_i-rfc_servde }|.
      lv_b = ls_i-rfc_serv_b.
      lv_e = ls_i-rfc_serv_e.
      IF lv_b > 0 AND lv_e >= lv_b.
        LOOP AT lt_rfcs INTO ls_r FROM lv_b TO lv_e.
          lv = |{ lv } [{ ls_r-function_name } u={ ls_r-caller_user_name } ip={ ls_r-virt_addr }]|.
        ENDLOOP.
      ENDIF.
    ENDLOOP.

    " B. Cada RFC_READ_TABLE: qual passo o indice aponta como dono
    LOOP AT lt_rfcs INTO ls_r WHERE function_name CS 'READ_TABLE'.
      lv_k = sy-tabix.
      CLEAR lv_dono.
      LOOP AT lt_idx INTO ls_i.
        lv_b = ls_i-rfc_serv_b.
        lv_e = ls_i-rfc_serv_e.
        IF lv_b > 0 AND lv_k >= lv_b AND lv_k <= lv_e.
          lv_dono = sy-tabix.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_dono > 0.
        READ TABLE lt_main INTO ls_m INDEX lv_dono.
        lv = |{ lv } ## B{ lv_k } dono=linha{ lv_dono } { ls_m-starttime } { ls_m-account } { ls_m-report } { ls_m-terminalid }|.
      ELSE.
        lv = |{ lv } ## B{ lv_k } sem_dono|.
      ENDIF.
    ENDLOOP.
    cl_abap_unit_assert=>fail( msg = 'LIGACAO' detail = lv ).
  ENDMETHOD.
ENDCLASS.

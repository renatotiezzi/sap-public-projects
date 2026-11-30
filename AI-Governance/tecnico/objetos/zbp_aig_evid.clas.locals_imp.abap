CLASS lcl_msg DEFINITION.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_partes,
             v1 TYPE symsgv,
             v2 TYPE symsgv,
             v3 TYPE symsgv,
             v4 TYPE symsgv,
           END OF ty_partes.
    "! O texto inteiro na mensagem 00/001 (quatro partes de 50), para a recusa chegar a tela sem corte
    CLASS-METHODS partes
      IMPORTING iv        TYPE string
      RETURNING VALUE(rs) TYPE ty_partes.
ENDCLASS.

CLASS lcl_msg IMPLEMENTATION.
  METHOD partes.
    DATA lv TYPE c LENGTH 200.
    lv = iv.
    rs = VALUE #( v1 = lv(50) v2 = lv+50(50) v3 = lv+100(50) v4 = lv+150(50) ).
  ENDMETHOD.
ENDCLASS.

CLASS lhc_evidencia DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Evidencia RESULT result.
    METHODS validar FOR MODIFY
      IMPORTING keys FOR ACTION Evidencia~validar RESULT result.
    METHODS reprovar FOR MODIFY
      IMPORTING keys FOR ACTION Evidencia~reprovar RESULT result.
ENDCLASS.

CLASS lhc_evidencia IMPLEMENTATION.

  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-validar  = lv_pode.
    result-%action-reprovar = lv_pode.
  ENDMETHOD.

  METHOD validar.
    " A evidencia so inclui: a validacao e uma evidencia nova (tipo VALIDACAO); quem coletou nao valida
    READ ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    DATA lt_novas TYPE TABLE FOR CREATE zi_aig_evid.
    LOOP AT lt INTO DATA(ls).
      DATA(ls_t) = zcl_aig_objetos=>calc_evid( iv_estado = zcl_aig_objetos=>estado_evid( ls-EvidId ) iv_acao = 'VALIDAR'
                                               iv_usuario = sy-uname iv_coletado_por = ls-ColetadoPor ).
      IF ls-Tipo = 'VALIDACAO' OR ls-Tipo = 'CONGELA'.
        ls_t = VALUE #( ok = abap_false texto = `A validacao e o congelamento nao se validam.` ).
      ENDIF.
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-evidencia.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-evidencia.
        CONTINUE.
      ENDIF.
      DATA lv_id TYPE sysuuid_x16.
      TRY.
          lv_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
      APPEND VALUE #( %cid = |V{ sy-tabix }| EvidId = lv_id Tipo = 'VALIDACAO' Origem = 'V' OrigemRef = CONV #( ls-EvidId )
                      ControleId = ls-ControleId Periodo = ls-Periodo Titulo = |Validada: { ls-Titulo }|
                      Estado = ls_t-estado ColetadoPor = sy-uname ColetadoEm = lv_agora
                      %control = VALUE #( EvidId = if_abap_behv=>mk-on Tipo = if_abap_behv=>mk-on Origem = if_abap_behv=>mk-on
                                          OrigemRef = if_abap_behv=>mk-on ControleId = if_abap_behv=>mk-on
                                          Periodo = if_abap_behv=>mk-on Titulo = if_abap_behv=>mk-on
                                          Estado = if_abap_behv=>mk-on ColetadoPor = if_abap_behv=>mk-on
                                          ColetadoEm = if_abap_behv=>mk-on ) ) TO lt_novas.
    ENDLOOP.
    IF lt_novas IS NOT INITIAL.
      MODIFY ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia CREATE FROM lt_novas.
    ENDIF.
    READ ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD reprovar.
    READ ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    DATA lt_novas TYPE TABLE FOR CREATE zi_aig_evid.
    LOOP AT lt INTO DATA(ls).
      DATA(ls_t) = zcl_aig_objetos=>calc_evid( iv_estado = zcl_aig_objetos=>estado_evid( ls-EvidId ) iv_acao = 'REPROVAR'
                                               iv_usuario = sy-uname iv_coletado_por = ls-ColetadoPor ).
      IF ls-Tipo = 'VALIDACAO' OR ls-Tipo = 'CONGELA'.
        ls_t = VALUE #( ok = abap_false texto = `A validacao e o congelamento nao se reprovam.` ).
      ENDIF.
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-evidencia.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-evidencia.
        CONTINUE.
      ENDIF.
      DATA lv_id TYPE sysuuid_x16.
      TRY.
          lv_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
      APPEND VALUE #( %cid = |R{ sy-tabix }| EvidId = lv_id Tipo = 'VALIDACAO' Origem = 'V' OrigemRef = CONV #( ls-EvidId )
                      ControleId = ls-ControleId Periodo = ls-Periodo Titulo = |Reprovada: { ls-Titulo }|
                      Estado = ls_t-estado ColetadoPor = sy-uname ColetadoEm = lv_agora
                      %control = VALUE #( EvidId = if_abap_behv=>mk-on Tipo = if_abap_behv=>mk-on Origem = if_abap_behv=>mk-on
                                          OrigemRef = if_abap_behv=>mk-on ControleId = if_abap_behv=>mk-on
                                          Periodo = if_abap_behv=>mk-on Titulo = if_abap_behv=>mk-on
                                          Estado = if_abap_behv=>mk-on ColetadoPor = if_abap_behv=>mk-on
                                          ColetadoEm = if_abap_behv=>mk-on ) ) TO lt_novas.
    ENDLOOP.
    IF lt_novas IS NOT INITIAL.
      MODIFY ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia CREATE FROM lt_novas.
    ENDIF.
    READ ENTITIES OF zi_aig_evid IN LOCAL MODE ENTITY Evidencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

ENDCLASS.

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

CLASS lcl_buffer DEFINITION.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_pend,
             pend_id TYPE sysuuid_x16,
             dono    TYPE c LENGTH 12,
             prazo   TYPE d,
             passo   TYPE c LENGTH 255,
           END OF ty_pend.
    CLASS-DATA gt_pend TYPE STANDARD TABLE OF ty_pend WITH EMPTY KEY.
ENDCLASS.

CLASS lcl_buffer IMPLEMENTATION.
ENDCLASS.

CLASS lhc_caso DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Caso RESULT result.
    METHODS analisar FOR MODIFY
      IMPORTING keys FOR ACTION Caso~analisar RESULT result.
    METHODS fechar FOR MODIFY
      IMPORTING keys FOR ACTION Caso~fechar RESULT result.
ENDCLASS.

CLASS lhc_caso IMPLEMENTATION.

  METHOD get_global_authorizations.
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-analisar = lv_pode.
    result-%action-fechar   = lv_pode.
  ENDMETHOD.

  METHOD analisar.
    READ ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT lt INTO DATA(ls).
      DATA(ls_t) = zcl_aig_objetos=>calc_caso( iv_estado = ls-Estado iv_acao = 'ANALISAR' ).
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-caso.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-caso.
        CONTINUE.
      ENDIF.
      MODIFY ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso
        UPDATE FIELDS ( Estado Analista AnaliseEm )
        WITH VALUE #( ( %tky = ls-%tky Estado = ls_t-estado Analista = sy-uname AnaliseEm = lv_agora ) ).
    ENDLOOP.
    READ ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD fechar.
    " Fechar pede a classificacao; "virou pendencia" cria a pendencia com dono e prazo no save
    READ ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT lt INTO DATA(ls).
      DATA(ls_p) = keys[ KEY entity %tky = ls-%tky ]-%param.
      DATA(ls_t) = zcl_aig_objetos=>calc_caso( iv_estado = ls-Estado iv_acao = 'FECHAR' iv_classificacao = ls_p-Classificacao ).
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-caso.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-caso.
        CONTINUE.
      ENDIF.
      DATA lv_pend TYPE sysuuid_x16.
      CLEAR lv_pend.
      IF ls_p-Classificacao = 'P'.
        TRY.
            lv_pend = cl_system_uuid=>create_uuid_x16_static( ).
          CATCH cx_uuid_error.
            CLEAR lv_pend.
        ENDTRY.
        APPEND VALUE #( pend_id = lv_pend dono = COND #( WHEN ls_p-Dono IS NOT INITIAL THEN ls_p-Dono ELSE sy-uname )
                        prazo = COND #( WHEN ls_p-Prazo IS NOT INITIAL THEN ls_p-Prazo ELSE sy-datum + 7 )
                        passo = COND #( WHEN ls_p-Nota IS NOT INITIAL THEN ls_p-Nota ELSE ls-Motivo ) ) TO lcl_buffer=>gt_pend.
      ENDIF.
      MODIFY ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso
        UPDATE FIELDS ( Estado Classificacao Nota FechadoPor FechadoEm Analista PendId )
        WITH VALUE #( ( %tky = ls-%tky Estado = ls_t-estado Classificacao = ls_p-Classificacao Nota = ls_p-Nota
                        FechadoPor = sy-uname FechadoEm = lv_agora
                        Analista = COND #( WHEN ls-Analista IS NOT INITIAL THEN ls-Analista ELSE sy-uname )
                        PendId = lv_pend ) ).
    ENDLOOP.
    READ ENTITIES OF zi_aig_caso IN LOCAL MODE ENTITY Caso ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zi_aig_caso DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.

CLASS lsc_zi_aig_caso IMPLEMENTATION.

  METHOD save_modified.
    LOOP AT update-caso INTO DATA(ls) WHERE %control-PendId = if_abap_behv=>mk-on AND PendId IS NOT INITIAL.
      READ TABLE lcl_buffer=>gt_pend INTO DATA(ls_b) WITH KEY pend_id = ls-PendId.
      SELECT SINGLE numero, agente_id FROM zaig_caso WHERE caso_id = @ls-CasoId INTO @DATA(ls_db).
      zcl_aig_objetos=>pend_criar( iv_id = ls-PendId iv_origem = 'C' iv_ref = ls_db-numero
                                   iv_titulo = |Tratar o { ls_db-numero } da { ls_db-agente_id }|
                                   iv_dono = ls_b-dono iv_prazo = ls_b-prazo iv_passo = ls_b-passo ).
    ENDLOOP.
    CLEAR lcl_buffer=>gt_pend.
  ENDMETHOD.

ENDCLASS.

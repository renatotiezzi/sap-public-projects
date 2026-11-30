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

CLASS lhc_pendencia DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Pendencia RESULT result.
    METHODS iniciar FOR MODIFY
      IMPORTING keys FOR ACTION Pendencia~iniciar RESULT result.
    METHODS corrigir FOR MODIFY
      IMPORTING keys FOR ACTION Pendencia~corrigir RESULT result.
    METHODS fechar FOR MODIFY
      IMPORTING keys FOR ACTION Pendencia~fechar RESULT result.
    METHODS pediru FOR MODIFY
      IMPORTING keys FOR ACTION Pendencia~pedirUsuario RESULT result.
ENDCLASS.

CLASS lhc_pendencia IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Tratar pendencia: ZAIG_GOV PEND desde 27/11/2026 (P1), com o S_ADMI_FCD AUDA de antes como transicao
    DATA(lv_pode) = COND #( WHEN zcl_aig_gov=>pode( zcl_aig_gov=>c_pend ) = abap_true
                            THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    result-%action-iniciar  = lv_pode.
    result-%action-corrigir = lv_pode.
    result-%action-fechar   = lv_pode.
    result-%action-pedirUsuario = lv_pode.
  ENDMETHOD.

  METHOD iniciar.
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    LOOP AT lt INTO DATA(ls).
      DATA(ls_t) = zcl_aig_objetos=>calc_pend( iv_estado = ls-Estado iv_acao = 'INICIAR' iv_usuario = sy-uname ).
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-pendencia.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-pendencia.
        CONTINUE.
      ENDIF.
      MODIFY ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia
        UPDATE FIELDS ( Estado ) WITH VALUE #( ( %tky = ls-%tky Estado = ls_t-estado ) ).
    ENDLOOP.
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD corrigir.
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT lt INTO DATA(ls).
      DATA(lv_prova) = keys[ KEY entity %tky = ls-%tky ]-%param-Texto.
      DATA(ls_t) = zcl_aig_objetos=>calc_pend( iv_estado = ls-Estado iv_acao = 'CORRIGIR' iv_usuario = sy-uname
                                               iv_prova = lv_prova ).
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-pendencia.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-pendencia.
        CONTINUE.
      ENDIF.
      MODIFY ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia
        UPDATE FIELDS ( Estado CorrigidoPor CorrigidoEm Prova )
        WITH VALUE #( ( %tky = ls-%tky Estado = ls_t-estado CorrigidoPor = sy-uname CorrigidoEm = lv_agora Prova = lv_prova ) ).
    ENDLOOP.
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

  METHOD pediru.
    " Uma pendencia aberta por IA (origem U = usuario tecnico): se ja existe, devolve a mesma, sem duplicar.
    " A trava pela IA segura o clique duplo e a chamada em paralelo ate o fim da LUW.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT keys INTO DATA(ls_k).
      " O parametro e a IA (ZA_AIG_TEXTO); o titulo, o dono e o passo saem da V2 da IA & Agentes (ZCL_AIG_IA2=>PEDIDO)
      DATA(lv_ag) = to_upper( condense( ls_k-%param-Texto ) ).
      DATA(ls_ped) = zcl_aig_ia2=>pedido( lv_ag ).
      IF lv_ag IS INITIAL.
        APPEND VALUE #( %cid = ls_k-%cid ) TO failed-pendencia.
        CONTINUE.
      ENDIF.
      CALL FUNCTION 'ENQUEUE_E_TABLE'
        EXPORTING
          tabname        = 'ZAIG_PEND'
          varkey         = CONV rstable-varkey( |{ sy-mandt }USU{ lv_ag }| )
          _scope         = '2'
        EXCEPTIONS
          foreign_lock   = 1
          system_failure = 2
          OTHERS         = 3.
      IF sy-subrc <> 0.
        APPEND VALUE #( %cid = ls_k-%cid ) TO failed-pendencia.
        APPEND VALUE #( %cid = ls_k-%cid %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = |O pedido do usuario tecnico da { lv_ag } esta | v2 = `sendo gravado por outra pessoa; tente de novo.` ) )
          TO reported-pendencia.
        CONTINUE.
      ENDIF.
      SELECT SINGLE pend_id FROM zaig_pend
        WHERE origem = 'U' AND origem_ref = @lv_ag AND estado <> @zcl_aig_objetos=>c_pend_fechada INTO @DATA(lv_ja).
      IF sy-subrc = 0.
        READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS
          WITH VALUE #( ( PendId = lv_ja ) ) RESULT DATA(lt_ja).
        LOOP AT lt_ja INTO DATA(ls_ja).
          APPEND VALUE #( %cid = ls_k-%cid %param = ls_ja ) TO result.
        ENDLOOP.
        CONTINUE.
      ENDIF.
      DATA lv_id TYPE sysuuid_x16.
      TRY.
          lv_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          APPEND VALUE #( %cid = ls_k-%cid ) TO failed-pendencia.
          CONTINUE.
      ENDTRY.
      DATA(lv_hex) = CONV string( lv_id ).
      MODIFY ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia
        CREATE FIELDS ( PendId Numero Origem OrigemRef Titulo Dono Prazo Passo Estado CriadoPor CriadoEm )
        WITH VALUE #( ( %cid = ls_k-%cid PendId = lv_id
                        Numero = |PEND-{ substring( val = lv_hex off = strlen( lv_hex ) - 6 len = 6 ) }|
                        Origem = 'U' OrigemRef = lv_ag
                        Titulo = COND #( WHEN ls_ped-titulo IS NOT INITIAL THEN ls_ped-titulo ELSE |Usuário técnico para a IA { lv_ag }| )
                        Dono = COND #( WHEN ls_ped-dono IS NOT INITIAL THEN ls_ped-dono ELSE sy-uname )
                        Prazo = sy-datum + 7
                        Passo = ls_ped-passo Estado = zcl_aig_objetos=>c_pend_aberta
                        CriadoPor = sy-uname CriadoEm = lv_agora ) )
        MAPPED DATA(ls_map) FAILED DATA(ls_fail) REPORTED DATA(ls_rep).
      IF ls_fail-pendencia IS NOT INITIAL.
        APPEND VALUE #( %cid = ls_k-%cid ) TO failed-pendencia.
        CONTINUE.
      ENDIF.
      READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS
        WITH VALUE #( ( PendId = lv_id ) ) RESULT DATA(lt_novo).
      LOOP AT lt_novo INTO DATA(ls_novo).
        APPEND VALUE #( %cid = ls_k-%cid %param = ls_novo ) TO result.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD fechar.
    " Fechar exige a prova; "outra pessoa confere" quando a empresa liga para a origem (a validacao dentro da action,
    " em qualquer caminho); fechar gera a evidencia no save
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT lt INTO DATA(ls).
      DATA(lv_motivo) = keys[ KEY entity %tky = ls-%tky ]-%param-Texto.
      DATA(ls_t) = zcl_aig_objetos=>calc_pend( iv_estado = ls-Estado iv_acao = 'FECHAR' iv_usuario = sy-uname
                                               iv_corrigido_por = ls-CorrigidoPor iv_motivo = lv_motivo
                                               iv_prova = ls-Prova
                                               iv_conferir = zcl_aig_objetos=>conferir_ligado( ls-Origem ) ).
      IF ls_t-ok = abap_false.
        APPEND VALUE #( %tky = ls-%tky ) TO failed-pendencia.
        APPEND VALUE #( %tky = ls-%tky %msg = new_message( id = '00' number = '001'
                          severity = if_abap_behv_message=>severity-error
                          v1 = lcl_msg=>partes( ls_t-texto )-v1 v2 = lcl_msg=>partes( ls_t-texto )-v2
                          v3 = lcl_msg=>partes( ls_t-texto )-v3 v4 = lcl_msg=>partes( ls_t-texto )-v4 ) ) TO reported-pendencia.
        CONTINUE.
      ENDIF.
      DATA lv_ev TYPE sysuuid_x16.
      TRY.
          lv_ev = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          CLEAR lv_ev.
      ENDTRY.
      MODIFY ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia
        UPDATE FIELDS ( Estado FechadoPor FechadoEm Motivo EvidId )
        WITH VALUE #( ( %tky = ls-%tky Estado = ls_t-estado FechadoPor = sy-uname FechadoEm = lv_agora
                        Motivo = lv_motivo EvidId = lv_ev ) ).
    ENDLOOP.
    READ ENTITIES OF zi_aig_pend IN LOCAL MODE ENTITY Pendencia ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt2).
    result = VALUE #( FOR r IN lt2 ( %tky = r-%tky %param = r ) ).
  ENDMETHOD.

ENDCLASS.

CLASS lsc_zi_aig_pend DEFINITION INHERITING FROM cl_abap_behavior_saver.
  PROTECTED SECTION.
    METHODS save_modified REDEFINITION.
ENDCLASS.

CLASS lsc_zi_aig_pend IMPLEMENTATION.

  METHOD save_modified.
    " A pendencia fechada gera a evidencia (so inclusao), com a correcao e quem conferiu
    LOOP AT update-pendencia INTO DATA(ls) WHERE %control-EvidId = if_abap_behv=>mk-on AND EvidId IS NOT INITIAL.
      SELECT SINGLE numero, titulo, corrigido_por, prova FROM zaig_pend WHERE pend_id = @ls-PendId INTO @DATA(ls_db).
      zcl_aig_objetos=>evid_coletar( iv_id = ls-EvidId iv_tipo = 'PENDENCIA' iv_origem = 'P' iv_ref = ls_db-numero
                                     iv_titulo = |{ ls_db-numero } fechada: { ls_db-titulo }|
                                     iv_conteudo = |Corrigido por { ls_db-corrigido_por }: { ls_db-prova }. Fechado por { ls-FechadoPor }: { ls-Motivo }| ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

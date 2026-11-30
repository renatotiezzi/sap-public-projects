CLASS lhc_agente DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Agente RESULT result.
    METHODS get_instance_features FOR INSTANCE FEATURES
      IMPORTING keys REQUEST requested_features FOR Agente RESULT result.
    METHODS valoresiniciais FOR DETERMINE ON MODIFY
      IMPORTING keys FOR Agente~valoresIniciais.
    METHODS conferir FOR VALIDATE ON SAVE
      IMPORTING keys FOR Agente~conferir.
    METHODS suspender FOR MODIFY
      IMPORTING keys FOR ACTION Agente~suspender RESULT result.
    METHODS reativar FOR MODIFY
      IMPORTING keys FOR ACTION Agente~reativar RESULT result.
    METHODS simular FOR MODIFY
      IMPORTING keys FOR ACTION Agente~simular.
ENDCLASS.

CLASS lhc_agente IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Alterar a Central: S_ADMI_FCD = AUDA (a administracao da auditoria de seguranca).
    " Ver: S_ADMI_FCD = AUDD, no controle de acesso da view.
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                            ELSE if_abap_behv=>auth-unauthorized ).
    result-%create           = lv_pode.
    result-%update           = lv_pode.
    result-%delete           = lv_pode.
    result-%action-Edit      = lv_pode.
    result-%action-suspender = lv_pode.
    result-%action-reativar  = lv_pode.
    " Simular so le: quem ve a Central pode simular
    result-%action-simular   = if_abap_behv=>auth-allowed.
  ENDMETHOD.

  METHOD get_instance_features.
    READ ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente FIELDS ( Estado ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual) FAILED failed.
    result = VALUE #( FOR ls_atual IN lt_atual (
      %tky = ls_atual-%tky
      %action-suspender = COND #( WHEN ls_atual-Estado = 'S'
                                  THEN if_abap_behv=>fc-o-disabled ELSE if_abap_behv=>fc-o-enabled )
      %action-reativar  = COND #( WHEN ls_atual-Estado = 'S'
                                  THEN if_abap_behv=>fc-o-enabled ELSE if_abap_behv=>fc-o-disabled ) ) ).
  ENDMETHOD.

  METHOD valoresiniciais.
    " O agente novo nasce ativo
    READ ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente FIELDS ( Estado ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    DELETE lt_atual WHERE Estado IS NOT INITIAL.
    CHECK lt_atual IS NOT INITIAL.
    MODIFY ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente UPDATE FIELDS ( Estado )
      WITH VALUE #( FOR ls_atual IN lt_atual ( %tky = ls_atual-%tky Estado = 'A' ) ).
  ENDMETHOD.

  METHOD conferir.
    DATA lv_msg TYPE string.
    READ ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente FIELDS ( AgenteId Nome Usuario PerfilId ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    LOOP AT lt_atual INTO DATA(ls_atual).
      APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR' ) TO reported-agente.
      CLEAR lv_msg.
      IF ls_atual-Nome IS INITIAL.
        lv_msg = `Informe o nome do agente.`.
      ELSEIF ls_atual-Usuario IS INITIAL.
        lv_msg = `Informe o usuário SAP técnico do agente.`.
      ELSEIF ls_atual-PerfilId IS INITIAL.
        lv_msg = `Informe o perfil do agente.`.
      ELSE.
        SELECT SINGLE bname FROM usr02 WHERE bname = @ls_atual-Usuario INTO @DATA(lv_usuario).
        IF sy-subrc <> 0.
          lv_msg = |O usuário { ls_atual-Usuario } não existe no SAP.|.
        ELSE.
          " Um usuario tecnico e de um agente so: e por ele que a porta reconhece o agente
          SELECT SINGLE agente_id FROM zaig_agente
            WHERE usuario = @ls_atual-Usuario AND agente_id <> @ls_atual-AgenteId
            INTO @DATA(lv_outro).
          IF sy-subrc = 0.
            lv_msg = |O usuário { ls_atual-Usuario } já é do agente { lv_outro }.|.
          ELSE.
            SELECT SINGLE perfil_id FROM zaig_perfil WHERE perfil_id = @ls_atual-PerfilId INTO @DATA(lv_perfil).
            IF sy-subrc <> 0.
              lv_msg = |O perfil { ls_atual-PerfilId } não existe.|.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_msg IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_atual-%tky ) TO failed-agente.
        APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR'
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg ) )
          TO reported-agente.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD suspender.
    MODIFY ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente UPDATE FIELDS ( Estado Motivo )
      WITH VALUE #( FOR ls_chave IN keys ( %tky = ls_chave-%tky Estado = 'S'
                                           Motivo = |Suspenso por { sy-uname } em { sy-datum DATE = USER }.| ) ).
    READ ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    result = VALUE #( FOR ls_atual IN lt_atual ( %tky = ls_atual-%tky %param = ls_atual ) ).
  ENDMETHOD.

  METHOD simular.
    " Esta chamada passaria? A porta confere tudo, sem rodar a ferramenta e sem registrar
    LOOP AT keys INTO DATA(ls_chave).
      DATA(ls_sim) = zcl_aig_porta=>simular( iv_agente_id  = ls_chave-AgenteId
                                             iv_ferramenta = ls_chave-%param-Ferramenta
                                             iv_alvo       = ls_chave-%param-Alvo
                                             iv_campos     = ls_chave-%param-Campos ).
      DATA(lv_texto) = COND string( WHEN ls_sim-passaria = abap_true THEN ls_sim-texto
                                    ELSE |Seria barrada. Regra: { ls_sim-regra }. { ls_sim-texto }| ).
      " A mensagem 00/001 (&1&2&3&4) leva ate 200 caracteres; o texto maior vai em mais de uma mensagem.
      " O espaco vira o espaco sem quebra: a variavel da mensagem perde o espaco do fim do pedaco.
      lv_texto = replace( val = lv_texto sub = ` ` with = cl_abap_conv_in_ce=>uccp( '00A0' ) occ = 0 ).
      WHILE lv_texto IS NOT INITIAL.
        DATA(lv_parte) = COND string( WHEN strlen( lv_texto ) > 200 THEN lv_texto(200) ELSE lv_texto ).
        lv_texto = COND string( WHEN strlen( lv_texto ) > 200 THEN lv_texto+200 ELSE `` ).
        DATA(lv_v1) = CONV symsgv( COND string( WHEN strlen( lv_parte ) > 0 THEN substring( val = lv_parte len = nmin( val1 = 50 val2 = strlen( lv_parte ) ) ) ) ).
        DATA(lv_v2) = CONV symsgv( COND string( WHEN strlen( lv_parte ) > 50 THEN substring( val = lv_parte off = 50 len = nmin( val1 = 50 val2 = strlen( lv_parte ) - 50 ) ) ) ).
        DATA(lv_v3) = CONV symsgv( COND string( WHEN strlen( lv_parte ) > 100 THEN substring( val = lv_parte off = 100 len = nmin( val1 = 50 val2 = strlen( lv_parte ) - 100 ) ) ) ).
        DATA(lv_v4) = CONV symsgv( COND string( WHEN strlen( lv_parte ) > 150 THEN substring( val = lv_parte off = 150 ) ) ).
        APPEND VALUE #( %tky = ls_chave-%tky
                        %msg = new_message( id = '00' number = '001' v1 = lv_v1 v2 = lv_v2 v3 = lv_v3 v4 = lv_v4
                                 severity = COND #( WHEN ls_sim-passaria = abap_true THEN if_abap_behv_message=>severity-success
                                                    ELSE if_abap_behv_message=>severity-warning ) ) ) TO reported-agente.
      ENDWHILE.
    ENDLOOP.
  ENDMETHOD.

  METHOD reativar.
    MODIFY ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente UPDATE FIELDS ( Estado Motivo )
      WITH VALUE #( FOR ls_chave IN keys ( %tky = ls_chave-%tky Estado = 'A' Motivo = '' ) ).
    READ ENTITIES OF zr_aig_agente IN LOCAL MODE
      ENTITY Agente ALL FIELDS WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    result = VALUE #( FOR ls_atual IN lt_atual ( %tky = ls_atual-%tky %param = ls_atual ) ).
  ENDMETHOD.

ENDCLASS.
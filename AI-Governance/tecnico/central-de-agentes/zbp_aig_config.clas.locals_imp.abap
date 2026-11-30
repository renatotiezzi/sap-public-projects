CLASS lhc_configuracao DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Configuracao RESULT result.
    METHODS conferir FOR VALIDATE ON SAVE
      IMPORTING keys FOR Configuracao~conferir.
ENDCLASS.

CLASS lhc_configuracao IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Alterar a Central: S_ADMI_FCD = AUDA (a administracao da auditoria de seguranca)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                            ELSE if_abap_behv=>auth-unauthorized ).
    result-%update      = lv_pode.
    result-%action-Edit = lv_pode.
  ENDMETHOD.

  METHOD conferir.
    DATA lv_msg TYPE string.
    READ ENTITIES OF zr_aig_config IN LOCAL MODE
      ENTITY Configuracao FIELDS ( ModoBloqueio GuardaDias ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    LOOP AT lt_atual INTO DATA(ls_atual).
      APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR' ) TO reported-configuracao.
      CLEAR lv_msg.
      IF ls_atual-ModoBloqueio <> 'D' AND ls_atual-ModoBloqueio <> 'A' AND ls_atual-ModoBloqueio <> 'B'.
        lv_msg = `Modo do bloqueio: use D (desligado), A (avisar) ou B (bloquear).`.
      ELSEIF ls_atual-GuardaDias < 1 OR ls_atual-GuardaDias > 365.
        lv_msg = `Dias de guarda: de 1 a 365.`.
      ENDIF.
      IF lv_msg IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_atual-%tky ) TO failed-configuracao.
        APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR'
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg ) )
          TO reported-configuracao.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
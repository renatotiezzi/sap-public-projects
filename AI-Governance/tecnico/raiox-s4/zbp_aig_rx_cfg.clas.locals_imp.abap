CLASS lhc_configuracao DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Configuracao RESULT result.
    METHODS conferir FOR VALIDATE ON SAVE
      IMPORTING keys FOR Configuracao~conferir.
ENDCLASS.

CLASS lhc_configuracao IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Alterar a configuracao do Raio-X: S_ADMI_FCD = AUDA (a administracao da auditoria de seguranca)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                            ELSE if_abap_behv=>auth-unauthorized ).
    result-%update      = lv_pode.
    result-%action-Edit = lv_pode.
  ENDMETHOD.

  METHOD conferir.
    DATA lv_msg TYPE string.
    READ ENTITIES OF zr_aig_rx_cfg IN LOCAL MODE
      ENTITY Configuracao FIELDS ( AvisoModo AvisoGravidade Destinatarios VigiaHoras ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    LOOP AT lt_atual INTO DATA(ls_atual).
      APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR' ) TO reported-configuracao.
      CLEAR lv_msg.
      IF ls_atual-AvisoModo <> 'D' AND ls_atual-AvisoModo <> 'S' AND ls_atual-AvisoModo <> 'E'.
        lv_msg = `Aviso por e-mail: escolha Desligado, Simular ou Enviar.`.
      ELSEIF ls_atual-AvisoGravidade <> 'C' AND ls_atual-AvisoGravidade <> 'A'.
        lv_msg = `Avisar quando: escolha So critica ou Alta e critica.`.
      ELSEIF ls_atual-VigiaHoras < 1 OR ls_atual-VigiaHoras > 24.
        lv_msg = `Horas para avisar a coleta parada: de 1 a 24.`.
      ELSEIF ls_atual-AvisoModo = 'E' AND ls_atual-Destinatarios IS INITIAL.
        lv_msg = `Para enviar, diga quem recebe: um ou mais e-mails, separados por ponto e virgula.`.
      ELSEIF ls_atual-Destinatarios IS NOT INITIAL.
        SPLIT ls_atual-Destinatarios AT ';' INTO TABLE DATA(lt_para).
        LOOP AT lt_para INTO DATA(lv_p).
          lv_p = replace( val = lv_p sub = ` ` with = `` occ = 0 ).
          IF lv_p IS INITIAL.
            CONTINUE.
          ENDIF.
          IF NOT matches( val = lv_p regex = `[^@;,]+@[^@;,]+\.[^@;,]+` ).
            lv_msg = |Quem recebe: "{ lv_p }" nao e um e-mail. Separe os e-mails por ponto e virgula.|.
            EXIT.
          ENDIF.
        ENDLOOP.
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
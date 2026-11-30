CLASS lhc_excecao DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Excecao RESULT result.
    METHODS conferir FOR VALIDATE ON SAVE
      IMPORTING keys FOR Excecao~conferir.
ENDCLASS.

CLASS lhc_excecao IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Aceitar um risco no Raio-X: S_ADMI_FCD = AUDA (a administracao da auditoria de seguranca)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                            ELSE if_abap_behv=>auth-unauthorized ).
    result-%create      = lv_pode.
    result-%update      = lv_pode.
    result-%delete      = lv_pode.
    result-%action-Edit = lv_pode.
  ENDMETHOD.

  METHOD conferir.
    DATA lv_msg TYPE string.
    DATA lv_max TYPE d.
    READ ENTITIES OF zr_aig_rx_exc IN LOCAL MODE
      ENTITY Excecao FIELDS ( Regra Usuario Motivo ValidoAte ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    lv_max = sy-datum + 365.
    LOOP AT lt_atual INTO DATA(ls_atual).
      APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR' ) TO reported-excecao.
      CLEAR lv_msg.
      IF ls_atual-Regra IS INITIAL.
        lv_msg = `Regra: informe a regra (R1 a R18) ou * para todas as regras do usuario.`.
      ELSEIF ls_atual-Regra <> '*' AND NOT matches( val = ls_atual-Regra regex = `R[0-9]{1,2}` ).
        lv_msg = `Regra: use R1 a R18, ou * para todas as regras do usuario.`.
      ELSEIF ls_atual-Regra = '*' AND ls_atual-Usuario IS INITIAL.
        lv_msg = `Excecao para todas as regras exige o usuario.`.
      ELSEIF strlen( ls_atual-Motivo ) < 10.
        lv_msg = `Motivo: explique por que o risco e aceito (pelo menos 10 letras).`.
      ELSEIF ls_atual-ValidoAte IS INITIAL OR ls_atual-ValidoAte < sy-datum.
        lv_msg = `Validade: informe uma data de hoje em diante.`.
      ELSEIF ls_atual-ValidoAte > lv_max.
        lv_msg = `Validade: no maximo um ano. Excecao nao e para sempre.`.
      ENDIF.
      IF lv_msg IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_atual-%tky ) TO failed-excecao.
        APPEND VALUE #( %tky = ls_atual-%tky %state_area = 'CONFERIR'
                        %msg = new_message_with_text( severity = if_abap_behv_message=>severity-error text = lv_msg ) )
          TO reported-excecao.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
CLASS lhc_perfil DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR Perfil RESULT result.
ENDCLASS.

CLASS lhc_perfil IMPLEMENTATION.

  METHOD get_global_authorizations.
    " Alterar a Central: S_ADMI_FCD = AUDA (a administracao da auditoria de seguranca)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDA'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed
                            ELSE if_abap_behv=>auth-unauthorized ).
    result-%create      = lv_pode.
    result-%update      = lv_pode.
    result-%delete      = lv_pode.
    result-%action-Edit = lv_pode.
  ENDMETHOD.

ENDCLASS.
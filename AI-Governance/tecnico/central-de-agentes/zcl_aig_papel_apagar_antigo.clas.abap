CLASS zcl_aig_papel_apagar_antigo DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (item 7 da docs/AUDITORIA_DE_PRODUTO.md, com o OK do Renato: "pode apagar o papel
* antigo"): apaga o papel ZRIEVO_RAIOX_FLP do primeiro Raio-X pela PRGN_ACTIVITY_GROUP_DELETE, a funcao com que a
* propria PFCG apaga um papel (sem dialogo, na ordem S4HK914348). O papel do produto e o ZAIG_GOVERNANCA.
* So apaga se nenhum usuario e nenhum papel composto tiver o antigo. Pode rodar de novo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_papel TYPE agr_name VALUE 'ZRIEVO_RAIOX_FLP'.
    CONSTANTS c_ordem TYPE trkorr VALUE 'S4HK914348'.
ENDCLASS.

CLASS zcl_aig_papel_apagar_antigo IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_msg  TYPE STANDARD TABLE OF sprot_u.
    DATA lv_erro TYPE char01.
    DATA lv_nova TYPE trkorr.
    SELECT SINGLE agr_name FROM agr_define WHERE agr_name = @c_papel INTO @DATA(lv_tem).
    IF sy-subrc <> 0.
      out->write( |O papel { c_papel } nao existe (ja saiu).| ).
      RETURN.
    ENDIF.
    SELECT COUNT(*) FROM agr_users WHERE agr_name = @c_papel INTO @DATA(lv_usu).
    SELECT COUNT(*) FROM agr_agrs WHERE child_agr = @c_papel INTO @DATA(lv_pai).
    IF lv_usu > 0 OR lv_pai > 0.
      out->write( |O papel { c_papel } esta em { lv_usu } usuario(s) e { lv_pai } papel(eis) composto(s): nada foi apagado.| ).
      RETURN.
    ENDIF.
    CALL FUNCTION 'PRGN_ACTIVITY_GROUP_DELETE'
      EXPORTING
        activity_group                = c_papel
        enqueue_and_transport         = 'X'
        show_dialog                   = ' '
        request                       = c_ordem
      IMPORTING
        error_flag                    = lv_erro
        new_request                   = lv_nova
      TABLES
        messages                      = lt_msg
      EXCEPTIONS
        not_authorized                = 1
        transport_check_problem       = 2
        transport_canceled_or_problem = 3
        one_or_more_users_enqueued    = 4
        foreign_lock                  = 5
        user_cancels_action           = 6
        child_agr_exists              = 7
        deletion_in_target_cancelled  = 8
        tech_error                    = 9
        hr_error                      = 10
        OTHERS                        = 11.
    DATA(lv_subrc) = sy-subrc.
    IF lv_subrc = 0 AND lv_erro IS INITIAL.
      COMMIT WORK AND WAIT.
    ELSE.
      ROLLBACK WORK.
    ENDIF.
    LOOP AT lt_msg INTO DATA(ls_m) WHERE severity CA 'EAW'.
      out->write( |  { ls_m-severity } { ls_m-ag } { ls_m-msgnr } { ls_m-var1 } { ls_m-var2 }| ).
    ENDLOOP.
    SELECT SINGLE agr_name FROM agr_define WHERE agr_name = @c_papel INTO @lv_tem.
    out->write( |{ c_papel }: sy-subrc { lv_subrc }, erro "{ lv_erro }", ordem { lv_nova }; | &&
                |o papel { COND string( WHEN sy-subrc = 0 THEN `CONTINUA` ELSE `saiu` ) }.| ).
  ENDMETHOD.
ENDCLASS.

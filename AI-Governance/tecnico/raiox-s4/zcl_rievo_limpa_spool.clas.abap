CLASS zcl_rievo_limpa_spool DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Socorro de 18/11/2026, com o OK do Renato: o spool do S/4 de teste encheu (spool overflow)
* com as ordens dos jobs ZCA_ENVIAR_PENDENTES (a cada 1 min) e ZCA_SYNC_PESSOAS (a cada 30 min)
* do RXDOUGLAS, e todo job que gera saida passou a abortar, inclusive a coleta do Raio-X.
* 1) tira os dois jobs do agendamento (apaga so a proxima execucao agendada, que mantem a cadeia periodica);
* 2) apaga as ordens de spool do RXDOUGLAS criadas antes de 17/11/2026, em lotes de c_lote por execucao.
* Para reagendar: SM36, programa ZCA_ENVIAR_PENDENTES (sem variante, 1 min) e ZCA_SYNC (sem variante, 30 min).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_dono  TYPE syuname VALUE 'RXDOUGLAS',
               c_antes TYPE char16 VALUE '2026111700000000',
               c_lote  TYPE i VALUE 4000.
ENDCLASS.

CLASS zcl_rievo_limpa_spool IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " 1) os jobs agendados
    SELECT jobname, jobcount, status FROM tbtco
      WHERE ( jobname = 'ZCA_ENVIAR_PENDENTES' OR jobname = 'ZCA_SYNC_PESSOAS' )
        AND sdluname = @c_dono
        AND status IN ( 'S', 'P', 'Z' )
      INTO TABLE @DATA(lt_jobs).
    LOOP AT lt_jobs INTO DATA(ls_job).
      CALL FUNCTION 'BP_JOB_DELETE'
        EXPORTING
          jobcount   = ls_job-jobcount
          jobname    = ls_job-jobname
          forcedmode = 'X'
        EXCEPTIONS
          OTHERS     = 99.
      out->write( |job { ls_job-jobname } { ls_job-jobcount } ({ ls_job-status }): rc { sy-subrc }| ).
    ENDLOOP.
    IF lt_jobs IS INITIAL.
      out->write( |nenhum job agendado| ).
    ENDIF.

    " 2) o spool antigo
    SELECT rqident FROM tsp01
      WHERE rqowner = @c_dono AND rqcretime < @c_antes
      INTO TABLE @DATA(lt_spool) UP TO @c_lote ROWS.
    DATA(lv_ok) = 0.
    DATA(lv_erro) = 0.
    LOOP AT lt_spool INTO DATA(ls_spool).
      DATA lv_id TYPE tsp01_sp0r-rqid_char.
      DATA lv_rc TYPE rspotype-rc.
      lv_id = ls_spool-rqident.
      CONDENSE lv_id.
      CALL FUNCTION 'RSPO_R_RDELETE_SPOOLREQ'
        EXPORTING
          spoolid      = lv_id
          allow_commit = 'X'
        IMPORTING
          rc           = lv_rc.
      IF lv_rc = 0.
        lv_ok += 1.
      ELSE.
        lv_erro += 1.
      ENDIF.
    ENDLOOP.
    COMMIT WORK.
    SELECT COUNT(*) FROM tsp01 WHERE rqowner = @c_dono AND rqcretime < @c_antes INTO @DATA(lv_resta).
    out->write( |spool apagado: { lv_ok }; com erro: { lv_erro }; ainda restam: { lv_resta }| ).
  ENDMETHOD.
ENDCLASS.

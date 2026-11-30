CLASS zcl_aig_obj_job DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, CA06): agenda o job ZAIG_LIMPEZA, todo dia as 02:00.
* Roda de novo sem efeito: o job ja agendado fica.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.



CLASS zcl_aig_obj_job IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    SELECT SINGLE jobname FROM tbtco WHERE jobname = 'ZAIG_LIMPEZA' AND status IN ('S','P','Z')
      INTO @DATA(lv_ja).
    IF sy-subrc = 0.
      out->write( `O job ZAIG_LIMPEZA ja esta agendado.` ).
      RETURN.
    ENDIF.
    DATA lv_count TYPE btcjobcnt.
    DATA lv_job TYPE btcjob VALUE 'ZAIG_LIMPEZA'.
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING jobname = lv_job
      IMPORTING jobcount = lv_count
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      out->write( `JOB_OPEN falhou.` ).
      RETURN.
    ENDIF.
    CALL FUNCTION 'JOB_SUBMIT'
      EXPORTING authcknam = sy-uname jobcount = lv_count jobname = lv_job report = 'ZAIG_LIMPEZA'
      EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      out->write( |JOB_SUBMIT falhou ({ sy-subrc }).| ).
      RETURN.
    ENDIF.
    DATA(lv_dia) = CONV d( sy-datum + 1 ).
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_count jobname = lv_job sdlstrtdt = lv_dia sdlstrttm = '020000' prddays = 1
      EXCEPTIONS OTHERS = 1.
    out->write( |O job ZAIG_LIMPEZA agendado todo dia as 02:00, a partir de { lv_dia DATE = ISO } (JOB_CLOSE { sy-subrc }, numero { lv_count })| ).
  ENDMETHOD.

ENDCLASS.

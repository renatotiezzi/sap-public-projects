CLASS zcl_aig_kpi_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: agenda os jobs dos numeros da Visao geral, se faltarem.
*   ZAIG_KPI_DIA:  todo dia as 00:30, recalcula 35 dias
*   ZAIG_KPI_HORA: de hora em hora, recalcula hoje e ontem
* Os dois rodam o programa ZAIG_KPI_AGREGAR. Pode rodar de novo: recalcula 35 dias agora e so agenda o que falta.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS agendar
      IMPORTING iv_job          TYPE btcjob
                iv_dias         TYPE i
                iv_data         TYPE d
                iv_hora         TYPE t
                iv_dias_per     TYPE i OPTIONAL
                iv_horas_per    TYPE i OPTIONAL
      RETURNING VALUE(rv_texto) TYPE string.
ENDCLASS.

CLASS zcl_aig_kpi_instalar IMPLEMENTATION.
  METHOD agendar.
    DATA lv_num TYPE btcjobcnt.
    DATA lv_pd  TYPE tbtcjob-prddays.
    DATA lv_ph  TYPE tbtcjob-prdhours.
    DATA lv_dt  TYPE tbtcjob-sdlstrtdt.
    DATA lv_hr  TYPE tbtcjob-sdlstrttm.
    SELECT COUNT(*) FROM tbtco WHERE jobname = @iv_job AND status IN ('S','R') INTO @DATA(lv_tem).
    IF lv_tem > 0.
      rv_texto = |{ iv_job }: ja agendado|.
      RETURN.
    ENDIF.
    CALL FUNCTION 'JOB_OPEN' EXPORTING jobname = iv_job IMPORTING jobcount = lv_num EXCEPTIONS OTHERS = 1.
    IF sy-subrc <> 0.
      rv_texto = |{ iv_job }: JOB_OPEN falhou|.
      RETURN.
    ENDIF.
    SUBMIT zaig_kpi_agregar WITH p_dias = iv_dias VIA JOB iv_job NUMBER lv_num AND RETURN.
    lv_pd = iv_dias_per.
    lv_ph = iv_horas_per.
    lv_dt = iv_data.
    lv_hr = iv_hora.
    CALL FUNCTION 'JOB_CLOSE'
      EXPORTING jobcount = lv_num jobname = iv_job sdlstrtdt = lv_dt sdlstrttm = lv_hr
                prddays = lv_pd prdhours = lv_ph
      EXCEPTIONS OTHERS = 1.
    rv_texto = COND #( WHEN sy-subrc = 0 THEN |{ iv_job } { lv_num }: agendado a partir de { iv_data DATE = ISO } { iv_hora TIME = ISO }|
                       ELSE |{ iv_job }: JOB_CLOSE falhou ({ sy-subrc })| ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    out->write( |ZAIG_KPI_DIA: { zcl_aig_kpi_agregar=>recalcular( 35 ) } linha(s) recalculadas nos ultimos 35 dias| ).
    COMMIT WORK.
    out->write( agendar( iv_job = 'ZAIG_KPI_DIA' iv_dias = 35 iv_data = CONV d( sy-datum + 1 ) iv_hora = '003000' iv_dias_per = 1 ) ).
    out->write( agendar( iv_job = 'ZAIG_KPI_HORA' iv_dias = 2 iv_data = sy-datum iv_hora = CONV t( sy-uzeit + 300 ) iv_horas_per = 1 ) ).
  ENDMETHOD.
ENDCLASS.

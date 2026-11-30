CLASS zcl_aig_sem_rievo DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (plano da nota 9, F0): tira RIEVO dos nomes do produto. RIEVO e so o ambiente de teste.
* Copia os dados das tabelas do primeiro Raio-X para as tabelas ZAIG, troca os nomes antigos nos alvos dos perfis
* da porta e passa o job da coleta para o programa novo. Pode rodar de novo (MODIFY: so acerta o que falta).
* Os objetos antigos ficam: apagar pede o OK do Renato (docs/SEM_RIEVO.md).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_sem_rievo IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " 1. Os dados
    DATA lt_ach TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    SELECT * FROM zrievo_achado INTO CORRESPONDING FIELDS OF TABLE @lt_ach.
    MODIFY zaig_rx_achado FROM TABLE @lt_ach.
    out->write( |ZRIEVO_ACHADO -> ZAIG_RX_ACHADO: { lines( lt_ach ) } linha(s)| ).
    FREE lt_ach.

    DATA lt_perf TYPE STANDARD TABLE OF zaig_rx_perfil WITH EMPTY KEY.
    SELECT * FROM zrievo_perfil INTO CORRESPONDING FIELDS OF TABLE @lt_perf.
    MODIFY zaig_rx_perfil FROM TABLE @lt_perf.
    out->write( |ZRIEVO_PERFIL -> ZAIG_RX_PERFIL: { lines( lt_perf ) } linha(s)| ).
    FREE lt_perf.

    DATA lt_lic TYPE STANDARD TABLE OF zaig_licenca WITH EMPTY KEY.
    SELECT * FROM zrievo_licenca INTO CORRESPONDING FIELDS OF TABLE @lt_lic.
    MODIFY zaig_licenca FROM TABLE @lt_lic.
    out->write( |ZRIEVO_LICENCA -> ZAIG_LICENCA: { lines( lt_lic ) } linha(s)| ).
    COMMIT WORK.

    " 2. Os alvos dos perfis da porta (o Investigador le as tabelas pelo nome)
    SELECT * FROM zaig_permis WHERE alvos LIKE '%ZRIEVO%' INTO TABLE @DATA(lt_perm).
    LOOP AT lt_perm ASSIGNING FIELD-SYMBOL(<p>).
      REPLACE ALL OCCURRENCES OF `ZRIEVO_ACHADO` IN <p>-alvos WITH `ZAIG_RX_ACHADO`.
      REPLACE ALL OCCURRENCES OF `ZRIEVO_PERFIL` IN <p>-alvos WITH `ZAIG_RX_PERFIL`.
      REPLACE ALL OCCURRENCES OF `ZRIEVO_LICENCA` IN <p>-alvos WITH `ZAIG_LICENCA`.
    ENDLOOP.
    MODIFY zaig_permis FROM TABLE @lt_perm.
    COMMIT WORK.
    out->write( |Perfis da porta com o nome novo das tabelas: { lines( lt_perm ) } linha(s)| ).

    " 3. O job da coleta: tira os agendados do programa antigo (o novo e agendado pela ZCL_AIG_RX_COLETA)
    SELECT jobname, jobcount FROM tbtco
           WHERE jobname LIKE 'ZRIEVO%' AND ( status = 'S' OR status = 'P' )
           INTO TABLE @DATA(lt_jobs).
    LOOP AT lt_jobs INTO DATA(ls_job).
      CALL FUNCTION 'BP_JOB_DELETE'
        EXPORTING jobname = ls_job-jobname jobcount = ls_job-jobcount forcedmode = 'X'
        EXCEPTIONS OTHERS = 1.
      out->write( |Job antigo { ls_job-jobname }/{ ls_job-jobcount } desagendado: { COND string( WHEN sy-subrc = 0 THEN `ok` ELSE |erro { sy-subrc }| ) }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

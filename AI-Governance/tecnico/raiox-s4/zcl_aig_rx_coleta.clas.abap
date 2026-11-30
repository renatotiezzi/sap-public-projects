CLASS zcl_aig_rx_coleta DEFINITION PUBLIC FINAL CREATE PUBLIC.
* A coleta do Raio-X: roda o motor hora a hora e grava os achados em ZAIG_RX_ACHADO.
* Da memoria alem das ~48 h da estatistica e tira o motor do caminho da tela.
* So le e grava a tabela propria: nao bloqueia, nao alerta, nao muda configuracao.
* Rodar pelo ADT (classrun): agenda o job de hora em hora e a carga inicial do perfil (R17), uma vez.
* Desde 15/11/2026 grava tambem o perfil de cada usuario por hora (ZAIG_RX_PERFIL), a linha de base da R17.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_job      TYPE btcjob VALUE 'ZAIG_RX_COLETA'.
    CONSTANTS c_job_ini  TYPE btcjob VALUE 'ZAIG_RX_COLETA_INI'.
    CONSTANTS c_job_perf TYPE btcjob VALUE 'ZAIG_RX_PERFIL_INI'.
    CONSTANTS c_programa TYPE syrepid VALUE 'ZAIG_RX_COLETA'.
    "! Por quantos dias os achados ficam gravados (decisao de 13/11/2026)
    CONSTANTS c_dias_guarda TYPE i VALUE 30.
    "! Coleta uma hora fechada (dia e hora de inicio); grava de novo se ja existir
    CLASS-METHODS coletar_hora
      IMPORTING iv_dia        TYPE d
                iv_hora       TYPE t
      RETURNING VALUE(rv_qtd) TYPE i.
    "! Coleta as ultimas N horas fechadas, da mais velha para a mais nova
    CLASS-METHODS coletar_ultimas
      IMPORTING iv_horas      TYPE i DEFAULT 1
      RETURNING VALUE(rv_qtd) TYPE i.
    "! So o perfil (linha de base da R17) das ultimas N horas fechadas, sem regravar os achados.
    "! A carga inicial: a estatistica guarda cerca de 48 h; a hora sem estatistica fica de fora.
    CLASS-METHODS coletar_perfil_ultimas
      IMPORTING iv_horas      TYPE i DEFAULT 46
      RETURNING VALUE(rv_qtd) TYPE i.
    "! Grava o perfil de uma hora (apaga e grava de novo); perfil vazio nao apaga o que ja existe
    CLASS-METHODS gravar_perfil
      IMPORTING iv_dia        TYPE d
                iv_hora       TYPE t
                it_perfil     TYPE zcl_aig_rx_regras=>ty_t_perfil
      RETURNING VALUE(rv_qtd) TYPE i.
  PRIVATE SECTION.
    CLASS-METHODS agendar
      IMPORTING iv_job        TYPE btcjob
                iv_horas      TYPE i
                iv_periodico  TYPE abap_bool
                iv_perfil     TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rv_msg) TYPE string.
ENDCLASS.

CLASS zcl_aig_rx_coleta IMPLEMENTATION.
  METHOD coletar_hora.
    DATA lt_a   TYPE zcl_aig_rx_regras=>ty_t_achados.
    DATA lt_db  TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    DATA lv_h0  TYPE t.
    DATA lv_h1  TYPE t.
    DATA lv_ts  TYPE timestampl.
    lv_h0 = iv_hora(2) && '0000'.
    lv_h1 = iv_hora(2) && '5959'.
    DATA lt_perfil TYPE zcl_aig_rx_regras=>ty_t_perfil.
    zcl_aig_rx_regras=>executar( EXPORTING iv_de = iv_dia iv_hora_de = lv_h0 iv_ate = iv_dia iv_hora_ate = lv_h1
                               IMPORTING et_achados = lt_a et_perfil = lt_perfil ).
    " A L19 (EF dos oito objetos, CA12): o registro do produto mexido por fora, pelo log de tabela do SAP
    TRY.
        DATA lt_l19 TYPE zcl_aig_rx_regras=>ty_t_achados.
        CALL METHOD ('ZCL_AIG_OBJ_VIGIA')=>('ACHADOS') EXPORTING iv_dia = iv_dia iv_de = lv_h0 iv_ate = lv_h1
          RECEIVING rt = lt_l19.
        APPEND LINES OF lt_l19 TO lt_a.
      CATCH cx_root.
        CLEAR lt_l19.
    ENDTRY.
    gravar_perfil( iv_dia = iv_dia iv_hora = lv_h0 it_perfil = lt_perfil ).
    GET TIME STAMP FIELD lv_ts.
    LOOP AT lt_a INTO DATA(ls_a).
      READ TABLE lt_db ASSIGNING FIELD-SYMBOL(<d>)
           WITH KEY regra = ls_a-regra usuario = ls_a-usuario ip = ls_a-ip.
      IF sy-subrc = 0.
        <d>-qtd = <d>-qtd + ls_a-qtd.
        IF ls_a-primeiro < <d>-primeiro AND ls_a-primeiro IS NOT INITIAL.
          <d>-primeiro = ls_a-primeiro.
        ENDIF.
        IF ls_a-ultimo > <d>-ultimo.
          <d>-ultimo = ls_a-ultimo.
        ENDIF.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( client = sy-mandt dia = iv_dia hora = lv_h0
                      regra = ls_a-regra usuario = ls_a-usuario ip = ls_a-ip
                      nome = ls_a-nome gravidade = ls_a-gravidade qtd = ls_a-qtd
                      primeiro = ls_a-primeiro ultimo = ls_a-ultimo terminal = ls_a-terminal
                      eventos = ls_a-eventos detalhe = ls_a-detalhe
                      coletado_em = lv_ts coletado_por = sy-uname ) TO lt_db.
    ENDLOOP.
    rv_qtd = lines( lt_db ).
    " A marca da hora coletada (regra OK): a tela sabe que esta hora vem do gravado, mesmo sem achado
    APPEND VALUE #( client = sy-mandt dia = iv_dia hora = lv_h0 regra = 'OK' usuario = '(coleta)'
                    nome = 'Coleta da hora feita' qtd = rv_qtd
                    coletado_em = lv_ts coletado_por = sy-uname ) TO lt_db.
    DELETE FROM zaig_rx_achado WHERE dia = @iv_dia AND hora = @lv_h0.
    INSERT zaig_rx_achado FROM TABLE @lt_db.
    COMMIT WORK.
  ENDMETHOD.

  METHOD coletar_ultimas.
    DATA lv_ts  TYPE timestamp.
    DATA lv_dia TYPE d.
    DATA lv_h   TYPE t.
    DATA lv_n   TYPE i.
    " Sem licenca valida, nao coleta (18/11/2026)
    DATA(ls_lic) = zcl_aig_licenca=>conferir( ).
    IF ls_lic-valida = abap_false.
      MESSAGE |Monitor MCP sem licenca: { ls_lic-motivo }| TYPE 'S'.
      RETURN.
    ENDIF.
    " A guarda dos achados saiu daqui (EF dos oito objetos, 25/11): a retencao e a do cliente, pelo job ZAIG_LIMPEZA
    DATA(lv_lim_perfil) = CONV d( sy-datum - zcl_aig_rx_regras=>c_dias_perfil ).
    DELETE FROM zaig_rx_perfil WHERE dia < @lv_lim_perfil.
    COMMIT WORK.
    lv_n = iv_horas.
    WHILE lv_n > 0.
      " A hora fechada de N horas atras, na hora do sistema
      GET TIME STAMP FIELD lv_ts.
      lv_ts = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = lv_n * 3600 ).
      CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_dia TIME lv_h.
      rv_qtd = rv_qtd + coletar_hora( iv_dia = lv_dia iv_hora = lv_h ).
      lv_n = lv_n - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD gravar_perfil.
    DATA lt_db TYPE STANDARD TABLE OF zaig_rx_perfil WITH EMPTY KEY.
    IF it_perfil IS INITIAL.
      RETURN.
    ENDIF.
    LOOP AT it_perfil INTO DATA(ls_p).
      APPEND VALUE #( client = sy-mandt dia = iv_dia hora = iv_hora usuario = ls_p-usuario
                      tipo = ls_p-tipo item = ls_p-item qtd = ls_p-qtd ip = ls_p-ip ) TO lt_db.
    ENDLOOP.
    DELETE FROM zaig_rx_perfil WHERE dia = @iv_dia AND hora = @iv_hora.
    INSERT zaig_rx_perfil FROM TABLE @lt_db ACCEPTING DUPLICATE KEYS.
    COMMIT WORK.
    rv_qtd = lines( lt_db ).
  ENDMETHOD.

  METHOD coletar_perfil_ultimas.
    DATA lv_ts     TYPE timestamp.
    DATA lv_dia    TYPE d.
    DATA lv_h      TYPE t.
    DATA lv_h0     TYPE t.
    DATA lv_h1     TYPE t.
    DATA lv_regs   TYPE i.
    DATA lt_a      TYPE zcl_aig_rx_regras=>ty_t_achados.
    DATA lt_perfil TYPE zcl_aig_rx_regras=>ty_t_perfil.
    DATA lv_n      TYPE i.
    DATA(ls_lic) = zcl_aig_licenca=>conferir( ).
    IF ls_lic-valida = abap_false.
      MESSAGE |Monitor MCP sem licenca: { ls_lic-motivo }| TYPE 'S'.
      RETURN.
    ENDIF.
    lv_n = iv_horas.
    WHILE lv_n > 0.
      GET TIME STAMP FIELD lv_ts.
      lv_ts = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = lv_n * 3600 ).
      CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_dia TIME lv_h.
      lv_h0 = lv_h(2) && '0000'.
      lv_h1 = lv_h(2) && '5959'.
      zcl_aig_rx_regras=>analisar_estatistica( EXPORTING iv_de = lv_dia iv_hora_de = lv_h0 iv_ate = lv_dia iv_hora_ate = lv_h1
                                             IMPORTING ev_registros = lv_regs et_achados = lt_a et_perfil = lt_perfil ).
      IF lv_regs > 0.
        rv_qtd = rv_qtd + gravar_perfil( iv_dia = lv_dia iv_hora = lv_h0 it_perfil = lt_perfil ).
      ENDIF.
      lv_n = lv_n - 1.
    ENDWHILE.
  ENDMETHOD.

  METHOD agendar.
    DATA lv_num  TYPE btcjobcnt.
    DATA lv_dia  TYPE d.
    DATA lv_hora TYPE t.
    IF iv_periodico = abap_true.
      SELECT COUNT(*) FROM tbtco
             WHERE jobname = @iv_job AND ( status = 'S' OR status = 'R' OR status = 'Y' OR status = 'P' )
             INTO @DATA(lv_ja).
      IF lv_ja > 0.
        rv_msg = |{ iv_job }: ja agendado|.
        RETURN.
      ENDIF.
    ENDIF.
    CALL FUNCTION 'JOB_OPEN'
      EXPORTING
        jobname          = iv_job
      IMPORTING
        jobcount         = lv_num
      EXCEPTIONS
        OTHERS           = 1.
    IF sy-subrc <> 0.
      rv_msg = |{ iv_job }: JOB_OPEN falhou ({ sy-subrc })|.
      RETURN.
    ENDIF.
    SUBMIT (c_programa) WITH p_horas = iv_horas WITH p_perfil = iv_perfil
           VIA JOB iv_job NUMBER lv_num AND RETURN.
    IF iv_periodico = abap_true.
      " Toda hora, aos 5 minutos: a hora anterior ja fechou e a estatistica ja foi gravada
      lv_dia  = sy-datum.
      lv_hora = sy-uzeit(2) && '0500'.
      lv_hora = lv_hora + 3600.
      IF lv_hora < sy-uzeit.
        lv_dia = lv_dia + 1.
      ENDIF.
      CALL FUNCTION 'JOB_CLOSE'
        EXPORTING
          jobname   = iv_job
          jobcount  = lv_num
          sdlstrtdt = lv_dia
          sdlstrttm = lv_hora
          prdhours  = 1
        EXCEPTIONS
          OTHERS    = 1.
    ELSE.
      CALL FUNCTION 'JOB_CLOSE'
        EXPORTING
          jobname   = iv_job
          jobcount  = lv_num
          strtimmed = abap_true
        EXCEPTIONS
          OTHERS    = 1.
    ENDIF.
    IF sy-subrc <> 0.
      rv_msg = |{ iv_job } { lv_num }: JOB_CLOSE falhou ({ sy-subrc })|.
    ELSE.
      rv_msg = |{ iv_job } { lv_num }: { COND #( WHEN iv_periodico = abap_true THEN |de hora em hora, a partir de { lv_dia DATE = ISO } { lv_hora TIME = ISO }| ELSE `agora` ) }|.
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    out->write( agendar( iv_job = c_job iv_horas = 1 iv_periodico = abap_true ) ).
    " A carga inicial do perfil (15/11/2026): as horas que a estatistica ainda guarda, sem regravar os achados
    out->write( agendar( iv_job = c_job_perf iv_horas = 46 iv_periodico = abap_false iv_perfil = abap_true ) ).
  ENDMETHOD.
ENDCLASS.

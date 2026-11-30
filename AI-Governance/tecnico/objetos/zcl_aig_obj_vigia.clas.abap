CLASS zcl_aig_obj_vigia DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, CA12; a decisao da integridade da evidencia):
* a regra L19 do Raio-X, "o registro do produto mexido por fora". Le o log de alteracao de tabela do SAP (DBTABLOG)
* da ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO e acha o que o produto nunca faz:
*   - apagar linha fora do job de retencao (ZAIG_LIMPEZA);
*   - alterar o fato, o achado ou a evidencia (a evidencia so inclui: validar e congelar sao linhas novas);
*   - alterar a chamada depois de gravada (o produto so completa o humano no mesmo instante da inclusao);
*   - qualquer mudanca por transacao de manutencao (SE16N, SM30...).
* E o que tira o rastro (EF 1.2, a decisao do registro): a gravacao de mudancas desligada numa das quatro tabelas
* (DD09L) ou no parametro rec/client, o log de tabela limpo (uma hora com chamadas e sem log) e o programa que
* apaga o log (RSTBPDEL) agendado.
* A coleta do Raio-X (ZCL_AIG_RX_COLETA) chama ACHADOS a cada hora; o achado vai para a ZAIG_RX_ACHADO.
  PUBLIC SECTION.
    CONSTANTS c_regra TYPE c LENGTH 3 VALUE 'L19'.
    TYPES: BEGIN OF ty_log,
             logdate  TYPE d,
             logtime  TYPE t,
             tabname  TYPE tabname,
             logkey   TYPE c LENGTH 250,
             username TYPE syuname,
             tcode    TYPE sytcode,
             progname TYPE progname,
             optype   TYPE c LENGTH 1,
           END OF ty_log,
           ty_t_log TYPE STANDARD TABLE OF ty_log WITH EMPTY KEY.
    "! Os achados L19 de uma hora (o formato da coleta do Raio-X)
    CLASS-METHODS achados
      IMPORTING iv_dia      TYPE d
                iv_de       TYPE t
                iv_ate      TYPE t
      RETURNING VALUE(rt)   TYPE zcl_aig_rx_regras=>ty_t_achados.
    "! O que tira o rastro: a gravacao desligada, o log limpo e o RSTBPDEL
    CLASS-METHODS rastro
      IMPORTING iv_dia      TYPE d
      RETURNING VALUE(rt)   TYPE zcl_aig_rx_regras=>ty_t_achados.
    "! O nucleo puro: das linhas do log, as que sao mexida por fora (o teste)
    CLASS-METHODS por_fora
      IMPORTING it_log      TYPE ty_t_log
      RETURNING VALUE(rt)   TYPE ty_t_log.
ENDCLASS.



CLASS zcl_aig_obj_vigia IMPLEMENTATION.

  METHOD por_fora.
    LOOP AT it_log INTO DATA(ls).
      DATA(lv_fora) = abap_false.
      IF ls-tcode IS NOT INITIAL AND ls-progname <> 'ZAIG_LIMPEZA'.
        lv_fora = abap_true.
      ELSEIF ls-optype = 'D' AND ls-progname <> 'ZAIG_LIMPEZA'.
        lv_fora = abap_true.
      ELSEIF ls-optype = 'U' AND ls-tabname <> 'ZAIG_CHAMADA'.
        lv_fora = abap_true.
      ELSEIF ls-optype = 'U' AND ls-tabname = 'ZAIG_CHAMADA'.
        " O produto completa o humano no mesmo instante da inclusao; depois disso, nunca altera
        lv_fora = abap_true.
        LOOP AT it_log INTO DATA(ls_i) WHERE tabname = ls-tabname AND logkey = ls-logkey AND optype = 'I'
                                         AND logdate = ls-logdate.
          IF abs( ls-logtime - ls_i-logtime ) <= 2.
            lv_fora = abap_false.
            EXIT.
          ENDIF.
        ENDLOOP.
      ENDIF.
      IF lv_fora = abap_true.
        APPEND ls TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD achados.
    DATA lt_log TYPE ty_t_log.
    " A janela da hora, mais um minuto antes para achar a inclusao de uma alteracao da virada da hora
    DATA(lv_de) = COND t( WHEN iv_de >= '000100' THEN iv_de - 60 ELSE iv_de ).
    SELECT logdate, logtime, tabname, logkey, username, tcode, progname, optype FROM dbtablog
      WHERE logdate = @iv_dia AND logtime BETWEEN @lv_de AND @iv_ate
        AND tabname IN ('ZAIG_EVID','ZAIG_CHAMADA','ZAIG_CH_FATO','ZAIG_CH_ACHADO')
      INTO CORRESPONDING FIELDS OF TABLE @lt_log.
    DATA(lt_fora) = por_fora( lt_log ).
    DELETE lt_fora WHERE logtime < iv_de.
    " Um achado por usuario: as tabelas, o que fez e por onde
    SORT lt_fora BY username tabname logdate logtime.
    DATA ls_a TYPE zcl_aig_rx_regras=>ty_achado.
    LOOP AT lt_fora INTO DATA(ls) GROUP BY ls-username INTO DATA(lv_usr).
      CLEAR ls_a.
      DATA lt_txt TYPE string_table.
      CLEAR lt_txt.
      LOOP AT GROUP lv_usr INTO DATA(lm).
        ls_a-qtd = ls_a-qtd + 1.
        DATA(lv_quando) = |{ lm-logdate }{ lm-logtime }|.
        IF ls_a-primeiro IS INITIAL OR lv_quando < ls_a-primeiro.
          ls_a-primeiro = lv_quando.
        ENDIF.
        IF lv_quando > ls_a-ultimo.
          ls_a-ultimo = lv_quando.
        ENDIF.
        DATA(lv_o) = SWITCH string( lm-optype WHEN 'D' THEN `apagou` WHEN 'U' THEN `alterou` ELSE `incluiu` ).
        DATA(lv_t) = |{ lm-tabname } { lv_o }{ COND string( WHEN lm-tcode IS NOT INITIAL THEN | pela { lm-tcode }| ) }|.
        IF NOT line_exists( lt_txt[ table_line = lv_t ] ).
          APPEND lv_t TO lt_txt.
        ENDIF.
      ENDLOOP.
      ls_a-regra     = c_regra.
      ls_a-usuario   = lv_usr.
      ls_a-nome      = 'Registro do produto mexido por fora'.
      ls_a-gravidade = 'CRITICA'.
      ls_a-eventos   = 'DBTABLOG'.
      ls_a-detalhe   = |{ ls_a-qtd } mudanca(s) fora da classe do produto: { concat_lines_of( table = lt_txt sep = `; ` ) }|.
      APPEND ls_a TO rt.
    ENDLOOP.
    APPEND LINES OF rastro( iv_dia ) TO rt.
  ENDMETHOD.

  METHOD rastro.
    DATA ls_a TYPE zcl_aig_rx_regras=>ty_achado.
    ls_a-regra = c_regra.
    ls_a-gravidade = 'CRITICA'.
    ls_a-qtd = 1.
    " 1. A gravacao de mudancas desligada numa das quatro tabelas
    SELECT tabname, protokoll, as4user, as4date, as4time FROM dd09l
      WHERE tabname IN ('ZAIG_EVID','ZAIG_CHAMADA','ZAIG_CH_FATO','ZAIG_CH_ACHADO') AND as4local = 'A'
      INTO TABLE @DATA(lt_t).
    LOOP AT lt_t INTO DATA(ls_t) WHERE protokoll = abap_false.
      APPEND VALUE #( BASE ls_a usuario = ls_t-as4user nome = 'Gravacao de mudancas desligada'
                      eventos = 'DD09L' primeiro = |{ ls_t-as4date }{ ls_t-as4time }|
                      detalhe = |O log de tabela da { ls_t-tabname } foi desligado (configuracoes tecnicas): o registro do produto pode mudar sem rastro.| ) TO rt.
    ENDLOOP.
    " 2. O parametro do sistema que liga o log de tabela
    DATA lv_rec TYPE string.
    TRY.
        CALL METHOD ('CL_SPFL_PROFILE_PARAMETER')=>('GET_VALUE') EXPORTING name = 'rec/client' IMPORTING value = lv_rec.
      CATCH cx_root.
        lv_rec = `?`.
    ENDTRY.
    lv_rec = to_upper( condense( lv_rec ) ).
    IF lv_rec <> `?` AND lv_rec NS 'ALL' AND lv_rec NS sy-mandt.
      APPEND VALUE #( BASE ls_a usuario = '(sistema)' nome = 'Log de tabela desligado no sistema' eventos = 'rec/client'
                      detalhe = |O parametro rec/client esta "{ lv_rec }" e nao inclui o mandante { sy-mandt }: o log de tabela nao grava.| ) TO rt.
    ENDIF.
    " 3. O log limpo: uma hora com chamadas gravadas e sem nenhuma linha no log, depois que o log foi ligado
    READ TABLE lt_t INTO DATA(ls_ch) WITH KEY tabname = 'ZAIG_CHAMADA'.
    IF sy-subrc = 0 AND ls_ch-protokoll = abap_true.
      DATA(lv_de) = CONV d( iv_dia - 1 ).
      SELECT dia, hora FROM zaig_chamada WHERE dia >= @lv_de AND dia <= @iv_dia INTO TABLE @DATA(lt_c).
      SELECT logdate, logtime FROM dbtablog WHERE tabname = 'ZAIG_CHAMADA' AND logdate >= @lv_de AND logdate <= @iv_dia
        INTO TABLE @DATA(lt_l).
      DATA lt_h TYPE STANDARD TABLE OF string WITH EMPTY KEY.
      LOOP AT lt_c INTO DATA(ls_c).
        " So as horas inteiras depois de o log ser ligado
        IF ls_c-dia < ls_ch-as4date OR ( ls_c-dia = ls_ch-as4date AND ls_c-hora(2) <= ls_ch-as4time(2) ).
          CONTINUE.
        ENDIF.
        DATA(lv_h) = |{ ls_c-dia }{ ls_c-hora(2) }|.
        IF line_exists( lt_h[ table_line = lv_h ] ).
          CONTINUE.
        ENDIF.
        DATA(lv_tem) = abap_false.
        LOOP AT lt_l INTO DATA(ls_l) WHERE logdate = ls_c-dia.
          IF ls_l-logtime(2) = ls_c-hora(2).
            lv_tem = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_tem = abap_false.
          APPEND lv_h TO lt_h.
        ENDIF.
      ENDLOOP.
      IF lt_h IS NOT INITIAL.
        APPEND VALUE #( BASE ls_a usuario = '(sistema)' nome = 'Log de tabela limpo' eventos = 'DBTABLOG' qtd = lines( lt_h )
                        detalhe = |{ lines( lt_h ) } hora(s) com chamadas gravadas e sem nenhuma linha no log de tabela: o log foi limpo ou parou.| ) TO rt.
      ENDIF.
    ENDIF.
    " 4. O programa que apaga o log de tabela, rodado ou agendado no dia
    SELECT jobname, sdluname, authcknam, sdldate FROM tbtcp WHERE progname = 'RSTBPDEL' AND sdldate = @iv_dia
      INTO TABLE @DATA(lt_j).
    LOOP AT lt_j INTO DATA(ls_j).
      APPEND VALUE #( BASE ls_a usuario = ls_j-sdluname nome = 'O log de tabela apagado (RSTBPDEL)' eventos = 'TBTCP'
                      detalhe = |O job { ls_j-jobname } roda o RSTBPDEL, que apaga o log de tabela (usuario do passo { ls_j-authcknam }).| ) TO rt.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

REPORT zrievo_raiox_coleta.
* A coleta do Raio-X em job: grava em ZRIEVO_ACHADO os achados das ultimas P_HORAS horas fechadas,
* e em ZRIEVO_PERFIL o perfil de cada usuario por hora (a linha de base da R17).
* O job ZRIEVO_RAIOX_COLETA roda de hora em hora com P_HORAS = 1. So le e grava as tabelas proprias.
* P_PERFIL: so o perfil, sem regravar os achados (a carga inicial da linha de base).
PARAMETERS p_horas TYPE i DEFAULT 1.
PARAMETERS p_perfil AS CHECKBOX DEFAULT ' '.

START-OF-SELECTION.
  IF p_perfil = 'X'.
    DATA(lv_linhas) = zcl_rievo_raiox_coleta=>coletar_perfil_ultimas( p_horas ).
    WRITE: / 'RIEVO Raio-X - perfil:', p_horas, 'hora(s) fechada(s),', lv_linhas, 'linha(s) gravada(s) em ZRIEVO_PERFIL'.
  ELSE.
    DATA(lv_qtd) = zcl_rievo_raiox_coleta=>coletar_ultimas( p_horas ).
    WRITE: / 'RIEVO Raio-X - coleta:', p_horas, 'hora(s) fechada(s),', lv_qtd, 'achado(s) gravado(s) em ZRIEVO_ACHADO'.
    " O aviso do que e novo e da coleta parada (23/11/2026); desligado por padrao
    TRY.
        DATA(lt_aviso) = zcl_aig_rx_vigia=>avisar( ).
        LOOP AT lt_aviso INTO DATA(lv_aviso).
          WRITE: / lv_aviso.
        ENDLOOP.
      CATCH cx_root INTO DATA(lx_aviso).
        DATA(lv_erro) = lx_aviso->get_text( ).
        WRITE: / 'Aviso: falhou,', lv_erro.
    ENDTRY.
  ENDIF.
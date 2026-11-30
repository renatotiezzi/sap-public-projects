CLASS zcl_aig_rg_prova_simular DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md, RF07 e CA06): simular no historico confere com o banco.
* O motor roda a P11 (teto de linhas) com o teto de 3 sobre as chamadas dos ultimos 7 dias, sem efeito e sem gravar
* ("teria pegado X chamadas de Y IAs"), e uma consulta direta na ZAIG_CHAMADA conta o mesmo: tools/call de uma IA
* cadastrada pedindo mais de 3 linhas. Os dois numeros tem de bater. A regra do momento DEPOIS (P07) nao simula.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_prova_simular IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(ls) = zcl_aig_regras=>simular_historico( iv_regra = 'P11' iv_dias = 7 iv_params = `LINHAS=3` ).
    DATA(lv_desde) = CONV d( sy-datum - 6 ).
    SELECT COUNT(*) FROM zaig_chamada
      WHERE dia >= @lv_desde AND metodo = 'tools/call' AND agente_id <> ' ' AND linhas > 3
      INTO @DATA(lv_banco).
    SELECT COUNT( DISTINCT agente_id ) FROM zaig_chamada
      WHERE dia >= @lv_desde AND metodo = 'tools/call' AND agente_id <> ' ' AND linhas > 3
      INTO @DATA(lv_ias).
    out->write( |P11 com LINHAS=3, 7 dias: o motor teria pegado { ls-pegas } de { ls-chamadas } chamadas, de { ls-ias } IAs.| ).
    out->write( |A consulta direta na ZAIG_CHAMADA: { lv_banco } chamadas, de { lv_ias } IAs.| ).
    out->write( COND string( WHEN ls-pegas = lv_banco AND ls-ias = lv_ias THEN `Bate.` ELSE `NAO BATE.` ) ).
    DATA(ls_d) = zcl_aig_regras=>simular_historico( iv_regra = 'P07' iv_dias = 7 ).
    out->write( |P07 (momento DEPOIS): { ls_d-aviso }| ).
  ENDMETHOD.
ENDCLASS.

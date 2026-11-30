CLASS zcl_aig_grav_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026: a prova da gravidade pela pior janela de 24 h corridas (MATRIZ 1.4).
* 1. A janela com dados fabricados: 15 pontos e, 30 horas depois, 3 (a PROVA-DENTRO em dias de P02) dao 15;
*    18 e, 15 horas depois, 12 (a PROVA-FORA-SIST) dao 30.
* 2. Os casos abertos: so le. Mostra o acumulado, a pior janela e a gravidade que a regra nova da. Nao grava nada.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_grav_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_t0 TYPE timestampl VALUE '20261126163400'.
    DATA(lt_a) = VALUE zcl_aig_objetos=>ty_t_momento(
      ( momento = lv_t0 pontos = 15 )
      ( momento = cl_abap_tstmp=>add( tstmp = lv_t0 secs = 30 * 3600 ) pontos = 3 ) ).
    DATA(lt_b) = VALUE zcl_aig_objetos=>ty_t_momento(
      ( momento = lv_t0 pontos = 18 )
      ( momento = cl_abap_tstmp=>add( tstmp = lv_t0 secs = 15 * 3600 ) pontos = 12 ) ).
    DATA(lv_a) = zcl_aig_objetos=>calc_pior_janela( lt_a ).
    DATA(lv_b) = zcl_aig_objetos=>calc_pior_janela( lt_b ).
    out->write( |Janela, 15 e 3 com 30 h entre eles: { lv_a } (esperado 15) { COND string( WHEN lv_a = 15 THEN `OK` ELSE `FALHOU` ) }| ).
    out->write( |Janela, 18 e 12 com 15 h entre eles: { lv_b } (esperado 30) { COND string( WHEN lv_b = 30 THEN `OK` ELSE `FALHOU` ) }| ).

    SELECT caso_id, agente_id, gravidade, pontos, limiar FROM zaig_caso WHERE estado <> 'F' INTO TABLE @DATA(lt_caso).
    LOOP AT lt_caso INTO DATA(ls_c).
      DATA lt_m TYPE zcl_aig_objetos=>ty_t_momento.
      CLEAR lt_m.
      SELECT momento, pontos FROM zaig_caso_ach WHERE caso_id = @ls_c-caso_id INTO CORRESPONDING FIELDS OF TABLE @lt_m.
      DATA(lv_pior) = zcl_aig_objetos=>calc_pior_janela( lt_m ).
      DATA(lv_nova) = zcl_aig_objetos=>calc_gravidade_caso( iv_pontos = lv_pior iv_limiar = ls_c-limiar ).
      out->write( |{ ls_c-agente_id }: acumulado { ls_c-pontos }, pior janela de 24 h { lv_pior }, gravidade hoje { ls_c-gravidade }, pela regra nova { lv_nova }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

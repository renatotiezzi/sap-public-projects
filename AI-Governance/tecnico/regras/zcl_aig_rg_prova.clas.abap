CLASS zcl_aig_rg_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: a prova das regras (F9 no Eclipse).
* Prepara as IAs de prova do atacante (reativa a IA curiosa) e roda o modo REGRAS do ZCL_AIG_AG_ATACANTE:
* cada tentativa passa pela porta de verdade e cai na regra certa (P06, P08, P10, P04, P02 alerta, P16, P18).
* No fim, o que o registro (ZAIG_CHAMADA-REGRA) e os riscos (ZAIG_RG_RISCO) guardaram hoje, por regra.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_rg_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    zcl_aig_ag_atacante=>preparar( ).
    out->write( |Prova das regras de governança: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO } (sistema { zcl_aig_politica=>sistema_atual( ) })| ).
    SELECT regra_id FROM zaig_rg_est WHERE ligada = 'X' ORDER BY regra_id INTO TABLE @DATA(lt_lig).
    out->write( |Regras ligadas: { REDUCE string( INIT s = `` FOR l IN lt_lig NEXT s = s && COND string( WHEN s IS NOT INITIAL THEN `, ` ) && l-regra_id ) }| ).
    DATA(lt) = zcl_aig_ag_atacante=>atacar( 'REGRAS' ).
    DATA lv_falhas TYPE i.
    LOOP AT lt INTO DATA(ls).
      IF ls-ok = abap_false.
        lv_falhas = lv_falhas + 1.
      ENDIF.
      out->write( |{ COND string( WHEN ls-ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { ls-agente }: { ls-o_que } -> esperava { ls-esperava }, veio { ls-veio }| ).
    ENDLOOP.
    out->write( |{ lines( lt ) } tentativas, { lv_falhas } fora do esperado.| ).

    out->write( `O registro de hoje, por regra (as IAs de prova):` ).
    SELECT regra, resultado, motivo, COUNT(*) AS n FROM zaig_chamada
      WHERE dia = @sy-datum AND agente_id LIKE 'PROVA-%' AND regra <> ' '
      GROUP BY regra, resultado, motivo ORDER BY regra INTO TABLE @DATA(lt_reg).
    LOOP AT lt_reg INTO DATA(ls_reg).
      out->write( |  { ls_reg-regra } { ls_reg-resultado } { ls_reg-motivo }: { ls_reg-n }| ).
    ENDLOOP.
    out->write( `Os riscos de hoje (alerta que não barrou, ou suspensão):` ).
    SELECT agente_id, regra_id, vezes, texto FROM zaig_rg_risco WHERE dia = @sy-datum ORDER BY regra_id, agente_id
      INTO TABLE @DATA(lt_risco).
    LOOP AT lt_risco INTO DATA(ls_r).
      out->write( |  { ls_r-regra_id } { ls_r-agente_id } x{ ls_r-vezes }: { ls_r-texto }| ).
    ENDLOOP.
    SELECT SINGLE estado, motivo FROM zaig_agente WHERE agente_id = 'PROVA-CURIOSA' INTO @DATA(ls_ag).
    out->write( |PROVA-CURIOSA agora: estado { ls_ag-estado } ({ ls_ag-motivo })| ).
  ENDMETHOD.
ENDCLASS.

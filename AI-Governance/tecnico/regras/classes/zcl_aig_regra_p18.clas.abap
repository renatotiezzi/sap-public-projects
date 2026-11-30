CLASS zcl_aig_regra_p18 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P18 Quem insiste é suspenso (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.
    METHODS momento REDEFINITION.
    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p18 IMPLEMENTATION.
  METHOD id.
    rv = 'P18'.
  ENDMETHOD.

  METHOD momento.
    rv = zcl_aig_rg_contexto=>c_registro.
  ENDMETHOD.

  METHOD aplicar.
    " Quem insiste e suspenso: as barradas desde a ultima mudanca do agente, dentro da janela. A regra so diz o
    " que achou (RF04): quem suspende a IA e o motor, quando o efeito escolhido e suspender (ZCL_AIG_REGRAS)
    IF io->registro-resultado <> 'B' OR io->registro-agente_id IS INITIAL OR io->agente-estado <> 'A'.
      RETURN.
    ENDIF.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    DATA(lv_n)   = CONV i( io->par( iv_regra = id( ) iv_nome = `BARRADAS` ) ).
    DATA(lv_min) = CONV i( io->par( iv_regra = id( ) iv_nome = `MINUTOS` ) ).
    IF lv_n <= 0.
      lv_n = 10.
    ENDIF.
    IF lv_min <= 0.
      lv_min = 60.
    ENDIF.
    DATA(lv_desde) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = lv_min * 60 ).
    IF io->agente-alterado_em > lv_desde.
      lv_desde = io->agente-alterado_em.
    ENDIF.
    DATA(lv_barradas) = io->barradas( lv_desde ).
    IF lv_barradas >= lv_n.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_inteiro = abap_true
                 iv_texto = |P18 Quem insiste é suspenso: { lv_barradas } chamadas barradas em { lv_min } minutos.| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

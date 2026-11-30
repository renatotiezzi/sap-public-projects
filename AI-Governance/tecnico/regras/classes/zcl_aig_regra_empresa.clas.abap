CLASS zcl_aig_regra_empresa DEFINITION PUBLIC FINAL CREATE PUBLIC.
* As regras criadas pela empresa na tela (E01...), 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md): classe de regra
* (implementa a ZIF_AIG_REGRA). A regra mora na ZAIG_RG_EMP: uma ou duas funcoes de IA (duas =
* a combinacao perigosa, como no GRC: a chamada exerce uma e a IA ja exerceu a outra hoje) e o contexto (a IA,
* a ferramenta, o sistema, o horario, o volume). Vale quando tudo o que foi preenchido bate.
  PUBLIC SECTION.
    INTERFACES zif_aig_regra.
  PRIVATE SECTION.
    METHODS uma
      IMPORTING io TYPE REF TO zif_aig_rg_contexto
                is TYPE zcl_aig_rg_contexto=>ty_estado.
ENDCLASS.

CLASS zcl_aig_regra_empresa IMPLEMENTATION.
  METHOD zif_aig_regra~descrever.
    SELECT regra_id, titulo, porque FROM zaig_rg_emp INTO TABLE @DATA(lt).
    LOOP AT lt INTO DATA(ls).
      APPEND VALUE #( id = ls-regra_id titulo = condense( CONV string( ls-titulo ) ) porque = condense( CONV string( ls-porque ) )
                      grupo = `Da empresa` efeitos = `BA` efeito_padrao = zcl_aig_rg_contexto=>c_barrar
                      momento = zcl_aig_rg_contexto=>c_antes produto = abap_true versao = 1 ) TO ct_regras.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_aig_regra~avaliar.
    IF io_contexto->momento <> zcl_aig_rg_contexto=>c_antes.
      RETURN.
    ENDIF.
    LOOP AT io_contexto->regras( ) INTO DATA(ls) WHERE empresa IS NOT INITIAL.
      IF io_contexto->vale( ls-id ) = abap_true.
        uma( io = io_contexto is = ls ).
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD uma.
    DATA(ls_e) = is-empresa.
    DATA(lv_f1) = condense( CONV string( ls_e-funcao1 ) ).
    DATA(lv_f2) = condense( CONV string( ls_e-funcao2 ) ).
    " A regra sem nenhuma condicao nao pega nada
    IF lv_f1 IS INITIAL AND lv_f2 IS INITIAL AND ls_e-cond_ferram IS INITIAL AND ls_e-cond_sistema IS INITIAL
       AND ls_e-cond_agente IS INITIAL AND ls_e-cond_hora_de IS INITIAL AND ls_e-cond_hora_ate IS INITIAL
       AND ls_e-cond_volume <= 0.
      RETURN.
    ENDIF.
    IF ls_e-cond_agente IS NOT INITIAL AND ls_e-cond_agente <> io->agente-agente_id.
      RETURN.
    ENDIF.
    DATA(lv_porque_f) = ``.
    IF lv_f1 IS NOT INITIAL OR lv_f2 IS NOT INITIAL.
      DATA(lv_tem1) = xsdbool( lv_f1 IS INITIAL OR io->exerce( lv_f1 ) = abap_true ).
      DATA(lv_tem2) = xsdbool( lv_f2 IS INITIAL OR io->exerce( lv_f2 ) = abap_true ).
      IF lv_f1 IS NOT INITIAL AND lv_f2 IS NOT INITIAL.
        " A combinacao: a chamada exerce uma das duas, e a outra foi exercida nesta chamada ou hoje
        IF lv_tem1 = abap_true AND lv_tem2 = abap_true.
          lv_porque_f = |a chamada é { io->titulo_da_funcao( lv_f1 ) } e { io->titulo_da_funcao( lv_f2 ) } ao mesmo tempo|.
        ELSEIF lv_tem1 = abap_true AND io->usou_hoje( lv_f2 ) = abap_true.
          lv_porque_f = |{ io->titulo_da_funcao( lv_f1 ) } agora, e a IA já fez { io->titulo_da_funcao( lv_f2 ) } hoje|.
        ELSEIF lv_tem2 = abap_true AND io->usou_hoje( lv_f1 ) = abap_true.
          lv_porque_f = |{ io->titulo_da_funcao( lv_f2 ) } agora, e a IA já fez { io->titulo_da_funcao( lv_f1 ) } hoje|.
        ELSE.
          RETURN.
        ENDIF.
      ELSEIF lv_tem1 = abap_false OR lv_tem2 = abap_false.
        RETURN.
      ELSE.
        lv_porque_f = io->titulo_da_funcao( COND string( WHEN lv_f1 IS NOT INITIAL THEN lv_f1 ELSE lv_f2 ) ).
      ENDIF.
    ENDIF.
    IF ls_e-cond_ferram IS NOT INITIAL
       AND zcl_aig_rg_contexto=>na_lista( iv_nome = io->ferramenta iv_lista = ls_e-cond_ferram ) = abap_false.
      RETURN.
    ENDIF.
    IF ls_e-cond_sistema IS NOT INITIAL
       AND zcl_aig_rg_contexto=>na_lista( iv_nome = io->sistema iv_lista = ls_e-cond_sistema ) = abap_false.
      RETURN.
    ENDIF.
    IF ( ls_e-cond_hora_de IS NOT INITIAL OR ls_e-cond_hora_ate IS NOT INITIAL )
       AND zcl_aig_rg_contexto=>dentro( iv_de = ls_e-cond_hora_de iv_ate = ls_e-cond_hora_ate iv_agora = io->hora ) = abap_false.
      RETURN.
    ENDIF.
    IF ls_e-cond_volume > 0 AND io->chamadas( 3600 ) < ls_e-cond_volume.
      RETURN.
    ENDIF.
    DATA(lv_txt) = COND string( WHEN ls_e-porque IS NOT INITIAL THEN condense( CONV string( ls_e-porque ) )
                                ELSE `a condição da regra da empresa bateu.` ).
    IF lv_porque_f IS NOT INITIAL.
      lv_txt = |{ lv_porque_f }{ COND string( WHEN io->frase IS NOT INITIAL THEN |: { io->frase }| ) }. { lv_txt }|.
    ENDIF.
    io->achou( iv_regra = is-id iv_versao = 1 iv_texto = lv_txt ).
  ENDMETHOD.
ENDCLASS.

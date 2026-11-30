CLASS zcl_aig_objetos_teste DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING
  DURATION SHORT RISK LEVEL HARMLESS.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, CA10): uma ABAP Unit por objeto, sobre o nucleo puro
* da ZCL_AIG_OBJETOS (as transicoes de estado e as regras de cada objeto), sem banco.
  PRIVATE SECTION.
    METHODS identidade_estados       FOR TESTING.
    METHODS regra_pontos             FOR TESTING.
    METHODS controle_saude           FOR TESTING.
    METHODS risco_residual           FOR TESTING.
    METHODS caso_abre_por_pontos     FOR TESTING.
    METHODS caso_transicoes          FOR TESTING.
    METHODS pendencia_transicoes     FOR TESTING.
    METHODS pendencia_quem_corrige   FOR TESTING.
    METHODS pendencia_prazo          FOR TESTING.
    METHODS excecao_estados          FOR TESTING.
    METHODS evidencia_so_inclui      FOR TESTING.
    METHODS evidencia_quem_coletou   FOR TESTING.
    METHODS retencao_padrao          FOR TESTING.
ENDCLASS.



CLASS zcl_aig_objetos_teste IMPLEMENTATION.

  METHOD identidade_estados.
    DATA(lv_hoje) = CONV d( '20261125' ).
    cl_abap_unit_assert=>assert_equals( exp = 'G' act = zcl_aig_objetos=>calc_identidade(
      iv_dono = 'Renato' iv_estado = 'A' iv_valido_ate = '20270101' iv_origem = 'G' iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'D' act = zcl_aig_objetos=>calc_identidade(
      iv_dono = '' iv_estado = 'A' iv_valido_ate = '00000000' iv_origem = 'D' iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'S' act = zcl_aig_objetos=>calc_identidade(
      iv_dono = 'Renato' iv_estado = 'S' iv_valido_ate = '00000000' iv_origem = 'G' iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'V' act = zcl_aig_objetos=>calc_identidade(
      iv_dono = 'Renato' iv_estado = 'A' iv_valido_ate = '20261124' iv_origem = 'G' iv_hoje = lv_hoje ) ).
  ENDMETHOD.

  METHOD regra_pontos.
    cl_abap_unit_assert=>assert_equals( exp = 10 act = zcl_aig_objetos=>calc_pontos( 'CRITICA' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5  act = zcl_aig_objetos=>calc_pontos( 'ALTA' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3  act = zcl_aig_objetos=>calc_pontos( 'MEDIA' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1  act = zcl_aig_objetos=>calc_pontos( 'BAIXA' ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0  act = zcl_aig_objetos=>calc_pontos( iv_gravidade = 'ALTA' iv_efeito = 'O' ) ).
  ENDMETHOD.

  METHOD controle_saude.
    DATA(lv_hoje) = CONV d( '20261125' ).
    DATA(ls) = zcl_aig_objetos=>calc_saude( iv_regras = 1 iv_ligadas = 0 iv_abertos = 0 iv_ultima_evid = lv_hoje
                                            iv_frequencia = 30 iv_hoje = lv_hoje ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_aig_objetos=>c_critico act = ls-estado ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*desligada*' act = ls-texto ).
    ls = zcl_aig_objetos=>calc_saude( iv_regras = 0 iv_ligadas = 0 iv_abertos = 0 iv_ultima_evid = lv_hoje
                                      iv_frequencia = 30 iv_hoje = lv_hoje ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_aig_objetos=>c_critico act = ls-estado ).
    ls = zcl_aig_objetos=>calc_saude( iv_regras = 1 iv_ligadas = 1 iv_abertos = 0 iv_ultima_evid = lv_hoje
                                      iv_frequencia = 30 iv_hoje = lv_hoje ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_aig_objetos=>c_saudavel act = ls-estado ).
    ls = zcl_aig_objetos=>calc_saude( iv_regras = 1 iv_ligadas = 1 iv_abertos = 2 iv_ultima_evid = lv_hoje
                                      iv_frequencia = 30 iv_hoje = lv_hoje ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_aig_objetos=>c_em_risco act = ls-estado ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*sem tratamento*' act = ls-texto ).
    ls = zcl_aig_objetos=>calc_saude( iv_regras = 1 iv_ligadas = 1 iv_abertos = 0 iv_ultima_evid = '20260901'
                                      iv_frequencia = 30 iv_hoje = lv_hoje ).
    cl_abap_unit_assert=>assert_equals( exp = zcl_aig_objetos=>c_em_risco act = ls-estado ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*evidencia*' act = ls-texto ).
  ENDMETHOD.

  METHOD risco_residual.
    DATA(ls) = zcl_aig_objetos=>calc_residual( iv_prob = 4 iv_impacto = 5 iv_reducao = 0 ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ls-inerente ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ls-residual ).
    ls = zcl_aig_objetos=>calc_residual( iv_prob = 4 iv_impacto = 5 iv_reducao = 12 ).
    cl_abap_unit_assert=>assert_equals( exp = 8 act = ls-residual ).
    ls = zcl_aig_objetos=>calc_residual( iv_prob = 2 iv_impacto = 2 iv_reducao = 50 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls-residual ).
  ENDMETHOD.

  METHOD caso_abre_por_pontos.
    DATA lt TYPE zcl_aig_objetos=>ty_t_pontuado.
    lt = VALUE #( ( pontos = 3 efeito = 'A' ) ( pontos = 5 efeito = 'A' ) ).
    cl_abap_unit_assert=>assert_false( zcl_aig_objetos=>calc_abre_caso( it_achados = lt iv_limiar = 10 ) ).
    APPEND VALUE #( pontos = 3 efeito = 'A' ) TO lt.
    cl_abap_unit_assert=>assert_true( zcl_aig_objetos=>calc_abre_caso( it_achados = lt iv_limiar = 10 ) ).
    lt = VALUE #( ( pontos = 1 efeito = 'B' ) ).
    cl_abap_unit_assert=>assert_true( zcl_aig_objetos=>calc_abre_caso( it_achados = lt iv_limiar = 10 ) ).
    cl_abap_unit_assert=>assert_equals( exp = `CRITICA` act = zcl_aig_objetos=>calc_gravidade_caso( iv_pontos = 30 iv_limiar = 10 ) ).
  ENDMETHOD.

  METHOD caso_transicoes.
    DATA(ls) = zcl_aig_objetos=>calc_caso( iv_estado = 'N' iv_acao = 'ANALISAR' ).
    cl_abap_unit_assert=>assert_equals( exp = 'A' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_caso( iv_estado = 'A' iv_acao = 'FECHAR' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_caso( iv_estado = 'A' iv_acao = 'FECHAR' iv_classificacao = 'P' ).
    cl_abap_unit_assert=>assert_equals( exp = 'F' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_caso( iv_estado = 'F' iv_acao = 'FECHAR' iv_classificacao = 'T' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_caso( iv_estado = 'A' iv_acao = 'ANALISAR' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
  ENDMETHOD.

  METHOD pendencia_transicoes.
    DATA(ls) = zcl_aig_objetos=>calc_pend( iv_estado = 'A' iv_acao = 'INICIAR' iv_usuario = 'ANA' ).
    cl_abap_unit_assert=>assert_equals( exp = 'C' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'C' iv_acao = 'CORRIGIR' iv_usuario = 'ANA' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'C' iv_acao = 'CORRIGIR' iv_usuario = 'ANA' iv_prova = 'SU01 ajustado' ).
    cl_abap_unit_assert=>assert_equals( exp = 'V' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'F' iv_acao = 'FECHAR' iv_usuario = 'BIA' iv_motivo = 'ok' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'F' iv_acao = 'APAGAR' iv_usuario = 'BIA' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
  ENDMETHOD.

  METHOD pendencia_quem_corrige.
    " EF 1.4: fechar exige a prova; sem segunda pessoa por padrao
    DATA(ls) = zcl_aig_objetos=>calc_pend( iv_estado = 'V' iv_acao = 'FECHAR' iv_usuario = 'ANA' iv_corrigido_por = 'ANA' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'Fechar exige a prova*' act = ls-texto ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'V' iv_acao = 'FECHAR' iv_usuario = 'ANA'
                                     iv_corrigido_por = 'ANA' iv_prova = 'SU01 ajustado' ).
    cl_abap_unit_assert=>assert_equals( exp = 'F' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'A' iv_acao = 'FECHAR' iv_usuario = 'ANA' iv_motivo = 'Corrigido na SU01' ).
    cl_abap_unit_assert=>assert_equals( exp = 'F' act = ls-estado ).
    " A opcao "outra pessoa confere" ligada para o tipo
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'V' iv_acao = 'FECHAR' iv_usuario = 'ANA' iv_corrigido_por = 'ANA'
                                     iv_prova = 'SU01 ajustado' iv_conferir = abap_true ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'Outra pessoa confere*' act = ls-texto ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'A' iv_acao = 'FECHAR' iv_usuario = 'BIA' iv_prova = 'x' iv_conferir = abap_true ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_pend( iv_estado = 'V' iv_acao = 'FECHAR' iv_usuario = 'BIA' iv_corrigido_por = 'ANA'
                                     iv_prova = 'SU01 ajustado' iv_conferir = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = 'F' act = ls-estado ).
  ENDMETHOD.

  METHOD pendencia_prazo.
    cl_abap_unit_assert=>assert_equals( exp = `Vencida` act = zcl_aig_objetos=>situacao_prazo( iv_prazo = '20261120' iv_hoje = '20261125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Vence esta semana` act = zcl_aig_objetos=>situacao_prazo( iv_prazo = '20261128' iv_hoje = '20261125' ) ).
    cl_abap_unit_assert=>assert_equals( exp = `No prazo` act = zcl_aig_objetos=>situacao_prazo( iv_prazo = '20261231' iv_hoje = '20261125' ) ).
  ENDMETHOD.

  METHOD excecao_estados.
    DATA(lv_hoje) = CONV d( '20261125' ).
    cl_abap_unit_assert=>assert_equals( exp = 'X' act = zcl_aig_objetos=>calc_excecao(
      iv_valido_ate = '20261124' iv_compensatorio = '' iv_tem_prova = abap_false iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'B' act = zcl_aig_objetos=>calc_excecao(
      iv_valido_ate = '20261130' iv_compensatorio = '' iv_tem_prova = abap_false iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'P' act = zcl_aig_objetos=>calc_excecao(
      iv_valido_ate = '20270101' iv_compensatorio = 'C001' iv_tem_prova = abap_false iv_hoje = lv_hoje ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'V' act = zcl_aig_objetos=>calc_excecao(
      iv_valido_ate = '20270101' iv_compensatorio = 'C001' iv_tem_prova = abap_true iv_hoje = lv_hoje ) ).
  ENDMETHOD.

  METHOD evidencia_so_inclui.
    cl_abap_unit_assert=>assert_false( zcl_aig_objetos=>calc_evid( iv_estado = 'V' iv_acao = 'ALTERAR'
                                                                   iv_usuario = 'BIA' iv_coletado_por = 'ANA' )-ok ).
    cl_abap_unit_assert=>assert_false( zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'APAGAR'
                                                                   iv_usuario = 'BIA' iv_coletado_por = 'ANA' )-ok ).
    cl_abap_unit_assert=>assert_equals( exp = 'G' act = zcl_aig_objetos=>calc_evid( iv_estado = 'V' iv_acao = 'CONGELAR'
                                                                   iv_usuario = 'BIA' iv_coletado_por = 'ANA' )-estado ).
    cl_abap_unit_assert=>assert_false( zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'CONGELAR'
                                                                   iv_usuario = 'BIA' iv_coletado_por = 'ANA' )-ok ).
  ENDMETHOD.

  METHOD evidencia_quem_coletou.
    DATA(ls) = zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'VALIDAR' iv_usuario = 'ANA' iv_coletado_por = 'ANA' ).
    cl_abap_unit_assert=>assert_false( ls-ok ).
    ls = zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'VALIDAR' iv_usuario = 'BIA' iv_coletado_por = 'ANA' ).
    cl_abap_unit_assert=>assert_equals( exp = 'V' act = ls-estado ).
    ls = zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'REPROVAR' iv_usuario = 'BIA' iv_coletado_por = 'ANA' ).
    cl_abap_unit_assert=>assert_equals( exp = 'R' act = ls-estado ).
  ENDMETHOD.

  METHOD retencao_padrao.
    cl_abap_unit_assert=>assert_equals( exp = 365 act = zcl_aig_objetos=>dias( 0 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 90 act = zcl_aig_objetos=>dias( 90 ) ).
  ENDMETHOD.

ENDCLASS.

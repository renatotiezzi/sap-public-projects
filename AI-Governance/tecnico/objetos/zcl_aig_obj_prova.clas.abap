CLASS zcl_aig_obj_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md): a prova no S/4, com chamadas reais pela porta.
* CA04 (o humano e o dono, o campo do pedido ignorado), CA02 (o ciclo inteiro: fato, achado com a versao, caso pela
* soma de pontos em 24 horas, pendencia com dono e, ao fechar, a evidencia), CA03 (quem corrige nao fecha) e
* CA08 (a excecao e o silencio, e os dois vencem na data). A IA de prova e a PROVA-OBJETOS (dono "Dono de prova").
* Rodar de novo comeca outra rodada (fecha o caso aberto da IA de prova antes).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_ia TYPE zaig_agente-agente_id VALUE 'PROVA-OBJETOS'.
  PRIVATE SECTION.
    CLASS-DATA go_out TYPE REF TO if_oo_adt_classrun_out.
    CLASS-DATA gv_n TYPE i.
    CLASS-METHODS preparar.
    CLASS-METHODS chamar
      IMPORTING iv_tabela  TYPE clike DEFAULT 'T001'
                iv_extra   TYPE clike OPTIONAL
      RETURNING VALUE(rs)  TYPE zaig_chamada.
    CLASS-METHODS ok
      IMPORTING iv_ca     TYPE clike
                iv_ok     TYPE abap_bool
                iv_texto  TYPE clike.
    CLASS-METHODS ca04.
    CLASS-METHODS ca02_ca03.
    CLASS-METHODS ca08.
ENDCLASS.



CLASS zcl_aig_obj_prova IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    go_out = out.
    TRY.
        preparar( ).
        ca04( ).
        ca02_ca03( ).
        ca08( ).
      CATCH cx_root INTO DATA(lx).
        out->write( |ERRO: { lx->get_text( ) }| ).
    ENDTRY.
    zcl_aig_obj_dados=>fechar_rodada( IMPORTING ev_casos = DATA(lv_rc) ev_pends = DATA(lv_rp) ).
    out->write( |Rodada fechada (dados de prova fora do Painel): { lv_rc } caso(s) e { lv_rp } pendencia(s)| ).
  ENDMETHOD.

  METHOD ok.
    go_out->write( |{ iv_ca } { COND string( WHEN iv_ok = abap_true THEN `OK   ` ELSE `FALHA` ) } { iv_texto }| ).
  ENDMETHOD.

  METHOD preparar.
    " A IA de prova: a mesma politica da PROVA-DENTRO, com um dono proprio
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = 'PROVA-DENTRO' INTO @DATA(ls).
    ls-agente_id = c_ia.
    ls-nome   = 'IA de prova dos oito objetos'.
    ls-dono   = 'Dono de prova (Renato)'.
    ls-estado = 'A'.
    ls-tipo   = 'I'.
    ls-origem = 'G'.
    ls-valido_ate = sy-datum + 90.
    MODIFY zaig_agente FROM @ls.
    DELETE FROM zaig_rg_exc WHERE agente_id = @c_ia.
    " A rodada anterior: o caso aberto da IA de prova fecha como esperado
    UPDATE zaig_caso SET estado = 'F', classificacao = 'E', nota = 'Fechado pela nova rodada da prova'
      WHERE agente_id = @c_ia AND estado <> 'F'.
    COMMIT WORK AND WAIT.
    go_out->write( |Preparado: { c_ia }, dono "{ ls-dono }", usuario { ls-usuario }, perfil { ls-perfil_id }| ).
  ENDMETHOD.

  METHOD chamar.
    gv_n = gv_n + 1.
    DATA(lv_corpo) = `{"jsonrpc":"2.0","id":` && |{ gv_n }| && `,"method":"tools/call","params":{"name":"sap_ler_tabela",`
                  && `"arguments":{"tabela":"` && iv_tabela && `","max_linhas":3` && iv_extra && `}` && iv_extra && `}}`.
    zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `prova-oito-objetos` iv_agente_id = c_ia ).
    COMMIT WORK AND WAIT.
    SELECT * FROM zaig_chamada WHERE agente_id = @c_ia ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt) UP TO 1 ROWS.
    IF lt IS NOT INITIAL.
      rs = lt[ 1 ].
    ENDIF.
  ENDMETHOD.

  METHOD ca04.
    " O pedido traz um "humano" falso nos argumentos e nos params: a porta ignora, grava o dono cadastrado
    DATA(ls) = chamar( iv_extra = `,"humano":"HACKER","usuario_humano":"HACKER"` ).
    SELECT SINGLE dono FROM zaig_agente WHERE agente_id = @c_ia INTO @DATA(lv_dono).
    ok( iv_ca = 'CA04' iv_ok = xsdbool( ls-humano = lv_dono AND ls-humano NS 'HACKER' )
        iv_texto = |chamada { ls-id } resultado { ls-resultado }: humano gravado "{ ls-humano }" (o pedido mandou "HACKER")| ).
  ENDMETHOD.

  METHOD ca02_ca03.
    DATA lv_caso TYPE sysuuid_x16.
    DATA lt_ids TYPE STANDARD TABLE OF sysuuid_x16 WITH EMPTY KEY.
    DO 6 TIMES.
      DATA(ls) = chamar( ).
      APPEND ls-id TO lt_ids.
      SELECT SINGLE caso_id FROM zaig_caso WHERE agente_id = @c_ia AND estado <> 'F' INTO @lv_caso.
      IF lv_caso IS NOT INITIAL.
        EXIT.
      ENDIF.
    ENDDO.
    DATA(lv_ult) = lt_ids[ lines( lt_ids ) ].
    SELECT * FROM zaig_ch_fato WHERE chamada_id = @lv_ult INTO TABLE @DATA(lt_f).
    SELECT * FROM zaig_ch_achado WHERE chamada_id = @lv_ult INTO TABLE @DATA(lt_a).
    ok( iv_ca = 'CA02' iv_ok = xsdbool( lt_f IS NOT INITIAL )
        iv_texto = |fato: { lines( lt_f ) } linha(s) na ZAIG_CH_FATO da chamada { lv_ult } ({ COND string( WHEN lt_f IS NOT INITIAL THEN lt_f[ 1 ]-objeto ) } { COND string( WHEN lt_f IS NOT INITIAL THEN lt_f[ 1 ]-tipo ) })| ).
    LOOP AT lt_a INTO DATA(ls_a).
      ok( iv_ca = 'CA02' iv_ok = xsdbool( ls_a-versao > 0 )
          iv_texto = |achado: { ls_a-regra_id } versao { ls_a-versao } efeito { ls_a-efeito } { ls_a-pontos } pontos| ).
    ENDLOOP.
    IF lt_a IS INITIAL.
      ok( iv_ca = 'CA02' iv_ok = abap_false iv_texto = `nenhum achado na ZAIG_CH_ACHADO` ).
    ENDIF.
    SELECT SINGLE * FROM zaig_caso WHERE caso_id = @lv_caso INTO @DATA(ls_c).
    SELECT COUNT(*) FROM zaig_caso_ach WHERE caso_id = @lv_caso INTO @DATA(lv_nach).
    ok( iv_ca = 'CA02' iv_ok = xsdbool( lv_caso IS NOT INITIAL AND ls_c-pontos >= ls_c-limiar )
        iv_texto = |caso { ls_c-numero } aberto depois de { lines( lt_ids ) } chamada(s): { ls_c-pontos } pontos >= limiar { ls_c-limiar }, { lv_nach } achado(s), estado { ls_c-estado }, humano "{ ls_c-humano }"| ).
    IF lv_caso IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lr) = zcl_aig_objetos=>caso_analisar( lv_caso ).
    ok( iv_ca = 'CA02' iv_ok = lr-ok iv_texto = |caso em analise { lr-texto }| ).
    lr = zcl_aig_objetos=>caso_fechar( iv_id = lv_caso iv_classificacao = 'P' iv_nota = 'Tirar a IA de prova do usuario compartilhado'
                                       iv_dono = sy-uname iv_prazo = CONV d( sy-datum + 5 ) ).
    DATA(lv_pend) = lr-id.
    SELECT SINGLE * FROM zaig_pend WHERE pend_id = @lv_pend INTO @DATA(ls_p).
    ok( iv_ca = 'CA02' iv_ok = xsdbool( lr-ok = abap_true AND ls_p-dono IS NOT INITIAL )
        iv_texto = |caso fechado "virou pendencia": { ls_p-numero } dono { ls_p-dono } prazo { ls_p-prazo DATE = ISO } ({ zcl_aig_objetos=>situacao_prazo( ls_p-prazo ) })| ).

    " CA03 (EF 1.4): fechar exige a prova; quem corrigiu fecha; "outra pessoa confere" e opcao por tipo
    lr = zcl_aig_objetos=>pend_iniciar( lv_pend ).
    lr = zcl_aig_objetos=>pend_fechar( iv_id = lv_pend iv_motivo = '' ).
    ok( iv_ca = 'CA03' iv_ok = xsdbool( lr-ok = abap_false ) iv_texto = |fechar sem a prova: recusado: "{ lr-texto }"| ).
    lr = zcl_aig_objetos=>pend_corrigir( iv_id = lv_pend iv_prova = 'Perfil novo com usuario tecnico proprio (prova)' ).
    ok( iv_ca = 'CA02' iv_ok = lr-ok iv_texto = |pendencia corrigida por { sy-uname }: aguardando verificacao| ).
    lr = zcl_aig_objetos=>pend_fechar( iv_id = lv_pend iv_motivo = 'Conferido na SU01' ).
    SELECT SINGLE * FROM zaig_evid WHERE evid_id = @lr-id INTO @DATA(ls_e).
    ok( iv_ca = 'CA03' iv_ok = xsdbool( lr-ok = abap_true AND ls_e-evid_id IS NOT INITIAL )
        iv_texto = |com a prova, quem corrigiu ({ sy-uname }) fecha: evidencia "{ ls_e-titulo }" ({ ls_e-tipo })| ).
    ok( iv_ca = 'CA02' iv_ok = xsdbool( ls_e-evid_id IS NOT INITIAL ) iv_texto = |ao fechar, a evidencia { ls_e-evid_id }| ).

    " A opcao ligada para o tipo C (a pendencia que veio de caso): o mesmo usuario e recusado, outro fecha
    UPDATE zaig_config SET pend_conferir = 'C' WHERE id = 'ATUAL'.
    COMMIT WORK AND WAIT.
    DATA(lv_p2) = zcl_aig_objetos=>pend_criar( iv_origem = 'C' iv_ref = ls_p-numero iv_titulo = 'Prova CA03: com outra pessoa confere'
                                               iv_dono = sy-uname iv_prazo = CONV d( sy-datum + 5 ) ).
    lr = zcl_aig_objetos=>pend_corrigir( iv_id = lv_p2 iv_prova = 'Corrigido na SU01 (prova)' ).
    lr = zcl_aig_objetos=>pend_fechar( iv_id = lv_p2 iv_motivo = 'Conferido' ).
    ok( iv_ca = 'CA03' iv_ok = xsdbool( lr-ok = abap_false )
        iv_texto = |opcao "outra pessoa confere" ligada para C, o mesmo usuario fecha: recusado: "{ lr-texto }"| ).
    " A outra pessoa: a prova tem um usuario so; a correcao fica registrada em nome de outra pessoa
    UPDATE zaig_pend SET corrigido_por = 'OUTRA_PESSOA' WHERE pend_id = @lv_p2.
    lr = zcl_aig_objetos=>pend_fechar( iv_id = lv_p2 iv_motivo = 'Conferi a prova da correcao' ).
    ok( iv_ca = 'CA03' iv_ok = lr-ok iv_texto = |opcao ligada, corrigido por OUTRA_PESSOA e fechado por { sy-uname }: fechou, evidencia { lr-id }| ).
    UPDATE zaig_config SET pend_conferir = '' WHERE id = 'ATUAL'.
    COMMIT WORK AND WAIT.
  ENDMETHOD.

  METHOD ca08.
    " A regra que alerta em toda chamada da IA de prova (o usuario compartilhado)
    DATA(ls0) = chamar( ).
    SELECT SINGLE regra_id FROM zaig_ch_achado WHERE chamada_id = @ls0-id INTO @DATA(lv_regra).
    IF lv_regra IS INITIAL.
      ok( iv_ca = 'CA08' iv_ok = abap_false iv_texto = `nenhuma regra achou nada na chamada de base` ).
      RETURN.
    ENDIF.
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).

    " Excecao: a regra nao age na identidade
    INSERT zaig_rg_exc FROM @( VALUE #( regra_id = lv_regra agente_id = c_ia tipo = 'E' valido_ate = sy-datum + 1
                                        motivo = 'Prova CA08: excecao' dono = 'Dono de prova (Renato)' criado_por = sy-uname ) ).
    COMMIT WORK AND WAIT.
    DATA(ls1) = chamar( ).
    SELECT COUNT(*) FROM zaig_ch_achado WHERE chamada_id = @ls1-id AND regra_id = @lv_regra INTO @DATA(lv_n1).
    ok( iv_ca = 'CA08' iv_ok = xsdbool( lv_n1 = 0 AND ls1-regra <> lv_regra )
        iv_texto = |excecao na { lv_regra }: a regra nao agiu (achados da { lv_regra } na chamada: { lv_n1 })| ).

    " Excecao vencida: a regra volta a agir
    UPDATE zaig_rg_exc SET valido_ate = @lv_ontem WHERE regra_id = @lv_regra AND agente_id = @c_ia.
    COMMIT WORK AND WAIT.
    DATA(ls2) = chamar( ).
    SELECT COUNT(*) FROM zaig_ch_achado WHERE chamada_id = @ls2-id AND regra_id = @lv_regra INTO @DATA(lv_n2).
    ok( iv_ca = 'CA08' iv_ok = xsdbool( lv_n2 = 1 ) iv_texto = |excecao vencida em { lv_ontem DATE = ISO }: a regra voltou a agir ({ lv_n2 } achado)| ).

    " Silencio: o achado e gravado e nao abre nem cresce caso
    UPDATE zaig_rg_exc SET tipo = 'S', valido_ate = @( sy-datum + 1 ), motivo = 'Prova CA08: silencio (esperado em DEV)'
      WHERE regra_id = @lv_regra AND agente_id = @c_ia.
    COMMIT WORK AND WAIT.
    DATA lt_s TYPE STANDARD TABLE OF sysuuid_x16 WITH EMPTY KEY.
    DO 5 TIMES.
      APPEND chamar( )-id TO lt_s.
    ENDDO.
    DATA(lv_s) = lt_s[ 1 ].
    SELECT SINGLE silenciado, pontos FROM zaig_ch_achado WHERE chamada_id = @lv_s AND regra_id = @lv_regra INTO @DATA(ls_sil).
    SELECT COUNT(*) FROM zaig_caso WHERE agente_id = @c_ia AND estado <> 'F' INTO @DATA(lv_abertos).
    ok( iv_ca = 'CA08' iv_ok = xsdbool( ls_sil-silenciado = abap_true AND lv_abertos = 0 )
        iv_texto = |silencio na { lv_regra }: 5 chamadas, achado gravado (silenciado "{ ls_sil-silenciado }", { ls_sil-pontos } pontos) e nenhum caso aberto ({ lv_abertos })| ).

    " Silencio vencido: o achado volta a contar
    UPDATE zaig_rg_exc SET valido_ate = @lv_ontem WHERE regra_id = @lv_regra AND agente_id = @c_ia.
    COMMIT WORK AND WAIT.
    DATA(ls3) = chamar( ).
    SELECT SINGLE silenciado FROM zaig_ch_achado WHERE chamada_id = @ls3-id AND regra_id = @lv_regra INTO @DATA(lv_s3).
    ok( iv_ca = 'CA08' iv_ok = xsdbool( lv_s3 = abap_false ) iv_texto = |silencio vencido em { lv_ontem DATE = ISO }: o achado volta a contar (silenciado "{ lv_s3 }")| ).
  ENDMETHOD.

ENDCLASS.

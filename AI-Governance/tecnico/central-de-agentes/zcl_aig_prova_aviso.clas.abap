CLASS zcl_aig_prova_aviso DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 23/11/2026: a prova do modo "avisar" do bloqueio.
* Cadastra por instantes um agente simulado com um usuario tecnico que ja aparece no Raio-X (perfil BLOQUEADO),
* roda o cruzamento no modo avisar, confere que nada mudou e apaga o cadastro.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_prova_aviso IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls_agente TYPE zaig_agente.
    DATA lv_acao   TYPE string.

    zcl_aig_prova=>agente_de_teste( ).
    ls_agente-agente_id = 'AGENTE-SIMULADO'.
    ls_agente-nome      = 'Agente simulado (so para a prova do bloqueio)'.
    ls_agente-dono      = 'AI Governance (prova)'.
    ls_agente-usuario   = 'ZKA_CAP_NF'.
    ls_agente-perfil_id = 'BLOQUEADO'.
    ls_agente-estado    = 'A'.
    MODIFY zaig_agente FROM @ls_agente.
    COMMIT WORK.
    SELECT bname, uflag FROM usr02 WHERE bname = 'ZKA_CAP_NF' OR bname = @sy-uname ORDER BY bname INTO TABLE @DATA(lt_antes).
    SELECT agente_id, estado FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_estado_antes).

    DATA(lt_fora) = zcl_aig_bloqueio=>rodar( iv_modo = 'A' iv_dias = 7 ).

    SELECT bname, uflag FROM usr02 WHERE bname = 'ZKA_CAP_NF' OR bname = @sy-uname ORDER BY bname INTO TABLE @DATA(lt_depois).
    SELECT agente_id, estado FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_estado_depois).
    DELETE FROM zaig_agente WHERE agente_id = 'AGENTE-SIMULADO'.
    COMMIT WORK.

    DATA(lv_avisos) = 0.
    DATA(lv_executados) = 0.
    LOOP AT lt_fora INTO DATA(ls_fora).
      IF ls_fora-modo = 'A'.
        lv_avisos = lv_avisos + 1.
      ENDIF.
      IF ls_fora-executado = abap_true.
        lv_executados = lv_executados + 1.
      ENDIF.
      IF ls_fora-agente_id = 'AGENTE-SIMULADO'.
        lv_acao = ls_fora-acao.
      ENDIF.
    ENDLOOP.
    DATA(lv_ok) = xsdbool( lines( lt_fora ) > 0 AND lv_avisos = lines( lt_fora ) AND lv_executados = 0
                           AND lt_antes = lt_depois AND lt_estado_antes = lt_estado_depois ).
    out->write( |{ COND string( WHEN lv_ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } modo avisar: { lines( lt_fora ) } achado(s) gravado(s) no modo A, { lv_executados } acao(oes) executada(s)| ).
    out->write( |       o que gravou para o agente simulado: { lv_acao }| ).
    out->write( |       usuarios iguais antes e depois: { xsdbool( lt_antes = lt_depois ) }; estado dos agentes igual: { xsdbool( lt_estado_antes = lt_estado_depois ) }| ).
  ENDMETHOD.
ENDCLASS.

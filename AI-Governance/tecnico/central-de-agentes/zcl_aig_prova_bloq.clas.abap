CLASS zcl_aig_prova_bloq DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a prova do bloqueio, so em simulacao.
* Para mostrar o caso "travaria", cadastra por instantes um agente simulado com um usuario tecnico que ja
* existe e ja aparece no Raio-X (perfil BLOQUEADO), roda o cruzamento em simulacao e apaga o cadastro.
* Confere antes e depois que nenhum usuario foi travado e que nenhum agente mudou de estado.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_agente  TYPE zaig_agente-agente_id VALUE 'AGENTE-SIMULADO',
               c_usuario TYPE xubname VALUE 'ZKA_CAP_NF'.
ENDCLASS.

CLASS zcl_aig_prova_bloq IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls_agente TYPE zaig_agente.

    zcl_aig_prova=>agente_de_teste( ).
    ls_agente-agente_id  = c_agente.
    ls_agente-nome       = 'Agente simulado (só para a prova do bloqueio)'.
    ls_agente-dono       = 'AI Governance (prova)'.
    ls_agente-usuario    = c_usuario.
    ls_agente-perfil_id  = 'BLOQUEADO'.
    ls_agente-estado     = 'A'.
    ls_agente-criado_por = sy-uname.
    GET TIME STAMP FIELD ls_agente-criado_em.
    MODIFY zaig_agente FROM @ls_agente.
    COMMIT WORK.

    SELECT bname, ustyp, uflag FROM usr02
      WHERE bname = @c_usuario OR bname = @sy-uname
      ORDER BY bname INTO TABLE @DATA(lt_antes).
    SELECT agente_id, estado FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_estado_antes).

    DATA(lt_fora) = zcl_aig_bloqueio=>rodar( iv_modo = 'B' iv_simular = abap_true iv_dias = 7 ).

    SELECT bname, ustyp, uflag FROM usr02
      WHERE bname = @c_usuario OR bname = @sy-uname
      ORDER BY bname INTO TABLE @DATA(lt_depois).
    SELECT agente_id, estado FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_estado_depois).

    DELETE FROM zaig_agente WHERE agente_id = @c_agente.
    COMMIT WORK.

    out->write( |Bloqueio em simulacao: modo Bloquear, ultimos 7 dias, { lines( lt_fora ) } achado(s) de agente fora do caminho| ).
    out->write( ` ` ).
    out->write( `Resumo por agente, usuario e regra:` ).
    TYPES: BEGIN OF ty_resumo,
             agente  TYPE zaig_fora-agente_id,
             usuario TYPE zaig_fora-usuario,
             tipo    TYPE zaig_fora-tipo_usuario,
             regra   TYPE zaig_fora-regra,
             nome    TYPE zaig_fora-nome_regra,
             n       TYPE i,
           END OF ty_resumo.
    DATA lt_resumo TYPE SORTED TABLE OF ty_resumo WITH UNIQUE KEY agente usuario tipo regra nome.
    LOOP AT lt_fora INTO DATA(ls_fora).
      COLLECT VALUE ty_resumo( agente = ls_fora-agente_id usuario = ls_fora-usuario tipo = ls_fora-tipo_usuario
                               regra = ls_fora-regra nome = ls_fora-nome_regra n = 1 ) INTO lt_resumo.
    ENDLOOP.
    LOOP AT lt_resumo INTO DATA(ls_resumo).
      out->write( |  { ls_resumo-agente } { ls_resumo-usuario } (tipo { ls_resumo-tipo }) { ls_resumo-regra } { ls_resumo-nome }: { ls_resumo-n }| ).
    ENDLOOP.
    out->write( ` ` ).
    out->write( `O que faria, por agente:` ).
    DATA lv_ultimo TYPE zaig_fora-agente_id.
    SORT lt_fora BY agente_id.
    LOOP AT lt_fora INTO ls_fora.
      IF ls_fora-agente_id <> lv_ultimo.
        out->write( |  { ls_fora-agente_id }: { ls_fora-acao } (simulacao={ ls_fora-simulacao } executado="{ ls_fora-executado }")| ).
        lv_ultimo = ls_fora-agente_id.
      ENDIF.
    ENDLOOP.
    out->write( ` ` ).
    out->write( `Nada mudou de verdade:` ).
    out->write( |  usuarios (USR02-UFLAG) iguais antes e depois: { COND string( WHEN lt_antes = lt_depois THEN `sim` ELSE `NAO` ) }| ).
    LOOP AT lt_depois INTO DATA(ls_usr).
      out->write( |    { ls_usr-bname } tipo { ls_usr-ustyp } uflag { ls_usr-uflag }| ).
    ENDLOOP.
    out->write( |  estado dos agentes igual antes e depois: { COND string( WHEN lt_estado_antes = lt_estado_depois THEN `sim` ELSE `NAO` ) }| ).
    out->write( |  o agente simulado { c_agente } foi apagado do cadastro ao fim.| ).
  ENDMETHOD.
ENDCLASS.

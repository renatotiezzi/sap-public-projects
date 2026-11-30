CLASS zcl_aig_obj_prova3 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md): a prova das actions RAP (o caminho do OData V4
* ZUI_AIG_OBJETOS_O4), por EML: o caso (analisar, fechar "virou pendencia"), a pendencia (quem corrige nao fecha,
* recusado pela action; fechar gera a evidencia) e a evidencia (quem coletou nao valida; validar e uma linha nova).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CLASS-DATA go_out TYPE REF TO if_oo_adt_classrun_out.
    CLASS-METHODS ok
      IMPORTING iv_ca     TYPE clike
                iv_ok     TYPE abap_bool
                iv_texto  TYPE clike.
    CLASS-METHODS msg
      IMPORTING it        TYPE ANY TABLE
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.



CLASS zcl_aig_obj_prova3 IMPLEMENTATION.

  METHOD ok.
    go_out->write( |{ iv_ca } { COND string( WHEN iv_ok = abap_true THEN `OK   ` ELSE `FALHA` ) } { iv_texto }| ).
  ENDMETHOD.

  METHOD msg.
    FIELD-SYMBOLS <l> TYPE any.
    LOOP AT it ASSIGNING <l>.
      ASSIGN COMPONENT '%MSG' OF STRUCTURE <l> TO FIELD-SYMBOL(<m>).
      IF sy-subrc = 0 AND <m> IS BOUND.
        DATA lo TYPE REF TO if_message.
        lo ?= <m>.
        rv = lo->get_text( ).
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    go_out = out.
    TRY.
        " O caso: um caso novo de prova, analisado e fechado como "virou pendencia" pela action
        DATA(lv_caso) = cl_system_uuid=>create_uuid_x16_static( ).
        DATA lv_ts TYPE timestampl.
        GET TIME STAMP FIELD lv_ts.
        INSERT zaig_caso FROM @( VALUE #( caso_id = lv_caso numero = 'CASO-RAP' agente_id = 'PROVA-OBJETOS'
          humano = 'Dono de prova (Renato)' aberto_em = lv_ts pontos = 12 limiar = 10 gravidade = 'MEDIA'
          motivo = 'Prova RAP: 12 pontos em 24 horas' estado = 'N' ) ).
        COMMIT WORK AND WAIT.
        MODIFY ENTITIES OF zi_aig_caso ENTITY Caso EXECUTE fechar FROM VALUE #( ( CasoId = lv_caso
          %param = VALUE #( Classificacao = 'X' ) ) ) FAILED DATA(lf0) REPORTED DATA(lr0).
        ROLLBACK ENTITIES.
        ok( iv_ca = 'CA02' iv_ok = xsdbool( lf0-caso IS NOT INITIAL ) iv_texto = |RAP Caso~fechar sem classificacao valida: recusado: "{ msg( lr0-caso ) }"| ).
        MODIFY ENTITIES OF zi_aig_caso ENTITY Caso EXECUTE analisar FROM VALUE #( ( CasoId = lv_caso ) )
          FAILED DATA(lf1) REPORTED DATA(lr1).
        COMMIT ENTITIES.
        MODIFY ENTITIES OF zi_aig_caso ENTITY Caso EXECUTE fechar FROM VALUE #( ( CasoId = lv_caso
          %param = VALUE #( Classificacao = 'P' Nota = 'Prova RAP: dar usuario tecnico proprio' Dono = sy-uname
                            Prazo = sy-datum + 3 ) ) ) FAILED DATA(lf2) REPORTED DATA(lr2).
        COMMIT ENTITIES.
        SELECT SINGLE estado, classificacao, pend_id FROM zaig_caso WHERE caso_id = @lv_caso INTO @DATA(ls_c).
        SELECT SINGLE * FROM zaig_pend WHERE pend_id = @ls_c-pend_id INTO @DATA(ls_p).
        ok( iv_ca = 'CA02' iv_ok = xsdbool( lf1 IS INITIAL AND lf2 IS INITIAL AND ls_c-estado = 'F' AND ls_p-pend_id IS NOT INITIAL )
            iv_texto = |RAP Caso~analisar e Caso~fechar (P): caso { ls_c-estado }/{ ls_c-classificacao }, pendencia { ls_p-numero } dono { ls_p-dono } prazo { ls_p-prazo DATE = ISO }| ).

        " A pendencia: iniciar, corrigir e fechar pela action
        DATA(lv_p) = ls_p-pend_id.
        MODIFY ENTITIES OF zi_aig_pend ENTITY Pendencia EXECUTE iniciar FROM VALUE #( ( PendId = lv_p ) ) FAILED DATA(pf1).
        COMMIT ENTITIES.
        MODIFY ENTITIES OF zi_aig_pend ENTITY Pendencia EXECUTE corrigir FROM VALUE #( ( PendId = lv_p
          %param-Texto = 'Prova RAP: perfil com usuario tecnico proprio' ) ) FAILED DATA(pf2).
        COMMIT ENTITIES.
        MODIFY ENTITIES OF zi_aig_pend ENTITY Pendencia EXECUTE fechar FROM VALUE #( ( PendId = lv_p
          %param-Texto = '' ) ) FAILED DATA(pf3) REPORTED DATA(pr3).
        ROLLBACK ENTITIES.
        ok( iv_ca = 'CA03' iv_ok = xsdbool( pf1 IS INITIAL AND pf2 IS INITIAL AND pf3-pendencia IS NOT INITIAL )
            iv_texto = |RAP Pendencia~fechar sem a prova: recusado pela action: "{ msg( pr3-pendencia ) }"| ).
        MODIFY ENTITIES OF zi_aig_pend ENTITY Pendencia EXECUTE fechar FROM VALUE #( ( PendId = lv_p
          %param-Texto = 'Conferi na SU01: o usuario tecnico proprio existe' ) ) FAILED DATA(pf4) REPORTED DATA(pr4).
        COMMIT ENTITIES.
        SELECT SINGLE estado, corrigido_por, fechado_por, evid_id FROM zaig_pend WHERE pend_id = @lv_p INTO @DATA(ls_p2).
        SELECT SINGLE titulo, tipo FROM zaig_evid WHERE evid_id = @ls_p2-evid_id INTO @DATA(ls_e).
        ok( iv_ca = 'CA03' iv_ok = xsdbool( pf4 IS INITIAL AND ls_p2-estado = 'F' AND ls_e-titulo IS NOT INITIAL )
            iv_texto = |RAP Pendencia~fechar com a prova, por quem corrigiu ({ ls_p2-corrigido_por }, fechado por { ls_p2-fechado_por }): estado { ls_p2-estado }, evidencia "{ ls_e-titulo }" ({ ls_e-tipo })| ).

        " A evidencia: quem coletou nao valida; validar e uma evidencia nova
        DATA(lv_ev) = zcl_aig_objetos=>evid_coletar( iv_tipo = 'FOTO' iv_origem = 'C' iv_controle = 'CPROVA01'
                                                     iv_titulo = 'Prova RAP da evidencia' iv_conteudo = 'Original' ).
        COMMIT WORK AND WAIT.
        MODIFY ENTITIES OF zi_aig_evid ENTITY Evidencia EXECUTE validar FROM VALUE #( ( EvidId = lv_ev ) )
          FAILED DATA(ef1) REPORTED DATA(er1).
        ROLLBACK ENTITIES.
        ok( iv_ca = 'CA09' iv_ok = xsdbool( ef1-evidencia IS NOT INITIAL )
            iv_texto = |RAP Evidencia~validar por quem coletou: recusado: "{ msg( er1-evidencia ) }"| ).
        UPDATE zaig_evid SET coletado_por = 'OUTRA_PESSOA' WHERE evid_id = @lv_ev.
        COMMIT WORK AND WAIT.
        SELECT COUNT(*) FROM zaig_evid INTO @DATA(lv_antes).
        MODIFY ENTITIES OF zi_aig_evid ENTITY Evidencia EXECUTE validar FROM VALUE #( ( EvidId = lv_ev ) )
          FAILED DATA(ef2) REPORTED DATA(er2).
        COMMIT ENTITIES.
        SELECT COUNT(*) FROM zaig_evid INTO @DATA(lv_depois).
        SELECT SINGLE estado, conteudo FROM zaig_evid WHERE evid_id = @lv_ev INTO @DATA(ls_o).
        ok( iv_ca = 'CA09' iv_ok = xsdbool( ef2 IS INITIAL AND lv_depois = lv_antes + 1 AND ls_o-conteudo = 'Original'
                                            AND zcl_aig_objetos=>estado_evid( lv_ev ) = 'V' )
            iv_texto = |RAP Evidencia~validar por outra pessoa: { lv_depois - lv_antes } linha nova; a original segue "{ ls_o-conteudo }" (gravado { ls_o-estado }, calculado { zcl_aig_objetos=>estado_evid( lv_ev ) })| ).
        out->write( `CA09 nota  o BO ZI_AIG_EVID nao tem update nem delete (so create interno e as actions validar e reprovar)` ).
      CATCH cx_root INTO DATA(lx).
        out->write( |ERRO: { lx->get_text( ) }| ).
    ENDTRY.
    zcl_aig_obj_dados=>fechar_rodada( IMPORTING ev_casos = DATA(lv_rc) ev_pends = DATA(lv_rp) ).
    out->write( |Rodada fechada (dados de prova fora do Painel): { lv_rc } caso(s) e { lv_rp } pendencia(s)| ).
  ENDMETHOD.

ENDCLASS.

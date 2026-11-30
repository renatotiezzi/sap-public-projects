CLASS zcl_aig_agt_teste DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 23/11/2026: cadastra o agente CLAUDE-CODE-TESTE na Central de Agentes (mesmo registro que o app grava),
* ligado ao usuario tecnico ZAIG_MCP_TST, perfil CONSULTA, valido por 30 dias. Pode rodar de novo: nao duplica.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_agt_teste IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls TYPE zaig_agente.
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = 'CLAUDE-CODE-TESTE' INTO @ls.
    IF sy-subrc <> 0.
      ls-agente_id  = 'CLAUDE-CODE-TESTE'.
      ls-nome       = 'Claude Code do Renato (teste)'.
      ls-dono       = 'Renato'.
      ls-criado_por = sy-uname.
      GET TIME STAMP FIELD ls-criado_em.
    ENDIF.
    ls-usuario    = 'ZAIG_MCP_TST'.
    ls-perfil_id  = 'CONSULTA'.
    ls-estado     = 'A'.
    ls-valido_ate = sy-datum + 30.
    CLEAR ls-motivo.
    ls-alterado_por = sy-uname.
    GET TIME STAMP FIELD ls-alterado_em.
    ls-local_alterado_em = ls-alterado_em.
    MODIFY zaig_agente FROM @ls.
    COMMIT WORK.
    SELECT SINGLE agente_id, usuario, perfil_id, estado, valido_ate FROM zaig_agente WHERE agente_id = 'CLAUDE-CODE-TESTE' INTO @DATA(ls_r).
    out->write( |{ ls_r-agente_id } usuario { ls_r-usuario } perfil { ls_r-perfil_id } estado { ls_r-estado } valido ate { ls_r-valido_ate }| ).
  ENDMETHOD.
ENDCLASS.

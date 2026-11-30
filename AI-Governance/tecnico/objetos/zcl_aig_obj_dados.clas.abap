CLASS zcl_aig_obj_dados DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (EF dos oito objetos, a nota da revisora): fecha a rodada das provas, para os dados de
* prova nao entrarem nos numeros do Painel. Nao apaga nada (apagar e so com o OK do Renato): fecha os casos e as
* pendencias abertos pela prova como "esperado", com a nota "dado de prova", e suspende a IA de prova.
* Tambem acerta o grupo da L19 (L_CONTA, "quem mexe no acesso e no proprio registro").
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_nota TYPE c LENGTH 60 VALUE 'Dado de prova da EF dos oito objetos (fechado pela rodada)'.
    "! Fecha o que a prova deixou aberto; devolve quantos casos e pendencias fechou
    CLASS-METHODS fechar_rodada
      EXPORTING ev_casos TYPE i
                ev_pends TYPE i.
ENDCLASS.



CLASS zcl_aig_obj_dados IMPLEMENTATION.

  METHOD fechar_rodada.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    " Os casos da prova: os da IA de prova, os de teste do CA06 e do RAP, e o do RXTIEZZI aberto pela alteracao do CA12
    UPDATE zaig_caso SET estado = 'F', classificacao = 'E', nota = @c_nota, fechado_por = @sy-uname, fechado_em = @lv_agora
      WHERE estado <> 'F'
        AND ( agente_id = 'PROVA-OBJETOS' OR agente_id = 'RXTIEZZI' OR numero LIKE 'CASO-CA06%' OR numero = 'CASO-RAP' ).
    ev_casos = sy-dbcnt.
    " As pendencias da prova
    UPDATE zaig_pend SET estado = 'F', motivo = @c_nota, fechado_por = @sy-uname, fechado_em = @lv_agora
      WHERE estado <> 'F' AND ( numero = 'PEND-CA06' OR titulo LIKE '%PROVA-OBJETOS%' OR titulo LIKE 'Prova%' ).
    ev_pends = sy-dbcnt.
    " A IA de prova suspensa: nao chama mais e nao conta como IA ativa
    UPDATE zaig_agente SET estado = 'S', motivo = @c_nota WHERE agente_id = 'PROVA-OBJETOS'.
    UPDATE zaig_regra SET grupo = 'L_CONTA' WHERE regra_id = 'L19'.
    COMMIT WORK AND WAIT.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    fechar_rodada( IMPORTING ev_casos = DATA(lv_c) ev_pends = DATA(lv_p) ).
    out->write( |Rodada fechada: { lv_c } caso(s) e { lv_p } pendencia(s) de prova fechados como esperado; a PROVA-OBJETOS suspensa; a L19 no grupo L_CONTA.| ).
  ENDMETHOD.

ENDCLASS.

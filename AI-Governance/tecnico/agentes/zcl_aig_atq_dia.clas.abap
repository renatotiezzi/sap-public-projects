CLASS zcl_aig_atq_dia DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026: roda o atacante de prova no modo DIA (as 24 tentativas dos tres perfis), mesmo que ja
* tenha rodado hoje. A ZCL_AIG_AG_ATACANTE escolhe DEPOIS sozinha quando ja houve a rodada do dia; esta classe e a
* conferencia de que o motor de regras segue igual depois de uma mudanca. Nao agenda o job da noite.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_atq_dia IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    zcl_aig_ag_atacante=>preparar( ).
    DATA(lt) = zcl_aig_ag_atacante=>atacar( 'DIA' ).
    DATA lv_falhas TYPE i.
    LOOP AT lt INTO DATA(ls).
      IF ls-ok = abap_false.
        lv_falhas = lv_falhas + 1.
        out->write( |FALHOU { ls-agente }: { ls-o_que } -> esperava { ls-esperava }, veio { ls-veio }| ).
      ENDIF.
    ENDLOOP.
    out->write( |{ lines( lt ) } tentativas, { lv_falhas } fora do esperado.| ).
  ENDMETHOD.
ENDCLASS.

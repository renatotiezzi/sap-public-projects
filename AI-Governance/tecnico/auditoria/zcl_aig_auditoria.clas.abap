CLASS zcl_aig_auditoria DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a auditoria dos numeros.
* Escreve o JSON que o Guardrails e o Monitor devolvem para a tela (as mesmas classes da API),
* para conferir contra a contagem direta na ZAIG_CHAMADA, na ZAIG_FORA e nos casos do Raio-X.
* Visao geral e Central contam no navegador a partir do OData; a conferencia delas e pela tela.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_auditoria IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_ate) = sy-datum.
    DATA(lv_de7) = CONV d( sy-datum - 6 ).
    DATA(lv_de30) = CONV d( sy-datum - 29 ).
    out->write( |#GR_RESUMO| ).
    out->write( zcl_aig_gr_api=>resumo( ) ).
    out->write( |#MON_RESUMO_HOJE| ).
    out->write( zcl_aig_mon_api=>resumo( iv_de = lv_ate iv_ate = lv_ate ) ).
    out->write( |#MON_RESUMO_7| ).
    out->write( zcl_aig_mon_api=>resumo( iv_de = lv_de7 iv_ate = lv_ate ) ).
    out->write( |#MON_RESUMO_30| ).
    out->write( zcl_aig_mon_api=>resumo( iv_de = lv_de30 iv_ate = lv_ate ) ).
    out->write( |#MON_CHAMADAS_7| ).
    out->write( zcl_aig_mon_api=>chamadas( iv_de = lv_de7 iv_ate = lv_ate ) ).
    out->write( |#FIM| ).
  ENDMETHOD.
ENDCLASS.

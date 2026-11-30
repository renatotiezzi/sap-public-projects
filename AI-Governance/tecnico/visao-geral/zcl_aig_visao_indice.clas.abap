CLASS zcl_aig_visao_indice DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: recalcula o indice UI5 (o cache do navegador) do app ZAIG_VISAO depois do deploy.
* A lista do relatorio vai para a memoria: sem isso, a saida de tela quebra a chamada (DYNPRO_SEND_IN_BACKGROUND).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_visao_indice IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SUBMIT /ui5/app_index_calculate WITH p_all = abap_false WITH p_distl = abap_false WITH p_repo = 'ZAIG_VISAO'
           EXPORTING LIST TO MEMORY AND RETURN.
    CALL FUNCTION 'LIST_FREE_MEMORY'.
    out->write( `ZAIG_VISAO: indice UI5 recalculado` ).
  ENDMETHOD.
ENDCLASS.

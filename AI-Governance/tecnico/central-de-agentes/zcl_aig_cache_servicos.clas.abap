CLASS zcl_aig_cache_servicos DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (F5): limpa o cache do ICM (servicos OData V4 e apps do produto) e o do launchpad.
* Depois de mudar uma CDS ou uma anotacao, o launchpad continua pedindo o $metadata com o mesmo
* sap-context-token, e o ICM devolve a copia guardada (o app abre com as secoes antigas).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_cache_servicos IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " O ICM guarda o $metadata pela URL inteira (com o sap-context-token); o S/4 de teste nao tem outro uso
    " do cache do ICM que valha guardar, entao invalida tudo, em todos os servidores
    cl_http_server=>server_cache_invalidate_all( scope = ihttp_inv_global ).
    out->write( `Cache do ICM invalidado (todos os servidores).` ).
    /ui2/cl_cache_manager=>invalidate_cache( iv_all_users = abap_true iv_log = abap_false ).
    out->write( `Caches do launchpad invalidados.` ).
  ENDMETHOD.
ENDCLASS.

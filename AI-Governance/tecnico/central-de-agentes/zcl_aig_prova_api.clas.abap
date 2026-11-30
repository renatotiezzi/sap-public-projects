CLASS zcl_aig_prova_api DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a prova pela API do app (o mesmo business object RAP que a tela usa).
*   1. Adapta o perfil pre-definido CONSULTA: poe a tabela T005U na lista de sap_ler_tabela.
*      Antes, o MCP barra a T005U; depois, libera. O servidor MCP muda sem tocar em codigo.
*   2. Suspende o agente de teste pela acao "Suspender agente"; o MCP barra; "Reativar"; o MCP libera.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_tabela TYPE string VALUE `T005U`.
  PRIVATE SECTION.
    DATA mo_out TYPE REF TO if_oo_adt_classrun_out.
    DATA mv_falhas TYPE i.
    METHODS mcp
      IMPORTING iv_titulo TYPE string
                iv_espera TYPE string.
ENDCLASS.

CLASS zcl_aig_prova_api IMPLEMENTATION.
  METHOD mcp.
    DATA lv_status TYPE i.
    DATA lv_corpo  TYPE string.
    zcl_aig_prova=>chamar(
      EXPORTING iv_json = zcl_aig_prova=>ferramenta( iv_nome = `sap_ler_tabela`
                            iv_args = `{"tabela":"` && c_tabela && `","campos":["LAND1","BLAND","BEZEI"],"filtros":[{"campo":"SPRAS","operador":"EQ","valor":"P"},{"campo":"LAND1","operador":"EQ","valor":"BR"}],"max_linhas":3}` )
      IMPORTING ev_status = lv_status ev_corpo = lv_corpo ).
    DATA(lv_ok) = xsdbool( lv_status = 200 AND lv_corpo CS iv_espera ).
    IF lv_ok = abap_false.
      mv_falhas = mv_falhas + 1.
    ENDIF.
    IF strlen( lv_corpo ) > 330.
      lv_corpo = lv_corpo(330) && `...`.
    ENDIF.
    mo_out->write( |{ COND string( WHEN lv_ok = abap_true THEN `OK    ` ELSE `FALHOU` ) } { iv_titulo } (esperava "{ iv_espera }")| ).
    mo_out->write( |       { lv_corpo }| ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    mo_out = out.
    zcl_aig_prova=>agente_de_teste( ).

    " --- 1. O perfil adaptado pela API ---
    SELECT SINGLE alvos FROM zaig_permis
      WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela' INTO @DATA(lv_alvos).
    out->write( |Perfil CONSULTA, sap_ler_tabela, antes: { lv_alvos }| ).
    IF zcl_aig_ferramentas=>na_lista( iv_nome = c_tabela iv_lista = lv_alvos ) = abap_false.
      mcp( iv_titulo = |antes de adaptar: { c_tabela } barrada| iv_espera = `ALVO_FORA_DA_LISTA` ).
      DATA(lv_novos) = CONV zaig_permis-alvos( |{ lv_alvos }, { c_tabela }| ).
      MODIFY ENTITIES OF zr_aig_perfil
        ENTITY Permissao UPDATE FIELDS ( Alvos )
        WITH VALUE #( ( PerfilId = 'CONSULTA' Ferramenta = 'sap_ler_tabela'
                        %is_draft = if_abap_behv=>mk-off Alvos = lv_novos ) )
        FAILED DATA(ls_falhou) REPORTED DATA(ls_relato).
      COMMIT ENTITIES RESPONSE OF zr_aig_perfil FAILED DATA(ls_falhou_c) REPORTED DATA(ls_relato_c).
      out->write( |API (RAP): UPDATE da permissao; falhas no modify: { lines( ls_falhou-permissao ) }, no commit: { lines( ls_falhou_c-permissao ) }| ).
    ELSE.
      out->write( |({ c_tabela } ja estava na lista: o perfil ja foi adaptado numa rodada anterior)| ).
    ENDIF.
    SELECT SINGLE alvos FROM zaig_permis
      WHERE perfil_id = 'CONSULTA' AND ferramenta = 'sap_ler_tabela' INTO @lv_alvos.
    out->write( |Perfil CONSULTA, sap_ler_tabela, depois: { lv_alvos }| ).
    mcp( iv_titulo = |depois de adaptar: { c_tabela } permitida| iv_espera = `"isError":false` ).
    out->write( ` ` ).

    " --- 2. Suspender e Reativar pela acao do app ---
    MODIFY ENTITIES OF zr_aig_agente
      ENTITY Agente EXECUTE suspender
      FROM VALUE #( ( AgenteId = zcl_aig_prova=>c_agente %is_draft = if_abap_behv=>mk-off ) )
      FAILED DATA(ls_falhou_s) REPORTED DATA(ls_relato_s).
    COMMIT ENTITIES RESPONSE OF zr_aig_agente FAILED DATA(ls_falhou_sc) REPORTED DATA(ls_relato_sc).
    SELECT SINGLE estado, motivo FROM zaig_agente WHERE agente_id = @zcl_aig_prova=>c_agente INTO @DATA(ls_estado).
    out->write( |Acao "Suspender agente": estado={ ls_estado-estado } motivo="{ ls_estado-motivo }" falhas={ lines( ls_falhou_s-agente ) + lines( ls_falhou_sc-agente ) }| ).
    mcp( iv_titulo = `agente suspenso pelo app: MCP barra` iv_espera = `AGENTE_SUSPENSO` ).

    MODIFY ENTITIES OF zr_aig_agente
      ENTITY Agente EXECUTE reativar
      FROM VALUE #( ( AgenteId = zcl_aig_prova=>c_agente %is_draft = if_abap_behv=>mk-off ) )
      FAILED DATA(ls_falhou_r) REPORTED DATA(ls_relato_r).
    COMMIT ENTITIES RESPONSE OF zr_aig_agente FAILED DATA(ls_falhou_rc) REPORTED DATA(ls_relato_rc).
    SELECT SINGLE estado, motivo FROM zaig_agente WHERE agente_id = @zcl_aig_prova=>c_agente INTO @ls_estado.
    out->write( |Acao "Reativar": estado={ ls_estado-estado } falhas={ lines( ls_falhou_r-agente ) + lines( ls_falhou_rc-agente ) }| ).
    mcp( iv_titulo = `agente reativado pelo app: MCP libera` iv_espera = `"isError":false` ).

    out->write( ` ` ).
    out->write( |Resultado: { COND string( WHEN mv_falhas = 0 THEN `todos os passos passaram` ELSE |{ mv_falhas } passo(s) falharam| ) }| ).
  ENDMETHOD.
ENDCLASS.

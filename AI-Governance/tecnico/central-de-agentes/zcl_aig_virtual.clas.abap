CLASS zcl_aig_virtual DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: "gerar o servidor MCP".
* Calcula, para cada agente, o endereco do servidor MCP neste SAP e o trecho pronto para o mcp.json do
* cliente MCP (Claude, Copilot etc.). A senha do usuario tecnico nunca passa pela Central: o trecho leva
* so o lugar dela.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
    CLASS-METHODS endereco
      RETURNING VALUE(rv_url) TYPE string.
    CLASS-METHODS mcp_json
      IMPORTING iv_usuario     TYPE clike
      RETURNING VALUE(rv_json) TYPE string.
ENDCLASS.

CLASS zcl_aig_virtual IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZC_AIG_AGENTE'.
      INSERT CONV #( 'USUARIO' ) INTO TABLE et_requested_orig_elements.
      INSERT CONV #( 'PERFILID' ) INTO TABLE et_requested_orig_elements.
      INSERT CONV #( 'AGENTEID' ) INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    " 25/11/2026 (F5, a ficha 360): a politica em frases e os atalhos para a investigacao e o Monitor MCP
    DATA lt_agentes TYPE STANDARD TABLE OF zc_aig_agente WITH DEFAULT KEY.
    lt_agentes = CORRESPONDING #( it_original_data ).
    DATA(lv_url) = endereco( ).
    SELECT perfil_id, nome FROM zaig_perfil INTO TABLE @DATA(lt_perfis).
    LOOP AT lt_agentes ASSIGNING FIELD-SYMBOL(<ls_agente>).
      <ls_agente>-Endereco = lv_url.
      <ls_agente>-McpJson  = mcp_json( <ls_agente>-Usuario ).
      <ls_agente>-PoliticaNome = VALUE #( lt_perfis[ perfil_id = <ls_agente>-PerfilId ]-nome OPTIONAL ).
      IF <ls_agente>-PerfilId IS NOT INITIAL.
        <ls_agente>-PoliticaFrases = concat_lines_of(
          table = zcl_aig_politica=>frases( CONV #( <ls_agente>-PerfilId ) ) sep = cl_abap_char_utilities=>newline ).
      ENDIF.
      <ls_agente>-LinkInvestigacao  = |#AigInvestigacao-display?sujeito={ <ls_agente>-AgenteId }|.
      <ls_agente>-TextoInvestigacao = |O que { <ls_agente>-AgenteId } está fazendo|.
      <ls_agente>-LinkMonitor       = `#AigMonitor-analyze`.
      <ls_agente>-TextoMonitor      = `Abrir o Monitor MCP`.
    ENDLOOP.
    ct_calculated_data = CORRESPONDING #( lt_agentes ).
  ENDMETHOD.

  METHOD endereco.
    DATA lv_host      TYPE string.
    DATA lv_porta     TYPE string.
    DATA lv_protocolo TYPE string.
    cl_http_server=>if_http_server~get_location(
      IMPORTING host = lv_host port = lv_porta out_protocol = lv_protocolo ).
    rv_url = |{ to_lower( lv_protocolo ) }://{ lv_host }:{ lv_porta }{ zcl_aig_porta=>c_caminho }?sap-client={ sy-mandt }|.
  ENDMETHOD.

  METHOD mcp_json.
    DATA(lv_nl) = cl_abap_char_utilities=>newline.
    rv_json = `{` && lv_nl
      && `  "mcpServers": {` && lv_nl
      && `    "` && zcl_aig_porta=>c_servidor && `": {` && lv_nl
      && `      "type": "http",` && lv_nl
      && `      "url": "` && endereco( ) && `",` && lv_nl
      && `      "headers": { "Authorization": "Basic <base64 de ` && iv_usuario && `:senha>" }` && lv_nl
      && `    }` && lv_nl
      && `  }` && lv_nl
      && `}`.
  ENDMETHOD.
ENDCLASS.

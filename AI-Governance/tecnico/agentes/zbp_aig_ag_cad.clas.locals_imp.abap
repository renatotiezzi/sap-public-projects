CLASS lhc_agente DEFINITION INHERITING FROM cl_abap_behavior_handler.
  PRIVATE SECTION.
    METHODS get_global_authorizations FOR GLOBAL AUTHORIZATION
      IMPORTING REQUEST requested_authorizations FOR AgenteProduto RESULT result.
    METHODS testarconexao FOR MODIFY
      IMPORTING keys FOR ACTION AgenteProduto~testarConexao RESULT result.
    METHODS trocaria FOR MODIFY
      IMPORTING keys FOR ACTION AgenteProduto~trocarIa RESULT result.
    METHODS conferiria FOR VALIDATE ON SAVE
      IMPORTING keys FOR AgenteProduto~conferirIa.
    " A mensagem 00/001 junta quatro pedacos de 50 letras: o texto inteiro chega a tela, sem corte
    METHODS msg
      IMPORTING iv_texto      TYPE string
                iv_grave      TYPE if_abap_behv_message=>t_severity
      RETURNING VALUE(ro_msg) TYPE REF TO if_abap_behv_message.
ENDCLASS.

CLASS lhc_agente IMPLEMENTATION.
  METHOD msg.
    " Corta em palavras: cada pedaco termina numa letra e o espaco vai no comeco do seguinte
    " (o espaco do fim de um pedaco some ao juntar)
    DATA lt_v TYPE string_table.
    DATA(lv) = iv_texto.
    WHILE lv IS NOT INITIAL AND lines( lt_v ) < 4.
      DATA(lv_n) = nmin( val1 = 50 val2 = strlen( lv ) ).
      IF lv_n = 50 AND strlen( lv ) > 50.
        DATA(lv_corte) = find( val = substring( val = lv len = 50 ) sub = ` ` occ = -1 ).
        IF lv_corte > 0.
          lv_n = lv_corte.
        ENDIF.
      ENDIF.
      APPEND substring( val = lv len = lv_n ) TO lt_v.
      lv = substring( val = lv off = lv_n ).
    ENDWHILE.
    ro_msg = new_message( id = '00' number = '001' severity = iv_grave
                          v1 = VALUE #( lt_v[ 1 ] OPTIONAL ) v2 = VALUE #( lt_v[ 2 ] OPTIONAL )
                          v3 = VALUE #( lt_v[ 3 ] OPTIONAL ) v4 = VALUE #( lt_v[ 4 ] OPTIONAL ) ).
  ENDMETHOD.

  METHOD get_global_authorizations.
    " Mudar a IA de um agente do produto e testar a conta: o mesmo papel de quem administra a auditoria
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    DATA(lv_pode) = COND #( WHEN sy-subrc = 0 THEN if_abap_behv=>auth-allowed ELSE if_abap_behv=>auth-unauthorized ).
    IF requested_authorizations-%update = if_abap_behv=>mk-on.
      result-%update = lv_pode.
    ENDIF.
    IF requested_authorizations-%action-testarConexao = if_abap_behv=>mk-on.
      result-%action-testarConexao = lv_pode.
    ENDIF.
    IF requested_authorizations-%action-trocarIa = if_abap_behv=>mk-on.
      result-%action-trocarIa = lv_pode.
    ENDIF.
  ENDMETHOD.

  METHOD testarconexao.
    READ ENTITIES OF zr_aig_ag_cad IN LOCAL MODE
      ENTITY AgenteProduto FIELDS ( AgenteId Adaptador Modelo ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_agentes).
    LOOP AT lt_agentes INTO DATA(ls_agente).
      DATA(lv_adaptador) = COND zaig_ag_chave-adaptador( WHEN ls_agente-Adaptador IS INITIAL
                                                           THEN zcl_aig_ia_anthropic=>c_adaptador
                                                           ELSE ls_agente-Adaptador ).
      SELECT SINGLE @abap_true FROM zaig_ag_chave
        WHERE adaptador = @lv_adaptador AND segredo <> @space INTO @DATA(lv_conta).
      IF lv_conta = abap_false.
        APPEND VALUE #( %tky = ls_agente-%tky
                        %msg = msg( iv_grave = if_abap_behv_message=>severity-warning iv_texto = |A conta { lv_adaptador } ainda não está cadastrada. Quem tem a chave roda o programa ZAIG_AG_CONTA (SA38) e digita lá; ela nunca aparece nesta tela.| ) )
          TO reported-agenteproduto.
      ELSE.
        DATA lo_ia TYPE REF TO zif_aig_ia.
        IF lv_adaptador = zcl_aig_ia_saphub=>c_adaptador.
          lo_ia = NEW zcl_aig_ia_saphub( ).
        ELSE.
          lo_ia = NEW zcl_aig_ia_anthropic( ).
        ENDIF.
        GET RUN TIME FIELD DATA(lv_t0).
        DATA(ls_resp) = lo_ia->conversar(
          iv_sistema     = `Teste de conexão do AI Governance. Responda só: OK.`
          it_mensagens   = VALUE #( ( papel = `user` texto = `ping` ) )
          it_ferramentas = VALUE #( )
          iv_modelo      = CONV #( ls_agente-Modelo )
          iv_max_tokens  = 5 ).
        GET RUN TIME FIELD DATA(lv_t1).
        DATA(lv_ms) = ( lv_t1 - lv_t0 ) / 1000.
        IF ls_resp-parada = `erro`.
          " o texto do erro vem do provedor (status e tipo); a chave nunca entra nele
          APPEND VALUE #( %tky = ls_agente-%tky
                          %msg = msg( iv_grave = if_abap_behv_message=>severity-error iv_texto = |{ ls_agente-AgenteId }: a conexão falhou. { ls_resp-erro }| ) )
            TO reported-agenteproduto.
        ELSE.
          APPEND VALUE #( %tky = ls_agente-%tky
                          %msg = msg( iv_grave = if_abap_behv_message=>severity-success iv_texto = |{ ls_agente-AgenteId }: conexão ok com { lv_adaptador } ({ ls_agente-Modelo }), | &&
                                       |resposta em { lv_ms } ms, { ls_resp-tokens_entrada + ls_resp-tokens_saida } tokens.| ) )
            TO reported-agenteproduto.
        ENDIF.
      ENDIF.
      CLEAR lv_conta.
    ENDLOOP.
    result = VALUE #( FOR ls IN lt_agentes ( %tky = ls-%tky %param = CORRESPONDING #( ls ) ) ).
  ENDMETHOD.

  METHOD trocaria.
    " A IA, o modelo e os tetos pela tela; o que vier em branco fica como esta. A validacao confere no save.
    READ ENTITIES OF zr_aig_ag_cad IN LOCAL MODE
      ENTITY AgenteProduto FIELDS ( Adaptador Modelo MaxPassos MaxTokensDia ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_atual).
    MODIFY ENTITIES OF zr_aig_ag_cad IN LOCAL MODE
      ENTITY AgenteProduto UPDATE FIELDS ( Adaptador Modelo MaxPassos MaxTokensDia )
      WITH VALUE #( FOR k IN keys
                    LET a = VALUE #( lt_atual[ AgenteId = k-AgenteId ] OPTIONAL ) IN
                    ( %tky         = k-%tky
                      Adaptador    = COND #( WHEN k-%param-Adaptador IS INITIAL THEN a-Adaptador ELSE to_upper( k-%param-Adaptador ) )
                      Modelo       = COND #( WHEN k-%param-Modelo IS INITIAL THEN a-Modelo ELSE k-%param-Modelo )
                      MaxPassos    = COND #( WHEN k-%param-MaxPassos IS INITIAL THEN a-MaxPassos ELSE k-%param-MaxPassos )
                      MaxTokensDia = COND #( WHEN k-%param-MaxTokensDia IS INITIAL THEN a-MaxTokensDia ELSE k-%param-MaxTokensDia ) ) )
      FAILED failed REPORTED reported.
    READ ENTITIES OF zr_aig_ag_cad IN LOCAL MODE
      ENTITY AgenteProduto ALL FIELDS WITH CORRESPONDING #( keys ) RESULT DATA(lt_novo).
    result = VALUE #( FOR n IN lt_novo ( %tky = n-%tky %param = CORRESPONDING #( n ) ) ).
  ENDMETHOD.

  METHOD conferiria.
    READ ENTITIES OF zr_aig_ag_cad IN LOCAL MODE
      ENTITY AgenteProduto FIELDS ( Adaptador Modelo MaxPassos MaxTokensDia ) WITH CORRESPONDING #( keys )
      RESULT DATA(lt_agentes).
    LOOP AT lt_agentes INTO DATA(ls_agente).
      DATA(lv_erro) = COND string(
        WHEN ls_agente-Adaptador <> zcl_aig_ia_anthropic=>c_adaptador AND ls_agente-Adaptador <> zcl_aig_ia_saphub=>c_adaptador
          THEN |A IA tem de ser ANTHROPIC ou SAPHUB.|
        WHEN ls_agente-Modelo IS INITIAL THEN |Informe o modelo.|
        WHEN ls_agente-MaxPassos < 1 OR ls_agente-MaxPassos > 50 THEN |O máximo de passos vai de 1 a 50.|
        WHEN ls_agente-MaxTokensDia < 1000 THEN |O teto de tokens por dia tem de ser pelo menos 1.000.| ).
      IF lv_erro IS NOT INITIAL.
        APPEND VALUE #( %tky = ls_agente-%tky ) TO failed-agenteproduto.
        APPEND VALUE #( %tky = ls_agente-%tky
                        %msg = msg( iv_grave = if_abap_behv_message=>severity-error iv_texto = lv_erro ) )
          TO reported-agenteproduto.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

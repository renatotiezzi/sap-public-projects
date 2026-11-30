CLASS zcl_aig_bloqueio DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: quem saiu do caminho.
* Cruza os achados gravados do Monitor MCP (ZAIG_RX_ACHADO) com os agentes da Central. O usuario tecnico de um
* agente so deveria aparecer no endereco MCP; se aparece no Raio-X por outro caminho (RFC, ADT, SAP GUI,
* OData, leitura generica de tabela), esta fora do caminho.
* 25/11/2026, catalogo unico: e a regra F01 (a R19 da governanca e este cruzamento viraram uma so). Ela obedece ao
* interruptor e as excecoes do catalogo (ZAIG_RG_EST, ZAIG_RG_EXC); as regras do log que contam sao as L de
* ZCL_AIG_CATALOGO=>REGRAS_DA_F01 (com os IDs antigos do Raio-X, pelo de/para, para o achado gravado antes).
* Modo (ZAIG_CONFIG): D desligado (padrao), A avisar (so grava), B bloquear (suspende o agente e trava o usuario).
* Travas que nao dependem de configuracao:
*   - so trava usuario cadastrado como agente; nunca usuario de pessoa (dialogo), usuario padrao da SAP
*     nem o usuario que roda a ronda;
*   - com a simulacao ligada, grava o que faria e nao muda nada;
*   - no laboratorio (licenca com marca de laboratorio, *-LAB*), a simulacao e forcada aqui no codigo.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES ty_t_fora TYPE STANDARD TABLE OF zaig_fora WITH EMPTY KEY.
    "! Roda o cruzamento. iv_modo vazio = o modo da configuracao; iv_simular forca a simulacao
    CLASS-METHODS rodar
      IMPORTING iv_modo        TYPE zaig_config-modo_bloqueio OPTIONAL
                iv_simular     TYPE abap_bool DEFAULT abap_false
                iv_dias        TYPE i DEFAULT 1
      RETURNING VALUE(rt_fora) TYPE ty_t_fora.
    "! Por que este usuario nunca e travado (vazio = pode travar)
    CLASS-METHODS motivo_para_nao_travar
      IMPORTING iv_usuario       TYPE clike
      RETURNING VALUE(rv_motivo) TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS travar
      IMPORTING iv_usuario   TYPE clike
      RETURNING VALUE(rv_ok) TYPE abap_bool.
ENDCLASS.

CLASS zcl_aig_bloqueio IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    " Mostra o que o modo Bloquear faria, sem mudar nada
    DATA(lt_fora) = rodar( iv_modo = 'B' iv_simular = abap_true iv_dias = 7 ).
    out->write( |Bloqueio em simulacao (modo Bloquear, ultimos 7 dias): { lines( lt_fora ) } achado(s) de agente fora do caminho| ).
    LOOP AT lt_fora INTO DATA(ls_fora).
      out->write( |{ ls_fora-dia DATE = ISO } { ls_fora-hora TIME = ISO } { ls_fora-agente_id } { ls_fora-usuario } |
               && |{ ls_fora-regra } { ls_fora-nome_regra } x{ ls_fora-qtd } -> { ls_fora-acao }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD rodar.
    DATA lr_regras TYPE RANGE OF zaig_rx_achado-regra.
    DATA lt_novos  TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    DATA ls_fora   TYPE zaig_fora.
    DATA lv_agora  TYPE timestampl.
    DATA lv_acao   TYPE string.
    DATA lv_texto  TYPE zaig_agente-motivo.

    DATA(ls_licenca) = zcl_aig_licenca=>conferir( ).
    IF ls_licenca-valida = abap_false.
      RETURN.
    ENDIF.
    SELECT SINGLE * FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(ls_config).
    DATA(lv_modo) = COND zaig_config-modo_bloqueio( WHEN iv_modo IS NOT INITIAL THEN iv_modo ELSE ls_config-modo_bloqueio ).
    IF lv_modo <> 'A' AND lv_modo <> 'B'.
      RETURN.
    ENDIF.
    " A simulacao: pedida, configurada, sem configuracao gravada, ou forcada no laboratorio
    DATA(lv_simular) = xsdbool( iv_simular = abap_true OR ls_config-simulacao = 'X' OR ls_config-id IS INITIAL
                                OR ls_licenca-marca CP '*-LAB*' ).

    " A F01 desligada no app Regras nao roda; as regras do log que contam (os IDs novos e os antigos)
    IF zcl_aig_catalogo=>ligada( 'F01' ) = abap_false.
      RETURN.
    ENDIF.
    LOOP AT zcl_aig_catalogo=>codigos( zcl_aig_catalogo=>regras_da_f01( ) ) INTO DATA(ls_cod).
      APPEND VALUE #( sign = 'I' option = 'EQ' low = ls_cod-low ) TO lr_regras.
    ENDLOOP.
    DATA(lv_desde) = CONV d( sy-datum - iv_dias ).
    GET TIME STAMP FIELD lv_agora.

    SELECT * FROM zaig_agente INTO TABLE @DATA(lt_agentes).
    LOOP AT lt_agentes INTO DATA(ls_agente) WHERE usuario IS NOT INITIAL.
      " A excecao da F01 tira a IA do cruzamento, como qualquer outra regra
      IF zcl_aig_catalogo=>isenta( iv_id = 'F01' iv_sujeito = ls_agente-agente_id ) = abap_true.
        CONTINUE.
      ENDIF.
      SELECT * FROM zaig_rx_achado
        WHERE usuario = @ls_agente-usuario AND dia >= @lv_desde AND regra IN @lr_regras
        ORDER BY dia, hora, regra, ip
        INTO TABLE @DATA(lt_achados).
      " So o achado que ainda nao teve acao de verdade
      CLEAR lt_novos.
      LOOP AT lt_achados INTO DATA(ls_achado).
        SELECT SINGLE executado FROM zaig_fora
          WHERE agente_id = @ls_agente-agente_id AND dia = @ls_achado-dia AND hora = @ls_achado-hora
            AND regra = @ls_achado-regra AND ip = @ls_achado-ip
          INTO @DATA(lv_executado).
        IF sy-subrc = 0 AND lv_executado = 'X'.
          CONTINUE.
        ENDIF.
        APPEND ls_achado TO lt_novos.
      ENDLOOP.
      IF lt_novos IS INITIAL.
        CONTINUE.
      ENDIF.

      SELECT SINGLE ustyp FROM usr02 WHERE bname = @ls_agente-usuario INTO @DATA(lv_tipo).
      IF sy-subrc <> 0.
        CLEAR lv_tipo.
      ENDIF.
      DATA(lv_nao_trava) = motivo_para_nao_travar( ls_agente-usuario ).
      DATA(lv_executou)  = abap_false.

      CASE lv_modo.
        WHEN 'A'.
          lv_acao = |Aviso: o agente { ls_agente-agente_id } usou o SAP por fora do endereço MCP. Nada foi alterado.|.
        WHEN 'B'.
          IF lv_simular = abap_true.
            lv_acao = |Simulação: suspenderia o agente { ls_agente-agente_id }|
              && COND string( WHEN lv_nao_trava IS INITIAL THEN | e travaria o usuário { ls_agente-usuario }.|
                              ELSE |; não travaria o usuário { ls_agente-usuario }: { lv_nao_trava }.| ).
          ELSE.
            " A acao de verdade, uma vez por agente
            lv_texto = |Fora do caminho: { lines( lt_novos ) } achado(s) do Raio-X fora do endereço MCP.|.
            UPDATE zaig_agente SET estado = 'S', motivo = @lv_texto, alterado_por = @sy-uname,
                                   alterado_em = @lv_agora, local_alterado_em = @lv_agora
              WHERE agente_id = @ls_agente-agente_id.
            lv_acao = |Agente { ls_agente-agente_id } suspenso|.
            IF lv_nao_trava IS INITIAL.
              IF travar( ls_agente-usuario ) = abap_true.
                lv_acao = lv_acao && | e usuário { ls_agente-usuario } travado.|.
              ELSE.
                lv_acao = lv_acao && |; a trava do usuário { ls_agente-usuario } falhou.|.
              ENDIF.
            ELSE.
              lv_acao = lv_acao && |; usuário { ls_agente-usuario } não travado: { lv_nao_trava }.|.
            ENDIF.
            lv_executou = abap_true.
          ENDIF.
      ENDCASE.

      LOOP AT lt_novos INTO ls_achado.
        CLEAR ls_fora.
        ls_fora-agente_id    = ls_agente-agente_id.
        ls_fora-dia          = ls_achado-dia.
        ls_fora-hora         = ls_achado-hora.
        ls_fora-regra        = ls_achado-regra.
        ls_fora-ip           = ls_achado-ip.
        ls_fora-usuario      = ls_agente-usuario.
        ls_fora-tipo_usuario = lv_tipo.
        ls_fora-nome_regra   = zcl_aig_catalogo=>titulo( iv_id = ls_achado-regra iv_origem = zcl_aig_catalogo=>c_log ).
        ls_fora-gravidade    = ls_achado-gravidade.
        ls_fora-qtd          = ls_achado-qtd.
        ls_fora-detalhe      = ls_achado-detalhe.
        ls_fora-modo         = lv_modo.
        ls_fora-simulacao    = lv_simular.
        ls_fora-acao         = lv_acao.
        ls_fora-executado    = lv_executou.
        ls_fora-visto_em     = lv_agora.
        MODIFY zaig_fora FROM @ls_fora.
        APPEND ls_fora TO rt_fora.
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.
  ENDMETHOD.

  METHOD motivo_para_nao_travar.
    DATA lv_usuario TYPE xubname.
    lv_usuario = iv_usuario.
    SELECT SINGLE ustyp FROM usr02 WHERE bname = @lv_usuario INTO @DATA(lv_tipo).
    IF sy-subrc <> 0.
      rv_motivo = `o usuário não existe no SAP`.
    ELSEIF lv_tipo = 'A'.
      rv_motivo = `é usuário de pessoa (diálogo)`.
    ELSEIF lv_usuario = sy-uname.
      rv_motivo = `é o usuário que roda a ronda`.
    ELSEIF lv_usuario CP 'SAP*' OR lv_usuario = 'DDIC' OR lv_usuario = 'TMSADM' OR lv_usuario = 'EARLYWATCH'.
      rv_motivo = `é usuário padrão da SAP`.
    ELSE.
      SELECT SINGLE agente_id FROM zaig_agente WHERE usuario = @lv_usuario INTO @DATA(lv_agente).
      IF sy-subrc <> 0.
        rv_motivo = `não está cadastrado como agente`.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD travar.
    DATA lt_retorno TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.
    DATA lv_usuario TYPE bapibname-bapibname.
    " A ultima conferencia antes da trava: nunca pessoa, nunca quem nao e agente
    IF motivo_para_nao_travar( iv_usuario ) IS NOT INITIAL.
      RETURN.
    ENDIF.
    lv_usuario = iv_usuario.
    CALL FUNCTION 'BAPI_USER_LOCK'
      EXPORTING
        username = lv_usuario
      TABLES
        return   = lt_retorno.
    LOOP AT lt_retorno TRANSPORTING NO FIELDS WHERE type = 'E' OR type = 'A'.
      RETURN.
    ENDLOOP.
    rv_ok = abap_true.
  ENDMETHOD.
ENDCLASS.

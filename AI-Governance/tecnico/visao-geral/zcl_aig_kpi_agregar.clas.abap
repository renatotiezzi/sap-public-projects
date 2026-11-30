CLASS zcl_aig_kpi_agregar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (F1 do plano da nota 9): os numeros da Visao geral.
* Recalcula a ZAIG_KPI_DIA (dia x hora x tipo x agente x motivo) a partir de:
*   ZAIG_CHAMADA   -> CHAMADA (permitida), BARRADA, ERRO; o motivo e o da porta
*   ZAIG_FORA      -> FORA (IA cadastrada vista entrando sem a porta); o motivo e a regra
* Desde 25/11/2026 (catalogo unico): o motivo da chamada com regra e o ID e o nome do catalogo ("P06 Senha..."),
* e o da entrada por fora e a F01 com a regra do log que a pegou ("F01 pela L10"); o ID antigo passa pelo de/para.
*   ZAIG_RX_I_CASO -> CASO (um usuario num dia, so os em aberto); o motivo e a pior gravidade
* O agente do caso (e da chamada barrada antes de identificar o agente) e o agente cadastrado com aquele
* usuario SAP, quando ha um so; senao, o proprio usuario.
* Os jobs (ZAIG_KPI_DIA diario com 35 dias, ZAIG_KPI_HORA de hora em hora com 2 dias) sao
* agendados pela ZCL_AIG_KPI_INSTALAR, que roda o programa ZAIG_KPI_AGREGAR.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS recalcular
      IMPORTING iv_dias          TYPE i DEFAULT 35
      RETURNING VALUE(rv_linhas) TYPE i.
ENDCLASS.

CLASS zcl_aig_kpi_agregar IMPLEMENTATION.
  METHOD recalcular.
    TYPES: BEGIN OF ty_k,
             dia    TYPE d,
             hora   TYPE n LENGTH 2,
             tipo   TYPE c LENGTH 10,
             agente TYPE c LENGTH 20,
             motivo TYPE c LENGTH 40,
             qtd    TYPE i,
           END OF ty_k.
    DATA lt_k TYPE HASHED TABLE OF ty_k WITH UNIQUE KEY dia hora tipo agente motivo.
    DATA ls_k TYPE ty_k.
    DATA lt_db TYPE STANDARD TABLE OF zaig_kpi_dia WITH EMPTY KEY.

    DATA(lv_de) = CONV d( sy-datum - iv_dias + 1 ).
    GET TIME STAMP FIELD DATA(lv_agora).

    " Os agentes cadastrados, pelo usuario SAP (para dar nome ao caso)
    " So vale quando o usuario tem um agente so (o RXTIEZZI, por exemplo, e pessoa e tem dois agentes de teste)
    SELECT usuario, MIN( agente_id ) AS agente_id FROM zaig_agente WHERE usuario <> @space
           GROUP BY usuario HAVING COUNT(*) = 1 INTO TABLE @DATA(lt_ag).
    SORT lt_ag BY usuario.

    " 1. As chamadas pela porta
    " Chamada = a acao da IA (tools/call); o aperto de mao do MCP so conta quando a porta barrou (F6, 25/11)
    SELECT dia, hora, agente_id, usuario, resultado, motivo, regra FROM zaig_chamada
           WHERE dia >= @lv_de AND ( metodo = 'tools/call' OR resultado = 'B' ) INTO TABLE @DATA(lt_ch).
    LOOP AT lt_ch INTO DATA(ls_ch).
      CLEAR ls_k.
      ls_k-dia    = ls_ch-dia.
      ls_k-hora   = ls_ch-hora(2).
      ls_k-tipo   = SWITCH #( ls_ch-resultado WHEN 'P' THEN `CHAMADA` WHEN 'B' THEN `BARRADA` ELSE `ERRO` ).
      " Sem agente na chamada (barrada antes de identificar): o agente do usuario SAP, se houver um so
      IF ls_ch-agente_id IS INITIAL AND ls_ch-usuario IS NOT INITIAL.
        READ TABLE lt_ag INTO DATA(ls_agu) WITH KEY usuario = ls_ch-usuario BINARY SEARCH.
        IF sy-subrc = 0.
          ls_ch-agente_id = ls_agu-agente_id.
        ENDIF.
      ENDIF.
      ls_k-agente = COND #( WHEN ls_ch-agente_id IS NOT INITIAL THEN ls_ch-agente_id
                            WHEN ls_ch-usuario IS NOT INITIAL THEN ls_ch-usuario ELSE `(sem agente)` ).
      " Sem licenca e falha do produto, nao do agente: fica a parte, como no Guardrails e na Central (F6, 25/11)
      IF ls_ch-motivo = 'SEM_LICENCA'.
        ls_k-agente = `(sem licença)`.
      ENDIF.
      ls_k-motivo = COND #( WHEN ls_ch-regra IS NOT INITIAL AND ls_ch-resultado = 'B'
                            THEN zcl_aig_catalogo=>rotulo( iv_id = ls_ch-regra iv_origem = zcl_aig_catalogo=>c_porta )
                            WHEN ls_ch-motivo IS INITIAL THEN `-` ELSE ls_ch-motivo ).
      ls_k-qtd    = 1.
      COLLECT ls_k INTO lt_k.
    ENDLOOP.

    " 2. Quem entrou por fora da porta
    SELECT dia, hora, agente_id, nome_regra, regra FROM zaig_fora
           WHERE dia >= @lv_de INTO TABLE @DATA(lt_fo).
    LOOP AT lt_fo INTO DATA(ls_fo).
      CLEAR ls_k.
      ls_k-dia    = ls_fo-dia.
      ls_k-hora   = ls_fo-hora(2).
      ls_k-tipo   = `FORA`.
      ls_k-agente = ls_fo-agente_id.
      ls_k-motivo = |F01 pela { zcl_aig_catalogo=>rotulo( iv_id = ls_fo-regra iv_origem = zcl_aig_catalogo=>c_log ) }|.
      ls_k-qtd    = 1.
      COLLECT ls_k INTO lt_k.
    ENDLOOP.

    " 3. Os casos do Raio-X em aberto (um usuario num dia), com a hora do primeiro achado
    SELECT Dia, Usuario, GravidadeNum FROM zaig_rx_i_caso
           WHERE Dia >= @lv_de INTO TABLE @DATA(lt_ca).
    SELECT dia, usuario, MIN( hora ) AS hora FROM zaig_rx_achado
           WHERE dia >= @lv_de AND regra <> 'OK'
           GROUP BY dia, usuario INTO TABLE @DATA(lt_hr).
    SORT lt_hr BY dia usuario.
    LOOP AT lt_ca INTO DATA(ls_ca).
      CLEAR ls_k.
      ls_k-dia = ls_ca-Dia.
      READ TABLE lt_hr INTO DATA(ls_hr) WITH KEY dia = ls_ca-Dia usuario = ls_ca-Usuario BINARY SEARCH.
      ls_k-hora = COND #( WHEN sy-subrc = 0 THEN ls_hr-hora(2) ELSE '00' ).
      ls_k-tipo = `CASO`.
      READ TABLE lt_ag INTO DATA(ls_ag) WITH KEY usuario = ls_ca-Usuario BINARY SEARCH.
      ls_k-agente = COND #( WHEN sy-subrc = 0 THEN ls_ag-agente_id
                            WHEN ls_ca-Usuario IS INITIAL THEN `(sem usuario)` ELSE ls_ca-Usuario ).
      ls_k-motivo = SWITCH #( ls_ca-GravidadeNum WHEN 3 THEN `CRITICA` WHEN 2 THEN `ALTA` WHEN 1 THEN `MEDIA` ELSE `BAIXA` ).
      ls_k-qtd    = 1.
      COLLECT ls_k INTO lt_k.
    ENDLOOP.

    lt_db = VALUE #( FOR k IN lt_k ( dia = k-dia hora = k-hora tipo = k-tipo agente = k-agente
                                     motivo = k-motivo qtd = k-qtd atualizado = lv_agora ) ).
    DELETE FROM zaig_kpi_dia WHERE dia >= @lv_de.
    INSERT zaig_kpi_dia FROM TABLE @lt_db.
    rv_linhas = lines( lt_db ).
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(lv_n) = recalcular( 35 ).
    COMMIT WORK.
    out->write( |ZAIG_KPI_DIA: { lv_n } linha(s) nos ultimos 35 dias| ).
    SELECT tipo, SUM( qtd ) AS qtd FROM zaig_kpi_dia GROUP BY tipo INTO TABLE @DATA(lt_t).
    LOOP AT lt_t INTO DATA(ls_t).
      out->write( |  { ls_t-tipo }: { ls_t-qtd }| ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.


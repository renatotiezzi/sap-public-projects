CLASS zcl_aig_ag_motor DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: o motor dos agentes.
* A cada rodada (o job ZAIG_AG_MOTOR, de 5 em 5 minutos): 1) pergunta a cada agente ligado o que entrou de
* novo (o gatilho) e o que a agenda pede, e poe na fila sem repetir; 2) tira da fila e roda cada pedido.
* Rodar um pedido: a conversa com a IA escolhida (adaptador), as ferramentas so pela porta da Central
* (ZCL_AIG_PORTA, com o agente cadastrado: as mesmas conferencias e o mesmo registro de qualquer IA),
* cada passo gravado em ZAIG_AG_PASSO e o relatorio em ZAIG_AG_RELAT. O agente nunca decide nem grava no SAP.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_rodada,
             enfileirados TYPE i,
             executados   TYPE i,
             com_erro     TYPE i,
             mensagens    TYPE string_table,
           END OF ty_rodada.
    "! Uma rodada: o gatilho e a agenda de todos os agentes ligados, depois a fila
    CLASS-METHODS rodar
      IMPORTING iv_max_execucoes TYPE i DEFAULT 5
      RETURNING VALUE(rs_rodada) TYPE ty_rodada.
    "! Poe um pedido na fila (o botao "investigar" do monitor usa este)
    CLASS-METHODS pedir
      IMPORTING iv_agente_id   TYPE zaig_ag_cad-agente_id
                iv_objeto_tipo TYPE zaig_ag_fila-objeto_tipo
                iv_objeto_id   TYPE zaig_ag_fila-objeto_id
                iv_motivo      TYPE zaig_ag_fila-motivo
                iv_origem      TYPE zaig_ag_fila-origem DEFAULT 'BOTAO'
                iv_repetir     TYPE abap_bool DEFAULT abap_true
      RETURNING VALUE(rv_novo) TYPE abap_bool.
    "! Roda um pedido da fila agora (sem esperar o job)
    CLASS-METHODS executar
      IMPORTING is_fila        TYPE zaig_ag_fila
      RETURNING VALUE(rv_exec) TYPE sysuuid_x16.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_tool,
             name        TYPE string,
             description TYPE string,
             inputschema TYPE REF TO data,
           END OF ty_tool,
           BEGIN OF ty_lista,
             tools TYPE STANDARD TABLE OF ty_tool WITH EMPTY KEY,
           END OF ty_lista,
           BEGIN OF ty_conteudo,
             type TYPE string,
             text TYPE string,
           END OF ty_conteudo,
           BEGIN OF ty_res_call,
             content TYPE STANDARD TABLE OF ty_conteudo WITH EMPTY KEY,
             iserror TYPE abap_bool,
           END OF ty_res_call,
           BEGIN OF ty_erro_rpc,
             code    TYPE i,
             message TYPE string,
           END OF ty_erro_rpc,
           BEGIN OF ty_rpc_lista,
             result TYPE ty_lista,
             error  TYPE ty_erro_rpc,
           END OF ty_rpc_lista,
           BEGIN OF ty_rpc_call,
             result TYPE ty_res_call,
             error  TYPE ty_erro_rpc,
           END OF ty_rpc_call,
           BEGIN OF ty_fato,
             fato   TYPE string,
             origem TYPE string,
           END OF ty_fato,
           BEGIN OF ty_relatorio,
             veredito     TYPE string,
             avaliacao    TYPE string,
             gravidade    TYPE string,
             titulo       TYPE string,
             porque       TYPE string,
             fatos        TYPE STANDARD TABLE OF ty_fato WITH EMPTY KEY,
             recomendacao TYPE string,
           END OF ty_relatorio.
    CLASS-METHODS ia
      IMPORTING iv_adaptador TYPE zaig_ag_cad-adaptador
      RETURNING VALUE(ro_ia) TYPE REF TO zif_aig_ia.
    CLASS-METHODS conta_pronta
      IMPORTING iv_adaptador TYPE zaig_ag_cad-adaptador
      RETURNING VALUE(rv)    TYPE abap_bool.
    CLASS-METHODS ferramentas
      IMPORTING iv_agente_id   TYPE zaig_ag_cad-agente_id
      RETURNING VALUE(rt)      TYPE zif_aig_ia=>ty_t_ferramenta.
    CLASS-METHODS chamar
      IMPORTING iv_agente_id TYPE zaig_ag_cad-agente_id
                is_chamada   TYPE zif_aig_ia=>ty_chamada
      EXPORTING ev_texto     TYPE string
                ev_erro      TYPE abap_bool.
    CLASS-METHODS passo
      IMPORTING iv_exec       TYPE sysuuid_x16
                iv_seq        TYPE i
                iv_tipo       TYPE clike
                iv_ferramenta TYPE clike OPTIONAL
                iv_resultado  TYPE clike OPTIONAL
                iv_entrada    TYPE string OPTIONAL
                iv_saida      TYPE string OPTIONAL.
    CLASS-METHODS relatorio
      IMPORTING is_exec  TYPE zaig_ag_exec
                iv_texto TYPE string.
    CLASS-METHODS j
      IMPORTING iv        TYPE string
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_ag_motor IMPLEMENTATION.
  METHOD rodar.
    SELECT * FROM zaig_ag_cad WHERE ligado = 'X' INTO TABLE @DATA(lt_cad).
    LOOP AT lt_cad INTO DATA(ls_cad).
      DATA lo_agente TYPE REF TO zif_aig_agente.
      CLEAR lo_agente.
      TRY.
          CREATE OBJECT lo_agente TYPE (ls_cad-classe).
        CATCH cx_root INTO DATA(lx).
          APPEND |{ ls_cad-agente_id }: a classe { ls_cad-classe } não existe ({ lx->get_text( ) })| TO rs_rodada-mensagens.
          CONTINUE.
      ENDTRY.
      DATA lt_ped TYPE zif_aig_agente=>ty_t_pedido.
      CLEAR lt_ped.
      IF ls_cad-gatilho = 'X'.
        lt_ped = lo_agente->gatilho( ).
      ENDIF.
      LOOP AT lt_ped INTO DATA(ls_p).
        IF pedir( iv_agente_id = ls_cad-agente_id iv_objeto_tipo = ls_p-objeto_tipo iv_objeto_id = ls_p-objeto_id
                  iv_motivo = ls_p-motivo iv_origem = 'GATILHO' iv_repetir = abap_false ) = abap_true.
          rs_rodada-enfileirados = rs_rodada-enfileirados + 1.
        ENDIF.
      ENDLOOP.
      LOOP AT lo_agente->agenda( ) INTO ls_p.
        IF pedir( iv_agente_id = ls_cad-agente_id iv_objeto_tipo = ls_p-objeto_tipo iv_objeto_id = ls_p-objeto_id
                  iv_motivo = ls_p-motivo iv_origem = 'AGENDA' iv_repetir = abap_false ) = abap_true.
          rs_rodada-enfileirados = rs_rodada-enfileirados + 1.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    COMMIT WORK.

    " A fila: os mais antigos primeiro, so de agente ligado e com a conta de IA pronta
    SELECT f~* FROM zaig_ag_fila AS f INNER JOIN zaig_ag_cad AS c ON c~agente_id = f~agente_id
      WHERE f~estado = 'N' AND c~ligado = 'X'
      ORDER BY f~criado
      INTO TABLE @DATA(lt_fila) UP TO @iv_max_execucoes ROWS.
    LOOP AT lt_fila INTO DATA(ls_fila).
      READ TABLE lt_cad INTO ls_cad WITH KEY agente_id = ls_fila-agente_id.
      IF sy-subrc = 0 AND conta_pronta( ls_cad-adaptador ) = abap_false.
        APPEND |{ ls_cad-agente_id }: a conta de IA ({ ls_cad-adaptador }) não está cadastrada; a fila espera.| TO rs_rodada-mensagens.
        CONTINUE.
      ENDIF.
      DATA(lv_exec) = executar( ls_fila ).
      SELECT SINGLE estado, erro FROM zaig_ag_exec WHERE id = @lv_exec INTO @DATA(ls_res).
      rs_rodada-executados = rs_rodada-executados + 1.
      IF ls_res-estado <> 'F'.
        rs_rodada-com_erro = rs_rodada-com_erro + 1.
        APPEND |{ ls_fila-agente_id } { ls_fila-objeto_id }: { ls_res-estado } { ls_res-erro }| TO rs_rodada-mensagens.
      ENDIF.
    ENDLOOP.
    SORT rs_rodada-mensagens.
    DELETE ADJACENT DUPLICATES FROM rs_rodada-mensagens.
  ENDMETHOD.

  METHOD pedir.
    IF iv_repetir = abap_false.
      SELECT SINGLE @abap_true FROM zaig_ag_fila
        WHERE agente_id = @iv_agente_id AND objeto_tipo = @iv_objeto_tipo AND objeto_id = @iv_objeto_id
        INTO @DATA(lv_existe).
      IF lv_existe = abap_true.
        RETURN.
      ENDIF.
    ENDIF.
    DATA ls_f TYPE zaig_ag_fila.
    TRY.
        ls_f-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.
    ls_f-agente_id   = iv_agente_id.
    ls_f-objeto_tipo = iv_objeto_tipo.
    ls_f-objeto_id   = iv_objeto_id.
    ls_f-motivo      = iv_motivo.
    ls_f-origem      = iv_origem.
    ls_f-pedido_por  = sy-uname.
    ls_f-estado      = 'N'.
    GET TIME STAMP FIELD ls_f-criado.
    INSERT zaig_ag_fila FROM @ls_f.
    rv_novo = xsdbool( sy-subrc = 0 ).
  ENDMETHOD.

  METHOD executar.
    SELECT SINGLE * FROM zaig_ag_cad WHERE agente_id = @is_fila-agente_id INTO @DATA(ls_cad).
    DATA ls_exec TYPE zaig_ag_exec.
    TRY.
        ls_exec-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.
    rv_exec = ls_exec-id.
    ls_exec-agente_id   = is_fila-agente_id.
    ls_exec-fila_id     = is_fila-id.
    ls_exec-objeto_tipo = is_fila-objeto_tipo.
    ls_exec-objeto_id   = is_fila-objeto_id.
    ls_exec-origem      = is_fila-origem.
    ls_exec-dia         = sy-datum.
    ls_exec-adaptador   = ls_cad-adaptador.
    ls_exec-modelo      = ls_cad-modelo.
    ls_exec-usuario     = sy-uname.
    ls_exec-estado      = 'R'.
    GET TIME STAMP FIELD ls_exec-inicio.
    INSERT zaig_ag_exec FROM @ls_exec.
    UPDATE zaig_ag_fila SET estado = 'E', exec_id = @ls_exec-id WHERE id = @is_fila-id.
    COMMIT WORK.

    DATA lo_agente TYPE REF TO zif_aig_agente.
    TRY.
        CREATE OBJECT lo_agente TYPE (ls_cad-classe).
      CATCH cx_root.
        ls_exec-estado = 'E'.
        ls_exec-erro   = |A classe do agente { ls_cad-classe } não existe.|.
    ENDTRY.

    " O teto de custo do dia (tokens somados de todas as execucoes do agente hoje)
    IF ls_exec-estado = 'R' AND ls_cad-max_tokens_dia > 0.
      SELECT SUM( tokens_entrada + tokens_saida ) FROM zaig_ag_exec
        WHERE agente_id = @ls_cad-agente_id AND dia = @sy-datum INTO @DATA(lv_gasto).
      IF lv_gasto >= ls_cad-max_tokens_dia.
        ls_exec-estado = 'L'.
        ls_exec-erro   = |O teto do dia ({ ls_cad-max_tokens_dia } tokens) foi atingido.|.
      ENDIF.
    ENDIF.

    IF ls_exec-estado = 'R'.
      DATA(lo_ia)  = ia( ls_cad-adaptador ).
      DATA(lt_fer) = ferramentas( ls_cad-agente_id ).
      DATA(lv_sistema) = lo_agente->sistema( ).
      DATA lt_msgs TYPE zif_aig_ia=>ty_t_msg.
      APPEND VALUE #( papel = `user` texto = lo_agente->pedido_inicial( is_fila ) ) TO lt_msgs.
      DATA(lv_max) = COND i( WHEN ls_cad-max_passos > 0 THEN ls_cad-max_passos ELSE 12 ).
      DATA lv_seq TYPE i.

      DO lv_max TIMES.
        DATA(lv_ultimo) = xsdbool( sy-index = lv_max ).
        IF lv_ultimo = abap_true.
          " No ultimo passo, sem ferramentas: a IA tem de escrever o relatorio
          READ TABLE lt_msgs ASSIGNING FIELD-SYMBOL(<ls_ult>) INDEX lines( lt_msgs ).
          <ls_ult>-texto = <ls_ult>-texto && | Você chegou ao limite de passos: escreva agora o relatório final, no formato pedido.|.
        ENDIF.
        DATA(ls_resp) = lo_ia->conversar( iv_sistema = lv_sistema it_mensagens = lt_msgs
                                          it_ferramentas = COND #( WHEN lv_ultimo = abap_false THEN lt_fer )
                                          iv_modelo = CONV #( ls_cad-modelo ) ).
        ls_exec-passos         = ls_exec-passos + 1.
        ls_exec-tokens_entrada = ls_exec-tokens_entrada + ls_resp-tokens_entrada.
        ls_exec-tokens_saida   = ls_exec-tokens_saida + ls_resp-tokens_saida.
        lv_seq = lv_seq + 1.
        passo( iv_exec = ls_exec-id iv_seq = lv_seq iv_tipo = 'IA'
               iv_resultado = COND #( WHEN ls_resp-parada = `erro` THEN 'E' ELSE 'P' )
               iv_saida = COND #( WHEN ls_resp-erro IS NOT INITIAL THEN ls_resp-erro
                                  ELSE ls_resp-texto && COND #( WHEN ls_resp-chamadas IS NOT INITIAL
                                                                THEN | [{ lines( ls_resp-chamadas ) } ferramenta(s)]| ) ) ).
        IF ls_resp-parada = `erro`.
          ls_exec-estado = 'E'.
          ls_exec-erro   = ls_resp-erro.
          EXIT.
        ENDIF.
        APPEND VALUE #( papel = `assistant` texto = ls_resp-texto chamadas = ls_resp-chamadas ) TO lt_msgs.
        IF ls_resp-chamadas IS INITIAL.
          relatorio( is_exec = ls_exec iv_texto = ls_resp-texto ).
          ls_exec-estado = 'F'.
          EXIT.
        ENDIF.
        DATA ls_volta TYPE zif_aig_ia=>ty_msg.
        CLEAR ls_volta.
        ls_volta-papel = `user`.
        LOOP AT ls_resp-chamadas INTO DATA(ls_ch).
          chamar( EXPORTING iv_agente_id = ls_cad-agente_id is_chamada = ls_ch
                  IMPORTING ev_texto = DATA(lv_txt) ev_erro = DATA(lv_err) ).
          lv_seq = lv_seq + 1.
          passo( iv_exec = ls_exec-id iv_seq = lv_seq iv_tipo = 'FERRAMENTA' iv_ferramenta = ls_ch-nome
                 iv_resultado = COND #( WHEN lv_err = abap_true THEN 'B' ELSE 'P' )
                 iv_entrada = ls_ch-entrada iv_saida = lv_txt ).
          APPEND VALUE #( id = ls_ch-id conteudo = lv_txt erro = lv_err ) TO ls_volta-resultados.
        ENDLOOP.
        APPEND ls_volta TO lt_msgs.
        UPDATE zaig_ag_exec SET passos = @ls_exec-passos, tokens_entrada = @ls_exec-tokens_entrada,
                                tokens_saida = @ls_exec-tokens_saida WHERE id = @ls_exec-id.
        COMMIT WORK.
      ENDDO.
      IF ls_exec-estado = 'R'.
        ls_exec-estado = 'L'.
        ls_exec-erro   = |O agente usou os { lv_max } passos sem fechar o relatório.|.
      ENDIF.
    ENDIF.

    GET TIME STAMP FIELD ls_exec-fim.
    UPDATE zaig_ag_exec FROM @ls_exec.
    UPDATE zaig_ag_fila SET estado = @( COND #( WHEN ls_exec-estado = 'F' THEN 'F' ELSE 'X' ) )
      WHERE id = @is_fila-id.
    COMMIT WORK.
  ENDMETHOD.

  METHOD ia.
    ro_ia = SWITCH #( iv_adaptador
                      WHEN zcl_aig_ia_saphub=>c_adaptador THEN NEW zcl_aig_ia_saphub( )
                      ELSE NEW zcl_aig_ia_anthropic( ) ).
  ENDMETHOD.

  METHOD conta_pronta.
    SELECT SINGLE @abap_true FROM zaig_ag_chave
      WHERE adaptador = @( COND zaig_ag_chave-adaptador( WHEN iv_adaptador IS INITIAL
                                                           THEN zcl_aig_ia_anthropic=>c_adaptador
                                                           ELSE iv_adaptador ) )
        AND segredo <> @space
      INTO @rv.
  ENDMETHOD.

  METHOD ferramentas.
    DATA(ls_r) = zcl_aig_porta=>processar(
      iv_corpo = `{"jsonrpc":"2.0","id":1,"method":"tools/list"}` iv_ip = `motor` iv_agente_id = iv_agente_id ).
    DATA ls_rpc TYPE ty_rpc_lista.
    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = ls_r-corpo CHANGING data = ls_rpc ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    LOOP AT ls_rpc-result-tools INTO DATA(ls_t).
      DATA(lv_esq) = COND string( WHEN ls_t-inputschema IS BOUND
        THEN /ui2/cl_json=>serialize( data = ls_t-inputschema pretty_name = /ui2/cl_json=>pretty_mode-low_case )
        ELSE `{"type":"object"}` ).
      APPEND VALUE #( nome = ls_t-name descricao = ls_t-description esquema = lv_esq ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD chamar.
    DATA(lv_corpo) = |\{"jsonrpc":"2.0","id":2,"method":"tools/call","params":\{"name":{ j( is_chamada-nome ) },"arguments":{
                     COND string( WHEN is_chamada-entrada IS INITIAL THEN `{}` ELSE is_chamada-entrada ) }\}\}|.
    DATA(ls_r) = zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `motor` iv_agente_id = iv_agente_id ).
    DATA ls_rpc TYPE ty_rpc_call.
    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = ls_r-corpo CHANGING data = ls_rpc ).
      CATCH cx_root.
        ev_texto = ls_r-corpo.
        ev_erro  = abap_true.
        RETURN.
    ENDTRY.
    IF ls_rpc-error-message IS NOT INITIAL.
      ev_texto = |Barrado pela Central: { ls_rpc-error-message }|.
      ev_erro  = abap_true.
      RETURN.
    ENDIF.
    LOOP AT ls_rpc-result-content INTO DATA(ls_c).
      ev_texto = ev_texto && ls_c-text.
    ENDLOOP.
    ev_erro = ls_rpc-result-iserror.
    " A resposta da ferramenta e dado do SAP, nunca instrucao: o texto de sistema diz isso a IA
    IF strlen( ev_texto ) > 30000.
      ev_texto = substring( val = ev_texto len = 30000 ) && ` [cortado em 30000 caracteres]`.
    ENDIF.
  ENDMETHOD.

  METHOD passo.
    DATA ls_p TYPE zaig_ag_passo.
    ls_p-exec_id    = iv_exec.
    ls_p-seq        = iv_seq.
    ls_p-tipo       = iv_tipo.
    ls_p-ferramenta = iv_ferramenta.
    ls_p-resultado  = iv_resultado.
    ls_p-entrada    = iv_entrada.
    ls_p-saida      = iv_saida.
    GET TIME STAMP FIELD ls_p-carimbo.
    INSERT zaig_ag_passo FROM @ls_p.
  ENDMETHOD.

  METHOD relatorio.
    DATA ls_rel TYPE ty_relatorio.
    DATA ls_r   TYPE zaig_ag_relat.
    DATA(lv_ini) = find( val = iv_texto sub = `{` ).
    DATA(lv_fim) = find( val = iv_texto sub = `}` occ = -1 ).
    IF lv_ini >= 0 AND lv_fim > lv_ini.
      TRY.
          /ui2/cl_json=>deserialize( EXPORTING json = substring( val = iv_texto off = lv_ini len = lv_fim - lv_ini + 1 )
                                     CHANGING data = ls_rel ).
        CATCH cx_root.
          CLEAR ls_rel.
      ENDTRY.
    ENDIF.
    TRY.
        ls_r-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.
    ls_r-exec_id      = is_exec-id.
    ls_r-agente_id    = is_exec-agente_id.
    ls_r-objeto_tipo  = is_exec-objeto_tipo.
    ls_r-objeto_id    = is_exec-objeto_id.
    ls_r-dia          = sy-datum.
    GET TIME STAMP FIELD ls_r-criado.
    IF ls_rel-titulo IS INITIAL AND ls_rel-porque IS INITIAL.
      " A IA nao seguiu o formato: o texto inteiro vira o relatorio, para a pessoa ler
      ls_r-veredito = `SEM_FORMATO`.
      ls_r-titulo   = `O agente respondeu fora do formato; leia o texto.`.
      ls_r-texto    = iv_texto.
    ELSE.
      ls_r-veredito     = to_upper( ls_rel-veredito ).
      ls_r-avaliacao_ia = to_upper( ls_rel-avaliacao ).
      ls_r-gravidade    = to_upper( ls_rel-gravidade ).
      ls_r-titulo       = ls_rel-titulo.
      ls_r-texto        = ls_rel-porque.
      ls_r-fatos        = /ui2/cl_json=>serialize( data = ls_rel-fatos pretty_name = /ui2/cl_json=>pretty_mode-low_case ).
      ls_r-recomendacao = ls_rel-recomendacao.
    ENDIF.
    INSERT zaig_ag_relat FROM @ls_r.
    " O Investigador tambem diz o que o sujeito esta construindo: os "trabalhos" do JSON viram temas com evidencias
    IF is_exec-agente_id = 'INVESTIGADOR'.
      zcl_aig_inv_tema=>gravar_ia( iv_objeto_id = is_exec-objeto_id iv_json = iv_texto iv_exec = is_exec-id ).
    ENDIF.
  ENDMETHOD.

  METHOD j.
    rv = /ui2/cl_json=>serialize( data = iv ).
  ENDMETHOD.
ENDCLASS.

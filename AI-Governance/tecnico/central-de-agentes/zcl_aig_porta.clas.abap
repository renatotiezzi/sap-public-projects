CLASS zcl_aig_porta DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a porta unica do MCP.
* Toda chamada (JSON-RPC 2.0) passa por aqui, sempre na mesma ordem: licenca, agente (pelo usuario
* autenticado no ICF), estado, validade, perfil, ferramenta, horario, alvo, orcamento por hora e,
* por fim, a autorizacao do proprio usuario (dentro da ferramenta). Tudo e gravado em ZAIG_CHAMADA.
* Nenhuma ferramenta e fixa no codigo: a lista vem das tabelas (ZAIG_PERMIS + ZAIG_FERRAM) a cada chamada.
* 25/11/2026: as regras de governanca (ZCL_AIG_REGRAS, docs/REGRAS_DE_GOVERNANCA.md) valem POR CIMA do acesso:
* depois do agente e antes da ferramenta (barrar ou alertar) e depois da resposta (esconder). O acesso de cada
* IA (as ferramentas e a lista do perfil) continua valendo por baixo, com os motivos de sempre. O registro
* guarda o ID da regra (ZAIG_CHAMADA-REGRA); o alerta que nao barra passa (resultado P) e vira um risco
* (ZAIG_RG_RISCO). A recusa por regra tem o motivo REGRA_DE_GOVERNANCA.
* 25/11/2026, categorias e funcoes (item 1 da docs/REVISAO_DO_PRODUTO.md): o acesso de cada IA e um conjunto de
* funcoes (ZAIG_PERF_FUN), nao uma lista de tabelas. A porta acha a categoria do alvo (ZCL_AIG_CATEGORIA) e so
* deixa passar o que uma funcao do acesso libera para a ferramenta; senao, o motivo CATEGORIA_FORA_DO_ACESSO, com a
* categoria e de onde o SAP a tirou. O registro guarda a categoria (ZAIG_CHAMADA-CATEGORIA).
  PUBLIC SECTION.
    CONSTANTS: c_versao   TYPE string VALUE `1.0.0`,
               c_servidor TYPE string VALUE `sap-central-de-agentes`,
               c_caminho  TYPE string VALUE `/sap/bc/zaig/mcp`.
    TYPES: BEGIN OF ty_resposta,
             status TYPE i,
             corpo  TYPE string,
           END OF ty_resposta.
    "! Trata um pedido MCP e devolve o status HTTP e o corpo JSON (vazio = sem corpo)
    "! iv_agente_id: so a chamada interna (o motor dos agentes do produto) informa qual dos agentes do
    "! usuario esta chamando; o agente continua tendo de pertencer ao usuario logado (sy-uname)
    CLASS-METHODS processar
      IMPORTING iv_corpo           TYPE string
                iv_ip              TYPE string OPTIONAL
                iv_agente_id       TYPE zaig_agente-agente_id OPTIONAL
      RETURNING VALUE(rs_resposta) TYPE ty_resposta.
    TYPES: BEGIN OF ty_simulacao,
             passaria TYPE abap_bool,
             motivo   TYPE string,
             regra    TYPE string,
             texto    TYPE string,
           END OF ty_simulacao.
    "! Esta chamada passaria? Confere tudo o que a porta confere, sem rodar a ferramenta e sem registrar
    CLASS-METHODS simular
      IMPORTING iv_agente_id   TYPE zaig_agente-agente_id
                iv_ferramenta  TYPE clike
                iv_alvo        TYPE clike
                iv_campos      TYPE clike OPTIONAL
      RETURNING VALUE(rs)      TYPE ty_simulacao.
    "! Apaga o registro e os fora do caminho mais velhos que a guarda (30 dias de padrao)
    CLASS-METHODS limpar
      RETURNING VALUE(rv_apagadas) TYPE i.
  PRIVATE SECTION.
    "! Os alertas da chamada em curso (as regras que nao barram), gravados como risco depois do registro
    CLASS-DATA gt_alertas TYPE zcl_aig_regras=>ty_t_achado.
    TYPES: BEGIN OF ty_params,
             name            TYPE string,
             arguments       TYPE zcl_aig_ferramentas=>ty_args,
             protocolversion TYPE string,
           END OF ty_params,
           BEGIN OF ty_pedido,
             jsonrpc TYPE string,
             id      TYPE REF TO data,
             method  TYPE string,
             params  TYPE ty_params,
           END OF ty_pedido,
           BEGIN OF ty_perm,
             perfil_id     TYPE zaig_permis-perfil_id,
             ferramenta    TYPE zaig_permis-ferramenta,
             alvos         TYPE zaig_permis-alvos,
             mascarados    TYPE zaig_permis-mascarados,
             max_linhas    TYPE zaig_permis-max_linhas,
             chamadas_hora TYPE zaig_permis-chamadas_hora,
             hora_de       TYPE zaig_permis-hora_de,
             hora_ate      TYPE zaig_permis-hora_ate,
             titulo        TYPE zaig_ferram-titulo,
             descricao     TYPE zaig_ferram-descricao,
             implementacao TYPE zaig_ferram-implementacao,
           END OF ty_perm,
           ty_t_perm TYPE STANDARD TABLE OF ty_perm WITH EMPTY KEY.
    CLASS-METHODS decidir
      IMPORTING iv_corpo     TYPE string
                iv_agente_id TYPE zaig_agente-agente_id
      CHANGING  cs_reg      TYPE zaig_chamada
                cs_resposta TYPE ty_resposta.
    CLASS-METHODS conferir_agente
      IMPORTING iv_agente_id TYPE zaig_agente-agente_id
      EXPORTING es_agente TYPE zaig_agente
                es_perfil TYPE zaig_perfil
                et_perm   TYPE ty_t_perm
                ev_motivo TYPE string
                ev_msg    TYPE string.
    CLASS-METHODS chamar_ferramenta
      IMPORTING is_agente       TYPE zaig_agente
                is_perfil       TYPE zaig_perfil
                is_perm         TYPE ty_perm
                is_args         TYPE zcl_aig_ferramentas=>ty_args
      CHANGING  cs_reg          TYPE zaig_chamada
      RETURNING VALUE(rv_json)  TYPE string.
    "! As regras da politica antes de rodar a ferramenta: o sistema, os horarios, o alvo e os limites
    CLASS-METHODS regras
      IMPORTING is_agente TYPE zaig_agente
                is_perfil TYPE zaig_perfil
                is_perm   TYPE ty_perm
                iv_alvo   TYPE clike
      EXPORTING ev_motivo TYPE string
                ev_msg    TYPE string.
    CLASS-METHODS ler_perm
      IMPORTING iv_perfil_id TYPE zaig_perfil-perfil_id
      RETURNING VALUE(rt)    TYPE ty_t_perm.
    CLASS-METHODS j
      IMPORTING iv        TYPE clike
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS erro
      IMPORTING iv_id     TYPE string
                iv_codigo TYPE i
                iv_msg    TYPE string
                iv_motivo TYPE string
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS resultado
      IMPORTING iv_id     TYPE string
                iv_json   TYPE string
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS texto_mcp
      IMPORTING iv_texto  TYPE string
                iv_erro   TYPE abap_bool
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_porta IMPLEMENTATION.
  METHOD processar.
    DATA ls_reg TYPE zaig_chamada.
    DATA lv_ini TYPE i.
    DATA lv_fim TYPE i.
    GET RUN TIME FIELD lv_ini.
    GET TIME STAMP FIELD ls_reg-carimbo.
    ls_reg-dia     = sy-datum.
    ls_reg-hora    = sy-uzeit.
    ls_reg-usuario = sy-uname.
    ls_reg-ip      = iv_ip.
    rs_resposta-status = 200.
    CLEAR gt_alertas.

    decidir( EXPORTING iv_corpo = iv_corpo iv_agente_id = iv_agente_id
             CHANGING cs_reg = ls_reg cs_resposta = rs_resposta ).

    " Notificacao (sem id) nao tem resposta nem registro
    IF ls_reg-resultado IS INITIAL.
      RETURN.
    ENDIF.
    GET RUN TIME FIELD lv_fim.
    ls_reg-duracao_ms = ( lv_fim - lv_ini ) / 1000.
    TRY.
        ls_reg-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.
    " O ID da regra: a que barrou; senao, a regra que a recusa do acesso concretiza; na chamada que passou,
    " o primeiro alerta (o alerta de uma chamada barrada pelo acesso fica so no risco)
    IF ls_reg-regra IS INITIAL AND ls_reg-motivo IS NOT INITIAL.
      ls_reg-regra = zcl_aig_regras=>regra_do_motivo( iv_motivo = ls_reg-motivo iv_agente = ls_reg-agente_id ).
    ENDIF.
    IF ls_reg-regra IS INITIAL AND ls_reg-resultado = 'P' AND gt_alertas IS NOT INITIAL.
      ls_reg-regra = gt_alertas[ 1 ]-regra.
    ENDIF.
    INSERT zaig_chamada FROM @ls_reg.
    zcl_aig_regras=>registrar( is_reg = ls_reg it_alertas = gt_alertas ).
  ENDMETHOD.

  METHOD decidir.
    DATA ls_pedido TYPE ty_pedido.
    DATA lv_json   TYPE string.

    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = iv_corpo CHANGING data = ls_pedido ).
      CATCH cx_root.
        CLEAR ls_pedido.
    ENDTRY.
    IF ls_pedido-method IS INITIAL.
      cs_reg-resultado = 'E'.
      cs_reg-motivo    = 'PEDIDO_INVALIDO'.
      cs_reg-texto     = 'O corpo não é um pedido JSON-RPC 2.0.'.
      cs_resposta-corpo = erro( iv_id = `null` iv_codigo = -32700
                                iv_msg = `O corpo não é um pedido JSON-RPC 2.0.` iv_motivo = `PEDIDO_INVALIDO` ).
      RETURN.
    ENDIF.
    cs_reg-metodo = ls_pedido-method.
    IF ls_pedido-id IS NOT BOUND.
      cs_resposta-status = 202.
      RETURN.
    ENDIF.
    DATA(lv_id) = /ui2/cl_json=>serialize( data = ls_pedido-id ).
    IF ls_pedido-method = 'tools/call'.
      cs_reg-ferramenta = ls_pedido-params-name.
      " O alvo pedido fica no registro mesmo quando a chamada e barrada antes da ferramenta
      cs_reg-alvo = to_upper( condense( COND string(
        WHEN ls_pedido-params-arguments-tabela IS NOT INITIAL THEN ls_pedido-params-arguments-tabela
        WHEN ls_pedido-params-arguments-nome IS NOT INITIAL THEN ls_pedido-params-arguments-nome
        ELSE ls_pedido-params-arguments-consulta ) ) ).
    ENDIF.

    " Passos 1 a 5: a licenca, o agente, o estado, a validade e o perfil
    conferir_agente( EXPORTING iv_agente_id = iv_agente_id
                     IMPORTING es_agente = DATA(ls_agente) es_perfil = DATA(ls_perfil) et_perm = DATA(lt_perm)
                               ev_motivo = DATA(lv_motivo) ev_msg = DATA(lv_msg) ).
    cs_reg-agente_id = ls_agente-agente_id.
    IF lv_motivo IS NOT INITIAL.
      cs_reg-resultado = 'B'.
      cs_reg-motivo    = lv_motivo.
      cs_reg-texto     = lv_msg.
      cs_resposta-corpo = erro( iv_id = lv_id iv_codigo = -32001 iv_msg = lv_msg iv_motivo = lv_motivo ).
      RETURN.
    ENDIF.

    CASE ls_pedido-method.
      WHEN 'initialize'.
        limpar( ).
        DATA(lv_protocolo) = ls_pedido-params-protocolversion.
        IF lv_protocolo <> `2025-06-18` AND lv_protocolo <> `2025-03-26` AND lv_protocolo <> `2024-11-05`.
          lv_protocolo = `2025-06-18`.
        ENDIF.
        lv_json = `{"protocolVersion":` && j( lv_protocolo )
          && `,"capabilities":{"tools":{"listChanged":false}}`
          && `,"serverInfo":{"name":` && j( c_servidor )
          && `,"title":"Central de Agentes (AI Governance)","version":` && j( c_versao ) && `}`
          && `,"instructions":` && j( |Você entrou no SAP como o agente { ls_agente-agente_id } ({ ls_agente-nome }), |
          && |perfil { ls_agente-perfil_id }. Só existem as ferramentas que este perfil libera, e cada chamada é registrada. |
          && |Uma recusa traz o motivo: não tente outro caminho para o mesmo dado.| ) && `}`.
        cs_resposta-corpo = resultado( iv_id = lv_id iv_json = lv_json ).
        cs_reg-resultado = 'P'.

      WHEN 'ping'.
        cs_resposta-corpo = resultado( iv_id = lv_id iv_json = `{}` ).
        cs_reg-resultado = 'P'.

      WHEN 'tools/list'.
        " So as ferramentas que o perfil do agente libera, lidas das tabelas agora
        LOOP AT lt_perm INTO DATA(ls_item).
          IF lv_json IS NOT INITIAL.
            lv_json = lv_json && `,`.
          ENDIF.
          lv_json = lv_json && `{"name":` && j( ls_item-ferramenta )
            && `,"title":` && j( ls_item-titulo )
            && `,"description":` && j( ls_item-descricao )
            && `,"inputSchema":` && zcl_aig_ferramentas=>esquema( ls_item-implementacao )
            && `,"annotations":{"readOnlyHint":true}}`.
        ENDLOOP.
        cs_resposta-corpo = resultado( iv_id = lv_id iv_json = `{"tools":[` && lv_json && `]}` ).
        cs_reg-resultado = 'P'.
        cs_reg-linhas    = lines( lt_perm ).

      WHEN 'tools/call'.
        " As regras de governanca, por cima do acesso (a tabela pedida, o sistema, o volume, o horario)
        zcl_aig_regras=>antes( EXPORTING is_agente = ls_agente iv_ferramenta = ls_pedido-params-name
                                         iv_alvo = cs_reg-alvo iv_linhas = ls_pedido-params-arguments-max_linhas
                               IMPORTING es_barra = DATA(ls_barra) et_alertas = gt_alertas ev_categoria = DATA(lv_cat) ).
        cs_reg-categoria = lv_cat.
        IF ls_barra IS NOT INITIAL.
          cs_reg-resultado = 'B'.
          cs_reg-motivo    = zcl_aig_regras=>c_motivo.
          cs_reg-regra     = ls_barra-regra.
          cs_reg-texto     = ls_barra-texto.
          cs_resposta-corpo = resultado( iv_id = lv_id iv_json = texto_mcp(
            iv_texto = |Barrado pela Central de Agentes ({ zcl_aig_regras=>c_motivo } { ls_barra-regra }): { ls_barra-texto }|
            iv_erro = abap_true ) ).
          RETURN.
        ENDIF.
        " Passo 6: a ferramenta esta no perfil?
        READ TABLE lt_perm INTO DATA(ls_perm) WITH KEY ferramenta = ls_pedido-params-name.
        IF sy-subrc <> 0.
          lv_msg = |A ferramenta "{ ls_pedido-params-name }" não está liberada para o perfil { ls_agente-perfil_id } |
                && |do agente { ls_agente-agente_id }.|.
          cs_reg-resultado = 'B'.
          cs_reg-motivo    = 'FERRAMENTA_FORA_DO_PERFIL'.
          cs_reg-texto     = lv_msg.
          cs_resposta-corpo = erro( iv_id = lv_id iv_codigo = -32602 iv_msg = lv_msg iv_motivo = `FERRAMENTA_FORA_DO_PERFIL` ).
          RETURN.
        ENDIF.
        lv_json = chamar_ferramenta( EXPORTING is_agente = ls_agente is_perfil = ls_perfil is_perm = ls_perm
                                               is_args = ls_pedido-params-arguments
                                     CHANGING  cs_reg = cs_reg ).
        cs_resposta-corpo = resultado( iv_id = lv_id iv_json = lv_json ).

      WHEN OTHERS.
        lv_msg = |O método { ls_pedido-method } não existe neste servidor.|.
        cs_reg-resultado = 'E'.
        cs_reg-motivo    = 'METODO_DESCONHECIDO'.
        cs_reg-texto     = lv_msg.
        cs_resposta-corpo = erro( iv_id = lv_id iv_codigo = -32601 iv_msg = lv_msg iv_motivo = `METODO_DESCONHECIDO` ).
    ENDCASE.
  ENDMETHOD.

  METHOD conferir_agente.
    CLEAR: es_agente, es_perfil, et_perm, ev_motivo, ev_msg.

    " 1. A licenca do produto
    DATA ls_licenca TYPE zcl_aig_licenca=>ty_estado.
    " A licenca e conferida pela classe do produto (SSF); o teste unitario troca so esta linha
    TEST-SEAM licenca.
      ls_licenca = zcl_aig_licenca=>conferir( ).
    END-TEST-SEAM.
    IF ls_licenca-valida = abap_false.
      ev_motivo = `SEM_LICENCA`.
      ev_msg    = |A Central de Agentes está sem licença válida: { ls_licenca-motivo }|.
      RETURN.
    ENDIF.

    " 2. O usuario autenticado e o usuario tecnico de um agente?
    DATA lt_agente TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    IF iv_agente_id IS INITIAL.
      SELECT * FROM zaig_agente WHERE usuario = @sy-uname
        ORDER BY agente_id INTO TABLE @lt_agente UP TO 1 ROWS.
    ELSE.
      SELECT * FROM zaig_agente WHERE usuario = @sy-uname AND agente_id = @iv_agente_id
        INTO TABLE @lt_agente.
    ENDIF.
    IF lt_agente IS INITIAL.
      ev_motivo = `NAO_E_AGENTE`.
      ev_msg    = |O usuário { sy-uname } não é agente cadastrado na Central de Agentes.|.
      RETURN.
    ENDIF.
    es_agente = lt_agente[ 1 ].

    " 3. O estado
    IF es_agente-estado <> 'A'.
      ev_motivo = `AGENTE_SUSPENSO`.
      ev_msg    = |O agente { es_agente-agente_id } está suspenso na Central de Agentes. { es_agente-motivo }|.
      RETURN.
    ENDIF.

    " 4. A validade
    IF es_agente-valido_ate IS NOT INITIAL AND es_agente-valido_ate < sy-datum.
      ev_motivo = `AGENTE_VENCIDO`.
      ev_msg    = |O agente { es_agente-agente_id } venceu em { es_agente-valido_ate DATE = USER }.|.
      RETURN.
    ENDIF.

    " 5. A politica (o perfil) e o que ela libera (so ferramenta ativa no catalogo)
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @es_agente-perfil_id INTO @es_perfil.
    et_perm = ler_perm( es_agente-perfil_id ).
    IF et_perm IS INITIAL.
      ev_motivo = `PERFIL_BLOQUEADO`.
      ev_msg    = |O perfil { es_agente-perfil_id } do agente { es_agente-agente_id } não libera nenhuma ferramenta.|.
    ENDIF.
  ENDMETHOD.

  METHOD chamar_ferramenta.
    DATA lv_motivo TYPE string.
    DATA lv_msg    TYPE string.
    DATA ls_permis TYPE zaig_permis.

    cs_reg-alvo = zcl_aig_ferramentas=>alvo( iv_implementacao = is_perm-implementacao is_args = is_args ).
    ls_permis = CORRESPONDING #( is_perm ).

    " Passos 7 a 9: o sistema, os horarios, o alvo e os limites da politica
    regras( EXPORTING is_agente = is_agente is_perfil = is_perfil is_perm = is_perm iv_alvo = cs_reg-alvo
            IMPORTING ev_motivo = lv_motivo ev_msg = lv_msg ).

    " Passo 10 e a execucao: a ferramenta confere a autorizacao do proprio usuario
    IF lv_motivo IS INITIAL.
      DATA(ls_saida) = zcl_aig_ferramentas=>executar( iv_implementacao = is_perm-implementacao
                                                      is_args = is_args is_perm = ls_permis ).
      lv_motivo = ls_saida-motivo.
      lv_msg    = ls_saida-texto.
      cs_reg-linhas = ls_saida-linhas.
    ENDIF.

    " Passo 11: a resposta. CPF e CNPJ (a regra P07 e o campo cpf_cnpj da politica) e e-mail e telefone (P12):
    " escondidos, barrados ou so alertados, como a regra manda
    IF lv_motivo IS INITIAL.
      zcl_aig_regras=>depois( EXPORTING is_agente = is_agente is_perfil = is_perfil
                              IMPORTING es_barra = DATA(ls_barra) es_esconde = DATA(ls_esconde) et_alertas = DATA(lt_alertas)
                              CHANGING  cv_texto = lv_msg ).
      APPEND LINES OF lt_alertas TO gt_alertas.
      IF ls_barra IS NOT INITIAL.
        lv_motivo = `CPF_CNPJ_NA_RESPOSTA`.
        lv_msg    = ls_barra-texto.
        cs_reg-regra = ls_barra-regra.
      ELSEIF ls_esconde IS NOT INITIAL.
        cs_reg-motivo = COND #( WHEN ls_esconde-texto CS `CPF` THEN `CPF_CNPJ_MASCARADO` ELSE `CONTATO_MASCARADO` ).
        cs_reg-texto  = ls_esconde-texto.
        cs_reg-regra  = ls_esconde-regra.
      ENDIF.
    ENDIF.

    IF lv_motivo IS INITIAL.
      cs_reg-resultado = 'P'.
      rv_json = texto_mcp( iv_texto = lv_msg iv_erro = abap_false ).
    ELSE.
      cs_reg-resultado = COND #( WHEN lv_motivo = `ARGUMENTO_INVALIDO` OR lv_motivo = `ALVO_INVALIDO`
                                   OR lv_motivo = `ERRO_DE_EXECUCAO` OR lv_motivo = `IMPLEMENTACAO_DESCONHECIDA`
                                 THEN 'E' ELSE 'B' ).
      cs_reg-motivo = lv_motivo.
      cs_reg-texto  = lv_msg.
      CLEAR cs_reg-linhas.
      rv_json = texto_mcp( iv_texto = |Barrado pela Central de Agentes ({ lv_motivo }): { lv_msg }| iv_erro = abap_true ).
    ENDIF.
  ENDMETHOD.

  METHOD regras.
    DATA lv_agora TYPE timestampl.
    CLEAR: ev_motivo, ev_msg.

    " O sistema permitido pela politica
    IF zcl_aig_politica=>sistema_permitido( is_perfil-sistemas ) = abap_false.
      ev_motivo = `SISTEMA_NAO_PERMITIDO`.
      ev_msg    = |A política { is_perfil-perfil_id } só libera { condense( CONV string( is_perfil-sistemas ) ) }; |
               && |este sistema é { zcl_aig_politica=>sistema_atual( ) }.|.
      RETURN.
    ENDIF.

    " O horario: o da politica inteira e o da ferramenta (os dois em branco = sem restricao)
    DO 2 TIMES.
      DATA(lv_de)  = COND t( WHEN sy-index = 1 THEN is_perfil-hora_de  ELSE is_perm-hora_de ).
      DATA(lv_ate) = COND t( WHEN sy-index = 1 THEN is_perfil-hora_ate ELSE is_perm-hora_ate ).
      IF lv_de IS INITIAL AND lv_ate IS INITIAL.
        CONTINUE.
      ENDIF.
      DATA(lv_dentro) = COND abap_bool(
        WHEN lv_de <= lv_ate THEN xsdbool( sy-uzeit >= lv_de AND sy-uzeit <= lv_ate )
        ELSE xsdbool( sy-uzeit >= lv_de OR sy-uzeit <= lv_ate ) ).
      IF lv_dentro = abap_false.
        ev_motivo = `FORA_DO_HORARIO`.
        ev_msg    = |A política { is_perm-perfil_id } só libera { is_perm-ferramenta } das |
                 && |{ lv_de TIME = ISO } às { lv_ate TIME = ISO }.|.
        RETURN.
      ENDIF.
    ENDDO.

    " A categoria do alvo e liberada por uma funcao do acesso? (a busca filtra o resultado pela categoria)
    IF iv_alvo IS INITIAL.
      ev_motivo = `ARGUMENTO_INVALIDO`.
      ev_msg    = `Falta o argumento obrigatório da ferramenta.`.
      RETURN.
    ENDIF.
    IF is_perm-implementacao <> 'BUSCAR_OBJETO'.
      DATA(ls_cat) = zcl_aig_categoria=>de( iv_alvo ).
      IF zcl_aig_funcao=>libera( iv_perfil = is_perm-perfil_id iv_ferramenta = is_perm-ferramenta
                                 iv_categoria = ls_cat-categoria ) IS INITIAL.
        ev_motivo = `CATEGORIA_FORA_DO_ACESSO`.
        ev_msg    = |{ ls_cat-frase }: o acesso { is_perm-perfil_id } não tem função que libere { zcl_aig_categoria=>frase_cat( ls_cat-categoria ) } |
                 && |para { is_perm-ferramenta }.|.
        RETURN.
      ENDIF.
    ENDIF.

    " O limite por dia da politica (as permitidas de hoje, todas as ferramentas)
    IF is_perfil-limite_dia > 0.
      SELECT COUNT(*) FROM zaig_chamada
        WHERE agente_id = @is_agente-agente_id AND dia = @sy-datum
          AND metodo = 'tools/call' AND resultado = 'P'
        INTO @DATA(lv_hoje).
      IF lv_hoje >= is_perfil-limite_dia.
        ev_motivo = `LIMITE_DIA_ESTOURADO`.
        ev_msg    = |O agente { is_agente-agente_id } já fez { lv_hoje } chamadas hoje; a política { is_perfil-perfil_id } |
                 && |libera { is_perfil-limite_dia } por dia.|.
        RETURN.
      ENDIF.
    ENDIF.

    " O orcamento por hora da ferramenta (as permitidas dos ultimos 60 minutos; 0 = o padrao do produto)
    DATA(lv_teto) = is_perm-chamadas_hora.
    IF lv_teto <= 0.
      lv_teto = zcl_aig_ferramentas=>c_padrao_hora.
    ENDIF.
    GET TIME STAMP FIELD lv_agora.
    DATA(lv_desde) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = 3600 ).
    SELECT COUNT(*) FROM zaig_chamada
      WHERE agente_id = @is_agente-agente_id AND ferramenta = @is_perm-ferramenta
        AND metodo = 'tools/call' AND resultado = 'P' AND carimbo >= @lv_desde
      INTO @DATA(lv_feitas).
    IF lv_feitas >= lv_teto.
      ev_motivo = `ORCAMENTO_ESTOURADO`.
      ev_msg    = |O agente { is_agente-agente_id } já fez { lv_feitas } chamadas de { is_perm-ferramenta } na última hora; |
               && |a política libera { lv_teto }.|.
    ENDIF.
  ENDMETHOD.

  METHOD ler_perm.
    SELECT p~perfil_id, p~ferramenta, p~alvos, p~mascarados, p~max_linhas, p~chamadas_hora,
           p~hora_de, p~hora_ate, f~titulo, f~descricao, f~implementacao
      FROM zaig_permis AS p
      INNER JOIN zaig_ferram AS f ON f~ferramenta = p~ferramenta
      WHERE p~perfil_id = @iv_perfil_id AND f~ativa = 'X'
      ORDER BY p~ferramenta
      INTO CORRESPONDING FIELDS OF TABLE @rt.
  ENDMETHOD.

  METHOD simular.
    DATA lt_campos TYPE string_table.
    DATA ls_perfil TYPE zaig_perfil.
    DATA(lv_alvo) = to_upper( condense( CONV string( iv_alvo ) ) ).
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = @iv_agente_id INTO @DATA(ls_agente).
    IF sy-subrc <> 0.
      rs-motivo = `NAO_E_AGENTE`.
      rs-texto  = |O agente { iv_agente_id } não está cadastrado.|.
    ELSEIF ls_agente-estado <> 'A'.
      rs-motivo = `AGENTE_SUSPENSO`.
      rs-texto  = |O agente { iv_agente_id } está suspenso.|.
    ELSEIF ls_agente-valido_ate IS NOT INITIAL AND ls_agente-valido_ate < sy-datum.
      rs-motivo = `AGENTE_VENCIDO`.
      rs-texto  = |O agente { iv_agente_id } venceu em { ls_agente-valido_ate DATE = USER }.|.
    ELSE.
      SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @ls_agente-perfil_id INTO @ls_perfil.
      DATA(lt_perm) = ler_perm( ls_agente-perfil_id ).
      READ TABLE lt_perm INTO DATA(ls_perm) WITH KEY ferramenta = iv_ferramenta.
      IF lt_perm IS INITIAL.
        rs-motivo = `PERFIL_BLOQUEADO`.
        rs-texto  = |A política { ls_agente-perfil_id } não libera nenhuma ferramenta.|.
      ELSEIF sy-subrc <> 0.
        rs-motivo = `FERRAMENTA_FORA_DO_PERFIL`.
        rs-texto  = |A ferramenta "{ iv_ferramenta }" não está na política { ls_agente-perfil_id }.|.
      ELSE.
        " As regras de governanca primeiro, depois o acesso
        zcl_aig_regras=>antes( EXPORTING is_agente = ls_agente iv_ferramenta = iv_ferramenta iv_alvo = lv_alvo
                               IMPORTING es_barra = DATA(ls_barra) ).
        IF ls_barra IS NOT INITIAL.
          rs-motivo = zcl_aig_regras=>c_motivo.
          rs-texto  = ls_barra-texto.
        ELSE.
          regras( EXPORTING is_agente = ls_agente is_perfil = ls_perfil is_perm = ls_perm iv_alvo = lv_alvo
                  IMPORTING ev_motivo = rs-motivo ev_msg = rs-texto ).
        ENDIF.
        " Um campo pedido que a politica esconde
        IF rs-motivo IS INITIAL AND iv_campos IS NOT INITIAL AND ls_perm-mascarados IS NOT INITIAL.
          SPLIT to_upper( CONV string( iv_campos ) ) AT ',' INTO TABLE lt_campos.
          LOOP AT lt_campos INTO DATA(lv_campo).
            lv_campo = condense( lv_campo ).
            IF lv_campo IS NOT INITIAL
               AND zcl_aig_ferramentas=>na_lista( iv_nome = lv_campo iv_lista = ls_perm-mascarados ) = abap_true.
              rs-motivo = `CAMPO_MASCARADO`.
              rs-texto  = |O campo { lv_campo } é escondido pela política { ls_agente-perfil_id }.|.
              EXIT.
            ENDIF.
          ENDLOOP.
        ENDIF.
      ENDIF.
    ENDIF.
    rs-passaria = xsdbool( rs-motivo IS INITIAL ).
    IF rs-passaria = abap_true.
      rs-texto = |Passaria: a política { ls_agente-perfil_id } libera { iv_ferramenta } em { lv_alvo }|
              && COND string( WHEN ls_perfil-cpf_cnpj = zcl_aig_politica=>c_cpf_mascarar
                              THEN `, com CPF e CNPJ escondidos na resposta.`
                              WHEN ls_perfil-cpf_cnpj = zcl_aig_politica=>c_cpf_barrar
                              THEN `; se a resposta trouxer CPF ou CNPJ, é barrada.` ELSE `.` ).
    ELSE.
      rs-regra = zcl_aig_politica=>regra_texto( rs-motivo ).
    ENDIF.
  ENDMETHOD.

  METHOD limpar.
    SELECT SINGLE guarda_dias FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(lv_dias).
    IF lv_dias <= 0.
      lv_dias = 30.
    ENDIF.
    DATA(lv_corte) = CONV d( sy-datum - lv_dias ).
    DELETE FROM zaig_chamada WHERE dia < @lv_corte.
    rv_apagadas = sy-dbcnt.
    DELETE FROM zaig_fora WHERE dia < @lv_corte.
    rv_apagadas = rv_apagadas + sy-dbcnt.
  ENDMETHOD.

  METHOD j.
    DATA lv TYPE string.
    lv = iv.
    rv = `"` && escape( val = lv format = cl_abap_format=>e_json_string ) && `"`.
  ENDMETHOD.

  METHOD erro.
    rv = `{"jsonrpc":"2.0","id":` && iv_id && `,"error":{"code":` && |{ iv_codigo }|
      && `,"message":` && j( iv_msg ) && `,"data":{"motivo":` && j( iv_motivo ) && `}}}`.
  ENDMETHOD.

  METHOD resultado.
    rv = `{"jsonrpc":"2.0","id":` && iv_id && `,"result":` && iv_json && `}`.
  ENDMETHOD.

  METHOD texto_mcp.
    rv = `{"content":[{"type":"text","text":` && j( iv_texto ) && `}],"isError":`
      && COND string( WHEN iv_erro = abap_true THEN `true` ELSE `false` ) && `}`.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_rg_api DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: o que o app Regras le e grava (servico /sap/bc/zaig/regras).
* Le o catalogo (ZAIG_REGRA, ZAIG_RG_PAR), o estado na empresa (ZAIG_RG_EST), os modelos (ZAIG_RG_MODELO,
* ZAIG_MODELO_RG), as excecoes (ZAIG_RG_EXC), as regras da empresa (ZAIG_RG_EMP) e as quebras dos ultimos 7 dias
* (ZAIG_CHAMADA-REGRA e, para a R19, a ZAIG_FORA). Toda mudanca grava quem e quando no estado e no rastro (ZAIG_RG_LOG).
* 25/11/2026, catalogo unico (docs/REGRAS_DE_GOVERNANCA.md, "Um catalogo so"): o catalogo inteiro, agrupado pelo que
* a regra vigia: P (a IA na porta; as quebras na ZAIG_CHAMADA), L (as pessoas e os usuarios no log; os achados do
* Raio-X na ZAIG_RX_I_ACHN) e F (a IA por fora; a ZAIG_FORA). O historico com o ID antigo entra pelo de/para.
* A excecao da regra L e de um usuario SAP; a da P e da F, de uma IA cadastrada.
* 25/11/2026, categorias e funcoes (item 1 da docs/REVISAO_DO_PRODUTO.md): nenhuma tela pede tabela.
*   a regra da empresa e uma ou duas funcoes de IA (ZCL_AIG_FUNCAO) e o contexto (a IA, o sistema, o horario, o volume);
*   as funcoes: as de fabrica e as da empresa (categorias e ferramentas), com as regras que usam cada uma;
*   as categorias: cada uma com os criterios de onde o SAP a tira e as excecoes, e a busca
*   "em que categoria cai este objeto?" (so para conferir), de onde nasce a excecao.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_param,
             param       TYPE string,
             titulo      TYPE string,
             tipo        TYPE string,
             valor       TYPE string,
             recomendado TYPE string,
             ajuda       TYPE string,
           END OF ty_param,
           ty_t_param TYPE STANDARD TABLE OF ty_param WITH EMPTY KEY,
           BEGIN OF ty_exc,
             agente     TYPE string,
             nome       TYPE string,
             motivo     TYPE string,
             valido_ate TYPE string,
             vencida    TYPE abap_bool,
             criado_por TYPE string,
           END OF ty_exc,
           ty_t_exc TYPE STANDARD TABLE OF ty_exc WITH EMPTY KEY,
           BEGIN OF ty_regra,
             id             TYPE string,
             grupo          TYPE string,
             vigia          TYPE string,
             antes          TYPE string,
             gravidade      TYPE string,
             sujeito        TYPE string,
             titulo         TYPE string,
             porque         TYPE string,
             referencia     TYPE string,
             como           TYPE string,
             disponivel     TYPE abap_bool,
             empresa        TYPE abap_bool,
             ligada         TYPE abap_bool,
             ligada_fabrica TYPE abap_bool,
             efeito         TYPE string,
             efeito_padrao  TYPE string,
             efeitos        TYPE string,
             alterado_por   TYPE string,
             alterado_em    TYPE string,
             quebras7       TYPE i,
             barradas7      TYPE i,
             condicao       TYPE string,
             funcao         TYPE string,
             funcao_titulo  TYPE string,
             funcoes        TYPE string_table,
             params         TYPE ty_t_param,
             excecoes       TYPE ty_t_exc,
             modelos        TYPE string_table,
           END OF ty_regra,
           ty_t_regra TYPE STANDARD TABLE OF ty_regra WITH EMPTY KEY,
           BEGIN OF ty_grupo,
             id      TYPE string,
             vigia   TYPE string,
             titulo  TYPE string,
             pergunta TYPE string,
             icone   TYPE string,
             regras  TYPE ty_t_regra,
           END OF ty_grupo,
           ty_t_grupo TYPE STANDARD TABLE OF ty_grupo WITH EMPTY KEY,
           BEGIN OF ty_modelo,
             id          TYPE string,
             titulo      TYPE string,
             para_quem   TYPE string,
             icone       TYPE string,
             ativo       TYPE abap_bool,
             de_fabrica  TYPE abap_bool,
             ativado_por TYPE string,
             ativado_em  TYPE string,
             regras      TYPE string_table,
             ligadas     TYPE i,
           END OF ty_modelo,
           ty_t_modelo TYPE STANDARD TABLE OF ty_modelo WITH EMPTY KEY,
           BEGIN OF ty_agente,
             id   TYPE string,
             nome TYPE string,
           END OF ty_agente,
           ty_t_agente TYPE STANDARD TABLE OF ty_agente WITH EMPTY KEY,
           BEGIN OF ty_funcao,
             id          TYPE string,
             titulo      TYPE string,
             descricao   TYPE string,
             tipo        TYPE string,
             icone       TYPE string,
             fabrica     TYPE abap_bool,
             categorias  TYPE string_table,
             ferramentas TYPE string,
             regras      TYPE string_table,
             acessos     TYPE string_table,
             chamadas7   TYPE i,
           END OF ty_funcao,
           ty_t_funcao TYPE STANDARD TABLE OF ty_funcao WITH EMPTY KEY,
           BEGIN OF ty_dia,
             dia      TYPE string,
             barradas TYPE i,
             alertas  TYPE i,
             log      TYPE i,
             fora     TYPE i,
           END OF ty_dia,
           BEGIN OF ty_vigia,
             id        TYPE string,
             titulo    TYPE string,
             pergunta  TYPE string,
             fonte     TYPE string,
             icone     TYPE string,
             regras    TYPE i,
             ligadas   TYPE i,
             quebras7  TYPE i,
           END OF ty_vigia,
           ty_t_vigia TYPE STANDARD TABLE OF ty_vigia WITH EMPTY KEY,
           ty_t_dia TYPE STANDARD TABLE OF ty_dia WITH EMPTY KEY,
           BEGIN OF ty_catalogo,
             ok        TYPE abap_bool,
             usuario   TYPE string,
             sistema   TYPE string,
             agora     TYPE string,
             total     TYPE i,
             ligadas   TYPE i,
             em_breve  TYPE i,
             quebras7  TYPE i,
             barradas7 TYPE i,
             alertas7  TYPE i,
             log7      TYPE i,
             fora7     TYPE i,
             vigias    TYPE ty_t_vigia,
             dias      TYPE ty_t_dia,
             modelos   TYPE ty_t_modelo,
             grupos    TYPE ty_t_grupo,
             agentes   TYPE ty_t_agente,
             funcoes   TYPE ty_t_funcao,
           END OF ty_catalogo.
    CLASS-METHODS pode_ler RETURNING VALUE(rv) TYPE abap_bool.
    "! Mudar regra, excecao, modelo, categoria ou funcao pede S_ADMI_FCD AUDA, como a Central (RAP); ver segue AUDD
    CLASS-METHODS pode_mudar RETURNING VALUE(rv) TYPE abap_bool.
    "! A rota grava? (as que so leem ou so calculam, como o montar do assistente, seguem com AUDD)
    CLASS-METHODS muda IMPORTING iv_metodo TYPE clike iv_rota TYPE clike RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS catalogo RETURNING VALUE(rv) TYPE string.
    "! As quebras de uma regra nos ultimos 7 dias (ate 100) e o rastro das mudancas dela
    CLASS-METHODS quebras  IMPORTING iv_regra TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS ligar    IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS efeito   IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS parametros IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS excecao  IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS modelo   IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    "! O assistente: a frase da regra e quantas chamadas dos ultimos 7 dias ela teria pego (sem gravar)
    CLASS-METHODS montar   IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS criar    IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS apagar   IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    "! As categorias de dado: os criterios de onde o SAP tira cada uma, as excecoes e o uso em 7 dias
    CLASS-METHODS categorias RETURNING VALUE(rv) TYPE string.
    "! Em que categoria cai um objeto (so para conferir): a categoria, o criterio e as evidencias
    CLASS-METHODS classificar IMPORTING iv_objeto TYPE clike RETURNING VALUE(rv) TYPE string.
    "! A excecao de categoria: {objeto, categoria, motivo, remover}
    CLASS-METHODS excecao_categoria IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    "! A funcao criada pela empresa: {titulo, descricao, categorias[], ferramentas[]} ou {funcao, remover}
    CLASS-METHODS funcao IMPORTING iv_corpo TYPE string RETURNING VALUE(rv) TYPE string.
    "! As funcoes (as de fabrica e as da empresa), com as regras e os acessos que usam cada uma
    CLASS-METHODS funcoes RETURNING VALUE(rt) TYPE ty_t_funcao.
    CLASS-METHODS json     IMPORTING ia_dados TYPE any RETURNING VALUE(rv) TYPE string.
    "! O que muda na regra, gravado no estado (quem e quando) e no rastro; usado pela tela e pelas provas
    CLASS-METHODS gravar_estado
      IMPORTING iv_regra  TYPE clike
                iv_ligada TYPE abap_bool OPTIONAL
                iv_efeito TYPE clike OPTIONAL
                iv_params TYPE clike OPTIONAL
                iv_mudar  TYPE string
                iv_texto  TYPE clike
      RETURNING VALUE(rv_msg) TYPE string.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_pedido,
             regra       TYPE string,
             ligada      TYPE abap_bool,
             efeito      TYPE string,
             params      TYPE ty_t_param,
             agente      TYPE string,
             motivo      TYPE string,
             valido_ate  TYPE string,
             remover     TYPE abap_bool,
             modelo      TYPE string,
             ativar      TYPE abap_bool,
             titulo      TYPE string,
             porque      TYPE string,
             ferramenta  TYPE string,
             alvo        TYPE string,
             sistema     TYPE string,
             hora_de     TYPE string,
             hora_ate    TYPE string,
             volume      TYPE i,
             funcao1     TYPE string,
             funcao2     TYPE string,
             funcao      TYPE string,
             objeto      TYPE string,
             categoria   TYPE string,
             descricao   TYPE string,
             categorias  TYPE string_table,
             ferramentas TYPE string_table,
           END OF ty_pedido.
    CLASS-METHODS ler_pedido IMPORTING iv TYPE string RETURNING VALUE(rs) TYPE ty_pedido.
    CLASS-METHODS quando IMPORTING iv TYPE timestampl RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS log
      IMPORTING iv_regra TYPE clike OPTIONAL iv_modelo TYPE clike OPTIONAL iv_acao TYPE clike iv_texto TYPE clike.
    CLASS-METHODS hora_de_texto IMPORTING iv TYPE string RETURNING VALUE(rv) TYPE t.
    CLASS-METHODS frase IMPORTING is TYPE zaig_rg_emp iv_efeito TYPE clike RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS ok IMPORTING iv_msg TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS falha IMPORTING iv_msg TYPE string RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS nome_efeito IMPORTING iv TYPE clike RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_rg_api IMPLEMENTATION.
  METHOD pode_ler.
    " Desde 27/11/2026 (P1): ZAIG_GOV VER, ou o S_ADMI_FCD AUDD de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_ver ).
  ENDMETHOD.

  METHOD pode_mudar.
    " Desde 27/11/2026 (P1): ZAIG_GOV CONF, ou o S_ADMI_FCD AUDA de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_conf ).
  ENDMETHOD.

  METHOD muda.
    rv = xsdbool( to_upper( iv_metodo ) = `POST` AND to_lower( iv_rota ) <> `montar` ).
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia_dados compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.

  METHOD ok.
    rv = `{"ok":true,"mensagem":` && json( iv_msg ) && `}`.
  ENDMETHOD.

  METHOD falha.
    rv = `{"ok":false,"mensagem":` && json( iv_msg ) && `}`.
  ENDMETHOD.

  METHOD ler_pedido.
    TRY.
        /ui2/cl_json=>deserialize( EXPORTING json = iv pretty_name = /ui2/cl_json=>pretty_mode-camel_case CHANGING data = rs ).
      CATCH cx_root.
        CLEAR rs.
    ENDTRY.
    rs-regra  = to_upper( condense( rs-regra ) ).
    rs-modelo = to_upper( condense( rs-modelo ) ).
    rs-agente = to_upper( condense( rs-agente ) ).
    rs-efeito = to_upper( condense( rs-efeito ) ).
    rs-funcao1 = to_upper( condense( rs-funcao1 ) ).
    rs-funcao2 = to_upper( condense( rs-funcao2 ) ).
    rs-funcao  = to_upper( condense( rs-funcao ) ).
    rs-objeto  = to_upper( condense( rs-objeto ) ).
    rs-categoria = to_upper( condense( rs-categoria ) ).
  ENDMETHOD.

  METHOD quando.
    IF iv IS INITIAL.
      RETURN.
    ENDIF.
    DATA lv_ts TYPE timestamp.
    lv_ts = iv.
    CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE DATA(lv_d) TIME DATA(lv_t).
    rv = |{ lv_d+6(2) }/{ lv_d+4(2) }/{ lv_d(4) } { lv_t(2) }:{ lv_t+2(2) }|.
  ENDMETHOD.

  METHOD nome_efeito.
    rv = SWITCH #( iv WHEN 'B' THEN `Barrar` WHEN 'A' THEN `Alertar` WHEN 'M' THEN `Esconder`
                      WHEN 'S' THEN `Alertar e suspender` ELSE CONV string( iv ) ).
  ENDMETHOD.

  METHOD log.
    DATA ls TYPE zaig_rg_log.
    TRY.
        ls-id = cl_system_uuid=>create_uuid_x16_static( ).
      CATCH cx_uuid_error.
        RETURN.
    ENDTRY.
    GET TIME STAMP FIELD ls-carimbo.
    ls-usuario   = sy-uname.
    ls-regra_id  = iv_regra.
    ls-modelo_id = iv_modelo.
    ls-acao      = iv_acao.
    ls-texto     = iv_texto.
    INSERT zaig_rg_log FROM @ls.
  ENDMETHOD.

  METHOD gravar_estado.
    SELECT SINGLE * FROM zaig_rg_est WHERE regra_id = @iv_regra INTO @DATA(ls_est).
    IF sy-subrc <> 0.
      ls_est-regra_id = iv_regra.
    ENDIF.
    IF iv_mudar CS `L`.
      ls_est-ligada = iv_ligada.
    ENDIF.
    IF iv_mudar CS `E`.
      ls_est-efeito = iv_efeito.
    ENDIF.
    IF iv_mudar CS `P`.
      ls_est-parametros = iv_params.
    ENDIF.
    ls_est-alterado_por = sy-uname.
    GET TIME STAMP FIELD ls_est-alterado_em.
    MODIFY zaig_rg_est FROM @ls_est.
    log( iv_regra = iv_regra iv_acao = COND #( WHEN iv_mudar = `L` AND iv_ligada = abap_true THEN `LIGOU`
                                               WHEN iv_mudar = `L` THEN `DESLIGOU`
                                               WHEN iv_mudar = `E` THEN `EFEITO` ELSE `PARAMETROS` )
         iv_texto = iv_texto ).
    COMMIT WORK AND WAIT.
    rv_msg = |{ iv_texto } ({ sy-uname }, { quando( ls_est-alterado_em ) }).|.
  ENDMETHOD.

  METHOD catalogo.
    DATA ls TYPE ty_catalogo.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    ls-ok = abap_true.
    ls-usuario = sy-uname.
    ls-sistema = zcl_aig_politica=>sistema_atual( ).
    ls-agora   = quando( lv_agora ).
    DATA(lv_d7) = CONV d( sy-datum - 6 ).

    SELECT * FROM zaig_regra ORDER BY ordem INTO TABLE @DATA(lt_regra).
    SELECT * FROM zaig_rg_emp ORDER BY regra_id INTO TABLE @DATA(lt_emp).
    SELECT * FROM zaig_rg_est INTO TABLE @DATA(lt_est).
    SELECT * FROM zaig_rg_par ORDER BY regra_id, ordem INTO TABLE @DATA(lt_par).
    SELECT * FROM zaig_rg_exc INTO TABLE @DATA(lt_exc).
    SELECT * FROM zaig_rg_modelo ORDER BY ordem INTO TABLE @DATA(lt_mod).
    " O ativo e decisao do cliente (27/11/2026, aprovacao 2.8): mora na ZAIG_MODELO_EST (classe C), nao na de fabrica
    SELECT * FROM zaig_modelo_est INTO TABLE @DATA(lt_mest).
    LOOP AT lt_mod ASSIGNING FIELD-SYMBOL(<ls_mod>).
      DATA(ls_mest) = VALUE #( lt_mest[ modelo_id = <ls_mod>-modelo_id ] OPTIONAL ).
      <ls_mod>-ativo       = ls_mest-ativo.
      <ls_mod>-ativado_por = ls_mest-ativado_por.
      <ls_mod>-ativado_em  = ls_mest-ativado_em.
    ENDLOOP.
    SELECT * FROM zaig_modelo_rg INTO TABLE @DATA(lt_mrg).
    SELECT agente_id, nome FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_ag).
    SELECT regra, resultado, COUNT(*) AS n FROM zaig_chamada
      WHERE dia >= @lv_d7 AND regra <> ' ' GROUP BY regra, resultado INTO TABLE @DATA(lt_q).
    " O ID gravado antes do catalogo unico (R01...) vira o de hoje (P01...)
    LOOP AT lt_q ASSIGNING FIELD-SYMBOL(<q>).
      <q>-regra = zcl_aig_catalogo=>id( iv_origem = zcl_aig_catalogo=>c_porta iv_id = <q>-regra ).
    ENDLOOP.
    SELECT dia, resultado, COUNT(*) AS n FROM zaig_chamada
      WHERE dia >= @lv_d7 AND regra <> ' ' GROUP BY dia, resultado INTO TABLE @DATA(lt_qd).
    SELECT COUNT(*) FROM zaig_fora WHERE dia >= @lv_d7 INTO @DATA(lv_fora).
    SELECT dia, COUNT(*) AS n FROM zaig_fora WHERE dia >= @lv_d7 GROUP BY dia INTO TABLE @DATA(lt_fd).
    " As regras do log: os achados gravados pelo Raio-X (uma linha por usuario, IP e hora), ja com o ID de hoje
    SELECT regra, COUNT(*) AS n FROM zaig_rx_i_achn
      WHERE dia >= @lv_d7 AND regra <> 'OK' GROUP BY regra INTO TABLE @DATA(lt_l).
    SELECT dia, COUNT(*) AS n FROM zaig_rx_i_achn
      WHERE dia >= @lv_d7 AND regra <> 'OK' GROUP BY dia INTO TABLE @DATA(lt_ld).

    LOOP AT lt_ag INTO DATA(ls_ag).
      APPEND VALUE #( id = ls_ag-agente_id nome = ls_ag-nome ) TO ls-agentes.
    ENDLOOP.

    DO 7 TIMES.
      DATA(lv_dia) = CONV d( lv_d7 + sy-index - 1 ).
      DATA(ls_dia) = VALUE ty_dia( dia = |{ lv_dia+6(2) }/{ lv_dia+4(2) }| ).
      LOOP AT lt_qd INTO DATA(ls_qd) WHERE dia = lv_dia.
        IF ls_qd-resultado = 'B'.
          ls_dia-barradas = ls_dia-barradas + ls_qd-n.
        ELSE.
          ls_dia-alertas = ls_dia-alertas + ls_qd-n.
        ENDIF.
      ENDLOOP.
      ls_dia-log  = VALUE #( lt_ld[ dia = lv_dia ]-n OPTIONAL ).
      ls_dia-fora = VALUE #( lt_fd[ dia = lv_dia ]-n OPTIONAL ).
      APPEND ls_dia TO ls-dias.
    ENDDO.

    " O que a regra vigia: as tres partes do catalogo
    ls-vigias = VALUE #(
      ( id = `P` titulo = `A IA na porta` pergunta = `O que vale para toda IA que entra pelo MCP`
        fonte = `A chamada da IA, na hora: a porta barra, alerta ou esconde.` icone = `sap-icon://shield` )
      ( id = `L` titulo = `As pessoas e os usuários no log` pergunta = `O que o log do SAP mostra depois`
        fonte = `O Security Audit Log e a estatística, de hora em hora: vira caso, não barra.` icone = `sap-icon://inspection` )
      ( id = `F` titulo = `A IA por fora da porta` pergunta = `Quem tenta escapar das regras`
        fonte = `O usuário de uma IA cadastrada aparecendo no log por outro caminho.` icone = `sap-icon://journey-depart` ) ).

    " Os grupos, na ordem do catalogo
    ls-grupos = VALUE #(
      ( id = `IDENTIDADE` vigia = `P` titulo = `Identidade` pergunta = `Toda IA responde a alguém` icone = `sap-icon://badge` )
      ( id = `ONDE`       vigia = `P` titulo = `Onde`       pergunta = `Em que sistema a IA pode entrar` icone = `sap-icon://it-system` )
      ( id = `DADO`       vigia = `P` titulo = `Dado`       pergunta = `O que nunca sai` icone = `sap-icon://locked` )
      ( id = `ACAO`       vigia = `P` titulo = `Ação`       pergunta = `O que a IA pode mudar` icone = `sap-icon://edit` )
      ( id = `VOLUME`     vigia = `P` titulo = `Volume e horário` pergunta = `O padrão de quem está raspando dado` icone = `sap-icon://line-chart` )
      ( id = `EMPRESA`    vigia = `P` titulo = `Criadas pela empresa` pergunta = `As regras que a empresa montou` icone = `sap-icon://add-activity` )
      ( id = `CODIGO`     vigia = `P` titulo = `Por código, da empresa` pergunta = `As regras que a empresa escreveu numa classe ABAP` icone = `sap-icon://source-code` )
      ( id = `L_LOGON`    vigia = `L` titulo = `Logon e identidade` pergunta = `Quem entra, de onde e com que usuário` icone = `sap-icon://key-user-settings` )
      ( id = `L_DADO`     vigia = `L` titulo = `O dado lido por fora da tela` pergunta = `Tabela crua, SQL, RFC, OData e download` icone = `sap-icon://table-view` )
      ( id = `L_CODIGO`   vigia = `L` titulo = `Código e ferramenta` pergunta = `Debug, código novo, comando e robô` icone = `sap-icon://source-code` )
      ( id = `L_CONTA`    vigia = `L` titulo = `Usuário e auditoria` pergunta = `Quem mexe no acesso e no próprio registro` icone = `sap-icon://person-placeholder` )
      ( id = `L_PADRAO`   vigia = `L` titulo = `Fora do normal` pergunta = `O que o usuário nunca fez` icone = `sap-icon://trend-up` )
      ( id = `L_SAUDE`    vigia = `L` titulo = `A saúde do Raio-X` pergunta = `O log foi lido?` icone = `sap-icon://stethoscope` )
      ( id = `FORA`       vigia = `F` titulo = `Por fora da porta` pergunta = `Quem tenta escapar das regras` icone = `sap-icon://journey-depart` ) ).
    SELECT origem, id_antigo, regra_id FROM zaig_rg_depara INTO TABLE @DATA(lt_dp).

    DATA lt_todas TYPE ty_t_regra.
    LOOP AT lt_regra INTO DATA(ls_r).
      APPEND VALUE #( id = ls_r-regra_id grupo = ls_r-grupo vigia = ls_r-vigia gravidade = ls_r-gravidade
                      sujeito = COND #( WHEN ls_r-vigia = 'L' THEN `usuário SAP` ELSE `IA` )
                      antes = REDUCE string( INIT a = `` FOR d IN lt_dp WHERE ( regra_id = ls_r-regra_id )
                                             NEXT a = a && COND #( WHEN a IS NOT INITIAL THEN `, ` ) && d-id_antigo
                                                      && COND #( WHEN d-origem = 'L' THEN ` do Raio-X` ELSE ` da governança` ) )
                      titulo = ls_r-titulo porque = ls_r-porque
                      referencia = ls_r-referencia como = ls_r-como disponivel = ls_r-disponivel
                      ligada_fabrica = ls_r-ligada_fabrica efeito_padrao = ls_r-efeito_padrao efeitos = ls_r-efeitos
                      funcao = ls_r-funcao
                      funcao_titulo = COND #( WHEN ls_r-funcao IS NOT INITIAL THEN zcl_aig_funcao=>titulo( ls_r-funcao ) ) )
             TO lt_todas.
    ENDLOOP.
    LOOP AT lt_emp INTO DATA(ls_e).
      APPEND VALUE #( id = ls_e-regra_id grupo = `EMPRESA` vigia = `P` sujeito = `IA` titulo = ls_e-titulo porque = ls_e-porque
                      referencia = |Criada por { ls_e-criado_por } em { quando( ls_e-criado_em ) }|
                      como = COND #( WHEN ls_e-funcao2 IS NOT INITIAL
                                     THEN `Combinação de duas funções: a chamada faz uma, e a IA já fez a outra hoje (ou na mesma chamada).`
                                     ELSE `A regra vale quando a função e o contexto escolhidos batem.` )
                      disponivel = abap_true empresa = abap_true efeito_padrao = 'B' efeitos = 'BA'
                      funcoes = VALUE #( ( COND #( WHEN ls_e-funcao1 IS NOT INITIAL THEN zcl_aig_funcao=>titulo( ls_e-funcao1 ) ) )
                                         ( COND #( WHEN ls_e-funcao2 IS NOT INITIAL THEN zcl_aig_funcao=>titulo( ls_e-funcao2 ) ) ) ) ) TO lt_todas.
    ENDLOOP.
    " As regras do cliente por codigo (a classe que implementa a ZIF_AIG_REGRA, item 2 da auditoria v2): aparecem sozinhas, pelo
    " DESCREVER de cada implementacao, desligadas ate alguem ligar; o estado e o rastro sao os mesmos das outras
    LOOP AT zcl_aig_regras=>descrever( ) INTO DATA(ls_b) WHERE produto = abap_false.
      IF line_exists( lt_todas[ id = ls_b-id ] ).
        CONTINUE.
      ENDIF.
      APPEND VALUE #( id = ls_b-id grupo = `CODIGO` vigia = `P` sujeito = `IA` titulo = ls_b-titulo porque = ls_b-porque
                      gravidade = ls_b-gravidade
                      referencia = |Regra por código, da empresa: a classe { ls_b-classe }|
                      como = COND #( WHEN ls_b-como IS NOT INITIAL THEN ls_b-como
                                     ELSE `A classe do cliente olha cada chamada; o efeito é o que a empresa escolhe aqui.` )
                      disponivel = abap_true efeito_padrao = ls_b-efeito_padrao
                      efeitos = COND #( WHEN ls_b-efeitos IS NOT INITIAL THEN ls_b-efeitos ELSE `BA` ) ) TO lt_todas.
    ENDLOOP.

    LOOP AT lt_todas ASSIGNING FIELD-SYMBOL(<r>).
      DATA ls_est TYPE zaig_rg_est.
      CLEAR ls_est.
      READ TABLE lt_est INTO ls_est WITH KEY regra_id = <r>-id.
      IF sy-subrc = 0.
        <r>-ligada = ls_est-ligada.
        <r>-efeito = COND #( WHEN ls_est-efeito IS NOT INITIAL THEN ls_est-efeito ELSE <r>-efeito_padrao ).
        <r>-alterado_por = ls_est-alterado_por.
        <r>-alterado_em  = quando( ls_est-alterado_em ).
      ELSE.
        <r>-efeito = <r>-efeito_padrao.
      ENDIF.
      IF <r>-disponivel = abap_false.
        <r>-ligada = abap_false.
        ls-em_breve = ls-em_breve + 1.
      ENDIF.
      DATA(lt_val) = zcl_aig_regras=>ler_params( ls_est-parametros ).
      LOOP AT lt_par INTO DATA(ls_p) WHERE regra_id = <r>-id.
        DATA(lv_nome) = to_upper( condense( CONV string( ls_p-param ) ) ).
        APPEND VALUE #( param = lv_nome titulo = ls_p-titulo tipo = ls_p-tipo recomendado = ls_p-recomendado
                        ajuda = ls_p-ajuda
                        valor = COND #( WHEN line_exists( lt_val[ nome = lv_nome ] ) THEN lt_val[ nome = lv_nome ]-valor
                                        ELSE condense( CONV string( ls_p-recomendado ) ) ) ) TO <r>-params.
      ENDLOOP.
      LOOP AT lt_exc INTO DATA(ls_x) WHERE regra_id = <r>-id.
        APPEND VALUE #( agente = ls_x-agente_id nome = VALUE #( lt_ag[ agente_id = ls_x-agente_id ]-nome OPTIONAL )
                        motivo = ls_x-motivo criado_por = ls_x-criado_por
                        valido_ate = COND #( WHEN ls_x-valido_ate IS NOT INITIAL
                                             THEN |{ ls_x-valido_ate+6(2) }/{ ls_x-valido_ate+4(2) }/{ ls_x-valido_ate(4) }| )
                        vencida = xsdbool( ls_x-valido_ate IS NOT INITIAL AND ls_x-valido_ate < sy-datum ) ) TO <r>-excecoes.
      ENDLOOP.
      LOOP AT lt_q INTO DATA(ls_q) WHERE regra = <r>-id.
        <r>-quebras7 = <r>-quebras7 + ls_q-n.
        IF ls_q-resultado = 'B'.
          <r>-barradas7 = <r>-barradas7 + ls_q-n.
        ENDIF.
      ENDLOOP.
      IF <r>-id = 'F01'.
        <r>-quebras7 = lv_fora.
      ENDIF.
      IF <r>-vigia = `L`.
        <r>-quebras7 = VALUE #( lt_l[ regra = <r>-id ]-n OPTIONAL ).
        ls-log7 = ls-log7 + <r>-quebras7.
      ENDIF.
      LOOP AT lt_mrg INTO DATA(ls_mr) WHERE regra_id = <r>-id.
        APPEND CONV string( ls_mr-modelo_id ) TO <r>-modelos.
      ENDLOOP.
      IF <r>-empresa = abap_true.
        READ TABLE lt_emp INTO ls_e WITH KEY regra_id = <r>-id.
        <r>-condicao = frase( is = ls_e iv_efeito = <r>-efeito ).
      ENDIF.
      ls-total = ls-total + 1.
      IF <r>-ligada = abap_true.
        ls-ligadas = ls-ligadas + 1.
      ENDIF.
      ls-quebras7  = ls-quebras7 + <r>-quebras7.
      ls-barradas7 = ls-barradas7 + <r>-barradas7.
      READ TABLE ls-vigias ASSIGNING FIELD-SYMBOL(<v>) WITH KEY id = <r>-vigia.
      IF sy-subrc = 0.
        <v>-regras = <v>-regras + 1.
        <v>-quebras7 = <v>-quebras7 + <r>-quebras7.
        IF <r>-ligada = abap_true.
          <v>-ligadas = <v>-ligadas + 1.
        ENDIF.
      ENDIF.
      READ TABLE ls-grupos ASSIGNING FIELD-SYMBOL(<g>) WITH KEY id = <r>-grupo.
      IF sy-subrc = 0.
        APPEND <r> TO <g>-regras.
      ENDIF.
    ENDLOOP.
    DELETE ls-grupos WHERE regras IS INITIAL AND id <> `EMPRESA`.
    ls-fora7 = lv_fora.
    " As quebras da porta (barradas e alertas) continuam separadas dos achados do log e da F01
    ls-quebras7 = ls-quebras7 - ls-log7 - lv_fora.
    ls-alertas7 = ls-quebras7 - ls-barradas7.
    LOOP AT lt_todas ASSIGNING <r> WHERE empresa = abap_true.
      DELETE <r>-funcoes WHERE table_line IS INITIAL.
    ENDLOOP.
    ls-funcoes = funcoes( ).

    LOOP AT lt_mod INTO DATA(ls_m).
      DATA(ls_mo) = VALUE ty_modelo( id = ls_m-modelo_id titulo = ls_m-titulo para_quem = ls_m-para_quem icone = ls_m-icone
                                     ativo = ls_m-ativo de_fabrica = ls_m-de_fabrica ativado_por = ls_m-ativado_por
                                     ativado_em = quando( ls_m-ativado_em ) ).
      LOOP AT lt_mrg INTO ls_mr WHERE modelo_id = ls_m-modelo_id.
        APPEND CONV string( ls_mr-regra_id ) TO ls_mo-regras.
        IF line_exists( lt_todas[ id = ls_mr-regra_id ligada = abap_true ] ).
          ls_mo-ligadas = ls_mo-ligadas + 1.
        ENDIF.
      ENDLOOP.
      APPEND ls_mo TO ls-modelos.
    ENDLOOP.
    rv = json( ls ).
  ENDMETHOD.

  METHOD quebras.
    TYPES: BEGIN OF ty_q,
             quando     TYPE string,
             agente     TYPE string,
             ferramenta TYPE string,
             alvo       TYPE string,
             categoria  TYPE string,
             resultado  TYPE string,
             texto      TYPE string,
           END OF ty_q,
           BEGIN OF ty_h,
             quando  TYPE string,
             usuario TYPE string,
             acao    TYPE string,
             texto   TYPE string,
           END OF ty_h,
           BEGIN OF ty_r,
             ok        TYPE abap_bool,
             regra     TYPE string,
             quebras   TYPE STANDARD TABLE OF ty_q WITH EMPTY KEY,
             historico TYPE STANDARD TABLE OF ty_h WITH EMPTY KEY,
           END OF ty_r.
    DATA ls TYPE ty_r.
    DATA(lv_regra) = to_upper( condense( CONV string( iv_regra ) ) ).
    DATA(lv_d7) = CONV d( sy-datum - 6 ).
    ls-ok = abap_true.
    lv_regra = zcl_aig_catalogo=>id( iv_origem = zcl_aig_catalogo=>c_porta iv_id = lv_regra ).
    ls-regra = lv_regra.
    DATA(lr_cod) = zcl_aig_catalogo=>codigos( VALUE #( ( lv_regra ) ) ).
    IF lv_regra IS NOT INITIAL AND lv_regra(1) = `L`.
      SELECT dia, hora, usuario, ip, qtd, detalhe, nome FROM zaig_rx_i_achn
        WHERE regra = @lv_regra AND dia >= @lv_d7
        ORDER BY dia DESCENDING, hora DESCENDING INTO TABLE @DATA(lt_a) UP TO 100 ROWS.
      LOOP AT lt_a INTO DATA(ls_a).
        APPEND VALUE #( quando = |{ ls_a-dia+6(2) }/{ ls_a-dia+4(2) } { ls_a-hora(2) }h|
                        agente = ls_a-usuario ferramenta = |{ ls_a-qtd } vez(es)| alvo = ls_a-ip
                        resultado = `Virou caso` texto = condense( |{ ls_a-nome }: { ls_a-detalhe }| ) ) TO ls-quebras.
      ENDLOOP.
    ELSEIF lv_regra = `F01`.
      SELECT dia, hora, agente_id, usuario, regra AS nome_regra, detalhe FROM zaig_fora
        WHERE dia >= @lv_d7 ORDER BY dia DESCENDING, hora DESCENDING INTO TABLE @DATA(lt_f) UP TO 100 ROWS.
      LOOP AT lt_f INTO DATA(ls_f).
        APPEND VALUE #( quando = |{ ls_f-dia+6(2) }/{ ls_f-dia+4(2) } { ls_f-hora(2) }:{ ls_f-hora+2(2) }|
                        agente = ls_f-agente_id alvo = ls_f-usuario
                        ferramenta = |pela { zcl_aig_catalogo=>rotulo( iv_id = ls_f-nome_regra iv_origem = zcl_aig_catalogo=>c_log ) }|
                        resultado = `Alerta` texto = ls_f-detalhe ) TO ls-quebras.
      ENDLOOP.
    ELSE.
      SELECT dia, hora, agente_id, ferramenta, alvo, categoria, resultado, texto FROM zaig_chamada
        WHERE regra IN @lr_cod AND dia >= @lv_d7
        ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_c) UP TO 100 ROWS.
      LOOP AT lt_c INTO DATA(ls_c).
        APPEND VALUE #( quando = |{ ls_c-dia+6(2) }/{ ls_c-dia+4(2) } { ls_c-hora(2) }:{ ls_c-hora+2(2) }|
                        agente = ls_c-agente_id ferramenta = ls_c-ferramenta alvo = ls_c-alvo
                        categoria = COND #( WHEN ls_c-categoria IS NOT INITIAL THEN zcl_aig_categoria=>titulo( ls_c-categoria ) )
                        resultado = COND #( WHEN ls_c-resultado = 'B' THEN `Barrada` ELSE `Passou com alerta` )
                        texto = ls_c-texto ) TO ls-quebras.
      ENDLOOP.
    ENDIF.
    SELECT carimbo, usuario, acao, texto FROM zaig_rg_log WHERE regra_id IN @lr_cod
      ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_l) UP TO 30 ROWS.
    LOOP AT lt_l INTO DATA(ls_l).
      APPEND VALUE #( quando = quando( ls_l-carimbo ) usuario = ls_l-usuario acao = ls_l-acao texto = ls_l-texto ) TO ls-historico.
    ENDLOOP.
    rv = json( ls ).
  ENDMETHOD.

  METHOD ligar.
    DATA(ls) = ler_pedido( iv_corpo ).
    SELECT SINGLE titulo, disponivel FROM zaig_regra WHERE regra_id = @ls-regra INTO @DATA(ls_r).
    IF sy-subrc <> 0.
      SELECT SINGLE titulo FROM zaig_rg_emp WHERE regra_id = @ls-regra INTO @ls_r-titulo.
      IF sy-subrc <> 0.
        " A regra por codigo nao esta em tabela: vale o DESCREVER da classe
        " (27/11/2026) a expressao de tabela direto no retorno do metodo nao compilava ("TITULO is not a structure"): via tabela local
        DATA(lt_desc) = zcl_aig_regras=>descrever( ).
        ls_r-titulo = VALUE #( lt_desc[ id = CONV zaig_regra-regra_id( ls-regra ) ]-titulo OPTIONAL ).
        IF ls_r-titulo IS INITIAL.
          rv = falha( |A regra { ls-regra } não existe.| ).
          RETURN.
        ENDIF.
      ENDIF.
      ls_r-disponivel = abap_true.
    ENDIF.
    IF ls-regra = 'L00' AND ls-ligada = abap_false.
      rv = falha( `A L00 é a saúde do próprio Raio-X: sem ela, ninguém sabe que o log parou de ser lido. Ela não desliga.` ).
      RETURN.
    ENDIF.
    IF ls-ligada = abap_true AND ls_r-disponivel = abap_false.
      rv = falha( |A regra { ls-regra } ainda não pode ser ligada: ela chega em breve.| ).
      RETURN.
    ENDIF.
    rv = ok( gravar_estado( iv_regra = ls-regra iv_ligada = ls-ligada iv_mudar = `L`
                            iv_texto = |{ ls-regra } { COND string( WHEN ls-ligada = abap_true THEN `ligada` ELSE `desligada` ) }: { ls_r-titulo }| ) ).
  ENDMETHOD.

  METHOD efeito.
    DATA(ls) = ler_pedido( iv_corpo ).
    SELECT SINGLE efeitos FROM zaig_regra WHERE regra_id = @ls-regra INTO @DATA(lv_efeitos).
    IF sy-subrc <> 0.
      lv_efeitos = 'BA'.
    ENDIF.
    IF ls-efeito IS INITIAL OR strlen( ls-efeito ) <> 1 OR lv_efeitos NS ls-efeito.
      rv = falha( |A regra { ls-regra } não aceita o efeito { ls-efeito }.| ).
      RETURN.
    ENDIF.
    rv = ok( gravar_estado( iv_regra = ls-regra iv_efeito = ls-efeito iv_mudar = `E`
                            iv_texto = |{ ls-regra }: o efeito agora é { nome_efeito( ls-efeito ) }| ) ).
  ENDMETHOD.

  METHOD parametros.
    DATA lt TYPE zcl_aig_regras=>ty_t_par.
    DATA(ls) = ler_pedido( iv_corpo ).
    SELECT param, tipo, titulo FROM zaig_rg_par WHERE regra_id = @ls-regra INTO TABLE @DATA(lt_def).
    DATA(lv_txt) = ``.
    LOOP AT ls-params INTO DATA(ls_p).
      DATA(lv_nome) = to_upper( condense( ls_p-param ) ).
      READ TABLE lt_def INTO DATA(ls_def) WITH KEY param = lv_nome.
      IF sy-subrc <> 0.
        rv = falha( |A regra { ls-regra } não tem o parâmetro { lv_nome }.| ).
        RETURN.
      ENDIF.
      DATA(lv_valor) = to_upper( condense( ls_p-valor ) ).
      REPLACE ALL OCCURRENCES OF `;` IN lv_valor WITH `,`.
      REPLACE ALL OCCURRENCES OF `=` IN lv_valor WITH ``.
      IF ls_def-tipo = 'N' AND ( lv_valor CN '0123456789' OR lv_valor IS INITIAL ).
        rv = falha( |{ ls_def-titulo }: use só número.| ).
        RETURN.
      ENDIF.
      IF ls_def-tipo = 'H'.
        lv_valor = |{ hora_de_texto( lv_valor ) }|.
      ENDIF.
      INSERT VALUE #( nome = lv_nome valor = lv_valor ) INTO TABLE lt.
      lv_txt = lv_txt && COND string( WHEN lv_txt IS NOT INITIAL THEN `; ` ) && |{ ls_def-titulo } = { lv_valor }|.
    ENDLOOP.
    rv = ok( gravar_estado( iv_regra = ls-regra iv_params = zcl_aig_regras=>juntar_params( lt ) iv_mudar = `P`
                            iv_texto = |{ ls-regra }: { lv_txt }| ) ).
  ENDMETHOD.

  METHOD hora_de_texto.
    DATA(lv) = replace( val = iv sub = `:` with = `` occ = 0 ).
    lv = condense( lv ).
    IF strlen( lv ) = 4.
      lv = lv && `00`.
    ELSEIF strlen( lv ) = 2.
      lv = lv && `0000`.
    ENDIF.
    rv = lv.
  ENDMETHOD.

  METHOD excecao.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF ls-remover = abap_true.
      DELETE FROM zaig_rg_exc WHERE regra_id = @ls-regra AND agente_id = @ls-agente.
      log( iv_regra = ls-regra iv_acao = `EXCECAO_FIM` iv_texto = |{ ls-regra }: a exceção de { ls-agente } acabou| ).
      COMMIT WORK AND WAIT.
      rv = ok( |A exceção de { ls-agente } na { ls-regra } foi retirada ({ sy-uname }).| ).
      RETURN.
    ENDIF.
    IF ls-regra IS NOT INITIAL AND ls-regra(1) = 'L'.
      " A regra do log vale para pessoas e usuarios: a excecao e de um usuario SAP
      ls-agente = to_upper( condense( ls-agente ) ).
      SELECT SINGLE bname FROM usr02 WHERE bname = @ls-agente INTO @DATA(lv_us).
      IF sy-subrc <> 0.
        rv = falha( |O usuário { ls-agente } não existe no SAP.| ).
        RETURN.
      ENDIF.
    ELSE.
      SELECT SINGLE agente_id FROM zaig_agente WHERE agente_id = @ls-agente INTO @DATA(lv_ag).
      IF sy-subrc <> 0.
        rv = falha( |A IA { ls-agente } não está cadastrada.| ).
        RETURN.
      ENDIF.
    ENDIF.
    IF condense( ls-motivo ) = ``.
      rv = falha( `A exceção precisa do motivo: é ele que a auditoria vai ler.` ).
      RETURN.
    ENDIF.
    DATA(lv_ate) = CONV d( replace( val = ls-valido_ate pcre = `\D` with = `` occ = 0 ) ).
    DATA(lv_max) = CONV d( sy-datum + 366 ).
    IF lv_ate IS INITIAL OR lv_ate < sy-datum OR lv_ate > lv_max.
      rv = falha( `A exceção precisa de validade, de hoje até um ano.` ).
      RETURN.
    ENDIF.
    DATA(ls_x) = VALUE zaig_rg_exc( regra_id = ls-regra agente_id = ls-agente motivo = ls-motivo valido_ate = lv_ate
                                    criado_por = sy-uname ).
    GET TIME STAMP FIELD ls_x-criado_em.
    MODIFY zaig_rg_exc FROM @ls_x.
    log( iv_regra = ls-regra iv_acao = `EXCECAO` iv_texto = |{ ls-regra }: { ls-agente } fica de fora até { lv_ate DATE = ISO }. { ls-motivo }| ).
    COMMIT WORK AND WAIT.
    rv = ok( |{ ls-agente } fica fora da { ls-regra } até { lv_ate+6(2) }/{ lv_ate+4(2) }/{ lv_ate(4) } ({ sy-uname }).| ).
  ENDMETHOD.

  METHOD modelo.
    DATA(ls) = ler_pedido( iv_corpo ).
    SELECT SINGLE * FROM zaig_rg_modelo WHERE modelo_id = @ls-modelo INTO @DATA(ls_m).
    IF sy-subrc <> 0.
      rv = falha( |O modelo { ls-modelo } não existe.| ).
      RETURN.
    ENDIF.
    SELECT m~regra_id, r~disponivel FROM zaig_modelo_rg AS m INNER JOIN zaig_regra AS r ON r~regra_id = m~regra_id
      WHERE m~modelo_id = @ls-modelo INTO TABLE @DATA(lt_r).
    DATA lv_mudou TYPE i.
    DATA lv_breve TYPE i.
    IF ls-ativar = abap_true.
      LOOP AT lt_r INTO DATA(ls_r).
        IF ls_r-disponivel = abap_false.
          lv_breve = lv_breve + 1.
          CONTINUE.
        ENDIF.
        " d03 (27/11/2026): limpar antes de ler. A regra sem linha de estado herdava o "ligada" da anterior e nao era
        " ligada; no dia 1 (instalacao limpa, sem linha nenhuma) o modelo Essencial nao ligava nada. Sem linha, o
        " gravar_estado cria a linha, e a request recebe a chave dela (a rota modelo leva as regras do modelo)
        DATA lv_lig TYPE abap_bool.
        CLEAR lv_lig.
        SELECT SINGLE ligada FROM zaig_rg_est WHERE regra_id = @ls_r-regra_id INTO @lv_lig.
        IF lv_lig = abap_false.
          gravar_estado( iv_regra = ls_r-regra_id iv_ligada = abap_true iv_mudar = `L`
                         iv_texto = |{ ls_r-regra_id } ligada pelo modelo { ls_m-titulo }| ).
          lv_mudou = lv_mudou + 1.
        ENDIF.
      ENDLOOP.
    ELSE.
      " Desativar desliga so o que nenhum outro modelo ativo pede
      SELECT m~regra_id FROM zaig_modelo_rg AS m INNER JOIN zaig_modelo_est AS o ON o~modelo_id = m~modelo_id
        WHERE o~ativo = 'X' AND m~modelo_id <> @ls-modelo INTO TABLE @DATA(lt_outros).
      LOOP AT lt_r INTO ls_r.
        IF line_exists( lt_outros[ regra_id = ls_r-regra_id ] ).
          CONTINUE.
        ENDIF.
        CLEAR lv_lig.
        SELECT SINGLE ligada FROM zaig_rg_est WHERE regra_id = @ls_r-regra_id INTO @lv_lig.
        IF lv_lig = abap_true.
          gravar_estado( iv_regra = ls_r-regra_id iv_ligada = abap_false iv_mudar = `L`
                         iv_texto = |{ ls_r-regra_id } desligada com o modelo { ls_m-titulo }| ).
          lv_mudou = lv_mudou + 1.
        ENDIF.
      ENDLOOP.
    ENDIF.
    " O ativo vai para a configuracao do cliente (ZAIG_MODELO_EST); a ZAIG_RG_MODELO (de fabrica) nao muda
    DATA(ls_me) = VALUE zaig_modelo_est( modelo_id = ls_m-modelo_id ativo = ls-ativar ativado_por = sy-uname ).
    GET TIME STAMP FIELD ls_me-ativado_em.
    MODIFY zaig_modelo_est FROM @ls_me.
    log( iv_modelo = ls-modelo iv_acao = COND #( WHEN ls-ativar = abap_true THEN `MODELO_ATIVO` ELSE `MODELO_INATIVO` )
         iv_texto = |Modelo { ls_m-titulo } { COND string( WHEN ls-ativar = abap_true THEN `ativado` ELSE `desativado` ) }: { lv_mudou } regras mudaram| ).
    COMMIT WORK AND WAIT.
    rv = ok( |Modelo { ls_m-titulo } { COND string( WHEN ls-ativar = abap_true THEN `ativado` ELSE `desativado` ) }: |
          && |{ lv_mudou } regras { COND string( WHEN ls-ativar = abap_true THEN `ligadas` ELSE `desligadas` ) }|
          && COND string( WHEN lv_breve > 0 THEN |; { lv_breve } chegam em breve| ) && |. ({ sy-uname })| ).
  ENDMETHOD.

  METHOD frase.
    " A regra da empresa em linguagem de negocio: o que a IA faz (as funcoes) e o contexto; nunca o nome de uma tabela
    DATA lt TYPE string_table.
    DATA(lv_f1) = condense( CONV string( is-funcao1 ) ).
    DATA(lv_f2) = condense( CONV string( is-funcao2 ) ).
    DATA(lv_quem) = COND string( WHEN is-cond_agente IS NOT INITIAL THEN |a IA { condense( CONV string( is-cond_agente ) ) }|
                                 ELSE `qualquer IA` ).
    DATA(lv_faz) = COND string(
      WHEN lv_f1 IS NOT INITIAL AND lv_f2 IS NOT INITIAL
        THEN |{ lv_quem } faz "{ zcl_aig_funcao=>titulo( lv_f1 ) }" e "{ zcl_aig_funcao=>titulo( lv_f2 ) }" no mesmo dia|
      WHEN lv_f1 IS NOT INITIAL THEN |{ lv_quem } faz "{ zcl_aig_funcao=>titulo( lv_f1 ) }"|
      WHEN lv_f2 IS NOT INITIAL THEN |{ lv_quem } faz "{ zcl_aig_funcao=>titulo( lv_f2 ) }"|
      ELSE |{ lv_quem } chama o SAP| ).
    IF is-cond_sistema IS NOT INITIAL.
      APPEND |no { replace( val = condense( CONV string( is-cond_sistema ) ) sub = `,` with = ` ou no ` occ = 0 ) }| TO lt.
    ENDIF.
    IF is-cond_hora_de IS NOT INITIAL OR is-cond_hora_ate IS NOT INITIAL.
      APPEND |entre { is-cond_hora_de(2) }h{ is-cond_hora_de+2(2) } e { is-cond_hora_ate(2) }h{ is-cond_hora_ate+2(2) }| TO lt.
    ENDIF.
    IF is-cond_volume > 0.
      APPEND |depois de { is-cond_volume } chamadas na última hora| TO lt.
    ENDIF.
    rv = |Quando { lv_faz }{ COND string( WHEN lt IS NOT INITIAL THEN ` ` && concat_lines_of( table = lt sep = `, ` ) ) }, |
      && |a porta { COND string( WHEN iv_efeito = 'A' THEN `deixa passar e grava o risco` ELSE `barra a chamada` ) }.|.
  ENDMETHOD.

  METHOD montar.
    TYPES: BEGIN OF ty_m,
             ok       TYPE abap_bool,
             frase    TYPE string,
             pegaria  TYPE i,
             agentes  TYPE i,
             exemplos TYPE string_table,
             mensagem TYPE string,
           END OF ty_m,
           BEGIN OF ty_ch,
             agente_id  TYPE zaig_chamada-agente_id,
             dia        TYPE zaig_chamada-dia,
             hora       TYPE zaig_chamada-hora,
             ferramenta TYPE zaig_chamada-ferramenta,
             alvo       TYPE zaig_chamada-alvo,
             categoria  TYPE zaig_chamada-categoria,
             linhas     TYPE zaig_chamada-linhas,
             f1         TYPE abap_bool,
             f2         TYPE abap_bool,
           END OF ty_ch,
           BEGIN OF ty_dia_ag,
             agente_id TYPE zaig_chamada-agente_id,
             dia       TYPE zaig_chamada-dia,
             f1        TYPE abap_bool,
             f2        TYPE abap_bool,
           END OF ty_dia_ag.
    DATA ls_r TYPE ty_m.
    DATA lt_ch TYPE STANDARD TABLE OF ty_ch WITH EMPTY KEY.
    DATA lt_da TYPE STANDARD TABLE OF ty_dia_ag WITH EMPTY KEY.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF ls-funcao1 IS INITIAL AND ls-funcao2 IS NOT INITIAL.
      ls-funcao1 = ls-funcao2.
      CLEAR ls-funcao2.
    ENDIF.
    DATA(ls_e) = VALUE zaig_rg_emp( funcao1 = ls-funcao1 funcao2 = ls-funcao2 cond_agente = to_upper( condense( ls-agente ) )
                                    cond_sistema = to_upper( condense( ls-sistema ) ) cond_hora_de = hora_de_texto( ls-hora_de )
                                    cond_hora_ate = hora_de_texto( ls-hora_ate ) cond_volume = ls-volume ).
    IF ls_e-funcao1 IS INITIAL.
      ls_r-mensagem = `Escolha o que a IA faz: uma função, ou duas para a combinação perigosa.`.
      rv = json( ls_r ).
      RETURN.
    ENDIF.
    ls_r-ok = abap_true.
    ls_r-frase = frase( is = ls_e iv_efeito = COND #( WHEN ls-efeito IS INITIAL THEN 'B' ELSE ls-efeito ) ).
    " Quantas chamadas dos ultimos 7 dias a regra teria pego (o volume nao entra: depende do momento)
    DATA(lv_d7) = CONV d( sy-datum - 6 ).
    DATA(lv_sist) = zcl_aig_politica=>sistema_atual( ).
    IF ls_e-cond_sistema IS NOT INITIAL AND zcl_aig_ferramentas=>na_lista( iv_nome = lv_sist iv_lista = ls_e-cond_sistema ) = abap_false.
      ls_r-mensagem = |Este sistema é { lv_sist }: aqui a regra não pegaria nada.|.
      rv = json( ls_r ).
      RETURN.
    ENDIF.
    DATA(ls_f1) = zcl_aig_funcao=>uma( ls_e-funcao1 ).
    DATA(ls_f2) = COND zaig_funcao( WHEN ls_e-funcao2 IS NOT INITIAL THEN zcl_aig_funcao=>uma( ls_e-funcao2 ) ).
    SELECT agente_id, dia, hora, ferramenta, alvo, categoria, linhas FROM zaig_chamada
      WHERE dia >= @lv_d7 AND metodo = 'tools/call' INTO CORRESPONDING FIELDS OF TABLE @lt_ch.
    LOOP AT lt_ch ASSIGNING FIELD-SYMBOL(<c>).
      IF ls_e-cond_agente IS NOT INITIAL AND <c>-agente_id <> ls_e-cond_agente.
        CONTINUE.
      ENDIF.
      IF <c>-categoria IS INITIAL AND <c>-alvo NA '*%' AND <c>-alvo IS NOT INITIAL.
        <c>-categoria = zcl_aig_categoria=>de( <c>-alvo )-categoria.
      ENDIF.
      <c>-f1 = zcl_aig_funcao=>cobre( is_funcao = ls_f1 iv_ferramenta = <c>-ferramenta iv_categoria = <c>-categoria
                                      iv_linhas = <c>-linhas iv_sistema = lv_sist ).
      IF ls_f2 IS NOT INITIAL.
        <c>-f2 = zcl_aig_funcao=>cobre( is_funcao = ls_f2 iv_ferramenta = <c>-ferramenta iv_categoria = <c>-categoria
                                        iv_linhas = <c>-linhas iv_sistema = lv_sist ).
      ENDIF.
      READ TABLE lt_da ASSIGNING FIELD-SYMBOL(<d>) WITH KEY agente_id = <c>-agente_id dia = <c>-dia.
      IF sy-subrc <> 0.
        APPEND VALUE #( agente_id = <c>-agente_id dia = <c>-dia ) TO lt_da ASSIGNING <d>.
      ENDIF.
      <d>-f1 = xsdbool( <d>-f1 = abap_true OR <c>-f1 = abap_true ).
      <d>-f2 = xsdbool( <d>-f2 = abap_true OR <c>-f2 = abap_true ).
    ENDLOOP.
    DATA lt_ag TYPE SORTED TABLE OF zaig_chamada-agente_id WITH UNIQUE KEY table_line.
    LOOP AT lt_ch INTO DATA(ls_c).
      IF ls_e-cond_agente IS NOT INITIAL AND ls_c-agente_id <> ls_e-cond_agente.
        CONTINUE.
      ENDIF.
      IF ls_f2 IS INITIAL.
        CHECK ls_c-f1 = abap_true.
      ELSE.
        " A combinacao: a chamada faz uma das duas, e a IA fez as duas no mesmo dia
        CHECK ls_c-f1 = abap_true OR ls_c-f2 = abap_true.
        READ TABLE lt_da INTO DATA(ls_d) WITH KEY agente_id = ls_c-agente_id dia = ls_c-dia.
        CHECK ls_d-f1 = abap_true AND ls_d-f2 = abap_true.
      ENDIF.
      IF ls_e-cond_hora_de IS NOT INITIAL OR ls_e-cond_hora_ate IS NOT INITIAL.
        DATA(lv_dentro) = COND abap_bool(
          WHEN ls_e-cond_hora_de <= ls_e-cond_hora_ate THEN xsdbool( ls_c-hora >= ls_e-cond_hora_de AND ls_c-hora <= ls_e-cond_hora_ate )
          ELSE xsdbool( ls_c-hora >= ls_e-cond_hora_de OR ls_c-hora <= ls_e-cond_hora_ate ) ).
        IF lv_dentro = abap_false.
          CONTINUE.
        ENDIF.
      ENDIF.
      ls_r-pegaria = ls_r-pegaria + 1.
      INSERT ls_c-agente_id INTO TABLE lt_ag.
      IF lines( ls_r-exemplos ) < 5.
        APPEND |{ ls_c-agente_id } às { ls_c-hora(2) }h{ ls_c-hora+2(2) } ({ zcl_aig_categoria=>frase_cat( ls_c-categoria ) })| TO ls_r-exemplos.
      ENDIF.
    ENDLOOP.
    ls_r-agentes = lines( lt_ag ).
    rv = json( ls_r ).
  ENDMETHOD.

  METHOD criar.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF condense( ls-titulo ) = ``.
      rv = falha( `Dê um nome à regra: é ele que aparece no Painel quando ela pegar alguém.` ).
      RETURN.
    ENDIF.
    IF ls-funcao1 IS INITIAL AND ls-funcao2 IS NOT INITIAL.
      ls-funcao1 = ls-funcao2.
      CLEAR ls-funcao2.
    ENDIF.
    IF ls-funcao1 IS INITIAL.
      rv = falha( `Escolha o que a IA faz: uma função, ou duas para a combinação perigosa.` ).
      RETURN.
    ENDIF.
    LOOP AT VALUE string_table( ( ls-funcao1 ) ( ls-funcao2 ) ) INTO DATA(lv_f) WHERE table_line IS NOT INITIAL.
      IF zcl_aig_funcao=>uma( lv_f ) IS INITIAL.
        rv = falha( |A função { lv_f } não existe.| ).
        RETURN.
      ENDIF.
    ENDLOOP.
    IF ls-funcao2 = ls-funcao1.
      CLEAR ls-funcao2.
    ENDIF.
    DATA(ls_e) = VALUE zaig_rg_emp( titulo = ls-titulo porque = ls-porque funcao1 = ls-funcao1 funcao2 = ls-funcao2
                                    cond_agente = to_upper( condense( ls-agente ) )
                                    cond_sistema = to_upper( condense( ls-sistema ) ) cond_hora_de = hora_de_texto( ls-hora_de )
                                    cond_hora_ate = hora_de_texto( ls-hora_ate ) cond_volume = ls-volume criado_por = sy-uname ).
    DATA(lv_ef) = COND string( WHEN ls-efeito = 'A' THEN `A` ELSE `B` ).
    " O proximo ID livre: E01, E02...
    SELECT regra_id FROM zaig_rg_emp INTO TABLE @DATA(lt_ids).
    DATA lv_n TYPE i.
    LOOP AT lt_ids INTO DATA(lv_id).
      DATA(lv_num) = CONV i( substring( val = CONV string( lv_id-regra_id ) off = 1 ) ).
      IF lv_num > lv_n.
        lv_n = lv_num.
      ENDIF.
    ENDLOOP.
    lv_n = lv_n + 1.
    ls_e-regra_id = |E{ lv_n WIDTH = 2 ALIGN = RIGHT PAD = '0' }|.
    GET TIME STAMP FIELD ls_e-criado_em.
    INSERT zaig_rg_emp FROM @ls_e.
    log( iv_regra = ls_e-regra_id iv_acao = `CRIOU` iv_texto = |{ ls_e-regra_id } criada: { ls-titulo }. { frase( is = ls_e iv_efeito = lv_ef ) }| ).
    gravar_estado( iv_regra = ls_e-regra_id iv_ligada = abap_true iv_efeito = lv_ef iv_mudar = `LE`
                   iv_texto = |{ ls_e-regra_id } ligada ao nascer| ).
    rv = `{"ok":true,"regra":"` && ls_e-regra_id && `","mensagem":` && json( |Regra { ls_e-regra_id } criada e ligada: { frase( is = ls_e iv_efeito = lv_ef ) } ({ sy-uname })| ) && `}`.
  ENDMETHOD.

  METHOD apagar.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF ls-regra NP 'E*'.
      rv = falha( `Só a regra criada pela empresa se apaga; a do catálogo se desliga.` ).
      RETURN.
    ENDIF.
    DELETE FROM zaig_rg_emp WHERE regra_id = @ls-regra.
    DELETE FROM zaig_rg_est WHERE regra_id = @ls-regra.
    DELETE FROM zaig_rg_exc WHERE regra_id = @ls-regra.
    log( iv_regra = ls-regra iv_acao = `APAGOU` iv_texto = |{ ls-regra } apagada| ).
    COMMIT WORK AND WAIT.
    rv = ok( |A regra { ls-regra } foi apagada ({ sy-uname }).| ).
  ENDMETHOD.
  METHOD funcoes.
    DATA lt_cats TYPE string_table.
    DATA lt_ferr TYPE string_table.
    DATA(lv_d7) = CONV d( sy-datum - 6 ).
    SELECT regra_id, funcao FROM zaig_regra WHERE funcao <> ' ' INTO TABLE @DATA(lt_rc).
    SELECT regra_id, funcao1, funcao2 FROM zaig_rg_emp INTO TABLE @DATA(lt_re).
    SELECT perfil_id, funcao_id FROM zaig_perf_fun INTO TABLE @DATA(lt_pf).
    SELECT ferramenta, titulo FROM zaig_ferram INTO TABLE @DATA(lt_fe).
    SELECT categoria, ferramenta, COUNT(*) AS n FROM zaig_chamada
      WHERE dia >= @lv_d7 AND metodo = 'tools/call' AND categoria <> ' '
      GROUP BY categoria, ferramenta INTO TABLE @DATA(lt_uso).
    DATA(lv_sist) = zcl_aig_politica=>sistema_atual( ).
    LOOP AT zcl_aig_funcao=>todas( ) INTO DATA(ls_f).
      DATA(ls_o) = VALUE ty_funcao( id = ls_f-funcao_id titulo = ls_f-titulo descricao = ls_f-descricao tipo = ls_f-tipo
                                    icone = ls_f-icone fabrica = ls_f-fabrica ).
      CASE ls_f-tipo.
        WHEN zcl_aig_funcao=>c_volume.
          APPEND |Mais de { ls_f-teto } linhas numa chamada| TO ls_o-categorias.
          ls_o-ferramentas = `qualquer ferramenta`.
        WHEN zcl_aig_funcao=>c_producao.
          APPEND |O sistema { condense( CONV string( ls_f-sistemas ) ) }| TO ls_o-categorias.
          ls_o-ferramentas = `qualquer ferramenta`.
        WHEN OTHERS.
          IF condense( ls_f-categorias ) = `*`.
            APPEND `Qualquer categoria` TO ls_o-categorias.
          ELSE.
            SPLIT condense( CONV string( ls_f-categorias ) ) AT `,` INTO TABLE lt_cats.
            LOOP AT lt_cats INTO DATA(lv_c).
              APPEND zcl_aig_categoria=>titulo( condense( lv_c ) ) TO ls_o-categorias.
            ENDLOOP.
          ENDIF.
          SPLIT to_lower( CONV string( ls_f-ferramentas ) ) AT `,` INTO TABLE lt_ferr.
          LOOP AT lt_ferr INTO DATA(lv_fr).
            DATA(lv_tit) = CONV string( VALUE #( lt_fe[ ferramenta = condense( lv_fr ) ]-titulo OPTIONAL ) ).
            ls_o-ferramentas = ls_o-ferramentas && COND string( WHEN ls_o-ferramentas IS NOT INITIAL THEN `, ` )
                            && COND string( WHEN lv_tit IS NOT INITIAL THEN lv_tit ELSE condense( lv_fr ) ).
          ENDLOOP.
      ENDCASE.
      LOOP AT lt_rc INTO DATA(ls_rc) WHERE funcao = ls_f-funcao_id.
        APPEND CONV string( ls_rc-regra_id ) TO ls_o-regras.
      ENDLOOP.
      LOOP AT lt_re INTO DATA(ls_re) WHERE funcao1 = ls_f-funcao_id OR funcao2 = ls_f-funcao_id.
        APPEND CONV string( ls_re-regra_id ) TO ls_o-regras.
      ENDLOOP.
      LOOP AT lt_pf INTO DATA(ls_pf) WHERE funcao_id = ls_f-funcao_id.
        APPEND CONV string( ls_pf-perfil_id ) TO ls_o-acessos.
      ENDLOOP.
      LOOP AT lt_uso INTO DATA(ls_u).
        IF zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = ls_u-ferramenta iv_categoria = ls_u-categoria
                                  iv_sistema = lv_sist ) = abap_true AND ls_f-tipo = zcl_aig_funcao=>c_categoria.
          ls_o-chamadas7 = ls_o-chamadas7 + ls_u-n.
        ENDIF.
      ENDLOOP.
      APPEND ls_o TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD categorias.
    TYPES: BEGIN OF ty_crit_o,
             criterio   TYPE string,
             nome       TYPE string,
             valor      TYPE string,
             porque     TYPE string,
             prioridade TYPE i,
             fabrica    TYPE abap_bool,
           END OF ty_crit_o,
           BEGIN OF ty_exc_o,
             objeto     TYPE string,
             motivo     TYPE string,
             criado_por TYPE string,
             quando     TYPE string,
           END OF ty_exc_o,
           BEGIN OF ty_cat_o,
             id         TYPE string,
             titulo     TYPE string,
             descricao  TYPE string,
             icone      TYPE string,
             sensivel   TYPE abap_bool,
             criterios  TYPE STANDARD TABLE OF ty_crit_o WITH EMPTY KEY,
             excecoes   TYPE STANDARD TABLE OF ty_exc_o WITH EMPTY KEY,
             funcoes    TYPE string_table,
             regras     TYPE string_table,
             chamadas7  TYPE i,
             barradas7  TYPE i,
             vistos     TYPE string_table,
           END OF ty_cat_o,
           BEGIN OF ty_r,
             ok         TYPE abap_bool,
             criterios  TYPE i,
             excecoes   TYPE i,
             guardados  TYPE i,
             categorias TYPE STANDARD TABLE OF ty_cat_o WITH EMPTY KEY,
           END OF ty_r.
    DATA ls TYPE ty_r.
    ls-ok = abap_true.
    DATA(lv_d7) = CONV d( sy-datum - 6 ).
    DATA(lt_crit) = zcl_aig_categoria=>criterios( ).
    IF lt_crit IS INITIAL.
      lt_crit = zcl_aig_categoria=>fabrica_criterios( ).
    ENDIF.
    SORT lt_crit BY prioridade DESCENDING criterio valor.
    SELECT * FROM zaig_cat_exc ORDER BY objeto INTO TABLE @DATA(lt_exc).
    SELECT COUNT(*) FROM zaig_cat_cache INTO @ls-guardados.
    SELECT categoria, alvo, resultado FROM zaig_chamada
      WHERE dia >= @lv_d7 AND metodo = 'tools/call' AND categoria <> ' ' INTO TABLE @DATA(lt_ch).
    SELECT regra_id, funcao FROM zaig_regra WHERE funcao <> ' ' INTO TABLE @DATA(lt_rc).
    DATA(lt_fun) = zcl_aig_funcao=>todas( ).
    ls-criterios = lines( lt_crit ).
    ls-excecoes  = lines( lt_exc ).
    LOOP AT zcl_aig_categoria=>categorias( ) INTO DATA(ls_c).
      DATA(ls_o) = VALUE ty_cat_o( id = ls_c-categoria_id titulo = ls_c-titulo descricao = ls_c-descricao
                                   icone = ls_c-icone sensivel = ls_c-sensivel ).
      LOOP AT lt_crit INTO DATA(ls_k) WHERE categoria = ls_c-categoria_id.
        APPEND VALUE #( criterio = ls_k-criterio nome = zcl_aig_categoria=>nome_criterio( ls_k-criterio )
                        valor = ls_k-valor porque = ls_k-porque prioridade = ls_k-prioridade fabrica = ls_k-fabrica ) TO ls_o-criterios.
      ENDLOOP.
      LOOP AT lt_exc INTO DATA(ls_x) WHERE categoria = ls_c-categoria_id.
        APPEND VALUE #( objeto = ls_x-objeto motivo = ls_x-motivo criado_por = ls_x-criado_por
                        quando = quando( ls_x-criado_em ) ) TO ls_o-excecoes.
      ENDLOOP.
      LOOP AT lt_fun INTO DATA(ls_f) WHERE tipo = zcl_aig_funcao=>c_categoria.
        IF zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = `sap_ler_tabela` iv_categoria = ls_c-categoria_id ) = abap_true
           OR zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = `sap_ler_fonte` iv_categoria = ls_c-categoria_id ) = abap_true.
          IF condense( ls_f-categorias ) <> `*`.
            APPEND CONV string( ls_f-titulo ) TO ls_o-funcoes.
            LOOP AT lt_rc INTO DATA(ls_rc) WHERE funcao = ls_f-funcao_id.
              APPEND CONV string( ls_rc-regra_id ) TO ls_o-regras.
            ENDLOOP.
          ENDIF.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_ch INTO DATA(ls_ch) WHERE categoria = ls_c-categoria_id.
        ls_o-chamadas7 = ls_o-chamadas7 + 1.
        IF ls_ch-resultado = 'B'.
          ls_o-barradas7 = ls_o-barradas7 + 1.
        ENDIF.
        IF lines( ls_o-vistos ) < 6 AND NOT line_exists( ls_o-vistos[ table_line = CONV string( ls_ch-alvo ) ] ).
          APPEND CONV string( ls_ch-alvo ) TO ls_o-vistos.
        ENDIF.
      ENDLOOP.
      APPEND ls_o TO ls-categorias.
    ENDLOOP.
    rv = json( ls ).
  ENDMETHOD.

  METHOD classificar.
    TYPES: BEGIN OF ty_ev_o,
             criterio   TYPE string,
             nome       TYPE string,
             texto      TYPE string,
             categoria  TYPE string,
             titulo     TYPE string,
             prioridade TYPE i,
             venceu     TYPE abap_bool,
           END OF ty_ev_o,
           BEGIN OF ty_r,
             ok          TYPE abap_bool,
             objeto      TYPE string,
             tipo        TYPE string,
             pacote      TYPE string,
             componente  TYPE string,
             categoria   TYPE string,
             titulo      TYPE string,
             icone       TYPE string,
             frase       TYPE string,
             criterio    TYPE string,
             ingenua     TYPE string,
             excecao     TYPE string,
             evidencias  TYPE STANDARD TABLE OF ty_ev_o WITH EMPTY KEY,
             funcoes     TYPE string_table,
             regras      TYPE string_table,
             acessos     TYPE string_table,
             mensagem    TYPE string,
           END OF ty_r.
    DATA ls TYPE ty_r.
    DATA(lv) = to_upper( condense( CONV string( iv_objeto ) ) ).
    IF strlen( lv ) < 2.
      ls-mensagem = `Diga o nome do objeto que a IA pediria.`.
      rv = json( ls ).
      RETURN.
    ENDIF.
    DATA(ls_c) = zcl_aig_categoria=>classificar( lv ).
    ls-ok        = abap_true.
    ls-objeto    = ls_c-objeto.
    ls-tipo      = SWITCH #( ls_c-tipo WHEN `TABELA` THEN `Tabela` WHEN `VIEW` THEN `View` WHEN `ESTRUTURA` THEN `Estrutura`
                                       WHEN `CDS` THEN `CDS` WHEN `CODIGO` THEN `Código` WHEN `PADRAO` THEN `Padrão de nome`
                                       ELSE `Não existe neste SAP` ).
    ls-pacote     = ls_c-pacote.
    ls-componente = ls_c-componente.
    ls-categoria = ls_c-categoria.
    ls-titulo    = ls_c-titulo.
    ls-frase     = ls_c-frase.
    ls-criterio  = zcl_aig_categoria=>nome_criterio( ls_c-criterio ).
    ls-ingenua   = zcl_aig_categoria=>titulo( ls_c-ingenua ).
    SELECT SINGLE icone FROM zaig_categ WHERE categoria_id = @ls_c-categoria INTO @DATA(lv_ico).
    ls-icone = lv_ico.
    SELECT SINGLE motivo FROM zaig_cat_exc WHERE objeto = @lv INTO @DATA(lv_mot).
    ls-excecao = lv_mot.
    DATA(lt_ev) = ls_c-evidencias.
    SORT lt_ev BY prioridade DESCENDING.
    LOOP AT lt_ev INTO DATA(ls_e).
      APPEND VALUE #( criterio = ls_e-criterio nome = zcl_aig_categoria=>nome_criterio( ls_e-criterio ) texto = ls_e-texto
                      categoria = ls_e-categoria titulo = zcl_aig_categoria=>titulo( ls_e-categoria )
                      prioridade = ls_e-prioridade
                      venceu = xsdbool( ls_e-criterio = ls_c-criterio AND ls_e-categoria = ls_c-categoria AND ls_e-texto = ls_c-texto ) )
             TO ls-evidencias.
    ENDLOOP.
    " Quem libera esta categoria, que regras pegam e que acessos tem a funcao
    SELECT regra_id, funcao FROM zaig_regra WHERE funcao <> ' ' INTO TABLE @DATA(lt_rc).
    SELECT regra_id, ligada FROM zaig_rg_est INTO TABLE @DATA(lt_est).
    SELECT perfil_id, funcao_id FROM zaig_perf_fun INTO TABLE @DATA(lt_pf).
    LOOP AT zcl_aig_funcao=>todas( ) INTO DATA(ls_f) WHERE tipo = zcl_aig_funcao=>c_categoria.
      CHECK condense( ls_f-categorias ) <> `*`.
      CHECK zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = `sap_ler_tabela` iv_categoria = ls_c-categoria ) = abap_true
         OR zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = `sap_ler_fonte` iv_categoria = ls_c-categoria ) = abap_true.
      APPEND CONV string( ls_f-titulo ) TO ls-funcoes.
      LOOP AT lt_rc INTO DATA(ls_rc) WHERE funcao = ls_f-funcao_id.
        IF VALUE #( lt_est[ regra_id = ls_rc-regra_id ]-ligada OPTIONAL ) = abap_true.
          APPEND |{ ls_rc-regra_id } (ligada)| TO ls-regras.
        ELSE.
          APPEND |{ ls_rc-regra_id } (desligada)| TO ls-regras.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_pf INTO DATA(ls_pf) WHERE funcao_id = ls_f-funcao_id.
        IF NOT line_exists( ls-acessos[ table_line = CONV string( ls_pf-perfil_id ) ] ).
          APPEND CONV string( ls_pf-perfil_id ) TO ls-acessos.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    rv = json( ls ).
  ENDMETHOD.

  METHOD excecao_categoria.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF ls-objeto IS INITIAL OR strlen( ls-objeto ) > 40.
      rv = falha( `Diga o objeto da exceção.` ).
      RETURN.
    ENDIF.
    IF ls-remover = abap_true.
      DELETE FROM zaig_cat_exc WHERE objeto = @ls-objeto.
      zcl_aig_categoria=>limpar_cache( ).
      log( iv_acao = `CATEGORIA` iv_texto = |A exceção de categoria de { ls-objeto } saiu: volta a valer o critério do SAP| ).
      COMMIT WORK AND WAIT.
      rv = ok( |{ ls-objeto } volta à categoria que o SAP diz: { zcl_aig_categoria=>classificar( ls-objeto )-frase } ({ sy-uname }).| ).
      RETURN.
    ENDIF.
    DATA(lt_cats_ok) = zcl_aig_categoria=>categorias( ).
    IF NOT line_exists( lt_cats_ok[ categoria_id = ls-categoria ] ).
      rv = falha( |A categoria { ls-categoria } não existe.| ).
      RETURN.
    ENDIF.
    IF condense( ls-motivo ) = ``.
      rv = falha( `A exceção precisa do motivo: é ele que a auditoria vai ler.` ).
      RETURN.
    ENDIF.
    DATA(ls_antes) = zcl_aig_categoria=>classificar( ls-objeto ).
    IF ls_antes-tipo = `DESCONHECIDO` OR ls_antes-tipo = `PADRAO`.
      rv = falha( |{ ls-objeto } não existe neste SAP.| ).
      RETURN.
    ENDIF.
    DATA(ls_x) = VALUE zaig_cat_exc( objeto = ls-objeto categoria = ls-categoria motivo = ls-motivo criado_por = sy-uname ).
    GET TIME STAMP FIELD ls_x-criado_em.
    MODIFY zaig_cat_exc FROM @ls_x.
    zcl_aig_categoria=>limpar_cache( ).
    log( iv_acao = `CATEGORIA` iv_texto = |{ ls-objeto } passa a ser { zcl_aig_categoria=>frase_cat( ls-categoria ) } | &&
                                          |(o SAP dizia { zcl_aig_categoria=>frase_cat( ls_antes-categoria ) }). { ls-motivo }| ).
    COMMIT WORK AND WAIT.
    rv = ok( |{ ls-objeto } passa a ser { zcl_aig_categoria=>frase_cat( ls-categoria ) } para todas as regras e acessos ({ sy-uname }).| ).
  ENDMETHOD.

  METHOD funcao.
    DATA(ls) = ler_pedido( iv_corpo ).
    IF ls-remover = abap_true.
      DATA(ls_f) = zcl_aig_funcao=>uma( ls-funcao ).
      IF ls_f IS INITIAL OR ls_f-fabrica = abap_true.
        rv = falha( `Só a função criada pela empresa se apaga.` ).
        RETURN.
      ENDIF.
      SELECT COUNT(*) FROM zaig_rg_emp WHERE funcao1 = @ls-funcao OR funcao2 = @ls-funcao INTO @DATA(lv_regras).
      SELECT COUNT(*) FROM zaig_perf_fun WHERE funcao_id = @ls-funcao INTO @DATA(lv_acessos).
      IF lv_regras > 0 OR lv_acessos > 0.
        rv = falha( |A função { ls_f-titulo } está em { lv_regras } regra(s) e { lv_acessos } acesso(s): tire-a de lá antes.| ).
        RETURN.
      ENDIF.
      DELETE FROM zaig_funcao WHERE funcao_id = @ls-funcao.
      log( iv_acao = `FUNCAO` iv_texto = |A função { ls_f-titulo } foi apagada| ).
      COMMIT WORK AND WAIT.
      rv = ok( |A função { ls_f-titulo } foi apagada ({ sy-uname }).| ).
      RETURN.
    ENDIF.
    IF condense( ls-titulo ) = ``.
      rv = falha( `Dê um nome à função: é o que a IA faz, em linguagem de negócio (ex.: Ler pedido e preço).` ).
      RETURN.
    ENDIF.
    IF ls-categorias IS INITIAL OR ls-ferramentas IS INITIAL.
      rv = falha( `Escolha ao menos uma categoria de dado e uma ferramenta.` ).
      RETURN.
    ENDIF.
    DATA(lt_cat) = zcl_aig_categoria=>categorias( ).
    DATA(lv_cats) = ``.
    LOOP AT ls-categorias INTO DATA(lv_c).
      lv_c = to_upper( condense( lv_c ) ).
      IF NOT line_exists( lt_cat[ categoria_id = lv_c ] ).
        rv = falha( |A categoria { lv_c } não existe.| ).
        RETURN.
      ENDIF.
      lv_cats = lv_cats && COND string( WHEN lv_cats IS NOT INITIAL THEN `,` ) && lv_c.
    ENDLOOP.
    DATA(lv_ferrs) = ``.
    LOOP AT ls-ferramentas INTO DATA(lv_fr).
      lv_fr = to_lower( condense( lv_fr ) ).
      SELECT SINGLE @abap_true FROM zaig_ferram WHERE ferramenta = @lv_fr INTO @DATA(lv_existe).
      IF lv_existe = abap_false.
        rv = falha( |A ferramenta { lv_fr } não existe.| ).
        RETURN.
      ENDIF.
      CLEAR lv_existe.
      lv_ferrs = lv_ferrs && COND string( WHEN lv_ferrs IS NOT INITIAL THEN `,` ) && lv_fr.
    ENDLOOP.
    " O proximo ID da empresa: Z01, Z02... (27/11/2026, aprovacao 2.9: a faixa Z do cliente, reservada na TRESC; a
    " ZAIG_FUNCAO e mista, classe E, e as de fabrica nao comecam com Z)
    SELECT funcao_id FROM zaig_funcao WHERE fabrica = ' ' INTO TABLE @DATA(lt_ids).
    DATA lv_n TYPE i.
    LOOP AT lt_ids INTO DATA(ls_id).
      IF ls_id-funcao_id CP 'Z*'.
        DATA(lv_num) = CONV i( substring( val = CONV string( ls_id-funcao_id ) off = 1 ) ).
        lv_n = nmax( val1 = lv_n val2 = lv_num ).
      ENDIF.
    ENDLOOP.
    DATA(ls_novo) = VALUE zaig_funcao( funcao_id = |Z{ lv_n + 1 WIDTH = 2 ALIGN = RIGHT PAD = '0' }| titulo = ls-titulo
                                       descricao = ls-descricao tipo = zcl_aig_funcao=>c_categoria categorias = lv_cats
                                       ferramentas = lv_ferrs ordem = 100 + lv_n icone = 'sap-icon://activity-individual'
                                       criado_por = sy-uname ).
    GET TIME STAMP FIELD ls_novo-criado_em.
    INSERT zaig_funcao FROM @ls_novo.
    log( iv_acao = `FUNCAO` iv_texto = |A função { ls_novo-funcao_id } { ls-titulo } foi criada: { lv_cats } com { lv_ferrs }| ).
    COMMIT WORK AND WAIT.
    rv = `{"ok":true,"funcao":"` && ls_novo-funcao_id && `","mensagem":` && json( |A função { ls-titulo } foi criada ({ sy-uname }).| ) && `}`.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_ia2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: o que a IA & Agentes V2 mostra a mais que a V1 (funcional/APROVACAO_DAS_QUATRO_TELAS.md
* 1.1, secao 3). A V1 nao usa esta classe. O servico /sap/bc/zaig/guardrails chama pelas rotas:
*   GET  /v2/ias              por IA: "pode contra fez" (as ferramentas que o acesso libera e as que ela usou em 7 dias,
*                             e as tabelas diferentes que leu), por onde entra (pela porta ou por fora), o caso e a
*                             pendencia abertos e o aviso do usuario (de pessoa ou compartilhado)
*   POST /v2/pedir-usuarios   "Pedir os usuarios tecnicos" em lote: uma Pendencia por IA com usuario de pessoa ou
*                             compartilhado, com o dono e o passo manual (resposta 4 do paragrafo 7; a decisao das
*                             9 recomendacoes: o pedido ao Basis e manual). A IA que ja tem a pendencia aberta nao ganha outra.
* A ZCL_AIG_GR_API (a V1) esta reservada no Speed Up; por isso a logica nova mora aqui.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    " A origem da pendencia do usuario tecnico: o campo tem 1 letra (era `USUARIO_TECNICO`, que gravava so o U e
    " nunca batia na conferencia "ja tem a pendencia": cada clique criava outra; corrigido em 27/11/2026)
    CONSTANTS c_origem TYPE c LENGTH 1 VALUE 'U'.
    TYPES: BEGIN OF ty_pedido,
             titulo TYPE string,
             dono   TYPE string,
             passo  TYPE string,
           END OF ty_pedido.
    CLASS-METHODS ias RETURNING VALUE(rv) TYPE string.
    "! P8: pede o usuario tecnico de cada IA que usa usuario de pessoa ou compartilhado, pela acao pedirUsuario
    "! da Pendencia (EML): uma pendencia aberta por IA, sem duplicar
    CLASS-METHODS pedir_usuarios RETURNING VALUE(rv) TYPE string.
    "! O titulo, o dono e o passo do pedido de uma IA (a acao pedirUsuario da Pendencia le daqui)
    CLASS-METHODS pedido IMPORTING iv_agente TYPE clike RETURNING VALUE(rs) TYPE ty_pedido.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_ia,
             agente_id       TYPE string,
             nome            TYPE string,
             dono            TYPE string,
             usuario         TYPE string,
             perfil_id       TYPE string,
             usuario_pessoa  TYPE abap_bool,
             compartilhado   TYPE i,
             ferr_pode       TYPE i,
             ferr_usou       TYPE i,
             ferr_lista      TYPE string,
             ferr_usadas     TYPE string,
             tabelas_usou    TYPE i,
             chamadas7       TYPE i,
             barradas7       TYPE i,
             por_fora7       TYPE i,
             entra           TYPE string,
             caso_aberto     TYPE abap_bool,
             caso_gravidade  TYPE string,
             caso_pontos     TYPE i,
             pend_abertas    TYPE i,
             pend_usuario    TYPE abap_bool,
           END OF ty_ia,
           ty_t_ia TYPE STANDARD TABLE OF ty_ia WITH EMPTY KEY.
    CLASS-METHODS calcular RETURNING VALUE(rt) TYPE ty_t_ia.
    CLASS-METHODS json IMPORTING ia TYPE any RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_ia2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( ias( ) ).
  ENDMETHOD.

  METHOD calcular.
    DATA(lv_de) = CONV d( sy-datum - 6 ).
    SELECT agente_id, nome, dono, usuario, perfil_id FROM zaig_agente INTO TABLE @DATA(lt_ag).
    IF lt_ag IS INITIAL.
      RETURN.
    ENDIF.
    SELECT perfil_id, ferramenta FROM zaig_permis INTO TABLE @DATA(lt_pm).
    " P3 (27/11/2026): a conta no banco. Antes, as chamadas de 7 dias vinham linha a linha e eram percorridas
    " de novo para cada IA; agora vem a soma por IA e so as ferramentas e tabelas distintas
    SELECT agente_id, COUNT(*) AS n, SUM( CASE resultado WHEN 'B' THEN 1 ELSE 0 END ) AS b
      FROM zaig_chamada
      WHERE dia >= @lv_de AND ( metodo = 'tools/call' OR resultado = 'B' ) AND agente_id <> ''
      GROUP BY agente_id INTO TABLE @DATA(lt_cont).
    SELECT DISTINCT agente_id, ferramenta FROM zaig_chamada
      WHERE dia >= @lv_de AND metodo = 'tools/call' AND resultado <> 'B' AND agente_id <> '' AND ferramenta <> ''
      INTO TABLE @DATA(lt_fe).
    SELECT DISTINCT agente_id, alvo FROM zaig_chamada
      WHERE dia >= @lv_de AND metodo = 'tools/call' AND resultado <> 'B' AND agente_id <> '' AND alvo <> ''
      INTO TABLE @DATA(lt_tb).
    SELECT agente_id, SUM( qtd ) AS n FROM zaig_fora WHERE dia >= @lv_de AND simulacao = ''
      GROUP BY agente_id INTO TABLE @DATA(lt_fo).
    SELECT bname, ustyp FROM usr02 FOR ALL ENTRIES IN @lt_ag WHERE bname = @lt_ag-usuario INTO TABLE @DATA(lt_usr).
    " P4: "casos abertos" do lugar unico (ZI_AIG_V2_CASO_ABERTO)
    SELECT AgenteId AS agente_id, Gravidade AS gravidade, Pontos AS pontos FROM zi_aig_v2_caso_aberto INTO TABLE @DATA(lt_cs).
    SELECT origem, origem_ref FROM zaig_pend WHERE estado <> @zcl_aig_objetos=>c_pend_fechada INTO TABLE @DATA(lt_pd).

    LOOP AT lt_ag INTO DATA(ls_a).
      DATA(ls) = VALUE ty_ia( agente_id = condense( ls_a-agente_id ) nome = condense( ls_a-nome ) dono = condense( ls_a-dono )
                              usuario = condense( ls_a-usuario ) perfil_id = condense( ls_a-perfil_id ) ).
      " O usuario: de pessoa (dialogo) e/ou compartilhado com outra IA (a regra P02)
      ls-usuario_pessoa = xsdbool( VALUE #( lt_usr[ bname = ls_a-usuario ]-ustyp OPTIONAL ) = 'A' ).
      LOOP AT lt_ag TRANSPORTING NO FIELDS WHERE usuario = ls_a-usuario.
        ls-compartilhado = ls-compartilhado + 1.
      ENDLOOP.
      " Pode: as ferramentas que o acesso libera
      DATA lt_pode TYPE string_table.
      CLEAR lt_pode.
      LOOP AT lt_pm INTO DATA(ls_pm) WHERE perfil_id = ls_a-perfil_id.
        APPEND condense( ls_pm-ferramenta ) TO lt_pode.
      ENDLOOP.
      ls-ferr_pode  = lines( lt_pode ).
      ls-ferr_lista = concat_lines_of( table = lt_pode sep = `,` ).
      " Fez: as ferramentas que usou (permitidas) e as tabelas diferentes que leu em 7 dias
      DATA lt_usou TYPE string_table.
      CLEAR lt_usou.
      DATA(ls_cont) = VALUE #( lt_cont[ agente_id = ls_a-agente_id ] OPTIONAL ).
      ls-chamadas7 = ls_cont-n.
      ls-barradas7 = ls_cont-b.
      LOOP AT lt_fe INTO DATA(ls_fe) WHERE agente_id = ls_a-agente_id.
        APPEND condense( CONV string( ls_fe-ferramenta ) ) TO lt_usou.
      ENDLOOP.
      ls-ferr_usou    = lines( lt_usou ).
      ls-ferr_usadas  = concat_lines_of( table = lt_usou sep = `,` ).
      CLEAR ls-tabelas_usou.
      LOOP AT lt_tb TRANSPORTING NO FIELDS WHERE agente_id = ls_a-agente_id.
        ls-tabelas_usou = ls-tabelas_usou + 1.
      ENDLOOP.
      ls-por_fora7 = VALUE #( lt_fo[ agente_id = ls_a-agente_id ]-n OPTIONAL ).
      ls-entra = COND #( WHEN ls-por_fora7 > 0 AND ls-chamadas7 > 0 THEN zcl_aig_txt=>t( iv_id = `IA_ENTRA_AMBOS` )
                         WHEN ls-por_fora7 > 0 THEN zcl_aig_txt=>t( iv_id = `IA_ENTRA_FORA` )
                         WHEN ls-chamadas7 > 0 THEN zcl_aig_txt=>t( iv_id = `IA_ENTRA_PORTA` )
                         ELSE zcl_aig_txt=>t( iv_id = `IA_ENTRA_SEM` ) ).
      LOOP AT lt_cs INTO DATA(ls_cs) WHERE agente_id = ls_a-agente_id.
        ls-caso_aberto = abap_true.
        IF ls_cs-pontos > ls-caso_pontos.
          ls-caso_pontos    = ls_cs-pontos.
          ls-caso_gravidade = condense( ls_cs-gravidade ).
        ENDIF.
      ENDLOOP.
      LOOP AT lt_pd INTO DATA(ls_pd) WHERE origem_ref = ls_a-agente_id.
        ls-pend_abertas = ls-pend_abertas + 1.
        IF ls_pd-origem = c_origem.
          ls-pend_usuario = abap_true.
        ENDIF.
      ENDLOOP.
      APPEND ls TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD ias.
    DATA(lt) = calcular( ).
    rv = |\{"ok":true,"hoje":"{ sy-datum }","ias":{ json( lt ) }\}|.
  ENDMETHOD.

  METHOD pedido.
    DATA(lv_ag) = to_upper( condense( CONV string( iv_agente ) ) ).
    LOOP AT calcular( ) INTO DATA(ls) WHERE agente_id = lv_ag.
      " O dono da pendencia: o dono da IA quando ele e um usuario SAP; senao quem pediu
      DATA(lv_dono) = CONV xubname( to_upper( ls-dono ) ).
      SELECT SINGLE @abap_true FROM usr02 WHERE bname = @lv_dono INTO @DATA(lv_existe).
      IF lv_existe <> abap_true.
        lv_dono = sy-uname.
      ENDIF.
      DATA(lv_porque) = COND string( WHEN ls-usuario_pessoa = abap_true AND ls-compartilhado > 1
                                       THEN |usa o usuário { ls-usuario }, de uma pessoa e de mais { ls-compartilhado - 1 } IA(s)|
                                     WHEN ls-usuario_pessoa = abap_true THEN |usa o usuário { ls-usuario }, de uma pessoa|
                                     ELSE |divide o usuário { ls-usuario } com mais { ls-compartilhado - 1 } IA(s)| ).
      rs = VALUE #( titulo = |Usuário técnico para a IA { ls-nome }| dono = lv_dono
                    passo = |A IA { lv_porque }. Peça ao Basis um usuário técnico (tipo sistema) só dela, com o mesmo acesso, e troque o usuário na ficha da IA.| ).
      RETURN.
    ENDLOOP.
  ENDMETHOD.

  METHOD pedir_usuarios.
    " Uma pendencia por IA com usuario de pessoa ou compartilhado, pela acao do objeto de negocio (a acao devolve a
    " pendencia aberta que ja existe, sem duplicar)
    DATA lv_n TYPE i.
    DATA lv_ja TYPE i.
    DATA lv_inicio TYPE timestampl.
    GET TIME STAMP FIELD lv_inicio.
    DATA lt_par TYPE TABLE FOR ACTION IMPORT zi_aig_pend~pedirUsuario.
    LOOP AT calcular( ) INTO DATA(ls) WHERE usuario_pessoa = abap_true OR compartilhado > 1.
      APPEND VALUE #( %cid = |C{ sy-tabix }| %param-Texto = ls-agente_id ) TO lt_par.
    ENDLOOP.
    IF lt_par IS NOT INITIAL.
      MODIFY ENTITIES OF zi_aig_pend ENTITY Pendencia EXECUTE pedirUsuario FROM lt_par
        RESULT DATA(lt_res) FAILED DATA(ls_fail) REPORTED DATA(ls_rep).
      COMMIT ENTITIES.
      LOOP AT lt_res INTO DATA(ls_r).
        IF ls_r-%param-CriadoEm >= lv_inicio.
          lv_n = lv_n + 1.
        ELSE.
          lv_ja = lv_ja + 1.
        ENDIF.
      ENDLOOP.
    ENDIF.
    rv = |\{"ok":true,"criadas":{ lv_n },"jaTinham":{ lv_ja },"falharam":{ lines( ls_fail-pendencia ) }\}|.
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.
ENDCLASS.

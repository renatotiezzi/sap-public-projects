CLASS zcl_aig_rx2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: o que o Raio-X V2 mostra a mais que a V1 (funcional/APROVACAO_DAS_QUATRO_TELAS.md 1.1, secao 4).
* So le; nao grava nada. A V1 nao usa esta classe. O servico /sap/bc/zaig/investigacao chama pelas rotas:
*   GET /v2/normal?tipo=&sujeito=   "o normal dela": a media por dia nos 14 dias antes da foto, e a media na foto
*                                   (a mesma janela de 14 dias do gatilho de uso anormal, ZCL_AIG_INV_ANOMALIA)
*   GET /v2/caminho?tipo=&sujeito=  o caminho pessoa -> IA -> o que pediu -> dado, os 3 mais importantes da foto
*   GET /v2/nivel                   o nivel de cada sujeito pelos pontos do Caso aberto (ZAIG_CASO, estado N ou A)
* "Chamadas" segue o dicionario unico (docs/TRES_APPS.md): tools/call mais o aperto de mao que a porta barrou.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS normal
      IMPORTING iv_tipo    TYPE csequence
                iv_sujeito TYPE csequence
      RETURNING VALUE(rv)  TYPE string.
    CLASS-METHODS caminho
      IMPORTING iv_tipo    TYPE csequence
                iv_sujeito TYPE csequence
      RETURNING VALUE(rv)  TYPE string.
    CLASS-METHODS nivel RETURNING VALUE(rv) TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS janela
      IMPORTING iv_tipo    TYPE string
                iv_sujeito TYPE string
      EXPORTING ev_de      TYPE d
                ev_ate     TYPE d.
    CLASS-METHODS json IMPORTING ia TYPE any RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_rx2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( nivel( ) ).
    " P7 (27/11/2026): sem sujeito fixo do laboratorio: a IA do maior caso aberto e quem roda a classe
    SELECT AgenteId FROM zi_aig_v2_caso_aberto WHERE AgenteId <> '' ORDER BY Pontos DESCENDING INTO TABLE @DATA(lt_ia) UP TO 1 ROWS.
    DATA(lv_ia) = CONV string( VALUE #( lt_ia[ 1 ]-agenteid OPTIONAL ) ).
    IF lv_ia IS NOT INITIAL.
      out->write( normal( iv_tipo = `AGENTE` iv_sujeito = lv_ia ) ).
      out->write( caminho( iv_tipo = `AGENTE` iv_sujeito = lv_ia ) ).
    ENDIF.
    out->write( normal( iv_tipo = `USUARIO` iv_sujeito = sy-uname ) ).
    out->write( caminho( iv_tipo = `USUARIO` iv_sujeito = sy-uname ) ).
  ENDMETHOD.

  METHOD janela.
    " A janela da foto (a mesma do /dias); sem foto, os ultimos 7 dias
    SELECT MIN( de ) AS de, MAX( ate ) AS ate FROM zaig_inv_trab
      WHERE sujeito_tipo = @iv_tipo AND sujeito = @iv_sujeito INTO @DATA(ls_f).
    ev_de  = COND d( WHEN ls_f-de IS INITIAL THEN sy-datum - 6 ELSE ls_f-de ).
    ev_ate = COND d( WHEN ls_f-ate IS INITIAL THEN sy-datum ELSE ls_f-ate ).
  ENDMETHOD.

  METHOD normal.
    TYPES: BEGIN OF ty_par,
             normal TYPE decfloat16,
             foto   TYPE decfloat16,
           END OF ty_par,
           BEGIN OF ty_out,
             ok       TYPE abap_bool,
             base_de  TYPE d,
             base_ate TYPE d,
             dias_base TYPE i,
             historico TYPE abap_bool,
             foto_de  TYPE d,
             foto_ate TYPE d,
             dias_foto TYPE i,
             chamadas TYPE ty_par,
             barradas TYPE ty_par,
             tabelas  TYPE ty_par,
             objetos  TYPE ty_par,
           END OF ty_out.
    DATA ls TYPE ty_out.
    DATA(lv_tipo) = to_upper( CONV string( iv_tipo ) ).
    DATA(lv_suj)  = to_upper( CONV string( iv_sujeito ) ).
    janela( EXPORTING iv_tipo = lv_tipo iv_sujeito = lv_suj IMPORTING ev_de = ls-foto_de ev_ate = ls-foto_ate ).
    ls-base_ate = ls-foto_de - 1.
    " P4 (27/11/2026): a janela do normal e a do gatilho de uso anormal, num lugar so
    ls-dias_base = zcl_aig_inv_anomalia=>c_dias_base.
    ls-base_de  = ls-foto_de - ls-dias_base.
    ls-dias_foto = ls-foto_ate - ls-foto_de + 1.

    " As chamadas, as barradas e as tabelas distintas por dia, nas duas janelas
    " P3 (27/11/2026): a conta no banco. Por dia: as chamadas e as barradas somadas, e as tabelas distintas
    DATA lv_agente TYPE zaig_chamada-agente_id.
    DATA lv_usuario TYPE zaig_chamada-usuario.
    IF lv_tipo = `AGENTE`.
      lv_agente = lv_suj.
    ELSE.
      lv_usuario = lv_suj.
    ENDIF.
    SELECT dia, COUNT(*) AS n, SUM( CASE resultado WHEN 'B' THEN 1 ELSE 0 END ) AS b FROM zaig_chamada
      WHERE ( ( @lv_agente <> '' AND agente_id = @lv_agente ) OR ( @lv_usuario <> '' AND usuario = @lv_usuario ) )
        AND dia BETWEEN @ls-base_de AND @ls-foto_ate AND ( metodo = 'tools/call' OR resultado = 'B' )
      GROUP BY dia INTO TABLE @DATA(lt_cd).
    SELECT DISTINCT dia, alvo FROM zaig_chamada
      WHERE ( ( @lv_agente <> '' AND agente_id = @lv_agente ) OR ( @lv_usuario <> '' AND usuario = @lv_usuario ) )
        AND dia BETWEEN @ls-base_de AND @ls-foto_ate AND ( metodo = 'tools/call' OR resultado = 'B' ) AND alvo <> ''
      INTO TABLE @DATA(lt_cdt).
    DATA: lv_ch_b TYPE i, lv_ch_f TYPE i, lv_ba_b TYPE i, lv_ba_f TYPE i, lv_tb_b TYPE i, lv_tb_f TYPE i.
    LOOP AT lt_cd INTO DATA(ls_cd).
      IF ls_cd-dia >= ls-foto_de.
        lv_ch_f = lv_ch_f + ls_cd-n.
        lv_ba_f = lv_ba_f + ls_cd-b.
      ELSE.
        lv_ch_b = lv_ch_b + ls_cd-n.
        lv_ba_b = lv_ba_b + ls_cd-b.
      ENDIF.
    ENDLOOP.
    LOOP AT lt_cdt INTO DATA(ls_cdt).
      IF ls_cdt-dia >= ls-foto_de.
        lv_tb_f = lv_tb_f + 1.
      ELSE.
        lv_tb_b = lv_tb_b + 1.
      ENDIF.
    ENDLOOP.

    " Os objetos: so a pessoa (o usuario compartilhado nao empresta os objetos a IA, regra de 25/11)
    DATA: lv_ob_b TYPE i, lv_ob_f TYPE i.
    IF lv_tipo = `USUARIO`.
      DATA(lv_user) = CONV tr_as4user( lv_suj ).
      SELECT h~as4date, o~pgmid, o~object, o~obj_name FROM e070 AS h INNER JOIN e071 AS o ON o~trkorr = h~trkorr
        WHERE h~as4user = @lv_user AND h~as4date BETWEEN @ls-base_de AND @ls-foto_ate
        INTO TABLE @DATA(lt_o).
      SORT lt_o BY as4date object obj_name.
      DELETE ADJACENT DUPLICATES FROM lt_o COMPARING as4date object obj_name.
      LOOP AT lt_o INTO DATA(ls_o).
        IF ls_o-as4date >= ls-foto_de.
          lv_ob_f = lv_ob_f + 1.
        ELSE.
          lv_ob_b = lv_ob_b + 1.
        ENDIF.
      ENDLOOP.
    ENDIF.

    DATA(lv_nb) = CONV decfloat16( ls-dias_base ).
    DATA(lv_nf) = CONV decfloat16( COND i( WHEN ls-dias_foto > 0 THEN ls-dias_foto ELSE 1 ) ).
    ls-chamadas = VALUE #( normal = round( val = lv_ch_b / lv_nb dec = 1 ) foto = round( val = lv_ch_f / lv_nf dec = 1 ) ).
    ls-barradas = VALUE #( normal = round( val = lv_ba_b / lv_nb dec = 1 ) foto = round( val = lv_ba_f / lv_nf dec = 1 ) ).
    ls-tabelas  = VALUE #( normal = round( val = lv_tb_b / lv_nb dec = 1 ) foto = round( val = lv_tb_f / lv_nf dec = 1 ) ).
    ls-objetos  = VALUE #( normal = round( val = lv_ob_b / lv_nb dec = 1 ) foto = round( val = lv_ob_f / lv_nf dec = 1 ) ).
    " Sem nenhuma chamada nem objeto nos 14 dias antes, nao ha normal para comparar (o produto e novo neste SAP)
    ls-historico = xsdbool( lv_ch_b > 0 OR lv_ob_b > 0 ).
    ls-ok = abap_true.
    rv = json( ls ).
  ENDMETHOD.

  METHOD caminho.
    TYPES: BEGIN OF ty_cam,
             pessoa        TYPE string,
             pessoa_nome   TYPE string,
             ia            TYPE string,
             ia_nome       TYPE string,
             ferramenta    TYPE string,
             alvo          TYPE string,
             alvo_texto    TYPE string,
             categoria     TYPE string,
             cat_titulo    TYPE string,
             cat_icone     TYPE string,
             sensivel      TYPE abap_bool,
             vezes         TYPE i,
             barradas      TYPE i,
           END OF ty_cam.
    DATA lt TYPE STANDARD TABLE OF ty_cam WITH EMPTY KEY.
    DATA lv_de TYPE d.
    DATA lv_ate TYPE d.
    DATA(lv_tipo) = to_upper( CONV string( iv_tipo ) ).
    DATA(lv_suj)  = to_upper( CONV string( iv_sujeito ) ).
    janela( EXPORTING iv_tipo = lv_tipo iv_sujeito = lv_suj IMPORTING ev_de = lv_de ev_ate = lv_ate ).

    IF lv_tipo = `AGENTE`.
      SELECT humano, usuario, agente_id, ferramenta, alvo, categoria, resultado, COUNT(*) AS n FROM zaig_chamada
        WHERE agente_id = @lv_suj AND dia BETWEEN @lv_de AND @lv_ate AND ( metodo = 'tools/call' OR resultado = 'B' )
        GROUP BY humano, usuario, agente_id, ferramenta, alvo, categoria, resultado INTO TABLE @DATA(lt_g).
    ELSE.
      SELECT humano, usuario, agente_id, ferramenta, alvo, categoria, resultado, COUNT(*) AS n FROM zaig_chamada
        WHERE usuario = @lv_suj AND dia BETWEEN @lv_de AND @lv_ate AND ( metodo = 'tools/call' OR resultado = 'B' )
        GROUP BY humano, usuario, agente_id, ferramenta, alvo, categoria, resultado INTO TABLE @lt_g.
    ENDIF.
    SELECT categoria_id, titulo, icone, sensivel FROM zaig_categ INTO TABLE @DATA(lt_cat).
    SELECT agente_id, nome FROM zaig_agente INTO TABLE @DATA(lt_ag).

    LOOP AT lt_g INTO DATA(ls_g) WHERE alvo IS NOT INITIAL.
      DATA(lv_pessoa) = condense( COND string( WHEN ls_g-humano IS NOT INITIAL THEN ls_g-humano ELSE ls_g-usuario ) ).
      READ TABLE lt ASSIGNING FIELD-SYMBOL(<c>) WITH KEY pessoa = lv_pessoa ia = condense( ls_g-agente_id )
        ferramenta = condense( ls_g-ferramenta ) alvo = condense( ls_g-alvo ).
      IF sy-subrc <> 0.
        APPEND VALUE #( pessoa = lv_pessoa ia = condense( ls_g-agente_id ) ferramenta = condense( ls_g-ferramenta )
                        alvo = condense( ls_g-alvo ) categoria = condense( ls_g-categoria ) ) TO lt ASSIGNING <c>.
      ENDIF.
      <c>-vezes = <c>-vezes + ls_g-n.
      IF ls_g-resultado = 'B'.
        <c>-barradas = <c>-barradas + ls_g-n.
      ENDIF.
      IF <c>-categoria IS INITIAL AND ls_g-categoria IS NOT INITIAL.
        <c>-categoria = condense( ls_g-categoria ).
      ENDIF.
    ENDLOOP.

    LOOP AT lt ASSIGNING <c>.
      READ TABLE lt_cat INTO DATA(ls_cat) WITH KEY categoria_id = <c>-categoria.
      IF sy-subrc = 0.
        <c>-cat_titulo = condense( ls_cat-titulo ).
        <c>-cat_icone  = condense( ls_cat-icone ).
        <c>-sensivel   = xsdbool( ls_cat-sensivel = abap_true ).
      ENDIF.
    ENDLOOP.
    " O que importa primeiro: o dado sensivel, depois o mais pedido
    SORT lt BY sensivel DESCENDING vezes DESCENDING alvo ASCENDING.
    IF lines( lt ) > 3.
      DELETE lt FROM 4.
    ENDIF.
    LOOP AT lt ASSIGNING <c>.
      DATA(lv_tab) = CONV tabname( <c>-alvo ).
      SELECT SINGLE ddtext FROM dd02t WHERE tabname = @lv_tab AND ddlanguage = 'P' AND as4local = 'A' INTO @DATA(lv_txt).
      IF sy-subrc <> 0.
        SELECT SINGLE ddtext FROM dd02t WHERE tabname = @lv_tab AND ddlanguage = 'E' AND as4local = 'A' INTO @lv_txt.
      ENDIF.
      <c>-alvo_texto = condense( lv_txt ).
      CLEAR lv_txt.
      READ TABLE lt_ag INTO DATA(ls_a) WITH KEY agente_id = <c>-ia.
      IF sy-subrc = 0.
        <c>-ia_nome = condense( ls_a-nome ).
      ENDIF.
      DATA(lv_b) = CONV xubname( <c>-pessoa ).
      SELECT SINGLE p~name_text FROM usr21 AS u INNER JOIN adrp AS p ON p~persnumber = u~persnumber
        WHERE u~bname = @lv_b INTO @DATA(lv_n).
      <c>-pessoa_nome = condense( lv_n ).
      CLEAR lv_n.
    ENDLOOP.
    rv = |\{"ok":true,"de":"{ lv_de }","ate":"{ lv_ate }","caminhos":{ json( lt ) }\}|.
  ENDMETHOD.

  METHOD nivel.
    " O nivel de cada sujeito pelo Caso aberto (resposta 7 do paragrafo 7: o caso e so o ZAIG_CASO)
    TYPES: BEGIN OF ty_n,
             tipo      TYPE string,
             sujeito   TYPE string,
             casos     TYPE i,
             pontos    TYPE i,
             limiar    TYPE i,
             gravidade TYPE string,
             caso_id   TYPE string,
             numero    TYPE string,
             motivo    TYPE string,
             estado    TYPE string,
           END OF ty_n.
    DATA lt TYPE STANDARD TABLE OF ty_n WITH EMPTY KEY.
    " P4 (27/11/2026): os casos abertos do lugar unico (ZI_AIG_V2_CASO_ABERTO)
    SELECT CasoId AS caso_id, Numero AS numero, AgenteId AS agente_id, Humano AS humano, Pontos AS pontos, Limiar AS limiar,
           Gravidade AS gravidade, Motivo AS motivo, Estado AS estado, AbertoEm AS aberto_em
      FROM zi_aig_v2_caso_aberto
      ORDER BY pontos DESCENDING, aberto_em ASCENDING INTO TABLE @DATA(lt_c).
    LOOP AT lt_c INTO DATA(ls_c).
      DATA(lv_tipo) = COND string( WHEN ls_c-agente_id IS NOT INITIAL THEN `AGENTE` ELSE `USUARIO` ).
      DATA(lv_suj)  = condense( COND string( WHEN ls_c-agente_id IS NOT INITIAL THEN ls_c-agente_id ELSE ls_c-humano ) ).
      READ TABLE lt ASSIGNING FIELD-SYMBOL(<n>) WITH KEY tipo = lv_tipo sujeito = lv_suj.
      IF sy-subrc <> 0.
        " O primeiro e o de mais pontos (a ordem do SELECT): ele da o nivel e o caso que o botao fecha
        APPEND VALUE #( tipo = lv_tipo sujeito = lv_suj pontos = ls_c-pontos limiar = ls_c-limiar
                        gravidade = condense( ls_c-gravidade ) numero = condense( ls_c-numero )
                        motivo = condense( ls_c-motivo ) estado = ls_c-estado ) TO lt ASSIGNING <n>.
        " A chave do Caso no OData V4 e um Edm.Guid (8-4-4-4-12, minusculo)
        DATA(lv_h) = to_lower( |{ ls_c-caso_id }| ).
        <n>-caso_id = |{ lv_h(8) }-{ lv_h+8(4) }-{ lv_h+12(4) }-{ lv_h+16(4) }-{ lv_h+20(12) }|.
      ENDIF.
      <n>-casos = <n>-casos + 1.
    ENDLOOP.
    SELECT COUNT(*) FROM zaig_caso INTO @DATA(lv_todos).
    rv = |\{"ok":true,"casosNoSap":{ lv_todos },"abertos":{ lines( lt_c ) },"nivel":{ json( lt ) }\}|.
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.
ENDCLASS.

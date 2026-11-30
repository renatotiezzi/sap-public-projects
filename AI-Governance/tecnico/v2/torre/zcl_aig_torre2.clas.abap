CLASS zcl_aig_torre2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (P3/P4 da aprovação 2.0): a conta da Torre V2 no banco, não no navegador.
* O serviço /sap/bc/zaig/monitor (ZCL_AIG_MON_HTTP) chama pelas rotas GET v2/kpi e v2/casos; a V1 não usa esta classe.
*   kpi:   as linhas da ZI_AIG_V2_KPI_DIA (período de mais de um dia) ou da ZI_AIG_V2_KPI_HORA (um dia), já somadas
*          por dia (ou hora), tipo e IA. Antes, a Torre pedia até 200 mil linhas por motivo e hora e somava no navegador.
*   casos: os abertos (ZI_AIG_V2_CASO_ABERTO, o lugar único de "casos abertos") e os que abriram no período.
* As linhas vêm no formato que a Torre já lia (Dia, Hora, Tipo, Agente, AgenteNome, Cadastrado, Qtd, Atualizado).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS kpi
      IMPORTING iv_de       TYPE d
                iv_ate      TYPE d
                iv_por_hora TYPE abap_bool
                iv_pior_de  TYPE d OPTIONAL
      RETURNING VALUE(rv)   TYPE string.
    CLASS-METHODS casos
      IMPORTING iv_de     TYPE d
                iv_ate    TYPE d
      RETURNING VALUE(rv) TYPE string.
    "! P8 (27/11/2026): o que pede voce alem dos casos: as pendencias abertas e as evidencias a validar
    "! (a evidencia nasce quando a pendencia fecha; validada ou reprovada, ganha uma linha VALIDACAO)
    CLASS-METHODS pedem RETURNING VALUE(rv) TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS guid IMPORTING iv TYPE sysuuid_x16 RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS iso_dia IMPORTING iv TYPE d RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS iso_ts IMPORTING iv TYPE timestampl RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_torre2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    out->write( kpi( iv_de = lv_ontem iv_ate = sy-datum iv_por_hora = abap_false ) ).
    out->write( kpi( iv_de = sy-datum iv_ate = sy-datum iv_por_hora = abap_true ) ).
    out->write( casos( iv_de = lv_ontem iv_ate = sy-datum ) ).
    out->write( pedem( ) ).
  ENDMETHOD.

  METHOD guid.
    " A chave no OData V4 e um Edm.Guid (8-4-4-4-12, minusculo)
    DATA(lv_h) = to_lower( |{ iv }| ).
    rv = |{ lv_h(8) }-{ lv_h+8(4) }-{ lv_h+12(4) }-{ lv_h+16(4) }-{ lv_h+20(12) }|.
  ENDMETHOD.

  METHOD pedem.
    TYPES: BEGIN OF ty_p,
             pend_id   TYPE string,
             numero    TYPE string,
             origem    TYPE string,
             origem_ref TYPE string,
             titulo    TYPE string,
             dono      TYPE string,
             prazo     TYPE string,
             passo     TYPE string,
             estado    TYPE string,
             prova     TYPE string,
           END OF ty_p,
           BEGIN OF ty_e,
             evid_id      TYPE string,
             titulo       TYPE string,
             conteudo     TYPE string,
             coletado_por TYPE string,
             coletado_em  TYPE string,
           END OF ty_e.
    DATA lt_p TYPE STANDARD TABLE OF ty_p WITH EMPTY KEY.
    DATA lt_e TYPE STANDARD TABLE OF ty_e WITH EMPTY KEY.
    SELECT pend_id, numero, origem, origem_ref, titulo, dono, prazo, passo, estado, prova FROM zaig_pend
      WHERE estado <> @zcl_aig_objetos=>c_pend_fechada ORDER BY prazo INTO TABLE @DATA(lt_pd).
    LOOP AT lt_pd INTO DATA(ls_pd).
      APPEND VALUE #( pend_id = guid( ls_pd-pend_id ) numero = condense( ls_pd-numero ) origem = ls_pd-origem
                      origem_ref = condense( ls_pd-origem_ref ) titulo = condense( ls_pd-titulo ) dono = condense( ls_pd-dono )
                      prazo = COND #( WHEN ls_pd-prazo IS NOT INITIAL THEN iso_dia( ls_pd-prazo ) )
                      passo = condense( ls_pd-passo ) estado = ls_pd-estado prova = condense( ls_pd-prova ) ) TO lt_p.
    ENDLOOP.
    " So a prova de uma pessoa pede validacao: a evidencia de PENDENCIA coletada (estado C) e ainda sem validacao.
    " A FOTO e a LIMPEZA quem coleta e o sistema: nao entram no "Pedem voce" (27/11/2026, a aprovacao 2.5)
    SELECT evid_id, titulo, conteudo, coletado_por, coletado_em FROM zaig_evid
      WHERE tipo = 'PENDENCIA' AND estado = 'C' ORDER BY coletado_em DESCENDING INTO TABLE @DATA(lt_ev) UP TO 500 ROWS.
    SELECT origem_ref FROM zaig_evid WHERE tipo = 'VALIDACAO' INTO TABLE @DATA(lt_val).
    SORT lt_val BY origem_ref.
    LOOP AT lt_ev INTO DATA(ls_ev).
      READ TABLE lt_val TRANSPORTING NO FIELDS WITH KEY origem_ref = CONV zaig_evid-origem_ref( ls_ev-evid_id ) BINARY SEARCH.
      IF sy-subrc = 0.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( evid_id = guid( ls_ev-evid_id ) titulo = condense( ls_ev-titulo ) conteudo = condense( ls_ev-conteudo )
                      coletado_por = condense( ls_ev-coletado_por ) coletado_em = iso_ts( ls_ev-coletado_em ) ) TO lt_e.
    ENDLOOP.
    rv = |\{"ok":true,"pendencias":{ /ui2/cl_json=>serialize( data = lt_p compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case )
         },"evidencias":{ /ui2/cl_json=>serialize( data = lt_e compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) }\}|.
  ENDMETHOD.

  METHOD iso_dia.
    rv = |{ iv+0(4) }-{ iv+4(2) }-{ iv+6(2) }|.
  ENDMETHOD.

  METHOD iso_ts.
    IF iv IS INITIAL.
      RETURN.
    ENDIF.
    CONVERT TIME STAMP iv TIME ZONE 'UTC' INTO DATE DATA(lv_d) TIME DATA(lv_t).
    rv = |{ iso_dia( lv_d ) }T{ lv_t+0(2) }:{ lv_t+2(2) }:{ lv_t+4(2) }Z|.
  ENDMETHOD.

  METHOD kpi.
    TYPES: BEGIN OF ty_l,
             dia        TYPE string,
             hora       TYPE string,
             tipo       TYPE string,
             agente     TYPE string,
             agente_nome TYPE string,
             cadastrado TYPE string,
             qtd        TYPE i,
             atualizado TYPE string,
           END OF ty_l.
    DATA lt TYPE STANDARD TABLE OF ty_l WITH EMPTY KEY.
    IF iv_por_hora = abap_true.
      SELECT Dia, Hora, Tipo, Agente, AgenteNome, Cadastrado, Qtd, Atualizado
        FROM zi_aig_v2_kpi_hora( p_de = @iv_de, p_ate = @iv_ate ) INTO TABLE @DATA(lt_h).
      LOOP AT lt_h INTO DATA(ls_h).
        APPEND VALUE #( dia = iso_dia( ls_h-dia ) hora = ls_h-hora tipo = condense( ls_h-tipo ) agente = condense( ls_h-agente )
                        agente_nome = condense( ls_h-agentenome ) cadastrado = ls_h-cadastrado qtd = ls_h-qtd
                        atualizado = iso_ts( ls_h-atualizado ) ) TO lt.
      ENDLOOP.
    ELSE.
      SELECT Dia, Tipo, Agente, AgenteNome, Cadastrado, Qtd, Atualizado
        FROM zi_aig_v2_kpi_dia( p_de = @iv_de, p_ate = @iv_ate ) INTO TABLE @DATA(lt_d).
      LOOP AT lt_d INTO DATA(ls_d).
        APPEND VALUE #( dia = iso_dia( ls_d-dia ) hora = `00` tipo = condense( ls_d-tipo ) agente = condense( ls_d-agente )
                        agente_nome = condense( ls_d-agentenome ) cadastrado = ls_d-cadastrado qtd = ls_d-qtd
                        atualizado = iso_ts( ls_d-atualizado ) ) TO lt.
      ENDLOOP.
    ENDIF.
    DATA(lv_pde) = COND d( WHEN iv_pior_de IS INITIAL THEN iv_de ELSE iv_pior_de ).
    " O dado mais sensivel que a porta barrou no periodo (a frase do dia), pela categoria que a porta gravou na chamada
    " e o cadastro de categorias (ZAIG_CATEG): sem lista de tabelas no navegador
    SELECT c~agente_id, g~frase, g~sensivel, g~ordem, COUNT(*) AS n
      FROM zaig_chamada AS c INNER JOIN zaig_categ AS g ON g~categoria_id = c~categoria
      WHERE c~resultado = 'B' AND c~dia BETWEEN @lv_pde AND @iv_ate
      GROUP BY c~agente_id, g~frase, g~sensivel, g~ordem
      ORDER BY g~sensivel DESCENDING, g~ordem ASCENDING, n DESCENDING
      INTO TABLE @DATA(lt_pior) UP TO 1 ROWS.
    DATA(ls_pior) = VALUE #( lt_pior[ 1 ] OPTIONAL ).
    DATA(lv_pior) = COND string( WHEN ls_pior IS INITIAL THEN `null`
      ELSE |\{"agente":{ /ui2/cl_json=>serialize( data = condense( ls_pior-agente_id ) ) },"frase":{
             /ui2/cl_json=>serialize( data = condense( ls_pior-frase ) ) },"sensivel":{ COND string( WHEN ls_pior-sensivel = abap_true THEN `true` ELSE `false` ) }\}| ).
    rv = |\{"ok":true,"porHora":{ COND string( WHEN iv_por_hora = abap_true THEN `true` ELSE `false` ) },"barradaMaisSensivel":{ lv_pior },"linhas":{
         /ui2/cl_json=>serialize( data = lt compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) }\}|.
  ENDMETHOD.

  METHOD casos.
    TYPES: BEGIN OF ty_c,
             caso_id   TYPE string,
             numero    TYPE string,
             agente_id TYPE string,
             humano    TYPE string,
             estado    TYPE string,
             gravidade TYPE string,
             pontos    TYPE i,
             limiar    TYPE i,
             aberto_em TYPE string,
           END OF ty_c.
    DATA lt TYPE STANDARD TABLE OF ty_c WITH EMPTY KEY.
    " Os abertos, do lugar único
    SELECT CasoId, Numero, AgenteId, Humano, Estado, Gravidade, Pontos, Limiar, AbertoEm
      FROM zi_aig_v2_caso_aberto INTO TABLE @DATA(lt_ab).
    " Os que abriram no período (para o "abertos no período" e o micrográfico), mesmo já fechados
    CONVERT DATE iv_de TIME '000000' INTO TIME STAMP DATA(lv_ini) TIME ZONE sy-zonlo.
    CONVERT DATE iv_ate TIME '235959' INTO TIME STAMP DATA(lv_fim) TIME ZONE sy-zonlo.
    SELECT caso_id AS CasoId, numero AS Numero, agente_id AS AgenteId, humano AS Humano, estado AS Estado,
           gravidade AS Gravidade, pontos AS Pontos, limiar AS Limiar, aberto_em AS AbertoEm
      FROM zaig_caso WHERE aberto_em BETWEEN @lv_ini AND @lv_fim AND estado = 'F'
      APPENDING CORRESPONDING FIELDS OF TABLE @lt_ab.
    LOOP AT lt_ab INTO DATA(ls).
      APPEND VALUE #( caso_id = |{ ls-casoid }| numero = condense( ls-numero ) agente_id = condense( ls-agenteid )
                      humano = condense( ls-humano ) estado = ls-estado gravidade = condense( ls-gravidade )
                      pontos = ls-pontos limiar = ls-limiar aberto_em = iso_ts( ls-abertoem ) ) TO lt.
    ENDLOOP.
    rv = |\{"ok":true,"casos":{ /ui2/cl_json=>serialize( data = lt compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) }\}|.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_rg2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: o que o Guardrails V2 mostra a mais que a V1 (funcional/APROVACAO_DAS_QUATRO_TELAS.md 1.1,
* secao 2). A V1 nao usa esta classe. O servico /sap/bc/zaig/regras chama pela rota GET v2/atencao:
*   por regra: se ela "pede atencao" e por que (a definicao da 2.2, resposta 3 do paragrafo 7), e a serie dos 7 dias
*   para o micrografico do cartao. Na P02 a serie conta as IAs diferentes por dia (a calibracao da D3), nao as chamadas.
* "Pede atencao" quando:
*   A  ligada em Alertar e quebrou na semana sem que nenhum caso tenha recebido o achado (o alerta passou e ninguem olhou);
*   X  tem uma excecao vencida;
*   M  esta num modelo ativo e foi desligada a mao.
* A ZCL_AIG_RG_API (a V1) fica como esta; a logica nova mora aqui.
* O texto (titulo, porque, como) vem da ZAIG_RG_TXV2, que so a V2 le (a D4).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_regra,
             id       TYPE string,
             atencao  TYPE abap_bool,
             motivos  TYPE string_table,
             frases   TYPE string_table,
             serie    TYPE string_table,
             semana   TYPE i,
             titulo   TYPE string,
             porque   TYPE string,
             como     TYPE string,
           END OF ty_regra,
           ty_t_regra TYPE STANDARD TABLE OF ty_regra WITH EMPTY KEY.
    CLASS-METHODS atencao RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS calcular RETURNING VALUE(rt) TYPE ty_t_regra.
ENDCLASS.

CLASS zcl_aig_rg2 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( atencao( ) ).
  ENDMETHOD.

  METHOD calcular.
    DATA(lv_de) = CONV d( sy-datum - 6 ).
    " Todas as regras, tambem as "em breve": o texto da V2 vale para todas
    SELECT regra_id, vigia FROM zaig_regra INTO TABLE @DATA(lt_rg).
    SELECT regra_id, ligada, efeito FROM zaig_rg_est INTO TABLE @DATA(lt_est).
    SELECT regra_id, agente_id, valido_ate FROM zaig_rg_exc INTO TABLE @DATA(lt_exc).
    SELECT m~regra_id FROM zaig_modelo_rg AS m INNER JOIN zaig_modelo_est AS o ON o~modelo_id = m~modelo_id
      WHERE o~ativo = @abap_true INTO TABLE @DATA(lt_mod).
    " A porta: os achados da semana (o que nao foi silenciado)
    SELECT chamada_id, regra_id, agente_id, dia FROM zaig_ch_achado
      WHERE dia >= @lv_de AND silenciado = @abap_false INTO TABLE @DATA(lt_ach).
    " Os achados que ja entraram num caso (a referencia e <chamada>/<regra>), so do periodo (P3, 27/11/2026)
    CONVERT DATE lv_de TIME '000000' INTO TIME STAMP DATA(lv_ts_de) TIME ZONE sy-zonlo.
    DATA(lv_tsl_de) = CONV timestampl( lv_ts_de ).
    SELECT ref FROM zaig_caso_ach WHERE origem = 'P' AND momento >= @lv_tsl_de INTO TABLE @DATA(lt_usado).
    " A serie, contada no banco: por regra e dia, as quebras e as IAs diferentes (P3)
    SELECT regra_id, dia, COUNT(*) AS n, COUNT( DISTINCT agente_id ) AS ias FROM zaig_ch_achado
      WHERE dia >= @lv_de AND silenciado = @abap_false GROUP BY regra_id, dia INTO TABLE @DATA(lt_cnt).
    SORT lt_usado BY ref.
    " O log: os achados do Raio-X da semana, com o ID novo da regra
    SELECT dia, regra, COUNT(*) AS n FROM zaig_rx_achado WHERE dia >= @lv_de GROUP BY dia, regra INTO TABLE @DATA(lt_rx).
    SELECT id_antigo, regra_id FROM zaig_rg_depara INTO TABLE @DATA(lt_dp).
    " O texto da V2 (a D4, funcional/TEXTO_DAS_REGRAS.md): so a V2 le; a ZAIG_REGRA segue com o texto da V1
    SELECT regra_id, titulo, porque, como FROM zaig_rg_txv2 INTO TABLE @DATA(lt_tx).

    LOOP AT lt_rg INTO DATA(ls_rg).
      DATA(ls) = VALUE ty_regra( id = condense( ls_rg-regra_id ) ).
      DATA(ls_tx) = VALUE #( lt_tx[ regra_id = ls_rg-regra_id ] OPTIONAL ).
      ls-titulo = condense( ls_tx-titulo ).
      ls-porque = condense( ls_tx-porque ).
      ls-como   = condense( ls_tx-como ).
      DATA(ls_e) = VALUE #( lt_est[ regra_id = ls_rg-regra_id ] OPTIONAL ).
      " A serie dos 7 dias, do mais velho para hoje
      DO 7 TIMES.
        DATA(lv_dia) = CONV d( lv_de + sy-index - 1 ).
        DATA lv_n TYPE i.
        CLEAR lv_n.
        IF ls_rg-vigia = 'L'.
          LOOP AT lt_rx INTO DATA(ls_x) WHERE dia = lv_dia.
            DATA(lv_novo) = VALUE #( lt_dp[ id_antigo = ls_x-regra ]-regra_id OPTIONAL ).
            IF lv_novo = ls_rg-regra_id OR ls_x-regra = ls_rg-regra_id.
              lv_n = lv_n + ls_x-n.
            ENDIF.
          ENDLOOP.
        ELSE.
          " Na P02, as IAs diferentes no dia (a calibracao da D3); nas outras, as quebras
          DATA(ls_cn) = VALUE #( lt_cnt[ regra_id = ls_rg-regra_id dia = lv_dia ] OPTIONAL ).
          lv_n = COND #( WHEN ls_rg-regra_id = 'P02' THEN ls_cn-ias ELSE ls_cn-n ).
        ENDIF.
        APPEND |{ lv_n }| TO ls-serie.
        ls-semana = ls-semana + lv_n.
      ENDDO.
      " A: ligada em Alertar, quebrou na semana e nenhum achado entrou num caso
      IF ls_e-ligada = abap_true AND ls_e-efeito = 'A' AND ls_rg-vigia = 'P' AND ls-semana > 0.
        DATA(lv_num_caso) = abap_false.
        LOOP AT lt_ach INTO DATA(ls_a) WHERE regra_id = ls_rg-regra_id.
          READ TABLE lt_usado TRANSPORTING NO FIELDS WITH KEY ref = |{ ls_a-chamada_id }/{ ls_a-regra_id }| BINARY SEARCH.
          IF sy-subrc = 0.
            lv_num_caso = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_num_caso = abap_false.
          APPEND `A` TO ls-motivos.
          APPEND zcl_aig_txt=>t( iv_id = COND string( WHEN ls-semana = 1 THEN `RG_ALERTA_1` ELSE `RG_ALERTA_N` ) iv_1 = ls-semana ) TO ls-frases.
        ENDIF.
      ENDIF.
      " X: excecao vencida
      DATA lv_venc TYPE i.
      CLEAR lv_venc.
      LOOP AT lt_exc INTO DATA(ls_x2) WHERE regra_id = ls_rg-regra_id AND valido_ate IS NOT INITIAL AND valido_ate < sy-datum.
        lv_venc = lv_venc + 1.
      ENDLOOP.
      IF lv_venc > 0.
        APPEND `X` TO ls-motivos.
        APPEND zcl_aig_txt=>t( iv_id = COND string( WHEN lv_venc = 1 THEN `RG_EXC_1` ELSE `RG_EXC_N` ) iv_1 = lv_venc ) TO ls-frases.
      ENDIF.
      " M: num modelo ativo e desligada a mao
      IF line_exists( lt_mod[ regra_id = ls_rg-regra_id ] ) AND ls_e-ligada = abap_false AND ls_e-regra_id IS NOT INITIAL.
        APPEND `M` TO ls-motivos.
        APPEND zcl_aig_txt=>t( iv_id = `RG_MODELO` ) TO ls-frases.
      ENDIF.
      ls-atencao = xsdbool( ls-motivos IS NOT INITIAL ).
      APPEND ls TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD atencao.
    DATA(lt) = calcular( ).
    DATA lv_n TYPE i.
    LOOP AT lt TRANSPORTING NO FIELDS WHERE atencao = abap_true.
      lv_n = lv_n + 1.
    ENDLOOP.
    rv = |\{"ok":true,"pedemAtencao":{ lv_n },"regras":{
         /ui2/cl_json=>serialize( data = lt compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ) }\}|.
  ENDMETHOD.
ENDCLASS.

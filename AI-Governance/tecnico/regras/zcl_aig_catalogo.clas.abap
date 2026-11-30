CLASS zcl_aig_catalogo DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md, "Um catalogo so"): a camada unica do catalogo.
* Todas as regras do produto moram na ZAIG_REGRA, com um ID so: P (a IA na porta), L (as pessoas e os usuarios
* no log, o Raio-X), F (a IA por fora da porta) e E (as da empresa, na ZAIG_RG_EMP). O interruptor e o efeito
* (ZAIG_RG_EST), os parametros (ZAIG_RG_PAR), as excecoes (ZAIG_RG_EXC) e o rastro (ZAIG_RG_LOG) valem igual
* para todas. O historico (ZAIG_CHAMADA, ZAIG_RG_RISCO, ZAIG_RG_LOG, ZAIG_RX_ACHADO, ZAIG_FORA, ZAIG_RX_EXC)
* guarda o ID que tinha no dia: quem le passa por ID( ), que traduz pelo de/para (ZAIG_RG_DEPARA).
* A origem do ID antigo: P = o da governanca (R01 a R20), L = o do Raio-X (R0 a R18). Sem ela, "R16" e ambiguo.
  PUBLIC SECTION.
    CONSTANTS: c_porta TYPE c LENGTH 1 VALUE 'P',
               c_log   TYPE c LENGTH 1 VALUE 'L',
               c_fora  TYPE c LENGTH 1 VALUE 'F'.
    TYPES: BEGIN OF ty_regra,
             id         TYPE zaig_regra-regra_id,
             vigia      TYPE c LENGTH 1,
             grupo      TYPE zaig_regra-grupo,
             ordem      TYPE i,
             titulo     TYPE string,
             gravidade  TYPE zaig_regra-gravidade,
             ligada     TYPE abap_bool,
             efeito     TYPE c LENGTH 1,
             disponivel TYPE abap_bool,
             params     TYPE zcl_aig_regras=>ty_t_par,
           END OF ty_regra,
           ty_t_regra TYPE SORTED TABLE OF ty_regra WITH UNIQUE KEY id,
           ty_r_cod   TYPE RANGE OF zaig_regra-regra_id.
    "! O ID de hoje para um ID gravado (antigo ou ja novo). iv_origem: P (porta) ou L (Raio-X)
    CLASS-METHODS id
      IMPORTING iv_origem TYPE c
                iv_id     TYPE clike
      RETURNING VALUE(rv) TYPE zaig_regra-regra_id.
    "! Todas as regras do catalogo e as da empresa, com o estado e os parametros resolvidos (guardado na sessao)
    CLASS-METHODS regras
      RETURNING VALUE(rt) TYPE ty_t_regra.
    CLASS-METHODS uma
      IMPORTING iv_id     TYPE clike
      RETURNING VALUE(rs) TYPE ty_regra.
    "! O nome da regra ("Dado lido por OData"); o ID antigo e traduzido antes
    CLASS-METHODS titulo
      IMPORTING iv_id     TYPE clike
                iv_origem TYPE c OPTIONAL
      RETURNING VALUE(rv) TYPE string.
    "! "L16 Dado lido por OData"
    CLASS-METHODS rotulo
      IMPORTING iv_id     TYPE clike
                iv_origem TYPE c OPTIONAL
      RETURNING VALUE(rv) TYPE string.
    "! A regra esta ligada? (a L00, a saude do Raio-X, sempre; a que nao esta no catalogo, tambem)
    CLASS-METHODS ligada
      IMPORTING iv_id     TYPE clike
      RETURNING VALUE(rv) TYPE abap_bool.
    "! Um parametro numerico da regra: o da empresa, senao o recomendado, senao o padrao do codigo
    CLASS-METHODS par_i
      IMPORTING iv_id     TYPE clike
                iv_nome   TYPE clike
                iv_padrao TYPE i
      RETURNING VALUE(rv) TYPE i.
    "! O sujeito (a IA na porta; o usuario SAP no log) tem excecao valida para a regra?
    "! Vale a ZAIG_RG_EXC (a regra, ou L* para todas as do log) e, no log, a ZAIG_RX_EXC antiga.
    CLASS-METHODS isenta
      IMPORTING iv_id      TYPE clike
                iv_sujeito TYPE clike
      RETURNING VALUE(rv)  TYPE abap_bool.
    "! Os IDs gravados que querem dizer esta regra (o novo e os antigos), para o WHERE
    CLASS-METHODS codigos
      IMPORTING iv_ids    TYPE string_table
      RETURNING VALUE(rt) TYPE ty_r_cod.
    "! As regras L que, achadas no usuario de uma IA, sao a F01 (a IA por fora da porta)
    CLASS-METHODS regras_da_f01
      RETURNING VALUE(rt) TYPE string_table.
    CLASS-METHODS limpar.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_dp,
             origem    TYPE c LENGTH 1,
             id_antigo TYPE zaig_rg_depara-id_antigo,
             regra_id  TYPE zaig_rg_depara-regra_id,
             onde      TYPE zaig_rg_depara-onde,
           END OF ty_dp.
    CLASS-DATA gt_dp     TYPE HASHED TABLE OF ty_dp WITH UNIQUE KEY origem id_antigo.
    CLASS-DATA gt_regras TYPE ty_t_regra.
    CLASS-DATA gv_lido   TYPE abap_bool.
    CLASS-METHODS ler_dp.
ENDCLASS.

CLASS zcl_aig_catalogo IMPLEMENTATION.
  METHOD limpar.
    CLEAR: gt_dp, gt_regras, gv_lido.
  ENDMETHOD.

  METHOD ler_dp.
    IF gt_dp IS NOT INITIAL.
      RETURN.
    ENDIF.
    SELECT origem, id_antigo, regra_id, onde FROM zaig_rg_depara INTO TABLE @DATA(lt).
    LOOP AT lt INTO DATA(ls).
      INSERT CORRESPONDING #( ls ) INTO TABLE gt_dp.
    ENDLOOP.
  ENDMETHOD.

  METHOD id.
    DATA(lv) = to_upper( condense( CONV string( iv_id ) ) ).
    IF lv IS INITIAL OR lv = `OK` OR lv = `*`.
      rv = lv.
      RETURN.
    ENDIF.
    " Ja e um ID de hoje: P01, L16, F01, E01 (ou L* para todas as do log)
    IF strlen( lv ) >= 2 AND lv(1) CA 'PLFE' AND lv+1 CO '0123456789*'.
      rv = lv.
      RETURN.
    ENDIF.
    ler_dp( ).
    DATA(ls) = VALUE #( gt_dp[ origem = iv_origem id_antigo = lv ] OPTIONAL ).
    rv = COND #( WHEN ls-regra_id IS NOT INITIAL THEN ls-regra_id ELSE lv ).
  ENDMETHOD.

  METHOD regras.
    IF gv_lido = abap_true.
      rt = gt_regras.
      RETURN.
    ENDIF.
    SELECT r~regra_id, r~vigia, r~grupo, r~ordem, r~titulo, r~gravidade, r~efeito_padrao, r~disponivel,
           r~ligada_fabrica, e~ligada, e~efeito, e~parametros, e~regra_id AS tem
      FROM zaig_regra AS r LEFT OUTER JOIN zaig_rg_est AS e ON e~regra_id = r~regra_id
      INTO TABLE @DATA(lt_cat).
    SELECT p~regra_id, p~titulo, e~ligada, e~efeito
      FROM zaig_rg_emp AS p LEFT OUTER JOIN zaig_rg_est AS e ON e~regra_id = p~regra_id
      INTO TABLE @DATA(lt_emp).
    SELECT regra_id, param, recomendado FROM zaig_rg_par INTO TABLE @DATA(lt_par).
    LOOP AT lt_cat INTO DATA(ls_c).
      DATA(ls_r) = VALUE ty_regra( id = ls_c-regra_id vigia = ls_c-vigia grupo = ls_c-grupo ordem = ls_c-ordem
                                   titulo = ls_c-titulo gravidade = ls_c-gravidade disponivel = ls_c-disponivel
                                   ligada = COND #( WHEN ls_c-tem IS NOT INITIAL THEN ls_c-ligada ELSE ls_c-ligada_fabrica )
                                   efeito = COND #( WHEN ls_c-efeito IS NOT INITIAL THEN ls_c-efeito ELSE ls_c-efeito_padrao )
                                   params = zcl_aig_regras=>ler_params( ls_c-parametros ) ).
      LOOP AT lt_par INTO DATA(ls_p) WHERE regra_id = ls_c-regra_id.
        DATA(lv_n) = to_upper( condense( CONV string( ls_p-param ) ) ).
        IF NOT line_exists( ls_r-params[ nome = lv_n ] ).
          INSERT VALUE #( nome = lv_n valor = condense( CONV string( ls_p-recomendado ) ) ) INTO TABLE ls_r-params.
        ENDIF.
      ENDLOOP.
      INSERT ls_r INTO TABLE gt_regras.
    ENDLOOP.
    LOOP AT lt_emp INTO DATA(ls_e).
      INSERT VALUE #( id = ls_e-regra_id vigia = 'E' grupo = 'EMPRESA' ordem = 900 titulo = ls_e-titulo
                      ligada = ls_e-ligada efeito = ls_e-efeito disponivel = abap_true ) INTO TABLE gt_regras.
    ENDLOOP.
    gv_lido = abap_true.
    rt = gt_regras.
  ENDMETHOD.

  METHOD uma.
    regras( ).
    rs = VALUE #( gt_regras[ id = to_upper( condense( CONV string( iv_id ) ) ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD titulo.
    DATA(lv_id) = COND zaig_regra-regra_id( WHEN iv_origem IS NOT INITIAL THEN id( iv_origem = iv_origem iv_id = iv_id )
                                            ELSE to_upper( condense( CONV string( iv_id ) ) ) ).
    rv = uma( lv_id )-titulo.
    IF rv IS INITIAL.
      " Fora do catalogo de hoje: a regra retirada (o de/para diz o que era)
      ler_dp( ).
      LOOP AT gt_dp INTO DATA(ls) WHERE regra_id = lv_id.
        rv = ls-onde.
        EXIT.
      ENDLOOP.
    ENDIF.
  ENDMETHOD.

  METHOD rotulo.
    DATA(lv_id) = COND zaig_regra-regra_id( WHEN iv_origem IS NOT INITIAL THEN id( iv_origem = iv_origem iv_id = iv_id )
                                            ELSE to_upper( condense( CONV string( iv_id ) ) ) ).
    DATA(lv_t) = titulo( lv_id ).
    rv = COND #( WHEN lv_t IS INITIAL THEN lv_id ELSE |{ lv_id } { lv_t }| ).
  ENDMETHOD.

  METHOD ligada.
    DATA(lv_id) = to_upper( condense( CONV string( iv_id ) ) ).
    IF lv_id = `L00`.
      rv = abap_true.
      RETURN.
    ENDIF.
    DATA(ls) = uma( lv_id ).
    rv = COND #( WHEN ls-id IS INITIAL THEN abap_true ELSE xsdbool( ls-ligada = abap_true AND ls-disponivel = abap_true ) ).
  ENDMETHOD.

  METHOD par_i.
    DATA(ls_r) = uma( iv_id ).
    DATA lv TYPE string.
    lv = VALUE #( ls_r-params[ nome = to_upper( CONV string( iv_nome ) ) ]-valor OPTIONAL ).
    rv = iv_padrao.
    IF lv IS NOT INITIAL AND lv CO '0123456789 '.
      rv = CONV i( lv ).
    ENDIF.
  ENDMETHOD.

  METHOD isenta.
    DATA(lv_id) = to_upper( condense( CONV string( iv_id ) ) ).
    DATA(lv_suj) = CONV zaig_rg_exc-agente_id( to_upper( condense( CONV string( iv_sujeito ) ) ) ).
    IF lv_id IS INITIAL.
      RETURN.
    ENDIF.
    DATA(lv_log) = xsdbool( lv_id(1) = c_log ).
    DATA(lv_todas) = COND zaig_rg_exc-regra_id( WHEN lv_log = abap_true THEN 'L*' ELSE '*' ).
    DATA lt TYPE STANDARD TABLE OF zaig_rg_exc-valido_ate WITH EMPTY KEY.
    SELECT valido_ate FROM zaig_rg_exc
      WHERE ( regra_id = @lv_id OR regra_id = @lv_todas ) AND agente_id = @lv_suj
      INTO TABLE @lt.
    LOOP AT lt INTO DATA(lv_ate) WHERE table_line IS INITIAL OR table_line >= sy-datum.
      rv = abap_true.
      RETURN.
    ENDLOOP.
    IF lv_log = abap_false.
      RETURN.
    ENDIF.
    " O log tambem olha a tabela antiga do Raio-X (o ID que ela guarda pode ser o de antes)
    DATA lt_rx TYPE STANDARD TABLE OF zaig_rx_exc-regra WITH EMPTY KEY.
    SELECT regra FROM zaig_rx_exc WHERE usuario = @iv_sujeito AND valido_ate >= @sy-datum INTO TABLE @lt_rx.
    LOOP AT lt_rx INTO DATA(lv_r).
      IF lv_r = '*' OR id( iv_origem = c_log iv_id = lv_r ) = lv_id.
        rv = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD codigos.
    ler_dp( ).
    LOOP AT iv_ids INTO DATA(lv_id).
      lv_id = to_upper( condense( lv_id ) ).
      APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_id ) TO rt.
      LOOP AT gt_dp INTO DATA(ls) WHERE regra_id = lv_id.
        APPEND VALUE #( sign = 'I' option = 'EQ' low = ls-id_antigo ) TO rt.
      ENDLOOP.
    ENDLOOP.
    SORT rt BY low.
    DELETE ADJACENT DUPLICATES FROM rt COMPARING low.
  ENDMETHOD.

  METHOD regras_da_f01.
    rt = VALUE #( ( `L03` ) ( `L04` ) ( `L08` ) ( `L09` ) ( `L10` ) ( `L11` ) ( `L13` ) ( `L14` ) ( `L15` ) ( `L16` ) ( `L18` ) ).
  ENDMETHOD.
ENDCLASS.

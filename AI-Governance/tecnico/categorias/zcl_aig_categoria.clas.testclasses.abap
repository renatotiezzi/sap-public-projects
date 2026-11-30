*"* A classificadora de categorias de dado: cada criterio com um caso de verdade do dicionario deste SAP.
*"* As tabelas do produto (os criterios, as excecoes, o resultado guardado e as categorias) sao dubles (ABAP SQL
*"* test double); o dicionario (TDDAT, TADIR, TDEVC, DF14L, DD02L, DD03L, DD26S, DDLDEPENDENCY, DDDDLSRC) e o de
*"* verdade, so lido. Nenhum caso esta numa lista: a categoria vem do que o SAP ja sabe do objeto.
CLASS ltc_categoria DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS e
      IMPORTING iv_objeto    TYPE string
                iv_categoria TYPE string
                iv_criterio  TYPE string OPTIONAL.
    METHODS t01_grupo_de_rh         FOR TESTING.
    METHODS t02_grupo_amplo_nao_decide FOR TESTING.
    METHODS t03_componente          FOR TESTING.
    METHODS t04_customizing         FOR TESTING.
    METHODS t05_um_campo_e_fraco    FOR TESTING.
    METHODS t06_campo_de_segredo    FOR TESTING.
    METHODS t07_cds_segue_a_base    FOR TESTING.
    METHODS t08_excecao_ganha       FOR TESTING.
    METHODS t09_criterio_da_empresa FOR TESTING.
    METHODS t10_resultado_guardado  FOR TESTING.
    METHODS t11_padrao_nao_e_objeto FOR TESTING.
    METHODS t12_cliente_ganha_fabrica FOR TESTING.
ENDCLASS.

CLASS ltc_categoria IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CATEG' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
    DATA(lt_crit) = zcl_aig_categoria=>fabrica_criterios( ).
    go_env->insert_test_data( lt_crit ).
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
  ENDMETHOD.

  METHOD e.
    DATA(ls) = zcl_aig_categoria=>classificar( iv_objeto ).
    cl_abap_unit_assert=>assert_equals( act = ls-categoria exp = iv_categoria
                                        msg = |{ iv_objeto }: esperava { iv_categoria }, veio { ls-frase }| ).
    IF iv_criterio IS NOT INITIAL.
      cl_abap_unit_assert=>assert_equals( act = ls-criterio exp = iv_criterio msg = |{ iv_objeto }: pelo critério { iv_criterio }| ).
    ENDIF.
  ENDMETHOD.

  METHOD t01_grupo_de_rh.
    e( iv_objeto = `PA0008` iv_categoria = `RH` iv_criterio = `GRUPO` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_categoria=>classificar( `PA0008` )-frase
                                        exp = `PA0008 é dado de RH (grupo de autorização PA)` msg = `a frase do motivo` ).
    e( iv_objeto = `USR02` iv_categoria = `CREDENCIAL` iv_criterio = `GRUPO` ).
  ENDMETHOD.

  METHOD t02_grupo_amplo_nao_decide.
    " O grupo FA cobre o razao, o fornecedor e o banco: pelo primeiro criterio, tudo seria contabil
    DATA(ls) = zcl_aig_categoria=>classificar( `LFA1` ).
    cl_abap_unit_assert=>assert_equals( act = ls-categoria exp = `CADASTRO` msg = `LFA1 e cadastro` ).
    cl_abap_unit_assert=>assert_equals( act = ls-ingenua exp = `CONTABIL` msg = `pelo primeiro criterio, seria contabil` ).
    e( iv_objeto = `LFBK` iv_categoria = `PAGAMENTO` iv_criterio = `DOMINIO` ).
    e( iv_objeto = `BSEG` iv_categoria = `CONTABIL` ).
  ENDMETHOD.

  METHOD t03_componente.
    e( iv_objeto = `HRP1001` iv_categoria = `RH` iv_criterio = `COMPONENTE` ).
    e( iv_objeto = `REGUH` iv_categoria = `PAGAMENTO` iv_criterio = `COMPONENTE` ).
    e( iv_objeto = `KNA1` iv_categoria = `CADASTRO` iv_criterio = `COMPONENTE` ).
  ENDMETHOD.

  METHOD t04_customizing.
    " A T001 e do componente FI, mas e customizing (classe de entrega C): configuracao, nao contabil
    e( iv_objeto = `T001` iv_categoria = `CODIGO` iv_criterio = `ENTREGA` ).
  ENDMETHOD.

  METHOD t05_um_campo_e_fraco.
    " A BKPF tem o IBAN do recebedor, um campo so: continua contabil; a BUT0BK, com tres campos de banco, e pagamento
    e( iv_objeto = `BKPF` iv_categoria = `CONTABIL` ).
    e( iv_objeto = `BUT0BK` iv_categoria = `PAGAMENTO` iv_criterio = `ELEMENTO` ).
  ENDMETHOD.

  METHOD t06_campo_de_segredo.
    e( iv_objeto = `ZAIG_AG_CHAVE` iv_categoria = `CREDENCIAL` iv_criterio = `CAMPO` ).
    e( iv_objeto = `ZAIG_CHAMADA` iv_categoria = `TECNICO` iv_criterio = `PACOTE` ).
  ENDMETHOD.

  METHOD t07_cds_segue_a_base.
    e( iv_objeto = `I_SUPPLIERBANKDETAILS` iv_categoria = `PAGAMENTO` iv_criterio = `BASE` ).
  ENDMETHOD.

  METHOD t08_excecao_ganha.
    DATA lt TYPE STANDARD TABLE OF zaig_cat_exc WITH EMPTY KEY.
    lt = VALUE #( ( objeto = 'KNA1' categoria = 'COMERCIAL' motivo = 'a empresa diz que o cliente e dado comercial' ) ).
    go_env->insert_test_data( lt ).
    e( iv_objeto = `KNA1` iv_categoria = `COMERCIAL` iv_criterio = `EXCECAO` ).
  ENDMETHOD.

  METHOD t09_criterio_da_empresa.
    " A empresa ajusta o criterio, nao a tabela: os grupos M* passam a ser comerciais (e ganham do MA de fabrica).
    " Desde 27/11/2026 o criterio da empresa mora na ZAIG_CAT_CRIT_C (classe C); a ZAIG_CAT_CRIT e so de fabrica
    DATA lt TYPE STANDARD TABLE OF zaig_cat_crit_c WITH EMPTY KEY.
    lt = VALUE #( ( criterio = 'GRUPO' valor = 'M*' categoria = 'COMERCIAL' prioridade = 95 ) ).
    go_env->insert_test_data( lt ).
    e( iv_objeto = `MARA` iv_categoria = `COMERCIAL` iv_criterio = `GRUPO` ).
  ENDMETHOD.

  METHOD t10_resultado_guardado.
    DATA(ls) = zcl_aig_categoria=>de( `MARA` ).
    cl_abap_unit_assert=>assert_equals( act = ls-categoria exp = `CADASTRO` msg = `classificou` ).
    SELECT SINGLE categoria FROM zaig_cat_cache WHERE objeto = 'MARA' INTO @DATA(lv_guardada).
    cl_abap_unit_assert=>assert_equals( act = lv_guardada exp = 'CADASTRO' msg = `e guardou` ).
    " O guardado vale: troca no guardado aparece; depois de limpar, a conta volta
    UPDATE zaig_cat_cache SET categoria = 'TECNICO' WHERE objeto = 'MARA'.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_categoria=>de( `MARA` )-categoria exp = `TECNICO` msg = `leu o guardado` ).
    zcl_aig_categoria=>limpar_cache( ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_categoria=>de( `MARA` )-categoria exp = `CADASTRO` msg = `refez depois de limpar` ).
  ENDMETHOD.

  METHOD t11_padrao_nao_e_objeto.
    DATA(ls) = zcl_aig_categoria=>classificar( `Z*` ).
    cl_abap_unit_assert=>assert_equals( act = ls-categoria exp = `SEM` msg = `padrao nao tem categoria` ).
    cl_abap_unit_assert=>assert_equals( act = ls-tipo exp = `PADRAO` msg = `e um padrao` ).
    e( iv_objeto = `ZZ_NAO_EXISTE_AIG` iv_categoria = `SEM` ).
  ENDMETHOD.
  METHOD t12_cliente_ganha_fabrica.
    " Na mesma chave (criterio + valor), o criterio do cliente (ZAIG_CAT_CRIT_C) ganha do de fabrica (ZAIG_CAT_CRIT)
    DATA(lt_fab) = zcl_aig_categoria=>fabrica_criterios( ).
    DATA(ls_fab) = lt_fab[ 1 ].
    DATA lv_outra TYPE zaig_cat_crit-categoria.
    lv_outra = COND #( WHEN ls_fab-categoria = 'SEM' THEN 'TECNICO' ELSE 'SEM' ).
    DATA lt TYPE STANDARD TABLE OF zaig_cat_crit_c WITH EMPTY KEY.
    lt = VALUE #( ( criterio = ls_fab-criterio valor = ls_fab-valor categoria = lv_outra prioridade = ls_fab-prioridade ) ).
    go_env->insert_test_data( lt ).
    DATA(lt_crit) = zcl_aig_categoria=>criterios( ).
    DATA(ls_lido) = VALUE #( lt_crit[ criterio = ls_fab-criterio valor = ls_fab-valor ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_lido-categoria exp = lv_outra msg = `o criterio do cliente ganha do de fabrica` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_crit ) exp = lines( lt_fab )
                                        msg = `na mesma chave, a linha do cliente troca a de fabrica, nao soma` ).
  ENDMETHOD.
ENDCLASS.

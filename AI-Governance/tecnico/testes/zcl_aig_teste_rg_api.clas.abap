"! @testing ZCL_AIG_RG_API
CLASS zcl_aig_teste_rg_api DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes do que a API de Regras (ZCL_AIG_RG_API) faz, 25/11/2026: o catalogo (os grupos, o estado, o efeito),
* ligar e desligar, o efeito, os parametros (o recomendado e o da empresa), a excecao com validade, o modelo,
* o montar do assistente (a frase e a contagem, sem gravar), criar e apagar a regra da empresa (so a E se apaga)
* e o rastro (ZAIG_RG_LOG). Cada metodo com um caso que funciona e um que e recusado.
* Todas as tabelas que a API le ou grava sao dubles (ABAP SQL test double): nada e lido nem gravado no banco real.
* O sistema atual vem do duble da TVARVC (ZAIG_SISTEMA = DEV); a categoria de cada chamada ja vem gravada nela.
* A autorizacao (AUDD ve, AUDA muda) tem o teste dela: ZCL_AIG_TESTE_AUTORIZ.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
  PRIVATE SECTION.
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
           BEGIN OF ty_quebras,
             ok        TYPE abap_bool,
             regra     TYPE string,
             quebras   TYPE STANDARD TABLE OF ty_q WITH EMPTY KEY,
             historico TYPE STANDARD TABLE OF ty_h WITH EMPTY KEY,
           END OF ty_quebras,
           BEGIN OF ty_montar,
             ok       TYPE abap_bool,
             frase    TYPE string,
             pegaria  TYPE i,
             agentes  TYPE i,
             exemplos TYPE string_table,
             mensagem TYPE string,
           END OF ty_montar.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS cat RETURNING VALUE(rs) TYPE zcl_aig_rg_api=>ty_catalogo.
    METHODS regra
      IMPORTING is_cat     TYPE zcl_aig_rg_api=>ty_catalogo
                iv_id      TYPE string
      RETURNING VALUE(rs)  TYPE zcl_aig_rg_api=>ty_regra.
    METHODS est
      IMPORTING iv_id     TYPE zaig_rg_est-regra_id
      RETURNING VALUE(rs) TYPE zaig_rg_est.
    METHODS no_log
      IMPORTING iv_regra  TYPE zaig_rg_log-regra_id OPTIONAL
                iv_modelo TYPE zaig_rg_log-modelo_id OPTIONAL
                iv_acao   TYPE zaig_rg_log-acao
      RETURNING VALUE(rv) TYPE abap_bool.
    METHODS aceita
      IMPORTING iv_resposta TYPE string
                iv_onde     TYPE string.
    METHODS recusa
      IMPORTING iv_resposta TYPE string
                iv_trecho   TYPE string.
    METHODS montar
      IMPORTING iv_corpo  TYPE string
      RETURNING VALUE(rs) TYPE ty_montar.
    METHODS catalogo_grupos_estado_efeito FOR TESTING.
    METHODS catalogo_em_breve_nao_liga    FOR TESTING.
    METHODS ligar_e_desligar              FOR TESTING.
    METHODS ligar_recusa                  FOR TESTING.
    METHODS efeito_muda                   FOR TESTING.
    METHODS efeito_recusa                 FOR TESTING.
    METHODS parametros_da_empresa         FOR TESTING.
    METHODS parametros_recusa             FOR TESTING.
    METHODS excecao_com_validade          FOR TESTING.
    METHODS excecao_recusa                FOR TESTING.
    METHODS modelo_ativa_e_desativa       FOR TESTING.
    METHODS modelo_recusa                 FOR TESTING.
    METHODS montar_frase_e_contagem       FOR TESTING.
    METHODS montar_recusa                 FOR TESTING.
    METHODS criar_regra_da_empresa        FOR TESTING.
    METHODS criar_recusa                  FOR TESTING.
    METHODS apagar_regra_da_empresa       FOR TESTING.
    METHODS apagar_recusa_catalogo        FOR TESTING.
    METHODS rastro_das_mudancas           FOR TESTING.
    METHODS rastro_vazio                  FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_rg_api IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_EXC' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_LOG' )
      ( 'ZAIG_RG_MODELO' ) ( 'ZAIG_MODELO_EST' ) ( 'ZAIG_MODELO_RG' ) ( 'ZAIG_RG_DEPARA' ) ( 'ZAIG_RX_I_ACHN' )
      ( 'ZAIG_AGENTE' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_FORA' ) ( 'ZAIG_FERRAM' ) ( 'ZAIG_PERF_FUN' )
      ( 'ZAIG_FUNCAO' ) ( 'ZAIG_CATEG' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' )
      ( 'USR02' ) ( 'TVARVC' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lt_regra TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_par   TYPE STANDARD TABLE OF zaig_rg_par WITH EMPTY KEY.
    DATA lt_est   TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    DATA lt_exc   TYPE STANDARD TABLE OF zaig_rg_exc WITH EMPTY KEY.
    DATA lt_ag    TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    DATA lt_mod   TYPE STANDARD TABLE OF zaig_rg_modelo WITH EMPTY KEY.
    DATA lt_mrg   TYPE STANDARD TABLE OF zaig_modelo_rg WITH EMPTY KEY.
    DATA lt_dp    TYPE STANDARD TABLE OF zaig_rg_depara WITH EMPTY KEY.
    DATA lt_ch    TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    DATA lt_tv    TYPE STANDARD TABLE OF tvarvc WITH EMPTY KEY.
    go_env->clear_doubles( ).
    " O de/para fica guardado na classe do catalogo: cada teste le o do duble
    zcl_aig_catalogo=>limpar( ).
    lt_regra = VALUE #(
      ( regra_id = 'P01' grupo = 'IDENTIDADE' vigia = 'P' ordem = 1 titulo = 'Toda IA tem dono' gravidade = 'ALTA'
        efeito_padrao = 'B' efeitos = 'BA' ligada_fabrica = 'X' disponivel = 'X' )
      ( regra_id = 'P02' grupo = 'DADO' vigia = 'P' ordem = 2 titulo = 'Regra que chega em breve'
        efeito_padrao = 'B' efeitos = 'B' disponivel = ' ' )
      ( regra_id = 'P03' grupo = 'VOLUME' vigia = 'P' ordem = 3 titulo = 'Teto de linhas'
        efeito_padrao = 'A' efeitos = 'BA' disponivel = 'X' )
      ( regra_id = 'L00' grupo = 'L_SAUDE' vigia = 'L' ordem = 4 titulo = 'A saude do Raio-X'
        efeito_padrao = 'A' efeitos = 'A' disponivel = 'X' ) ).
    lt_par = VALUE #(
      ( regra_id = 'P03' param = 'LIMITE' ordem = 1 titulo = 'Linhas por chamada' tipo = 'N' recomendado = '100' )
      ( regra_id = 'P03' param = 'INICIO' ordem = 2 titulo = 'A partir de' tipo = 'H' recomendado = '080000' ) ).
    lt_est = VALUE #( ( regra_id = 'P01' ligada = 'X' efeito = 'A' alterado_por = 'FULANO' )
                      ( regra_id = 'P02' ligada = 'X' ) ).
    lt_exc = VALUE #( ( regra_id = 'P01' agente_id = 'AG-UNIT' motivo = 'piloto' valido_ate = sy-datum + 10 )
                      ( regra_id = 'P01' agente_id = 'AG-DOIS' motivo = 'acabou' valido_ate = sy-datum - 1 ) ).
    lt_ag = VALUE #( ( agente_id = 'AG-UNIT' nome = 'Agente do teste' estado = 'A' )
                     ( agente_id = 'AG-DOIS' nome = 'Segundo agente' estado = 'A' ) ).
    lt_mod = VALUE #( ( modelo_id = 'M-UNIT' ordem = 1 titulo = 'Modelo do teste' ativo = ' ' )
                      ( modelo_id = 'M-OUTRO' ordem = 2 titulo = 'Outro modelo' ativo = 'X' ) ).
    lt_mrg = VALUE #( ( modelo_id = 'M-UNIT' regra_id = 'P01' ) ( modelo_id = 'M-UNIT' regra_id = 'P02' )
                      ( modelo_id = 'M-UNIT' regra_id = 'P03' ) ( modelo_id = 'M-OUTRO' regra_id = 'P03' ) ).
    lt_dp = VALUE #( ( origem = 'P' id_antigo = 'R01' regra_id = 'P01' onde = 'a antiga R01' ) ).
    " As chamadas de hoje: o AG-UNIT le RH (uma barrada pelo ID antigo R01, uma com alerta da P01) e cadastro;
    " o AG-DOIS le RH a noite
    lt_ch = VALUE #( dia = sy-datum metodo = 'tools/call' ferramenta = 'sap_ler_tabela'
      ( id = '00000000000000000000000000000001' agente_id = 'AG-UNIT' hora = '100000' alvo = 'PA0008'
        categoria = 'RH' resultado = 'B' regra = 'R01' texto = 'barrada pela R01' )
      ( id = '00000000000000000000000000000002' agente_id = 'AG-UNIT' hora = '103000' alvo = 'MARA'
        categoria = 'CADASTRO' resultado = 'P' )
      ( id = '00000000000000000000000000000003' agente_id = 'AG-DOIS' hora = '200000' alvo = 'PA0008'
        categoria = 'RH' resultado = 'P' )
      ( id = '00000000000000000000000000000004' agente_id = 'AG-UNIT' hora = '110000' alvo = 'PA0001'
        categoria = 'RH' resultado = 'A' regra = 'P01' texto = 'alerta da P01' ) ).
    lt_tv = VALUE #( ( mandt = sy-mandt name = 'ZAIG_SISTEMA' type = 'P' numb = '0000' low = 'DEV' ) ).
    go_env->insert_test_data( lt_regra ).
    go_env->insert_test_data( lt_par ).
    go_env->insert_test_data( lt_est ).
    go_env->insert_test_data( lt_exc ).
    go_env->insert_test_data( lt_ag ).
    go_env->insert_test_data( lt_mod ).
    " O ativo do cliente mora na ZAIG_MODELO_EST (27/11/2026)
    DATA lt_mest TYPE STANDARD TABLE OF zaig_modelo_est WITH EMPTY KEY.
    lt_mest = VALUE #( ( modelo_id = 'M-OUTRO' ativo = 'X' ) ).
    go_env->insert_test_data( lt_mest ).
    go_env->insert_test_data( lt_mrg ).
    go_env->insert_test_data( lt_dp ).
    go_env->insert_test_data( lt_ch ).
    go_env->insert_test_data( lt_tv ).
    DATA(lt_fun) = zcl_aig_funcao=>fabrica( ).
    go_env->insert_test_data( lt_fun ).
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
  ENDMETHOD.

  METHOD cat.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_rg_api=>catalogo( ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = rs ).
  ENDMETHOD.

  METHOD regra.
    LOOP AT is_cat-grupos INTO DATA(ls_g).
      READ TABLE ls_g-regras INTO rs WITH KEY id = iv_id.
      IF sy-subrc = 0.
        RETURN.
      ENDIF.
    ENDLOOP.
    cl_abap_unit_assert=>fail( msg = |a regra { iv_id } nao esta em nenhum grupo do catalogo| ).
  ENDMETHOD.

  METHOD est.
    SELECT SINGLE * FROM zaig_rg_est WHERE regra_id = @iv_id INTO @rs.
  ENDMETHOD.

  METHOD no_log.
    SELECT COUNT(*) FROM zaig_rg_log
      WHERE regra_id = @iv_regra AND modelo_id = @iv_modelo AND acao = @iv_acao AND usuario = @sy-uname
      INTO @DATA(lv_n).
    rv = xsdbool( lv_n > 0 ).
  ENDMETHOD.

  METHOD aceita.
    cl_abap_unit_assert=>assert_char_cp( act = iv_resposta exp = `*"ok":true*`
                                         msg = |{ iv_onde }: devia aceitar e voltou { iv_resposta }| ).
  ENDMETHOD.

  METHOD recusa.
    cl_abap_unit_assert=>assert_char_cp( act = iv_resposta exp = `*"ok":false*`
                                         msg = |devia recusar ({ iv_trecho }) e voltou { iv_resposta }| ).
    cl_abap_unit_assert=>assert_char_cp( act = iv_resposta exp = |*{ iv_trecho }*|
                                         msg = |a recusa devia dizer { iv_trecho } e disse { iv_resposta }| ).
  ENDMETHOD.

  METHOD montar.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_rg_api=>montar( iv_corpo ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = rs ).
  ENDMETHOD.

  METHOD catalogo_grupos_estado_efeito.
    DATA(ls) = cat( ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = `o catalogo responde` ).
    cl_abap_unit_assert=>assert_equals( act = ls-sistema exp = `DEV` msg = `o sistema vem da TVARVC` ).
    " (27/11/2026) com o motor por classe (A014) ativo, o catalogo traz tambem as regras do cliente por codigo, que o
    " DESCREVER acha no sistema (SEOMETAREL, que nao e duble): sao 4 das tabelas mais essas
    DATA(lv_cod) = REDUCE i( INIT n = 0 FOR d IN zcl_aig_regras=>descrever( ) WHERE ( produto = abap_false ) NEXT n = n + 1 ).
    cl_abap_unit_assert=>assert_equals( act = ls-total exp = 4 + lv_cod msg = `as 4 regras do catalogo e as do cliente por codigo` ).
    cl_abap_unit_assert=>assert_equals( act = ls-ligadas exp = 1 msg = `so a P01 esta ligada` ).
    cl_abap_unit_assert=>assert_equals( act = ls-em_breve exp = 1 msg = `a P02 chega em breve` ).
    " Os grupos: so os que tem regra, mais o da empresa (sempre, para criar a primeira)
    " ... e o grupo CODIGO quando o cliente tem regra por codigo
    cl_abap_unit_assert=>assert_equals( act = lines( ls-grupos ) exp = COND i( WHEN lv_cod > 0 THEN 6 ELSE 5 )
                                        msg = `IDENTIDADE, DADO, VOLUME, EMPRESA, L_SAUDE (e CODIGO, se houver)` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-grupos[ id = `EMPRESA` ] ) ) msg = `o grupo da empresa fica, vazio` ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( ls-grupos[ id = `ONDE` ] ) ) msg = `o grupo sem regra sai` ).
    cl_abap_unit_assert=>assert_equals( act = ls-vigias[ id = `P` ]-regras exp = 3 + lv_cod msg = `3 regras na porta (e as do cliente por codigo, que vigiam na porta)` ).
    cl_abap_unit_assert=>assert_equals( act = ls-vigias[ id = `L` ]-regras exp = 1 msg = `1 regra do log` ).
    " O estado e o efeito: o da empresa ganha do padrao
    DATA(ls_p01) = regra( is_cat = ls iv_id = `P01` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-grupo exp = `IDENTIDADE` msg = `P01 no grupo dela` ).
    cl_abap_unit_assert=>assert_true( act = ls_p01-ligada msg = `P01 ligada pelo estado` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-efeito exp = `A` msg = `o efeito da empresa (A) ganha do padrao` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-efeito_padrao exp = `B` msg = `o padrao segue a vista` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-alterado_por exp = `FULANO` msg = `quem mudou` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_p01-antes exp = `*R01*` msg = `o ID antigo aparece` ).
    " As quebras de 7 dias, com o ID antigo (R01) traduzido para o de hoje
    cl_abap_unit_assert=>assert_equals( act = ls_p01-quebras7 exp = 2 msg = `a R01 barrada e o alerta da P01` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-barradas7 exp = 1 msg = `uma barrada` ).
    cl_abap_unit_assert=>assert_equals( act = ls-quebras7 exp = 2 msg = `as quebras da porta` ).
    cl_abap_unit_assert=>assert_equals( act = ls-alertas7 exp = 1 msg = `um alerta` ).
    " As excecoes, com a vencida marcada
    cl_abap_unit_assert=>assert_equals( act = lines( ls_p01-excecoes ) exp = 2 msg = `as 2 excecoes da P01` ).
    cl_abap_unit_assert=>assert_true( act = ls_p01-excecoes[ agente = `AG-DOIS` ]-vencida msg = `a de ontem esta vencida` ).
    cl_abap_unit_assert=>assert_false( act = ls_p01-excecoes[ agente = `AG-UNIT` ]-vencida msg = `a de daqui a 10 dias vale` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p01-excecoes[ agente = `AG-UNIT` ]-nome exp = `Agente do teste` msg = `o nome da IA` ).
    " Sem estado: o efeito padrao e o parametro recomendado
    DATA(ls_p03) = regra( is_cat = ls iv_id = `P03` ).
    cl_abap_unit_assert=>assert_false( act = ls_p03-ligada msg = `P03 sem estado nasce desligada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p03-efeito exp = `A` msg = `o efeito padrao da P03` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p03-params[ param = `LIMITE` ]-valor exp = `100` msg = `o recomendado` ).
    " O modelo: as regras e quantas estao ligadas
    cl_abap_unit_assert=>assert_equals( act = lines( ls-modelos[ id = `M-UNIT` ]-regras ) exp = 3 msg = `3 regras no modelo` ).
    cl_abap_unit_assert=>assert_equals( act = ls-modelos[ id = `M-UNIT` ]-ligadas exp = 1 msg = `1 ligada` ).
  ENDMETHOD.

  METHOD catalogo_em_breve_nao_liga.
    " A P02 tem o estado ligada, mas nao esta disponivel: o catalogo nunca a mostra ligada
    DATA(ls_p02) = regra( is_cat = cat( ) iv_id = `P02` ).
    cl_abap_unit_assert=>assert_false( act = ls_p02-disponivel msg = `P02 chega em breve` ).
    cl_abap_unit_assert=>assert_false( act = ls_p02-ligada msg = `a indisponivel nunca aparece ligada` ).
  ENDMETHOD.

  METHOD ligar_e_desligar.
    aceita( iv_resposta = zcl_aig_rg_api=>ligar( `{"regra":"p03","ligada":true}` ) iv_onde = `ligar a P03` ).
    DATA(ls_e) = est( 'P03' ).
    cl_abap_unit_assert=>assert_true( act = ls_e-ligada msg = `P03 ligada no estado` ).
    cl_abap_unit_assert=>assert_equals( act = ls_e-alterado_por exp = sy-uname msg = `quem ligou` ).
    cl_abap_unit_assert=>assert_not_initial( act = ls_e-alterado_em msg = `quando ligou` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P03' iv_acao = 'LIGOU' ) msg = `o rastro diz LIGOU` ).
    cl_abap_unit_assert=>assert_equals( act = cat( )-ligadas exp = 2 msg = `o catalogo ve as 2 ligadas` ).
    aceita( iv_resposta = zcl_aig_rg_api=>ligar( `{"regra":"P01","ligada":false}` ) iv_onde = `desligar a P01` ).
    cl_abap_unit_assert=>assert_false( act = est( 'P01' )-ligada msg = `P01 desligada` ).
    cl_abap_unit_assert=>assert_equals( act = est( 'P01' )-efeito exp = 'A' msg = `desligar nao mexe no efeito` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P01' iv_acao = 'DESLIGOU' ) msg = `o rastro diz DESLIGOU` ).
  ENDMETHOD.

  METHOD ligar_recusa.
    recusa( iv_resposta = zcl_aig_rg_api=>ligar( `{"regra":"P02","ligada":true}` ) iv_trecho = `P02` ).
    recusa( iv_resposta = zcl_aig_rg_api=>ligar( `{"regra":"L00","ligada":false}` ) iv_trecho = `L00` ).
    recusa( iv_resposta = zcl_aig_rg_api=>ligar( `{"regra":"X99","ligada":true}` ) iv_trecho = `X99` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'L00' ) msg = `a L00 nao ganha estado` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'X99' ) msg = `a inexistente nao ganha estado` ).
    SELECT COUNT(*) FROM zaig_rg_log INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 0 msg = `a recusa nao deixa rastro de mudanca` ).
  ENDMETHOD.

  METHOD efeito_muda.
    DATA(lv) = zcl_aig_rg_api=>efeito( `{"regra":"P01","efeito":"b"}` ).
    aceita( iv_resposta = lv iv_onde = `efeito B na P01` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*Barrar*` msg = `a mensagem diz o efeito` ).
    cl_abap_unit_assert=>assert_equals( act = est( 'P01' )-efeito exp = 'B' msg = `o efeito gravado` ).
    cl_abap_unit_assert=>assert_true( act = est( 'P01' )-ligada msg = `mudar o efeito nao desliga` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P01' iv_acao = 'EFEITO' ) msg = `o rastro diz EFEITO` ).
    cl_abap_unit_assert=>assert_equals( act = regra( is_cat = cat( ) iv_id = `P01` )-efeito exp = `B` msg = `o catalogo ve o B` ).
  ENDMETHOD.

  METHOD efeito_recusa.
    recusa( iv_resposta = zcl_aig_rg_api=>efeito( `{"regra":"L00","efeito":"B"}` ) iv_trecho = `L00` ).
    recusa( iv_resposta = zcl_aig_rg_api=>efeito( `{"regra":"P01","efeito":"BA"}` ) iv_trecho = `P01` ).
    recusa( iv_resposta = zcl_aig_rg_api=>efeito( `{"regra":"P01"}` ) iv_trecho = `P01` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'L00' ) msg = `a L00 nao ganha estado` ).
    cl_abap_unit_assert=>assert_equals( act = est( 'P01' )-efeito exp = 'A' msg = `a P01 segue com A` ).
  ENDMETHOD.


  METHOD parametros_da_empresa.
    aceita( iv_resposta = zcl_aig_rg_api=>parametros(
              `{"regra":"P03","params":[{"param":"limite","valor":" 250 "},{"param":"INICIO","valor":"07:30"}]}` )
            iv_onde = `parametros da P03` ).
    DATA(ls_e) = est( 'P03' ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_e-parametros exp = `*LIMITE=250*` msg = `o limite da empresa` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_e-parametros exp = `*INICIO=073000*` msg = `a hora vira HHMMSS` ).
    cl_abap_unit_assert=>assert_false( act = ls_e-ligada msg = `mudar parametro nao liga` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P03' iv_acao = 'PARAMETROS' ) msg = `o rastro diz PARAMETROS` ).
    DATA(ls_p03) = regra( is_cat = cat( ) iv_id = `P03` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p03-params[ param = `LIMITE` ]-valor exp = `250` msg = `o valor da empresa` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p03-params[ param = `LIMITE` ]-recomendado exp = `100` msg = `o recomendado segue a vista` ).
  ENDMETHOD.

  METHOD parametros_recusa.
    recusa( iv_resposta = zcl_aig_rg_api=>parametros( `{"regra":"P03","params":[{"param":"LIMITE","valor":"abc"}]}` )
            iv_trecho = `Linhas por chamada` ).
    recusa( iv_resposta = zcl_aig_rg_api=>parametros( `{"regra":"P03","params":[{"param":"NADA","valor":"1"}]}` )
            iv_trecho = `NADA` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'P03' ) msg = `a recusa nao grava estado` ).
  ENDMETHOD.

  METHOD excecao_com_validade.
    DATA(lv_ate) = CONV d( sy-datum + 30 ).
    DATA(lv) = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"ag-dois","motivo":"piloto do RH","validoAte":"` &&
                                        |{ lv_ate DATE = ISO }| && `"}` ).
    aceita( iv_resposta = lv iv_onde = `excecao da P03` ).
    SELECT SINGLE * FROM zaig_rg_exc WHERE regra_id = 'P03' AND agente_id = 'AG-DOIS' INTO @DATA(ls_x).
    cl_abap_unit_assert=>assert_subrc( exp = 0 msg = `a excecao gravada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_x-valido_ate exp = lv_ate msg = `a validade` ).
    cl_abap_unit_assert=>assert_equals( act = ls_x-criado_por exp = sy-uname msg = `quem criou` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P03' iv_acao = 'EXCECAO' ) msg = `o rastro diz EXCECAO` ).
    " A regra do log: a excecao e de um usuario SAP
    DATA lt_us TYPE STANDARD TABLE OF usr02 WITH EMPTY KEY.
    lt_us = VALUE #( ( mandt = sy-mandt bname = sy-uname ustyp = 'B' ) ).
    go_env->insert_test_data( lt_us ).
    aceita( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"L00","agente":"` && sy-uname && `","motivo":"o proprio Basis","validoAte":"` &&
                                                   |{ lv_ate DATE = ISO }| && `"}` )
            iv_onde = `excecao de usuario na L00` ).
    " Retirar
    aceita( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-DOIS","remover":true}` ) iv_onde = `retirar` ).
    SELECT COUNT(*) FROM zaig_rg_exc WHERE regra_id = 'P03' INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 0 msg = `a excecao saiu` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'P03' iv_acao = 'EXCECAO_FIM' ) msg = `o rastro diz EXCECAO_FIM` ).
  ENDMETHOD.

  METHOD excecao_recusa.
    DATA(lv_ok)    = |{ CONV d( sy-datum + 30 ) DATE = ISO }|.
    DATA(lv_longe) = |{ CONV d( sy-datum + 400 ) DATE = ISO }|.
    DATA(lv_ontem) = |{ CONV d( sy-datum - 1 ) DATE = ISO }|.
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-DOIS","motivo":" ","validoAte":"` && lv_ok && `"}` )
            iv_trecho = `motivo` ).
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-DOIS","motivo":"x","validoAte":"` && lv_longe && `"}` )
            iv_trecho = `validade` ).
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-DOIS","motivo":"x","validoAte":"` && lv_ontem && `"}` )
            iv_trecho = `validade` ).
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-DOIS","motivo":"x"}` )
            iv_trecho = `validade` ).
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"P03","agente":"AG-NADA","motivo":"x","validoAte":"` && lv_ok && `"}` )
            iv_trecho = `AG-NADA` ).
    recusa( iv_resposta = zcl_aig_rg_api=>excecao( `{"regra":"L00","agente":"NINGUEM_X","motivo":"x","validoAte":"` && lv_ok && `"}` )
            iv_trecho = `NINGUEM_X` ).
    SELECT COUNT(*) FROM zaig_rg_exc INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 2 msg = `so as 2 excecoes do inicio` ).
  ENDMETHOD.

  METHOD modelo_ativa_e_desativa.
    " A P03 com estado desligada: o modelo a liga; a P02 (em breve) fica de fora
    DATA lt_est TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    lt_est = VALUE #( ( regra_id = 'P03' ligada = ' ' ) ).
    go_env->insert_test_data( lt_est ).
    DATA(lv) = zcl_aig_rg_api=>modelo( `{"modelo":"m-unit","ativar":true}` ).
    aceita( iv_resposta = lv iv_onde = `ativar o modelo` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*1 regras ligadas; 1 chegam em breve*` msg = `a conta do modelo` ).
    cl_abap_unit_assert=>assert_true( act = est( 'P03' )-ligada msg = `P03 ligada pelo modelo` ).
    SELECT SINGLE ativo, ativado_por FROM zaig_modelo_est WHERE modelo_id = 'M-UNIT' INTO @DATA(ls_m).
    cl_abap_unit_assert=>assert_equals( act = ls_m-ativo exp = 'X' msg = `o modelo ativo` ).
    cl_abap_unit_assert=>assert_equals( act = ls_m-ativado_por exp = sy-uname msg = `quem ativou` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_modelo = 'M-UNIT' iv_acao = 'MODELO_ATIVO' ) msg = `o rastro do modelo` ).
    " Desativar desliga so o que nenhum outro modelo ativo pede: a P03 fica (o M-OUTRO pede); a P01 e a P02 desligam
    lv = zcl_aig_rg_api=>modelo( `{"modelo":"M-UNIT","ativar":false}` ).
    aceita( iv_resposta = lv iv_onde = `desativar o modelo` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*2 regras desligadas*` msg = `a P01 e a P02 desligam` ).
    cl_abap_unit_assert=>assert_false( act = est( 'P01' )-ligada msg = `P01 desligada` ).
    cl_abap_unit_assert=>assert_false( act = est( 'P02' )-ligada msg = `P02 (estado ligada, em breve) desligada` ).
    cl_abap_unit_assert=>assert_true( act = est( 'P03' )-ligada msg = `P03 fica, o outro modelo ativo pede` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_modelo = 'M-UNIT' iv_acao = 'MODELO_INATIVO' ) msg = `o rastro do modelo` ).
  ENDMETHOD.


  METHOD modelo_recusa.
    recusa( iv_resposta = zcl_aig_rg_api=>modelo( `{"modelo":"M-NADA","ativar":true}` ) iv_trecho = `M-NADA` ).
    SELECT COUNT(*) FROM zaig_rg_log INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 0 msg = `sem rastro` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'P03' ) msg = `nada ligado` ).
  ENDMETHOD.

  METHOD montar_frase_e_contagem.
    " Uma funcao: as 3 leituras de RH de hoje (2 IAs), a frase em linguagem de negocio
    DATA(ls) = montar( `{"funcao1":"ler_rh"}` ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = |montar: { ls-mensagem }| ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frase exp = `*qualquer IA faz "Ler dado de RH"*barra a chamada*` msg = ls-frase ).
    cl_abap_unit_assert=>assert_equals( act = ls-pegaria exp = 3 msg = `3 leituras de RH` ).
    cl_abap_unit_assert=>assert_equals( act = ls-agentes exp = 2 msg = `de 2 IAs` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-exemplos ) exp = 3 msg = `os exemplos` ).
    " O efeito alertar na frase; a IA e o horario no contexto
    ls = montar( `{"funcao1":"LER_RH","efeito":"A","agente":"ag-dois"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frase exp = `*a IA AG-DOIS*deixa passar*` msg = ls-frase ).
    cl_abap_unit_assert=>assert_equals( act = ls-pegaria exp = 1 msg = `so a do AG-DOIS` ).
    ls = montar( `{"funcao1":"LER_RH","horaDe":"09:00","horaAte":"10:45"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frase exp = `*entre 09h00 e 10h45*` msg = ls-frase ).
    cl_abap_unit_assert=>assert_equals( act = ls-pegaria exp = 1 msg = `so a das 10h` ).
    " A combinacao: a chamada faz uma das duas e a IA fez as duas no mesmo dia (so o AG-UNIT)
    ls = montar( `{"funcao1":"LER_RH","funcao2":"LER_CADASTRO"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frase exp = `*no mesmo dia*` msg = ls-frase ).
    cl_abap_unit_assert=>assert_equals( act = ls-pegaria exp = 3 msg = `as 3 chamadas do AG-UNIT` ).
    cl_abap_unit_assert=>assert_equals( act = ls-agentes exp = 1 msg = `so o AG-UNIT fez as duas` ).
    " Montar nao grava nada
    SELECT COUNT(*) FROM zaig_rg_emp INTO @DATA(lv_emp).
    SELECT COUNT(*) FROM zaig_rg_log INTO @DATA(lv_log).
    SELECT COUNT(*) FROM zaig_rg_est INTO @DATA(lv_est).
    cl_abap_unit_assert=>assert_equals( act = lv_emp exp = 0 msg = `nenhuma regra criada` ).
    cl_abap_unit_assert=>assert_equals( act = lv_log exp = 0 msg = `nenhum rastro` ).
    cl_abap_unit_assert=>assert_equals( act = lv_est exp = 2 msg = `o estado como estava` ).
  ENDMETHOD.

  METHOD montar_recusa.
    DATA(ls) = montar( `{"agente":"AG-UNIT"}` ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `sem funcao nao monta` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `Escolha*` msg = ls-mensagem ).
    " Fora do sistema: a frase sai, mas a regra nao pegaria nada aqui (e o montar diz por que)
    ls = montar( `{"funcao1":"LER_RH","sistema":"prd"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frase exp = `*no PRD*` msg = ls-frase ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*DEV*` msg = ls-mensagem ).
    cl_abap_unit_assert=>assert_equals( act = ls-pegaria exp = 0 msg = `nao pegaria nada aqui` ).
  ENDMETHOD.

  METHOD criar_regra_da_empresa.
    DATA(lv) = zcl_aig_rg_api=>criar( `{"titulo":"RH de madrugada","porque":"ninguem trabalha a noite","funcao1":"ler_rh",` &&
                                      `"horaDe":"22:00","horaAte":"06:00","efeito":"A"}` ).
    aceita( iv_resposta = lv iv_onde = `criar` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"regra":"E01"*` msg = `o primeiro ID da empresa` ).
    SELECT SINGLE * FROM zaig_rg_emp WHERE regra_id = 'E01' INTO @DATA(ls_e).
    cl_abap_unit_assert=>assert_subrc( exp = 0 msg = `a regra gravada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_e-funcao1 exp = 'LER_RH' msg = `a funcao` ).
    cl_abap_unit_assert=>assert_equals( act = ls_e-cond_hora_de exp = '220000' msg = `o horario` ).
    cl_abap_unit_assert=>assert_equals( act = ls_e-criado_por exp = sy-uname msg = `quem criou` ).
    cl_abap_unit_assert=>assert_true( act = est( 'E01' )-ligada msg = `nasce ligada` ).
    cl_abap_unit_assert=>assert_equals( act = est( 'E01' )-efeito exp = 'A' msg = `com o efeito pedido` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'E01' iv_acao = 'CRIOU' ) msg = `o rastro diz CRIOU` ).
    " No catalogo, no grupo da empresa, com a frase (nunca o nome de uma tabela)
    DATA(ls_r) = regra( is_cat = cat( ) iv_id = `E01` ).
    cl_abap_unit_assert=>assert_equals( act = ls_r-grupo exp = `EMPRESA` msg = `o grupo da empresa` ).
    cl_abap_unit_assert=>assert_true( act = ls_r-empresa msg = `da empresa` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_r-condicao exp = `*entre 22h00 e 06h00*deixa passar*` msg = ls_r-condicao ).
    " A segunda ganha o proximo ID
    lv = zcl_aig_rg_api=>criar( `{"titulo":"Segunda","funcao2":"LER_CADASTRO"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"regra":"E02"*` msg = lv ).
    SELECT SINGLE funcao1, funcao2 FROM zaig_rg_emp WHERE regra_id = 'E02' INTO @DATA(ls_e2).
    cl_abap_unit_assert=>assert_equals( act = ls_e2-funcao1 exp = 'LER_CADASTRO' msg = `a funcao so na 2a vira a 1a` ).
    cl_abap_unit_assert=>assert_equals( act = est( 'E02' )-efeito exp = 'B' msg = `sem efeito: barra` ).
  ENDMETHOD.


  METHOD criar_recusa.
    recusa( iv_resposta = zcl_aig_rg_api=>criar( `{"titulo":" ","funcao1":"LER_RH"}` ) iv_trecho = `nome` ).
    recusa( iv_resposta = zcl_aig_rg_api=>criar( `{"titulo":"Sem funcao"}` ) iv_trecho = `Escolha` ).
    recusa( iv_resposta = zcl_aig_rg_api=>criar( `{"titulo":"Funcao falsa","funcao1":"NAO_EXISTE"}` ) iv_trecho = `NAO_EXISTE` ).
    SELECT COUNT(*) FROM zaig_rg_emp INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 0 msg = `nada criado` ).
  ENDMETHOD.

  METHOD apagar_regra_da_empresa.
    zcl_aig_rg_api=>criar( `{"titulo":"Para apagar","funcao1":"LER_RH"}` ).
    DATA lt_x TYPE STANDARD TABLE OF zaig_rg_exc WITH EMPTY KEY.
    lt_x = VALUE #( ( regra_id = 'E01' agente_id = 'AG-UNIT' motivo = 'x' valido_ate = sy-datum + 5 ) ).
    go_env->insert_test_data( lt_x ).
    aceita( iv_resposta = zcl_aig_rg_api=>apagar( `{"regra":"e01"}` ) iv_onde = `apagar a E01` ).
    SELECT COUNT(*) FROM zaig_rg_emp WHERE regra_id = 'E01' INTO @DATA(lv_emp).
    SELECT COUNT(*) FROM zaig_rg_exc WHERE regra_id = 'E01' INTO @DATA(lv_exc).
    cl_abap_unit_assert=>assert_equals( act = lv_emp exp = 0 msg = `a regra saiu` ).
    cl_abap_unit_assert=>assert_equals( act = lv_exc exp = 0 msg = `a excecao dela saiu` ).
    cl_abap_unit_assert=>assert_initial( act = est( 'E01' ) msg = `o estado dela saiu` ).
    cl_abap_unit_assert=>assert_true( act = no_log( iv_regra = 'E01' iv_acao = 'APAGOU' ) msg = `o rastro diz APAGOU` ).
  ENDMETHOD.

  METHOD apagar_recusa_catalogo.
    recusa( iv_resposta = zcl_aig_rg_api=>apagar( `{"regra":"P01"}` ) iv_trecho = `se desliga` ).
    SELECT COUNT(*) FROM zaig_regra WHERE regra_id = 'P01' INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 1 msg = `a do catalogo fica` ).
    cl_abap_unit_assert=>assert_true( act = est( 'P01' )-ligada msg = `e o estado dela tambem` ).
    SELECT COUNT(*) FROM zaig_rg_exc WHERE regra_id = 'P01' INTO @DATA(lv_x).
    cl_abap_unit_assert=>assert_equals( act = lv_x exp = 2 msg = `e as excecoes` ).
  ENDMETHOD.

  METHOD rastro_das_mudancas.
    zcl_aig_rg_api=>ligar( `{"regra":"P01","ligada":false}` ).
    zcl_aig_rg_api=>efeito( `{"regra":"P01","efeito":"B"}` ).
    DATA ls TYPE ty_quebras.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_rg_api=>quebras( `p01` ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ls ).
    cl_abap_unit_assert=>assert_equals( act = ls-regra exp = `P01` msg = `a regra` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-quebras ) exp = 2 msg = `as quebras com o ID antigo e o de hoje` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-historico ) exp = 2 msg = `as 2 mudancas no rastro` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-historico[ acao = `DESLIGOU` usuario = CONV string( sy-uname ) ] ) )
                                      msg = `quem desligou` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-historico[ acao = `EFEITO` ] ) ) msg = `o efeito` ).
    " O ID antigo leva a regra de hoje
    CLEAR ls.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_rg_api=>quebras( `R01` ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ls ).
    cl_abap_unit_assert=>assert_equals( act = ls-regra exp = `P01` msg = `R01 e a P01 de hoje` ).
  ENDMETHOD.

  METHOD rastro_vazio.
    " A regra sem quebra e sem mudanca: nada a mostrar (e a recusa de outra regra nao entra no rastro dela)
    zcl_aig_rg_api=>ligar( `{"regra":"P02","ligada":true}` ).
    DATA ls TYPE ty_quebras.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_rg_api=>quebras( `P03` ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ls ).
    cl_abap_unit_assert=>assert_initial( act = ls-quebras msg = `sem quebras` ).
    cl_abap_unit_assert=>assert_initial( act = ls-historico msg = `sem rastro` ).
  ENDMETHOD.
ENDCLASS.

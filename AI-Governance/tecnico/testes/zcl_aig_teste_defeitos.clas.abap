"! @testing ZCL_AIG_RG_API
"! @testing ZCL_AIG_GR_API
"! @testing ZCL_AIG_INV_ANOMALIA
"! @testing ZCL_AIG_MON_API
CLASS zcl_aig_teste_defeitos DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes dos defeitos conhecidos do AI Governance for SAP, 25/11/2026: um teste por defeito real do produto.
* ATENCAO: estes testes ficam VERMELHOS ate o codigo ser corrigido. Cada um prova o defeito; passa a verde
* quando a correcao entrar. A linha citada em cada mensagem e a do fonte ativo no S/4 nesta data.
*   d01: o criar passa iv_mudar = LE ao gravar_estado, que so reconhece L e E: o rastro diz PARAMETROS.
*   d02: o efeito aceita uma regra que nao existe e grava o estado dela (o ligar recusa o mesmo caso).
*   d03: ativar um modelo le o estado com SELECT SINGLE sem limpar a variavel: a regra sem estado herda o da
*        anterior e nao e ligada.
*   d04: o simulador de politica exige de <= agora <= ate: a faixa que vira a meia-noite barra o que a porta passa.
*   d05: o gatilho de volume conta todo metodo, e nao so o tools/call (mais o aperto de mao barrado).
*   d06: a serie do Monitor soma a chamada com erro as permitidas; o cartao conta so a permitida.
* Nada toca o banco real: todas as tabelas e views lidas ou gravadas sao dubles (ABAP SQL test double).
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_num,
             chave TYPE string,
             valor TYPE i,
           END OF ty_num,
           BEGIN OF ty_pt,
             rotulo     TYPE string,
             permitidas TYPE i,
             barradas   TYPE i,
             fora       TYPE i,
           END OF ty_pt,
           BEGIN OF ty_resumo,
             numeros TYPE STANDARD TABLE OF ty_num WITH EMPTY KEY,
             serie   TYPE STANDARD TABLE OF ty_pt WITH EMPTY KEY,
           END OF ty_resumo.
    CONSTANTS c_dia TYPE d VALUE '20261118'.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    DATA mt_ch TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS ch
      IMPORTING iv_dia       TYPE d DEFAULT c_dia
                iv_hora      TYPE t
                iv_agente    TYPE csequence OPTIONAL
                iv_metodo    TYPE csequence DEFAULT `tools/call`
                iv_ferramenta TYPE csequence OPTIONAL
                iv_alvo      TYPE csequence OPTIONAL
                iv_resultado TYPE c
                iv_vezes     TYPE i DEFAULT 1.
    METHODS est
      IMPORTING iv_id     TYPE zaig_rg_est-regra_id
      RETURNING VALUE(rs) TYPE zaig_rg_est.
    METHODS d01_criar_registra_ligou            FOR TESTING.
    METHODS d02_efeito_recusa_inexistente FOR TESTING.
    METHODS d03_modelo_liga_sem_estado    FOR TESTING.
    METHODS d04_simulador_meia_noite            FOR TESTING.
    METHODS d05_anomalia_so_tools_call    FOR TESTING.
    METHODS d06_serie_do_monitor_sem_erros      FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_defeitos IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_EXC' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_LOG' )
      ( 'ZAIG_RG_MODELO' ) ( 'ZAIG_MODELO_EST' ) ( 'ZAIG_MODELO_RG' ) ( 'ZAIG_RG_DEPARA' ) ( 'ZAIG_RX_I_ACHN' )
      ( 'ZAIG_AGENTE' ) ( 'ZAIG_CHAMADA' ) ( 'ZAIG_FORA' ) ( 'ZAIG_FERRAM' ) ( 'ZAIG_PERF_FUN' )
      ( 'ZAIG_FUNCAO' ) ( 'ZAIG_CATEG' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' )
      ( 'ZAIG_PERFIL' ) ( 'ZAIG_PERMIS' ) ( 'ZAIG_PERFIL_D' ) ( 'ZAIG_CONFIG' )
      ( 'ZAIG_AG_RELAT' ) ( 'ZAIG_AG_FILA' ) ( 'ZAIG_RX_ACHADO' ) ( 'ZAIG_RX_I_CASO' ) ( 'ZI_AIG_RX_ACHADOS' )
      ( 'USR02' ) ( 'TVARVC' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lt_ag    TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    DATA lt_tv    TYPE STANDARD TABLE OF tvarvc WITH EMPTY KEY.
    DATA lt_cache TYPE STANDARD TABLE OF zaig_cat_cache WITH EMPTY KEY.
    DATA lv_agora TYPE timestampl.
    go_env->clear_doubles( ).
    " O de/para fica guardado na classe do catalogo: cada teste le o do duble
    zcl_aig_catalogo=>limpar( ).
    CLEAR mt_ch.
    GET TIME STAMP FIELD lv_agora.
    lt_ag = VALUE #( ( agente_id = 'AG-UM' nome = 'Agente Um' usuario = 'ZUSR1' estado = 'A' ) ).
    lt_tv = VALUE #( ( mandt = sy-mandt name = 'ZAIG_SISTEMA' type = 'P' numb = '0000' low = 'DEV' ) ).
    " A categoria do alvo vem do cache (calculada agora), para nao depender do dicionario
    lt_cache = VALUE #( criterio = 'EXCECAO' texto = 'teste' calculado_em = lv_agora
      ( objeto = 'T001' categoria = 'CODIGO' ) ).
    go_env->insert_test_data( lt_ag ).
    go_env->insert_test_data( lt_tv ).
    go_env->insert_test_data( lt_cache ).
    DATA(lt_fun) = zcl_aig_funcao=>fabrica( ).
    go_env->insert_test_data( lt_fun ).
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
  ENDMETHOD.

  METHOD ch.
    DO iv_vezes TIMES.
      DATA ls TYPE zaig_chamada.
      DATA lv_x TYPE x LENGTH 16.
      CLEAR ls.
      lv_x = |{ lines( mt_ch ) + 1 WIDTH = 32 ALIGN = RIGHT PAD = '0' }|.
      ls-id = lv_x.
      ls-dia = iv_dia.
      ls-hora = iv_hora.
      ls-carimbo = |{ iv_dia }{ iv_hora }|.
      ls-agente_id = iv_agente.
      ls-metodo = iv_metodo.
      ls-ferramenta = iv_ferramenta.
      ls-alvo = iv_alvo.
      ls-resultado = iv_resultado.
      APPEND ls TO mt_ch.
    ENDDO.
  ENDMETHOD.

  METHOD est.
    SELECT SINGLE * FROM zaig_rg_est WHERE regra_id = @iv_id INTO @rs.
  ENDMETHOD.

  METHOD d01_criar_registra_ligou.
    " A regra da empresa nasce ligada: o rastro tem de dizer LIGOU, como no ligar
    DATA(lv) = zcl_aig_rg_api=>criar( `{"titulo":"RH de madrugada","funcao1":"LER_RH","efeito":"A"}` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"regra":"E01"*` msg = |montagem: o criar devia aceitar e voltou { lv }| ).
    cl_abap_unit_assert=>assert_true( act = est( 'E01' )-ligada msg = `montagem: a E01 nasce ligada no estado` ).
    SELECT acao FROM zaig_rg_log WHERE regra_id = 'E01' AND acao <> 'CRIOU' INTO TABLE @DATA(lt_acao).
    DATA(lv_acoes) = REDUCE string( INIT a = `` FOR l IN lt_acao NEXT a = a && | { l-acao }| ).
    cl_abap_unit_assert=>assert_true(
      act = xsdbool( line_exists( lt_acao[ acao = 'LIGOU' ] ) )
      msg = |DEFEITO d01: ligada ao nascer entrou no rastro como{ lv_acoes }, e nao LIGOU. | &&
            |ZCL_AIG_RG_API, criar linha 936 passa iv_mudar = LE; gravar_estado linhas 315 a 317 so reconhecem L e E| ).
  ENDMETHOD.

  METHOD d02_efeito_recusa_inexistente.
    " A X99 nao existe no catalogo, nem na empresa, nem por codigo: o efeito tem de recusar, como o ligar
    DATA(lv) = zcl_aig_rg_api=>efeito( `{"regra":"X99","efeito":"B"}` ).
    DATA(ls_e) = est( 'X99' ).
    cl_abap_unit_assert=>assert_initial(
      act = ls_e
      msg = |DEFEITO d02: o efeito gravou na ZAIG_RG_EST a regra X99, que nao existe (resposta { lv }). | &&
            |ZCL_AIG_RG_API, efeito linhas 614 a 617: sem a regra no catalogo vale BA, e a linha 622 grava| ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"ok":false*`
                                         msg = |DEFEITO d02: o efeito aceitou a regra X99, que nao existe: { lv }| ).
  ENDMETHOD.

  METHOD d03_modelo_liga_sem_estado.
    " O modelo pede a P01 (ja ligada) e a P09 (sem linha na ZAIG_RG_EST): ativar o modelo liga a P09
    DATA lt_regra TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_est   TYPE STANDARD TABLE OF zaig_rg_est WITH EMPTY KEY.
    DATA lt_mod   TYPE STANDARD TABLE OF zaig_rg_modelo WITH EMPTY KEY.
    DATA lt_mrg   TYPE STANDARD TABLE OF zaig_modelo_rg WITH EMPTY KEY.
    lt_regra = VALUE #( vigia = 'P' efeito_padrao = 'B' efeitos = 'BA' disponivel = 'X'
      ( regra_id = 'P01' grupo = 'IDENTIDADE' ordem = 1 titulo = 'Toda IA tem dono' )
      ( regra_id = 'P09' grupo = 'DADO' ordem = 2 titulo = 'Regra sem estado' ) ).
    lt_est = VALUE #( ( regra_id = 'P01' ligada = 'X' efeito = 'B' ) ).
    lt_mod = VALUE #( ( modelo_id = 'M-DEF' ordem = 1 titulo = 'Modelo do defeito' ativo = ' ' ) ).
    lt_mrg = VALUE #( ( modelo_id = 'M-DEF' regra_id = 'P01' ) ( modelo_id = 'M-DEF' regra_id = 'P09' ) ).
    go_env->insert_test_data( lt_regra ).
    go_env->insert_test_data( lt_est ).
    go_env->insert_test_data( lt_mod ).
    go_env->insert_test_data( lt_mrg ).
    DATA(lv) = zcl_aig_rg_api=>modelo( `{"modelo":"M-DEF","ativar":true}` ).
    cl_abap_unit_assert=>assert_char_cp( act = lv exp = `*"ok":true*` msg = |montagem: o modelo devia ativar e voltou { lv }| ).
    cl_abap_unit_assert=>assert_true(
      act = est( 'P09' )-ligada
      msg = |DEFEITO d03: a P09, sem linha na ZAIG_RG_EST, nao foi ligada pelo modelo ({ lv }). | &&
            |ZCL_AIG_RG_API, modelo linhas 726 e 727: o SELECT SINGLE INTO lv_lig nao limpa a variavel e a P09 herda o X da P01| ).
  ENDMETHOD.

  METHOD d04_simulador_meia_noite.
    " A faixa das 23:59 as 23:58 vira a meia-noite e cobre o dia inteiro menos um minuto: a porta deixa passar
    DATA ls TYPE zcl_aig_gr_api=>ty_sim_out.
    /ui2/cl_json=>deserialize(
      EXPORTING json = zcl_aig_gr_api=>simular(
                  `{"politica":{"nome":"Virada","funcoes":["LER_CONFIG"],"horaDe":"23:59","horaAte":"23:58",` &&
                  `"permissoes":[{"ferramenta":"sap_ler_tabela"}]},"ferramenta":"sap_ler_tabela","alvo":"T001","campos":""}` )
                pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      CHANGING data = ls ).
    IF sy-uzeit > '235800' AND sy-uzeit < '235900'.
      RETURN.
    ENDIF.
    cl_abap_unit_assert=>assert_true(
      act = ls-passaria
      msg = |DEFEITO d04: o simulador barrou com { ls-motivo } ({ ls-texto }). | &&
            |ZCL_AIG_GR_API, simular_politica linhas 873 e 874 exigem de <= agora <= ate; a porta (ZCL_AIG_PORTA) aceita a faixa que vira a meia-noite| ).
  ENDMETHOD.

  METHOD d05_anomalia_so_tools_call.
    " So aperto de mao permitido: 40 initialize e 40 tools/list hoje, nenhum tools/call. Pela regra unica de
    " chamada (tools/call e, do aperto de mao, so o barrado), o AG-UM tem 0 chamadas e o alerta nao dispara
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-UM` iv_metodo = `initialize` iv_resultado = 'P' iv_vezes = 40 ).
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-UM` iv_metodo = `tools/list` iv_resultado = 'P' iv_vezes = 40 ).
    go_env->insert_test_data( mt_ch ).
    DATA(lt) = zcl_aig_inv_anomalia=>rodar( iv_investigar = abap_false ).
    DATA(ls) = VALUE zcl_aig_inv_anomalia=>ty_alerta( lt[ tipo = `AGENTE` sujeito = `AG-UM` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_initial(
      act = ls
      msg = |DEFEITO d05: Uso acima do normal disparou para o AG-UM com { ls-atual } chamadas, todas initialize e tools/list permitidos. | &&
            |ZCL_AIG_INV_ANOMALIA, rodar linhas 62 a 65: COUNT(*) na ZAIG_CHAMADA sem metodo = tools/call OR resultado = B| ).
  ENDMETHOD.

  METHOD d06_serie_do_monitor_sem_erros.
    " No dia: 2 permitidas (10h) e 1 com erro (12h). O cartao diz 2 permitidas; a serie tem de somar as mesmas 2
    ch( iv_hora = '100000' iv_agente = `AG-UM` iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` iv_resultado = 'P' iv_vezes = 2 ).
    ch( iv_hora = '120000' iv_agente = `AG-UM` iv_ferramenta = `sap_ler_tabela` iv_alvo = `MARA` iv_resultado = 'E' ).
    go_env->insert_test_data( mt_ch ).
    DATA ls TYPE ty_resumo.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_mon_api=>resumo( iv_de = c_dia iv_ate = c_dia )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = ls ).
    DATA(lv_cartao) = VALUE i( ls-numeros[ chave = `permitidas` ]-valor OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = lv_cartao exp = 2 msg = `montagem: o cartao conta as 2 permitidas` ).
    DATA(lv_serie) = REDUCE i( INIT n = 0 FOR p IN ls-serie NEXT n = n + p-permitidas ).
    cl_abap_unit_assert=>assert_equals(
      act = lv_serie exp = lv_cartao
      msg = |DEFEITO d06: a serie soma { lv_serie } permitidas e o cartao diz { lv_cartao }: a chamada com erro (E) entrou na serie. | &&
            |ZCL_AIG_MON_API, resumo linhas 276 a 280 (por hora) e 297 a 301 (por dia): o ELSE soma tudo que nao e B| ).
  ENDMETHOD.
ENDCLASS.

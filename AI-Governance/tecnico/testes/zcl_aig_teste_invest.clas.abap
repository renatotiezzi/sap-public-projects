"! @testing ZCL_AIG_INV_HTTP
"! @testing ZCL_AIG_INV_TEMA
"! @testing ZCL_AIG_INV_ANOMALIA
CLASS zcl_aig_teste_invest DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes da Investigacao, 25/11/2026: o que o gerente ve no app (ZCL_AIG_INV_HTTP, quem e dias), a regra fixa
* que tira a foto (ZCL_AIG_INV_TEMA) e o gatilho de uso anormal (ZCL_AIG_INV_ANOMALIA, sem investigar).
*   A regra unica de chamada (docs/AUDITORIA_DOS_NUMEROS.md): conta o tools/call e, do aperto de mao, so o
*   que a porta barrou. O risco, as barradas, as tabelas sensiveis, o fora do horario e o caso vazio.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
* Nada toca o banco real: as tabelas sao dubles (ABAP SQL test double); a categoria de cada tabela vem do
* duble do cache de categorias (ZAIG_CAT_CACHE), para o teste nao depender do dicionario.
* Sem teste aqui: o atualizar (chama o investigar e da COMMIT) e o handler HTTP; o investigar de um usuario SAP
* (le o dossie do log de auditoria real); o rodar com investigar (poe na fila do Investigador); o agendar (job).
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_q,
             tipo        TYPE string,
             sujeito     TYPE string,
             nome        TYPE string,
             dono        TYPE string,
             investigado TYPE abap_bool,
             risco       TYPE i,
             alerta      TYPE abap_bool,
             temas       TYPE i,
             chamadas    TYPE i,
             barradas    TYPE i,
             sensiveis   TYPE i,
             objetos     TYPE i,
           END OF ty_q,
           BEGIN OF ty_quem,
             ok   TYPE abap_bool,
             quem TYPE STANDARD TABLE OF ty_q WITH EMPTY KEY,
           END OF ty_quem,
           BEGIN OF ty_barr,
             ferramenta TYPE string,
             alvo       TYPE string,
             motivo     TYPE string,
             hora       TYPE string,
           END OF ty_barr,
           BEGIN OF ty_dia,
             dia        TYPE string,
             chamadas   TYPE i,
             permitidas TYPE i,
             barradas   TYPE i,
             fora       TYPE i,
             leu        TYPE string_table,
             barr       TYPE STANDARD TABLE OF ty_barr WITH EMPTY KEY,
           END OF ty_dia,
           BEGIN OF ty_tab,
             nome     TYPE string,
             porque   TYPE string,
             sensivel TYPE abap_bool,
             vezes    TYPE i,
           END OF ty_tab,
           BEGIN OF ty_dias,
             ok      TYPE abap_bool,
             de      TYPE string,
             ate     TYPE string,
             dias    TYPE STANDARD TABLE OF ty_dia WITH EMPTY KEY,
             tabelas TYPE STANDARD TABLE OF ty_tab WITH EMPTY KEY,
           END OF ty_dias.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    DATA mt_ch TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS ch
      IMPORTING iv_dia       TYPE d
                iv_hora      TYPE t DEFAULT '100000'
                iv_agente    TYPE csequence OPTIONAL
                iv_usuario   TYPE csequence OPTIONAL
                iv_metodo    TYPE csequence DEFAULT `tools/call`
                iv_ferramenta TYPE csequence DEFAULT `sap_ler_tabela`
                iv_alvo      TYPE csequence OPTIONAL
                iv_resultado TYPE c DEFAULT 'P'
                iv_motivo    TYPE csequence OPTIONAL
                iv_vezes     TYPE i DEFAULT 1.
    METHODS gravar.
    METHODS trab
      IMPORTING iv_tipo TYPE csequence iv_sujeito TYPE csequence iv_origem TYPE csequence DEFAULT `REGRA`
                iv_risco TYPE i DEFAULT 1 iv_chamadas TYPE i DEFAULT 0 iv_de TYPE d iv_ate TYPE d.
    METHODS ler_quem RETURNING VALUE(rs) TYPE ty_quem.
    METHODS ler_dias IMPORTING iv_tipo TYPE string iv_sujeito TYPE string RETURNING VALUE(rs) TYPE ty_dias.
    METHODS dia_de IMPORTING is TYPE ty_dias iv TYPE d RETURNING VALUE(rs) TYPE ty_dia.
    METHODS quem_regra_unica         FOR TESTING.
    METHODS quem_foto_e_alerta       FOR TESTING.
    METHODS quem_vazio               FOR TESTING.
    METHODS dias_contas              FOR TESTING.
    METHODS dias_tabela_sensivel     FOR TESTING.
    METHODS dias_vazio               FOR TESTING.
    METHODS tema_porta_mcp           FOR TESTING.
    METHODS tema_nada                FOR TESTING.
    METHODS tema_textos              FOR TESTING.
    METHODS tema_sujeito_do_objeto   FOR TESTING.
    METHODS anomalia_volume          FOR TESTING.
    METHODS anomalia_tabela_sensivel FOR TESTING.
    METHODS anomalia_usuario         FOR TESTING.
    METHODS anomalia_vazio           FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_invest IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_CHAMADA' ) ( 'ZAIG_AGENTE' ) ( 'ZAIG_INV_TRAB' ) ( 'ZAIG_INV_EVID' ) ( 'ZAIG_MON_ATIV' )
      ( 'ZAIG_RX_ACHADO' ) ( 'ZAIG_RX_I_CASO' ) ( 'ZI_AIG_RX_ACHADOS' ) ( 'ZAIG_AG_FILA' )
      ( 'USR21' ) ( 'ADRP' ) ( 'E070' ) ( 'E071' ) ( 'E07T' ) ( 'DD02T' ) ( 'TADIR' ) ( 'TDEVCT' )
      ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CATEG' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' )
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_DEPARA' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
    zcl_aig_catalogo=>limpar( ).
    CLEAR mt_ch.
    " AG-UM e AG-DOIS sem usuario SAP: a investigacao do agente fica so com a porta MCP
    DATA lt_ag TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    lt_ag = VALUE #( ( agente_id = 'AG-UM' nome = 'Agente Um' dono = 'Maria' estado = 'A' )
                     ( agente_id = 'AG-DOIS' nome = 'Agente Dois' dono = 'Joao' estado = 'A' ) ).
    go_env->insert_test_data( lt_ag ).
    " A categoria das tabelas do teste: o cache vale por 7 dias, entao nada e classificado pelo dicionario
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    DATA lt_cc TYPE STANDARD TABLE OF zaig_cat_cache WITH EMPTY KEY.
    lt_cc = VALUE #( ( objeto = 'KNA1' categoria = 'PESSOAL' criterio = 'EXCECAO' texto = 'Cliente' calculado_em = lv_agora )
                     ( objeto = 'USR02' categoria = 'CREDENCIAL' criterio = 'EXCECAO' texto = 'Senha' calculado_em = lv_agora )
                     ( objeto = 'PA0008' categoria = 'RH' criterio = 'EXCECAO' texto = 'Salario' calculado_em = lv_agora )
                     ( objeto = 'T001' categoria = 'CODIGO' criterio = 'EXCECAO' texto = 'Empresa' calculado_em = lv_agora )
                     ( objeto = 'MARA' categoria = 'CADASTRO' criterio = 'EXCECAO' texto = 'Material' calculado_em = lv_agora ) ).
    go_env->insert_test_data( lt_cc ).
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
      ls-usuario = iv_usuario.
      ls-metodo = iv_metodo.
      ls-ferramenta = COND #( WHEN iv_metodo = `tools/call` THEN iv_ferramenta ).
      ls-alvo = iv_alvo.
      ls-resultado = iv_resultado.
      ls-motivo = iv_motivo.
      APPEND ls TO mt_ch.
    ENDDO.
  ENDMETHOD.

  METHOD gravar.
    go_env->insert_test_data( mt_ch ).
  ENDMETHOD.

  METHOD trab.
    DATA lt TYPE STANDARD TABLE OF zaig_inv_trab WITH EMPTY KEY.
    DATA lv_x TYPE x LENGTH 16.
    SELECT COUNT(*) FROM zaig_inv_trab INTO @DATA(lv_n).
    lv_x = |{ lv_n + 900 WIDTH = 32 ALIGN = RIGHT PAD = '0' }|.
    lt = VALUE #( ( id = lv_x sujeito_tipo = iv_tipo sujeito = iv_sujeito origem = iv_origem risco_num = iv_risco
                    chamadas = iv_chamadas de = iv_de ate = iv_ate ) ).
    go_env->insert_test_data( lt ).
  ENDMETHOD.

  METHOD ler_quem.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_inv_http=>quem( )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = rs ).
  ENDMETHOD.

  METHOD ler_dias.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_inv_http=>dias( iv_tipo = iv_tipo iv_sujeito = iv_sujeito )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = rs ).
  ENDMETHOD.

  METHOD dia_de.
    LOOP AT is-dias INTO DATA(ls).
      IF replace( val = ls-dia sub = `-` with = `` occ = 0 ) = CONV string( iv ).
        rs = ls.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD quem_regra_unica.
    " AG-DOIS sem foto: 3 tools/call permitidas, 1 tools/list barrado (conta) e 5 initialize permitidos (nao contam)
    ch( iv_dia = sy-datum iv_agente = `AG-DOIS` iv_vezes = 3 ).
    ch( iv_dia = sy-datum iv_agente = `AG-DOIS` iv_metodo = `tools/list` iv_resultado = 'B' iv_motivo = `AGENTE_SUSPENSO` ).
    ch( iv_dia = sy-datum iv_agente = `AG-DOIS` iv_metodo = `initialize` iv_vezes = 5 ).
    " Mais de 7 dias: fica de fora
    ch( iv_dia = CONV d( sy-datum - 10 ) iv_agente = `AG-DOIS` iv_vezes = 4 ).
    gravar( ).
    DATA(ls) = ler_quem( ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = `ok` ).
    DATA(ls_q) = VALUE ty_q( ls-quem[ tipo = `AGENTE` sujeito = `AG-DOIS` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-chamadas exp = 4 msg = `4 chamadas: tools/call mais o aperto de mao barrado, nos 7 dias` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-barradas exp = 1 msg = `1 barrada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-risco exp = 2 msg = `com barrada: risco 2` ).
    cl_abap_unit_assert=>assert_false( act = ls_q-investigado msg = `sem foto: ainda nao investigado` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-nome exp = `Agente Dois` msg = `o nome do agente` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-dono exp = `Joao` msg = `o dono` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-quem ) exp = 1 msg = `so quem teve chamada` ).
  ENDMETHOD.

  METHOD quem_foto_e_alerta.
    " AG-UM com foto (41 chamadas na foto) e alerta; 2 barradas ao vivo nos 7 dias
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_risco = 3 iv_chamadas = 41 iv_de = CONV d( sy-datum - 6 ) iv_ate = sy-datum ).
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_origem = `ALERTA` iv_risco = 3 iv_de = sy-datum iv_ate = sy-datum ).
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_origem = `IA` iv_risco = 4 iv_chamadas = 500 iv_de = sy-datum iv_ate = sy-datum ).
    ch( iv_dia = sy-datum iv_agente = `AG-UM` iv_alvo = `USR02` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` iv_vezes = 2 ).
    ch( iv_dia = sy-datum iv_agente = `AG-UM` iv_vezes = 7 ).
    " AG-DOIS sem foto e sem barrada: depois do investigado
    ch( iv_dia = sy-datum iv_agente = `AG-DOIS` iv_vezes = 2 ).
    gravar( ).
    DATA lt_ev TYPE STANDARD TABLE OF zaig_inv_evid WITH EMPTY KEY.
    lt_ev = VALUE #( ( id = '01' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'USR02' sensivel = 'X' )
                     ( id = '02' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'USR02' sensivel = 'X' )
                     ( id = '03' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'KNA1' sensivel = 'X' )
                     ( id = '04' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'T001' sensivel = '' ) ).
    go_env->insert_test_data( lt_ev ).
    DATA(ls) = ler_quem( ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-quem ) exp = 2 msg = `os 2 agentes` ).
    DATA(ls_q) = ls-quem[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = ls_q-sujeito exp = `AG-UM` msg = `o investigado vem primeiro` ).
    cl_abap_unit_assert=>assert_true( act = ls_q-investigado msg = `com foto` ).
    cl_abap_unit_assert=>assert_true( act = ls_q-alerta msg = `com alerta` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-risco exp = 3 msg = `o risco da foto (a da IA nao entra)` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-chamadas exp = 41 msg = `as chamadas da foto (a da IA nao entra)` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-temas exp = 2 msg = `2 temas: o da regra e o do alerta` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-barradas exp = 2 msg = `as barradas ao vivo, contadas uma vez` ).
    cl_abap_unit_assert=>assert_equals( act = ls_q-sensiveis exp = 2 msg = `2 tabelas sensiveis distintas` ).
    cl_abap_unit_assert=>assert_equals( act = ls-quem[ 2 ]-risco exp = 1 msg = `sem barrada: risco 1` ).
    cl_abap_unit_assert=>assert_equals( act = ls-quem[ 2 ]-chamadas exp = 2 msg = `AG-DOIS: 2 chamadas` ).
  ENDMETHOD.

  METHOD quem_vazio.
    DATA(ls) = ler_quem( ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = `ok mesmo vazio` ).
    cl_abap_unit_assert=>assert_initial( act = ls-quem msg = `ninguem com atividade` ).
  ENDMETHOD.

  METHOD dias_contas.
    " A foto de 16/11 (seg) a 20/11/2026 (sex); as chamadas na quarta 18/11
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_de = '20261116' iv_ate = '20261120' ).
    ch( iv_dia = '20261118' iv_hora = '100000' iv_agente = `AG-UM` iv_alvo = `T001` iv_vezes = 2 ).
    ch( iv_dia = '20261118' iv_hora = '101000' iv_agente = `AG-UM` iv_alvo = `MARA` ).
    ch( iv_dia = '20261118' iv_hora = '220000' iv_agente = `AG-UM` iv_alvo = `T001` ).
    ch( iv_dia = '20261118' iv_hora = '103000' iv_agente = `AG-UM` iv_alvo = `USR02` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_dia = '20261118' iv_hora = '103100' iv_agente = `AG-UM` iv_metodo = `initialize` iv_vezes = 3 ).
    ch( iv_dia = '20261118' iv_hora = '103200' iv_agente = `AG-UM` iv_metodo = `tools/list` iv_resultado = 'B' iv_motivo = `AGENTE_SUSPENSO` ).
    ch( iv_dia = '20261121' iv_hora = '100000' iv_agente = `AG-UM` iv_alvo = `T001` ).  " depois da foto
    gravar( ).
    DATA(ls) = ler_dias( iv_tipo = `AGENTE` iv_sujeito = `ag-um` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-dias ) exp = 5 msg = `um dia por dia da foto` ).
    DATA(ls_d) = dia_de( is = ls iv = '20261118' ).
    cl_abap_unit_assert=>assert_equals( act = ls_d-chamadas exp = 6 msg = `6 chamadas: 4 tools/call permitidas, 1 barrada e o tools/list barrado` ).
    cl_abap_unit_assert=>assert_equals( act = ls_d-permitidas exp = 4 msg = `4 permitidas (o initialize nao conta)` ).
    cl_abap_unit_assert=>assert_equals( act = ls_d-barradas exp = 2 msg = `2 barradas` ).
    cl_abap_unit_assert=>assert_equals( act = ls_d-fora exp = 1 msg = `1 fora do horario (22h)` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_d-leu ) exp = 2 msg = `leu T001 e MARA, sem repetir` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_d-barr ) exp = 2 msg = `as 2 barradas com o motivo` ).
    DATA(ls_b) = VALUE ty_barr( ls_d-barr[ alvo = `USR02` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_b-motivo exp = `ALVO_FORA_DA_LISTA` msg = `o motivo da barrada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_b-hora exp = `10:30` msg = `a hora da barrada` ).
    DATA(lv_tot) = REDUCE i( INIT n = 0 FOR d IN ls-dias NEXT n = n + d-chamadas ).
    cl_abap_unit_assert=>assert_equals( act = lv_tot exp = 6 msg = `a chamada depois da foto nao entra` ).
  ENDMETHOD.

  METHOD dias_tabela_sensivel.
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_de = '20261116' iv_ate = '20261120' ).
    " Sabado e domingo sao fora do horario, a qualquer hora
    DATA lt_ev TYPE STANDARD TABLE OF zaig_inv_evid WITH EMPTY KEY.
    lt_ev = VALUE #( ( id = '01' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'T001' vezes = 9 )
                     ( id = '02' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'KNA1' vezes = 2 sensivel = 'X' )
                     ( id = '03' sujeito = 'AG-UM' tipo = 'TABELA' chave = 'KNA1' vezes = 1 sensivel = 'X' ) ).
    go_env->insert_test_data( lt_ev ).
    DATA(ls) = ler_dias( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-tabelas ) exp = 2 msg = `2 tabelas, sem repetir` ).
    DATA(ls_t) = ls-tabelas[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = ls_t-nome exp = `KNA1` msg = `a sensivel vem primeiro` ).
    cl_abap_unit_assert=>assert_true( act = ls_t-sensivel msg = `KNA1 e sensivel` ).
    cl_abap_unit_assert=>assert_equals( act = ls_t-vezes exp = 3 msg = `as vezes somadas` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_t-porque exp = `*dado pessoal*` msg = `o porque diz a categoria` ).
    cl_abap_unit_assert=>assert_false( act = ls-tabelas[ 2 ]-sensivel msg = `T001 nao e sensivel` ).
    cl_abap_unit_assert=>assert_initial( act = ls-tabelas[ 2 ]-porque msg = `T001 sem porque` ).
    " O fora do horario: sabado 21/11
    CLEAR mt_ch.
    go_env->clear_doubles( ).
    trab( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` iv_de = '20261120' iv_ate = '20261121' ).
    ch( iv_dia = '20261121' iv_hora = '100000' iv_agente = `AG-UM` iv_alvo = `T001` ).
    ch( iv_dia = '20261120' iv_hora = '065959' iv_agente = `AG-UM` iv_alvo = `T001` ).
    ch( iv_dia = '20261120' iv_hora = '070000' iv_agente = `AG-UM` iv_alvo = `T001` ).
    gravar( ).
    ls = ler_dias( iv_tipo = `AGENTE` iv_sujeito = `AG-UM` ).
    cl_abap_unit_assert=>assert_equals( act = dia_de( is = ls iv = '20261121' )-fora exp = 1 msg = `sabado: fora do horario` ).
    cl_abap_unit_assert=>assert_equals( act = dia_de( is = ls iv = '20261120' )-fora exp = 1 msg = `sexta: so a de antes das 7h` ).
  ENDMETHOD.

  METHOD dias_vazio.
    DATA(ls) = ler_dias( iv_tipo = `AGENTE` iv_sujeito = `NINGUEM` ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = `ok mesmo sem foto` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-dias ) exp = 7 msg = `sem foto: os ultimos 7 dias` ).
    cl_abap_unit_assert=>assert_equals( act = REDUCE i( INIT n = 0 FOR d IN ls-dias NEXT n = n + d-chamadas ) exp = 0
                                        msg = `sem foto: nenhuma chamada` ).
    cl_abap_unit_assert=>assert_initial( act = ls-tabelas msg = `sem foto: nenhuma tabela` ).
  ENDMETHOD.

  METHOD tema_porta_mcp.
    ch( iv_dia = sy-datum iv_agente = `AG-UM` iv_alvo = `KNA1` iv_vezes = 2 ).
    ch( iv_dia = sy-datum iv_agente = `AG-UM` iv_alvo = `USR02` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_dia = sy-datum iv_agente = `AG-UM` iv_metodo = `initialize` iv_vezes = 5 ).
    ch( iv_dia = CONV d( sy-datum - 20 ) iv_agente = `AG-UM` iv_alvo = `MARA` iv_vezes = 3 ).
    gravar( ).
    DATA(lt) = zcl_aig_inv_tema=>investigar( iv_sujeito_tipo = `agente` iv_sujeito = `ag-um` ).
    DATA(ls_mcp) = VALUE zcl_aig_inv_tema=>ty_tema( lt[ tipo_tema = `MCP` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_mcp-chamadas exp = 3 msg = `3 chamadas: o initialize e o que passou de 7 dias ficam de fora` ).
    cl_abap_unit_assert=>assert_equals( act = ls_mcp-resumo exp = `3 chamada(s) pela porta MCP, 1 barrada(s).` msg = `o resumo` ).
    cl_abap_unit_assert=>assert_equals( act = ls_mcp-risco_num exp = 2 msg = `1 a 9 barradas: risco 2` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_mcp-porque_risco exp = `1 chamada(s) barrada(s) pela política: ALVO_FORA_DA_LISTA*`
                                         msg = `o porque do risco diz o motivo` ).
    DATA(ls_dad) = VALUE zcl_aig_inv_tema=>ty_tema( lt[ tipo_tema = `DADOS` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_dad-tabelas exp = 2 msg = `KNA1 e USR02` ).
    cl_abap_unit_assert=>assert_equals( act = ls_dad-risco_num exp = 3 msg = `tabela sensivel: risco 3` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_dad-porque_risco exp = `*KNA1*` msg = `o porque cita a tabela` ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-tipo_tema exp = `DADOS` msg = `o mais arriscado primeiro` ).
    " A foto foi gravada (no duble) com a origem REGRA
    SELECT COUNT(*) FROM zaig_inv_trab WHERE sujeito = 'AG-UM' AND origem = 'REGRA' INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 2 msg = `os 2 temas gravados` ).
    " Tirar a foto de novo substitui, nao soma
    zcl_aig_inv_tema=>investigar( iv_sujeito_tipo = `AGENTE` iv_sujeito = `AG-UM` ).
    SELECT COUNT(*) FROM zaig_inv_trab WHERE sujeito = 'AG-UM' AND origem = 'REGRA' INTO @lv_n.
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 2 msg = `a nova foto troca a velha` ).
  ENDMETHOD.

  METHOD tema_nada.
    DATA(lt) = zcl_aig_inv_tema=>investigar( iv_sujeito_tipo = `AGENTE` iv_sujeito = `AG-DOIS` iv_alerta = `Uso acima do normal` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt ) exp = 1 msg = `um tema so` ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-tipo_tema exp = `NADA` msg = `nada no periodo` ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-risco_num exp = 1 msg = `nada: risco baixo` ).
    SELECT COUNT(*) FROM zaig_inv_trab WHERE sujeito = 'AG-DOIS' AND origem = 'ALERTA' INTO @DATA(lv_al).
    cl_abap_unit_assert=>assert_equals( act = lv_al exp = 1 msg = `o alerta fica gravado a parte (origem ALERTA)` ).
  ENDMETHOD.

  METHOD tema_textos.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>ticket( `Ajuste do relatorio INC0012345 urgente` ) exp = `INC0012345` msg = `INC` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>ticket( `proj-12 nova tela` ) exp = `PROJ-12` msg = `chave de projeto` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>ticket( `ver o #4567` ) exp = `#4567` msg = `numero com #` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>ticket( `chamado #4567` ) exp = `CHAMADO #4567` msg = `a palavra chamado entra no numero` ).
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_inv_tema=>ticket( `Ajuste sem chamado` ) msg = `sem chamado` ).
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_inv_tema=>ticket( `` ) msg = `vazio` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_num( `CRITICA` ) exp = 4 msg = `critica 4` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_num( `Alto` ) exp = 3 msg = `alto 3` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_num( `Médio` ) exp = 2 msg = `medio 2` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_num( `qualquer` ) exp = 1 msg = `o resto 1` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_texto( 4 ) exp = `Crítico` msg = `4 Critico` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_inv_tema=>risco_texto( 0 ) exp = `Baixo` msg = `0 Baixo` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_inv_tema=>transacao_sensivel( `su01` ) msg = `SU01 e sensivel` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_inv_tema=>transacao_sensivel( `VA01` ) msg = `VA01 nao` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_inv_tema=>tabela_sensivel( `USR02` ) msg = `USR02 e sensivel` ).
    cl_abap_unit_assert=>assert_true( act = zcl_aig_inv_tema=>tabela_sensivel( `PA0008` ) msg = `PA0008 e sensivel` ).
    cl_abap_unit_assert=>assert_false( act = zcl_aig_inv_tema=>tabela_sensivel( `T001` ) msg = `T001 nao` ).
  ENDMETHOD.

  METHOD tema_sujeito_do_objeto.
    DATA: lv_tipo TYPE string, lv_suj TYPE string, lv_de TYPE d, lv_ate TYPE d.
    zcl_aig_inv_tema=>sujeito_do_objeto( EXPORTING iv_objeto_id = `AGENTE:ag-um@20261120`
                                         IMPORTING ev_tipo = lv_tipo ev_sujeito = lv_suj ev_de = lv_de ev_ate = lv_ate ).
    cl_abap_unit_assert=>assert_equals( act = lv_tipo exp = `AGENTE` msg = `o tipo` ).
    cl_abap_unit_assert=>assert_equals( act = lv_suj exp = `AG-UM` msg = `o sujeito em maiuscula` ).
    cl_abap_unit_assert=>assert_equals( act = lv_ate exp = '20261120' msg = `ate o dia do pedido` ).
    cl_abap_unit_assert=>assert_equals( act = lv_de exp = '20261114' msg = `7 dias` ).
    zcl_aig_inv_tema=>sujeito_do_objeto( EXPORTING iv_objeto_id = `20261118/rxtiezzi`
                                         IMPORTING ev_tipo = lv_tipo ev_sujeito = lv_suj ev_de = lv_de ev_ate = lv_ate ).
    cl_abap_unit_assert=>assert_equals( act = lv_tipo exp = `USUARIO` msg = `o caso do Raio-X e de usuario` ).
    cl_abap_unit_assert=>assert_equals( act = lv_suj exp = `RXTIEZZI` msg = `o usuario` ).
    cl_abap_unit_assert=>assert_equals( act = lv_ate exp = '20261118' msg = `o dia do caso` ).
  ENDMETHOD.

  METHOD anomalia_volume.
    " AG-UM: 40 chamadas hoje, nenhuma antes: passa do normal
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-UM` iv_vezes = 40 ).
    " AG-DOIS: 40 hoje, mas 20 por dia nos 14 dias anteriores (media 20; 40 < 3 x 20): normal
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-DOIS` iv_vezes = 40 ).
    DO 14 TIMES.
      ch( iv_dia = CONV d( sy-datum - 1 - sy-index ) iv_hora = '120000' iv_agente = `AG-DOIS` iv_vezes = 20 ).
    ENDDO.
    gravar( ).
    DATA(lt) = zcl_aig_inv_anomalia=>rodar( iv_investigar = abap_false ).
    DATA(ls) = VALUE zcl_aig_inv_anomalia=>ty_alerta( lt[ tipo = `AGENTE` sujeito = `AG-UM` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls-atual exp = 40 msg = `AG-UM: 40 nas ultimas 24 horas` ).
    cl_abap_unit_assert=>assert_equals( act = CONV i( ls-media ) exp = 0 msg = `AG-UM: media 0` ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( lt[ sujeito = `AG-DOIS` ] ) ) msg = `AG-DOIS dentro do normal` ).
  ENDMETHOD.

  METHOD anomalia_tabela_sensivel.
    " AG-UM barrado 2 vezes em tabela sensivel hoje: alerta mesmo com pouco volume
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-UM` iv_alvo = `USR02` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-UM` iv_alvo = `PA0008` iv_resultado = 'B' iv_motivo = `CATEGORIA_FORA_DO_ACESSO` ).
    " AG-DOIS: uma barrada sensivel e duas nao sensiveis (T001): abaixo do minimo
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-DOIS` iv_alvo = `USR02` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_dia = sy-datum iv_hora = '000000' iv_agente = `AG-DOIS` iv_alvo = `T001` iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` iv_vezes = 2 ).
    gravar( ).
    DATA(lt) = zcl_aig_inv_anomalia=>rodar( iv_investigar = abap_false ).
    DATA(ls) = VALUE zcl_aig_inv_anomalia=>ty_alerta( lt[ tipo = `AGENTE` sujeito = `AG-UM` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls-atual exp = 2 msg = `AG-UM: 2 tentativas sensiveis` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-motivo exp = `Tentou ler tabela sensível 2 vezes*USR02*` msg = `o motivo cita a tabela` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-motivo exp = `*PA0008*` msg = `e a outra tabela` ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( lt[ sujeito = `AG-DOIS` ] ) ) msg = `AG-DOIS: uma so sensivel, sem alerta` ).
  ENDMETHOD.

  METHOD anomalia_usuario.
    " ZPESSOA: 25 achados do Raio-X hoje, nenhum antes: passa do minimo de 20
    DATA lt_ach TYPE STANDARD TABLE OF zaig_rx_achado WITH EMPTY KEY.
    DATA lv_h TYPE t.
    DO 25 TIMES.
      lv_h = '000000'.
      lv_h = lv_h + sy-index.
      APPEND VALUE #( dia = sy-datum hora = lv_h regra = 'L10' usuario = 'ZPESSOA' ip = '' ) TO lt_ach.
    ENDDO.
    " ZOUTRA: 10 achados hoje, abaixo do minimo
    DO 10 TIMES.
      lv_h = '000000'.
      lv_h = lv_h + sy-index.
      APPEND VALUE #( dia = sy-datum hora = lv_h regra = 'L10' usuario = 'ZOUTRA' ip = '' ) TO lt_ach.
    ENDDO.
    go_env->insert_test_data( lt_ach ).
    DATA(lt) = zcl_aig_inv_anomalia=>rodar( iv_investigar = abap_false ).
    cl_abap_unit_assert=>assert_equals( act = VALUE i( lt[ tipo = `USUARIO` sujeito = `ZPESSOA` ]-atual OPTIONAL ) exp = 25
                                        msg = `ZPESSOA: 25 achados nas ultimas 24 horas` ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( lt[ sujeito = `ZOUTRA` ] ) ) msg = `ZOUTRA abaixo do minimo` ).
  ENDMETHOD.

  METHOD anomalia_vazio.
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_inv_anomalia=>rodar( iv_investigar = abap_false ) msg = `sem uso: nenhum alerta` ).
  ENDMETHOD.
ENDCLASS.

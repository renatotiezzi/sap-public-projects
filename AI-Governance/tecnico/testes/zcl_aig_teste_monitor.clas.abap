"! @testing ZCL_AIG_MON_API
"! @testing ZCL_AIG_MON_PORQUE
CLASS zcl_aig_teste_monitor DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes do Monitor (ZCL_AIG_MON_API e ZCL_AIG_MON_PORQUE), 25/11/2026: as contas que o gerente ve.
*   A regra unica de chamada (docs/AUDITORIA_DOS_NUMEROS.md): conta o tools/call e, do aperto de mao, so o
*   que a porta barrou. A barrada por falta de licenca fica no grupo "(sem licenca)"; a chamada sem agente
*   de um usuario sem cadastro aparece como "Usuario X (sem cadastro)".
*   O resumo do Monitor: casos, graves, permitidas, barradas e entradas por fora; o porque de cada caso.
*   O porque de cada regra e de cada motivo de barrada, em frase.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
* Nada toca o banco real: as tabelas e as views do Raio-X sao dubles (ABAP SQL test double).
* Sem teste aqui: caso, frase e dossie gravam a abertura do dossie (ZAIG_RX_ACESSO) por uma conexao de banco
* propria, que o duble nao cobre, e leem o log de auditoria real; saude le a vigia do Raio-X.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_ag,
             agente     TYPE string,
             permitidas TYPE i,
             barradas   TYPE i,
             erros      TYPE i,
           END OF ty_ag,
           BEGIN OF ty_pt,
             rotulo     TYPE string,
             casos      TYPE i,
             graves     TYPE i,
             permitidas TYPE i,
             barradas   TYPE i,
             fora       TYPE i,
           END OF ty_pt,
           BEGIN OF ty_li,
             agente     TYPE string,
             usuario    TYPE string,
             ferramenta TYPE string,
             resultado  TYPE string,
             motivo     TYPE string,
           END OF ty_li,
           BEGIN OF ty_chamadas,
             serie      TYPE STANDARD TABLE OF ty_pt WITH EMPTY KEY,
             lista      TYPE STANDARD TABLE OF ty_li WITH EMPTY KEY,
             agentes    TYPE STANDARD TABLE OF ty_ag WITH EMPTY KEY,
             total      TYPE i,
             permitidas TYPE i,
             barradas   TYPE i,
             erros      TYPE i,
           END OF ty_chamadas,
           BEGIN OF ty_num,
             chave TYPE string,
             valor TYPE i,
           END OF ty_num,
           BEGIN OF ty_caso,
             usuario   TYPE string,
             tipo      TYPE string,
             agente    TYPE string,
             gravidade TYPE string,
             frase     TYPE string,
             porque    TYPE string,
             vezes     TYPE i,
           END OF ty_caso,
           BEGIN OF ty_ev,
             tipo   TYPE string,
             quem   TYPE string,
             titulo TYPE string,
           END OF ty_ev,
           BEGIN OF ty_resumo,
             periodo     TYPE string,
             um_dia      TYPE abap_bool,
             coleta      TYPE string,
             numeros     TYPE STANDARD TABLE OF ty_num WITH EMPTY KEY,
             serie       TYPE STANDARD TABLE OF ty_pt WITH EMPTY KEY,
             eventos     TYPE STANDARD TABLE OF ty_ev WITH EMPTY KEY,
             casos       TYPE STANDARD TABLE OF ty_caso WITH EMPTY KEY,
             total_casos TYPE i,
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
                iv_usuario   TYPE csequence OPTIONAL
                iv_metodo    TYPE csequence DEFAULT `tools/call`
                iv_ferramenta TYPE csequence OPTIONAL
                iv_alvo      TYPE csequence OPTIONAL
                iv_resultado TYPE c
                iv_motivo    TYPE csequence OPTIONAL.
    METHODS dados_da_porta.
    METHODS ler_chamadas IMPORTING iv_de TYPE d iv_ate TYPE d RETURNING VALUE(rs) TYPE ty_chamadas.
    METHODS ler_resumo   IMPORTING iv_de TYPE d iv_ate TYPE d RETURNING VALUE(rs) TYPE ty_resumo.
    METHODS num IMPORTING is TYPE ty_resumo iv TYPE string RETURNING VALUE(rv) TYPE i.
    METHODS chamadas_regra_unica       FOR TESTING.
    METHODS chamadas_sem_licenca_grupo FOR TESTING.
    METHODS chamadas_por_hora          FOR TESTING.
    METHODS chamadas_periodo           FOR TESTING.
    METHODS chamadas_vazio             FOR TESTING.
    METHODS resumo_numeros             FOR TESTING.
    METHODS resumo_casos_e_porque      FOR TESTING.
    METHODS resumo_vazio               FOR TESTING.
    METHODS porque_motivo              FOR TESTING.
    METHODS porque_regra               FOR TESTING.
    METHODS porque_regra_do_catalogo   FOR TESTING.
    METHODS data_de                    FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_monitor IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_CHAMADA' ) ( 'ZAIG_AGENTE' ) ( 'ZAIG_FORA' ) ( 'ZAIG_AG_RELAT' ) ( 'ZAIG_RX_ACHADO' )
      ( 'ZAIG_RX_I_CASO' ) ( 'ZI_AIG_RX_ACHADOS' )
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_DEPARA' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    go_env->clear_doubles( ).
    zcl_aig_catalogo=>limpar( ).
    CLEAR mt_ch.
    DATA lt_ag TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    lt_ag = VALUE #( ( agente_id = 'AG-UM' nome = 'Agente Um' usuario = 'ZUSR1' estado = 'A' ) ).
    go_env->insert_test_data( lt_ag ).
  ENDMETHOD.

  METHOD ch.
    DATA ls TYPE zaig_chamada.
    DATA lv_x TYPE x LENGTH 16.
    lv_x = |{ lines( mt_ch ) + 1 WIDTH = 32 ALIGN = RIGHT PAD = '0' }|.
    ls-id = lv_x.
    ls-dia = iv_dia.
    ls-hora = iv_hora.
    ls-carimbo = |{ iv_dia }{ iv_hora }|.
    ls-agente_id = iv_agente.
    ls-usuario = iv_usuario.
    ls-metodo = iv_metodo.
    ls-ferramenta = iv_ferramenta.
    ls-alvo = iv_alvo.
    ls-resultado = iv_resultado.
    ls-motivo = iv_motivo.
    APPEND ls TO mt_ch.
  ENDMETHOD.

  METHOD dados_da_porta.
    " No dia: 1 permitida, 4 barradas (2 da IA, 1 sem licenca, 1 de usuario sem cadastro), 1 erro.
    " O aperto de mao permitido (initialize) nao conta; o barrado (tools/list) conta.
    ch( iv_hora = '100000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` iv_resultado = 'P' ).
    ch( iv_hora = '100500' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_ferramenta = `sap_ler_tabela` iv_alvo = `USR02`
        iv_resultado = 'B' iv_motivo = `ALVO_FORA_DA_LISTA` ).
    ch( iv_hora = '100600' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_metodo = `initialize` iv_resultado = 'P' ).
    ch( iv_hora = '100700' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_metodo = `tools/list` iv_resultado = 'B'
        iv_motivo = `AGENTE_SUSPENSO` ).
    ch( iv_hora = '110000' iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` iv_resultado = 'B' iv_motivo = `SEM_LICENCA` ).
    ch( iv_hora = '113000' iv_usuario = `ZFULANO` iv_metodo = `initialize` iv_resultado = 'B' iv_motivo = `NAO_E_AGENTE` ).
    ch( iv_hora = '120000' iv_agente = `AG-UM` iv_usuario = `ZUSR1` iv_ferramenta = `sap_ler_tabela` iv_alvo = `MARA` iv_resultado = 'E' ).
    " Na vespera: 1 permitida, so entra no periodo de dois dias
    ch( iv_dia = CONV d( c_dia - 1 ) iv_hora = '090000' iv_agente = `AG-UM` iv_usuario = `ZUSR1`
        iv_ferramenta = `sap_ler_tabela` iv_alvo = `T001` iv_resultado = 'P' ).
    go_env->insert_test_data( mt_ch ).
  ENDMETHOD.

  METHOD ler_chamadas.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_mon_api=>chamadas( iv_de = iv_de iv_ate = iv_ate )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = rs ).
  ENDMETHOD.

  METHOD ler_resumo.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_mon_api=>resumo( iv_de = iv_de iv_ate = iv_ate )
                                         pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING  data = rs ).
  ENDMETHOD.

  METHOD num.
    rv = VALUE #( is-numeros[ chave = iv ]-valor OPTIONAL ).
  ENDMETHOD.

  METHOD chamadas_regra_unica.
    dados_da_porta( ).
    DATA(ls) = ler_chamadas( iv_de = c_dia iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = ls-total exp = 6 msg = `tools/call mais o aperto de mao barrado: 6 (o initialize permitido fica de fora)` ).
    cl_abap_unit_assert=>assert_equals( act = ls-permitidas exp = 1 msg = `1 permitida` ).
    cl_abap_unit_assert=>assert_equals( act = ls-barradas exp = 4 msg = `4 barradas, com o tools/list barrado` ).
    cl_abap_unit_assert=>assert_equals( act = ls-erros exp = 1 msg = `1 com erro` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-lista ) exp = 6 msg = `a lista tem as mesmas 6` ).
    DATA(ls_ag) = VALUE ty_ag( ls-agentes[ agente = `Agente Um` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_ag-permitidas exp = 1 msg = `Agente Um: 1 permitida` ).
    cl_abap_unit_assert=>assert_equals( act = ls_ag-barradas exp = 2 msg = `Agente Um: 2 barradas` ).
    cl_abap_unit_assert=>assert_equals( act = ls_ag-erros exp = 1 msg = `Agente Um: 1 erro` ).
    " O aperto de mao barrado aparece em frase na lista
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-lista[ ferramenta = `Pediu a lista de ferramentas` resultado = `Barrada` ] ) )
                                      msg = `o tools/list barrado vira frase na lista` ).
  ENDMETHOD.

  METHOD chamadas_sem_licenca_grupo.
    dados_da_porta( ).
    DATA(ls) = ler_chamadas( iv_de = c_dia iv_ate = c_dia ).
    DATA(ls_sl) = VALUE ty_ag( ls-agentes[ agente = `(sem licença)` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_sl-barradas exp = 1 msg = `a barrada sem licenca fica no grupo (sem licenca)` ).
    DATA(ls_sc) = VALUE ty_ag( ls-agentes[ agente = `Usuário ZFULANO (sem cadastro)` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_sc-barradas exp = 1 msg = `a barrada de usuario sem agente leva o nome do usuario` ).
    cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( ls-agentes[ agente = `` ] ) )
                                       msg = `nenhuma barra sem nome no grafico (a correcao da auditoria)` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-agentes ) exp = 3 msg = `3 grupos: o agente, sem licenca e o usuario sem cadastro` ).
    DATA(ls_li) = VALUE ty_li( ls-lista[ agente = `(sem licença)` ] OPTIONAL ).
    cl_abap_unit_assert=>assert_equals( act = ls_li-motivo exp = `O produto estava sem licença válida (não é culpa do agente).`
                                        msg = `o motivo da barrada sem licenca em frase` ).
  ENDMETHOD.

  METHOD chamadas_por_hora.
    dados_da_porta( ).
    DATA(ls) = ler_chamadas( iv_de = c_dia iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-serie ) exp = 24 msg = `a serie tem as 24 horas` ).
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 11 ]-permitidas exp = 1 msg = `10h: 1 permitida` ).
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 11 ]-barradas exp = 2 msg = `10h: 2 barradas (o initialize permitido nao conta)` ).
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 12 ]-barradas exp = 2 msg = `11h: sem licenca e o usuario sem cadastro` ).
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 13 ]-fora exp = 1 msg = `12h: o erro` ).
    DATA(lv_soma) = REDUCE i( INIT n = 0 FOR p IN ls-serie NEXT n = n + p-permitidas + p-barradas + p-fora ).
    cl_abap_unit_assert=>assert_equals( act = lv_soma exp = ls-total msg = `a soma da serie bate com o total` ).
  ENDMETHOD.

  METHOD chamadas_periodo.
    dados_da_porta( ).
    DATA(ls) = ler_chamadas( iv_de = CONV d( c_dia - 1 ) iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = ls-total exp = 7 msg = `dois dias: a da vespera entra` ).
    cl_abap_unit_assert=>assert_equals( act = ls-permitidas exp = 2 msg = `dois dias: 2 permitidas` ).
    ls = ler_chamadas( iv_de = CONV d( c_dia + 1 ) iv_ate = CONV d( c_dia + 1 ) ).
    cl_abap_unit_assert=>assert_equals( act = ls-total exp = 0 msg = `fora do periodo nao conta` ).
  ENDMETHOD.

  METHOD chamadas_vazio.
    DATA(ls) = ler_chamadas( iv_de = c_dia iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = ls-total exp = 0 msg = `sem chamada: total 0` ).
    cl_abap_unit_assert=>assert_initial( act = ls-agentes msg = `sem chamada: nenhum agente` ).
    cl_abap_unit_assert=>assert_initial( act = ls-lista msg = `sem chamada: lista vazia` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-serie ) exp = 24 msg = `sem chamada: as 24 horas zeradas` ).
  ENDMETHOD.

  METHOD resumo_numeros.
    dados_da_porta( ).
    DATA lt_caso TYPE STANDARD TABLE OF zaig_rx_i_caso WITH EMPTY KEY.
    lt_caso = VALUE #( ( dia = c_dia usuario = 'ZUSR1' tipousuario = 'Técnico' gravidadenum = 2 regras = 1 linhas = 1 vezes = 5
                         primeiro = '20261118080000' ultimo = '20261118093000' )
                       ( dia = c_dia usuario = 'ZPESSOA' tipousuario = 'Pessoa' gravidadenum = 1 regras = 1 linhas = 1 vezes = 2
                         primeiro = '20261118090000' ultimo = '20261118091000' ) ).
    go_env->insert_test_data( lt_caso ).
    DATA lt_fo TYPE STANDARD TABLE OF zaig_fora WITH EMPTY KEY.
    lt_fo = VALUE #( ( agente_id = 'AG-UM' dia = c_dia hora = '140000' regra = 'L10' ip = '10.0.0.1' usuario = 'ZUSR1' qtd = 3 ) ).
    go_env->insert_test_data( lt_fo ).
    DATA(ls) = ler_resumo( iv_de = c_dia iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `casos` ) exp = 2 msg = `2 casos (um usuario num dia)` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `graves` ) exp = 1 msg = `1 grave (Alta ou Critica)` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `permitidas` ) exp = 1 msg = `1 permitida (o initialize nao conta)` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `barradas` ) exp = 4 msg = `4 barradas, com a sem licenca` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `fora` ) exp = 1 msg = `1 entrada por fora` ).
    cl_abap_unit_assert=>assert_equals( act = ls-total_casos exp = 2 msg = `o total de casos` ).
    cl_abap_unit_assert=>assert_true( act = ls-um_dia msg = `um dia so` ).
    cl_abap_unit_assert=>assert_equals( act = ls-periodo exp = `18/11/2026` msg = `o periodo em frase` ).
    DATA(lv_barr) = REDUCE i( INIT n = 0 FOR p IN ls-serie NEXT n = n + p-barradas ).
    cl_abap_unit_assert=>assert_equals( act = lv_barr exp = 4 msg = `a serie por hora soma as 4 barradas` ).
    cl_abap_unit_assert=>assert_equals( act = ls-serie[ 15 ]-fora exp = 1 msg = `14h: a entrada por fora` ).
    " A linha do tempo: as 4 barradas e a entrada por fora (nenhum achado grave na view de achados)
    cl_abap_unit_assert=>assert_equals( act = lines( VALUE string_table( FOR e IN ls-eventos WHERE ( tipo = `Porta MCP` ) ( e-titulo ) ) )
                                        exp = 4 msg = `as 4 barradas na linha do tempo` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-eventos[ tipo = `Por fora da porta` quem = `Agente Um` ] ) )
                                      msg = `a entrada por fora com o nome do agente` ).
  ENDMETHOD.

  METHOD resumo_casos_e_porque.
    DATA lt_caso TYPE STANDARD TABLE OF zaig_rx_i_caso WITH EMPTY KEY.
    lt_caso = VALUE #( ( dia = c_dia usuario = 'ZUSR1' tipousuario = 'Técnico' gravidadenum = 2 regras = 1 linhas = 1 vezes = 5
                         primeiro = '20261118080000' ultimo = '20261118093000' )
                       ( dia = c_dia usuario = 'ZPESSOA' tipousuario = 'Pessoa' gravidadenum = 1 regras = 1 linhas = 1 vezes = 2
                         primeiro = '20261118090000' ultimo = '20261118091000' ) ).
    go_env->insert_test_data( lt_caso ).
    DATA lt_ach TYPE STANDARD TABLE OF zi_aig_rx_achados WITH EMPTY KEY.
    lt_ach = VALUE #( ( dia = c_dia hora = '080000' regra = 'L10' usuario = 'ZUSR1' situacao = 'Aberto' gravidadenum = 2 quantidade = 5 )
                      ( dia = c_dia hora = '090000' regra = 'L08' usuario = 'ZPESSOA' situacao = 'Aberto' gravidadenum = 1 quantidade = 2 ) ).
    go_env->insert_test_data( lt_ach ).
    DATA(ls) = ler_resumo( iv_de = c_dia iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-casos ) exp = 2 msg = `os 2 casos` ).
    DATA(ls_1) = ls-casos[ 1 ].
    cl_abap_unit_assert=>assert_equals( act = ls_1-usuario exp = `ZUSR1` msg = `o mais grave primeiro` ).
    cl_abap_unit_assert=>assert_equals( act = ls_1-tipo exp = `IA cadastrada` msg = `usuario tecnico de um agente: IA cadastrada` ).
    cl_abap_unit_assert=>assert_equals( act = ls_1-agente exp = `Agente Um` msg = `o nome do agente` ).
    cl_abap_unit_assert=>assert_equals( act = ls_1-gravidade exp = `Alta` msg = `gravidade 2 = Alta` ).
    cl_abap_unit_assert=>assert_equals( act = ls_1-frase exp = `08:00 a 09:30: sql livre pelo eclipse` msg = `a frase do cartao` ).
    cl_abap_unit_assert=>assert_equals( act = ls_1-porque exp = zcl_aig_mon_porque=>regra( `L10` )-porque msg = `o porque da regra do caso` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_1-porque exp = `*SQL do Eclipse*` msg = `o porque em linguagem de negocio` ).
    DATA(ls_2) = ls-casos[ 2 ].
    cl_abap_unit_assert=>assert_equals( act = ls_2-tipo exp = `Pessoa` msg = `a pessoa continua pessoa` ).
    cl_abap_unit_assert=>assert_equals( act = ls_2-gravidade exp = `Média` msg = `gravidade 1 = Media` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `graves` ) exp = 1 msg = `1 grave` ).
    cl_abap_unit_assert=>assert_equals( act = lines( VALUE string_table( FOR e IN ls-eventos WHERE ( tipo = `Raio-X` ) ( e-titulo ) ) )
                                        exp = 1 msg = `so o achado grave vai para a linha do tempo` ).
  ENDMETHOD.

  METHOD resumo_vazio.
    DATA(ls) = ler_resumo( iv_de = CONV d( c_dia - 6 ) iv_ate = c_dia ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `casos` ) exp = 0 msg = `vazio: 0 casos` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `permitidas` ) exp = 0 msg = `vazio: 0 permitidas` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `barradas` ) exp = 0 msg = `vazio: 0 barradas` ).
    cl_abap_unit_assert=>assert_equals( act = num( is = ls iv = `fora` ) exp = 0 msg = `vazio: 0 por fora` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-numeros ) exp = 5 msg = `os 5 numeros aparecem mesmo zerados` ).
    cl_abap_unit_assert=>assert_initial( act = ls-casos msg = `vazio: nenhum caso` ).
    cl_abap_unit_assert=>assert_initial( act = ls-eventos msg = `vazio: linha do tempo vazia` ).
    cl_abap_unit_assert=>assert_initial( act = ls-coleta msg = `sem coleta: a hora da coleta fica vazia` ).
    cl_abap_unit_assert=>assert_false( act = ls-um_dia msg = `sete dias` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-serie ) exp = 7 msg = `a serie tem um ponto por dia` ).
  ENDMETHOD.

  METHOD porque_motivo.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_porque=>motivo( `SEM_LICENCA` )
                                        exp = `O produto estava sem licença válida (não é culpa do agente).` msg = `sem licenca` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_porque=>motivo( `ALVO_FORA_DA_LISTA` )
                                        exp = `Pediu uma tabela ou objeto fora da lista da política.` msg = `alvo fora da lista` ).
    cl_abap_unit_assert=>assert_initial( act = zcl_aig_mon_porque=>motivo( `` ) msg = `sem motivo: vazio` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_porque=>motivo( `MOTIVO_NOVO` ) exp = `MOTIVO_NOVO`
                                        msg = `motivo desconhecido: o codigo, para nao sumir` ).
  ENDMETHOD.

  METHOD porque_regra.
    DATA(ls) = zcl_aig_mon_porque=>regra( `L10` ).
    cl_abap_unit_assert=>assert_equals( act = ls-nome exp = `SQL livre pelo Eclipse` msg = `L10: o nome` ).
    cl_abap_unit_assert=>assert_equals( act = ls-gravidade exp = `ALTA` msg = `L10: a gravidade` ).
    cl_abap_unit_assert=>assert_not_initial( act = ls-porque msg = `L10: o porque` ).
    cl_abap_unit_assert=>assert_not_initial( act = ls-o_que_ver msg = `L10: o que olhar` ).
    " O ID antigo passa pelo de/para
    DATA lt_dp TYPE STANDARD TABLE OF zaig_rg_depara WITH EMPTY KEY.
    lt_dp = VALUE #( ( origem = 'L' id_antigo = 'R10' regra_id = 'L10' onde = 'SQL livre' ) ).
    go_env->insert_test_data( lt_dp ).
    zcl_aig_catalogo=>limpar( ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_porque=>regra( `R10` )-nome exp = `SQL livre pelo Eclipse`
                                        msg = `o ID antigo R10 vira a L10` ).
    " A regra que nao existe: um texto, nunca vazio
    ls = zcl_aig_mon_porque=>regra( `L99` ).
    cl_abap_unit_assert=>assert_equals( act = ls-nome exp = `Regra L99` msg = `regra desconhecida: o nome generico` ).
    cl_abap_unit_assert=>assert_equals( act = ls-porque exp = `Regra do log sem descrição cadastrada.` msg = `regra desconhecida: o aviso` ).
    cl_abap_unit_assert=>assert_equals( act = lines( zcl_aig_mon_porque=>regras( ) ) exp = 20 msg = `L00 a L18 e a F01` ).
  ENDMETHOD.

  METHOD porque_regra_do_catalogo.
    " O nome e a gravidade do catalogo unico (ZAIG_REGRA) valem por cima do texto da classe
    DATA lt_rg TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    lt_rg = VALUE #( ( regra_id = 'L03' titulo = 'Tabela lida crua' gravidade = 'CRITICA' vigia = 'L' ) ).
    go_env->insert_test_data( lt_rg ).
    zcl_aig_catalogo=>limpar( ).
    DATA(ls) = zcl_aig_mon_porque=>regra( `L03` ).
    cl_abap_unit_assert=>assert_equals( act = ls-nome exp = `Tabela lida crua` msg = `o nome do catalogo` ).
    cl_abap_unit_assert=>assert_equals( act = ls-gravidade exp = `CRITICA` msg = `a gravidade do catalogo` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-porque exp = `*regras de negócio*` msg = `o porque continua o da classe` ).
  ENDMETHOD.

  METHOD data_de.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_api=>data_de( iv = `2026-11-18` iv_padrao = '20260101' )
                                        exp = '20261118' msg = `a data ISO` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_api=>data_de( iv = `ontem` iv_padrao = '20260101' )
                                        exp = '20260101' msg = `texto invalido: a data padrao` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_mon_api=>data_de( iv = `` iv_padrao = '20260101' )
                                        exp = '20260101' msg = `vazio: a data padrao` ).
  ENDMETHOD.
ENDCLASS.

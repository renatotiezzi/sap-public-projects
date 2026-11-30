"! @testing ZCL_AIG_RX_REGRAS
CLASS zcl_aig_teste_regras_l DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes das regras L do Raio-X (ZCL_AIG_RX_REGRAS), 25/11/2026: cada regra com um caso que pega e um que nao pega.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
* Nada do banco real: o catalogo (ZAIG_REGRA, ZAIG_RG_*), a categoria das tabelas (ZAIG_CAT_*, ZAIG_CATEG, com o
* resultado guardado na ZAIG_CAT_CACHE para nao ler o dicionario), a USR02 (L05) e o perfil (ZAIG_RX_PERFIL, L17)
* sao dubles. Os eventos do SAL sao montados no teste e entram direto no ANALISAR.
* A autorizacao (L00 sem AUDD) vem do duble de AUTHORITY-CHECK do ABAP Unit.
* Fora daqui, por lerem fonte que o teste nao controla: L10 a L16 e a L18 por cadencia (a estatistica de workload,
* SWNC_STATREC_READ), a L18 do perfil (o parametro do kernel) e a L00 de fonte cega (a API do SAL e a estatistica).
* Da L16 ficam provadas as duas pecas puras que ela usa (o servico sensivel e o caminho normalizado).
  PRIVATE SECTION.
    CLASS-DATA go_sql TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS teardown.
    METHODS ev
      IMPORTING iv_msg     TYPE c
                iv_usuario TYPE c DEFAULT 'U_PESSOA'
                iv_ip      TYPE c DEFAULT '200.1.1.1'
                iv_p1      TYPE string OPTIONAL
                iv_p2      TYPE string OPTIONAL
                iv_p3      TYPE string OPTIONAL
                iv_seg     TYPE i DEFAULT 0
      RETURNING VALUE(rs)  TYPE rsau_s_result.
    METHODS vezes
      IMPORTING is_ev      TYPE rsau_s_result
                iv_n       TYPE i
      RETURNING VALUE(rt)  TYPE rsau_t_result.
    METHODS da_regra
      IMPORTING it_achados TYPE zcl_aig_rx_regras=>ty_t_achados
                iv_regra   TYPE c
      RETURNING VALUE(rt)  TYPE zcl_aig_rx_regras=>ty_t_achados.
    METHODS so_um
      IMPORTING it_achados TYPE zcl_aig_rx_regras=>ty_t_achados
                iv_regra   TYPE c
      RETURNING VALUE(rs)  TYPE zcl_aig_rx_regras=>ty_achado.
    METHODS nenhum
      IMPORTING it_achados TYPE zcl_aig_rx_regras=>ty_t_achados
                iv_regra   TYPE c.
    METHODS perfil_base
      IMPORTING iv_usuario TYPE c
                iv_horas   TYPE i
                iv_passos  TYPE i
                iv_dia     TYPE d DEFAULT '20261119'
                iv_item_f  TYPE c OPTIONAL.
    METHODS janela
      IMPORTING it_perfil  TYPE zcl_aig_rx_regras=>ty_t_perfil
      RETURNING VALUE(rt)  TYPE zcl_aig_rx_regras=>ty_t_achados.

    METHODS l00_sem_audd_avisa         FOR TESTING RAISING cx_abap_auth_check_exception.
    METHODS l01_cinco_falhas_pega      FOR TESTING.
    METHODS l01_quatro_falhas_nao      FOR TESTING.
    METHODS l01_bloqueio_pega_na_hora  FOR TESTING.
    METHODS l01_spray_pega             FOR TESTING.
    METHODS l01_spray_quatro_nao       FOR TESTING.
    METHODS l01_distribuido_pega       FOR TESTING.
    METHODS l01_duas_origens_nao       FOR TESTING.
    METHODS l01_limiar_do_catalogo     FOR TESTING.
    METHODS l02_sem_cripto_pega        FOR TESTING.
    METHODS l02_logon_normal_nao       FOR TESTING.
    METHODS l03_tabela_rh_pega_na_hora FOR TESTING.
    METHODS l03_comum_19_nao           FOR TESTING.
    METHODS l03_comum_20_pega          FOR TESTING.
    METHODS l03_dicionario_nao         FOR TESTING.
    METHODS l04_debug_pega_na_hora     FOR TESTING.
    METHODS l04_ferramenta_4_nao       FOR TESTING.
    METHODS l04_ferramenta_5_pega      FOR TESTING.
    METHODS l05_tecnico_dialogo_pega   FOR TESTING.
    METHODS l05_pessoa_dialogo_nao     FOR TESTING.
    METHODS l05_tecnico_rfc_nao        FOR TESTING.
    METHODS l06_tabela_do_log_pega     FOR TESTING.
    METHODS l06_config_do_sal_pega     FOR TESTING.
    METHODS l06_tabela_comum_nao       FOR TESTING.
    METHODS l06_tabela_do_registro     FOR TESTING.
    METHODS l07_usuario_mudado_pega    FOR TESTING.
    METHODS l07_sem_evento_nao         FOR TESTING.
    METHODS l08_download_pega          FOR TESTING.
    METHODS l08_sem_evento_nao         FOR TESTING.
    METHODS l09_se16n_pega             FOR TESTING.
    METHODS l09_transacao_comum_nao    FOR TESTING.
    METHODS l16_servico_sensivel       FOR TESTING.
    METHODS l16_servico_comum_nao      FOR TESTING.
    METHODS l16_caminho_normalizado    FOR TESTING.
    METHODS l17_item_novo_pega         FOR TESTING.
    METHODS l17_item_conhecido_nao     FOR TESTING.
    METHODS l17_sem_base_nao           FOR TESTING.
    METHODS l17_base_na_janela_nao     FOR TESTING.
    METHODS l17_volume_pega            FOR TESTING.
    METHODS l17_volume_abaixo_min_nao  FOR TESTING.
    METHODS l18_perfil_coerente        FOR TESTING.
ENDCLASS.



CLASS zcl_aig_teste_regras_l IMPLEMENTATION.

  METHOD class_setup.
    go_sql = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_DEPARA' )
      ( 'ZAIG_CATEG' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CRIT' )
      ( 'USR02' ) ( 'ZAIG_RX_PERFIL' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_sql->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lv_agora TYPE timestampl.
    DATA lt_cache TYPE STANDARD TABLE OF zaig_cat_cache WITH EMPTY KEY.
    DATA lt_usr   TYPE STANDARD TABLE OF usr02 WITH EMPTY KEY.
    go_sql->clear_doubles( ).
    zcl_aig_catalogo=>limpar( ).
    " As categorias de fabrica e a categoria de cada tabela do teste, ja guardada (sem ler o dicionario)
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_sql->insert_test_data( lt_cat ).
    GET TIME STAMP FIELD lv_agora.
    lt_cache = VALUE #( ( objeto = 'PA0008' categoria = 'RH'       criterio = 'EXCECAO' texto = 'teste' calculado_em = lv_agora )
                        ( objeto = 'MARA'   categoria = 'CADASTRO' criterio = 'EXCECAO' texto = 'teste' calculado_em = lv_agora ) ).
    go_sql->insert_test_data( lt_cache ).
    lt_usr = VALUE #( ( mandt = sy-mandt bname = 'U_TECNICO' ustyp = 'B' )
                      ( mandt = sy-mandt bname = 'U_SERVICO' ustyp = 'S' )
                      ( mandt = sy-mandt bname = 'U_PESSOA'  ustyp = 'A' ) ).
    go_sql->insert_test_data( lt_usr ).
  ENDMETHOD.

  METHOD teardown.
    cl_aunit_authority_check=>get_controller( )->reset( ).
  ENDMETHOD.

  METHOD ev.
    " Um evento do Security Audit Log, como a RSAU_API_GET_LOG_DATA devolve
    rs = VALUE #( sal_date = '20261120' msg = iv_msg slguser = iv_usuario term_ipv6 = iv_ip slgltrm2 = 'PC01'
                  param1 = iv_p1 param2 = iv_p2 param3 = iv_p3 ).
    rs-sal_time = CONV t( '100000' ) + iv_seg.
  ENDMETHOD.

  METHOD vezes.
    DATA ls TYPE rsau_s_result.
    DO iv_n TIMES.
      ls = is_ev.
      ls-sal_time = is_ev-sal_time + sy-index - 1.
      APPEND ls TO rt.
    ENDDO.
  ENDMETHOD.

  METHOD da_regra.
    LOOP AT it_achados INTO DATA(ls) WHERE regra = iv_regra.
      APPEND ls TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD so_um.
    DATA(lt) = da_regra( it_achados = it_achados iv_regra = iv_regra ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt ) msg = |{ iv_regra }: devia sair um achado| ).
    rs = lt[ 1 ].
  ENDMETHOD.

  METHOD nenhum.
    cl_abap_unit_assert=>assert_initial( act = da_regra( it_achados = it_achados iv_regra = iv_regra )
                                         msg = |{ iv_regra }: nao devia sair achado| ).
  ENDMETHOD.

  METHOD perfil_base.
    " A linha de base gravada pela coleta: N horas com passos (e, se pedido, uma funcao RFC ja usada)
    DATA lt TYPE STANDARD TABLE OF zaig_rx_perfil WITH EMPTY KEY.
    DO iv_horas TIMES.
      DATA(lv_h) = CONV t( |{ sy-index + 7 WIDTH = 2 ALIGN = RIGHT PAD = '0' }0000| ).
      APPEND VALUE #( client = sy-mandt dia = iv_dia hora = lv_h usuario = iv_usuario tipo = 'T' item = '(passos)'
                      qtd = iv_passos ip = '200.1.1.1' ) TO lt.
      IF iv_item_f IS NOT INITIAL.
        APPEND VALUE #( client = sy-mandt dia = iv_dia hora = lv_h usuario = iv_usuario tipo = 'F' item = iv_item_f
                        qtd = 1 ip = '200.1.1.1' ) TO lt.
      ENDIF.
    ENDDO.
    go_sql->insert_test_data( lt ).
  ENDMETHOD.

  METHOD janela.
    " A janela: 20/11/2026, das 10:00:00 as 10:59:59 (uma hora)
    rt = zcl_aig_rx_regras=>comparar_com_a_base( it_perfil = it_perfil iv_de = '20261120' iv_hora_de = '100000'
                                                 iv_ate = '20261120' iv_hora_ate = '105959' ).
  ENDMETHOD.

  METHOD l00_sem_audd_avisa.
    " Quem nao pode ler o SAL (S_ADMI_FCD = AUDD) recebe o aviso L00, e nada e lido
    cl_aunit_authority_check=>get_controller( )->restrict_authorizations_to(
      cl_aunit_authority_check=>create_auth_object_set( VALUE #( ( role_authorizations = VALUE #( ) ) ) ) ).
    zcl_aig_rx_regras=>executar( EXPORTING iv_de = '20261120' iv_hora_de = '100000' iv_ate = '20261120' iv_hora_ate = '105959'
                                 IMPORTING et_achados = DATA(lt) ev_eventos = DATA(lv_ev) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( lt ) ).
    DATA(ls) = lt[ 1 ].
    cl_abap_unit_assert=>assert_equals( exp = 'L00' act = ls-regra ).
    cl_abap_unit_assert=>assert_equals( exp = 'AVISO' act = ls-gravidade ).
    cl_abap_unit_assert=>assert_equals( exp = sy-uname act = ls-usuario ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*AUDD*' act = ls-detalhe ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lv_ev ).
  ENDMETHOD.

  METHOD l01_cinco_falhas_pega.
    DATA(lt) = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'AU2' iv_p2 = `senha errada` ) iv_n = 5 ) ).
    DATA(ls) = so_um( it_achados = lt iv_regra = 'L01' ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = ls-qtd ).
    cl_abap_unit_assert=>assert_equals( exp = 'U_PESSOA' act = ls-usuario ).
    cl_abap_unit_assert=>assert_equals( exp = '200.1.1.1' act = ls-ip ).
    cl_abap_unit_assert=>assert_equals( exp = 'ALTA' act = ls-gravidade ).
    cl_abap_unit_assert=>assert_equals( exp = '20261120100000' act = ls-primeiro ).
    cl_abap_unit_assert=>assert_equals( exp = '20261120100004' act = ls-ultimo ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*motivo senha errada*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l01_quatro_falhas_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( 'AU2' ) iv_n = 4 ) ) iv_regra = 'L01' ).
  ENDMETHOD.

  METHOD l01_bloqueio_pega_na_hora.
    " O bloqueio por senha errada (AUM) e forte: um so basta
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( 'AUM' ) ) ) ) iv_regra = 'L01' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*usuario bloqueado*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l01_spray_pega.
    " A mesma origem errando a senha de 5 usuarios, uma vez cada (abaixo do limiar de cada um)
    DATA lt_log TYPE rsau_t_result.
    lt_log = VALUE #( ( ev( iv_msg = 'AU2' iv_usuario = 'U1' iv_ip = '200.9.9.9' iv_seg = 1 ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U2' iv_ip = '200.9.9.9' iv_seg = 2 ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U3' iv_ip = '200.9.9.9' iv_seg = 3 ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U4' iv_ip = '200.9.9.9' iv_seg = 4 ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U5' iv_ip = '200.9.9.9' iv_seg = 5 ) ) ).
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L01' ).
    cl_abap_unit_assert=>assert_equals( exp = '(varios)' act = ls-usuario ).
    cl_abap_unit_assert=>assert_equals( exp = '200.9.9.9' act = ls-ip ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = ls-qtd ).
    cl_abap_unit_assert=>assert_equals( exp = '20261120100001' act = ls-primeiro ).
    cl_abap_unit_assert=>assert_equals( exp = '20261120100005' act = ls-ultimo ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'spray: 5 usuarios: U1 U2 U3 U4 U5*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l01_spray_quatro_nao.
    DATA lt_log TYPE rsau_t_result.
    lt_log = VALUE #( ( ev( iv_msg = 'AU2' iv_usuario = 'U1' iv_ip = '200.9.9.9' ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U2' iv_ip = '200.9.9.9' ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U3' iv_ip = '200.9.9.9' ) )
                      ( ev( iv_msg = 'AU2' iv_usuario = 'U4' iv_ip = '200.9.9.9' ) ) ).
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L01' ).
  ENDMETHOD.

  METHOD l01_distribuido_pega.
    " O mesmo usuario errando de 3 origens, 5 vezes no total, nenhuma origem no limiar
    DATA lt_log TYPE rsau_t_result.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'AU2' iv_usuario = 'U_ALVO' iv_ip = '200.1.1.1' ) iv_n = 2 ) TO lt_log.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'AU2' iv_usuario = 'U_ALVO' iv_ip = '200.2.2.2' iv_seg = 10 ) iv_n = 2 ) TO lt_log.
    APPEND ev( iv_msg = 'AU6' iv_usuario = 'U_ALVO' iv_ip = '200.3.3.3' iv_seg = 20 ) TO lt_log.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L01' ).
    cl_abap_unit_assert=>assert_equals( exp = 'U_ALVO' act = ls-usuario ).
    cl_abap_unit_assert=>assert_equals( exp = '(varias)' act = ls-ip ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = ls-qtd ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'distribuido: 3 origens*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l01_duas_origens_nao.
    " Duas origens nao bastam para o distribuido, e nenhuma chega ao limiar
    DATA lt_log TYPE rsau_t_result.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'AU2' iv_usuario = 'U_ALVO' iv_ip = '200.1.1.1' ) iv_n = 3 ) TO lt_log.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'AU2' iv_usuario = 'U_ALVO' iv_ip = '200.2.2.2' ) iv_n = 2 ) TO lt_log.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L01' ).
  ENDMETHOD.

  METHOD l01_limiar_do_catalogo.
    " O limiar e o nome vem do catalogo unico: com LIMIAR = 2, duas falhas viram achado
    DATA lt_regra TYPE STANDARD TABLE OF zaig_regra WITH EMPTY KEY.
    DATA lt_par   TYPE STANDARD TABLE OF zaig_rg_par WITH EMPTY KEY.
    lt_regra = VALUE #( ( regra_id = 'L01' titulo = 'Senha errada (catalogo do teste)' gravidade = 'ALTA' vigia = 'L'
                          ligada_fabrica = 'X' disponivel = 'X' ) ).
    lt_par = VALUE #( ( regra_id = 'L01' param = 'LIMIAR' recomendado = '2' ) ).
    go_sql->insert_test_data( lt_regra ).
    go_sql->insert_test_data( lt_par ).
    DATA(lt_log) = vezes( is_ev = ev( 'AU2' ) iv_n = 2 ).
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L01' ).
    cl_abap_unit_assert=>assert_equals( exp = 'Senha errada (catalogo do teste)' act = ls-nome ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = ls-qtd ).
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( 'AU2' ) iv_n = 1 ) ) iv_regra = 'L01' ).
  ENDMETHOD.

  METHOD l02_sem_cripto_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'BUJ' iv_p1 = `HTTP` ) ) ) )
                      iv_regra = 'L02' ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls-qtd ).
    cl_abap_unit_assert=>assert_equals( exp = 'BUJ' act = ls-eventos ).
  ENDMETHOD.

  METHOD l02_logon_normal_nao.
    " O logon bem-sucedido de uma pessoa nao e achado de nenhuma regra
    cl_abap_unit_assert=>assert_initial(
      zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'AU1' iv_p1 = `A` ) iv_n = 10 ) ) ).
  ENDMETHOD.

  METHOD l03_tabela_rh_pega_na_hora.
    " Tabela de categoria sensivel (RH): uma leitura generica basta, e a frase diz o que ela e
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'DU9' iv_p1 = `PA0008` ) ) ) )
                      iv_regra = 'L03' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*PA0008 (dado de RH)*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l03_comum_19_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'DU9' iv_p1 = `MARA` ) iv_n = 19 ) )
            iv_regra = 'L03' ).
  ENDMETHOD.

  METHOD l03_comum_20_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'CUZ' iv_p1 = `MARA` ) iv_n = 20 ) )
                      iv_regra = 'L03' ).
    cl_abap_unit_assert=>assert_equals( exp = 20 act = ls-qtd ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'MARA*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l03_dicionario_nao.
    " O ADT e a SE11 leem o dicionario o tempo todo: DD* e TVDIR nao contam
    DATA lt_log TYPE rsau_t_result.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'DU9' iv_p1 = `DD03L` ) iv_n = 30 ) TO lt_log.
    APPEND LINES OF vezes( is_ev = ev( iv_msg = 'DU9' iv_p1 = `TVDIR` ) iv_n = 30 ) TO lt_log.
    cl_abap_unit_assert=>assert_initial( zcl_aig_rx_regras=>analisar( lt_log ) ).
  ENDMETHOD.

  METHOD l04_debug_pega_na_hora.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'CUL' iv_p3 = `ZPROG` ) ) ) )
                      iv_regra = 'L04' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*debug ZPROG*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l04_ferramenta_4_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'FUJ' iv_p1 = `SQL` ) iv_n = 4 ) )
            iv_regra = 'L04' ).
  ENDMETHOD.

  METHOD l04_ferramenta_5_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( vezes( is_ev = ev( iv_msg = 'FUK' iv_p1 = `SQL` ) iv_n = 5 ) )
                      iv_regra = 'L04' ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = ls-qtd ).
  ENDMETHOD.

  METHOD l05_tecnico_dialogo_pega.
    DATA lt_log TYPE rsau_t_result.
    lt_log = VALUE #( ( ev( iv_msg = 'AU1' iv_usuario = 'U_TECNICO' iv_p1 = `A` ) )
                      ( ev( iv_msg = 'AU5' iv_usuario = 'U_SERVICO' iv_p1 = `A` ) ) ).
    DATA(lt) = da_regra( it_achados = zcl_aig_rx_regras=>analisar( lt_log ) iv_regra = 'L05' ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt[ usuario = 'U_TECNICO' ] ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( line_exists( lt[ usuario = 'U_SERVICO' ] ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 'CRITICA' act = lt[ 1 ]-gravidade ).
  ENDMETHOD.

  METHOD l05_pessoa_dialogo_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU1' iv_usuario = 'U_PESSOA' iv_p1 = `A` ) ) ) )
            iv_regra = 'L05' ).
  ENDMETHOD.

  METHOD l05_tecnico_rfc_nao.
    " O usuario tecnico entrando por RFC (tipo R) e o uso dele: nao e achado
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU1' iv_usuario = 'U_TECNICO' iv_p1 = `R` ) ) ) )
            iv_regra = 'L05' ).
  ENDMETHOD.

  METHOD l06_tabela_do_log_pega.
    " Ler a tabela do proprio registro de auditoria e L06 (e nao L03)
    DATA(lt) = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'DU9' iv_p1 = `RSAUBUF` ) ) ) ).
    DATA(ls) = so_um( it_achados = lt iv_regra = 'L06' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*RSAUBUF*' act = ls-detalhe ).
    cl_abap_unit_assert=>assert_equals( exp = 'CRITICA' act = ls-gravidade ).
    nenhum( it_achados = lt iv_regra = 'L03' ).
  ENDMETHOD.

  METHOD l06_config_do_sal_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( 'AUE' ) ) ) ) iv_regra = 'L06' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*AUE*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l06_tabela_comum_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'DU9' iv_p1 = `MARA` ) ) ) ) iv_regra = 'L06' ).
  ENDMETHOD.

  METHOD l06_tabela_do_registro.
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>tabela_do_registro( `rsau_buf_data` ) ).
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>tabela_do_registro( `SRAL_CONFIG` ) ).
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>tabela_do_registro( `TSL1D` ) ).
    cl_abap_unit_assert=>assert_false( zcl_aig_rx_regras=>tabela_do_registro( `MARA` ) ).
  ENDMETHOD.

  METHOD l07_usuario_mudado_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU7' iv_p1 = `U_NOVO` ) ) ) )
                      iv_regra = 'L07' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*U_NOVO*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l07_sem_evento_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU3' iv_p1 = `SU01` ) ) ) ) iv_regra = 'L07' ).
  ENDMETHOD.

  METHOD l08_download_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AUY' iv_p3 = `C:\tmp\clientes.xls` ) ) ) )
                      iv_regra = 'L08' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*clientes.xls*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l08_sem_evento_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU3' iv_p1 = `VA03` ) ) ) ) iv_regra = 'L08' ).
  ENDMETHOD.

  METHOD l09_se16n_pega.
    DATA(ls) = so_um( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU3' iv_p1 = `se16n` ) ) ) )
                      iv_regra = 'L09' ).
    cl_abap_unit_assert=>assert_char_cp( exp = '*SE16N*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l09_transacao_comum_nao.
    nenhum( it_achados = zcl_aig_rx_regras=>analisar( VALUE #( ( ev( iv_msg = 'AU3' iv_p1 = `VA01` ) ) ) ) iv_regra = 'L09' ).
  ENDMETHOD.

  METHOD l16_servico_sensivel.
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>servico_sensivel( `API_BUSINESS_PARTNER` ) ).
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>servico_sensivel( `api_bank_srv` ) ).
    cl_abap_unit_assert=>assert_true( zcl_aig_rx_regras=>servico_sensivel( `ZHR_EMPLOYEE_SRV` ) ).
  ENDMETHOD.

  METHOD l16_servico_comum_nao.
    cl_abap_unit_assert=>assert_false( zcl_aig_rx_regras=>servico_sensivel( `API_PRODUCT_SRV` ) ).
    " O que o launchpad chama para todo usuario e o proprio Monitor nao contam, mesmo com USER no nome
    cl_abap_unit_assert=>assert_false( zcl_aig_rx_regras=>servico_sensivel( `/UI2/INTEROP_USER` ) ).
    cl_abap_unit_assert=>assert_false( zcl_aig_rx_regras=>servico_sensivel( `ZUI_AIG_MONITOR_USER` ) ).
    cl_abap_unit_assert=>assert_false( zcl_aig_rx_regras=>servico_sensivel( `FIN_USER_DEFAULTPARAMETER_SRV` ) ).
  ENDMETHOD.

  METHOD l16_caminho_normalizado.
    cl_abap_unit_assert=>assert_equals( exp = `odata:API_BUSINESS_PARTNER`
      act = zcl_aig_rx_regras=>caminho_normalizado( `/sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartner?$top=5` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `adt:oo/classes`
      act = zcl_aig_rx_regras=>caminho_normalizado( `/sap/bc/adt/oo/classes/zcl_x/source/main` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `/sap/bc/ui2/start_up`
      act = zcl_aig_rx_regras=>caminho_normalizado( `/sap/bc/ui2/start_up/x/y` ) ).
    cl_abap_unit_assert=>assert_initial( zcl_aig_rx_regras=>caminho_normalizado( `` ) ).
  ENDMETHOD.

  METHOD l17_item_novo_pega.
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 3 iv_passos = 10 iv_item_f = 'RFC_PING' ).
    DATA(lt) = janela( VALUE #( ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 10 ip = '200.1.1.1'
                                  primeiro = '20261120100000' ultimo = '20261120100500' )
                                ( usuario = 'U_PESSOA' tipo = 'F' item = 'RFC_PING' qtd = 2 ip = '200.1.1.1'
                                  primeiro = '20261120100000' ultimo = '20261120100100' )
                                ( usuario = 'U_PESSOA' tipo = 'F' item = 'RFC_READ_TABLE' qtd = 3 ip = '200.1.1.1'
                                  primeiro = '20261120100200' ultimo = '20261120100300' ) ) ).
    DATA(ls) = so_um( it_achados = lt iv_regra = 'L17' ).
    cl_abap_unit_assert=>assert_equals( exp = 'U_PESSOA' act = ls-usuario ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls-qtd ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'novo: F:RFC_READ_TABLE*' act = ls-detalhe ).
    cl_abap_unit_assert=>assert_char_np( exp = '*RFC_PING*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l17_item_conhecido_nao.
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 3 iv_passos = 10 iv_item_f = 'RFC_PING' ).
    nenhum( iv_regra = 'L17' it_achados = janela( VALUE #(
      ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 10 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120100500' )
      ( usuario = 'U_PESSOA' tipo = 'F' item = 'RFC_PING' qtd = 2 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120100100' ) ) ) ).
  ENDMETHOD.

  METHOD l17_sem_base_nao.
    " Duas horas de historico ainda nao sao linha de base (o padrao pede 3): nada e "novo"
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 2 iv_passos = 10 ).
    nenhum( iv_regra = 'L17' it_achados = janela( VALUE #(
      ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 500 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120100500' )
      ( usuario = 'U_PESSOA' tipo = 'F' item = 'RFC_READ_TABLE' qtd = 3 ip = '200.1.1.1' primeiro = '20261120100200' ultimo = '20261120100300' ) ) ) ).
  ENDMETHOD.

  METHOD l17_base_na_janela_nao.
    " As horas gravadas da propria janela em diante nao sao base (base so e o que veio antes)
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 5 iv_passos = 10 iv_dia = '20261120' ).
    " As horas 08 e 09 vem antes das 10:00; 10, 11 e 12 nao: sobram 2 horas, abaixo das 3
    nenhum( iv_regra = 'L17' it_achados = janela( VALUE #(
      ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 500 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120100500' )
      ( usuario = 'U_PESSOA' tipo = 'F' item = 'RFC_READ_TABLE' qtd = 3 ip = '200.1.1.1' primeiro = '20261120100200' ultimo = '20261120100300' ) ) ) ).
  ENDMETHOD.

  METHOD l17_volume_pega.
    " Media de 10 passos por hora; 300 na janela de uma hora passa do minimo (200) e de 5x a media
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 3 iv_passos = 10 ).
    DATA(ls) = so_um( iv_regra = 'L17' it_achados = janela( VALUE #(
      ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 300 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120105900' ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = '(volume)' act = ls-ip ).
    cl_abap_unit_assert=>assert_equals( exp = 'ALTA' act = ls-gravidade ).
    cl_abap_unit_assert=>assert_equals( exp = 300 act = ls-qtd ).
    cl_abap_unit_assert=>assert_char_cp( exp = 'volume: 300 passos em 1 h; media 10 por hora em 3 h*' act = ls-detalhe ).
  ENDMETHOD.

  METHOD l17_volume_abaixo_min_nao.
    " 199 passos e 19x a media, mas abaixo do minimo de 200: nao e achado
    perfil_base( iv_usuario = 'U_PESSOA' iv_horas = 3 iv_passos = 10 ).
    nenhum( iv_regra = 'L17' it_achados = janela( VALUE #(
      ( usuario = 'U_PESSOA' tipo = 'T' item = '(passos)' qtd = 199 ip = '200.1.1.1' primeiro = '20261120100000' ultimo = '20261120105900' ) ) ) ).
  ENDMETHOD.

  METHOD l18_perfil_coerente.
    " O parametro do kernel nao se controla no teste: so a forma do achado, quando ele vem
    DATA(lt) = zcl_aig_rx_regras=>scripting_no_perfil( ).
    cl_abap_unit_assert=>assert_number_between( lower = 0 upper = 1 number = lines( lt ) ).
    LOOP AT lt INTO DATA(ls).
      cl_abap_unit_assert=>assert_equals( exp = 'L18' act = ls-regra ).
      cl_abap_unit_assert=>assert_equals( exp = '(sistema)' act = ls-usuario ).
      cl_abap_unit_assert=>assert_char_cp( exp = 'scripting: user_scripting=TRUE*' act = ls-detalhe ).
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

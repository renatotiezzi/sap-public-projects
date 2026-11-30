"! @testing ZCL_AIG_REGRA_P01
"! @testing ZCL_CLI_RG_PEDIDO_FDS
"! @testing ZCL_AIG_RG_CONTEXTO
CLASS zcl_aig_teste_regras DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* As regras pela interface de regra ZIF_AIG_REGRA (funcional/EF_MOTOR_DE_REGRAS.md 1.3, CA03, CA04 e CA08; 25/11/2026).
* Era a ZCL_AIG_TESTE_BADI: sem BAdI, o nome mudou (decisao de 25/11).
*   CA03: cada regra P tem teste, com o contexto falso (ZCL_AIG_RG_CONTEXTO_FALSO): sem banco, sem dublê de tabela.
*   O mesmo texto que o CASE do motor antigo dava, para o comportamento nao mudar (CA01).
*   A regra do cliente (ZCL_CLI_RG_PEDIDO_FDS, a C01) age como qualquer regra; a C99 (ZCL_AIG_REGRA_EXEMPLO) quebra.
*   O contexto do produto: a regra desligada nao conta, nem forcando o ACHOU; a IA com excecao sai; o efeito e o
*   da empresa; esconder nao vale antes da ferramenta.
*   CA08: o AVALIAR e puro: o fonte das classes P (e da regra da empresa) nao tem INSERT, UPDATE, MODIFY, DELETE,
*   COMMIT, CALL FUNCTION nem SELECT.
  PRIVATE SECTION.
    METHODS ctx
      IMPORTING it_regras    TYPE zif_aig_rg_contexto=>ty_t_estado
                iv_alvo      TYPE string DEFAULT `T001`
                iv_linhas    TYPE i DEFAULT 10
                is_agente    TYPE zaig_agente OPTIONAL
                iv_momento   TYPE c DEFAULT zif_aig_rg_contexto=>c_antes
                it_funcoes   TYPE string_table OPTIONAL
                iv_sistema   TYPE string DEFAULT `DEV`
                iv_dia       TYPE d DEFAULT '20261125'
                iv_hora      TYPE t DEFAULT '100000'
                is_registro  TYPE zaig_chamada OPTIONAL
      RETURNING VALUE(ro)    TYPE REF TO zcl_aig_rg_contexto_falso.
    METHODS agente
      RETURNING VALUE(rs) TYPE zaig_agente.
    METHODS rodar
      IMPORTING io_regra  TYPE REF TO zif_aig_regra
                io_ctx    TYPE REF TO zcl_aig_rg_contexto_falso
      RETURNING VALUE(rv) TYPE string.
    METHODS p01_sem_dono              FOR TESTING.
    METHODS p02_usuario_de_duas_ias   FOR TESTING.
    METHODS p02_usuario_de_pessoa     FOR TESTING.
    METHODS p03_validade              FOR TESTING.
    METHODS p04_producao              FOR TESTING.
    METHODS p05_fora_do_comercial     FOR TESTING.
    METHODS p06_a_p10_pela_funcao     FOR TESTING.
    METHODS p11_linhas                FOR TESTING.
    METHODS p16_teto_do_dia_e_da_hora FOR TESTING.
    METHODS p17_fora_do_expediente    FOR TESTING.
    METHODS p18_quem_insiste          FOR TESTING.
    METHODS empresa_combinacao        FOR TESTING.
    METHODS c01_pedido_no_fim_de_semana FOR TESTING.
    METHODS c01_aparece_no_descrever  FOR TESTING.
    METHODS c99_quebra                FOR TESTING.
    METHODS contexto_desligada_nao_conta FOR TESTING.
    METHODS contexto_esconder_so_depois FOR TESTING.
    METHODS descrever_tem_versao      FOR TESTING.
    METHODS ca08_avaliar_puro         FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_regras IMPLEMENTATION.
  METHOD agente.
    rs = VALUE #( agente_id = 'IA-TESTE' dono = 'DONO' usuario = 'IA_TESTE' estado = 'A' valido_ate = '20261225' ).
  ENDMETHOD.

  METHOD ctx.
    ro = NEW zcl_aig_rg_contexto_falso( iv_momento = iv_momento it_regras = it_regras
                                        is_agente = COND #( WHEN is_agente IS SUPPLIED THEN is_agente ELSE agente( ) )
                                        iv_alvo = iv_alvo iv_linhas = iv_linhas it_funcoes = it_funcoes
                                        iv_sistema = iv_sistema iv_dia = iv_dia iv_hora = iv_hora
                                        iv_frase = |{ iv_alvo } e o que o teste diz| is_registro = is_registro ).
  ENDMETHOD.

  METHOD rodar.
    io_regra->avaliar( io_ctx ).
    rv = VALUE #( io_ctx->achados[ 1 ]-texto OPTIONAL ).
  ENDMETHOD.

  METHOD p01_sem_dono.
    DATA(ls_ag) = agente( ).
    CLEAR ls_ag-dono.
    cl_abap_unit_assert=>assert_equals(
      act = rodar( io_regra = NEW zcl_aig_regra_p01( ) io_ctx = ctx( it_regras = zcl_aig_rg_contexto_falso=>ligada( 'P01' ) is_agente = ls_ag ) )
      exp = `P01 Titulo P01: a IA IA-TESTE não tem dono cadastrado.` msg = `sem dono` ).
    cl_abap_unit_assert=>assert_initial(
      act = rodar( io_regra = NEW zcl_aig_regra_p01( ) io_ctx = ctx( zcl_aig_rg_contexto_falso=>ligada( 'P01' ) ) ) msg = `com dono passa` ).
  ENDMETHOD.

  METHOD p02_usuario_de_duas_ias.
    DATA(lo) = ctx( zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P02' iv_efeito = 'A' ) ).
    lo->mv_ias_usuario = 2.
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p02( ) io_ctx = lo )
      exp = `P02 Titulo P02: o usuário IA_TESTE é de 2 IAs: o log não separa quem fez o quê.` msg = `usuario compartilhado` ).
  ENDMETHOD.

  METHOD p02_usuario_de_pessoa.
    DATA(lo) = ctx( zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P02' iv_efeito = 'A' iv_params = `TIPOS=B,S` ) ).
    lo->mv_tipo_usuario = `A`.
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p02( ) io_ctx = lo )
      exp = `P02 Titulo P02: o usuário IA_TESTE é do tipo A (de pessoa), não técnico.` msg = `usuario de dialogo` ).
    lo = ctx( zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P02' iv_efeito = 'A' iv_params = `TIPOS=B,S` ) ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_p02( ) io_ctx = lo ) msg = `tecnico passa` ).
  ENDMETHOD.

  METHOD p03_validade.
    DATA(ls_ag) = agente( ).
    ls_ag-valido_ate = sy-datum + 500.
    cl_abap_unit_assert=>assert_equals(
      act = rodar( io_regra = NEW zcl_aig_regra_p03( )
                   io_ctx = ctx( it_regras = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P03' iv_params = `MESES=12` ) is_agente = ls_ag ) )
      exp = `P03 Titulo P03: a validade da IA passa de 12 meses.` msg = `500 dias passa de 12 meses` ).
  ENDMETHOD.

  METHOD p04_producao.
    cl_abap_unit_assert=>assert_equals(
      act = rodar( io_regra = NEW zcl_aig_regra_p04( )
                   io_ctx = ctx( it_regras = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P04' iv_params = `SISTEMAS=PRD` ) iv_sistema = `PRD` ) )
      exp = `P04 Titulo P04: este sistema é PRD, e IA não entra aqui sem ser liberada uma a uma.` msg = `em producao` ).
    cl_abap_unit_assert=>assert_initial(
      act = rodar( io_regra = NEW zcl_aig_regra_p04( ) io_ctx = ctx( zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P04' iv_params = `SISTEMAS=PRD` ) ) )
      msg = `em DEV passa` ).
  ENDMETHOD.

  METHOD p05_fora_do_comercial.
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P05' iv_params = `SISTEMAS=PRD;DE=080000;ATE=180000` ).
    cl_abap_unit_assert=>assert_equals(
      act = rodar( io_regra = NEW zcl_aig_regra_p05( ) io_ctx = ctx( it_regras = lt iv_sistema = `PRD` iv_hora = '220000' ) )
      exp = `P05 Titulo P05: em PRD a IA só entra no horário comercial.` msg = `22h em producao` ).
    cl_abap_unit_assert=>assert_initial(
      act = rodar( io_regra = NEW zcl_aig_regra_p05( ) io_ctx = ctx( it_regras = lt iv_sistema = `PRD` iv_hora = '100000' ) )
      msg = `10h passa` ).
  ENDMETHOD.

  METHOD p06_a_p10_pela_funcao.
    DATA(lt_casos) = VALUE string_table( ( `P06|LER_CREDENCIAL` ) ( `P08|LER_RH` ) ( `P09|LER_PAGAMENTO` ) ( `P10|LER_CONTABIL` ) ).
    LOOP AT lt_casos INTO DATA(lv_caso).
      SPLIT lv_caso AT `|` INTO DATA(lv_id) DATA(lv_funcao).
      DATA lo_r TYPE REF TO zif_aig_regra.
      CASE lv_id.
        WHEN `P06`. lo_r = NEW zcl_aig_regra_p06( ).
        WHEN `P08`. lo_r = NEW zcl_aig_regra_p08( ).
        WHEN `P09`. lo_r = NEW zcl_aig_regra_p09( ).
        WHEN OTHERS. lo_r = NEW zcl_aig_regra_p10( ).
      ENDCASE.
      DATA(lt_r) = zcl_aig_rg_contexto_falso=>ligada( iv_id = CONV #( lv_id ) iv_funcao = lv_funcao ).
      cl_abap_unit_assert=>assert_equals(
        act = rodar( io_regra = lo_r io_ctx = ctx( it_regras = lt_r iv_alvo = `PA0008` it_funcoes = VALUE #( ( lv_funcao ) ) ) )
        exp = |{ lv_id } Titulo { lv_id }: PA0008 e o que o teste diz.| msg = |{ lv_id } pega a chamada que exerce { lv_funcao }| ).
      cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = lo_r io_ctx = ctx( lt_r ) ) msg = |{ lv_id } sem a funcao passa| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD p11_linhas.
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P11' iv_params = `LINHAS=3` ).
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p11( ) io_ctx = ctx( it_regras = lt iv_linhas = 10 ) )
      exp = `P11 Titulo P11: pediu 10 linhas; o teto é 3 por chamada.` msg = `o teto de linhas` ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_p11( ) io_ctx = ctx( it_regras = lt iv_linhas = 3 ) )
      msg = `no teto passa` ).
  ENDMETHOD.

  METHOD p16_teto_do_dia_e_da_hora.
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P16' iv_params = `DIA=2;HORA=5` ).
    DATA(lo) = ctx( lt ).
    lo->mv_chamadas_hoje = 2.
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p16( ) io_ctx = lo )
      exp = `P16 Titulo P16: já foram 2 chamadas hoje; o teto é 2 por dia.` msg = `o teto do dia` ).
    lo = ctx( lt ).
    lo->mv_chamadas_hoje = 1.
    lo->mv_chamadas_hora = 5.
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p16( ) io_ctx = lo )
      exp = `P16 Titulo P16: já foram 5 chamadas na última hora; o teto é 5.` msg = `o teto da hora` ).
  ENDMETHOD.

  METHOD p17_fora_do_expediente.
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P17' iv_efeito = 'A' iv_params = `DE=080000;ATE=180000` ).
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p17( ) io_ctx = ctx( it_regras = lt iv_hora = '213000' ) )
      exp = `P17 Titulo P17: chamou às 21h30; o expediente é das 08h00 às 18h00.` msg = `fora do expediente, pela hora da chamada` ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_p17( ) io_ctx = ctx( it_regras = lt iv_hora = '090000' ) )
      msg = `no expediente passa` ).
  ENDMETHOD.

  METHOD p18_quem_insiste.
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'P18' iv_efeito = 'S' iv_params = `BARRADAS=3;MINUTOS=60` ).
    DATA(lo) = ctx( it_regras = lt iv_momento = zif_aig_rg_contexto=>c_registro
                    is_registro = VALUE #( agente_id = 'IA-TESTE' resultado = 'B' ) ).
    lo->mv_barradas = 3.
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_aig_regra_p18( ) io_ctx = lo )
      exp = `P18 Quem insiste é suspenso: 3 chamadas barradas em 60 minutos.` msg = `o achado; quem suspende e o motor` ).
    cl_abap_unit_assert=>assert_equals( act = lo->achados[ 1 ]-efeito exp = 'S' msg = `com o efeito suspender da empresa` ).
    lo = ctx( it_regras = lt iv_momento = zif_aig_rg_contexto=>c_registro is_registro = VALUE #( agente_id = 'IA-TESTE' resultado = 'P' ) ).
    lo->mv_barradas = 3.
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_p18( ) io_ctx = lo ) msg = `a chamada que passou nao conta` ).
  ENDMETHOD.

  METHOD empresa_combinacao.
    DATA(lt) = VALUE zif_aig_rg_contexto=>ty_t_estado( ( id = 'E01' titulo = `Combinacao` efeito = 'B'
      empresa = VALUE #( regra_id = 'E01' funcao1 = 'LER_RH' funcao2 = 'LER_PAGAMENTO' porque = 'Separacao de funcoes.' ) ) ).
    DATA(lo) = ctx( it_regras = lt it_funcoes = VALUE #( ( `LER_RH` ) ) ).
    lo->mt_usadas_hoje = VALUE #( ( `LER_PAGAMENTO` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = rodar( io_regra = NEW zcl_aig_regra_empresa( ) io_ctx = lo )
      exp = `E01 Combinacao: Funcao LER_RH agora, e a IA já fez Funcao LER_PAGAMENTO hoje*Separacao de funcoes.`
      msg = `a combinacao perigosa, como no GRC` ).
    lo = ctx( it_regras = lt it_funcoes = VALUE #( ( `LER_RH` ) ) ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_empresa( ) io_ctx = lo ) msg = `so uma das duas passa` ).
  ENDMETHOD.

  METHOD c01_pedido_no_fim_de_semana.
    " A C01 olha a funcao (Ler comercial, que vem da categoria do objeto) e o dia; nenhuma lista de tabelas
    DATA(lt) = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'C01' iv_efeito = 'A' ).
    DATA(lt_com) = VALUE string_table( ( `LER_COMERCIAL` ) ).
    " 28/11/2026 e um sabado; 25/11/2026, uma quarta
    DATA(lo) = ctx( it_regras = lt iv_alvo = `VBAK` it_funcoes = lt_com iv_dia = '20261128' ).
    cl_abap_unit_assert=>assert_equals( act = rodar( io_regra = NEW zcl_cli_rg_pedido_fds( ) io_ctx = lo )
      exp = `C01 Titulo C01: Funcao LER_COMERCIAL em dia sem acompanhamento (SAB): VBAK e o que o teste diz.`
      msg = `sabado, leitura comercial` ).
    cl_abap_unit_assert=>assert_equals( act = lo->achados[ 1 ]-versao exp = 2 msg = `o achado leva a versao (RF09)` ).
    cl_abap_unit_assert=>assert_equals( act = lo->achados[ 1 ]-objetos[ 1 ] exp = `VBAK` msg = `e o objeto que causou` ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_cli_rg_pedido_fds( )
                                                      io_ctx = ctx( it_regras = lt iv_alvo = `VBAK` it_funcoes = lt_com ) )
      msg = `na quarta passa` ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_cli_rg_pedido_fds( )
                                                      io_ctx = ctx( it_regras = lt iv_alvo = `T001` iv_dia = '20261128'
                                                                    it_funcoes = VALUE #( ( `LER_CONFIG` ) ) ) )
      msg = `a leitura que nao e comercial passa, mesmo no sabado` ).
    lt = zcl_aig_rg_contexto_falso=>ligada( iv_id = 'C01' iv_efeito = 'A' iv_params = `DIAS=QUA` ).
    cl_abap_unit_assert=>assert_not_initial( act = rodar( io_regra = NEW zcl_cli_rg_pedido_fds( )
                                                          io_ctx = ctx( it_regras = lt iv_alvo = `VBAP` it_funcoes = lt_com ) )
      msg = `a empresa pos a quarta nos dias` ).
  ENDMETHOD.

  METHOD c01_aparece_no_descrever.
    DATA lt TYPE zif_aig_rg_contexto=>ty_t_descricao.
    CAST zif_aig_regra( NEW zcl_cli_rg_pedido_fds( ) )->descrever( CHANGING ct_regras = lt ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt ) exp = 1 msg = `uma regra` ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-id exp = 'C01' msg = `o ID` ).
    cl_abap_unit_assert=>assert_not_initial( act = lt[ 1 ]-normas msg = `as normas (RF03)` ).
    cl_abap_unit_assert=>assert_equals( act = lines( lt[ 1 ]-parametros ) exp = 2 msg = `os parametros, com o recomendado` ).
  ENDMETHOD.

  METHOD c99_quebra.
    DATA(lv_quebrou) = abap_false.
    TRY.
        rodar( io_regra = NEW zcl_aig_regra_exemplo( ) io_ctx = ctx( zcl_aig_rg_contexto_falso=>ligada( 'C99' ) ) ).
      CATCH cx_root.
        lv_quebrou = abap_true.
    ENDTRY.
    cl_abap_unit_assert=>assert_true( act = lv_quebrou msg = `ligada, a C99 quebra (o motor captura, RF08)` ).
    cl_abap_unit_assert=>assert_initial( act = rodar( io_regra = NEW zcl_aig_regra_exemplo( ) io_ctx = ctx( VALUE #( ) ) )
                                         msg = `desligada, nao faz nada` ).
  ENDMETHOD.

  METHOD contexto_desligada_nao_conta.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_antes it_regras = VALUE #( )
                                        is_agente = agente( ) iv_alvo = `VBAK` iv_categoria = `VENDAS` ).
    lo->achou( iv_regra = 'C01' iv_texto = `forcado` ).
    cl_abap_unit_assert=>assert_initial( act = lo->achados msg = `a regra desligada nao conta, nem forcando o ACHOU` ).
  ENDMETHOD.

  METHOD contexto_esconder_so_depois.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_antes
                                        it_regras = VALUE #( ( id = 'C01' efeito = 'M' titulo = `T` ) )
                                        iv_alvo = `VBAK` iv_categoria = `VENDAS` ).
    lo->achou( iv_regra = 'C01' iv_texto = `x` iv_versao = 1 ).
    cl_abap_unit_assert=>assert_initial( act = lo->achados msg = `esconder e depois da ferramenta` ).
  ENDMETHOD.

  METHOD descrever_tem_versao.
    DATA lt TYPE zif_aig_rg_contexto=>ty_t_descricao.
    CAST zif_aig_regra( NEW zcl_aig_regra_p11( ) )->descrever( CHANGING ct_regras = lt ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-versao exp = 1 msg = `a regra P tem versao (RF03)` ).
    cl_abap_unit_assert=>assert_equals( act = lt[ 1 ]-produto exp = abap_true msg = `e e do produto` ).
  ENDMETHOD.

  METHOD ca08_avaliar_puro.
    " O fonte de cada metodo das classes de regra: nada que grave, mude o SAP ou leia o banco por fora do contexto.
    " O DESCREVER pode ler o catalogo (e a tela, nao a chamada); o AVALIAR e o aplicar, nao.
    DATA(lt_classes) = VALUE string_table( ( `ZCL_AIG_REGRA_P01` ) ( `ZCL_AIG_REGRA_P02` ) ( `ZCL_AIG_REGRA_P03` )
      ( `ZCL_AIG_REGRA_P04` ) ( `ZCL_AIG_REGRA_P05` ) ( `ZCL_AIG_REGRA_P06` ) ( `ZCL_AIG_REGRA_P07` ) ( `ZCL_AIG_REGRA_P08` )
      ( `ZCL_AIG_REGRA_P09` ) ( `ZCL_AIG_REGRA_P10` ) ( `ZCL_AIG_REGRA_P11` ) ( `ZCL_AIG_REGRA_P12` ) ( `ZCL_AIG_REGRA_P16` )
      ( `ZCL_AIG_REGRA_P17` ) ( `ZCL_AIG_REGRA_P18` ) ( `ZCL_AIG_REGRA_FUNCAO` ) ( `ZCL_AIG_REGRA_EMPRESA` )
      ( `ZCL_CLI_RG_PEDIDO_FDS` ) ).
    " Toda classe de regra entra sozinha, pela mesma lista do motor (a regra nova do cliente tambem; RF13)
    LOOP AT zcl_aig_regras=>classes( ) INTO DATA(lv_nova).
      IF NOT line_exists( lt_classes[ table_line = lv_nova ] ).
        APPEND lv_nova TO lt_classes.
      ENDIF.
    ENDLOOP.
    " A regra so chama o contexto e as classes puras do produto (validacao de 25/11): o resto falha
    DATA(lt_puras) = VALUE string_table( ( `ZCL_AIG_RG_CONTEXTO` ) ( `ZIF_AIG_RG_CONTEXTO` ) ( `ZCL_AIG_POLITICA` )
      ( `ZCL_AIG_REGRA_P12` ) ( `ZCL_CLI_RG_PEDIDO_FDS` ) ( `CL_ABAP_TSTMP` ) ( `ME` ) ( `SUPER` ) ).
    DATA lt_fonte TYPE string_table.
    DATA(lv_vistos) = 0.
    LOOP AT lt_classes INTO DATA(lv_classe).
      DATA(lt_inc) = cl_oo_classname_service=>get_all_method_includes( CONV #( lv_classe ) ).
      LOOP AT lt_inc INTO DATA(ls_inc).
        DATA(lv_metodo) = to_upper( ls_inc-cpdkey-cpdname ).
        IF lv_metodo CS `DESCREVER` OR lv_metodo = `NORMAS`.
          CONTINUE.
        ENDIF.
        READ REPORT ls_inc-incname INTO lt_fonte.
        lv_vistos = lv_vistos + 1.
        LOOP AT lt_fonte INTO DATA(lv_linha).
          DATA(lv_cod) = to_upper( condense( lv_linha ) ).
          IF lv_cod IS INITIAL OR lv_cod(1) = `*` OR lv_cod(1) = `"`.
            CONTINUE.
          ENDIF.
          FIND PCRE `^(INSERT|UPDATE|MODIFY|DELETE|COMMIT|ROLLBACK|CALL FUNCTION|SELECT|OPEN CURSOR|EXEC SQL)\b`
            IN lv_cod.
          cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 4
            msg = |{ lv_classe }->{ lv_metodo } nao e puro: "{ condense( lv_linha ) }"| ).
          FIND PCRE `(NEW|CREATE OBJECT)` IN lv_cod.
          cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 4
            msg = |{ lv_classe }->{ lv_metodo } cria objeto: "{ condense( lv_linha ) }"| ).
          FIND ALL OCCURRENCES OF PCRE `([A-Z0-9_/]+)=>` IN lv_cod RESULTS DATA(lt_chama).
          LOOP AT lt_chama INTO DATA(ls_chama).
            DATA(lv_quem) = substring( val = lv_cod off = ls_chama-submatches[ 1 ]-offset len = ls_chama-submatches[ 1 ]-length ).
            cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_puras[ table_line = lv_quem ] ) )
              msg = |{ lv_classe }->{ lv_metodo } chama { lv_quem }, que nao e o contexto nem classe pura do produto| ).
          ENDLOOP.
        ENDLOOP.
      ENDLOOP.
    ENDLOOP.
    cl_abap_unit_assert=>assert_true( act = xsdbool( lv_vistos >= 30 ) msg = |o teste leu os metodos ({ lv_vistos })| ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_obj_prova2 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md): a segunda prova no S/4.
* CA05 (nenhum titular nas tabelas novas, pelo dicionario), CA06 (a retencao pelo job ZAIG_LIMPEZA, rodado de verdade),
* CA07 (a saude do controle e o residual do risco calculados), CA09 (a evidencia so inclui) e CA12 (o log de tabela e
* a L19 do Raio-X). Prepara antes: a L19 no catalogo e a guarda da porta igual a retencao (365 dias).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CLASS-DATA go_out TYPE REF TO if_oo_adt_classrun_out.
    CLASS-DATA gv_hora TYPE t.
    CLASS-METHODS ok
      IMPORTING iv_ca     TYPE clike
                iv_ok     TYPE abap_bool
                iv_texto  TYPE clike.
    CLASS-METHODS preparar.
    CLASS-METHODS ca05.
    CLASS-METHODS ca06.
    CLASS-METHODS ca07.
    CLASS-METHODS ca09.
    CLASS-METHODS ca12.
ENDCLASS.



CLASS zcl_aig_obj_prova2 IMPLEMENTATION.

  METHOD if_oo_adt_classrun~main.
    go_out = out.
    gv_hora = sy-uzeit.
    TRY.
        preparar( ).
        ca05( ).
        ca07( ).
        ca09( ).
        ca06( ).
        ca12( ).
      CATCH cx_root INTO DATA(lx).
        out->write( |ERRO: { lx->get_text( ) }| ).
    ENDTRY.
    zcl_aig_obj_dados=>fechar_rodada( IMPORTING ev_casos = DATA(lv_rc) ev_pends = DATA(lv_rp) ).
    out->write( |Rodada fechada (dados de prova fora do Painel): { lv_rc } caso(s) e { lv_rp } pendencia(s)| ).
  ENDMETHOD.

  METHOD ok.
    go_out->write( |{ iv_ca } { COND string( WHEN iv_ok = abap_true THEN `OK   ` ELSE `FALHA` ) } { iv_texto }| ).
  ENDMETHOD.

  METHOD preparar.
    " A L19 no catalogo unico, ligada em alertar (vigia L, do Raio-X)
    MODIFY zaig_regra FROM @( VALUE #( regra_id = 'L19' grupo = 'L_CONTA' ordem = 119
      titulo = 'Registro do produto mexido por fora'
      porque = 'Alguem alterou ou apagou o registro das chamadas ou as evidencias sem passar pelo produto: a prova pode ter sido adulterada.'
      referencia = 'Log de tabela do SAP (DBTABLOG)' efeito_padrao = 'A' efeitos = 'AO' ligada_fabrica = abap_true
      disponivel = abap_true como = 'Le o log de alteracao de tabela da ZAIG_EVID, ZAIG_CHAMADA, ZAIG_CH_FATO e ZAIG_CH_ACHADO'
      vigia = 'L' gravidade = 'CRITICA' ) ).
    SELECT SINGLE regra_id FROM zaig_rg_est WHERE regra_id = 'L19' INTO @DATA(lv_ja).
    IF sy-subrc <> 0.
      INSERT zaig_rg_est FROM @( VALUE #( regra_id = 'L19' ligada = abap_true efeito = 'A' alterado_por = sy-uname ) ).
    ENDIF.
    " A guarda antiga da porta (o limpar no initialize) igual a retencao: quem apaga e o job
    UPDATE zaig_config SET guarda_dias = 365 WHERE id = 'ATUAL'.
    COMMIT WORK AND WAIT.
    go_out->write( `Preparado: a L19 no catalogo e ligada; a guarda da porta em 365 dias.` ).
  ENDMETHOD.

  METHOD ca05.
    " O dicionario das tabelas novas e dos campos novos: nenhum elemento de dado nem nome de campo de titular
    DATA lt_tab TYPE RANGE OF tabname.
    lt_tab = VALUE #( sign = 'I' option = 'EQ'
      ( low = 'ZAIG_CONTROLE' ) ( low = 'ZAIG_CTRL_REGRA' ) ( low = 'ZAIG_CTRL_NORMA' ) ( low = 'ZAIG_RISCOS' )
      ( low = 'ZAIG_RISCO_CTRL' ) ( low = 'ZAIG_CASO' ) ( low = 'ZAIG_CASO_ACH' ) ( low = 'ZAIG_PEND' )
      ( low = 'ZAIG_EVID' ) ( low = 'ZAIG_CH_FATO' ) ( low = 'ZAIG_CH_ACHADO' ) ).
    SELECT tabname, fieldname, rollname, domname FROM dd03l
      WHERE tabname IN @lt_tab AND as4local = 'A' AND fieldname NOT LIKE '.%'
      INTO TABLE @DATA(lt_f).
    DATA lt_proib TYPE string_table.
    lt_proib = VALUE #( ( `KUNNR` ) ( `LIFNR` ) ( `PERNR` ) ( `PARTNER` ) ( `BU_PARTNER` ) ( `STCD1` ) ( `STCD2` )
                        ( `CPF` ) ( `CNPJ` ) ( `TITULAR` ) ( `NAME1` ) ( `VALOR` ) ( `SMTP_ADDR` ) ( `TELF1` ) ).
    DATA lt_ruim TYPE string_table.
    LOOP AT lt_f INTO DATA(ls_f).
      LOOP AT lt_proib INTO DATA(lv_p).
        IF ls_f-fieldname CS lv_p OR ls_f-rollname CS lv_p OR ls_f-domname CS lv_p.
          APPEND |{ ls_f-tabname }-{ ls_f-fieldname } ({ ls_f-rollname })| TO lt_ruim.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    SELECT COUNT( DISTINCT tabname ) FROM dd03l WHERE tabname IN @lt_tab AND as4local = 'A' INTO @DATA(lv_ntab).
    ok( iv_ca = 'CA05' iv_ok = xsdbool( lt_ruim IS INITIAL AND lv_ntab = 11 )
        iv_texto = |{ lv_ntab } tabelas novas, { lines( lt_f ) } campos lidos na DD03L; de titular: { COND string( WHEN lt_ruim IS INITIAL THEN `nenhum` ELSE concat_lines_of( table = lt_ruim sep = `, ` ) ) }| ).
    " E o conteudo: nenhum CPF nem CNPJ no texto do achado e no objeto do fato
    SELECT COUNT(*) FROM zaig_ch_achado WHERE texto LIKE '%.%.%-%' INTO @DATA(lv_cpf).
    SELECT COUNT(*) FROM zaig_ch_fato INTO @DATA(lv_fatos).
    ok( iv_ca = 'CA05' iv_ok = xsdbool( lv_cpf = 0 )
        iv_texto = |o conteudo: { lv_fatos } fato(s) gravados so com o objeto e a categoria; { lv_cpf } texto(s) de achado com formato de CPF/CNPJ| ).
  ENDMETHOD.

  METHOD ca07.
    MODIFY zaig_controle FROM TABLE @( VALUE #(
      ( controle_id = 'CPROVA01' titulo = 'Toda IA tem usuario tecnico proprio' dono = 'Dono de prova (Renato)' frequencia_dias = 30 criado_por = sy-uname )
      ( controle_id = 'CPROVA02' titulo = 'Nenhuma IA le tabela de RH' dono = 'Dono de prova (Renato)' frequencia_dias = 30 criado_por = sy-uname )
      ( controle_id = 'CPROVA03' titulo = 'Controle de prova que nunca recebe evidencia' dono = 'Dono de prova (Renato)' frequencia_dias = 30 criado_por = sy-uname ) ) ).
    DELETE FROM zaig_ctrl_regra WHERE controle_id IN ('CPROVA01','CPROVA02','CPROVA03').
    " CPROVA01 mantido pela P02 (ligada); CPROVA02 pela P03 (desligada)
    INSERT zaig_ctrl_regra FROM TABLE @( VALUE #(
      ( controle_id = 'CPROVA01' regra_id = 'P02' origem = 'E' ativa = abap_true alterado_por = sy-uname )
      ( controle_id = 'CPROVA02' regra_id = 'P03' origem = 'E' ativa = abap_true alterado_por = sy-uname )
      ( controle_id = 'CPROVA03' regra_id = 'P02' origem = 'E' ativa = abap_true alterado_por = sy-uname ) ) ).
    MODIFY zaig_ctrl_norma FROM @( VALUE #( controle_id = 'CPROVA01' norma = 'ISO27001' artigo = 'A.5.16' forca = 'I'
                                            texto = 'Gestao de identidades' ) ).
    COMMIT WORK AND WAIT.
    DATA(ls1) = zcl_aig_objetos=>saude_controle( 'CPROVA03' ).
    ok( iv_ca = 'CA07' iv_ok = xsdbool( ls1-estado = zcl_aig_objetos=>c_em_risco ) iv_texto = |CPROVA03 (P02 ligada, sem evidencia): { ls1-texto }| ).
    zcl_aig_objetos=>evid_coletar( iv_tipo = 'FOTO' iv_origem = 'C' iv_controle = 'CPROVA01' iv_ref = 'CPROVA01'
                                   iv_titulo = 'Foto do controle CPROVA01 (prova)' iv_conteudo = 'Regra P02 ligada em alertar' ).
    COMMIT WORK AND WAIT.
    ls1 = zcl_aig_objetos=>saude_controle( 'CPROVA01' ).
    ok( iv_ca = 'CA07' iv_ok = xsdbool( ls1-estado = zcl_aig_objetos=>c_saudavel ) iv_texto = |CPROVA01 (P02 ligada, evidencia de hoje): { ls1-texto }| ).
    DATA(ls2) = zcl_aig_objetos=>saude_controle( 'CPROVA02' ).
    ok( iv_ca = 'CA07' iv_ok = xsdbool( ls2-estado = zcl_aig_objetos=>c_critico ) iv_texto = |CPROVA02 (P03 desligada): { ls2-texto }| ).
    MODIFY zaig_riscos FROM @( VALUE #( risco_id = 'RPROVA01' titulo = 'IA le dado pessoal sem rastro do humano'
                                        dono = 'Dono de prova (Renato)' probabilidade = 4 impacto = 5 alvo = 8 criado_por = sy-uname ) ).
    MODIFY zaig_risco_ctrl FROM TABLE @( VALUE #( ( risco_id = 'RPROVA01' controle_id = 'CPROVA01' reducao = 8 )
                                                  ( risco_id = 'RPROVA01' controle_id = 'CPROVA02' reducao = 6 ) ) ).
    COMMIT WORK AND WAIT.
    DATA(lr) = zcl_aig_objetos=>residual_risco( 'RPROVA01' ).
    ok( iv_ca = 'CA07' iv_ok = xsdbool( lr-inerente = 20 AND lr-residual = 12 )
        iv_texto = |risco RPROVA01: { lr-texto } (o CPROVA02 critico nao reduz)| ).
  ENDMETHOD.

  METHOD ca09.
    SELECT SINGLE mainflag FROM dd02l WHERE tabname = 'ZAIG_EVID' AND as4local = 'A' INTO @DATA(lv_main).
    ok( iv_ca = 'CA09' iv_ok = xsdbool( lv_main = 'N' )
        iv_texto = |ZAIG_EVID: manutencao pelo SE16/SM30 "{ lv_main }" (N = nao permitida)| ).
    DATA(lv_ev) = zcl_aig_objetos=>evid_coletar( iv_tipo = 'FOTO' iv_origem = 'C' iv_controle = 'CPROVA01'
                                                 iv_titulo = 'Evidencia de prova do CA09' iv_conteudo = 'Conteudo original' ).
    COMMIT WORK AND WAIT.
    SELECT SINGLE * FROM zaig_evid WHERE evid_id = @lv_ev INTO @DATA(ls_antes).
    DATA(lr) = zcl_aig_objetos=>evid_validar( lv_ev ).
    ok( iv_ca = 'CA09' iv_ok = xsdbool( lr-ok = abap_false ) iv_texto = |quem coletou ({ sy-uname }) valida: recusado: "{ lr-texto }"| ).
    DATA(ls_t) = zcl_aig_objetos=>calc_evid( iv_estado = 'C' iv_acao = 'ALTERAR' iv_usuario = sy-uname iv_coletado_por = 'OUTRA' ).
    ok( iv_ca = 'CA09' iv_ok = xsdbool( ls_t-ok = abap_false ) iv_texto = |alterar pela classe: recusado: "{ ls_t-texto }"| ).
    " A validacao por outra pessoa e uma linha nova; a evidencia original fica igual
    UPDATE zaig_evid SET coletado_por = 'OUTRA_PESSOA' WHERE evid_id = @lv_ev.
    COMMIT WORK AND WAIT.
    lr = zcl_aig_objetos=>evid_validar( lv_ev ).
    COMMIT WORK AND WAIT.
    SELECT SINGLE * FROM zaig_evid WHERE evid_id = @lv_ev INTO @DATA(ls_depois).
    ok( iv_ca = 'CA09' iv_ok = xsdbool( lr-ok = abap_true AND ls_depois-conteudo = ls_antes-conteudo AND ls_depois-estado = ls_antes-estado
                                        AND zcl_aig_objetos=>estado_evid( lv_ev ) = zcl_aig_objetos=>c_ev_validada )
        iv_texto = |validada por { sy-uname } (coletada por OUTRA_PESSOA): uma linha nova { lr-id }; a original nao mudou (estado gravado "{ ls_depois-estado }", calculado "{ zcl_aig_objetos=>estado_evid( lv_ev ) }")| ).
    go_out->write( `CA09 nota  a troca do coletado_por acima foi feita por fora da classe, de proposito: ela aparece na L19 (CA12)` ).
  ENDMETHOD.

  METHOD ca06.
    " Dados de teste vencidos (2024): o job apaga o vencido e guarda o caso aberto, a pendencia aberta e a evidencia congelada
    DATA(lv_velho) = CONV d( '20240115' ).
    DATA lv_ts TYPE timestampl.
    CONVERT DATE lv_velho TIME '100000' INTO TIME STAMP lv_ts TIME ZONE sy-zonlo.
    DATA(lv_ch) = cl_system_uuid=>create_uuid_x16_static( ).
    INSERT zaig_chamada FROM @( VALUE #( id = lv_ch carimbo = lv_ts dia = lv_velho hora = '100000' agente_id = 'PROVA-OBJETOS'
                                         ferramenta = 'sap_ler_tabela' alvo = 'T001' resultado = 'P' texto = 'Prova CA06' ) ).
    INSERT zaig_ch_fato FROM @( VALUE #( chamada_id = lv_ch objeto = 'T001' tipo = 'TABELA' dia = lv_velho agente_id = 'PROVA-OBJETOS' ) ).
    INSERT zaig_ch_achado FROM @( VALUE #( chamada_id = lv_ch regra_id = 'P02' agente_id = 'PROVA-OBJETOS' dia = lv_velho
                                           carimbo = lv_ts versao = 1 efeito = 'A' pontos = 3 texto = 'Prova CA06' ) ).
    DATA(lv_c_fechado) = cl_system_uuid=>create_uuid_x16_static( ).
    DATA(lv_c_aberto)  = cl_system_uuid=>create_uuid_x16_static( ).
    INSERT zaig_caso FROM TABLE @( VALUE #(
      ( caso_id = lv_c_fechado numero = 'CASO-CA06F' agente_id = 'PROVA-OBJETOS' aberto_em = lv_ts estado = 'F' classificacao = 'E' fechado_em = lv_ts )
      ( caso_id = lv_c_aberto  numero = 'CASO-CA06A' agente_id = 'PROVA-OBJETOS' aberto_em = lv_ts estado = 'A' ) ) ).
    INSERT zaig_caso_ach FROM @( VALUE #( caso_id = lv_c_fechado origem = 'P' ref = 'CA06' regra_id = 'P02' momento = lv_ts pontos = 3 ) ).
    DATA(lv_p) = cl_system_uuid=>create_uuid_x16_static( ).
    INSERT zaig_pend FROM @( VALUE #( pend_id = lv_p numero = 'PEND-CA06' origem = 'C' titulo = 'Prova CA06: pendencia aberta antiga'
                                      dono = sy-uname prazo = lv_velho estado = 'A' criado_por = sy-uname criado_em = lv_ts ) ).
    DATA(lv_e_solta) = cl_system_uuid=>create_uuid_x16_static( ).
    DATA(lv_e_cong)  = cl_system_uuid=>create_uuid_x16_static( ).
    DATA(lv_e_gelo)  = cl_system_uuid=>create_uuid_x16_static( ).
    INSERT zaig_evid FROM TABLE @( VALUE #(
      ( evid_id = lv_e_solta tipo = 'FOTO' origem = 'C' periodo = '202401' titulo = 'Prova CA06: evidencia vencida' estado = 'C' coletado_por = sy-uname coletado_em = lv_ts )
      ( evid_id = lv_e_cong tipo = 'FOTO' origem = 'C' periodo = '202312' titulo = 'Prova CA06: evidencia do periodo congelado' estado = 'C' coletado_por = sy-uname coletado_em = lv_ts )
      ( evid_id = lv_e_gelo tipo = 'CONGELA' origem = 'G' periodo = '202312' congelado_ate = '20271231' titulo = 'Prova CA06: o periodo 202312 congelado ate 2027' estado = 'G' coletado_por = sy-uname coletado_em = lv_ts ) ) ).
    INSERT zaig_rx_achado FROM @( VALUE #( dia = lv_velho hora = '100000' regra = 'L01' usuario = 'PROVA-CA06' ip = '0.0.0.0'
                                           nome = 'Prova CA06' gravidade = 'MEDIA' qtd = 1 ) ).
    COMMIT WORK AND WAIT.

    " O job, agora, como no agendamento
    DATA lv_count TYPE btcjobcnt.
    DATA lv_job TYPE btcjob VALUE 'ZAIG_LIMPEZA_PROVA'.
    CALL FUNCTION 'JOB_OPEN' EXPORTING jobname = lv_job IMPORTING jobcount = lv_count EXCEPTIONS OTHERS = 1.
    CALL FUNCTION 'JOB_SUBMIT' EXPORTING authcknam = sy-uname jobcount = lv_count jobname = lv_job report = 'ZAIG_LIMPEZA'
      EXCEPTIONS OTHERS = 1.
    CALL FUNCTION 'JOB_CLOSE' EXPORTING jobcount = lv_count jobname = lv_job strtimmed = abap_true EXCEPTIONS OTHERS = 1.
    DATA lv_st TYPE btcstatus.
    DO 40 TIMES.
      WAIT UP TO 2 SECONDS.
      SELECT SINGLE status FROM tbtco WHERE jobname = @lv_job AND jobcount = @lv_count INTO @lv_st.
      IF lv_st = 'F' OR lv_st = 'A'.
        EXIT.
      ENDIF.
    ENDDO.
    ok( iv_ca = 'CA06' iv_ok = xsdbool( lv_st = 'F' ) iv_texto = |o job ZAIG_LIMPEZA rodou ({ lv_job } { lv_count }, status { lv_st })| ).

    SELECT COUNT(*) FROM zaig_chamada WHERE id = @lv_ch INTO @DATA(n1).
    SELECT COUNT(*) FROM zaig_ch_fato WHERE chamada_id = @lv_ch INTO @DATA(n2).
    SELECT COUNT(*) FROM zaig_ch_achado WHERE chamada_id = @lv_ch INTO @DATA(n3).
    SELECT COUNT(*) FROM zaig_caso WHERE caso_id = @lv_c_fechado INTO @DATA(n4).
    SELECT COUNT(*) FROM zaig_rx_achado WHERE usuario = 'PROVA-CA06' INTO @DATA(n5).
    SELECT COUNT(*) FROM zaig_evid WHERE evid_id = @lv_e_solta INTO @DATA(n6).
    ok( iv_ca = 'CA06' iv_ok = xsdbool( n1 + n2 + n3 + n4 + n5 + n6 = 0 )
        iv_texto = |o vencido saiu: chamada { n1 }, fato { n2 }, achado { n3 }, caso fechado { n4 }, achado do Raio-X { n5 }, evidencia solta { n6 }| ).
    SELECT COUNT(*) FROM zaig_caso WHERE caso_id = @lv_c_aberto INTO @DATA(k1).
    SELECT COUNT(*) FROM zaig_pend WHERE pend_id = @lv_p INTO @DATA(k2).
    SELECT COUNT(*) FROM zaig_evid WHERE evid_id IN (@lv_e_cong, @lv_e_gelo) INTO @DATA(k3).
    ok( iv_ca = 'CA06' iv_ok = xsdbool( k1 = 1 AND k2 = 1 AND k3 = 2 )
        iv_texto = |ficou: o caso aberto { k1 }, a pendencia aberta { k2 }, a evidencia do periodo congelado e o congelamento { k3 } de 2| ).
    SELECT titulo, conteudo, coletado_em FROM zaig_evid WHERE tipo = 'LIMPEZA' ORDER BY coletado_em DESCENDING
      INTO TABLE @DATA(lt_l) UP TO 1 ROWS.
    ok( iv_ca = 'CA06' iv_ok = xsdbool( lt_l IS NOT INITIAL )
        iv_texto = |o rastro do job: { COND string( WHEN lt_l IS NOT INITIAL THEN |{ lt_l[ 1 ]-titulo }: { lt_l[ 1 ]-conteudo }| ) }| ).
    SELECT COUNT(*) FROM dbtablog WHERE logdate = @sy-datum AND optype = 'D' AND progname = 'ZAIG_LIMPEZA'
      AND tabname IN ('ZAIG_CHAMADA','ZAIG_CH_FATO','ZAIG_CH_ACHADO','ZAIG_EVID') INTO @DATA(lv_dlog).
    go_out->write( |CA06 nota  o log de tabela tem { lv_dlog } exclusao(oes) de hoje pelo programa ZAIG_LIMPEZA| ).
  ENDMETHOD.

  METHOD ca12.
    " Uma alteracao de teste por fora da classe (o fato e o achado so incluem)
    DATA(lv_ch) = cl_system_uuid=>create_uuid_x16_static( ).
    INSERT zaig_ch_achado FROM @( VALUE #( chamada_id = lv_ch regra_id = 'P02' agente_id = 'PROVA-OBJETOS' dia = sy-datum
                                           versao = 1 efeito = 'A' pontos = 3 texto = 'Prova CA12: original' ) ).
    COMMIT WORK AND WAIT.
    UPDATE zaig_ch_achado SET texto = 'Prova CA12: adulterado por fora', pontos = 0 WHERE chamada_id = @lv_ch.
    COMMIT WORK AND WAIT.
    WAIT UP TO 1 SECONDS.
    DATA lt_l TYPE zcl_aig_obj_vigia=>ty_t_log.
    SELECT logdate, logtime, tabname, logkey, username, tcode, progname, optype FROM dbtablog
      WHERE logdate = @sy-datum AND logtime >= @gv_hora
        AND tabname IN ('ZAIG_EVID','ZAIG_CHAMADA','ZAIG_CH_FATO','ZAIG_CH_ACHADO')
      INTO CORRESPONDING FIELDS OF TABLE @lt_l.
    DATA(lt_fora) = zcl_aig_obj_vigia=>por_fora( lt_l ).
    DATA(lv_u) = REDUCE i( INIT n = 0 FOR l IN lt_l WHERE ( optype = 'U' AND tabname = 'ZAIG_CH_ACHADO' ) NEXT n = n + 1 ).
    ok( iv_ca = 'CA12' iv_ok = xsdbool( lv_u > 0 )
        iv_texto = |a alteracao de teste esta no log de tabela: { lines( lt_l ) } linha(s) desde { gv_hora TIME = ISO }, { lv_u } alteracao(oes) na ZAIG_CH_ACHADO| ).
    DATA(lv_job) = REDUCE i( INIT n = 0 FOR f IN lt_fora WHERE ( progname = 'ZAIG_LIMPEZA' ) NEXT n = n + 1 ).
    DATA(lv_jobl) = REDUCE i( INIT n = 0 FOR l IN lt_l WHERE ( progname = 'ZAIG_LIMPEZA' ) NEXT n = n + 1 ).
    ok( iv_ca = 'CA12' iv_ok = xsdbool( lv_job = 0 )
        iv_texto = |a limpeza pelo job nao alerta: { lv_jobl } linha(s) do ZAIG_LIMPEZA no log, { lv_job } contada(s) como por fora| ).
    " A L19 pela coleta do Raio-X desta hora, e o caso
    DATA(lv_h) = CONV t( sy-uzeit(2) && '0000' ).
    DATA(lt_a) = zcl_aig_obj_vigia=>achados( iv_dia = sy-datum iv_de = lv_h iv_ate = CONV t( sy-uzeit(2) && '5959' ) ).
    zcl_aig_rx_coleta=>coletar_hora( iv_dia = sy-datum iv_hora = lv_h ).
    SELECT regra, usuario, gravidade, qtd, detalhe FROM zaig_rx_achado
      WHERE dia = @sy-datum AND hora = @lv_h AND regra = 'L19' INTO TABLE @DATA(lt_rx).
    ok( iv_ca = 'CA12' iv_ok = xsdbool( lt_rx IS NOT INITIAL )
        iv_texto = |a L19 no Raio-X: { lines( lt_a ) } achado(s); gravado: { COND string( WHEN lt_rx IS NOT INITIAL THEN |{ lt_rx[ 1 ]-usuario } { lt_rx[ 1 ]-gravidade } { lt_rx[ 1 ]-detalhe }| ) }| ).
    " So a identidade do teste (o AVALIAR_RAIOX de todos os usuarios e o da coleta)
    DATA(lv_casos) = COND i( WHEN zcl_aig_objetos=>avaliar_caso( 'RXTIEZZI' ) IS NOT INITIAL THEN 1 ELSE 0 ).
    SELECT numero, agente_id, pontos, motivo FROM zaig_caso WHERE estado <> 'F' AND agente_id = 'RXTIEZZI'
      INTO TABLE @DATA(lt_c).
    ok( iv_ca = 'CA12' iv_ok = xsdbool( lt_c IS NOT INITIAL )
        iv_texto = |o alerta vira caso: { lv_casos } identidade(s) avaliada(s) com caso; { COND string( WHEN lt_c IS NOT INITIAL THEN |{ lt_c[ 1 ]-numero } { lt_c[ 1 ]-agente_id } { lt_c[ 1 ]-motivo }| ) }| ).
    " O que tira o rastro (EF 1.2): a gravacao desligada, o log limpo, o RSTBPDEL. Hoje: nada
    DATA(lt_r) = zcl_aig_obj_vigia=>rastro( sy-datum ).
    ok( iv_ca = 'CA12' iv_ok = xsdbool( lt_r IS INITIAL )
        iv_texto = |o rastro inteiro: a gravacao ligada nas quatro tabelas e no rec/client, nenhuma hora sem log, nenhum RSTBPDEL ({ lines( lt_r ) } alerta(s))| ).
  ENDMETHOD.

ENDCLASS.

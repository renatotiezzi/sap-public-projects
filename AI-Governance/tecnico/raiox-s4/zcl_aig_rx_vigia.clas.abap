CLASS zcl_aig_rx_vigia DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Raio-X (AI Governance), 23/11/2026: a vigia da coleta, o aviso por e-mail e o registro do dossie.
* A saude: a ultima coleta, as horas sem coleta, o job, a licenca, o aviso, as excecoes, a guarda e o dossie.
* O aviso: o caso novo de gravidade critica (ou alta, pela configuracao) e a coleta parada viram um e-mail so.
* Desligado por padrao. No modo simular, grava em ZAIG_RX_AVISO o que enviaria e nao envia nada.
* O dossie: cada abertura fica em ZAIG_RX_ACESSO (quem, quando, de quem). Sem o registro, o dossie nao abre.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_id            TYPE c LENGTH 10 VALUE 'ATUAL'.
    "! Por quantos dias ficam o registro dos avisos e o das aberturas de dossie
    CONSTANTS c_dias_registro TYPE i VALUE 365.
    TYPES: BEGIN OF ty_saude,
             ordem       TYPE i,
             item        TYPE c LENGTH 40,
             situacao    TYPE c LENGTH 20,
             criticidade TYPE int1,
             detalhe     TYPE c LENGTH 255,
           END OF ty_saude.
    TYPES ty_t_saude TYPE STANDARD TABLE OF ty_saude WITH EMPTY KEY.
    "! A configuracao deste mandante; sem linha gravada, o padrao (tudo desligado)
    CLASS-METHODS config
      RETURNING VALUE(rs) TYPE zaig_rx_cfg.
    "! Quantas horas fechadas ficaram sem coleta desde a ultima hora coletada (0 = em dia)
    CLASS-METHODS horas_sem_coleta
      RETURNING VALUE(rv) TYPE i.
    "! As linhas da saude do Raio-X
    CLASS-METHODS saude
      RETURNING VALUE(rt) TYPE ty_t_saude.
    "! Avisa o que e novo. iv_simular: grava o que enviaria, sem enviar, qualquer que seja a configuracao
    CLASS-METHODS avisar
      IMPORTING iv_simular    TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rt_msg) TYPE string_table.
    "! Registra a abertura de um dossie, numa conexao propria (grava mesmo em leitura)
    CLASS-METHODS registrar_dossie
      IMPORTING iv_usuario   TYPE csequence
                iv_dia       TYPE d
                iv_de        TYPE t
                iv_ate       TYPE t
                iv_linhas    TYPE i
      RETURNING VALUE(rv_ok) TYPE abap_bool.
  PRIVATE SECTION.
    CLASS-METHODS data_legivel
      IMPORTING iv        TYPE d
      RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS enviar
      IMPORTING iv_assunto          TYPE string
                it_corpo            TYPE string_table
                iv_para             TYPE string
      RETURNING VALUE(rv_resultado) TYPE string.
ENDCLASS.

CLASS zcl_aig_rx_vigia IMPLEMENTATION.
  METHOD config.
    SELECT SINGLE * FROM zaig_rx_cfg WHERE id = @c_id INTO @rs.
    IF sy-subrc <> 0.
      rs = VALUE #( client = sy-mandt id = c_id aviso_modo = 'D' aviso_gravidade = 'C' vigia_horas = 3 ).
    ENDIF.
    IF rs-vigia_horas < 1.
      rs-vigia_horas = 3.
    ENDIF.
  ENDMETHOD.

  METHOD data_legivel.
    rv = |{ iv+6(2) }.{ iv+4(2) }.{ iv(4) }|.
  ENDMETHOD.

  METHOD horas_sem_coleta.
    DATA lv_agora TYPE timestamp.
    DATA lv_ts    TYPE timestamp.
    " A marca de cada hora coletada e a linha de regra OK
    SELECT dia, hora FROM zaig_rx_achado WHERE regra = 'OK'
           ORDER BY dia DESCENDING, hora DESCENDING
           INTO @DATA(ls_ult) UP TO 1 ROWS.
    ENDSELECT.
    IF sy-subrc <> 0.
      rv = 9999.
      RETURN.
    ENDIF.
    GET TIME STAMP FIELD lv_agora.
    CONVERT DATE ls_ult-dia TIME ls_ult-hora INTO TIME STAMP lv_ts TIME ZONE sy-zonlo.
    DATA(lv_secs) = cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = lv_ts ).
    " A hora coletada vai ate o fim dela, e a seguinte so fecha uma hora depois
    rv = lv_secs DIV 3600 - 1.
    IF rv < 0.
      rv = 0.
    ENDIF.
  ENDMETHOD.

  METHOD saude.
    DATA lv_ts   TYPE timestamp.
    DATA lv_dia  TYPE d.
    DATA lv_h    TYPE t.
    DATA lv_n    TYPE i.
    DATA lv_fura TYPE i.
    DATA(ls_cfg) = config( ).

    " 1. A coleta
    DATA(lv_sem) = horas_sem_coleta( ).
    SELECT dia, hora FROM zaig_rx_achado WHERE regra = 'OK'
           ORDER BY dia DESCENDING, hora DESCENDING
           INTO @DATA(ls_ult) UP TO 1 ROWS.
    ENDSELECT.
    IF sy-subrc <> 0.
      APPEND VALUE #( ordem = 1 item = 'Coleta' situacao = 'Nunca rodou' criticidade = 1
                      detalhe = 'Nenhuma hora coletada ainda. Agende o job pela classe ZCL_AIG_RX_COLETA.' ) TO rt.
    ELSE.
      APPEND VALUE #( ordem = 1 item = 'Coleta'
                      situacao = COND #( WHEN lv_sem = 0 THEN 'Em dia' WHEN lv_sem < ls_cfg-vigia_horas THEN 'Atrasada' ELSE 'Parada' )
                      criticidade = COND #( WHEN lv_sem = 0 THEN 3 WHEN lv_sem < ls_cfg-vigia_horas THEN 2 ELSE 1 )
                      detalhe = |A ultima hora coletada: { data_legivel( ls_ult-dia ) }, das { ls_ult-hora(2) }h. Horas fechadas sem coleta desde entao: { lv_sem }. O aviso de coleta parada sai com { ls_cfg-vigia_horas } hora(s).| ) TO rt.
    ENDIF.

    " 2. Os buracos das ultimas 24 horas fechadas
    DATA(lv_de) = CONV d( sy-datum - 2 ).
    SELECT dia, hora FROM zaig_rx_achado WHERE regra = 'OK' AND dia >= @lv_de INTO TABLE @DATA(lt_marcas).
    lv_n = 1.
    WHILE lv_n <= 24.
      GET TIME STAMP FIELD lv_ts.
      lv_ts = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts secs = lv_n * 3600 ).
      CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_dia TIME lv_h.
      lv_h = lv_h(2) && '0000'.
      IF NOT line_exists( lt_marcas[ dia = lv_dia hora = lv_h ] ).
        lv_fura = lv_fura + 1.
      ENDIF.
      lv_n = lv_n + 1.
    ENDWHILE.
    APPEND VALUE #( ordem = 2 item = 'Horas sem coleta (24 h)'
                    situacao = COND #( WHEN lv_fura = 0 THEN 'Completa' ELSE 'Com buraco' )
                    criticidade = COND #( WHEN lv_fura = 0 THEN 3 WHEN lv_fura <= 2 THEN 2 ELSE 1 )
                    detalhe = |Das ultimas 24 horas fechadas, { 24 - lv_fura } foram coletadas e { lv_fura } ficaram sem coleta. A hora sem coleta nao aparece nos casos.| ) TO rt.

    " 3. O job
    SELECT sdlstrtdt, sdlstrttm FROM tbtco
           WHERE jobname = @zcl_aig_rx_coleta=>c_job AND ( status = 'S' OR status = 'R' OR status = 'Y' )
           ORDER BY sdlstrtdt, sdlstrttm
           INTO TABLE @DATA(lt_job).
    SELECT status, enddate, endtime FROM tbtco
           WHERE jobname = @zcl_aig_rx_coleta=>c_job AND ( status = 'F' OR status = 'A' )
           ORDER BY enddate DESCENDING, endtime DESCENDING
           INTO @DATA(ls_fim) UP TO 1 ROWS.
    ENDSELECT.
    DATA(lv_fim) = COND string( WHEN ls_fim-enddate IS INITIAL THEN `Nenhuma rodada terminada ainda.`
                                ELSE |A ultima rodada: { data_legivel( ls_fim-enddate ) } { ls_fim-endtime(2) }:{ ls_fim-endtime+2(2) }, { COND string( WHEN ls_fim-status = 'A' THEN `cancelada` ELSE `terminada` ) }.| ).
    IF lt_job IS INITIAL.
      APPEND VALUE #( ordem = 3 item = 'Job da coleta' situacao = 'Sem job' criticidade = 1
                      detalhe = |O job { zcl_aig_rx_coleta=>c_job } nao esta agendado. { lv_fim }| ) TO rt.
    ELSE.
      DATA(ls_job) = lt_job[ 1 ].
      APPEND VALUE #( ordem = 3 item = 'Job da coleta'
                      situacao = COND #( WHEN ls_fim-status = 'A' THEN 'Cancelou' ELSE 'Agendado' )
                      criticidade = COND #( WHEN ls_fim-status = 'A' THEN 2 ELSE 3 )
                      detalhe = |A proxima rodada: { data_legivel( ls_job-sdlstrtdt ) } { ls_job-sdlstrttm(2) }:{ ls_job-sdlstrttm+2(2) }. { lv_fim }| ) TO rt.
    ENDIF.

    " 4. A licenca
    DATA(ls_lic) = zcl_aig_licenca=>conferir( ).
    IF ls_lic-valida = abap_false.
      APPEND VALUE #( ordem = 4 item = 'Licenca' situacao = 'Sem licenca' criticidade = 1
                      detalhe = |{ ls_lic-motivo } Sem licenca valida a coleta nao roda.| ) TO rt.
    ELSE.
      DATA(lv_dias) = ls_lic-validade - sy-datum.
      APPEND VALUE #( ordem = 4 item = 'Licenca'
                      situacao = COND #( WHEN lv_dias <= 30 THEN 'A vencer' ELSE 'Valida' )
                      criticidade = COND #( WHEN lv_dias <= 30 THEN 2 ELSE 3 )
                      detalhe = |Vale ate { data_legivel( ls_lic-validade ) } ({ lv_dias } dia(s)), para { ls_lic-cliente }.| ) TO rt.
    ENDIF.

    " 5. O aviso por e-mail
    DATA(lv_para) = condense( ls_cfg-destinatarios ).
    SELECT COUNT(*) FROM zaig_rx_aviso INTO @DATA(lv_avisos).
    SELECT MAX( criado_em ) FROM zaig_rx_aviso INTO @DATA(lv_ult_aviso).
    DATA(lv_txt_avisos) = COND string( WHEN lv_avisos = 0 THEN `Nenhum aviso registrado ainda.`
                                       ELSE |{ lv_avisos } aviso(s) no registro; o ultimo em { lv_ult_aviso TIMESTAMP = USER TIMEZONE = sy-zonlo }.| ).
    DATA(lv_quais) = COND string( WHEN ls_cfg-aviso_gravidade = 'A' THEN `caso de gravidade alta ou critica` ELSE `caso de gravidade critica` ).
    CASE ls_cfg-aviso_modo.
      WHEN 'E'.
        APPEND VALUE #( ordem = 5 item = 'Aviso por e-mail'
                        situacao = COND #( WHEN lv_para IS INITIAL THEN 'Sem destinatario' ELSE 'Ligado' )
                        criticidade = COND #( WHEN lv_para IS INITIAL THEN 1 ELSE 3 )
                        detalhe = |Envia e-mail a cada { lv_quais } e quando a coleta para. Para: { lv_para }. { lv_txt_avisos }| ) TO rt.
      WHEN 'S'.
        APPEND VALUE #( ordem = 5 item = 'Aviso por e-mail' situacao = 'Simulando' criticidade = 2
                        detalhe = |Grava o que enviaria a cada { lv_quais }, sem enviar nada. { lv_txt_avisos }| ) TO rt.
      WHEN OTHERS.
        APPEND VALUE #( ordem = 5 item = 'Aviso por e-mail' situacao = 'Desligado' criticidade = 0
                        detalhe = |Nenhum e-mail sai. Ligue na aba Configuracao. { lv_txt_avisos }| ) TO rt.
    ENDCASE.

    " 6. As excecoes
    DATA(lv_em7) = CONV d( sy-datum + 7 ).
    SELECT COUNT(*) FROM zaig_rx_exc WHERE valido_ate >= @sy-datum INTO @DATA(lv_valem).
    SELECT COUNT(*) FROM zaig_rx_exc WHERE valido_ate >= @sy-datum AND valido_ate <= @lv_em7 INTO @DATA(lv_vencendo).
    SELECT COUNT(*) FROM zaig_rx_exc WHERE valido_ate < @sy-datum INTO @DATA(lv_vencidas).
    APPEND VALUE #( ordem = 6 item = 'Excecoes'
                    situacao = COND #( WHEN lv_vencendo > 0 THEN 'A vencer' WHEN lv_valem = 0 THEN 'Nenhuma' ELSE 'Em dia' )
                    criticidade = COND #( WHEN lv_vencendo > 0 THEN 2 WHEN lv_valem = 0 THEN 0 ELSE 3 )
                    detalhe = |{ lv_valem } excecao(oes) valendo, { lv_vencendo } vencem em ate 7 dias e { lv_vencidas } ja venceram. O achado da excecao vencida volta a contar como caso.| ) TO rt.

    " 7. A guarda dos achados
    SELECT COUNT(*) FROM zaig_rx_achado WHERE regra <> 'OK' INTO @DATA(lv_linhas).
    SELECT MIN( dia ) FROM zaig_rx_achado WHERE regra <> 'OK' INTO @DATA(lv_velha).
    DATA(lv_lim) = CONV d( sy-datum - zcl_aig_rx_coleta=>c_dias_guarda - 1 ).
    APPEND VALUE #( ordem = 7 item = 'Guarda dos achados'
                    situacao = COND #( WHEN lv_linhas = 0 THEN 'Vazia' WHEN lv_velha < lv_lim THEN 'Fora da guarda' ELSE 'Em dia' )
                    criticidade = COND #( WHEN lv_linhas = 0 THEN 0 WHEN lv_velha < lv_lim THEN 2 ELSE 3 )
                    detalhe = COND #( WHEN lv_linhas = 0 THEN `Nenhum achado gravado.`
                                      ELSE |{ lv_linhas } linha(s) gravada(s); a mais velha e de { data_legivel( lv_velha ) }. A guarda e de { zcl_aig_rx_coleta=>c_dias_guarda } dias: o que passa disso e apagado pela coleta.| ) ) TO rt.

    " 8. O dossie
    SELECT COUNT(*) FROM zaig_rx_acesso INTO @DATA(lv_acessos).
    SELECT COUNT( DISTINCT quem ) FROM zaig_rx_acesso INTO @DATA(lv_quem).
    SELECT MAX( quando ) FROM zaig_rx_acesso INTO @DATA(lv_ult_acesso).
    APPEND VALUE #( ordem = 8 item = 'Dossie aberto' situacao = 'Registrado' criticidade = 0
                    detalhe = COND #( WHEN lv_acessos = 0 THEN `Ninguem abriu um dossie ainda. Cada abertura fica registrada: quem, quando e de quem.`
                                      ELSE |{ lv_acessos } abertura(s) por { lv_quem } pessoa(s); a ultima em { lv_ult_acesso TIMESTAMP = USER TIMEZONE = sy-zonlo }. O registro fica { c_dias_registro } dias, na aba Registro.| ) ) TO rt.
  ENDMETHOD.

  METHOD avisar.
    DATA lt_novos TYPE STANDARD TABLE OF zaig_rx_aviso WITH EMPTY KEY.
    DATA lt_corpo TYPE string_table.
    DATA lv_tslim TYPE timestampl.
    DATA lv_agora TYPE timestampl.
    DATA lv_res   TYPE string.
    DATA(ls_cfg) = config( ).
    DATA(lv_modo) = COND char1( WHEN iv_simular = abap_true THEN 'S' ELSE ls_cfg-aviso_modo ).

    " A guarda dos registros: o aviso e a abertura de dossie com mais de um ano saem
    DATA(lv_lim) = CONV d( sy-datum - c_dias_registro ).
    CONVERT DATE lv_lim TIME '000000' INTO TIME STAMP lv_tslim TIME ZONE sy-zonlo.
    DELETE FROM zaig_rx_aviso WHERE criado_em < @lv_tslim.
    DELETE FROM zaig_rx_acesso WHERE quando < @lv_tslim.
    COMMIT WORK.

    IF lv_modo <> 'S' AND lv_modo <> 'E'.
      APPEND `Aviso desligado: nada a fazer.` TO rt_msg.
      RETURN.
    ENDIF.

    DATA(lv_min) = COND i( WHEN ls_cfg-aviso_gravidade = 'A' THEN 2 ELSE 3 ).
    DATA(lv_de)  = CONV d( sy-datum - 1 ).
    SELECT tipo, dia, usuario, gravidade FROM zaig_rx_aviso
           WHERE dia >= @lv_de AND modo = @lv_modo
           INTO TABLE @DATA(lt_ja).

    " Os casos abertos de ontem e de hoje, da gravidade pedida para cima
    SELECT Dia, Usuario, TipoUsuario, GravidadeNum, Regras, Vezes
           FROM zaig_rx_i_caso WITH PRIVILEGED ACCESS
           WHERE Dia >= @lv_de AND GravidadeNum >= @lv_min
           ORDER BY Dia DESCENDING, GravidadeNum DESCENDING, Regras DESCENDING
           INTO TABLE @DATA(lt_casos).
    LOOP AT lt_casos INTO DATA(ls_c).
      DATA(lv_grav) = COND char8( WHEN ls_c-GravidadeNum >= 3 THEN 'CRITICA' WHEN ls_c-GravidadeNum = 2 THEN 'ALTA' ELSE 'MEDIA' ).
      IF line_exists( lt_ja[ tipo = 'CASO' dia = ls_c-Dia usuario = ls_c-Usuario gravidade = lv_grav ] ).
        CONTINUE.
      ENDIF.
      APPEND VALUE #( tipo = 'CASO' dia = ls_c-Dia usuario = ls_c-Usuario gravidade = lv_grav
                      regras = ls_c-Regras vezes = ls_c-Vezes ) TO lt_novos.
      APPEND |- { data_legivel( ls_c-Dia ) }  { ls_c-Usuario } ({ ls_c-TipoUsuario }): gravidade { lv_grav }, { ls_c-Regras } regra(s), { ls_c-Vezes } vez(es)| TO lt_corpo.
    ENDLOOP.

    " A coleta parada
    DATA(lv_sem) = horas_sem_coleta( ).
    IF lv_sem >= ls_cfg-vigia_horas AND NOT line_exists( lt_ja[ tipo = 'COLETA' dia = sy-datum ] ).
      APPEND VALUE #( tipo = 'COLETA' dia = sy-datum usuario = '(coleta)' gravidade = 'ALTA' vezes = lv_sem ) TO lt_novos.
      APPEND |- A coleta do Raio-X esta parada: { lv_sem } hora(s) fechada(s) sem coleta. Enquanto isso, nenhum caso novo aparece.| TO lt_corpo.
    ENDIF.

    IF lt_novos IS INITIAL.
      APPEND `Nada novo para avisar.` TO rt_msg.
      RETURN.
    ENDIF.

    DATA(lv_assunto) = |AI Governance Raio-X { sy-sysid }/{ sy-mandt }: { lines( lt_novos ) } aviso(s)|.
    INSERT |O Raio-X do sistema { sy-sysid }, mandante { sy-mandt }, achou o que segue:| INTO lt_corpo INDEX 1.
    INSERT `` INTO lt_corpo INDEX 2.
    APPEND `` TO lt_corpo.
    APPEND `Abra o app Raio-X para ver o caso e o dossie. Este aviso sai do proprio SAP: nenhum dado sai do ambiente.` TO lt_corpo.

    DATA(lv_para) = condense( CONV string( ls_cfg-destinatarios ) ).
    IF lv_modo = 'E'.
      IF lv_para IS INITIAL.
        lv_res = `Sem destinatario na configuracao: nada enviado.`.
      ELSE.
        lv_res = enviar( iv_assunto = lv_assunto it_corpo = lt_corpo iv_para = lv_para ).
      ENDIF.
    ELSE.
      lv_res = COND #( WHEN lv_para IS INITIAL THEN `Simulado: nada enviado (sem destinatario na configuracao).`
                       ELSE |Simulado: nada enviado. Iria para { lv_para }.| ).
    ENDIF.

    GET TIME STAMP FIELD lv_agora.
    LOOP AT lt_novos ASSIGNING FIELD-SYMBOL(<n>).
      TRY.
          <n>-aviso_id = cl_system_uuid=>create_uuid_x16_static( ).
        CATCH cx_uuid_error.
          CONTINUE.
      ENDTRY.
      <n>-client        = sy-mandt.
      <n>-modo          = lv_modo.
      <n>-destinatarios = lv_para.
      <n>-resultado     = lv_res.
      <n>-criado_em     = lv_agora.
      <n>-criado_por    = sy-uname.
    ENDLOOP.
    DELETE lt_novos WHERE aviso_id IS INITIAL.
    INSERT zaig_rx_aviso FROM TABLE @lt_novos.
    COMMIT WORK.

    APPEND lv_assunto TO rt_msg.
    APPEND LINES OF lt_corpo TO rt_msg.
    APPEND lv_res TO rt_msg.
  ENDMETHOD.

  METHOD enviar.
    DATA lt_txt TYPE soli_tab.
    DATA lv_n   TYPE i.
    TRY.
        LOOP AT it_corpo INTO DATA(lv_l).
          APPEND VALUE #( line = lv_l ) TO lt_txt.
        ENDLOOP.
        DATA(lo_req) = cl_bcs=>create_persistent( ).
        DATA(lo_doc) = cl_document_bcs=>create_document( i_type = 'RAW' i_text = lt_txt
                                                         i_subject = CONV so_obj_des( iv_assunto ) ).
        lo_req->set_document( lo_doc ).
        SPLIT iv_para AT ';' INTO TABLE DATA(lt_para).
        LOOP AT lt_para INTO DATA(lv_p).
          lv_p = replace( val = lv_p sub = ` ` with = `` occ = 0 ).
          IF lv_p IS INITIAL.
            CONTINUE.
          ENDIF.
          lo_req->add_recipient( cl_cam_address_bcs=>create_internet_address( CONV ad_smtpadr( lv_p ) ) ).
          lv_n = lv_n + 1.
        ENDLOOP.
        IF lv_n = 0.
          rv_resultado = `Sem destinatario valido: nada enviado.`.
          RETURN.
        ENDIF.
        lo_req->set_send_immediately( abap_true ).
        lo_req->send( ).
        rv_resultado = |Enviado a { lv_n } destinatario(s).|.
      CATCH cx_bcs INTO DATA(lx).
        rv_resultado = |O envio falhou: { lx->get_text( ) }|.
    ENDTRY.
  ENDMETHOD.

  METHOD registrar_dossie.
    DATA ls      TYPE zaig_rx_acesso.
    DATA lv_con  TYPE dbcon_name VALUE 'R/3*AIG_RX'.
    TRY.
        ls-client        = sy-mandt.
        ls-acesso_id     = cl_system_uuid=>create_uuid_x16_static( ).
        ls-quem          = sy-uname.
        ls-usuario_visto = iv_usuario.
        ls-dia           = iv_dia.
        ls-hora_de       = iv_de.
        ls-hora_ate      = iv_ate.
        ls-linhas        = iv_linhas.
        GET TIME STAMP FIELD ls-quando.
        " Conexao propria: o registro e gravado mesmo que a leitura que o pediu nao grave nada
        INSERT zaig_rx_acesso CONNECTION (lv_con) FROM @ls.
        COMMIT CONNECTION (lv_con).
        rv_ok = abap_true.
      CATCH cx_root.
        rv_ok = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    " A instalacao: grava a configuracao padrao (tudo desligado) se ainda nao houver, e mostra a saude
    SELECT SINGLE id FROM zaig_rx_cfg WHERE id = @c_id INTO @DATA(lv_id).
    IF sy-subrc <> 0.
      DATA(ls_cfg) = config( ).
      GET TIME STAMP FIELD ls_cfg-alterado_em.
      ls_cfg-local_alterado_em = ls_cfg-alterado_em.
      ls_cfg-alterado_por = sy-uname.
      INSERT zaig_rx_cfg FROM @ls_cfg.
      COMMIT WORK.
      out->write( `Configuracao padrao gravada: aviso desligado, so critica, coleta parada com 3 horas.` ).
    ELSE.
      out->write( `Configuracao ja existe: nada mudou.` ).
    ENDIF.
    LOOP AT saude( ) INTO DATA(ls_item).
      out->write( |{ ls_item-item }: { ls_item-situacao } - { ls_item-detalhe }| ).
    ENDLOOP.
  ENDMETHOD.

  METHOD if_rap_query_provider~select.
    " A entidade ZAIG_RX_C_SAUDE: as linhas da saude, lidas na hora
    DATA lt_pag TYPE ty_t_saude.
    TRY.
        DATA(lt_filtro) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_filtro.
    ENDTRY.
    DATA(lt_sort)  = io_request->get_sort_elements( ).
    DATA(lt_saude) = saude( ).
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      lt_saude = VALUE #( ( ordem = 1 item = 'Sem autorizacao' situacao = 'Sem acesso' criticidade = 1
                            detalhe = 'A saude do Raio-X so aparece para quem le o registro de auditoria (S_ADMI_FCD = AUDD).' ) ).
    ENDIF.
    LOOP AT lt_filtro INTO DATA(ls_f) WHERE name = 'ORDEM'.
      DATA lr_ordem TYPE RANGE OF i.
      lr_ordem = CORRESPONDING #( ls_f-range ).
      DELETE lt_saude WHERE ordem NOT IN lr_ordem.
    ENDLOOP.
    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_saude ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      DATA(lv_ini) = io_request->get_paging( )->get_offset( ) + 1.
      DATA(lv_tam) = io_request->get_paging( )->get_page_size( ).
      LOOP AT lt_saude INTO DATA(ls_s) FROM lv_ini.
        IF lv_tam <> if_rap_query_paging=>page_size_unlimited AND lines( lt_pag ) >= lv_tam.
          EXIT.
        ENDIF.
        APPEND ls_s TO lt_pag.
      ENDLOOP.
      io_response->set_data( lt_pag ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.


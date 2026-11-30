CLASS zcl_rievo_raiox_query DEFINITION PUBLIC FINAL CREATE PUBLIC.
* A consulta do app do Raio-X no FLP: as entidades ZI_RIEVO_RAIOX_ACHADO e ZI_RIEVO_RAIOX_DOSSIE
* nao tem tabela; a leitura roda o motor (ZCL_RIEVO_RAIOX) na janela pedida.
  PUBLIC SECTION.
    INTERFACES if_rap_query_provider.
  PRIVATE SECTION.
    TYPES ty_t_achado TYPE STANDARD TABLE OF zi_rievo_raiox_achado WITH EMPTY KEY.
    TYPES ty_t_dossie TYPE STANDARD TABLE OF zi_rievo_raiox_dossie WITH EMPTY KEY.
    CLASS-METHODS janela
      IMPORTING it_filtro TYPE if_rap_query_filter=>tt_name_range_pairs
      EXPORTING ev_dia    TYPE d
                ev_de     TYPE t
                ev_ate    TYPE t.
    CLASS-METHODS hora_legivel
      IMPORTING iv        TYPE csequence
      RETURNING VALUE(rv) TYPE string.
    METHODS achados
      IMPORTING io_request  TYPE REF TO if_rap_query_request
                io_response TYPE REF TO if_rap_query_response
      RAISING   cx_rap_query_provider.
    METHODS dossie
      IMPORTING io_request  TYPE REF TO if_rap_query_request
                io_response TYPE REF TO if_rap_query_response
      RAISING   cx_rap_query_provider.
ENDCLASS.

CLASS zcl_rievo_raiox_query IMPLEMENTATION.
  METHOD if_rap_query_provider~select.
    CASE io_request->get_entity_id( ).
      WHEN 'ZI_RIEVO_RAIOX_ACHADO'.
        achados( io_request = io_request io_response = io_response ).
      WHEN 'ZI_RIEVO_RAIOX_DOSSIE'.
        dossie( io_request = io_request io_response = io_response ).
    ENDCASE.
  ENDMETHOD.

  METHOD janela.
    " Sem filtro: hoje, a ultima hora. Com o dia e sem as horas: o dia inteiro.
    DATA lv_hora_dada TYPE abap_bool.
    DATA lv_dia_dado  TYPE abap_bool.
    ev_dia = sy-datum.
    ev_ate = sy-uzeit.
    ev_de  = sy-uzeit - 3600.
    IF ev_de > ev_ate.
      ev_de = '000000'.
    ENDIF.
    LOOP AT it_filtro INTO DATA(ls_f).
      READ TABLE ls_f-range INTO DATA(ls_r) INDEX 1.
      IF sy-subrc <> 0 OR ls_r-low IS INITIAL.
        CONTINUE.
      ENDIF.
      CASE ls_f-name.
        WHEN 'DIA'.
          ev_dia = ls_r-low.
          lv_dia_dado = abap_true.
        WHEN 'HORADE'.
          ev_de = ls_r-low.
          lv_hora_dada = abap_true.
          IF ls_r-option = 'BT' AND ls_r-high IS NOT INITIAL.
            ev_ate = ls_r-high.
          ENDIF.
        WHEN 'HORAATE'.
          ev_ate = ls_r-low.
          lv_hora_dada = abap_true.
      ENDCASE.
    ENDLOOP.
    " Com o dia pedido e sem as horas, o dia inteiro, mesmo sendo hoje (a pagina do caso, 23/11/2026)
    IF ( ev_dia <> sy-datum OR lv_dia_dado = abap_true ) AND lv_hora_dada = abap_false.
      ev_de  = '000000'.
      ev_ate = '235959'.
    ENDIF.
  ENDMETHOD.

  METHOD hora_legivel.
    " AAAAMMDDhhmmss -> DD.MM.AAAA hh:mm:ss
    IF strlen( iv ) < 14.
      rv = iv.
      RETURN.
    ENDIF.
    rv = |{ iv+6(2) }.{ iv+4(2) }.{ iv(4) } { iv+8(2) }:{ iv+10(2) }:{ iv+12(2) }|.
  ENDMETHOD.

  METHOD achados.
    DATA lt_filtro TYPE if_rap_query_filter=>tt_name_range_pairs.
    DATA lt_r_user TYPE susr_t_range_4_xubname.
    DATA lr_regra  TYPE RANGE OF zi_rievo_raiox_achado-regra.
    DATA lr_grav   TYPE RANGE OF zi_rievo_raiox_achado-gravidade.
    DATA lr_ip     TYPE RANGE OF zi_rievo_raiox_achado-ip.
    DATA lt_a      TYPE zcl_rievo_raiox=>ty_t_achados.
    DATA lt_out    TYPE ty_t_achado.
    DATA lt_ord    TYPE ty_t_achado.
    DATA lv_dia    TYPE d.
    DATA lv_de     TYPE t.
    DATA lv_ate    TYPE t.

    TRY.
        lt_filtro = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_filtro.
    ENDTRY.
    janela( EXPORTING it_filtro = lt_filtro IMPORTING ev_dia = lv_dia ev_de = lv_de ev_ate = lv_ate ).
    LOOP AT lt_filtro INTO DATA(ls_f).
      CASE ls_f-name.
        WHEN 'USUARIO'.
          lt_r_user = CORRESPONDING #( ls_f-range ).
        WHEN 'REGRA'.
          lr_regra = CORRESPONDING #( ls_f-range ).
        WHEN 'GRAVIDADE'.
          lr_grav = CORRESPONDING #( ls_f-range ).
        WHEN 'IP'.
          lr_ip = CORRESPONDING #( ls_f-range ).
      ENDCASE.
    ENDLOOP.

    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      " Sem a autorizacao da SM20 o motor devolve so o aviso
      zcl_rievo_raiox=>executar( EXPORTING iv_de = lv_dia iv_hora_de = lv_de iv_ate = lv_dia iv_hora_ate = lv_ate
                                 IMPORTING et_achados = lt_a ).
    ELSE.
      " As horas ja coletadas vem da ZRIEVO_ACHADO; da primeira hora sem coleta em diante, o motor ao vivo
      DATA lv_h        TYPE t.
      DATA lv_h0       TYPE t.
      DATA lv_vivo     TYPE t.
      DATA lv_tem_vivo TYPE abap_bool.
      DATA lv_ini_c    TYPE c LENGTH 14.
      DATA lv_fim_c    TYPE c LENGTH 14.
      DATA lv_u        TYPE xubname.
      DATA lt_db       TYPE STANDARD TABLE OF zrievo_achado WITH EMPTY KEY.
      DATA lt_vivo     TYPE zcl_rievo_raiox=>ty_t_achados.
      lv_h0 = lv_de(2) && '0000'.
      lv_h  = lv_h0.
      DO 24 TIMES.
        IF lv_h > lv_ate.
          EXIT.
        ENDIF.
        SELECT SINGLE @abap_true FROM zrievo_achado
               WHERE dia = @lv_dia AND hora = @lv_h AND regra = 'OK' INTO @DATA(lv_ok).
        IF sy-subrc <> 0.
          lv_vivo = lv_h.
          lv_tem_vivo = abap_true.
          EXIT.
        ENDIF.
        lv_h = lv_h + 3600.
        IF lv_h = '000000'.
          EXIT.
        ENDIF.
      ENDDO.
      lv_ini_c = |{ lv_dia }{ lv_de }|.
      lv_fim_c = |{ lv_dia }{ lv_ate }|.
      IF lv_tem_vivo = abap_true.
        SELECT * FROM zrievo_achado
               WHERE dia = @lv_dia AND hora >= @lv_h0 AND hora < @lv_vivo AND regra <> 'OK'
                 AND ultimo >= @lv_ini_c AND primeiro <= @lv_fim_c
               INTO TABLE @lt_db.
      ELSE.
        SELECT * FROM zrievo_achado
               WHERE dia = @lv_dia AND hora >= @lv_h0 AND regra <> 'OK'
                 AND ultimo >= @lv_ini_c AND primeiro <= @lv_fim_c
               INTO TABLE @lt_db.
      ENDIF.
      LOOP AT lt_db INTO DATA(ls_db).
        lv_u = ls_db-usuario.
        IF lt_r_user IS NOT INITIAL AND lv_u NOT IN lt_r_user.
          CONTINUE.
        ENDIF.
        APPEND CORRESPONDING zcl_rievo_raiox=>ty_achado( ls_db ) TO lt_a.
      ENDLOOP.
      IF lv_tem_vivo = abap_true.
        IF lv_vivo < lv_de.
          lv_vivo = lv_de.
        ENDIF.
        zcl_rievo_raiox=>executar( EXPORTING iv_de = lv_dia iv_hora_de = lv_vivo iv_ate = lv_dia iv_hora_ate = lv_ate
                                             it_r_user = lt_r_user
                                   IMPORTING et_achados = lt_vivo ).
        APPEND LINES OF lt_vivo TO lt_a.
      ENDIF.
    ENDIF.

    LOOP AT lt_a INTO DATA(ls_a).
      IF ls_a-regra NOT IN lr_regra OR ls_a-gravidade NOT IN lr_grav OR ls_a-ip NOT IN lr_ip.
        CONTINUE.
      ENDIF.
      READ TABLE lt_out ASSIGNING FIELD-SYMBOL(<o>)
           WITH KEY regra = ls_a-regra usuario = ls_a-usuario ip = ls_a-ip.
      IF sy-subrc = 0.
        " O mesmo achado em mais de uma linha do motor: soma e alarga o periodo
        <o>-quantidade = <o>-quantidade + ls_a-qtd.
        IF hora_legivel( ls_a-ultimo ) > <o>-ultimo.
          <o>-ultimo = hora_legivel( ls_a-ultimo ).
        ENDIF.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( dia = lv_dia horade = lv_de horaate = lv_ate
                      regra = ls_a-regra usuario = ls_a-usuario ip = ls_a-ip
                      nome = ls_a-nome gravidade = ls_a-gravidade
                      criticidade = SWITCH #( ls_a-gravidade WHEN 'CRITICA' OR 'ALTA' THEN 1 WHEN 'MEDIA' THEN 2 ELSE 0 )
                      quantidade = ls_a-qtd
                      primeiro = hora_legivel( ls_a-primeiro ) ultimo = hora_legivel( ls_a-ultimo )
                      detalhe = ls_a-detalhe terminal = ls_a-terminal eventos = ls_a-eventos
                      pedidolupa = zcl_rievo_raiox=>pedido_do_filtro( CONV #( ls_a-usuario ) ) ) TO lt_out.
    ENDLOOP.

    " A ordem: a gravidade primeiro (critica, alta, media), ou a que a tela pedir
    DATA(lt_sort) = io_request->get_sort_elements( ).
    IF lt_sort IS INITIAL.
      LOOP AT VALUE string_table( ( `CRITICA` ) ( `ALTA` ) ( `MEDIA` ) ) INTO DATA(lv_g).
        LOOP AT lt_out INTO DATA(ls_o) WHERE gravidade = lv_g.
          APPEND ls_o TO lt_ord.
        ENDLOOP.
      ENDLOOP.
      LOOP AT lt_out INTO ls_o WHERE gravidade <> 'CRITICA' AND gravidade <> 'ALTA' AND gravidade <> 'MEDIA'.
        APPEND ls_o TO lt_ord.
      ENDLOOP.
      lt_out = lt_ord.
    ELSE.
      DATA lt_otab TYPE abap_sortorder_tab.
      LOOP AT lt_sort INTO DATA(ls_s).
        APPEND VALUE #( name = ls_s-element_name descending = ls_s-descending ) TO lt_otab.
      ENDLOOP.
      SORT lt_out BY (lt_otab).
    ENDIF.

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_out ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      DATA(lv_ini) = io_request->get_paging( )->get_offset( ) + 1.
      DATA(lv_tam) = io_request->get_paging( )->get_page_size( ).
      DATA lt_pag TYPE ty_t_achado.
      LOOP AT lt_out INTO ls_o FROM lv_ini.
        IF lv_tam <> if_rap_query_paging=>page_size_unlimited AND lines( lt_pag ) >= lv_tam.
          EXIT.
        ENDIF.
        APPEND ls_o TO lt_pag.
      ENDLOOP.
      io_response->set_data( lt_pag ).
    ENDIF.
  ENDMETHOD.

  METHOD dossie.
    DATA lt_filtro TYPE if_rap_query_filter=>tt_name_range_pairs.
    DATA lt_lin    TYPE zcl_rievo_raiox=>ty_t_dossie.
    DATA lt_out    TYPE ty_t_dossie.
    DATA lv_dia    TYPE d.
    DATA lv_de     TYPE t.
    DATA lv_ate    TYPE t.
    DATA lv_user   TYPE xubname.
    DATA lv_filtro TYPE string.

    TRY.
        lt_filtro = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range.
        CLEAR lt_filtro.
    ENDTRY.
    janela( EXPORTING it_filtro = lt_filtro IMPORTING ev_dia = lv_dia ev_de = lv_de ev_ate = lv_ate ).
    READ TABLE lt_filtro INTO DATA(ls_f) WITH KEY name = 'USUARIO'.
    IF sy-subrc = 0.
      READ TABLE ls_f-range INTO DATA(ls_r) INDEX 1.
      IF sy-subrc = 0.
        lv_user = ls_r-low.
      ENDIF.
    ENDIF.

    " O dossie so abre para quem le o registro de auditoria
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      CLEAR lv_user.
    ENDIF.
    IF lv_user IS NOT INITIAL.
      zcl_rievo_raiox=>dossie( EXPORTING iv_usuario = lv_user iv_de = lv_dia iv_hora_de = lv_de
                                         iv_ate = lv_dia iv_hora_ate = lv_ate
                               IMPORTING et_linhas = lt_lin ev_filtro_sal = lv_filtro ).
    ENDIF.
    LOOP AT lt_lin INTO DATA(ls_l).
      APPEND VALUE #( dia = lv_dia horade = lv_de horaate = lv_ate usuario = lv_user linha = sy-tabix
                      quando = hora_legivel( ls_l-quando ) fonte = ls_l-fonte ip = ls_l-ip oque = ls_l-o_que ) TO lt_out.
    ENDLOOP.

    DATA(lt_sort) = io_request->get_sort_elements( ).
    " A abertura fica registrada (quem, quando, de quem); sem o registro, o dossie nao abre (23/11/2026)
    IF lv_user IS NOT INITIAL AND io_request->is_data_requested( ) AND io_request->get_paging( )->get_offset( ) = 0.
      IF zcl_aig_rx_vigia=>registrar_dossie( iv_usuario = lv_user iv_dia = lv_dia iv_de = lv_de iv_ate = lv_ate
                                             iv_linhas = lines( lt_out ) ) = abap_false.
        CLEAR lt_out.
        APPEND VALUE #( dia = lv_dia horade = lv_de horaate = lv_ate usuario = lv_user linha = 1
                        oque = 'Nao foi possivel registrar a abertura; por isso o dossie nao foi mostrado.' ) TO lt_out.
      ENDIF.
    ENDIF.
    IF lt_sort IS NOT INITIAL.
      DATA lt_otab TYPE abap_sortorder_tab.
      LOOP AT lt_sort INTO DATA(ls_s).
        APPEND VALUE #( name = ls_s-element_name descending = ls_s-descending ) TO lt_otab.
      ENDLOOP.
      SORT lt_out BY (lt_otab).
    ENDIF.

    IF io_request->is_total_numb_of_rec_requested( ).
      io_response->set_total_number_of_records( lines( lt_out ) ).
    ENDIF.
    IF io_request->is_data_requested( ).
      DATA(lv_ini) = io_request->get_paging( )->get_offset( ) + 1.
      DATA(lv_tam) = io_request->get_paging( )->get_page_size( ).
      DATA lt_pag TYPE ty_t_dossie.
      LOOP AT lt_out INTO DATA(ls_o) FROM lv_ini.
        IF lv_tam <> if_rap_query_paging=>page_size_unlimited AND lines( lt_pag ) >= lv_tam.
          EXIT.
        ENDIF.
        APPEND ls_o TO lt_pag.
      ENDLOOP.
      io_response->set_data( lt_pag ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

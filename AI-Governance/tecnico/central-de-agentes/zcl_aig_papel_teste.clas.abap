CLASS zcl_aig_papel_teste DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_papel   TYPE agr_name VALUE 'ZAIG_MCP_CONSULTA'.
    CONSTANTS c_usuario TYPE xubname  VALUE 'ZAIG_MCP_TST'.
ENDCLASS.

CLASS zcl_aig_papel_teste IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_ret   TYPE TABLE OF bapiret2.
    DATA lt_auth  TYPE TABLE OF pt1250.
    DATA lt_val   TYPE TABLE OF pt1251.
    DATA lv_papel TYPE agr_define-agr_name.
    DATA lv_nome  TYPE bapibname-bapibname.
    DATA lt_agr   TYPE TABLE OF bapilocagr.
    DATA lv_texto TYPE agr_title.
    DATA lv_rc    TYPE sy-subrc.

    lv_papel = c_papel.
    lv_nome  = c_usuario.
    TRY.
        SELECT SINGLE agr_name FROM agr_1251 WHERE agr_name = @c_papel INTO @DATA(lv_ja).
        IF sy-subrc = 0.
          out->write( |{ c_papel } ja tem autorizacoes: so confiro.| ).
        ELSE.
          SELECT SINGLE agr_name FROM agr_define WHERE agr_name = @c_papel INTO @DATA(lv_existe).
          IF sy-subrc <> 0.
            lv_texto = 'AI Governance: leitura minima do agente de teste (perfil Consulta)'.
            CALL FUNCTION 'PRGN_RFC_CREATE_ACTIVITY_GROUP'
              EXPORTING
                activity_group      = lv_papel
                activity_group_text = lv_texto
                no_dialog           = 'X'
              TABLES
                return              = lt_ret
              EXCEPTIONS
                OTHERS              = 1.
            lv_rc = sy-subrc.
            out->write( |criar o papel: subrc { lv_rc } (1 = sem autorizacoes ainda, esperado)| ).
            LOOP AT lt_ret INTO DATA(ls_r).
              out->write( |  { ls_r-type } { ls_r-id }{ ls_r-number }: { ls_r-message }| ).
            ENDLOOP.
          ENDIF.

          APPEND VALUE #( object = 'S_TABU_NAM' auth = 'ZAIG_TAB' neu = 'X' modified = 'X' ) TO lt_auth.
          APPEND VALUE #( object = 'S_DEVELOP'  auth = 'ZAIG_DEV' neu = 'X' modified = 'X' ) TO lt_auth.
          CALL FUNCTION 'PRGN_1250_SAVE_AUTH_DATA'
            EXPORTING
              activity_group = lv_papel
            TABLES
              auth_data      = lt_auth.

          DATA(lt_tabelas) = VALUE string_table( ( `T001` ) ( `T001W` ) ( `T005T` ) ( `T005U` ) ( `T006A` )
                                                  ( `MARA` ) ( `MAKT` ) ( `KNA1` ) ( `LFA1` ) ).
          APPEND VALUE #( object = 'S_TABU_NAM' auth = 'ZAIG_TAB' field = 'ACTVT' low = '03' neu = 'X' modified = 'X' ) TO lt_val.
          LOOP AT lt_tabelas INTO DATA(lv_tab).
            APPEND VALUE #( object = 'S_TABU_NAM' auth = 'ZAIG_TAB' field = 'TABLE' low = CONV #( lv_tab ) neu = 'X' modified = 'X' ) TO lt_val.
          ENDLOOP.
          APPEND VALUE #( object = 'S_DEVELOP' auth = 'ZAIG_DEV' field = 'ACTVT'    low = '03'   neu = 'X' modified = 'X' ) TO lt_val.
          APPEND VALUE #( object = 'S_DEVELOP' auth = 'ZAIG_DEV' field = 'OBJTYPE'  low = 'TABL' neu = 'X' modified = 'X' ) TO lt_val.
          APPEND VALUE #( object = 'S_DEVELOP' auth = 'ZAIG_DEV' field = 'DEVCLASS' low = '*'    neu = 'X' modified = 'X' ) TO lt_val.
          APPEND VALUE #( object = 'S_DEVELOP' auth = 'ZAIG_DEV' field = 'OBJNAME'  low = '*'    neu = 'X' modified = 'X' ) TO lt_val.
          APPEND VALUE #( object = 'S_DEVELOP' auth = 'ZAIG_DEV' field = 'P_GROUP'  low = '*'    neu = 'X' modified = 'X' ) TO lt_val.
          CALL FUNCTION 'PRGN_1251_SAVE_FIELD_VALUES'
            EXPORTING
              activity_group = lv_papel
            TABLES
              field_values   = lt_val.

          CALL FUNCTION 'PRGN_PROFILE_GENERATOR'
            EXPORTING
              activity_group = lv_papel
              autouserprof   = 'X'
              default_mode   = 'X'
            EXCEPTIONS
              OTHERS         = 1.
          lv_rc = sy-subrc.
          out->write( |gerar o perfil: subrc { lv_rc }| ).
          COMMIT WORK AND WAIT.
        ENDIF.

        SELECT SINGLE agr_name FROM agr_users WHERE agr_name = @c_papel AND uname = @c_usuario INTO @DATA(lv_atrib).
        IF sy-subrc <> 0.
          APPEND VALUE #( agr_name = c_papel from_dat = sy-datum to_dat = '99991231' ) TO lt_agr.
          CLEAR lt_ret.
          CALL FUNCTION 'BAPI_USER_LOCACTGROUPS_ASSIGN'
            EXPORTING
              username       = lv_nome
            TABLES
              activitygroups = lt_agr
              return         = lt_ret.
          LOOP AT lt_ret INTO DATA(ls_r2).
            out->write( |atribuir: { ls_r2-type } { ls_r2-id }{ ls_r2-number }: { ls_r2-message }| ).
          ENDLOOP.
          COMMIT WORK AND WAIT.
        ELSE.
          out->write( |{ c_papel } ja esta atribuido a { c_usuario }| ).
        ENDIF.
      CATCH cx_root INTO DATA(lx).
        out->write( |erro: { lx->get_text( ) }| ).
    ENDTRY.

    SELECT SINGLE agr_name FROM agr_define WHERE agr_name = @c_papel INTO @DATA(lv_p).
    IF sy-subrc = 0.
      out->write( |papel { c_papel }: existe| ).
    ELSE.
      out->write( |papel { c_papel }: NAO existe| ).
    ENDIF.
    SELECT object, auth, field, low FROM agr_1251 WHERE agr_name = @c_papel AND deleted = '' ORDER BY object, field, low INTO TABLE @DATA(lt_v).
    out->write( |valores de autorizacao gravados: { lines( lt_v ) }| ).
    SELECT SINGLE profile FROM agr_prof WHERE agr_name = @c_papel INTO @DATA(lv_perfil).
    IF sy-subrc = 0.
      out->write( |perfil gerado: { lv_perfil }| ).
    ELSE.
      out->write( `perfil: NAO gerado` ).
    ENDIF.
    SELECT SINGLE uname FROM agr_users WHERE agr_name = @c_papel AND uname = @c_usuario INTO @DATA(lv_u).
    IF sy-subrc = 0.
      out->write( |atribuido a { c_usuario }| ).
    ELSE.
      out->write( |NAO atribuido a { c_usuario }| ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

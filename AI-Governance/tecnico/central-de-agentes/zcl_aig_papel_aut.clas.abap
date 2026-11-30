CLASS zcl_aig_papel_aut DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_papel_aut IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_auth  TYPE TABLE OF pt1250.
    DATA lt_val   TYPE TABLE OF pt1251.
    DATA lv_papel TYPE agr_define-agr_name VALUE 'ZAIG_MCP_CONSULTA'.
    TRY.
        APPEND VALUE #( object = 'S_TABU_NAM' auth = 'ZAIG_TAB' neu = 'X' modified = 'X' ) TO lt_auth.
        APPEND VALUE #( object = 'S_DEVELOP'  auth = 'ZAIG_DEV' neu = 'X' modified = 'X' ) TO lt_auth.
        CALL FUNCTION 'PRGN_1250_SAVE_AUTH_DATA'
          EXPORTING
            activity_group = lv_papel
          TABLES
            auth_data      = lt_auth.
        out->write( `1250 gravado` ).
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
        out->write( `1251 gravado` ).
        COMMIT WORK AND WAIT.
      CATCH cx_root INTO DATA(lx).
        out->write( |erro: { lx->get_text( ) }| ).
    ENDTRY.
    SELECT COUNT(*) FROM agr_1250 WHERE agr_name = 'ZAIG_MCP_CONSULTA' INTO @DATA(lv_a).
    SELECT COUNT(*) FROM agr_1251 WHERE agr_name = 'ZAIG_MCP_CONSULTA' INTO @DATA(lv_v).
    out->write( |agr_1250: { lv_a } linha(s); agr_1251: { lv_v } linha(s)| ).
  ENDMETHOD.
ENDCLASS.

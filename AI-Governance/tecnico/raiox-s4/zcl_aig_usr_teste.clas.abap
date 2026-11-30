CLASS zcl_aig_usr_teste DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_usuario TYPE xubname VALUE 'ZAIG_MCP_TST'.
ENDCLASS.

CLASS zcl_aig_usr_teste IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls_logon  TYPE bapilogond.
    DATA ls_addr   TYPE bapiaddr3.
    DATA ls_pwd    TYPE bapipwd.
    DATA lt_return TYPE TABLE OF bapiret2.
    DATA lv_nome   TYPE bapibname-bapibname.
    DATA lv_gerada TYPE bapipwd.
    TRY.
        SELECT SINGLE bname FROM usr02 WHERE bname = @c_usuario INTO @DATA(lv_ja).
        IF sy-subrc = 0.
          out->write( |{ c_usuario } ja existe: nada a criar.| ).
        ELSE.
          lv_nome = c_usuario.
          DATA(lv_uuid) = cl_system_uuid=>create_uuid_c32_static( ).
          ls_pwd-bapipwd = |Zx{ substring( val = lv_uuid off = 0 len = 12 ) }#9a|.
          ls_logon-ustyp = 'B'.
          ls_addr-lastname = 'Teste do cliente MCP (AI Governance)'.
          CALL FUNCTION 'BAPI_USER_CREATE1'
            EXPORTING
              username  = lv_nome
              logondata = ls_logon
              address   = ls_addr
              password  = ls_pwd
            IMPORTING
              generated_password = lv_gerada
            TABLES
              return    = lt_return.
          LOOP AT lt_return INTO DATA(ls_r).
            out->write( |{ ls_r-type } { ls_r-id }{ ls_r-number }: { ls_r-message }| ).
          ENDLOOP.
          IF NOT line_exists( lt_return[ type = 'E' ] ) AND NOT line_exists( lt_return[ type = 'A' ] ).
            CLEAR ls_pwd.
            CALL FUNCTION 'BAPI_USER_LOCK'
              EXPORTING
                username = lv_nome
              TABLES
                return   = lt_return.
            CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = abap_true.
            out->write( `commit feito (usuario criado e bloqueado; senha aleatoria nao guardada)` ).
          ELSE.
            CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
            out->write( `rollback: nada criado` ).
          ENDIF.
        ENDIF.
      CATCH cx_sy_dyn_call_illegal_type INTO DATA(lx_t).
        out->write( |tipo ilegal no parametro numero { lx_t->param_number }: { lx_t->get_longtext( ) }| ).
      CATCH cx_root INTO DATA(lx).
        out->write( |erro: { lx->get_text( ) }| ).
    ENDTRY.
    SELECT SINGLE bname, ustyp, uflag, gltgb FROM usr02 WHERE bname = @c_usuario INTO @DATA(ls_u).
    IF sy-subrc = 0.
      out->write( |usuario: { ls_u-bname } tipo { ls_u-ustyp } bloqueio { ls_u-uflag } valido ate { ls_u-gltgb }| ).
    ELSE.
      out->write( `usuario NAO existe` ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

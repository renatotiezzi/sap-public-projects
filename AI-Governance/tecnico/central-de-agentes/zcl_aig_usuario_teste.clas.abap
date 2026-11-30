CLASS zcl_aig_usuario_teste DEFINITION PUBLIC FINAL CREATE PUBLIC.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_usuario TYPE xubname VALUE 'ZAIG_MCP_TST'.
ENDCLASS.

CLASS zcl_aig_usuario_teste IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA ls_logon   TYPE bapilogond.
    DATA ls_addr    TYPE bapiaddr3.
    DATA lt_return  TYPE STANDARD TABLE OF bapiret2 WITH EMPTY KEY.

    SELECT SINGLE bname FROM usr02 WHERE bname = @c_usuario INTO @DATA(lv_ja).
    IF sy-subrc = 0.
      out->write( |{ c_usuario } ja existe: nada a criar.| ).
    ELSE.
      ls_logon-ustyp = 'B'.
      ls_addr-lastname = 'Teste do cliente MCP (AI Governance)'.
      CALL FUNCTION 'BAPI_USER_CREATE1'
        EXPORTING
          username  = c_usuario
          logondata = ls_logon
          address   = ls_addr
        TABLES
          return    = lt_return.
      LOOP AT lt_return INTO DATA(ls_r).
        out->write( |{ ls_r-type } { ls_r-id }{ ls_r-number }: { ls_r-message }| ).
      ENDLOOP.
      IF NOT line_exists( lt_return[ type = 'E' ] ) AND NOT line_exists( lt_return[ type = 'A' ] ).
        CALL FUNCTION 'BAPI_TRANSACTION_COMMIT' EXPORTING wait = abap_true.
        out->write( `commit feito` ).
      ELSE.
        CALL FUNCTION 'BAPI_TRANSACTION_ROLLBACK'.
        out->write( `rollback: nada criado` ).
      ENDIF.
    ENDIF.

    SELECT SINGLE bname, ustyp, uflag, gltgb FROM usr02 WHERE bname = @c_usuario INTO @DATA(ls_u).
    IF sy-subrc = 0.
      out->write( |usuario: { ls_u-bname } tipo { ls_u-ustyp } bloqueio { ls_u-uflag } valido ate { ls_u-gltgb }| ).
    ELSE.
      out->write( `usuario NAO existe` ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

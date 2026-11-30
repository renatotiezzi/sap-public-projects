CLASS zcl_rievo_empacotar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Ajudante de 18/11/2026: cria o pacote do produto (ZRIEVO_RAIOX) e muda para ele os objetos do Raio-X,
* gravando cada um na ordem S4HK914263 (tarefa S4HK914264). Sai do sistema junto com as sobras.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_pacote TYPE devclass VALUE 'ZRIEVO_RAIOX',
               c_ordem  TYPE trkorr VALUE 'S4HK914263',
               c_tarefa TYPE trkorr VALUE 'S4HK914264'.
  PRIVATE SECTION.
    METHODS criar_pacote IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
    METHODS mover IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out.
ENDCLASS.

CLASS zcl_rievo_empacotar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    criar_pacote( out ).
    mover( out ).
  ENDMETHOD.

  METHOD criar_pacote.
    SELECT SINGLE devclass FROM tdevc WHERE devclass = @c_pacote INTO @DATA(lv_existe).
    IF sy-subrc = 0.
      io_out->write( |pacote { c_pacote } ja existe| ).
      RETURN.
    ENDIF.
    DATA ls_dados TYPE scompkdtln.
    DATA lo_pacote TYPE REF TO if_package.
    ls_dados-devclass  = c_pacote.
    ls_dados-ctext     = 'RIEVO Raio-X: o produto'.
    ls_dados-dlvunit   = 'HOME'.
    ls_dados-pdevclass = 'ZS4H'.
    ls_dados-as4user   = sy-uname.
    ls_dados-masterlang = sy-langu.
    cl_package_factory=>create_new_package(
      EXPORTING i_reuse_deleted_object = abap_true
                i_suppress_dialog      = abap_true
      IMPORTING e_package              = lo_pacote
      CHANGING  c_package_data         = ls_dados
      EXCEPTIONS OTHERS                = 1 ).
    IF sy-subrc <> 0.
      io_out->write( |criar pacote: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 }| ).
      RETURN.
    ENDIF.
    lo_pacote->save( EXPORTING i_transport_request = c_ordem
                               i_suppress_dialog   = abap_true
                     EXCEPTIONS OTHERS             = 1 ).
    io_out->write( |pacote { c_pacote } salvo: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
  ENDMETHOD.

  METHOD mover.
    TYPES: BEGIN OF ty_obj, object TYPE trobjtype, nome TYPE sobj_name, END OF ty_obj.
    DATA lt_obj TYPE STANDARD TABLE OF ty_obj WITH EMPTY KEY.
    lt_obj = VALUE #(
      ( object = 'CLAS' nome = 'ZCL_RIEVO_RAIOX' )
      ( object = 'CLAS' nome = 'ZCL_RIEVO_RAIOX_QUERY' )
      ( object = 'CLAS' nome = 'ZCL_RIEVO_RAIOX_COLETA' )
      ( object = 'CLAS' nome = 'ZCL_RIEVO_RAIOX_HANA' )
      ( object = 'PROG' nome = 'ZRIEVO_RAIOX' )
      ( object = 'PROG' nome = 'ZRIEVO_RAIOX_COLETA' )
      ( object = 'PROG' nome = 'ZRIEVO_RAIOX_TESTE' )
      ( object = 'TABL' nome = 'ZRIEVO_ACHADO' )
      ( object = 'TABL' nome = 'ZRIEVO_PERFIL' )
      ( object = 'DDLS' nome = 'ZI_RIEVO_RAIOX_ACHADOS' )
      ( object = 'STOB' nome = 'ZI_RIEVO_RAIOX_ACHADOS' )
      ( object = 'DDLS' nome = 'ZC_RIEVO_RAIOX_ACHADOS' )
      ( object = 'STOB' nome = 'ZC_RIEVO_RAIOX_ACHADOS' )
      ( object = 'DDLS' nome = 'ZI_RIEVO_RAIOX_DOSSIE' )
      ( object = 'STOB' nome = 'ZI_RIEVO_RAIOX_DOSSIE' )
      ( object = 'DCLS' nome = 'ZI_RIEVO_RAIOX_ACHADOS' )
      ( object = 'DCLS' nome = 'ZC_RIEVO_RAIOX_ACHADOS' )
      ( object = 'DDLX' nome = 'ZC_RIEVO_RAIOX_ACHADOS' )
      ( object = 'SRVD' nome = 'ZUI_RIEVO_RAIOX_ANALISE' )
      ( object = 'SRVB' nome = 'ZUI_RIEVO_RAIOX_ANALISE_O4' )
      ( object = 'G4BA' nome = 'ZUI_RIEVO_RAIOX_ANALISE_O4' )
      ( object = 'WAPA' nome = 'ZRIEVO_RAIOXA' ) ).
    SELECT obj_name FROM tadir
      WHERE pgmid = 'R3TR' AND object = 'SICF' AND obj_name LIKE 'ZRIEVO_RAIOXA %'
      INTO TABLE @DATA(lt_sicf).
    LOOP AT lt_sicf INTO DATA(ls_sicf).
      APPEND VALUE #( object = 'SICF' nome = ls_sicf-obj_name ) TO lt_obj.
    ENDLOOP.

    DATA lt_e071 TYPE STANDARD TABLE OF e071.
    DATA lt_e071k TYPE STANDARD TABLE OF e071k.
    LOOP AT lt_obj INTO DATA(ls_obj).
      CALL FUNCTION 'TR_TADIR_INTERFACE'
        EXPORTING
          wi_test_modus     = ' '
          wi_tadir_pgmid    = 'R3TR'
          wi_tadir_object   = ls_obj-object
          wi_tadir_obj_name = ls_obj-nome
          wi_tadir_devclass = c_pacote
          wi_set_genflag    = ' '
        EXCEPTIONS
          OTHERS            = 1.
      DATA(lv_rc) = sy-subrc.
      io_out->write( |{ ls_obj-object } { ls_obj-nome }: tadir rc { lv_rc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
      IF lv_rc = 0 AND ls_obj-object <> 'STOB'.
        APPEND VALUE #( pgmid = 'R3TR' object = ls_obj-object obj_name = ls_obj-nome ) TO lt_e071.
      ENDIF.
    ENDLOOP.

    IF lt_e071 IS NOT INITIAL.
      CALL FUNCTION 'TR_APPEND_TO_COMM_OBJS_KEYS'
        EXPORTING
          wi_trkorr = c_tarefa
        TABLES
          wt_e071   = lt_e071
          wt_e071k  = lt_e071k
        EXCEPTIONS
          OTHERS    = 1.
      io_out->write( |na ordem: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 }| ).
    ENDIF.
    COMMIT WORK.
  ENDMETHOD.
ENDCLASS.

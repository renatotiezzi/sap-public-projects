CLASS zcl_aig_pacote DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Ajudante de 20/11/2026: cria o pacote ZAIG (Central de Agentes) na ordem S4HK914283.
* Fica em $TMP e sai do sistema com as sobras.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_pacote TYPE devclass VALUE 'ZAIG',
               c_ordem  TYPE trkorr VALUE 'S4HK914283'.
ENDCLASS.

CLASS zcl_aig_pacote IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT SINGLE devclass FROM tdevc WHERE devclass = @c_pacote INTO @DATA(lv_existe).
    IF sy-subrc = 0.
      out->write( |pacote { c_pacote } ja existe| ).
      RETURN.
    ENDIF.
    DATA ls_dados TYPE scompkdtln.
    DATA lo_pacote TYPE REF TO if_package.
    ls_dados-devclass   = c_pacote.
    ls_dados-ctext      = 'AI Governance: Central de Agentes'.
    ls_dados-dlvunit    = 'HOME'.
    ls_dados-pdevclass  = 'ZS4H'.
    ls_dados-as4user    = sy-uname.
    ls_dados-masterlang = sy-langu.
    cl_package_factory=>create_new_package(
      EXPORTING i_reuse_deleted_object = abap_true
                i_suppress_dialog      = abap_true
      IMPORTING e_package              = lo_pacote
      CHANGING  c_package_data         = ls_dados
      EXCEPTIONS OTHERS                = 1 ).
    IF sy-subrc <> 0.
      out->write( |criar pacote: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 }| ).
      RETURN.
    ENDIF.
    lo_pacote->save( EXPORTING i_transport_request = c_ordem
                               i_suppress_dialog   = abap_true
                     EXCEPTIONS OTHERS             = 1 ).
    out->write( |pacote { c_pacote } salvo: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 }| ).
    COMMIT WORK.
  ENDMETHOD.
ENDCLASS.

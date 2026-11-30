REPORT zrievo_raiox_licenca.
* RIEVO Raio-X: instala e confere a licenca (18/11/2026).
* O cliente recebe da RIEVO um arquivo .txt com a chave; este programa le o arquivo do PC,
* confere a assinatura, o numero de instalacao, o SID, a validade e a marca, e grava a chave.
* Sem arquivo, so mostra a licenca instalada.

PARAMETERS p_file TYPE string LOWER CASE.

AT SELECTION-SCREEN ON VALUE-REQUEST FOR p_file.
  DATA lt_arqs TYPE filetable.
  DATA lv_rc   TYPE i.
  cl_gui_frontend_services=>file_open_dialog( EXPORTING window_title = 'A chave da licenca do Raio-X'
                                                        file_filter  = '*.txt'
                                              CHANGING  file_table   = lt_arqs
                                                        rc           = lv_rc
                                              EXCEPTIONS OTHERS      = 1 ).
  IF sy-subrc = 0 AND lt_arqs IS NOT INITIAL.
    p_file = lt_arqs[ 1 ]-filename.
  ENDIF.

START-OF-SELECTION.
  DATA ls TYPE zcl_rievo_raiox_licenca=>ty_estado.
  IF p_file IS INITIAL.
    ls = zcl_rievo_raiox_licenca=>conferir( ).
  ELSE.
    DATA lt_linhas TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    cl_gui_frontend_services=>gui_upload( EXPORTING filename = p_file
                                                    filetype = 'ASC'
                                          CHANGING  data_tab = lt_linhas
                                          EXCEPTIONS OTHERS  = 1 ).
    IF sy-subrc <> 0.
      WRITE: / 'Nao foi possivel ler o arquivo', p_file.
      RETURN.
    ENDIF.
    DATA(lv_chave) = concat_lines_of( table = lt_linhas ).
    ls = zcl_rievo_raiox_licenca=>instalar( lv_chave ).
  ENDIF.
  WRITE: / 'RIEVO Raio-X - licenca'.
  ULINE.
  WRITE: / 'Valida:', COND string( WHEN ls-valida = abap_true THEN `sim` ELSE `nao` ).
  WRITE: / ls-motivo.
  IF ls-cliente IS NOT INITIAL.
    WRITE: / 'Cliente:', ls-cliente, '/ instalacao:', ls-instalacao, '/ sistema:', ls-sid.
  ENDIF.

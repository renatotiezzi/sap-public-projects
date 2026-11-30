CLASS zcl_aig_pol_ve DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a politica em frases nas telas do Guardrails (os elementos virtuais
* Regras, de ZC_AIG_PERFIL, e Frase, de ZC_AIG_PERMIS). As frases vem de ZCL_AIG_POLITICA.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.

CLASS zcl_aig_pol_ve IMPLEMENTATION.
  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    LOOP AT it_requested_calc_elements INTO DATA(lv_elemento).
      CASE lv_elemento.
        WHEN 'REGRAS'.
          APPEND 'PERFILID' TO et_requested_orig_elements.
        WHEN 'FRASE'.
          APPEND LINES OF VALUE if_sadl_exit_calc_element_read=>tt_elements(
            ( `PERFILID` ) ( `FERRAMENTA` ) ( `ALVOS` ) ( `MASCARADOS` ) ( `MAXLINHAS` )
            ( `CHAMADASHORA` ) ( `HORADE` ) ( `HORAATE` ) ) TO et_requested_orig_elements.
      ENDCASE.
    ENDLOOP.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    FIELD-SYMBOLS <ls_orig> TYPE any.
    FIELD-SYMBOLS <ls_calc> TYPE any.
    FIELD-SYMBOLS <lv>      TYPE any.
    DATA ls_permis TYPE zaig_permis.
    LOOP AT it_original_data ASSIGNING <ls_orig>.
      DATA(lv_i) = sy-tabix.
      READ TABLE ct_calculated_data ASSIGNING <ls_calc> INDEX lv_i.
      CHECK sy-subrc = 0.
      LOOP AT it_requested_calc_elements INTO DATA(lv_elemento).
        ASSIGN COMPONENT lv_elemento OF STRUCTURE <ls_calc> TO <lv>.
        CHECK sy-subrc = 0.
        CASE lv_elemento.
          WHEN 'REGRAS'.
            ASSIGN COMPONENT 'PERFILID' OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<lv_perfil>).
            CHECK sy-subrc = 0.
            <lv> = concat_lines_of( table = zcl_aig_politica=>frases( CONV #( <lv_perfil> ) ) sep = cl_abap_char_utilities=>newline ).
          WHEN 'FRASE'.
            CLEAR ls_permis.
            MOVE-CORRESPONDING <ls_orig> TO ls_permis.
            ASSIGN COMPONENT 'PERFILID'     OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<a>).
            IF sy-subrc = 0. ls_permis-perfil_id = <a>. ENDIF.
            ASSIGN COMPONENT 'MAXLINHAS'    OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<b>).
            IF sy-subrc = 0. ls_permis-max_linhas = <b>. ENDIF.
            ASSIGN COMPONENT 'CHAMADASHORA' OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<c>).
            IF sy-subrc = 0. ls_permis-chamadas_hora = <c>. ENDIF.
            ASSIGN COMPONENT 'HORADE'       OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<d>).
            IF sy-subrc = 0. ls_permis-hora_de = <d>. ENDIF.
            ASSIGN COMPONENT 'HORAATE'      OF STRUCTURE <ls_orig> TO FIELD-SYMBOL(<e>).
            IF sy-subrc = 0. ls_permis-hora_ate = <e>. ENDIF.
            <lv> = zcl_aig_politica=>frase_permis( ls_permis ).
        ENDCASE.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

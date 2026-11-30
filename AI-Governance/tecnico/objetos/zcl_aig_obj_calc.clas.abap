CLASS zcl_aig_obj_calc DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md): os campos calculados do OData dos oito objetos.
* A saude do controle (ZC_AIG_CONTROLE) e o residual do risco (ZC_AIG_RISCO) saem da ZCL_AIG_OBJETOS, nunca de um
* valor gravado a mao.
  PUBLIC SECTION.
    INTERFACES if_sadl_exit_calc_element_read.
ENDCLASS.



CLASS zcl_aig_obj_calc IMPLEMENTATION.

  METHOD if_sadl_exit_calc_element_read~get_calculation_info.
    IF iv_entity = 'ZC_AIG_CONTROLE'.
      INSERT CONV #( 'CONTROLEID' ) INTO TABLE et_requested_orig_elements.
    ELSEIF iv_entity = 'ZC_AIG_RISCO'.
      INSERT CONV #( 'RISCOID' ) INTO TABLE et_requested_orig_elements.
    ENDIF.
  ENDMETHOD.

  METHOD if_sadl_exit_calc_element_read~calculate.
    FIELD-SYMBOLS <linha> TYPE any.
    LOOP AT ct_calculated_data ASSIGNING <linha>.
      DATA(lv_i) = sy-tabix.
      ASSIGN it_original_data[ lv_i ] TO FIELD-SYMBOL(<orig>).
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT 'CONTROLEID' OF STRUCTURE <orig> TO FIELD-SYMBOL(<ctrl>).
      IF sy-subrc = 0.
        DATA(ls_s) = zcl_aig_objetos=>saude_controle( <ctrl> ).
        ASSIGN COMPONENT 'SAUDE' OF STRUCTURE <linha> TO FIELD-SYMBOL(<saude>).
        IF sy-subrc = 0.
          <saude> = ls_s-estado.
        ENDIF.
        ASSIGN COMPONENT 'SAUDETEXTO' OF STRUCTURE <linha> TO FIELD-SYMBOL(<st>).
        IF sy-subrc = 0.
          <st> = ls_s-texto.
        ENDIF.
      ENDIF.
      ASSIGN COMPONENT 'RISCOID' OF STRUCTURE <orig> TO FIELD-SYMBOL(<risco>).
      IF sy-subrc = 0.
        DATA(ls_r) = zcl_aig_objetos=>residual_risco( <risco> ).
        ASSIGN COMPONENT 'INERENTE' OF STRUCTURE <linha> TO FIELD-SYMBOL(<in>).
        IF sy-subrc = 0.
          <in> = ls_r-inerente.
        ENDIF.
        ASSIGN COMPONENT 'RESIDUAL' OF STRUCTURE <linha> TO FIELD-SYMBOL(<re>).
        IF sy-subrc = 0.
          <re> = ls_r-residual.
        ENDIF.
        ASSIGN COMPONENT 'RESIDUALTEXTO' OF STRUCTURE <linha> TO FIELD-SYMBOL(<rt>).
        IF sy-subrc = 0.
          <rt> = ls_r-texto.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.

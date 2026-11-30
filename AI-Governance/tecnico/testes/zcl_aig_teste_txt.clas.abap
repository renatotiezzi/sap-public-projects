"! @testing ZCL_AIG_TXT
"! @testing ZCL_AIG_GR_PORQUE
CLASS zcl_aig_teste_txt DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes dos textos do ABAP em portugues e ingles (AI Governance, 27/11/2026, item 7): toda frase tem as duas
* linguas, com os mesmos marcadores; o ingles sai com E e o portugues com o resto; o id que falta volta como esta.
  PRIVATE SECTION.
    METHODS toda_frase_tem_duas_linguas FOR TESTING.
    METHODS mesmos_marcadores           FOR TESTING.
    METHODS idioma_e_marcador           FOR TESTING.
    METHODS id_desconhecido             FOR TESTING.
    METHODS regra_tem_codigo_de_grupo   FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_txt IMPLEMENTATION.
  METHOD toda_frase_tem_duas_linguas.
    DATA lt_ids TYPE string_table.
    LOOP AT zcl_aig_txt=>todas( ) INTO DATA(ls).
      cl_abap_unit_assert=>assert_not_initial( act = ls-pt msg = |{ ls-id } sem portugues| ).
      cl_abap_unit_assert=>assert_not_initial( act = ls-en msg = |{ ls-id } sem ingles| ).
      cl_abap_unit_assert=>assert_false( act = xsdbool( line_exists( lt_ids[ table_line = ls-id ] ) ) msg = |{ ls-id } repetido| ).
      APPEND ls-id TO lt_ids.
    ENDLOOP.
  ENDMETHOD.

  METHOD mesmos_marcadores.
    LOOP AT zcl_aig_txt=>todas( ) INTO DATA(ls).
      DO 4 TIMES.
        DATA(lv_m) = |&{ sy-index }|.
        cl_abap_unit_assert=>assert_equals( act = count( val = ls-en sub = lv_m ) exp = count( val = ls-pt sub = lv_m )
                                            msg = |{ ls-id }: o marcador { lv_m } difere entre pt e en| ).
      ENDDO.
    ENDLOOP.
  ENDMETHOD.

  METHOD idioma_e_marcador.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_txt=>t( iv_id = `PEND_OUTRA` iv_1 = `ANA` iv_langu = 'E' )
                                        exp = `Someone else checks: ANA made the correction, so another person must close it.` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_txt=>t( iv_id = `PEND_OUTRA` iv_1 = `ANA` iv_langu = 'P' )
                                        exp = `Outra pessoa confere: ANA corrigiu; quem fecha e outra pessoa.` ).
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_txt=>t( iv_id = `prazo_ok` iv_langu = 'E' ) exp = `On time` ).
  ENDMETHOD.

  METHOD regra_tem_codigo_de_grupo.
    " A tela traduz o grupo pelo codigo, nunca pelo texto em portugues
    DATA(lt_cod) = VALUE string_table( ( `ONDE` ) ( `QUANDO` ) ( `QUEM` ) ( `OQUE` ) ( `QUANTO` ) ( `PROTEGIDOS` ) ).
    LOOP AT zcl_aig_gr_porque=>regras( ) INTO DATA(ls).
      cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( lt_cod[ table_line = ls-grupo_id ] ) )
                                        msg = |{ ls-tipo } sem codigo de grupo| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_gr_porque=>regra( `CPF_M` )-grupo_id exp = `PROTEGIDOS` ).
  ENDMETHOD.

  METHOD id_desconhecido.
    cl_abap_unit_assert=>assert_equals( act = zcl_aig_txt=>t( `NAO_EXISTE_ESTE` ) exp = `NAO_EXISTE_ESTE` ).
  ENDMETHOD.
ENDCLASS.

REPORT zrievo_raiox.
*----------------------------------------------------------------------*
* RIEVO Raio-X: identifica o atacante pelos registros standard do S/4
* (Security Audit Log pela API RSAU_API_GET_LOG_DATA e USR02).
* Regras fixas no ZCL_RIEVO_RAIOX. Nenhuma tabela Z.
* Online: lista ALV. Em job (SM36/SM37): a lista vai para o spool (SP01),
* que e o relatorio guardado dentro do S/4.
*----------------------------------------------------------------------*

TABLES sscrfields.

PARAMETERS: p_de    TYPE d DEFAULT sy-datum OBLIGATORY,
            p_hde   TYPE t DEFAULT '000000',
            p_ate   TYPE d DEFAULT sy-datum OBLIGATORY,
            p_hate  TYPE t DEFAULT '235959'.
SELECT-OPTIONS s_user FOR sscrfields-ucomm NO INTERVALS.
PARAMETERS: p_grav  TYPE c LENGTH 8.
* A lupa: com um usuario aqui, o relatorio vira o dossie dele e o pedido do filtro do SAL
PARAMETERS: p_lupa  TYPE xubname.

START-OF-SELECTION.
  DATA lt_achados TYPE zcl_rievo_raiox=>ty_t_achados.
  DATA lt_ret     TYPE bapiret2_t.
  DATA lv_eventos TYPE i.
  DATA lt_r_user  TYPE susr_t_range_4_xubname.
  DATA lo_alv     TYPE REF TO cl_salv_table.
  " Sem licenca valida, o relatorio nao roda (18/11/2026)
  DATA(ls_lic) = zcl_rievo_raiox_licenca=>conferir( ).
  IF ls_lic-valida = abap_false.
    WRITE: / 'RIEVO Raio-X sem licenca valida:', ls_lic-motivo.
    RETURN.
  ENDIF.

  IF p_lupa IS NOT INITIAL.
    DATA lt_dossie TYPE zcl_rievo_raiox=>ty_t_dossie.
    DATA lv_filtro TYPE string.
    zcl_rievo_raiox=>dossie( EXPORTING iv_usuario = p_lupa iv_de = p_de iv_hora_de = p_hde
                                       iv_ate = p_ate iv_hora_ate = p_hate
                             IMPORTING et_linhas = lt_dossie ev_filtro_sal = lv_filtro ).
    WRITE: / 'RIEVO Raio-X - LUPA:', p_lupa, p_de, p_hde, 'ate', p_ate, p_hate.
    WRITE: / 'Linhas do dossie:', lines( lt_dossie ).
    WRITE: / 'Pedido ao Basis:', lv_filtro.
    ULINE.
    LOOP AT lt_dossie INTO DATA(ls_d).
      WRITE: / ls_d-quando, ls_d-fonte, ls_d-ip(20), ls_d-o_que(120).
    ENDLOOP.
    RETURN.
  ENDIF.

  LOOP AT s_user INTO DATA(ls_u).
    APPEND VALUE #( sign = ls_u-sign option = ls_u-option low = ls_u-low ) TO lt_r_user.
  ENDLOOP.

  zcl_rievo_raiox=>executar( EXPORTING iv_de = p_de iv_hora_de = p_hde
                                       iv_ate = p_ate iv_hora_ate = p_hate
                                       it_r_user = lt_r_user
                             IMPORTING et_achados = lt_achados ev_eventos = lv_eventos et_retorno = lt_ret ).
  IF p_grav IS NOT INITIAL.
    DELETE lt_achados WHERE gravidade <> p_grav.
  ENDIF.

  IF sy-batch = abap_true.
    " Em job: a lista simples vai para o spool
    WRITE: / 'RIEVO Raio-X', p_de, p_hde, 'ate', p_ate, p_hate.
    WRITE: / 'Eventos do SAL lidos:', lv_eventos, 'Achados:', lines( lt_achados ).
    ULINE.
    LOOP AT lt_achados INTO DATA(ls_a).
      WRITE: / ls_a-regra, ls_a-gravidade, ls_a-usuario(20), ls_a-ip(20), ls_a-qtd,
               ls_a-primeiro, ls_a-ultimo, ls_a-eventos(20).
      WRITE: /5 ls_a-nome, ls_a-detalhe(120).
    ENDLOOP.
    RETURN.
  ENDIF.

  TRY.
      cl_salv_table=>factory( IMPORTING r_salv_table = lo_alv CHANGING t_table = lt_achados ).
      lo_alv->get_functions( )->set_all( abap_true ).
      lo_alv->get_columns( )->set_optimize( abap_true ).
      lo_alv->get_display_settings( )->set_list_header(
        |RIEVO Raio-X: { lines( lt_achados ) } achados em { lv_eventos } eventos do SAL| ).
      lo_alv->display( ).
    CATCH cx_salv_msg INTO DATA(lx).
      MESSAGE lx TYPE 'E'.
  ENDTRY.

CLASS zcl_aig_rx_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Raio-X (AI Governance), 23/11/2026: a prova dos casos e das excecoes.
* 1) conta os casos e as linhas; 2) tenta uma excecao invalida (tem de ser recusada);
* 3) grava, pelo mesmo business object da tela, as excecoes do laboratorio (configuracao conhecida),
*    se ainda nao existirem; 4) conta de novo. Pode rodar de novo sem duplicar.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS contar IMPORTING io_out TYPE REF TO if_oo_adt_classrun_out iv_quando TYPE string.
    METHODS aceitar IMPORTING io_out     TYPE REF TO if_oo_adt_classrun_out
                              iv_regra   TYPE zaig_rx_exc-regra
                              iv_usuario TYPE zaig_rx_exc-usuario
                              iv_motivo  TYPE zaig_rx_exc-motivo
                              iv_ate     TYPE d.
ENDCLASS.

CLASS zcl_aig_rx_prova IMPLEMENTATION.
  METHOD contar.
    SELECT COUNT(*) FROM zaig_rx_c_caso INTO @DATA(lv_casos).
    SELECT COUNT(*) FROM zaig_rx_c_caso WHERE Dia = @sy-datum INTO @DATA(lv_hoje).
    SELECT COUNT(*) FROM zaig_rx_c_caso WHERE Dia = @sy-datum AND Criticidade = 1 INTO @DATA(lv_hoje_alta).
    SELECT COUNT(*) FROM zi_aig_rx_achados WHERE Situacao = 'Aberto' INTO @DATA(lv_abertos).
    SELECT COUNT(*) FROM zi_aig_rx_achados WHERE Situacao = 'Aceito' INTO @DATA(lv_aceitos).
    io_out->write( |{ iv_quando }: linhas abertas { lv_abertos }, aceitas { lv_aceitos }; casos { lv_casos }; casos de hoje { lv_hoje } (alta ou critica: { lv_hoje_alta })| ).
  ENDMETHOD.

  METHOD aceitar.
    SELECT COUNT(*) FROM zaig_rx_exc WHERE regra = @iv_regra AND usuario = @iv_usuario AND valido_ate >= @sy-datum INTO @DATA(lv_ja).
    IF lv_ja > 0.
      io_out->write( |excecao { iv_regra } / "{ iv_usuario }": ja existe| ).
      RETURN.
    ENDIF.
    MODIFY ENTITIES OF zr_aig_rx_exc
      ENTITY Excecao
      CREATE FIELDS ( Regra Usuario Motivo ValidoAte )
      WITH VALUE #( ( %cid = 'E1' %is_draft = if_abap_behv=>mk-off
                      Regra = iv_regra Usuario = iv_usuario Motivo = iv_motivo ValidoAte = iv_ate ) )
      FAILED DATA(ls_failed) REPORTED DATA(ls_reported).
    COMMIT ENTITIES RESPONSE OF zr_aig_rx_exc FAILED DATA(ls_cfailed) REPORTED DATA(ls_creported).
    DATA(lv_msg) = ``.
    LOOP AT ls_creported-excecao INTO DATA(ls_r) WHERE %msg IS BOUND.
      lv_msg = ls_r-%msg->if_message~get_text( ).
    ENDLOOP.
    IF ls_failed-excecao IS INITIAL AND ls_cfailed-excecao IS INITIAL.
      io_out->write( |excecao { iv_regra } / "{ iv_usuario }" ate { iv_ate DATE = ISO }: gravada| ).
    ELSE.
      ROLLBACK ENTITIES.
      io_out->write( |excecao { iv_regra } / "{ iv_usuario }" ate { iv_ate DATE = ISO }: RECUSADA - { lv_msg }| ).
    ENDIF.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA(lv_fim) = CONV d( sy-datum + 60 ).
    contar( io_out = out iv_quando = `antes` ).
    " As tres recusas esperadas
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'TESTE_PROVA' iv_motivo = 'curto' iv_ate = lv_fim ).
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'TESTE_PROVA' iv_motivo = 'Prova: validade no passado' iv_ate = CONV d( sy-datum - 1 ) ).
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'TESTE_PROVA' iv_motivo = 'Prova: validade acima de um ano' iv_ate = CONV d( sy-datum + 400 ) ).
    " As excecoes do laboratorio: configuracao quebrada conhecida, nao e ataque
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'SAP_WFRT'
             iv_motivo = 'Workflow do SAP falhando logon do proprio servidor (motivo 53): configuracao a corrigir pelo Basis, nao e ataque' iv_ate = lv_fim ).
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'SAP_SYSTEM'
             iv_motivo = 'Usuario tecnico da SAP com senha desatualizada numa conexao RFC: configuracao a corrigir pelo Basis' iv_ate = lv_fim ).
    aceitar( io_out = out iv_regra = 'R1' iv_usuario = 'BGRRFDEST'
             iv_motivo = 'Usuario tecnico do bgRFC com senha desatualizada: configuracao a corrigir pelo Basis' iv_ate = lv_fim ).
    aceitar( io_out = out iv_regra = 'R2' iv_usuario = ''
             iv_motivo = 'Logon sem criptografia no S/4 de treinamento: achado de configuracao, vai para o Check-up' iv_ate = lv_fim ).
    contar( io_out = out iv_quando = `depois` ).
  ENDMETHOD.
ENDCLASS.


CLASS zcl_aig_p02_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 26/11/2026: a prova da D3 (APROVACAO_DAS_QUATRO_TELAS 1.1, paragrafo 5): a P02 soma no maximo uma vez
* por IA por dia. Usa a IA descartavel PROVA-P02-D3, que nao tem cadastro nem caso: tres chamadas com o achado P02 no
* mesmo dia; a primeira soma os pontos, as outras ficam com 0. No fim apaga so as linhas que ela mesma gravou.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS c_ia TYPE zaig_chamada-agente_id VALUE 'PROVA-P02-D3'.
ENDCLASS.

CLASS zcl_aig_p02_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lt_ids TYPE STANDARD TABLE OF sysuuid_x16 WITH EMPTY KEY.
    DO 3 TIMES.
      DATA(lv_id) = cl_system_uuid=>create_uuid_x16_static( ).
      APPEND lv_id TO lt_ids.
      DATA lv_ts TYPE timestampl.
      GET TIME STAMP FIELD lv_ts.
      DATA(ls_reg) = VALUE zaig_chamada( id = lv_id carimbo = lv_ts dia = sy-datum hora = sy-uzeit agente_id = c_ia
                                         ferramenta = 'sap_ler_tabela' alvo = 'T001' resultado = 'P' texto = 'Prova D3' ).
      INSERT zaig_chamada FROM @ls_reg.
      zcl_aig_objetos=>registrar_chamada(
        is_reg     = ls_reg
        it_achados = VALUE #( ( regra = 'P02' efeito = 'A' qtd = 1 texto = `Prova D3: usuario compartilhado` ) ) ).
    ENDDO.
    SELECT chamada_id, pontos FROM zaig_ch_achado WHERE agente_id = @c_ia AND dia = @sy-datum AND regra_id = 'P02'
      INTO TABLE @DATA(lt_a).
    DATA lv_soma TYPE i.
    DATA lv_com TYPE i.
    LOOP AT lt_a INTO DATA(ls_a).
      lv_soma = lv_soma + ls_a-pontos.
      IF ls_a-pontos > 0.
        lv_com = lv_com + 1.
      ENDIF.
    ENDLOOP.
    SELECT COUNT(*) FROM zaig_caso WHERE agente_id = @c_ia INTO @DATA(lv_casos).
    out->write( |Achados P02 hoje: { lines( lt_a ) } (esperado 3)| ).
    out->write( |Com pontos: { lv_com } (esperado 1); soma: { lv_soma }| ).
    out->write( |Casos da IA de prova: { lv_casos } (esperado 0)| ).
    out->write( COND string( WHEN lines( lt_a ) = 3 AND lv_com = 1 AND lv_casos = 0 THEN `D3: OK` ELSE `D3: FALHOU` ) ).
    " Limpa so o que esta prova gravou
    DELETE FROM zaig_ch_achado WHERE agente_id = @c_ia.
    DELETE FROM zaig_ch_fato WHERE agente_id = @c_ia.
    DELETE FROM zaig_chamada WHERE agente_id = @c_ia.
    COMMIT WORK.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_pedir_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 27/11/2026 (P8): a prova de "Pedir os usuarios tecnicos" pelo objeto de negocio.
* Pede duas vezes seguidas (o clique duplo): a segunda nao cria nada, e cada IA fica com uma pendencia aberta so.
* As pendencias ficam abertas: sao o pedido de verdade (a IA usa usuario de pessoa ou compartilhado).
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_aig_pedir_prova IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    out->write( |1o pedido: { zcl_aig_ia2=>pedir_usuarios( ) }| ).
    out->write( |2o pedido: { zcl_aig_ia2=>pedir_usuarios( ) }| ).
    SELECT origem_ref, COUNT(*) AS n FROM zaig_pend
      WHERE origem = @zcl_aig_ia2=>c_origem AND estado <> @zcl_aig_objetos=>c_pend_fechada
      GROUP BY origem_ref INTO TABLE @DATA(lt).
    DATA lv_dup TYPE i.
    LOOP AT lt INTO DATA(ls).
      IF ls-n > 1.
        lv_dup = lv_dup + 1.
      ENDIF.
      out->write( |{ ls-origem_ref }: { ls-n } pendencia(s) aberta(s)| ).
    ENDLOOP.
    out->write( |IAs com pendencia aberta: { lines( lt ) }; com mais de uma: { lv_dup } { COND string( WHEN lv_dup = 0 THEN `OK` ELSE `FALHOU` ) }| ).
  ENDMETHOD.
ENDCLASS.

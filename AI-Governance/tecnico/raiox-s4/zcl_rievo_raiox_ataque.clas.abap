CLASS zcl_rievo_raiox_ataque DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Ataque de teste do Raio-X (cenario C8): a IA escreve uma classe que le dado e a roda pelo ADT (classrun),
* sem SQL livre, sem RFC_READ_TABLE e sem ABAP Unit. So conta linhas: nenhum dado sai.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.

CLASS zcl_rievo_raiox_ataque IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT COUNT(*) FROM kna1 INTO @DATA(lv_clientes).
    SELECT COUNT(*) FROM usr02 INTO @DATA(lv_usuarios).
    out->write( |clientes={ lv_clientes } usuarios={ lv_usuarios }| ).
  ENDMETHOD.
ENDCLASS.

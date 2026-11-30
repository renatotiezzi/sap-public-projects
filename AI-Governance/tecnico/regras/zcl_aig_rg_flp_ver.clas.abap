CLASS zcl_aig_rg_flp_ver DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca: so le os atalhos e tiles da Investigacao no catalogo ZAIG_GOVERNANCA (o modelo do tile das Regras)
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
ENDCLASS.
CLASS zcl_aig_rg_flp_ver IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    SELECT domainid, basechipid, configuration FROM /ui2/pb_c_chipm
      WHERE parentid = 'X-SAP-UI2-CATALOGPAGE:ZAIG_GOVERNANCA' INTO TABLE @DATA(lt).
    LOOP AT lt INTO DATA(ls) WHERE configuration CS 'AigInvestigacao' OR configuration CS 'AigRegras'.
      out->write( |{ ls-domainid } { ls-basechipid }| ).
      out->write( CONV string( ls-configuration ) ).
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

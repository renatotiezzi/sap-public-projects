@EndUserText.label : 'Monitor MCP: achados gravados pela coleta'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_achado {

  key client   : abap.clnt not null;
  key dia      : abap.dats not null;
  key hora     : abap.tims not null;
  key regra    : abap.char(3) not null;
  key usuario  : abap.char(40) not null;
  key ip       : abap.char(45) not null;
  nome         : abap.char(60);
  gravidade    : abap.char(8);
  qtd          : abap.int4;
  primeiro     : abap.char(14);
  ultimo       : abap.char(14);
  terminal     : abap.char(40);
  eventos      : abap.char(60);
  detalhe      : abap.char(255);
  coletado_em  : abap.dec(21,7);
  coletado_por : abap.char(12);

}

@EndUserText.label : 'RIEVO Raio-X: a licenca instalada'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zrievo_licenca {

  key client    : abap.clnt not null;
  key id        : abap.char(10) not null;
  chave         : abap.string(0);
  gravada_em    : timestampl;
  gravada_por   : syuname;
  conf_valida   : abap_boolean;
  conf_validade : abap.dats;
  conf_cliente  : abap.char(80);
  conf_em       : timestampl;

}

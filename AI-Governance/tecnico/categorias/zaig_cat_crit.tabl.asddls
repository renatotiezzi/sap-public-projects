@EndUserText.label : 'Categorias de dado: os criterios'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_cat_crit {

  key client   : abap.clnt not null;
  key criterio : abap.char(12) not null;
  key valor    : abap.char(40) not null;
  categoria    : abap.char(20);
  prioridade   : abap.int4;
  porque       : abap.char(255);
  fabrica      : abap_boolean;
  alterado_por : abap.char(12);
  alterado_em  : timestampl;

}
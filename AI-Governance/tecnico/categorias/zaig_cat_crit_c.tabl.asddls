@EndUserText.label : 'Categorias de dado: os criterios do cliente'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_cat_crit_c {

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
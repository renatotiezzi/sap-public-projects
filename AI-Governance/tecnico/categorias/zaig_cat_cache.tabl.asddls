@EndUserText.label : 'Categorias de dado: o resultado guardado'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #L
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_cat_cache {

  key client   : abap.clnt not null;
  key objeto   : abap.char(40) not null;
  categoria    : abap.char(20);
  criterio     : abap.char(12);
  valor        : abap.char(60);
  texto        : abap.char(255);
  calculado_em : timestampl;

}
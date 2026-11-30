@EndUserText.label : 'Categorias de dado: as excecoes'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_cat_exc {

  key client : abap.clnt not null;
  key objeto : abap.char(40) not null;
  categoria  : abap.char(20);
  motivo     : abap.char(255);
  criado_por : abap.char(12);
  criado_em  : timestampl;

}
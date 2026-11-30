@EndUserText.label : 'Regras de governanca: as regras do modelo'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_modelo_rg {

  key client    : abap.clnt not null;
  key modelo_id : abap.char(20) not null;
  key regra_id  : abap.char(6) not null;
  parametros    : abap.char(1000);

}
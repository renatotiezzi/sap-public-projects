@EndUserText.label : 'Catalogo unico: o de/para dos IDs antigos'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_depara {

  key client    : abap.clnt not null;
  key origem    : abap.char(1) not null;
  key id_antigo : abap.char(6) not null;
  regra_id      : abap.char(6);
  onde          : abap.char(120);

}
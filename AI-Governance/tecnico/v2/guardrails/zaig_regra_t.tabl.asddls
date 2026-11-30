@EndUserText.label : 'Regras: o texto por idioma (de fabrica)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_regra_t {

  key client   : abap.clnt not null;
  key regra_id : abap.char(6) not null;
  key langu    : spras not null;
  titulo       : abap.char(120);
  porque       : abap.char(255);
  como         : abap.char(500);
  versao       : abap.char(10);

}

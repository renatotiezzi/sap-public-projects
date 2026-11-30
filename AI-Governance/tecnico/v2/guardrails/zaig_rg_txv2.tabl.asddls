@EndUserText.label : 'Regras: o texto da V2 (titulo, porque, como)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_txv2 {

  key client   : abap.clnt not null;
  key regra_id : abap.char(6) not null;
  titulo       : abap.char(120);
  porque       : abap.char(255);
  como         : abap.char(500);
  versao       : abap.char(10);

}
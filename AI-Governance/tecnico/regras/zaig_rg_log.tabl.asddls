@EndUserText.label : 'Regras de governanca: o rastro das mudancas'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_log {

  key client : abap.clnt not null;
  key id    : sysuuid_x16 not null;
  carimbo   : timestampl;
  usuario   : abap.char(12);
  regra_id  : abap.char(6);
  modelo_id : abap.char(20);
  acao      : abap.char(20);
  texto     : abap.char(255);

}

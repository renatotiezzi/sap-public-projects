@EndUserText.label : 'Regras: usuarios travados pela regra'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_bloq {

  key client : abap.clnt not null;
  key id     : sysuuid_x16 not null;
  carimbo    : timestampl;
  usuario    : abap.char(12);
  agente_id  : abap.char(20);
  chamada_id : sysuuid_x16;
  regra      : abap.char(6);
  alvo       : abap.char(120);
  estado     : abap.char(1);
  texto      : abap.char(255);
  feito_por  : abap.char(12);
  feito_em   : timestampl;

}

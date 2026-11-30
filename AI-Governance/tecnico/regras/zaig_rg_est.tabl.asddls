@EndUserText.label : 'Regras de governanca: o estado na empresa'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_est {

  key client   : abap.clnt not null;
  key regra_id : abap.char(6) not null;
  ligada       : abap_boolean;
  efeito       : abap.char(1);
  parametros   : abap.char(1000);
  alterado_por : abap.char(12);
  alterado_em  : timestampl;

}
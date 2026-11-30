@EndUserText.label : 'Modelos de regras: o ativo do cliente'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_modelo_est {

  key client    : abap.clnt not null;
  key modelo_id : abap.char(20) not null;
  ativo         : abap_boolean;
  ativado_por   : abap.char(12);
  ativado_em    : timestampl;

}

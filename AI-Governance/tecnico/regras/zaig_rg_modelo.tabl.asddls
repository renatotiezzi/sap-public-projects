@EndUserText.label : 'Regras de governanca: os modelos'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_modelo {

  key client    : abap.clnt not null;
  key modelo_id : abap.char(20) not null;
  ordem         : abap.int4;
  titulo        : abap.char(60);
  para_quem     : abap.char(255);
  icone         : abap.char(40);
  de_fabrica    : abap_boolean;
  ativo         : abap_boolean;
  ativado_por   : abap.char(12);
  ativado_em    : timestampl;

}
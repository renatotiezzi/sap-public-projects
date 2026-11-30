@EndUserText.label : 'Regras: usuarios que a R20 nunca trava'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_nbloq {

  key client  : abap.clnt not null;
  key usuario : abap.char(12) not null;
  motivo      : abap.char(255);
  criado_por  : abap.char(12);
  criado_em   : timestampl;

}
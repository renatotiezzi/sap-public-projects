@EndUserText.label : 'Raio-X: excecoes (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_exc_d {

  key mandt       : mandt not null;
  key excid       : sysuuid_x16 not null;
  regra           : abap.char(3);
  usuario         : abap.char(40);
  motivo          : abap.char(255);
  validoate       : abap.dats;
  situacao        : abap.char(8);
  criticidade     : abap.int1;
  criadopor       : abp_creation_user;
  criadoem        : abp_creation_tstmpl;
  alteradopor     : abp_lastchange_user;
  alteradoem      : abp_lastchange_tstmpl;
  localalteradoem : abp_locinst_lastchange_tstmpl;
  "%admin"        : include sych_bdl_draft_admin_inc;

}
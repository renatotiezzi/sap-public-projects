@EndUserText.label : 'Raio-X: a configuracao (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_cfg_d {

  key mandt       : mandt not null;
  key id          : abap.char(10) not null;
  avisomodo       : abap.char(1);
  modotexto       : abap.char(20);
  avisogravidade  : abap.char(1);
  gravidadetexto  : abap.char(20);
  destinatarios   : abap.char(255);
  vigiahoras      : abap.int4;
  alteradopor     : abp_lastchange_user;
  alteradoem      : abp_lastchange_tstmpl;
  localalteradoem : abp_locinst_lastchange_tstmpl;
  "%admin"        : include sych_bdl_draft_admin_inc;

}
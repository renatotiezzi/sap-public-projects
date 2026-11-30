@EndUserText.label : 'Central de Agentes: a configuracao (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_config_d {

  key mandt       : mandt not null;
  key id          : abap.char(10) not null;
  modobloqueio    : abap.char(1);
  modotexto       : abap.char(20);
  simulacao       : abap_boolean;
  guardadias      : abap.int4;
  alteradopor     : abp_lastchange_user;
  alteradoem      : abp_lastchange_tstmpl;
  localalteradoem : abp_locinst_lastchange_tstmpl;
  "%admin"        : include sych_bdl_draft_admin_inc;

}
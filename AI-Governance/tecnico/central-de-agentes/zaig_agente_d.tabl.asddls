@EndUserText.label : 'Central de Agentes: o agente (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_agente_d {

  key mandt         : mandt not null;
  key agenteid      : abap.char(20) not null;
  nome              : abap.char(60);
  dono              : abap.char(60);
  usuario           : xubname;
  perfilid          : abap.char(20);
  estado            : abap.char(1);
  estadotexto       : abap.char(20);
  estadocriticidade : abap.int1;
  validoate         : abap.dats;
  motivo            : abap.char(120);
  criadopor         : abp_creation_user;
  criadoem          : abp_creation_tstmpl;
  alteradopor       : abp_lastchange_user;
  alteradoem        : abp_lastchange_tstmpl;
  localalteradoem   : abp_locinst_lastchange_tstmpl;
  "%admin"          : include sych_bdl_draft_admin_inc;

}
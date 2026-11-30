@EndUserText.label : 'Central de Agentes: o perfil (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_perfil_d {

  key mandt       : mandt not null;
  key perfilid    : abap.char(20) not null;
  nome            : abap.char(60);
  descricao       : abap.char(255);
  predefinido     : abap_boolean;
  limitedia       : abap.int4;
  sistemas        : abap.char(30);
  cpfcnpj         : abap.char(1);
  horade          : abap.tims;
  horaate         : abap.tims;
  criadopor       : abp_creation_user;
  criadoem        : abp_creation_tstmpl;
  alteradopor     : abp_lastchange_user;
  alteradoem      : abp_lastchange_tstmpl;
  localalteradoem : abp_locinst_lastchange_tstmpl;
  "%admin"        : include sych_bdl_draft_admin_inc;

}
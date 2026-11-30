@EndUserText.label : 'Central de Agentes: o que o perfil libera (draft)'
@AbapCatalog.enhancement.category : #EXTENSIBLE_ANY
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_permis_d {

  key mandt       : mandt not null;
  key perfilid    : abap.char(20) not null;
  key ferramenta  : abap.char(30) not null;
  alvos           : abap.char(255);
  mascarados      : abap.char(255);
  maxlinhas       : abap.int4;
  chamadashora    : abap.int4;
  horade          : abap.tims;
  horaate         : abap.tims;
  localalteradoem : abp_locinst_lastchange_tstmpl;
  "%admin"        : include sych_bdl_draft_admin_inc;

}
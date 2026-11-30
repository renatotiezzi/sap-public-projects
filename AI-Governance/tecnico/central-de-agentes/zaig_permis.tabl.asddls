@EndUserText.label : 'Central de Agentes: o que o perfil libera'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_permis {

  key client        : abap.clnt not null;
  key perfil_id     : abap.char(20) not null;
  key ferramenta    : abap.char(30) not null;
  alvos             : abap.char(255);
  mascarados        : abap.char(255);
  max_linhas        : abap.int4;
  chamadas_hora     : abap.int4;
  hora_de           : abap.tims;
  hora_ate          : abap.tims;
  local_alterado_em : abp_locinst_lastchange_tstmpl;

}
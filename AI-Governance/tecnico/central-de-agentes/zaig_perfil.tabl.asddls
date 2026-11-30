@EndUserText.label : 'Central de Agentes: o perfil'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_perfil {

  key client        : abap.clnt not null;
  key perfil_id     : abap.char(20) not null;
  nome              : abap.char(60);
  descricao         : abap.char(255);
  predefinido       : abap_boolean;
  limite_dia        : abap.int4;
  sistemas          : abap.char(30);
  cpf_cnpj          : abap.char(1);
  hora_de           : abap.tims;
  hora_ate          : abap.tims;
  criado_por        : abp_creation_user;
  criado_em         : abp_creation_tstmpl;
  alterado_por      : abp_lastchange_user;
  alterado_em       : abp_lastchange_tstmpl;
  local_alterado_em : abp_locinst_lastchange_tstmpl;

}
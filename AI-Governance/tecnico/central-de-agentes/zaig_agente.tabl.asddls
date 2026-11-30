@EndUserText.label : 'Central de Agentes: o agente'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_agente {

  key client        : abap.clnt not null;
  key agente_id     : abap.char(20) not null;
  nome              : abap.char(60);
  dono              : abap.char(60);
  usuario           : xubname;
  perfil_id         : abap.char(20);
  estado            : abap.char(1);
  valido_ate        : abap.dats;
  motivo            : abap.char(120);
  criado_por        : abp_creation_user;
  criado_em         : abp_creation_tstmpl;
  alterado_por      : abp_lastchange_user;
  alterado_em       : abp_lastchange_tstmpl;
  local_alterado_em : abp_locinst_lastchange_tstmpl;
  tipo              : abap.char(1);
  origem            : abap.char(1);

}
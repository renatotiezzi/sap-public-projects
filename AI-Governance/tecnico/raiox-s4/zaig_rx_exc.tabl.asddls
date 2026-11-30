@EndUserText.label : 'Raio-X: excecoes aprovadas, com validade'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_exc {

  key client        : abap.clnt not null;
  key exc_id        : sysuuid_x16 not null;
  regra             : abap.char(3);
  usuario           : abap.char(40);
  motivo            : abap.char(255);
  valido_ate        : abap.dats;
  criado_por        : abp_creation_user;
  criado_em         : abp_creation_tstmpl;
  alterado_por      : abp_lastchange_user;
  alterado_em       : abp_lastchange_tstmpl;
  local_alterado_em : abp_locinst_lastchange_tstmpl;

}
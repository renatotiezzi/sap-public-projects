@EndUserText.label : 'Central de Agentes: a configuracao'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_config {

  key client        : abap.clnt not null;
  key id            : abap.char(10) not null;
  modo_bloqueio     : abap.char(1);
  simulacao         : abap_boolean;
  guarda_dias       : abap.int4;
  alterado_por      : abp_lastchange_user;
  alterado_em       : abp_lastchange_tstmpl;
  local_alterado_em : abp_locinst_lastchange_tstmpl;
  caso_limiar       : abap.int4;
  ret_chamada       : abap.int4;
  ret_fato          : abap.int4;
  ret_achado        : abap.int4;
  ret_caso          : abap.int4;
  ret_evid          : abap.int4;
  ret_rx            : abap.int4;
  pend_conferir     : abap.char(10);

}
@EndUserText.label : 'Raio-X: a configuracao (aviso e vigia)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_cfg {

  key client        : abap.clnt not null;
  key id            : abap.char(10) not null;
  aviso_modo        : abap.char(1);
  aviso_gravidade   : abap.char(1);
  destinatarios     : abap.char(255);
  vigia_horas       : abap.int4;
  alterado_por      : abp_lastchange_user;
  alterado_em       : abp_lastchange_tstmpl;
  local_alterado_em : abp_locinst_lastchange_tstmpl;

}
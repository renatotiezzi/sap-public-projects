@EndUserText.label : 'Agentes do produto: a fila de pedidos'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ag_fila {

  key client  : abap.clnt not null;
  key id      : sysuuid_x16 not null;
  agente_id   : abap.char(20);
  objeto_tipo : abap.char(20);
  objeto_id   : abap.char(120);
  motivo      : abap.char(255);
  origem      : abap.char(10);
  pedido_por  : abap.char(12);
  criado      : timestampl;
  estado      : abap.char(1);
  exec_id     : sysuuid_x16;

}

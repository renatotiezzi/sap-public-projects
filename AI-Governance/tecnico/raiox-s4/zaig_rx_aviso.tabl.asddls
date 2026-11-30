@EndUserText.label : 'Raio-X: os avisos enviados ou simulados'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_aviso {

  key client    : abap.clnt not null;
  key aviso_id  : sysuuid_x16 not null;
  tipo          : abap.char(8);
  dia           : abap.dats;
  usuario       : abap.char(40);
  gravidade     : abap.char(8);
  regras        : abap.int4;
  vezes         : abap.int4;
  modo          : abap.char(1);
  destinatarios : abap.char(255);
  resultado     : abap.char(120);
  criado_em     : timestampl;
  criado_por    : abap.char(12);

}
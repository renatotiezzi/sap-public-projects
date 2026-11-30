@EndUserText.label : 'Investigacao: as evidencias de cada trabalho'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_inv_evid {

  key client  : abap.clnt not null;
  key id      : sysuuid_x16 not null;
  trabalho_id : sysuuid_x16;
  sujeito     : abap.char(20);
  seq         : abap.int4;
  tipo        : abap.char(12);
  chave       : abap.char(120);
  descricao   : abap.char(255);
  origem      : abap.char(60);
  vezes       : abap.int4;
  sensivel    : abap.char(1);

}

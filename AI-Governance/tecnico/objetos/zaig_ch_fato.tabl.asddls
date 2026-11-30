@EndUserText.label : 'Os oito objetos: o que a chamada tocou (sem titular)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ch_fato {

  key client     : abap.clnt not null;
  key chamada_id : sysuuid_x16 not null;
  key objeto     : abap.char(40) not null;
  tipo           : abap.char(10);
  categoria      : abap.char(20);
  cat_origem     : abap.char(20);
  dia            : abap.dats;
  agente_id      : abap.char(20);

}

@EndUserText.label : 'Agentes do produto: cada execucao'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ag_exec {

  key client     : abap.clnt not null;
  key id         : sysuuid_x16 not null;
  agente_id      : abap.char(20);
  fila_id        : sysuuid_x16;
  objeto_tipo    : abap.char(20);
  objeto_id      : abap.char(120);
  origem         : abap.char(10);
  dia            : abap.dats;
  inicio         : timestampl;
  fim            : timestampl;
  passos         : abap.int4;
  tokens_entrada : abap.int4;
  tokens_saida   : abap.int4;
  estado         : abap.char(1);
  erro           : abap.char(255);
  adaptador      : abap.char(10);
  modelo         : abap.char(60);
  usuario        : abap.char(12);

}

@EndUserText.label : 'Agentes do produto: o cadastro de cada agente'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ag_cad {

  key client     : abap.clnt not null;
  key agente_id  : abap.char(20) not null;
  nome           : abap.char(60);
  descricao      : abap.char(255);
  classe         : abap.char(30);
  ligado         : abap.char(1);
  gatilho        : abap.char(1);
  agenda         : abap.char(10);
  adaptador      : abap.char(10);
  modelo         : abap.char(60);
  max_passos     : abap.int4;
  max_tokens_dia : abap.int4;
  alterado_por   : abap.char(12);
  alterado_em    : timestampl;

}

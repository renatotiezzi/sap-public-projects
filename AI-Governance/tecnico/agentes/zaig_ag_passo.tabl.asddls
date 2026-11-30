@EndUserText.label : 'Agentes do produto: cada passo de uma execucao'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ag_passo {

  key client  : abap.clnt not null;
  key exec_id : sysuuid_x16 not null;
  key seq     : abap.int4 not null;
  tipo        : abap.char(10);
  ferramenta  : abap.char(30);
  resultado   : abap.char(1);
  carimbo     : timestampl;
  entrada     : abap.string(0);
  saida       : abap.string(0);

}

@EndUserText.label : 'Visao geral: os numeros por dia e hora'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_kpi_dia {

  key client : abap.clnt not null;
  key dia    : abap.dats not null;
  key hora   : abap.numc(2) not null;
  key tipo   : abap.char(10) not null;
  key agente : abap.char(20) not null;
  key motivo : abap.char(40) not null;
  qtd        : abap.int4;
  atualizado : timestampl;

}

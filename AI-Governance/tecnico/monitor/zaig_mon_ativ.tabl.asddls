@EndUserText.label : 'Monitor MCP: atividades do dia ja calculadas'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #L
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_mon_ativ {

  key client   : abap.clnt not null;
  key dia      : abap.dats not null;
  key usuario  : abap.char(40) not null;
  calculado    : timestampl;
  blocos       : abap.int4;
  frase        : abap.char(255);
  dados        : abap.string(0);

}

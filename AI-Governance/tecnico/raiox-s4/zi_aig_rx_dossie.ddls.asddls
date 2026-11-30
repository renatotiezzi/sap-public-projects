@EndUserText.label: 'Monitor MCP: dossie do suspeito (a lupa)'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_AIG_RX_QUERY'
@UI.headerInfo: { typeName: 'Linha do dossiê', typeNamePlural: 'Dossiê' }
define custom entity ZI_AIG_RX_DOSSIE
{
      @UI.hidden: true
  key Dia     : abap.dats;
      @UI.hidden: true
  key HoraDe  : abap.tims;
      @UI.hidden: true
  key HoraAte : abap.tims;
      @UI.hidden: true
  key Usuario : abap.char(40);
      @UI.lineItem: [{ position: 10, label: '#' }]
  key Linha   : abap.int4;
      @UI.lineItem: [{ position: 20, label: 'Quando' }]
      Quando  : abap.char(19);
      @UI.lineItem: [{ position: 30, label: 'Fonte' }]
      Fonte   : abap.char(4);
      @UI.lineItem: [{ position: 40, label: 'IP' }]
      Ip      : abap.char(45);
      @UI.lineItem: [{ position: 50, label: 'O que fez' }]
      OQue    : abap.char(200);
}

@EndUserText.label: 'Monitor MCP: as atividades do dia'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_AIG_MON_ATIVIDADE'
@UI.headerInfo: { typeName: 'Atividade', typeNamePlural: 'As atividades do dia' }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Seq', direction: #ASC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
define custom entity ZI_AIG_ATIVIDADE
{
      @UI.hidden: true
  key Dia     : abap.dats;
      @UI.hidden: true
  key Usuario : abap.char(40);
      @UI.lineItem: [{ position: 10, label: '#' }]
  key Seq     : abap.int4;
      @UI.lineItem: [{ position: 20, label: 'De' }]
      De      : abap.char(8);
      @UI.lineItem: [{ position: 30, label: 'Até' }]
      Ate     : abap.char(8);
      @UI.lineItem: [{ position: 40, label: 'Por onde' }]
      Canal   : abap.char(40);
      @UI.lineItem: [{ position: 50, label: 'O que fez' }]
      Resumo  : abap.char(255);
      @UI.lineItem: [{ position: 60, label: 'Registros' }]
      Vezes   : abap.int4;
      @UI.lineItem: [{ position: 70, label: 'IP' }]
      Ip      : abap.char(45);
}

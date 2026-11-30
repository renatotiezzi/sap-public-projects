@EndUserText.label: 'Monitor MCP: a saude da coleta (app)'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_AIG_RX_VIGIA'
@UI.headerInfo: { typeName: 'Item da saúde', typeNamePlural: 'Saúde da coleta',
                  title: { type: #STANDARD, value: 'Item' },
                  description: { type: #STANDARD, value: 'Situacao' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Saúde' } ]
// A saude do Raio-X, lida na hora pela classe ZCL_AIG_RX_VIGIA: a coleta, os buracos, o job, a licenca,
// o aviso, as excecoes, a guarda e o dossie.
define custom entity ZAIG_RX_C_SAUDE
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'A saúde', position: 10 } ]
      @UI.hidden: true
  key Ordem       : abap.int4;
      @UI.lineItem: [ { position: 10, label: 'O que', importance: #HIGH } ]
      @UI.identification: [ { position: 10, label: 'O que' } ]
      @EndUserText.label: 'O que'
      Item        : abap.char(40);
      @UI.lineItem: [ { position: 20, label: 'Situação', importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 20, label: 'Situação', criticality: 'Criticidade' } ]
      @EndUserText.label: 'Situação'
      Situacao    : abap.char(20);
      @UI.hidden: true
      Criticidade : abap.int1;
      @UI.lineItem: [ { position: 30, label: 'Detalhe', importance: #HIGH } ]
      @UI.identification: [ { position: 30, label: 'Detalhe' } ]
      @EndUserText.label: 'Detalhe'
      Detalhe     : abap.char(255);
}

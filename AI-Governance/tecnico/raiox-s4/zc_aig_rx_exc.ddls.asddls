@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Raio-X: excecoes (app)'
@Metadata.allowExtensions: true
@UI.headerInfo: { typeName: 'Exceção', typeNamePlural: 'Exceções',
                  title: { type: #STANDARD, value: 'Usuario' },
                  description: { type: #STANDARD, value: 'Motivo' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Exceções' } ]
@UI.presentationVariant: [ { sortOrder: [ { by: 'ValidoAte', direction: #ASC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
define root view entity ZC_AIG_RX_EXC
  provider contract transactional_query
  as projection on ZR_AIG_RX_EXC
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O risco aceito', position: 10 } ]
      @UI.hidden: true
  key ExcId,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10, label: 'Regra (R1 a R18, ou * para todas)' } ]
      @EndUserText.label: 'Regra'
      Regra,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20, label: 'Usuário (em branco: achados sem usuário)' } ]
      @EndUserText.label: 'Usuário'
      Usuario,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @UI.identification: [ { position: 30, label: 'Motivo: por que o risco é aceito' } ]
      @UI.multiLineText: true
      @EndUserText.label: 'Motivo'
      Motivo,
      @UI.lineItem: [ { position: 40, importance: #HIGH } ]
      @UI.identification: [ { position: 40, label: 'Vale até (no máximo um ano)' } ]
      @EndUserText.label: 'Vale até'
      ValidoAte,
      @UI.lineItem: [ { position: 50, importance: #HIGH, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Situação'
      Situacao,
      @UI.hidden: true
      Criticidade,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Aceito por'
      CriadoPor,
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Aceito em'
      CriadoEm,
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'Alterado por'
      AlteradoPor,
      @UI.hidden: true
      AlteradoEm,
      @UI.hidden: true
      LocalAlteradoEm
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central: a conformidade do agente em 7 e 30 dias'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Período', typeNamePlural: 'Períodos',
                  title: { type: #STANDARD, value: 'Periodo' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Ordem', direction: #ASC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
define view entity ZC_AIG_AG_PERIODO
  as select from ZI_AIG_AG_PER_U
{
      @UI.hidden: true
  key AgenteId,
      @UI.hidden: true
  key Ordem,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @EndUserText.label: 'Período'
      Periodo,
      @UI.lineItem: [ { position: 20, importance: #HIGH, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Situação'
      cast( case when Violacoes > 0 then 'Fora da política' else 'Dentro da política' end as abap.char( 20 ) ) as Situacao,
      @UI.hidden: true
      case when Violacoes > 0 then 1 else 3 end as Criticidade,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @EndUserText.label: 'Chamadas'
      Chamadas,
      @UI.lineItem: [ { position: 40, importance: #HIGH } ]
      @EndUserText.label: 'Violações (barradas)'
      Violacoes,
      @UI.lineItem: [ { position: 50, importance: #MEDIUM } ]
      @EndUserText.label: 'Dias fora da política'
      DiasFora,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @EndUserText.label: 'Dias com uso'
      DiasComUso,
      @UI.lineItem: [ { position: 70, importance: #LOW } ]
      @EndUserText.label: 'Com CPF/CNPJ escondido'
      Escondidos
}

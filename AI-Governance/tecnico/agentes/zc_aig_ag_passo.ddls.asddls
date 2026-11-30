@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: passos'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Passo', typeNamePlural: 'Passos',
                  title: { type: #STANDARD, value: 'Tipo' },
                  description: { type: #STANDARD, value: 'Ferramenta' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Seq', direction: #ASC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
define view entity ZC_AIG_AG_PASSO
  as select from zaig_ag_passo
{
      @UI.facet: [ { id: 'Passo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O passo', position: 10 } ]
      @UI.hidden: true
  key exec_id    as ExecId,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Nº'
  key seq        as Seq,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Quem'
      cast( case tipo when 'IA' then 'A IA pensou' else 'Ferramenta (porta)' end as abap.char( 20 ) ) as Tipo,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Ferramenta'
      ferramenta as Ferramenta,
      @UI.lineItem: [ { position: 40, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 40, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Resultado'
      cast( case resultado when 'P' then 'Ok' when 'B' then 'Barrado' else 'Erro' end as abap.char( 8 ) ) as Resultado,
      @UI.hidden: true
      case resultado when 'P' then 3 when 'B' then 1 else 2 end as Criticidade,
      @UI.lineItem: [ { position: 50, importance: #LOW } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Quando'
      carimbo    as Carimbo,
      @UI.identification: [ { position: 60 } ]
      @UI.multiLineText: true
      @EndUserText.label: 'O que pediu'
      entrada    as Entrada,
      @UI.identification: [ { position: 70 } ]
      @UI.multiLineText: true
      @EndUserText.label: 'O que voltou'
      saida      as Saida
}

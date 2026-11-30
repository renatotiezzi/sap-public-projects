@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: chamadas'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Chamada', typeNamePlural: 'Chamadas',
                  title: { type: #STANDARD, value: 'Ferramenta' },
                  description: { type: #STANDARD, value: 'AgenteId' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Carimbo', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Chamadas' },
                        { qualifier: 'Barradas', text: 'Barradas', filter: 'ResultadoCodigo EQ "B"' } ]
define view entity ZC_AIG_CHAMADA
  as select from zaig_chamada
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'A chamada', position: 10 } ]
      @UI.hidden: true
  key id         as Id,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Quando'
      carimbo    as Carimbo,
      @UI.identification: [ { position: 12 } ]
      @EndUserText.label: 'Dia'
      dia        as Dia,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Agente'
      agente_id  as AgenteId,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Usuário SAP'
      usuario    as Usuario,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Método MCP'
      metodo     as Metodo,
      @UI.lineItem: [ { position: 50, importance: #HIGH } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Ferramenta'
      ferramenta as Ferramenta,
      @UI.lineItem: [ { position: 60, importance: #HIGH } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Alvo'
      alvo       as Alvo,
      @UI.lineItem: [ { position: 70, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 70, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Resultado'
      cast( case resultado when 'P' then 'Permitida' when 'B' then 'Barrada' else 'Erro' end as abap.char( 10 ) ) as Resultado,
      @UI.hidden: true
      resultado  as ResultadoCodigo,
      @UI.hidden: true
      case resultado when 'P' then 3 when 'B' then 1 else 2 end as Criticidade,
      @UI.lineItem: [ { position: 80, importance: #HIGH } ]
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'Motivo'
      motivo     as Motivo,
      @UI.identification: [ { position: 90 } ]
      @EndUserText.label: 'O que a Central respondeu'
      texto      as Texto,
      @UI.lineItem: [ { position: 100, importance: #LOW } ]
      @UI.identification: [ { position: 100 } ]
      @EndUserText.label: 'Linhas'
      linhas     as Linhas,
      @UI.lineItem: [ { position: 110, importance: #LOW } ]
      @UI.identification: [ { position: 110 } ]
      @EndUserText.label: 'Duração (ms)'
      duracao_ms as DuracaoMs,
      @UI.identification: [ { position: 120 } ]
      @EndUserText.label: 'IP'
      ip         as Ip
}

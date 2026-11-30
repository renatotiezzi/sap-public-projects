@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: ferramentas'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
@UI.headerInfo: { typeName: 'Ferramenta', typeNamePlural: 'Ferramentas',
                  title: { type: #STANDARD, value: 'Titulo' },
                  description: { type: #STANDARD, value: 'Ferramenta' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Ferramentas' } ]
define view entity ZC_AIG_FERRAM
  as select from zaig_ferram
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'A ferramenta', position: 10 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Ferramenta (nome MCP)'
  key ferramenta    as Ferramenta,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Título'
      titulo        as Titulo,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'O que faz'
      descricao     as Descricao,
      @UI.lineItem: [ { position: 40, importance: #HIGH } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Tipo'
      cast( case tipo when 'E' then 'Escrita' else 'Leitura' end as abap.char( 10 ) ) as Tipo,
      @UI.lineItem: [ { position: 50, importance: #HIGH, criticality: 'RiscoCriticidade' } ]
      @UI.identification: [ { position: 50, criticality: 'RiscoCriticidade' } ]
      @EndUserText.label: 'Risco'
      cast( case risco when 'A' then 'Alto' when 'M' then 'Médio' else 'Baixo' end as abap.char( 10 ) ) as Risco,
      @UI.hidden: true
      case risco when 'A' then 1 when 'M' then 2 else 3 end as RiscoCriticidade,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Ativa'
      ativa         as Ativa,
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Implementação'
      implementacao as Implementacao
}

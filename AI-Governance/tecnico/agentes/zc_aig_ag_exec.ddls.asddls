@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: execucoes'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Execução', typeNamePlural: 'Execuções dos agentes',
                  title: { type: #STANDARD, value: 'AgenteId' },
                  description: { type: #STANDARD, value: 'ObjetoId' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Inicio', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Execuções' },
                        { qualifier: 'Falhas', text: 'Com erro ou limite', filter: 'EstadoCodigo NE "F"' } ]
define view entity ZC_AIG_AG_EXEC
  as select from zaig_ag_exec
  association [0..*] to ZC_AIG_AG_PASSO as _Passos on _Passos.ExecId = $projection.Id
{
      @UI.facet: [ { id: 'Exec', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'A execução', position: 10 },
                   { id: 'Passos', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Passos', label: 'Os passos', position: 20 } ]
      @UI.hidden: true
  key id             as Id,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Início'
      inicio         as Inicio,
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Agente'
      agente_id      as AgenteId,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Objeto'
      objeto_id      as ObjetoId,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Disparado por'
      origem         as Origem,
      @UI.lineItem: [ { position: 50, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 50, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Estado'
      cast( case estado when 'F' then 'Feito' when 'R' then 'Rodando' when 'L' then 'Limite' else 'Erro' end as abap.char( 8 ) ) as Estado,
      @UI.hidden: true
      estado         as EstadoCodigo,
      @UI.hidden: true
      case estado when 'F' then 3 when 'R' then 2 when 'L' then 2 else 1 end as Criticidade,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Passos'
      passos         as Passos,
      @UI.lineItem: [ { position: 70, importance: #LOW } ]
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Tokens de entrada'
      tokens_entrada as TokensEntrada,
      @UI.lineItem: [ { position: 80, importance: #LOW } ]
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'Tokens de saída'
      tokens_saida   as TokensSaida,
      @UI.identification: [ { position: 90 } ]
      @EndUserText.label: 'IA'
      adaptador      as Adaptador,
      @UI.identification: [ { position: 100 } ]
      @EndUserText.label: 'Modelo'
      modelo         as Modelo,
      @UI.lineItem: [ { position: 110, importance: #MEDIUM } ]
      @UI.identification: [ { position: 110 } ]
      @EndUserText.label: 'Erro'
      erro           as Erro,
      @UI.identification: [ { position: 120 } ]
      @EndUserText.label: 'Fim'
      fim            as Fim,
      dia            as Dia,
      _Passos
}

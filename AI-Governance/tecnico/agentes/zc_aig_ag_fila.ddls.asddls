@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: a fila'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Pedido', typeNamePlural: 'A fila dos agentes',
                  title: { type: #STANDARD, value: 'ObjetoId' },
                  description: { type: #STANDARD, value: 'AgenteId' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Criado', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'A fila', filter: 'EstadoCodigo EQ "N"' } ]
define view entity ZC_AIG_AG_FILA
  as select from zaig_ag_fila
{
      @UI.facet: [ { id: 'Pedido', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O pedido', position: 10 } ]
      @UI.hidden: true
  key id          as Id,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Pedido em'
      criado      as Criado,
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Agente'
      agente_id   as AgenteId,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Objeto'
      objeto_id   as ObjetoId,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Motivo'
      motivo      as Motivo,
      @UI.lineItem: [ { position: 50, importance: #MEDIUM } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Disparado por'
      origem      as Origem,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Estado'
      cast( case estado when 'N' then 'Esperando' when 'E' then 'Rodando' when 'F' then 'Feito' else 'Falhou' end as abap.char( 10 ) ) as Estado,
      @UI.hidden: true
      estado      as EstadoCodigo,
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Pedido por'
      pedido_por  as PedidoPor
}

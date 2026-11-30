@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: relatorios'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Relatório', typeNamePlural: 'Relatórios dos agentes',
                  title: { type: #STANDARD, value: 'Titulo' },
                  description: { type: #STANDARD, value: 'AgenteId' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Criado', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Relatórios dos agentes' },
                        { qualifier: 'Estranhos', text: 'Estranhos', filter: 'AvaliacaoIa EQ "ESTRANHO"' } ]
define view entity ZC_AIG_AG_RELAT
  as select from zaig_ag_relat
  association [0..*] to ZC_AIG_AG_PASSO as _Passos on _Passos.ExecId = $projection.ExecId
{
      @UI.facet: [ { id: 'Relatorio', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O relatório', position: 10 },
                   { id: 'Passos', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Passos',
                     label: 'Como o agente chegou nele (cada passo, pela porta da Central)', position: 20 } ]
      @UI.hidden: true
  key id           as Id,
      @UI.hidden: true
      exec_id      as ExecId,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Quando'
      criado       as Criado,
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Agente'
      agente_id    as AgenteId,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Sobre o quê'
      objeto_tipo  as ObjetoTipo,
      @UI.selectionField: [ { position: 20 } ]
      @UI.lineItem: [ { position: 40, importance: #HIGH } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Objeto'
      objeto_id    as ObjetoId,
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { position: 50, importance: #HIGH } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Veredito'
      veredito     as Veredito,
      @UI.selectionField: [ { position: 40 } ]
      @UI.lineItem: [ { position: 60, importance: #HIGH, criticality: 'CriticidadeAvaliacao' } ]
      @UI.identification: [ { position: 60, criticality: 'CriticidadeAvaliacao' } ]
      @EndUserText.label: 'Normal ou estranho'
      avaliacao_ia as AvaliacaoIa,
      @UI.hidden: true
      case avaliacao_ia when 'ESTRANHO' then 1 when 'INCERTO' then 2 when 'NORMAL' then 3 else 0 end as CriticidadeAvaliacao,
      @UI.lineItem: [ { position: 70, importance: #MEDIUM, criticality: 'CriticidadeGravidade' } ]
      @UI.identification: [ { position: 70, criticality: 'CriticidadeGravidade' } ]
      @EndUserText.label: 'Gravidade'
      gravidade    as Gravidade,
      @UI.hidden: true
      case gravidade when 'CRITICA' then 1 when 'ALTA' then 1 when 'MEDIA' then 2 when 'BAIXA' then 3 else 0 end as CriticidadeGravidade,
      @UI.lineItem: [ { position: 80, importance: #HIGH } ]
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'O parecer'
      titulo       as Titulo,
      @UI.identification: [ { position: 90 } ]
      @UI.multiLineText: true
      @EndUserText.label: 'Por quê'
      texto        as Texto,
      @UI.identification: [ { position: 100 } ]
      @UI.multiLineText: true
      @EndUserText.label: 'Os fatos e de onde vieram'
      fatos        as Fatos,
      @UI.identification: [ { position: 110 } ]
      @UI.multiLineText: true
      @EndUserText.label: 'O que fazer'
      recomendacao as Recomendacao,
      @UI.lineItem: [ { position: 120, importance: #LOW } ]
      @UI.identification: [ { position: 120 } ]
      @EndUserText.label: 'O gestor'
      cast( case avaliacao when 'C' then 'Concordou' when 'D' then 'Discordou' else 'Não avaliou' end as abap.char( 12 ) ) as Avaliacao,
      @UI.identification: [ { position: 130 } ]
      @EndUserText.label: 'Avaliado por'
      avaliado_por as AvaliadoPor,
      dia          as Dia,
      _Passos
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: os agentes'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Agente do produto', typeNamePlural: 'Agentes do produto',
                  title: { type: #STANDARD, value: 'Nome' },
                  description: { type: #STANDARD, value: 'Descricao' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Agentes do produto' } ]
@ObjectModel.semanticKey: [ 'AgenteId' ]
define root view entity ZC_AIG_AG_CAD
  provider contract transactional_query
  as projection on ZR_AIG_AG_CAD
{
      @UI.facet: [ { id: 'Agente', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O agente', position: 10 },
                   { id: 'Conexao', purpose: #STANDARD, type: #FIELDGROUP_REFERENCE, targetQualifier: 'Conexao',
                     label: 'A conexão com a IA', position: 15 },
                   { id: 'Relatorios', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Relatorios', label: 'Os relatórios', position: 20 },
                   { id: 'Execucoes', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Execucoes', label: 'As execuções', position: 30 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH },
                      { type: #FOR_ACTION, dataAction: 'trocarIa', label: 'Trocar a IA' },
                      { type: #FOR_ACTION, dataAction: 'testarConexao', label: 'Testar conexão' } ]
      @UI.identification: [ { position: 10 },
                            { type: #FOR_ACTION, dataAction: 'trocarIa', label: 'Trocar a IA' },
                            { type: #FOR_ACTION, dataAction: 'testarConexao', label: 'Testar conexão' } ]
      @EndUserText.label: 'Agente'
  key AgenteId,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Nome'
      Nome,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'O que faz'
      Descricao,
      @UI.hidden: true
      Classe,
      @UI.hidden: true
      Ligado,
      @UI.lineItem: [ { position: 40, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 40, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Estado'
      Estado,
      @UI.hidden: true
      Criticidade,
      @UI.hidden: true
      GatilhoCodigo,
      @UI.lineItem: [ { position: 50, importance: #MEDIUM } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Por gatilho'
      Gatilho,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Agenda'
      Agenda,
      @UI.fieldGroup: [ { qualifier: 'Conexao', position: 10 } ]
      @EndUserText.label: 'IA'
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_IA_VH', element: 'Adaptador' } } ]
      @ObjectModel.text.element: [ 'AdaptadorTexto' ]
      @UI.textArrangement: #TEXT_FIRST
      Adaptador,
      @UI.lineItem: [ { position: 70, importance: #MEDIUM } ]
      @EndUserText.label: 'IA'
      AdaptadorTexto,
      @UI.lineItem: [ { position: 72, importance: #LOW } ]
      @UI.fieldGroup: [ { qualifier: 'Conexao', position: 20 } ]
      @EndUserText.label: 'Modelo'
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_MODELO_VH', element: 'Modelo' } } ]
      Modelo,
      @UI.lineItem: [ { position: 75, importance: #HIGH, criticality: 'CriticidadeConta' } ]
      @UI.fieldGroup: [ { qualifier: 'Conexao', position: 30, criticality: 'CriticidadeConta' } ]
      @EndUserText.label: 'Conta de IA'
      Conta,
      @UI.hidden: true
      CriticidadeConta,
      @UI.fieldGroup: [ { qualifier: 'Conexao', position: 40 } ]
      @EndUserText.label: 'Máximo de passos'
      MaxPassos,
      @UI.fieldGroup: [ { qualifier: 'Conexao', position: 50 } ]
      @EndUserText.label: 'Teto de tokens por dia'
      MaxTokensDia,
      @UI.identification: [ { position: 90 } ]
      @EndUserText.label: 'Alterado por'
      AlteradoPor,
      @UI.identification: [ { position: 100 } ]
      @EndUserText.label: 'Alterado em'
      AlteradoEm,
      _Relatorios,
      _Execucoes
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Raio-X: a configuracao (app)'
@Metadata.allowExtensions: true
@UI.headerInfo: { typeName: 'Configuração', typeNamePlural: 'Configuração',
                  title: { type: #STANDARD, value: 'ModoTexto' },
                  description: { type: #STANDARD, value: 'GravidadeTexto' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Configuração' } ]
define root view entity ZC_AIG_RX_CFG
  provider contract transactional_query
  as projection on ZR_AIG_RX_CFG
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O aviso por e-mail e a vigia da coleta', position: 10 } ]
      @UI.hidden: true
  key Id,
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @UI.textArrangement: #TEXT_ONLY
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZAIG_RX_I_MODO_VH', element: 'Modo' } } ]
      @ObjectModel.text.element: [ 'ModoTexto' ]
      @EndUserText.label: 'Aviso por e-mail'
      AvisoModo,
      @UI.hidden: true
      ModoTexto,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @UI.textArrangement: #TEXT_ONLY
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZAIG_RX_I_GRAV_VH', element: 'Gravidade' } } ]
      @ObjectModel.text.element: [ 'GravidadeTexto' ]
      @EndUserText.label: 'Avisar quando o caso for'
      AvisoGravidade,
      @UI.hidden: true
      GravidadeTexto,
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @UI.identification: [ { position: 30, label: 'Quem recebe (e-mails separados por ;)' } ]
      @UI.multiLineText: true
      @EndUserText.label: 'Quem recebe'
      Destinatarios,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40, label: 'Horas até avisar a coleta parada' } ]
      @EndUserText.label: 'Horas até avisar a coleta parada'
      VigiaHoras,
      @UI.lineItem: [ { position: 50, importance: #LOW } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Alterado por'
      AlteradoPor,
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Alterado em'
      AlteradoEm,
      @UI.hidden: true
      LocalAlteradoEm
}

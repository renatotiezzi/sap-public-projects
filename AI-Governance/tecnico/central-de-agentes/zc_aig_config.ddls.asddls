@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: configuracao'
@Metadata.allowExtensions: true
define root view entity ZC_AIG_CONFIG
  provider contract transactional_query
  as projection on ZR_AIG_CONFIG
{
  key Id,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_MODO_VH', element: 'Modo' } } ]
      @ObjectModel.text.element: [ 'ModoTexto' ]
      ModoBloqueio,
      ModoTexto,
      Simulacao,
      GuardaDias,
      AlteradoPor,
      AlteradoEm,
      LocalAlteradoEm
}

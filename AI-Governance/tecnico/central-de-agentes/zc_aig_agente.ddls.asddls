@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: agentes'
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.semanticKey: [ 'AgenteId' ]
define root view entity ZC_AIG_AGENTE
  provider contract transactional_query
  as projection on ZR_AIG_AGENTE
{
      @Search.defaultSearchElement: true
  key AgenteId,
      @Search.defaultSearchElement: true
      Nome,
      Dono,
      @Search.defaultSearchElement: true
      Usuario,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_AIG_PERFIL', element: 'PerfilId' } } ]
      PerfilId,
      EstadoTexto,
      Estado,
      EstadoCriticidade,
      ValidoAte,
      Motivo,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual Endereco : abap.char( 255 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual McpJson  : abap.char( 1000 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual PoliticaNome     : abap.char( 60 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual PoliticaFrases   : abap.char( 1300 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual LinkInvestigacao : abap.char( 200 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual LinkMonitor      : abap.char( 200 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual TextoInvestigacao : abap.char( 60 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_VIRTUAL'
      virtual TextoMonitor     : abap.char( 60 ),
      CriadoPor,
      CriadoEm,
      AlteradoPor,
      AlteradoEm,
      LocalAlteradoEm,
      _Periodos,
      _Dias,
      _Barradas
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: perfis'
@Metadata.allowExtensions: true
@Search.searchable: true
@ObjectModel.semanticKey: [ 'PerfilId' ]
define root view entity ZC_AIG_PERFIL
  provider contract transactional_query
  as projection on ZR_AIG_PERFIL
{
      @Search.defaultSearchElement: true
  key PerfilId,
      @Search.defaultSearchElement: true
      Nome,
      Descricao,
      Predefinido,
      LimiteDia,
      Sistemas,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_CPF_VH', element: 'Codigo' } } ]
      CpfCnpj,
      HoraDe,
      HoraAte,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_POL_VE'
      virtual Regras : abap.char( 1300 ),
      CriadoPor,
      CriadoEm,
      AlteradoPor,
      AlteradoEm,
      LocalAlteradoEm,
      _Permissoes : redirected to composition child ZC_AIG_PERMIS,
      _Agentes    : redirected to ZC_AIG_AGENTE
}

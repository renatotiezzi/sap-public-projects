@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: perfil libera'
@Metadata.allowExtensions: true
define view entity ZC_AIG_PERMIS
  as projection on ZR_AIG_PERMIS
{
  key PerfilId,
      @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_AIG_FERRAM', element: 'Ferramenta' } } ]
  key Ferramenta,
      Alvos,
      Mascarados,
      MaxLinhas,
      ChamadasHora,
      HoraDe,
      HoraAte,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_POL_VE'
      virtual Frase : abap.char( 600 ),
      LocalAlteradoEm,
      _Perfil : redirected to parent ZC_AIG_PERFIL
}

@EndUserText.label: 'Agentes do produto: trocar a IA e o modelo'
define abstract entity ZA_AIG_TROCAR_IA
{
  @EndUserText.label: 'IA'
  @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_IA_VH', element: 'Adaptador' } } ]
  Adaptador    : abap.char( 10 );
  @EndUserText.label: 'Modelo'
  @Consumption.valueHelpDefinition: [ { entity: { name: 'ZI_AIG_MODELO_VH', element: 'Modelo' } } ]
  Modelo       : abap.char( 60 );
  @EndUserText.label: 'Máximo de passos'
  MaxPassos    : abap.int4;
  @EndUserText.label: 'Teto de tokens por dia'
  MaxTokensDia : abap.int4;
}

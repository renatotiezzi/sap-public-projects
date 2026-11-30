@EndUserText.label: 'Guardrails: a chamada a simular'
define abstract entity ZA_AIG_SIMULAR
{
  @EndUserText.label: 'Ferramenta'
  @Consumption.valueHelpDefinition: [ { entity: { name: 'ZC_AIG_FERRAM', element: 'Ferramenta' } } ]
  Ferramenta : abap.char( 30 );
  @EndUserText.label: 'Tabela ou objeto'
  Alvo       : abap.char( 120 );
  @EndUserText.label: 'Campos pedidos (separados por vírgula)'
  Campos     : abap.char( 255 );
}

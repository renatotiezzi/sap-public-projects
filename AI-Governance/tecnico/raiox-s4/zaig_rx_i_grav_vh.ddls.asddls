@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Raio-X: a partir de qual gravidade avisar'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #VALUE_HELP
@Metadata.ignorePropagatedAnnotations: true
define view entity ZAIG_RX_I_GRAV_VH
  as select from t000
{
      @ObjectModel.text.element: [ 'Texto' ]
      @EndUserText.label: 'Gravidade'
  key cast( 'C' as abap.char( 1 ) )             as Gravidade,
      @Semantics.text: true
      @EndUserText.label: 'Avisar quando'
      cast( 'Só crítica' as abap.char( 20 ) )   as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'A' as abap.char( 1 ) )             as Gravidade,
      cast( 'Alta e crítica' as abap.char( 20 ) ) as Texto
}
where mandt = $session.client

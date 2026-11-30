@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Raio-X: modos do aviso por e-mail'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #VALUE_HELP
@Metadata.ignorePropagatedAnnotations: true
define view entity ZAIG_RX_I_MODO_VH
  as select from t000
{
      @ObjectModel.text.element: [ 'Texto' ]
      @EndUserText.label: 'Modo'
  key cast( 'D' as abap.char( 1 ) )                    as Modo,
      @Semantics.text: true
      @EndUserText.label: 'Aviso por e-mail'
      cast( 'Desligado' as abap.char( 20 ) )           as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'S' as abap.char( 1 ) )                    as Modo,
      cast( 'Simular (não envia)' as abap.char( 20 ) ) as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'E' as abap.char( 1 ) )                    as Modo,
      cast( 'Enviar' as abap.char( 20 ) )              as Texto
}
where mandt = $session.client

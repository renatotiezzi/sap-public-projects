@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central de Agentes: modos do bloqueio'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #VALUE_HELP
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_MODO_VH
  as select from t000
{
      @ObjectModel.text.element: [ 'Texto' ]
      @EndUserText.label: 'Modo'
  key cast( 'D' as abap.char( 1 ) )          as Modo,
      @Semantics.text: true
      @EndUserText.label: 'Modo do bloqueio'
      cast( 'Desligado' as abap.char( 20 ) ) as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'A' as abap.char( 1 ) )          as Modo,
      cast( 'Avisar' as abap.char( 20 ) )    as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'B' as abap.char( 1 ) )          as Modo,
      cast( 'Bloquear' as abap.char( 20 ) )  as Texto
}
where mandt = $session.client

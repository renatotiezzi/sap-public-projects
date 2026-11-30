@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: o que fazer com CPF e CNPJ'
@ObjectModel.resultSet.sizeCategory: #XS
@ObjectModel.dataCategory: #VALUE_HELP
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_CPF_VH
  as select from t000
{
      @ObjectModel.text.element: [ 'Texto' ]
      @EndUserText.label: 'CPF e CNPJ'
  key cast( ' ' as abap.char( 1 ) )                         as Codigo,
      @Semantics.text: true
      @EndUserText.label: 'O que fazer'
      cast( 'Não procurar' as abap.char( 40 ) )             as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'M' as abap.char( 1 ) )                         as Codigo,
      cast( 'Esconder na resposta' as abap.char( 40 ) )     as Texto
}
where mandt = $session.client
union select from t000
{
  key cast( 'B' as abap.char( 1 ) )                         as Codigo,
      cast( 'Barrar a chamada' as abap.char( 40 ) )         as Texto
}
where mandt = $session.client

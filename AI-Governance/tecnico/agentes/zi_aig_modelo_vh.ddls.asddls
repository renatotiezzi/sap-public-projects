@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Agentes do produto: os modelos sugeridos'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_AIG_MODELO_VH
  as select from t000
{
      @EndUserText.label: 'Modelo'
  key cast( 'claude-sonnet-5-5' as abap.char( 60 ) ) as Modelo,
      @EndUserText.label: 'IA'
      cast( 'ANTHROPIC' as abap.char( 10 ) ) as Adaptador,
      @EndUserText.label: 'Para quê'
      cast( 'Equilíbrio entre qualidade e custo (o padrão)' as abap.char( 60 ) ) as Texto
}
where mandt = $session.client
union all
  select from t000
{
  key cast( 'claude-opus-5-5' as abap.char( 60 ) ) as Modelo,
      cast( 'ANTHROPIC' as abap.char( 10 ) ) as Adaptador,
      cast( 'O mais capaz, para investigação difícil' as abap.char( 60 ) ) as Texto
}
where mandt = $session.client
union all
  select from t000
{
  key cast( 'claude-haiku-5-5' as abap.char( 60 ) ) as Modelo,
      cast( 'ANTHROPIC' as abap.char( 10 ) ) as Adaptador,
      cast( 'O mais rápido e barato, para triagem' as abap.char( 60 ) ) as Texto
}
where mandt = $session.client

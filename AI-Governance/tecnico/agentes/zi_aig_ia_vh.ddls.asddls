@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Agentes do produto: as IAs que o motor fala'
@Metadata.ignorePropagatedAnnotations: true
@ObjectModel.resultSet.sizeCategory: #XS
define view entity ZI_AIG_IA_VH
  as select from t000
{
      @EndUserText.label: 'IA'
  key cast( 'ANTHROPIC' as abap.char( 10 ) ) as Adaptador,
      @EndUserText.label: 'Nome'
      cast( 'Anthropic (Claude), conta da Anthropic' as abap.char( 60 ) ) as Texto
}
where mandt = $session.client
union all
  select from t000
{
  key cast( 'SAPHUB' as abap.char( 10 ) ) as Adaptador,
      cast( 'SAP Generative AI Hub (BTP), conta da SAP' as abap.char( 60 ) ) as Texto
}
where mandt = $session.client

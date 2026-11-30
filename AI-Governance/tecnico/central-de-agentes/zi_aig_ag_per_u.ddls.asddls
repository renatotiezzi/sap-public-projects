@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central: cada agente nos ultimos 7 e 30 dias'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_AG_PER_U
  as select from ZI_AIG_CONF_DIA
{
  key AgenteId,
  key cast( 1 as abap.int1 )               as Ordem,
      cast( 'Últimos 7 dias' as abap.char( 20 ) ) as Periodo,
      sum( Chamadas )                      as Chamadas,
      sum( Permitidas )                    as Permitidas,
      sum( Violacoes )                     as Violacoes,
      sum( Escondidos )                    as Escondidos,
      count( * )                           as DiasComUso,
      sum( case when Violacoes > 0 then 1 else 0 end ) as DiasFora
}
where Dia >= dats_add_days( $session.system_date, -6, 'INITIAL' )
group by AgenteId
union all
  select from ZI_AIG_CONF_DIA
{
  key AgenteId,
  key cast( 2 as abap.int1 )               as Ordem,
      cast( 'Últimos 30 dias' as abap.char( 20 ) ) as Periodo,
      sum( Chamadas )                      as Chamadas,
      sum( Permitidas )                    as Permitidas,
      sum( Violacoes )                     as Violacoes,
      sum( Escondidos )                    as Escondidos,
      count( * )                           as DiasComUso,
      sum( case when Violacoes > 0 then 1 else 0 end ) as DiasFora
}
where Dia >= dats_add_days( $session.system_date, -29, 'INITIAL' )
group by AgenteId

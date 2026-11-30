@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'AI Governance V2: KPI por hora, tipo e IA'
@Metadata.ignorePropagatedAnnotations: true
// P3/P4 (27/11/2026): a mesma conta por hora, para quando o periodo e um dia (e o dia de comparacao).
define view entity ZI_AIG_V2_KPI_HORA
  with parameters
    p_de  : abap.dats,
    p_ate : abap.dats
  as select from zaig_kpi_dia as k
    left outer to one join zaig_agente as a on a.agente_id = k.agente
{
  key k.dia                                                         as Dia,
  key k.hora                                                        as Hora,
  key k.tipo                                                        as Tipo,
  key k.agente                                                      as Agente,
      cast( case when a.nome is null then k.agente else a.nome end as abap.char( 60 ) ) as AgenteNome,
      cast( case when a.agente_id is null then '' else 'X' end as abap.char( 1 ) )    as Cadastrado,
      sum( k.qtd )                                                  as Qtd,
      max( k.atualizado )                                           as Atualizado
}
where
  k.dia between $parameters.p_de and $parameters.p_ate
group by
  k.dia,
  k.hora,
  k.tipo,
  k.agente,
  a.agente_id,
  a.nome

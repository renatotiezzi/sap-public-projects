@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: a regra mais quebrada (o topo)'
define view entity ZI_AIG_CONF_MAX
  as select from ZI_AIG_CONF_MOT
{
  key AgenteId,
  key Dia,
      max(Vezes)  as VezesMax,
      max(Ultima) as Ultima
}
group by AgenteId, Dia

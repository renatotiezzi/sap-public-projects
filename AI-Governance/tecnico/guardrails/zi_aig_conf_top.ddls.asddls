@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: a regra mais quebrada e a ultima'
define view entity ZI_AIG_CONF_TOP
  as select from ZI_AIG_CONF_MOT as m
    inner join   ZI_AIG_CONF_MAX as x on  m.AgenteId = x.AgenteId
                                      and m.Dia      = x.Dia
                                      and m.Vezes    = x.VezesMax
{
  key m.AgenteId,
  key m.Dia,
      min(m.Motivo)   as Motivo,
      max(x.VezesMax) as Vezes,
      max(x.Ultima)   as Ultima
}
group by m.AgenteId, m.Dia

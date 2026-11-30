@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: a ultima violacao do agente no dia'
define view entity ZI_AIG_CONF_ULT
  as select from zaig_chamada    as c
    inner join   ZI_AIG_CONF_MAX as x on  c.agente_id = x.AgenteId
                                      and c.dia       = x.Dia
                                      and c.carimbo   = x.Ultima
{
  key x.AgenteId,
  key x.Dia,
      min(c.motivo)     as Motivo,
      min(c.alvo)       as Alvo,
      min(c.ferramenta) as Ferramenta,
      min(c.texto)      as Texto
}
where c.resultado = 'B'
group by x.AgenteId, x.Dia

@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: as regras quebradas por agente e dia'
define view entity ZI_AIG_CONF_MOT
  as select from zaig_chamada
{
  key agente_id    as AgenteId,
  key dia          as Dia,
  key motivo       as Motivo,
      count(*)     as Vezes,
      max(carimbo) as Ultima
}
where agente_id <> '' and resultado = 'B' and motivo <> 'SEM_LICENCA'
group by agente_id, dia, motivo

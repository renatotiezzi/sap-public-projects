@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Visao geral: os agentes cadastrados'
@Metadata.ignorePropagatedAnnotations: true
// Os agentes de IA cadastrados na Central e se estao ativos hoje (estado A e dentro da validade).
define view entity ZC_AIG_KPI_AGENTE
  as select from zaig_agente
{
  key agente_id  as AgenteId,
      nome       as Nome,
      dono       as Dono,
      usuario    as Usuario,
      perfil_id  as PerfilId,
      estado     as Estado,
      valido_ate as ValidoAte,
      cast( case when estado = 'A' and ( valido_ate = '00000000' or valido_ate >= $session.system_date )
                 then 'X' else '' end as abap.char( 1 ) ) as Ativo
}

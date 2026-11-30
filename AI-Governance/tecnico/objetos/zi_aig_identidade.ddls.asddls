@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: a identidade'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_IDENTIDADE
  as select from zaig_agente
{
  key agente_id  as AgenteId,
      nome       as Nome,
      dono       as Dono,
      usuario    as Usuario,
      tipo       as Tipo,
      origem     as Origem,
      valido_ate as ValidoAte,
      cast( case
        when origem = 'D' and dono = '' then 'D'
        when valido_ate <> '00000000' and valido_ate < $session.system_date then 'V'
        when estado = 'S' then 'S'
        when dono = '' then 'D'
        else 'G' end as abap.char( 1 ) ) as Estado
}

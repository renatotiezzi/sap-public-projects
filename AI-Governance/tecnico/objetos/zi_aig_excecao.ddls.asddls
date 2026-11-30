@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: a excecao e o silencio'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZI_AIG_EXCECAO
  as select from zaig_rg_exc
{
  key regra_id      as RegraId,
  key agente_id     as AgenteId,
      cast( case tipo when 'S' then 'S' else 'E' end as abap.char( 1 ) ) as Tipo,
      motivo        as Motivo,
      dono          as Dono,
      compensatorio as Compensatorio,
      valido_ate    as ValidoAte,
      cast( case
        when valido_ate <> '00000000' and valido_ate < $session.system_date then 'X'
        when valido_ate <> '00000000' and dats_days_between( $session.system_date, valido_ate ) <= 7 then 'B'
        else 'V' end as abap.char( 1 ) ) as Estado
}

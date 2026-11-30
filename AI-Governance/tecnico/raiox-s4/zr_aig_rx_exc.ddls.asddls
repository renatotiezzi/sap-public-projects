@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Raio-X: excecoes (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_RX_EXC
  as select from zaig_rx_exc
{
  key exc_id            as ExcId,
      regra             as Regra,
      usuario           as Usuario,
      motivo            as Motivo,
      valido_ate        as ValidoAte,
      cast( case when valido_ate >= $session.system_date then 'Vale' else 'Vencida' end as abap.char( 8 ) ) as Situacao,
      cast( case when valido_ate >= $session.system_date then 3 else 0 end as abap.int1 ) as Criticidade,
      @Semantics.user.createdBy: true
      criado_por        as CriadoPor,
      @Semantics.systemDateTime.createdAt: true
      criado_em         as CriadoEm,
      @Semantics.user.localInstanceLastChangedBy: true
      alterado_por      as AlteradoPor,
      @Semantics.systemDateTime.lastChangedAt: true
      alterado_em       as AlteradoEm,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_alterado_em as LocalAlteradoEm
}

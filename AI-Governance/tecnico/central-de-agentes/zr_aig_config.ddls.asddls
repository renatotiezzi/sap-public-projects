@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central de Agentes: configuracao (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_CONFIG
  as select from zaig_config
{
  key id                as Id,
      modo_bloqueio     as ModoBloqueio,
      cast( case modo_bloqueio
        when 'A' then 'Avisar'
        when 'B' then 'Bloquear'
        else 'Desligado'
      end as abap.char( 20 ) ) as ModoTexto,
      simulacao         as Simulacao,
      guarda_dias       as GuardaDias,
      @Semantics.user.localInstanceLastChangedBy: true
      alterado_por      as AlteradoPor,
      @Semantics.systemDateTime.lastChangedAt: true
      alterado_em       as AlteradoEm,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_alterado_em as LocalAlteradoEm
}

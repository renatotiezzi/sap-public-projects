@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central de Agentes: agentes (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_AGENTE
  as select from zaig_agente
  association [0..*] to ZC_AIG_AG_PERIODO   as _Periodos  on _Periodos.AgenteId  = $projection.AgenteId
  association [0..*] to ZC_AIG_CONFORMIDADE as _Dias      on _Dias.AgenteId      = $projection.AgenteId
  association [0..*] to ZC_AIG_CHAMADA      as _Barradas  on _Barradas.AgenteId  = $projection.AgenteId
                                                          and _Barradas.ResultadoCodigo = 'B'
{
  key agente_id         as AgenteId,
      nome              as Nome,
      dono              as Dono,
      usuario           as Usuario,
      perfil_id         as PerfilId,
      estado            as Estado,
      cast( case estado
        when 'A' then 'Ativo'
        when 'S' then 'Suspenso'
        else ''
      end as abap.char( 20 ) ) as EstadoTexto,
      cast( case estado
        when 'A' then 3
        when 'S' then 1
        else 0
      end as abap.int1 )     as EstadoCriticidade,
      valido_ate        as ValidoAte,
      motivo            as Motivo,
      @Semantics.user.createdBy: true
      criado_por        as CriadoPor,
      @Semantics.systemDateTime.createdAt: true
      criado_em         as CriadoEm,
      @Semantics.user.localInstanceLastChangedBy: true
      alterado_por      as AlteradoPor,
      @Semantics.systemDateTime.lastChangedAt: true
      alterado_em       as AlteradoEm,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_alterado_em as LocalAlteradoEm,
      _Periodos,
      _Dias,
      _Barradas
}

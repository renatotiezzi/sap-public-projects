@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central de Agentes: perfis (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_PERFIL
  as select from zaig_perfil
  composition [0..*] of ZR_AIG_PERMIS as _Permissoes
  association [0..*] to ZR_AIG_AGENTE as _Agentes on _Agentes.PerfilId = $projection.PerfilId
{
  key perfil_id         as PerfilId,
      nome              as Nome,
      descricao         as Descricao,
      predefinido       as Predefinido,
      limite_dia        as LimiteDia,
      sistemas          as Sistemas,
      cpf_cnpj          as CpfCnpj,
      hora_de           as HoraDe,
      hora_ate          as HoraAte,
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
      _Permissoes,
      _Agentes
}

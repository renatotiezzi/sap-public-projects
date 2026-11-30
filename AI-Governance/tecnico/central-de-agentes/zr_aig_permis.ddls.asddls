@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Central de Agentes: perfil libera (base)'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZR_AIG_PERMIS
  as select from zaig_permis
  association to parent ZR_AIG_PERFIL as _Perfil on $projection.PerfilId = _Perfil.PerfilId
{
  key perfil_id         as PerfilId,
  key ferramenta        as Ferramenta,
      alvos             as Alvos,
      mascarados        as Mascarados,
      max_linhas        as MaxLinhas,
      chamadas_hora     as ChamadasHora,
      hora_de           as HoraDe,
      hora_ate          as HoraAte,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      local_alterado_em as LocalAlteradoEm,
      _Perfil
}

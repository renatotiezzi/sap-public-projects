@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Raio-X: casos (soma por usuario e dia)'
// Um caso = um usuario num dia. Junta os achados em aberto (os aceitos por excecao ficam de fora).
define view entity ZAIG_RX_I_CASO
  as select from ZI_AIG_RX_ACHADOS
{
  key Dia,
  key Usuario,
      TipoUsuario,
      max( GravidadeNum )     as GravidadeNum,
      count( distinct Regra ) as Regras,
      count(*)                as Linhas,
      sum( Quantidade )       as Vezes,
      min( Primeiro )         as Primeiro,
      max( Ultimo )           as Ultimo
}
where Situacao = 'Aberto'
group by Dia, Usuario, TipoUsuario


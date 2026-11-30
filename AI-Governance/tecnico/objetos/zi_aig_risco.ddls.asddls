@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: o risco'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_AIG_RISCO
  as select from zaig_riscos
{
  key risco_id      as RiscoId,
      titulo        as Titulo,
      dono          as Dono,
      probabilidade as Probabilidade,
      impacto       as Impacto,
      alvo          as Alvo
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Investigacao: as evidencias'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZC_AIG_INV_EVID
  as select from zaig_inv_evid
{
  key id          as Id,
      trabalho_id as TrabalhoId,
      sujeito     as Sujeito,
      seq         as Seq,
      tipo        as Tipo,
      chave       as Chave,
      descricao   as Descricao,
      origem      as Origem,
      vezes       as Vezes,
      sensivel    as Sensivel
}

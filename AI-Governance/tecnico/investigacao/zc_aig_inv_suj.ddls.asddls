@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Investigacao: os investigados'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZC_AIG_INV_SUJ
  as select from zaig_inv_trab
{
  key sujeito_tipo     as SujeitoTipo,
  key sujeito          as Sujeito,
      max( usuario )   as Usuario,
      max( agente_id ) as AgenteId,
      min( de )        as De,
      max( ate )       as Ate,
      max( risco_num ) as RiscoNum,
      count(*)         as Temas,
      sum( objetos )   as Objetos,
      sum( ordens )    as Ordens,
      sum( tabelas )   as Tabelas,
      sum( chamadas )  as Chamadas,
      max( criado )    as Criado
}
group by sujeito_tipo, sujeito

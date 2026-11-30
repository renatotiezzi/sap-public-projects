@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: a evidencia'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_AIG_EVID
  as select from zaig_evid
{
  key evid_id       as EvidId,
      tipo          as Tipo,
      origem        as Origem,
      origem_ref    as OrigemRef,
      controle_id   as ControleId,
      periodo       as Periodo,
      titulo        as Titulo,
      conteudo      as Conteudo,
      estado        as Estado,
      coletado_por  as ColetadoPor,
      coletado_em   as ColetadoEm,
      validado_por  as ValidadoPor,
      validado_em   as ValidadoEm,
      congelado_ate as CongeladoAte
}

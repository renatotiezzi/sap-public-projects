@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: a pendencia'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_AIG_PEND
  as select from zaig_pend
{
  key pend_id       as PendId,
      numero        as Numero,
      origem        as Origem,
      origem_ref    as OrigemRef,
      titulo        as Titulo,
      dono          as Dono,
      prazo         as Prazo,
      passo         as Passo,
      estado        as Estado,
      corrigido_por as CorrigidoPor,
      corrigido_em  as CorrigidoEm,
      prova         as Prova,
      fechado_por   as FechadoPor,
      fechado_em    as FechadoEm,
      motivo        as Motivo,
      evid_id       as EvidId,
      criado_por    as CriadoPor,
      criado_em     as CriadoEm
}

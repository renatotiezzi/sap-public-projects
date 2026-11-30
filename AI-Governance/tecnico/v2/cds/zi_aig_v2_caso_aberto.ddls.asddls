@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'AI Governance V2: os casos abertos'
@Metadata.ignorePropagatedAnnotations: true
// P4 (27/11/2026): "casos abertos" num lugar so (resposta 7: o caso e so o ZAIG_CASO; aberto = estado N ou A).
// As telas V2 contam daqui.
define view entity ZI_AIG_V2_CASO_ABERTO
  as select from zaig_caso
{
  key caso_id    as CasoId,
      numero     as Numero,
      agente_id  as AgenteId,
      humano     as Humano,
      estado     as Estado,
      gravidade  as Gravidade,
      pontos     as Pontos,
      limiar     as Limiar,
      motivo     as Motivo,
      aberto_em  as AbertoEm
}
where
     estado = 'N'
  or estado = 'A'

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: o caso'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_AIG_CASO
  as select from zaig_caso
{
  key caso_id       as CasoId,
      numero        as Numero,
      agente_id     as AgenteId,
      humano        as Humano,
      aberto_em     as AbertoEm,
      janela_ini    as JanelaIni,
      janela_fim    as JanelaFim,
      pontos        as Pontos,
      limiar        as Limiar,
      gravidade     as Gravidade,
      motivo        as Motivo,
      estado        as Estado,
      classificacao as Classificacao,
      analista      as Analista,
      analise_em    as AnaliseEm,
      fechado_por   as FechadoPor,
      fechado_em    as FechadoEm,
      nota          as Nota,
      pend_id       as PendId
}

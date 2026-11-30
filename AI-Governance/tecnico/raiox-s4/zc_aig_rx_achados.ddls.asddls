@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Monitor MCP: achados (app)'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: ['Regra', 'Usuario', 'Ip']
define root view entity ZC_AIG_RX_ACHADOS
  provider contract transactional_query
  as projection on ZI_AIG_RX_ACHADOS
{
  key Dia,
  key Hora,
  key Regra,
  key Usuario,
  key Ip,
      TipoUsuario,
      Situacao,
      Nome,
      Gravidade,
      Criticidade,
      GravidadeNum,
      Quantidade,
      Achados,
      Primeiro,
      Ultimo,
      Terminal,
      Eventos,
      Detalhe,
      ColetadoEm
}

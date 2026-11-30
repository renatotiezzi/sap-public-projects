@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'RIEVO Raio-X: achados (app)'
@Metadata.allowExtensions: true
@ObjectModel.semanticKey: ['Regra', 'Usuario', 'Ip']
define root view entity ZC_RIEVO_RAIOX_ACHADOS
  provider contract transactional_query
  as projection on ZI_RIEVO_RAIOX_ACHADOS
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

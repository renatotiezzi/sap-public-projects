@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: o controle'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZI_AIG_CONTROLE
  as select from zaig_controle
{
  key controle_id     as ControleId,
      titulo          as Titulo,
      descricao       as Descricao,
      dono            as Dono,
      frequencia_dias as FrequenciaDias
}

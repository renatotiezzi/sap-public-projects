@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: o controle com a saude'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_AIG_CONTROLE
  provider contract transactional_query
  as projection on ZI_AIG_CONTROLE
{
  key ControleId,
      Titulo,
      Descricao,
      Dono,
      FrequenciaDias,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_OBJ_CALC'
      virtual Saude      : abap.char( 1 ),
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_OBJ_CALC'
      virtual SaudeTexto : abap.char( 255 )
}

@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Os oito objetos: o risco com o residual'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZC_AIG_RISCO
  provider contract transactional_query
  as projection on ZI_AIG_RISCO
{
  key RiscoId,
      Titulo,
      Dono,
      Probabilidade,
      Impacto,
      Alvo,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_OBJ_CALC'
      virtual Inerente      : abap.int4,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_OBJ_CALC'
      virtual Residual      : abap.int4,
      @ObjectModel.virtualElementCalculatedBy: 'ABAP:ZCL_AIG_OBJ_CALC'
      virtual ResidualTexto : abap.char( 255 )
}

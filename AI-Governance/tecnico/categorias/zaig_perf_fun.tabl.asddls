@EndUserText.label : 'Funcoes de IA: as funcoes de cada acesso'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_perf_fun {

  key client    : abap.clnt not null;
  key perfil_id : abap.char(20) not null;
  key funcao_id : abap.char(30) not null;
  alterado_por  : abap.char(12);
  alterado_em   : timestampl;

}
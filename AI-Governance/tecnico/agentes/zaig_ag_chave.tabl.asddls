@EndUserText.label : 'Agentes do produto: a conta de IA do cliente'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #NOT_ALLOWED
define table zaig_ag_chave {

  key client    : abap.clnt not null;
  key adaptador : abap.char(10) not null;
  endereco      : abap.char(255);
  token_url     : abap.char(255);
  cliente_id    : abap.char(255);
  segredo       : abap.char(512);
  grupo         : abap.char(60);
  alterado_por  : abap.char(12);
  alterado_em   : timestampl;

}

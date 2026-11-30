@EndUserText.label : 'Funcoes de IA: o que a IA faz'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #E
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_funcao {

  key client    : abap.clnt not null;
  key funcao_id : abap.char(30) not null;
  titulo        : abap.char(80);
  descricao     : abap.char(255);
  tipo          : abap.char(1);
  categorias    : abap.char(255);
  ferramentas   : abap.char(255);
  teto          : abap.int4;
  sistemas      : abap.char(30);
  ordem         : abap.int4;
  icone         : abap.char(40);
  fabrica       : abap_boolean;
  criado_por    : abap.char(12);
  criado_em     : timestampl;

}
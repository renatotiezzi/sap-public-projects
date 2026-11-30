@EndUserText.label : 'Categorias de dado: as categorias'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #E
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_categ {

  key client       : abap.clnt not null;
  key categoria_id : abap.char(20) not null;
  titulo           : abap.char(60);
  frase            : abap.char(60);
  descricao        : abap.char(255);
  icone            : abap.char(40);
  ordem            : abap.int4;
  sensivel         : abap_boolean;

}
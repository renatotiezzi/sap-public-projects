@EndUserText.label : 'Regras de governanca: os parametros'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_par {

  key client   : abap.clnt not null;
  key regra_id : abap.char(6) not null;
  key param    : abap.char(20) not null;
  ordem        : abap.int4;
  titulo       : abap.char(80);
  tipo         : abap.char(1);
  recomendado  : abap.char(1000);
  ajuda        : abap.char(255);

}
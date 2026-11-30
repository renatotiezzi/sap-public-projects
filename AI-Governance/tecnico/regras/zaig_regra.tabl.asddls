@EndUserText.label : 'Regras de governanca: o catalogo'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_regra {

  key client     : abap.clnt not null;
  key regra_id   : abap.char(6) not null;
  grupo          : abap.char(20);
  ordem          : abap.int4;
  titulo         : abap.char(120);
  porque         : abap.char(255);
  referencia     : abap.char(80);
  efeito_padrao  : abap.char(1);
  efeitos        : abap.char(4);
  ligada_fabrica : abap_boolean;
  disponivel     : abap_boolean;
  como           : abap.char(255);
  funcao         : abap.char(30);
  vigia          : abap.char(1);
  gravidade      : abap.char(8);

}
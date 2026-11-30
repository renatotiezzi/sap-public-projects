@EndUserText.label : 'Central de Agentes: a ferramenta do catalogo'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ferram {

  key client     : abap.clnt not null;
  key ferramenta : abap.char(30) not null;
  titulo         : abap.char(60);
  descricao      : abap.char(255);
  tipo           : abap.char(1);
  risco          : abap.char(1);
  implementacao  : abap.char(20);
  ativa          : abap_boolean;

}
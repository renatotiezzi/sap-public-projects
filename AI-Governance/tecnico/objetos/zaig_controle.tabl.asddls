@EndUserText.label : 'Os oito objetos: o controle'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_controle {

  key client      : abap.clnt not null;
  key controle_id : abap.char(10) not null;
  titulo          : abap.char(120);
  descricao       : abap.char(255);
  dono            : abap.char(60);
  frequencia_dias : abap.int4;
  criado_por      : abap.char(12);
  criado_em       : timestampl;
  alterado_por    : abap.char(12);
  alterado_em     : timestampl;

}
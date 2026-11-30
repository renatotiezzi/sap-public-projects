@EndUserText.label : 'Os oito objetos: o risco'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_riscos {

  key client    : abap.clnt not null;
  key risco_id  : abap.char(10) not null;
  titulo        : abap.char(120);
  descricao     : abap.char(255);
  dono          : abap.char(60);
  probabilidade : abap.int1;
  impacto       : abap.int1;
  alvo          : abap.int1;
  criado_por    : abap.char(12);
  criado_em     : timestampl;

}
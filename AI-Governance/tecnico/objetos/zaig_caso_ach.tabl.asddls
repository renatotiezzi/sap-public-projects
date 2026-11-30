@EndUserText.label : 'Os oito objetos: os achados do caso'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_caso_ach {

  key client  : abap.clnt not null;
  key caso_id : sysuuid_x16 not null;
  key origem  : abap.char(1) not null;
  key ref     : abap.char(80) not null;
  regra_id    : abap.char(6);
  momento     : timestampl;
  pontos      : abap.int4;
  efeito      : abap.char(1);

}

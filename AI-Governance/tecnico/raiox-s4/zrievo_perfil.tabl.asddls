@EndUserText.label : 'RIEVO Raio-X: perfil por hora de cada usuario'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zrievo_perfil {
  key client   : abap.clnt not null;
  key dia      : abap.dats not null;
  key hora     : abap.tims not null;
  key usuario  : abap.char(40) not null;
  key tipo     : abap.char(1) not null;
  key item     : abap.char(80) not null;
  qtd          : abap.int4;
  ip           : abap.char(45);
}

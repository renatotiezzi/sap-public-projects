@EndUserText.label : 'Os oito objetos: as normas que o controle atende'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ctrl_norma {

  key client      : abap.clnt not null;
  key controle_id : abap.char(10) not null;
  key norma       : abap.char(20) not null;
  key artigo      : abap.char(30) not null;
  forca           : abap.char(1);
  texto           : abap.char(255);

}
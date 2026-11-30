@EndUserText.label : 'Os oito objetos: os controles que reduzem o risco'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_risco_ctrl {

  key client      : abap.clnt not null;
  key risco_id    : abap.char(10) not null;
  key controle_id : abap.char(10) not null;
  reducao         : abap.int1;

}
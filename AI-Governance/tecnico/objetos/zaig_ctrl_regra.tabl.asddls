@EndUserText.label : 'Os oito objetos: as regras que mantem o controle'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #S
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ctrl_regra {

  key client      : abap.clnt not null;
  key controle_id : abap.char(10) not null;
  key regra_id    : abap.char(6) not null;
  origem          : abap.char(1);
  ativa           : abap_boolean;
  alterado_por    : abap.char(12);
  alterado_em     : timestampl;

}
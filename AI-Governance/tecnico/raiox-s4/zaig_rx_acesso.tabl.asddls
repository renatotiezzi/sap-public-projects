@EndUserText.label : 'Raio-X: quem abriu o dossie de quem'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rx_acesso {

  key client    : abap.clnt not null;
  key acesso_id : sysuuid_x16 not null;
  quem          : abap.char(12);
  quando        : timestampl;
  usuario_visto : abap.char(40);
  dia           : abap.dats;
  hora_de       : abap.tims;
  hora_ate      : abap.tims;
  linhas        : abap.int4;

}
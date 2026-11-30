@EndUserText.label : 'Regras de governanca: as excecoes por IA'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_exc {

  key client : abap.clnt not null;
  key regra_id  : abap.char(6) not null;
  key agente_id : abap.char(20) not null;
  motivo        : abap.char(255);
  valido_ate    : abap.dats;
  criado_por    : abap.char(12);
  criado_em     : timestampl;
  tipo          : abap.char(1);
  dono          : abap.char(60);
  compensatorio : abap.char(10);

}
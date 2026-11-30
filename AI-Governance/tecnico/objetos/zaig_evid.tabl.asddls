@EndUserText.label : 'Os oito objetos: a evidencia (so inclusao)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #NOT_ALLOWED
define table zaig_evid {

  key client    : abap.clnt not null;
  key evid_id   : sysuuid_x16 not null;
  tipo          : abap.char(10);
  origem        : abap.char(1);
  origem_ref    : abap.char(40);
  controle_id   : abap.char(10);
  periodo       : abap.numc(6);
  titulo        : abap.char(120);
  conteudo      : abap.char(1000);
  estado        : abap.char(1);
  coletado_por  : abap.char(12);
  coletado_em   : timestampl;
  validado_por  : abap.char(12);
  validado_em   : timestampl;
  congelado_ate : abap.dats;

}

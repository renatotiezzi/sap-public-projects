@EndUserText.label : 'Os oito objetos: a pendencia'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_pend {

  key client    : abap.clnt not null;
  key pend_id   : sysuuid_x16 not null;
  numero        : abap.char(12);
  origem        : abap.char(1);
  origem_ref    : abap.char(40);
  titulo        : abap.char(120);
  dono          : abap.char(12);
  prazo         : abap.dats;
  passo         : abap.char(255);
  estado        : abap.char(1);
  corrigido_por : abap.char(12);
  corrigido_em  : timestampl;
  prova         : abap.char(255);
  fechado_por   : abap.char(12);
  fechado_em    : timestampl;
  motivo        : abap.char(255);
  evid_id       : sysuuid_x16;
  criado_por    : abap.char(12);
  criado_em     : timestampl;

}

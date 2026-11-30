@EndUserText.label : 'Regras de governanca: as criadas pela empresa'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #C
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_emp {

  key client    : abap.clnt not null;
  key regra_id  : abap.char(6) not null;
  titulo        : abap.char(120);
  porque        : abap.char(255);
  cond_ferram   : abap.char(120);
  cond_alvo     : abap.char(255);
  cond_sistema  : abap.char(30);
  cond_hora_de  : abap.tims;
  cond_hora_ate : abap.tims;
  cond_volume   : abap.int4;
  funcao1       : abap.char(30);
  funcao2       : abap.char(30);
  cond_agente   : abap.char(20);
  criado_por    : abap.char(12);
  criado_em     : timestampl;

}
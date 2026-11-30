@EndUserText.label : 'Investigacao: o trabalho identificado'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_inv_trab {

  key client    : abap.clnt not null;
  key id        : sysuuid_x16 not null;
  sujeito_tipo  : abap.char(10);
  sujeito       : abap.char(20);
  usuario       : abap.char(12);
  agente_id     : abap.char(20);
  de            : abap.dats;
  ate           : abap.dats;
  seq           : abap.int4;
  tipo_tema     : abap.char(12);
  tema          : abap.char(120);
  chave         : abap.char(60);
  confianca     : abap.int4;
  risco         : abap.char(10);
  risco_num     : abap.int4;
  resumo        : abap.char(1000);
  porque_risco  : abap.char(255);
  ticket        : abap.char(40);
  ticket_achado : abap.char(40);
  objetos       : abap.int4;
  ordens        : abap.int4;
  tabelas       : abap.int4;
  chamadas      : abap.int4;
  origem        : abap.char(10);
  exec_id       : sysuuid_x16;
  criado        : timestampl;

}

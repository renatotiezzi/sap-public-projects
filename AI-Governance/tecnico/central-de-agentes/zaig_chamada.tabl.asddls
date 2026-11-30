@EndUserText.label : 'Central de Agentes: o registro de cada chamada'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_chamada {

  key client : abap.clnt not null;
  key id     : sysuuid_x16 not null;
  carimbo    : timestampl;
  dia        : abap.dats;
  hora       : abap.tims;
  agente_id  : abap.char(20);
  usuario    : abap.char(12);
  metodo     : abap.char(30);
  ferramenta : abap.char(30);
  alvo       : abap.char(120);
  resultado  : abap.char(1);
  motivo     : abap.char(30);
  texto      : abap.char(255);
  linhas     : abap.int4;
  duracao_ms : abap.int4;
  ip         : abap.char(45);
  regra      : abap.char(6);
  categoria  : abap.char(20);
  humano     : abap.char(60);

}
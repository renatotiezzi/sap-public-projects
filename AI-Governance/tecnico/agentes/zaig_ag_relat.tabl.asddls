@EndUserText.label : 'Agentes do produto: o relatorio de cada execucao'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ag_relat {

  key client   : abap.clnt not null;
  key id       : sysuuid_x16 not null;
  exec_id      : sysuuid_x16;
  agente_id    : abap.char(20);
  objeto_tipo  : abap.char(20);
  objeto_id    : abap.char(120);
  dia          : abap.dats;
  criado       : timestampl;
  veredito     : abap.char(20);
  avaliacao_ia : abap.char(20);
  gravidade    : abap.char(10);
  titulo       : abap.char(255);
  texto        : abap.string(0);
  fatos        : abap.string(0);
  recomendacao : abap.string(0);
  avaliacao    : abap.char(1);
  avaliado_por : abap.char(12);
  avaliado_em  : timestampl;

}

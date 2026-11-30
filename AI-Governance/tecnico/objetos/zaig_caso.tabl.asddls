@EndUserText.label : 'Os oito objetos: o caso'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_caso {

  key client    : abap.clnt not null;
  key caso_id   : sysuuid_x16 not null;
  numero        : abap.char(12);
  agente_id     : abap.char(20);
  humano        : abap.char(60);
  aberto_em     : timestampl;
  janela_ini    : timestampl;
  janela_fim    : timestampl;
  pontos        : abap.int4;
  limiar        : abap.int4;
  gravidade     : abap.char(8);
  motivo        : abap.char(255);
  estado        : abap.char(1);
  classificacao : abap.char(1);
  analista      : abap.char(12);
  analise_em    : timestampl;
  fechado_por   : abap.char(12);
  fechado_em    : timestampl;
  nota          : abap.char(255);
  pend_id       : sysuuid_x16;

}

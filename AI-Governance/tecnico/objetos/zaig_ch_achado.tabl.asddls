@EndUserText.label : 'Os oito objetos: o que cada regra achou na chamada'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_ch_achado {

  key client     : abap.clnt not null;
  key chamada_id : sysuuid_x16 not null;
  key regra_id   : abap.char(6) not null;
  agente_id      : abap.char(20);
  dia            : abap.dats;
  carimbo        : timestampl;
  versao         : abap.int4;
  efeito         : abap.char(1);
  qtd            : abap.int4;
  pontos         : abap.int4;
  silenciado     : abap_boolean;
  texto          : abap.char(255);

}

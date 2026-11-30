@EndUserText.label : 'Central de Agentes: quem saiu do caminho'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_fora {

  key client    : abap.clnt not null;
  key agente_id : abap.char(20) not null;
  key dia       : abap.dats not null;
  key hora      : abap.tims not null;
  key regra     : abap.char(3) not null;
  key ip        : abap.char(45) not null;
  usuario       : abap.char(12);
  tipo_usuario  : abap.char(1);
  nome_regra    : abap.char(60);
  gravidade     : abap.char(8);
  qtd           : abap.int4;
  detalhe       : abap.char(255);
  modo          : abap.char(1);
  simulacao     : abap_boolean;
  acao          : abap.char(200);
  executado     : abap_boolean;
  visto_em      : timestampl;

}
@EndUserText.label : 'Regras de governanca: os riscos (alerta que nao barrou)'
@AbapCatalog.enhancement.category : #NOT_EXTENSIBLE
@AbapCatalog.tableCategory : #TRANSPARENT
@AbapCatalog.deliveryClass : #A
@AbapCatalog.dataMaintenance : #RESTRICTED
define table zaig_rg_risco {

  key client    : abap.clnt not null;
  key dia       : abap.dats not null;
  key agente_id : abap.char(20) not null;
  key regra_id  : abap.char(6) not null;
  vezes         : abap.int4;
  primeira      : timestampl;
  ultima        : timestampl;
  chamada_id    : sysuuid_x16;
  ferramenta    : abap.char(30);
  alvo          : abap.char(120);
  texto         : abap.char(255);
  versao        : abap.int4;
  efeito        : abap.char(1);
  qtd           : abap.int4;
  objetos       : abap.char(255);

}
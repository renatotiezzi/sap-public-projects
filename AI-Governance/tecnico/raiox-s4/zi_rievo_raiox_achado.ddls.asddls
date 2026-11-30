@EndUserText.label: 'RIEVO Raio-X: achados'
@ObjectModel.query.implementedBy: 'ABAP:ZCL_RIEVO_RAIOX_QUERY'
@UI.headerInfo: { typeName: 'Achado', typeNamePlural: 'Achados do Raio-X',
                  title: { type: #STANDARD, value: 'Nome' }, description: { type: #STANDARD, value: 'Usuario' } }
define root custom entity ZI_RIEVO_RAIOX_ACHADO
{
      @UI.facet: [ { id: 'Achado', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O achado', position: 10 },
                   { id: 'Lupa', purpose: #STANDARD, type: #FIELDGROUP_REFERENCE, targetQualifier: 'Lupa', label: 'A lupa: o pedido ao Basis', position: 20 },
                   { id: 'Dossie', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Dossie', label: 'Dossiê: tudo o que o S/4 registrou do usuário na janela', position: 30 } ]
      @UI.selectionField: [{ position: 10 }]
      @EndUserText.label: 'Dia'
      @UI.identification: [{ position: 80, label: 'Dia' }]
  key Dia         : abap.dats;
      @UI.selectionField: [{ position: 20 }]
      @EndUserText.label: 'Hora de'
      @UI.identification: [{ position: 90, label: 'Hora de' }]
  key HoraDe      : abap.tims;
      @UI.selectionField: [{ position: 30 }]
      @EndUserText.label: 'Hora até'
      @UI.identification: [{ position: 100, label: 'Hora até' }]
  key HoraAte     : abap.tims;
      @UI.lineItem: [{ position: 10, label: 'Regra' }]
      @UI.identification: [{ position: 10, label: 'Regra' }]
      @UI.selectionField: [{ position: 50 }]
      @EndUserText.label: 'Regra'
  key Regra       : abap.char(3);
      @UI.lineItem: [{ position: 40, label: 'Usuário' }]
      @UI.identification: [{ position: 30, label: 'Usuário' }]
      @UI.selectionField: [{ position: 40 }]
      @EndUserText.label: 'Usuário'
  key Usuario     : abap.char(40);
      @UI.lineItem: [{ position: 50, label: 'IP' }]
      @UI.identification: [{ position: 40, label: 'IP' }]
      @EndUserText.label: 'IP'
  key Ip          : abap.char(45);
      @UI.lineItem: [{ position: 20, label: 'O que pegou' }]
      @UI.identification: [{ position: 20, label: 'O que pegou' }]
      @EndUserText.label: 'O que pegou'
      Nome        : abap.char(60);
      @UI.lineItem: [{ position: 30, label: 'Gravidade', criticality: 'Criticidade' }]
      @UI.identification: [{ position: 25, label: 'Gravidade', criticality: 'Criticidade' }]
      @UI.selectionField: [{ position: 60 }]
      @EndUserText.label: 'Gravidade'
      Gravidade   : abap.char(8);
      @UI.hidden: true
      Criticidade : abap.int1;
      @UI.lineItem: [{ position: 60, label: 'Vezes' }]
      @UI.identification: [{ position: 50, label: 'Vezes' }]
      @EndUserText.label: 'Vezes'
      Quantidade  : abap.int4;
      @UI.lineItem: [{ position: 70, label: 'Primeiro' }]
      @UI.identification: [{ position: 60, label: 'Primeiro' }]
      @EndUserText.label: 'Primeiro'
      Primeiro    : abap.char(19);
      @UI.lineItem: [{ position: 80, label: 'Último' }]
      @UI.identification: [{ position: 70, label: 'Último' }]
      @EndUserText.label: 'Último'
      Ultimo      : abap.char(19);
      @UI.lineItem: [{ position: 90, label: 'Detalhe' }]
      @UI.identification: [{ position: 75, label: 'Detalhe' }]
      @EndUserText.label: 'Detalhe'
      Detalhe     : abap.char(255);
      @UI.identification: [{ position: 76, label: 'Terminal' }]
      @EndUserText.label: 'Terminal'
      Terminal    : abap.char(40);
      @UI.identification: [{ position: 77, label: 'Eventos' }]
      @EndUserText.label: 'Eventos'
      Eventos     : abap.char(60);
      @UI.fieldGroup: [{ qualifier: 'Lupa', position: 10, label: 'Pedido do filtro do SAL (7 dias, só este usuário)' }]
      @EndUserText.label: 'Pedido da lupa'
      PedidoLupa  : abap.char(255);
      _Dossie     : association [0..*] to ZI_RIEVO_RAIOX_DOSSIE on  _Dossie.Usuario = $projection.Usuario
                                                                 and _Dossie.Dia     = $projection.Dia
                                                                 and _Dossie.HoraDe  = $projection.HoraDe
                                                                 and _Dossie.HoraAte = $projection.HoraAte;
}

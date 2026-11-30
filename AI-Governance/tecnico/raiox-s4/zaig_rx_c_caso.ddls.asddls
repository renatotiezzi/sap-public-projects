@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Monitor MCP: casos (app)'
@Metadata.allowExtensions: true
@UI.headerInfo: { typeName: 'Caso', typeNamePlural: 'Casos',
                  title: { type: #STANDARD, value: 'Usuario' },
                  description: { type: #STANDARD, value: 'TipoUsuario' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Casos' } ]
@UI.presentationVariant: [ { sortOrder: [ { by: 'Dia', direction: #DESC }, { by: 'Risco', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM } ] } ]
// Um caso = um usuario num dia, com o pior achado e quantas regras diferentes ele acendeu.
// O risco ordena a lista: a gravidade pesa mais, depois o numero de regras.
define view entity ZAIG_RX_C_CASO
  as select from ZAIG_RX_I_CASO
  association [0..*] to ZC_AIG_RX_ACHADOS as _Achados on  _Achados.Dia     = $projection.Dia
                                                           and _Achados.Usuario = $projection.Usuario
  association [0..*] to ZI_AIG_RX_DOSSIE  as _Dossie  on  _Dossie.Dia     = $projection.Dia
                                                           and _Dossie.Usuario = $projection.Usuario
  association [0..*] to ZI_AIG_ATIVIDADE       as _Atividades on  _Atividades.Dia     = $projection.Dia
                                                               and _Atividades.Usuario = $projection.Usuario
{
      @UI.facet: [ { id: 'Caso', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O caso', position: 10 },
                   { id: 'Atividades', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Atividades',
                     label: 'O que fez no dia (as atividades)', position: 15 },
                   { id: 'Achados', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Achados',
                     label: 'Os achados do dia', position: 20 },
                   { id: 'Dossie', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Dossie',
                     label: 'O dossiê do usuário no dia', position: 30 } ]
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Dia'
  key Dia,
      @UI.selectionField: [ { position: 20 } ]
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Usuário'
  key Usuario,
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Tipo do usuário'
      TipoUsuario,
      @UI.selectionField: [ { position: 40 } ]
      @UI.lineItem: [ { position: 40, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 40, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Gravidade'
      cast( case GravidadeNum when 3 then 'CRITICA' when 2 then 'ALTA' when 1 then 'MEDIA' else 'AVISO' end as abap.char( 8 ) ) as Gravidade,
      @UI.hidden: true
      cast( case when GravidadeNum >= 2 then 1 when GravidadeNum = 1 then 2 else 0 end as abap.int1 ) as Criticidade,
      @UI.lineItem: [ { position: 50, importance: #HIGH } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Regras diferentes'
      Regras,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Achados'
      Linhas,
      @UI.lineItem: [ { position: 70, importance: #MEDIUM } ]
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Vezes'
      Vezes,
      @UI.identification: [ { position: 80, label: 'Primeiro (AAAAMMDDhhmmss)' } ]
      @EndUserText.label: 'Primeiro'
      Primeiro,
      @UI.lineItem: [ { position: 90, importance: #LOW } ]
      @UI.identification: [ { position: 90, label: 'Último (AAAAMMDDhhmmss)' } ]
      @EndUserText.label: 'Último'
      Ultimo,
      @UI.hidden: true
      cast( GravidadeNum * 100 + Regras as abap.int4 ) as Risco,
      _Achados,
      _Dossie,
      _Atividades
}


@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Central de Agentes: fora do caminho'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Agente fora do caminho', typeNamePlural: 'Agentes fora do caminho',
                  title: { type: #STANDARD, value: 'NomeRegra' },
                  description: { type: #STANDARD, value: 'AgenteId' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Dia', direction: #DESC }, { by: 'Hora', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Fora do caminho' } ]
// Desde 25/11/2026 (catalogo unico): cada linha e um achado da regra F01; a Regra e o ID L de hoje, pelo de/para.
define view entity ZC_AIG_FORA
  as select from zaig_fora as f
    left outer to one join zaig_rg_depara as d on  d.origem    = 'L'
                                                and d.id_antigo = f.regra
{
      @UI.facet: [ { id: 'Geral', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O achado e o que a Central fez', position: 10 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @EndUserText.label: 'Agente'
  key f.agente_id    as AgenteId,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @EndUserText.label: 'Dia'
  key f.dia          as Dia,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Hora'
  key f.hora         as Hora,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40 } ]
      @EndUserText.label: 'Pela regra do log'
  key cast( coalesce( d.regra_id, cast( f.regra as abap.char( 6 ) ) ) as abap.char( 6 ) ) as Regra,
      @UI.identification: [ { position: 45 } ]
      @EndUserText.label: 'IP'
  key f.ip           as Ip,
      @UI.lineItem: [ { position: 50, importance: #HIGH } ]
      @UI.identification: [ { position: 50 } ]
      @EndUserText.label: 'Usuário SAP'
      f.usuario      as Usuario,
      @UI.identification: [ { position: 55 } ]
      @EndUserText.label: 'Tipo do usuário'
      cast( case f.tipo_usuario when 'A' then 'Pessoa' when '' then 'Sem cadastro' else 'Técnico' end as abap.char( 20 ) ) as TipoUsuario,
      @UI.lineItem: [ { position: 60, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 60, criticality: 'Criticidade' } ]
      @EndUserText.label: 'O que o Raio-X pegou'
      f.nome_regra   as NomeRegra,
      @UI.identification: [ { position: 65 } ]
      @EndUserText.label: 'Gravidade'
      f.gravidade    as Gravidade,
      @UI.hidden: true
      case f.gravidade when 'CRITICA' then 1 when 'ALTA' then 1 when 'MEDIA' then 2 else 0 end as Criticidade,
      @UI.lineItem: [ { position: 70, importance: #LOW } ]
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Vezes'
      f.qtd          as Quantidade,
      @UI.identification: [ { position: 75 } ]
      @EndUserText.label: 'Detalhe'
      f.detalhe      as Detalhe,
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'Modo'
      cast( case f.modo when 'A' then 'Avisar' when 'B' then 'Bloquear' else 'Desligado' end as abap.char( 20 ) ) as Modo,
      @UI.lineItem: [ { position: 90, importance: #MEDIUM } ]
      @UI.identification: [ { position: 90 } ]
      @EndUserText.label: 'Simulação'
      f.simulacao    as Simulacao,
      @UI.lineItem: [ { position: 100, importance: #HIGH } ]
      @UI.identification: [ { position: 100 } ]
      @EndUserText.label: 'O que a Central fez ou faria'
      f.acao         as Acao,
      @UI.identification: [ { position: 110 } ]
      @EndUserText.label: 'Ação executada de verdade'
      f.executado    as Executado,
      @UI.identification: [ { position: 120 } ]
      @EndUserText.label: 'Visto em'
      f.visto_em     as VistoEm
}

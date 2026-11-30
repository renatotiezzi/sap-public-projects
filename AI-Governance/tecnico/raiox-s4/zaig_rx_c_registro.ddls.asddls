@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Monitor MCP: o registro, avisos e dossies abertos (app)'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Registro', typeNamePlural: 'Registro',
                  title: { type: #STANDARD, value: 'Tipo' },
                  description: { type: #STANDARD, value: 'Sobre' } }
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Registro' } ]
@UI.presentationVariant: [ { sortOrder: [ { by: 'Quando', direction: #DESC } ], visualizations: [ { type: #AS_LINEITEM } ] } ]
// O que o Raio-X fez e quem olhou o que: cada aviso (enviado ou simulado) e cada abertura de dossie.
// Fica um ano. So le quem le o SAL.
define view entity ZAIG_RX_C_REGISTRO
  as select from zaig_rx_aviso
{
      @UI.hidden: true
  key aviso_id                                                     as Id,
      @UI.selectionField: [ { position: 10 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @EndUserText.label: 'O que'
      cast( case tipo when 'COLETA' then 'Aviso: coleta parada' else 'Aviso: caso' end as abap.char( 22 ) ) as Tipo,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @EndUserText.label: 'Quando'
      criado_em                                                    as Quando,
      @UI.selectionField: [ { position: 20 } ]
      @UI.lineItem: [ { position: 30, importance: #HIGH } ]
      @EndUserText.label: 'Quem'
      criado_por                                                   as Quem,
      @UI.selectionField: [ { position: 30 } ]
      @UI.lineItem: [ { position: 40, importance: #HIGH } ]
      @EndUserText.label: 'Sobre o usuário'
      usuario                                                      as Sobre,
      @UI.lineItem: [ { position: 50, importance: #MEDIUM } ]
      @EndUserText.label: 'Dia do caso'
      dia                                                          as Dia,
      @UI.lineItem: [ { position: 60, importance: #MEDIUM } ]
      @EndUserText.label: 'Gravidade'
      gravidade                                                    as Gravidade,
      @UI.lineItem: [ { position: 70, importance: #LOW } ]
      @EndUserText.label: 'Linhas ou vezes'
      vezes                                                        as Linhas,
      @UI.lineItem: [ { position: 80, importance: #HIGH } ]
      @EndUserText.label: 'Resultado'
      resultado                                                    as Detalhe
}
union all select from zaig_rx_acesso
{
  key acesso_id                                                    as Id,
      cast( 'Dossiê aberto' as abap.char( 22 ) )                   as Tipo,
      quando                                                       as Quando,
      quem                                                         as Quem,
      usuario_visto                                                as Sobre,
      dia                                                          as Dia,
      cast( '' as abap.char( 8 ) )                                 as Gravidade,
      linhas                                                       as Linhas,
      cast( 'Abriu o dossiê do usuário na janela do dia' as abap.char( 120 ) ) as Detalhe
}

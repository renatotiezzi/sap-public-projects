@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Agentes do produto: os agentes (base)'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZR_AIG_AG_CAD
  as select from zaig_ag_cad
  association [0..1] to zaig_ag_chave   as _Chave      on _Chave.adaptador       = $projection.Adaptador
  association [0..*] to ZC_AIG_AG_RELAT as _Relatorios on _Relatorios.AgenteId   = $projection.AgenteId
  association [0..*] to ZC_AIG_AG_EXEC  as _Execucoes  on _Execucoes.AgenteId    = $projection.AgenteId
{
  key agente_id      as AgenteId,
      nome           as Nome,
      descricao      as Descricao,
      classe         as Classe,
      ligado         as Ligado,
      cast( case when ligado = 'X' then 'Ligado' when classe = '' then 'Em construção' else 'Desligado' end as abap.char( 14 ) ) as Estado,
      case when ligado = 'X' then 3 when classe = '' then 0 else 2 end as Criticidade,
      gatilho        as GatilhoCodigo,
      cast( case gatilho when 'X' then 'Sim' else 'Não' end as abap.char( 3 ) ) as Gatilho,
      agenda         as Agenda,
      adaptador      as Adaptador,
      cast( case adaptador when 'SAPHUB' then 'SAP Generative AI Hub' else 'Anthropic (Claude)' end as abap.char( 30 ) ) as AdaptadorTexto,
      modelo         as Modelo,
      max_passos     as MaxPassos,
      max_tokens_dia as MaxTokensDia,
      cast( case when _Chave.segredo is null or _Chave.segredo = '' then 'Não cadastrada (programa ZAIG_AG_CONTA)'
                 else 'Cadastrada' end as abap.char( 40 ) ) as Conta,
      case when _Chave.segredo is null or _Chave.segredo = '' then 1 else 3 end as CriticidadeConta,
      @Semantics.user.lastChangedBy: true
      alterado_por   as AlteradoPor,
      @Semantics.systemDateTime.lastChangedAt: true
      alterado_em    as AlteradoEm,
      _Relatorios,
      _Execucoes
}

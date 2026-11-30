@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Guardrails: a conformidade de cada agente'
@Metadata.ignorePropagatedAnnotations: true
@UI.headerInfo: { typeName: 'Conformidade do agente no dia', typeNamePlural: 'Conformidade',
                  title: { type: #STANDARD, value: 'Nome' },
                  description: { type: #STANDARD, value: 'Situacao' } }
@UI.presentationVariant: [ { sortOrder: [ { by: 'Dia', direction: #DESC }, { by: 'Violacoes', direction: #DESC } ],
                             visualizations: [ { type: #AS_LINEITEM } ] } ]
@UI.selectionVariant: [ { qualifier: 'Todos', text: 'Conformidade' },
                        { qualifier: 'Fora', text: 'Fora da política', filter: 'SituacaoCodigo EQ "F"' } ]
define view entity ZC_AIG_CONFORMIDADE
  as select from ZI_AIG_CONF_DIA as d
    left outer to one join zaig_agente     as a on a.agente_id = d.AgenteId
    left outer to one join zaig_perfil     as p on p.perfil_id = a.perfil_id
    left outer to one join ZI_AIG_CONF_TOP as t on t.AgenteId = d.AgenteId and t.Dia = d.Dia
    left outer to one join ZI_AIG_CONF_ULT as u on u.AgenteId = d.AgenteId and u.Dia = d.Dia
  association [0..*] to ZC_AIG_CHAMADA as _Violacoes on  _Violacoes.AgenteId        = $projection.AgenteId
                                                     and _Violacoes.Dia             = $projection.Dia
                                                     and _Violacoes.ResultadoCodigo = 'B'
{
      @UI.facet: [ { id: 'Resumo', purpose: #STANDARD, type: #IDENTIFICATION_REFERENCE, label: 'O agente no dia', position: 10 },
                   { id: 'Violacoes', purpose: #STANDARD, type: #LINEITEM_REFERENCE, targetElement: '_Violacoes',
                     label: 'As violações (cada chamada barrada)', position: 20 } ]
      @UI.lineItem: [ { position: 10, importance: #HIGH } ]
      @UI.identification: [ { position: 10 } ]
      @UI.selectionField: [ { position: 20 } ]
      @EndUserText.label: 'Dia'
  key d.Dia,
      @UI.lineItem: [ { position: 20, importance: #HIGH } ]
      @UI.identification: [ { position: 20 } ]
      @UI.selectionField: [ { position: 10 } ]
      @EndUserText.label: 'Agente'
  key d.AgenteId,
      @UI.lineItem: [ { position: 30, importance: #MEDIUM } ]
      @UI.identification: [ { position: 30 } ]
      @EndUserText.label: 'Nome'
      a.nome as Nome,
      @UI.lineItem: [ { position: 40, importance: #MEDIUM } ]
      @UI.identification: [ { position: 40 } ]
      @UI.selectionField: [ { position: 30 } ]
      @EndUserText.label: 'Política'
      a.perfil_id as Politica,
      @UI.identification: [ { position: 45 } ]
      @EndUserText.label: 'Nome da política'
      p.nome as PoliticaNome,
      @UI.lineItem: [ { position: 50, importance: #HIGH, criticality: 'Criticidade' } ]
      @UI.identification: [ { position: 50, criticality: 'Criticidade' } ]
      @EndUserText.label: 'Situação'
      cast( case when d.Violacoes > 0 then 'Fora da política' else 'Dentro da política' end as abap.char( 20 ) ) as Situacao,
      @UI.hidden: true
      cast( case when d.Violacoes > 0 then 'F' else 'D' end as abap.char( 1 ) ) as SituacaoCodigo,
      @UI.hidden: true
      case when d.Violacoes > 0 then 1 else 3 end as Criticidade,
      @UI.lineItem: [ { position: 60, importance: #HIGH } ]
      @UI.identification: [ { position: 60 } ]
      @EndUserText.label: 'Violações'
      d.Violacoes,
      @UI.lineItem: [ { position: 70, importance: #HIGH } ]
      @UI.identification: [ { position: 70 } ]
      @EndUserText.label: 'Regra mais quebrada'
      cast( case t.Motivo
        when 'ALVO_FORA_DA_LISTA' then 'Pediu tabela ou objeto fora da lista'
        when 'FERRAMENTA_FORA_DO_PERFIL' then 'Usou ferramenta que a política não libera'
        when 'FORA_DO_HORARIO' then 'Chamou fora do horário'
        when 'ORCAMENTO_ESTOURADO' then 'Passou do limite por hora'
        when 'LIMITE_DIA_ESTOURADO' then 'Passou do limite por dia'
        when 'SISTEMA_NAO_PERMITIDO' then 'Entrou em sistema não permitido'
        when 'CPF_CNPJ_NA_RESPOSTA' then 'A resposta trazia CPF ou CNPJ'
        when 'CAMPO_MASCARADO' then 'Pediu campo que a política esconde'
        when 'SEM_AUTORIZACAO_SAP' then 'Sem a autorização do SAP'
        when 'PERFIL_BLOQUEADO' then 'A política não libera nada'
        when 'AGENTE_SUSPENSO' then 'Agente suspenso'
        when 'AGENTE_VENCIDO' then 'Agente vencido'
        else t.Motivo end as abap.char( 60 ) ) as RegraMaisQuebrada,
      @UI.identification: [ { position: 75 } ]
      @EndUserText.label: 'Vezes que quebrou essa regra'
      t.Vezes as VezesRegra,
      @UI.lineItem: [ { position: 80, importance: #MEDIUM } ]
      @UI.identification: [ { position: 80 } ]
      @EndUserText.label: 'Última violação'
      cast( t.Ultima as timestampl ) as UltimaViolacao,
      @UI.identification: [ { position: 85 } ]
      @EndUserText.label: 'O que pediu na última'
      u.Alvo as UltimoAlvo,
      @UI.lineItem: [ { position: 90, importance: #LOW } ]
      @UI.identification: [ { position: 90 } ]
      @EndUserText.label: 'O que a porta respondeu na última'
      u.Texto as UltimoTexto,
      @UI.lineItem: [ { position: 100, importance: #MEDIUM } ]
      @UI.identification: [ { position: 100 } ]
      @EndUserText.label: 'Chamadas'
      d.Chamadas,
      @UI.identification: [ { position: 110 } ]
      @EndUserText.label: 'Permitidas'
      d.Permitidas,
      @UI.lineItem: [ { position: 120, importance: #LOW } ]
      @UI.identification: [ { position: 120 } ]
      @EndUserText.label: 'Com CPF/CNPJ escondido'
      d.Escondidos,
      _Violacoes
}

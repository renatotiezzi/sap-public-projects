@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Visao geral: os numeros por dia e hora'
@Metadata.ignorePropagatedAnnotations: true
// Uma linha = quantas vezes um tipo (CHAMADA, BARRADA, ERRO, FORA, CASO) aconteceu com um agente,
// por um motivo, num dia e numa hora. Vem da ZAIG_KPI_DIA (o job ZAIG_KPI_HORA de hora em hora).
define view entity ZC_AIG_KPI_DIA
  as select from zaig_kpi_dia as k
    left outer to one join zaig_agente as a on a.agente_id = k.agente
{
  key k.dia    as Dia,
  key k.hora   as Hora,
  key k.tipo   as Tipo,
  key k.agente as Agente,
  key k.motivo as Motivo,
      cast( case k.tipo
        when 'CHAMADA' then 'Chamada permitida'
        when 'BARRADA' then 'Chamada barrada'
        when 'ERRO'    then 'Chamada com erro'
        when 'FORA'    then 'Entrada por fora da porta'
        when 'CASO'    then 'Caso do Monitor'
        else k.tipo end as abap.char( 30 ) ) as TipoTexto,
      cast( case when a.nome is null then k.agente else a.nome end as abap.char( 60 ) ) as AgenteNome,
      cast( case when a.agente_id is null then '' else 'X' end as abap.char( 1 ) ) as Cadastrado,
      k.qtd        as Qtd,
      k.atualizado as Atualizado
}

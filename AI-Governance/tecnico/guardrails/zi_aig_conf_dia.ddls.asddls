@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Guardrails: as chamadas de cada agente por dia'
define view entity ZI_AIG_CONF_DIA
  as select from zaig_chamada
{
  key agente_id as AgenteId,
  key dia       as Dia,
      count(*)  as Chamadas,
      sum( case when resultado = 'P' then 1 else 0 end ) as Permitidas,
      sum( case when resultado = 'B' and motivo <> 'SEM_LICENCA' then 1 else 0 end ) as Violacoes,
      sum( case when motivo = 'CPF_CNPJ_MASCARADO' then 1 else 0 end ) as Escondidos
}
where agente_id <> '' and ( metodo = 'tools/call' or resultado = 'B' )
group by agente_id, dia

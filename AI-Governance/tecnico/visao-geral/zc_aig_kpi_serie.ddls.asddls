@AccessControl.authorizationCheck: #CHECK
@EndUserText.label: 'Visao geral: a serie por dia e tipo'
@Metadata.ignorePropagatedAnnotations: true
// A serie diaria (para relatorio e para quem consome por OData sem agregar no navegador).
define view entity ZC_AIG_KPI_SERIE
  as select from zaig_kpi_dia
{
  key dia        as Dia,
  key tipo       as Tipo,
      sum( qtd ) as Qtd
}
group by dia, tipo

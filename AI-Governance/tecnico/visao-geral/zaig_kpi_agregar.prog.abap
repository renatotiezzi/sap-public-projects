REPORT zaig_kpi_agregar.
* AI Governance, 25/11/2026: o job dos numeros da Visao geral (ZAIG_KPI_DIA).
* ZAIG_KPI_DIA roda de madrugada com 35 dias; ZAIG_KPI_HORA roda de hora em hora com 2 dias.
PARAMETERS p_dias TYPE i DEFAULT 35.

START-OF-SELECTION.
  DATA(gv_linhas) = zcl_aig_kpi_agregar=>recalcular( p_dias ).
  COMMIT WORK.
  WRITE: / |ZAIG_KPI_DIA: { gv_linhas } linha(s) recalculadas nos ultimos { p_dias } dias|.

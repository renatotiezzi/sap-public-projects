REPORT zaig_mon_aquecer.
* Monitor MCP 3.0 (AI Governance), 25/11/2026: o job ZAIG_MON_AQUECER, de hora em hora.
* Calcula antes as atividades do dia (o dossie em blocos) dos casos mais graves de hoje e de ontem e guarda na
* ZAIG_MON_ATIV: sem isso, cada cartao do Monitor levava ~30 s para mostrar o que a pessoa fez.
* O job nao abre o dossie para ninguem ver: quem ve e registrado quando abre o caso no app.
PARAMETERS p_max TYPE i DEFAULT 60.

START-OF-SELECTION.
  DATA(gv_n) = zcl_aig_mon_api=>aquecer( p_max ).
  WRITE: / |ZAIG_MON_AQUECER: atividades calculadas para { gv_n } caso(s)|.

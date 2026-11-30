REPORT zaig_central_ronda.
* Central de Agentes (AI Governance), 20/11/2026: a ronda, para agendar de hora em hora (depois da coleta do Raio-X).
* Cruza os achados do Raio-X com os agentes, no modo da configuracao (desligado = nao faz nada; simulacao = so grava
* o que faria), e apaga o registro mais velho que a guarda. Uma linha de saida por rodada, para nao encher o spool.
PARAMETERS p_dias TYPE i DEFAULT 1.

START-OF-SELECTION.
  DATA(gt_fora) = zcl_aig_bloqueio=>rodar( iv_dias = p_dias ).
  DATA(gv_apagadas) = zcl_aig_porta=>limpar( ).
  COMMIT WORK.
  MESSAGE |Central de Agentes: { lines( gt_fora ) } achado(s) de agente fora do caminho; { gv_apagadas } registro(s) antigo(s) apagado(s).| TYPE 'S'.
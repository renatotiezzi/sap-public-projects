*&---------------------------------------------------------------------*
*& ZAIG_AG_MOTOR - Agentes do produto (AI Governance), 24/11/2026
*& O job de 5 em 5 minutos: o gatilho e a agenda de cada agente ligado, depois a fila.
*& Sem a conta de IA cadastrada (ZAIG_AG_CONTA), a fila espera e nada sai do SAP.
*&---------------------------------------------------------------------*
REPORT zaig_ag_motor.

PARAMETERS p_max TYPE i DEFAULT 5.

START-OF-SELECTION.
  DATA(ls_rodada) = zcl_aig_ag_motor=>rodar( iv_max_execucoes = p_max ).
  WRITE: / |Na fila agora: { ls_rodada-enfileirados } · rodados: { ls_rodada-executados } · com erro: { ls_rodada-com_erro }|.
  LOOP AT ls_rodada-mensagens INTO DATA(lv_msg).
    WRITE: / lv_msg.
    MESSAGE lv_msg TYPE 'S'.
  ENDLOOP.

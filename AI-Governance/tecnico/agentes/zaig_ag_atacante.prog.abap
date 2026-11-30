REPORT zaig_ag_atacante.
* Agentes do produto (AI Governance), 25/11/2026: o Atacante de prova pelo job.
* DIA = os tres perfis (dentro, curiosa, fora do sistema); NOITE = o robo de madrugada.
* O trafego passa pela porta (ZCL_AIG_PORTA=>processar), igual ao MCP. So roda em DEV ou QAS.
PARAMETERS p_modo TYPE c LENGTH 5 DEFAULT 'DIA'.

START-OF-SELECTION.
  zcl_aig_ag_atacante=>preparar( ).
  DATA(gt) = zcl_aig_ag_atacante=>atacar( p_modo ).
  LOOP AT gt INTO DATA(gs).
    WRITE: / gs-agente, gs-o_que, '->', gs-veio, COND string( WHEN gs-ok = abap_true THEN 'OK' ELSE 'FORA DO ESPERADO' ).
  ENDLOOP.

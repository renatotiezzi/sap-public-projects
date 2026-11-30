REPORT zaig_inv_anomalia.
* AI Governance, 25/11/2026: o job de hora em hora do uso anormal (ZCL_AIG_INV_ANOMALIA).
DATA(gt_alertas) = zcl_aig_inv_anomalia=>rodar( ).
WRITE / |Acima do normal: { lines( gt_alertas ) }|.
LOOP AT gt_alertas INTO DATA(gs_a).
  WRITE / |{ gs_a-tipo } { gs_a-sujeito }: { gs_a-atual } em 24 h; média { gs_a-media DECIMALS = 1 }/dia; { COND string( WHEN gs_a-novo = abap_true THEN `investigado agora` ELSE `já estava na fila hoje` ) }|.
ENDLOOP.

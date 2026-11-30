*&---------------------------------------------------------------------*
*& ZAIG_AG_CONTA - Agentes do produto (AI Governance), 24/11/2026
*& O cliente cadastra aqui a conta da IA que os agentes usam. A chave e digitada pelo proprio
*& cliente nesta tela (nunca passa por conversa nem por arquivo) e nunca e mostrada de volta.
*& ANTHROPIC: so a chave (o endereco tem padrao).
*& SAPHUB: a URL de completion do deployment de orquestracao, a URL do token, o client id, o
*&         client secret e o resource group (do service key do SAP AI Core).
*&---------------------------------------------------------------------*
REPORT zaig_ag_conta.

PARAMETERS: p_adapt TYPE zaig_ag_chave-adaptador DEFAULT 'ANTHROPIC' OBLIGATORY,
            p_chave TYPE zaig_ag_chave-segredo LOWER CASE,
            p_end   TYPE zaig_ag_chave-endereco LOWER CASE,
            p_tok   TYPE zaig_ag_chave-token_url LOWER CASE,
            p_cli   TYPE zaig_ag_chave-cliente_id LOWER CASE,
            p_grp   TYPE zaig_ag_chave-grupo LOWER CASE,
            p_apaga AS CHECKBOX.

AT SELECTION-SCREEN OUTPUT.
  LOOP AT SCREEN.
    IF screen-name = 'P_CHAVE'.
      screen-invisible = '1'.
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

START-OF-SELECTION.
  AUTHORITY-CHECK OBJECT 'S_TABU_NAM' ID 'ACTVT' FIELD '02' ID 'TABLE' FIELD 'ZAIG_AG_CHAVE'.
  IF sy-subrc <> 0.
    MESSAGE 'Sem autorização para cadastrar a conta de IA (S_TABU_NAM 02 ZAIG_AG_CHAVE).' TYPE 'E'.
  ENDIF.
  IF p_adapt <> 'ANTHROPIC' AND p_adapt <> 'SAPHUB'.
    MESSAGE 'Adaptador: ANTHROPIC ou SAPHUB.' TYPE 'E'.
  ENDIF.

  IF p_apaga = abap_true.
    DELETE FROM zaig_ag_chave WHERE adaptador = @p_adapt.
    COMMIT WORK.
    WRITE: / |Conta { p_adapt } apagada.|.
    RETURN.
  ENDIF.

  SELECT SINGLE * FROM zaig_ag_chave WHERE adaptador = @p_adapt INTO @DATA(ls_conta).
  ls_conta-adaptador = p_adapt.
  IF p_chave IS NOT INITIAL.
    ls_conta-segredo = p_chave.
  ENDIF.
  IF p_end IS NOT INITIAL.
    ls_conta-endereco = p_end.
  ENDIF.
  IF p_tok IS NOT INITIAL.
    ls_conta-token_url = p_tok.
  ENDIF.
  IF p_cli IS NOT INITIAL.
    ls_conta-cliente_id = p_cli.
  ENDIF.
  IF p_grp IS NOT INITIAL.
    ls_conta-grupo = p_grp.
  ENDIF.
  IF ls_conta-segredo IS INITIAL.
    MESSAGE 'Digite a chave (ou o client secret).' TYPE 'E'.
  ENDIF.
  ls_conta-alterado_por = sy-uname.
  GET TIME STAMP FIELD ls_conta-alterado_em.
  MODIFY zaig_ag_chave FROM @ls_conta.
  COMMIT WORK.
  DATA(lv_fim) = substring( val = ls_conta-segredo off = nmax( val1 = 0 val2 = strlen( ls_conta-segredo ) - 4 ) ).
  WRITE: / |Conta { p_adapt } gravada (chave terminada em ...{ lv_fim }).|.

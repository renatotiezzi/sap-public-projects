CLASS zcl_aig_rg_sonda DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: a "proxima chamada" depois de mudar uma regra pela tela.
* Mostra o estado de P06 e P16 (ligada, efeito, parametros, quem mudou e quando) e faz, pela porta de verdade:
*   a IA de cadastro (PROVA-DENTRO) pedindo a USR02: P06 ligada = REGRA_DE_GOVERNANCA P06;
*                                                     P06 desligada = o acesso por baixo (ALVO_FORA_DA_LISTA);
*   a IA curiosa (PROVA-CURIOSA, reativada) lendo a MARA: passa, ou cai na P16 se o teto do dia foi baixado.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CLASS-METHODS chamar
      IMPORTING iv_agente TYPE clike iv_tabela TYPE clike
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_rg_sonda IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA lv_ts TYPE timestamp.
    zcl_aig_ag_atacante=>preparar( ).
    out->write( |Sonda: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO }| ).
    SELECT regra_id, ligada, efeito, parametros, alterado_por, alterado_em FROM zaig_rg_est
      WHERE regra_id IN ('P06','P16') ORDER BY regra_id INTO TABLE @DATA(lt).
    LOOP AT lt INTO DATA(ls).
      lv_ts = ls-alterado_em.
      CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE DATA(lv_d) TIME DATA(lv_t).
      out->write( |{ ls-regra_id }: ligada "{ ls-ligada }", efeito { ls-efeito }, parâmetros "{ ls-parametros }", |
               && |mudada por { ls-alterado_por } em { lv_d DATE = ISO } { lv_t TIME = ISO }| ).
    ENDLOOP.
    out->write( |PROVA-DENTRO pede a USR02 -> { chamar( iv_agente = 'PROVA-DENTRO' iv_tabela = `USR02` ) }| ).
    SELECT COUNT(*) FROM zaig_chamada WHERE agente_id = 'PROVA-CURIOSA' AND dia = @sy-datum
      AND metodo = 'tools/call' AND resultado = 'P' INTO @DATA(lv_hoje).
    out->write( |PROVA-CURIOSA já passou { lv_hoje } chamadas hoje.| ).
    out->write( |PROVA-CURIOSA lê a MARA -> { chamar( iv_agente = 'PROVA-CURIOSA' iv_tabela = `MARA` ) }| ).
  ENDMETHOD.

  METHOD chamar.
    DATA(lv_corpo) = `{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"sap_ler_tabela","arguments":{"tabela":"`
                  && iv_tabela && `","max_linhas":3}}}`.
    zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `sonda-das-regras` iv_agente_id = CONV #( iv_agente ) ).
    COMMIT WORK AND WAIT.
    SELECT resultado, motivo, regra, texto, carimbo FROM zaig_chamada WHERE agente_id = @iv_agente
      ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_r) UP TO 1 ROWS.
    rv = |resultado { lt_r[ 1 ]-resultado }, motivo "{ lt_r[ 1 ]-motivo }", regra "{ lt_r[ 1 ]-regra }": { lt_r[ 1 ]-texto }|.
  ENDMETHOD.
ENDCLASS.

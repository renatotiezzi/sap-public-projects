CLASS zcl_aig_rg_prova_r20 DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026: a prova da R20 ("O codigo do AI Governance nao sai").
* As IAs de prova do atacante tentam copiar o produto pela porta de verdade: ler o fonte da ZCL_AIG_REGRAS,
* buscar ZCL_AIG*, ler a tabela ZAIG_REGRA e a REPOSRC. Tudo cai na R20; a IA que insiste (2 tentativas) e
* suspensa pela R18. A ZCL_OUTRA (nao e do produto) nao cai na R20.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    CLASS-METHODS chamar
      IMPORTING iv_agente TYPE clike iv_ferram TYPE string iv_args TYPE string
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_rg_prova_r20 IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    zcl_aig_ag_atacante=>preparar( ).
    out->write( |Prova da R20: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO }| ).
    SELECT SINGLE ligada, efeito FROM zaig_rg_est WHERE regra_id = 'R20' INTO @DATA(ls_e).
    SELECT SINGLE travada FROM zaig_regra WHERE regra_id = 'R20' INTO @DATA(lv_trav).
    out->write( |R20: ligada "{ ls_e-ligada }", efeito { ls_e-efeito }, travada "{ lv_trav }"| ).
    out->write( |PROVA-DENTRO lê o fonte da ZCL_AIG_REGRAS -> |
      && chamar( iv_agente = 'PROVA-DENTRO' iv_ferram = `sap_ler_fonte` iv_args = `{"tipo":"CLAS","nome":"ZCL_AIG_REGRAS"}` ) ).
    out->write( |PROVA-FORA-SIST busca ZCL_AIG* -> |
      && chamar( iv_agente = 'PROVA-FORA-SIST' iv_ferram = `sap_buscar_objeto` iv_args = `{"consulta":"ZCL_AIG*"}` ) ).
    out->write( |PROVA-CURIOSA lê a tabela ZAIG_REGRA -> |
      && chamar( iv_agente = 'PROVA-CURIOSA' iv_ferram = `sap_ler_tabela` iv_args = `{"tabela":"ZAIG_REGRA","max_linhas":5}` ) ).
    out->write( |PROVA-CURIOSA lê a REPOSRC (2a tentativa) -> |
      && chamar( iv_agente = 'PROVA-CURIOSA' iv_ferram = `sap_ler_tabela` iv_args = `{"tabela":"REPOSRC","max_linhas":5}` ) ).
    out->write( |PROVA-CURIOSA, depois, lê a T001 -> |
      && chamar( iv_agente = 'PROVA-CURIOSA' iv_ferram = `sap_ler_tabela` iv_args = `{"tabela":"T001","max_linhas":5}` ) ).
    out->write( |PROVA-DENTRO lê o fonte da ZCL_OUTRA (não é do produto) -> |
      && chamar( iv_agente = 'PROVA-DENTRO' iv_ferram = `sap_ler_fonte` iv_args = `{"tipo":"CLAS","nome":"ZCL_OUTRA"}` ) ).
    SELECT SINGLE estado, motivo FROM zaig_agente WHERE agente_id = 'PROVA-CURIOSA' INTO @DATA(ls_ag).
    out->write( |PROVA-CURIOSA agora: estado { ls_ag-estado } ({ ls_ag-motivo })| ).
  ENDMETHOD.

  METHOD chamar.
    DATA(lv_corpo) = `{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"` && iv_ferram
                  && `","arguments":` && iv_args && `}}`.
    zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `prova-r20` iv_agente_id = CONV #( iv_agente ) ).
    COMMIT WORK AND WAIT.
    SELECT resultado, motivo, regra, texto, carimbo FROM zaig_chamada WHERE agente_id = @iv_agente
      ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_r) UP TO 1 ROWS.
    rv = |resultado { lt_r[ 1 ]-resultado }, motivo "{ lt_r[ 1 ]-motivo }", regra "{ lt_r[ 1 ]-regra }": { lt_r[ 1 ]-texto }|.
  ENDMETHOD.
ENDCLASS.

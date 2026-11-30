CLASS zcl_aig_rg_prova_cliente DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md 1.3, CA04, CA05 e CA07): a prova da regra do cliente
* por classe numa chamada real pela porta (ZCL_AIG_PORTA=>processar, o mesmo caminho do MCP), com a IA de prova
* PROVA-DENTRO lendo a VBAK (o pedido de venda, categoria Comercial). Para a chamada passar pelo acesso, a
* PROVA-DENTRO usa so durante a prova o acesso COPILOT-DE-VENDAS-CA (que tem a funcao Ler comercial), e no fim o
* cadastro dela volta exatamente como estava. O acesso de vendas so vale no horario comercial: durante a prova ele
* fica sem horario, e volta como estava no fim:
*   CA04: a C01 (ZCL_CLI_RG_PEDIDO_FDS, so a classe do cliente) ligada em alertar: a chamada passa e fica com o ID
*         C01; em barrar, a mesma chamada e barrada pela C01;
*   CA07: em observar, a chamada passa e o achado fica no risco com o efeito O;
*   CA05: a C99 (ZCL_AIG_REGRA_EXEMPLO, que quebra) ligada: a porta responde, a chamada e registrada e o achado
*         "a regra C99 deu erro" fica no risco, em alerta.
* Para a prova, a C01 vale hoje (o parametro DIAS). No fim as duas regras voltam desligadas.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
  PRIVATE SECTION.
    METHODS estado
      IMPORTING iv_regra  TYPE zaig_regra-regra_id
                iv_ligada TYPE abap_bool
                iv_efeito TYPE c
                iv_params TYPE string OPTIONAL.
    METHODS chamar
      IMPORTING out       TYPE REF TO if_oo_adt_classrun_out
                iv_passo  TYPE string
                iv_regra  TYPE zaig_regra-regra_id
                iv_tabela TYPE string DEFAULT `VBAK`.
ENDCLASS.

CLASS zcl_aig_rg_prova_cliente IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    DATA(lv_params) = |DIAS={ zcl_cli_rg_pedido_fds=>dia_da_semana( sy-datum ) }|.
    out->write( |# A regra do cliente por classe numa chamada real ({ sy-datum DATE = ISO } { sy-uzeit TIME = ISO })| ).
    SELECT SINGLE * FROM zaig_agente WHERE agente_id = 'PROVA-DENTRO' INTO @DATA(ls_antes).
    UPDATE zaig_agente SET perfil_id = 'COPILOT-DE-VENDAS-CA' WHERE agente_id = 'PROVA-DENTRO'.
    " O acesso de vendas so vale no horario comercial: durante a prova, sem horario; no fim, volta como estava
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = 'COPILOT-DE-VENDAS-CA' INTO @DATA(ls_perfil_antes).
    UPDATE zaig_perfil SET hora_de = '000000', hora_ate = '000000' WHERE perfil_id = 'COPILOT-DE-VENDAS-CA'.
    COMMIT WORK AND WAIT.
    chamar( out = out iv_passo = `Controle: a VBAK sem a C01 ligada` iv_regra = 'C01' ).
    estado( iv_regra = 'C01' iv_ligada = abap_true iv_efeito = 'A' iv_params = lv_params ).
    chamar( out = out iv_passo = `CA04 C01 em alertar` iv_regra = 'C01' ).
    estado( iv_regra = 'C01' iv_ligada = abap_true iv_efeito = 'B' iv_params = lv_params ).
    chamar( out = out iv_passo = `CA04 C01 em barrar` iv_regra = 'C01' ).
    estado( iv_regra = 'C01' iv_ligada = abap_true iv_efeito = 'O' iv_params = lv_params ).
    chamar( out = out iv_passo = `CA07 C01 em observar` iv_regra = 'C01' ).
    chamar( out = out iv_passo = `CA04 C01 em alertar, T001 (nao e comercial)` iv_regra = 'C01' iv_tabela = `T001` ).
    estado( iv_regra = 'C01' iv_ligada = abap_false iv_efeito = 'A' iv_params = lv_params ).
    estado( iv_regra = 'C99' iv_ligada = abap_true iv_efeito = 'B' ).
    chamar( out = out iv_passo = `CA05 C99 (quebra) ligada em barrar` iv_regra = 'C99' ).
    estado( iv_regra = 'C99' iv_ligada = abap_false iv_efeito = 'A' ).
    MODIFY zaig_agente FROM @ls_antes.
    MODIFY zaig_perfil FROM @ls_perfil_antes.
    COMMIT WORK AND WAIT.
    SELECT SINGLE perfil_id FROM zaig_agente WHERE agente_id = 'PROVA-DENTRO' INTO @DATA(lv_perfil).
    out->write( |As duas regras voltaram desligadas; a PROVA-DENTRO voltou ao acesso { lv_perfil }.| ).
  ENDMETHOD.

  METHOD estado.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    MODIFY zaig_rg_est FROM @( VALUE #( regra_id = iv_regra ligada = iv_ligada efeito = iv_efeito parametros = iv_params
                                         alterado_por = sy-uname alterado_em = lv_agora ) ).
    COMMIT WORK AND WAIT.
  ENDMETHOD.

  METHOD chamar.
    DATA lv_ini TYPE timestampl.
    GET TIME STAMP FIELD lv_ini.
    DATA(lv_corpo) = `{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"sap_ler_tabela",`
                  && |"arguments":\{"tabela":"{ iv_tabela }","max_linhas":2\}\}\}|.
    DATA(ls_resp) = zcl_aig_porta=>processar( iv_corpo = lv_corpo iv_ip = `prova-regra-cliente` iv_agente_id = 'PROVA-DENTRO' ).
    COMMIT WORK AND WAIT.
    SELECT id, resultado, motivo, regra FROM zaig_chamada
      WHERE agente_id = 'PROVA-DENTRO' AND carimbo >= @lv_ini
      ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_ch) UP TO 1 ROWS.
    DATA(ls_ch) = VALUE #( lt_ch[ 1 ] OPTIONAL ).
    SELECT SINGLE efeito, versao, qtd, objetos, texto, chamada_id FROM zaig_rg_risco
      WHERE dia = @sy-datum AND agente_id = 'PROVA-DENTRO' AND regra_id = @iv_regra INTO @DATA(ls_r).
    DATA(lv_risco) = COND string( WHEN ls_r-chamada_id = ls_ch-id AND ls_ch-id IS NOT INITIAL
                                  THEN |risco desta chamada: efeito { ls_r-efeito }, versao { ls_r-versao }, objetos { ls_r-objetos }, "{ ls_r-texto }"|
                                  ELSE `sem risco desta chamada` ).
    out->write( |{ iv_passo }: HTTP { ls_resp-status }; ZAIG_CHAMADA resultado { ls_ch-resultado }, motivo { ls_ch-motivo }, | &&
                |regra { ls_ch-regra }; { lv_risco }| ).
  ENDMETHOD.
ENDCLASS.

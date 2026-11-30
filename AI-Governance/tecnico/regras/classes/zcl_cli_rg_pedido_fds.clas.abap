CLASS zcl_cli_rg_pedido_fds DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Exemplo de regra do cliente por classe (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md, CA04). E o
* que um cliente faz para ter uma regra que o produto nao traz, no namespace dele e sem mexer no nosso codigo: uma
* classe Z que implementa a interface de regra ZIF_AIG_REGRA, e so. O motor a acha pelo dicionario do SAP.
* A regra aparece sozinha na tela Regras ("da empresa, por codigo"), desligada. Quem liga escolhe o efeito e as
* excecoes, como em qualquer regra, e a porta passa a aplicar em toda chamada.
* A C01: dado comercial (o pedido de venda, as condicoes, o cliente na venda) nao se le por IA no fim de semana,
* quando ninguem da area acompanha. A regra olha a FUNCAO de IA que a chamada exerce (Ler comercial), que vem da
* categoria do objeto pelo que o SAP sabe dele (ZCL_AIG_CATEGORIA): nenhuma lista de tabelas.
* O AVALIAR e puro: so le pelo contexto (o dia da chamada, as funcoes exercidas, a frase da categoria, o parametro).
  PUBLIC SECTION.
    INTERFACES zif_aig_regra.
    CONSTANTS c_id     TYPE zaig_regra-regra_id VALUE 'C01'.
    CONSTANTS c_versao TYPE i VALUE 2.
    CONSTANTS c_funcao TYPE string VALUE `LER_COMERCIAL`.
    CONSTANTS c_dias   TYPE string VALUE `SAB,DOM`.
    "! O dia da semana em tres letras (SEG ... DOM)
    CLASS-METHODS dia_da_semana
      IMPORTING iv_dia    TYPE d
      RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_cli_rg_pedido_fds IMPLEMENTATION.
  METHOD zif_aig_regra~descrever.
    APPEND VALUE #( id = c_id versao = c_versao grupo = `Da empresa, por código` gravidade = `MEDIA`
                    normas = VALUE #( ( `Política interna de vendas, item 4.2` ) ( `ISO 27001 A.8.16 (monitoramento)` ) )
                    titulo = `Dado comercial não se lê por IA no fim de semana`
                    porque = `No fim de semana ninguém da área de vendas acompanha o que a IA lê no comercial.`
                    como = `A regra olha a função que a chamada exerce (Ler comercial, pela categoria do objeto) e o dia.`
                    efeitos = `BAO` efeito_padrao = zif_aig_rg_contexto=>c_alertar momento = zif_aig_rg_contexto=>c_antes
                    parametros = VALUE #(
                      ( nome = `DIAS` titulo = `Os dias` tipo = 'L' recomendado = c_dias
                        ajuda = `SEG, TER, QUA, QUI, SEX, SAB e DOM, separados por vírgula.` )
                      ( nome = `FUNCAO` titulo = `A função de IA` tipo = 'F' recomendado = c_funcao
                        ajuda = `A função que a regra vigia (as funções estão na tela Regras).` ) ) )
           TO ct_regras.
  ENDMETHOD.

  METHOD zif_aig_regra~avaliar.
    IF io_contexto->momento <> zif_aig_rg_contexto=>c_antes OR io_contexto->vale( c_id ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_dias) = io_contexto->par( iv_regra = c_id iv_nome = `DIAS` ).
    DATA(lv_funcao) = io_contexto->par( iv_regra = c_id iv_nome = `FUNCAO` ).
    lv_dias = COND #( WHEN lv_dias IS INITIAL THEN c_dias ELSE lv_dias ).
    lv_funcao = COND #( WHEN lv_funcao IS INITIAL THEN c_funcao ELSE lv_funcao ).
    DATA(lv_hoje) = dia_da_semana( io_contexto->dia ).
    IF zcl_aig_rg_contexto=>na_lista( iv_nome = lv_hoje iv_lista = lv_dias ) = abap_false
       OR io_contexto->exerce( lv_funcao ) = abap_false.
      RETURN.
    ENDIF.
    io_contexto->achou( iv_regra = c_id iv_versao = c_versao
                        iv_texto = |{ io_contexto->titulo_da_funcao( lv_funcao ) } em dia sem acompanhamento ({ lv_hoje }): | &&
                                   |{ io_contexto->frase }.| ).
  ENDMETHOD.

  METHOD dia_da_semana.
    " 01/01/1900 foi uma segunda-feira
    DATA(lv_n) = ( iv_dia - CONV d( '19000101' ) ) MOD 7.
    rv = SWITCH #( lv_n WHEN 0 THEN `SEG` WHEN 1 THEN `TER` WHEN 2 THEN `QUA` WHEN 3 THEN `QUI`
                        WHEN 4 THEN `SEX` WHEN 5 THEN `SAB` ELSE `DOM` ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_regra_exemplo DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Exemplo de regra do cliente que da erro (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md, RF08 e
* CA05). A C99 so existe para provar que a regra do cliente que falha nao derruba a porta: ligada, ela levanta uma
* excecao no AVALIAR; o motor a captura, a porta responde, a chamada e registrada com o achado "a regra C99 deu
* erro" (alerta, nunca barra; decisao de 10/11) e a tela a mostra "com erro". Desligada, nao faz nada.
  PUBLIC SECTION.
    INTERFACES zif_aig_regra.
    CONSTANTS c_id TYPE zaig_regra-regra_id VALUE 'C99'.
ENDCLASS.

CLASS zcl_aig_regra_exemplo IMPLEMENTATION.
  METHOD zif_aig_regra~descrever.
    APPEND VALUE #( id = c_id versao = 1 grupo = `Da empresa, por código` gravidade = `BAIXA`
                    titulo = `Exemplo de regra que dá erro (teste)`
                    porque = `Prova que a regra do cliente que falha não derruba a porta nem barra a IA.`
                    como = `Ligada, ela levanta uma exceção em toda chamada.`
                    efeitos = `BA` efeito_padrao = zif_aig_rg_contexto=>c_alertar momento = zif_aig_rg_contexto=>c_antes )
           TO ct_regras.
  ENDMETHOD.

  METHOD zif_aig_regra~avaliar.
    IF io_contexto->momento <> zif_aig_rg_contexto=>c_antes OR io_contexto->vale( c_id ) = abap_false.
      RETURN.
    ENDIF.
    DATA(lv_zero) = 0.
    DATA(lv_quebra) = 1 / lv_zero.
    io_contexto->achou( iv_regra = c_id iv_versao = 1 iv_texto = |nunca chega aqui ({ lv_quebra })| ).
  ENDMETHOD.
ENDCLASS.

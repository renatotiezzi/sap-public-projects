*&---------------------------------------------------------------------*
*& ZAIG_LIMPEZA: o job da retencao (funcional/EF_OS_OITO_OBJETOS.md, A025)
*& Apaga o vencido de cada registro do produto pelo prazo da ZAIG_CONFIG (o padrao e 365 dias): a chamada, o fato,
*& o achado, o caso fechado, a evidencia fora de um periodo congelado e os achados do Raio-X. Nunca apaga a
*& pendencia, o caso aberto nem a evidencia congelada nao vencida. Grava quanto apagou (uma evidencia LIMPEZA).
*& Nunca roda dentro da chamada da IA.
*&---------------------------------------------------------------------*
REPORT zaig_limpeza.

PARAMETERS p_hoje TYPE d DEFAULT sy-datum.

START-OF-SELECTION.
  DATA(lt_apagado) = zcl_aig_objetos=>limpar( p_hoje ).
  LOOP AT lt_apagado INTO DATA(ls_apagado).
    WRITE: / ls_apagado-tabela, ls_apagado-linhas.
  ENDLOOP.

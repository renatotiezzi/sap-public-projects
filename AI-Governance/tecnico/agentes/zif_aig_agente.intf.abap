INTERFACE zif_aig_agente PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: o que cada agente diz ao motor.
* O motor e o mesmo para todos; o agente so diz o papel (o texto de sistema), o pedido inicial
* sobre o objeto, o que entra na fila por gatilho, e como ler o relatorio que a IA devolve.
  TYPES:
    BEGIN OF ty_pedido,
      objeto_tipo TYPE zaig_ag_fila-objeto_tipo,
      objeto_id   TYPE zaig_ag_fila-objeto_id,
      motivo      TYPE zaig_ag_fila-motivo,
    END OF ty_pedido,
    ty_t_pedido TYPE STANDARD TABLE OF ty_pedido WITH EMPTY KEY.

  "! O papel do agente: as regras e o formato do relatorio
  METHODS sistema
    RETURNING VALUE(rv_texto) TYPE string.
  "! A primeira mensagem sobre o objeto pedido (o caso, a ordem, o usuario)
  METHODS pedido_inicial
    IMPORTING is_fila         TYPE zaig_ag_fila
    RETURNING VALUE(rv_texto) TYPE string.
  "! O que entrou de novo desde a ultima rodada e deve ir para a fila (o gatilho)
  METHODS gatilho
    RETURNING VALUE(rt_pedidos) TYPE ty_t_pedido.
  "! A agenda: o que entra na fila hoje por calendario (vazio quando nao ha)
  METHODS agenda
    RETURNING VALUE(rt_pedidos) TYPE ty_t_pedido.
ENDINTERFACE.

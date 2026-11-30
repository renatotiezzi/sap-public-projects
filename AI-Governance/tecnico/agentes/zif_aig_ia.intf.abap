INTERFACE zif_aig_ia PUBLIC.
* Agentes do produto (AI Governance), 24/11/2026: a conversa com uma IA, sem saber qual.
* O motor fala so com esta interface; cada provedor e um adaptador (a Anthropic, o Generative AI Hub da SAP).
* A conversa e guardada num formato neutro: o adaptador traduz para o formato do provedor e de volta.
  TYPES:
    BEGIN OF ty_chamada,
      id      TYPE string,
      nome    TYPE string,
      entrada TYPE string,   " o objeto JSON dos argumentos, cru
    END OF ty_chamada,
    ty_t_chamada TYPE STANDARD TABLE OF ty_chamada WITH EMPTY KEY,
    BEGIN OF ty_resultado,
      id       TYPE string,
      conteudo TYPE string,
      erro     TYPE abap_bool,
    END OF ty_resultado,
    ty_t_resultado TYPE STANDARD TABLE OF ty_resultado WITH EMPTY KEY,
    BEGIN OF ty_msg,
      papel      TYPE string,          " user | assistant
      texto      TYPE string,
      chamadas   TYPE ty_t_chamada,    " so no assistant
      resultados TYPE ty_t_resultado,  " so no user
    END OF ty_msg,
    ty_t_msg TYPE STANDARD TABLE OF ty_msg WITH EMPTY KEY,
    BEGIN OF ty_ferramenta,
      nome      TYPE string,
      descricao TYPE string,
      esquema   TYPE string,   " o JSON Schema dos argumentos, cru
    END OF ty_ferramenta,
    ty_t_ferramenta TYPE STANDARD TABLE OF ty_ferramenta WITH EMPTY KEY,
    BEGIN OF ty_resposta,
      texto          TYPE string,
      chamadas       TYPE ty_t_chamada,
      parada         TYPE string,   " fim | ferramenta | limite | erro
      tokens_entrada TYPE i,
      tokens_saida   TYPE i,
      erro           TYPE string,
    END OF ty_resposta.

  "! Manda a conversa e devolve a resposta da IA (texto e/ou pedidos de ferramenta)
  METHODS conversar
    IMPORTING iv_sistema       TYPE string
              it_mensagens     TYPE ty_t_msg
              it_ferramentas   TYPE ty_t_ferramenta
              iv_modelo        TYPE string
              iv_max_tokens    TYPE i DEFAULT 4096
    RETURNING VALUE(rs_resposta) TYPE ty_resposta.
ENDINTERFACE.

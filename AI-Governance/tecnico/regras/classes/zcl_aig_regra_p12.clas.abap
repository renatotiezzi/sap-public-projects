CLASS zcl_aig_regra_p12 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_produto CREATE PUBLIC.
* P12 E-mail e telefone saem escondidos (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PUBLIC SECTION.
    "! E-mail; telefone com DDD em qualquer formatacao (item 5 da auditoria v2, 25/11/2026): (11) 98765-4321,
    "! (11)987654321, 11 98765 4321, 11.98765.4321, 1198765-4321, +55 11 98765 4321, +5511987654321.
    "! O numero cru de 10 ou 11 digitos sem nada que diga telefone nao conta: e o formato do numero de documento
    "! do SAP (o pedido 4500012345); o CPF cru, a P07 pega.
    CLASS-METHODS contato
      RETURNING VALUE(rv) TYPE string.
  PROTECTED SECTION.
    METHODS id REDEFINITION.
    METHODS momento REDEFINITION.
    METHODS aplicar REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p12 IMPLEMENTATION.
  METHOD id.
    rv = 'P12'.
  ENDMETHOD.

  METHOD momento.
    rv = zcl_aig_rg_contexto=>c_depois.
  ENDMETHOD.

  METHOD contato.
    DATA(lv_sep) = `[ .\-]`.
    DATA(lv_55)  = `(?:\+55[ .\-]?)?`.
    rv = `[A-Za-z0-9._%+\-]+@[A-Za-z0-9\-]+(\.[A-Za-z0-9\-]+)+`                          " e-mail
      && `|(?<![\d*])(?:`
      && lv_55 && `\(\d{2}\)` && lv_sep && `?9?\d{4}` && lv_sep && `?\d{4}`            " (11) 98765-4321
      && `|` && lv_55 && `\d{2}` && lv_sep && `9?\d{4}` && lv_sep && `?\d{4}`          " 11 98765 4321
      && `|` && lv_55 && `\d{2}9?\d{4}` && lv_sep && `\d{4}`                           " 1198765-4321
      && `|\+55\d{10,11}`                                                               " +5511987654321
      && `)(?!\d)`.
  ENDMETHOD.

  METHOD aplicar.
    " E-mail e telefone na resposta, em qualquer formato
    DATA(lt_tr) = io->trechos( contato( ) ).
    IF lt_tr IS NOT INITIAL.
      io->achou( iv_regra = id( ) iv_versao = versao( ) iv_texto = |a resposta trazia { lines( lt_tr ) } e-mails ou telefones.|
                 iv_qtd = lines( lt_tr ) it_trechos = lt_tr ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

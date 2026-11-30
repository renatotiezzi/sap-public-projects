CLASS zcl_aig_regra_p06 DEFINITION PUBLIC FINAL INHERITING FROM zcl_aig_regra_funcao CREATE PUBLIC.
* P06 Senha, credencial e segredo nunca saem (AI Governance, 25/11/2026): classe de regra (implementa a ZIF_AIG_REGRA).
* O texto da regra mora no catalogo (ZAIG_REGRA); o efeito, no estado da empresa (ZAIG_RG_EST).
  PROTECTED SECTION.
    METHODS id REDEFINITION.
ENDCLASS.

CLASS zcl_aig_regra_p06 IMPLEMENTATION.
  METHOD id.
    rv = 'P06'.
  ENDMETHOD.

ENDCLASS.

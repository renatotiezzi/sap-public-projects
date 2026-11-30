CLASS zcl_aig_regra_produto DEFINITION PUBLIC ABSTRACT CREATE PUBLIC.
* A base das regras do produto (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md).
* Cada regra P e uma subclasse, classe que implementa a ZIF_AIG_REGRA. O texto da
* regra (titulo, porque, efeitos, parametros) mora num lugar so, o catalogo (ZAIG_REGRA e ZAIG_RG_PAR): o
* DESCREVER le de la. O AVALIAR so chama a regra no momento dela e se ela vale (ligada, a IA sem excecao).
* A regra do cliente nao precisa desta base: implementa a ZIF_AIG_REGRA direto (veja ZCL_AIG_REGRA_EXEMPLO).
  PUBLIC SECTION.
    INTERFACES zif_aig_regra.
  PROTECTED SECTION.
    "! O ID da regra no catalogo (P01...)
    METHODS id ABSTRACT
      RETURNING VALUE(rv) TYPE zaig_regra-regra_id.
    "! O momento da regra: antes da ferramenta (o padrao), depois (a resposta) ou no registro
    METHODS momento
      RETURNING VALUE(rv) TYPE char1.
    "! A versao da regra: sobe quando muda o que ela pega (RF03 e RF10)
    METHODS versao
      RETURNING VALUE(rv) TYPE i.
    "! Os controles e as normas que a regra atende (a referencia do catalogo, separada por ;)
    METHODS normas
      RETURNING VALUE(rt) TYPE string_table.
    "! A logica da regra, so chamada quando ela vale; so le pelo contexto e nunca grava (RF04)
    METHODS aplicar ABSTRACT
      IMPORTING io TYPE REF TO zif_aig_rg_contexto.
ENDCLASS.

CLASS zcl_aig_regra_produto IMPLEMENTATION.
  METHOD momento.
    rv = zcl_aig_rg_contexto=>c_antes.
  ENDMETHOD.

  METHOD versao.
    rv = 1.
  ENDMETHOD.

  METHOD normas.
    DATA(lv_id) = id( ).
    SELECT SINGLE referencia FROM zaig_regra WHERE regra_id = @lv_id INTO @DATA(lv_ref).
    SPLIT condense( CONV string( lv_ref ) ) AT `;` INTO TABLE rt.
    DELETE rt WHERE table_line IS INITIAL.
  ENDMETHOD.

  METHOD zif_aig_regra~descrever.
    DATA(lv_id) = id( ).
    SELECT SINGLE grupo, titulo, porque, como, gravidade, efeitos, efeito_padrao FROM zaig_regra
      WHERE regra_id = @lv_id INTO @DATA(ls_r).
    DATA(ls_d) = VALUE zif_aig_rg_contexto=>ty_descricao(
      id = lv_id grupo = condense( CONV string( ls_r-grupo ) ) titulo = condense( CONV string( ls_r-titulo ) )
      porque = condense( CONV string( ls_r-porque ) ) como = condense( CONV string( ls_r-como ) )
      gravidade = condense( CONV string( ls_r-gravidade ) ) efeitos = condense( CONV string( ls_r-efeitos ) )
      efeito_padrao = ls_r-efeito_padrao momento = momento( ) produto = abap_true
      versao = versao( ) normas = normas( ) ).
    SELECT param, titulo, tipo, recomendado, ajuda FROM zaig_rg_par WHERE regra_id = @lv_id
      ORDER BY ordem INTO TABLE @DATA(lt_p).
    LOOP AT lt_p INTO DATA(ls_p).
      APPEND VALUE #( nome = condense( CONV string( ls_p-param ) ) titulo = condense( CONV string( ls_p-titulo ) )
                      tipo = ls_p-tipo recomendado = condense( CONV string( ls_p-recomendado ) )
                      ajuda = condense( CONV string( ls_p-ajuda ) ) ) TO ls_d-parametros.
    ENDLOOP.
    APPEND ls_d TO ct_regras.
  ENDMETHOD.

  METHOD zif_aig_regra~avaliar.
    IF io_contexto->momento = momento( ) AND io_contexto->vale( id( ) ) = abap_true.
      aplicar( io_contexto ).
    ENDIF.
  ENDMETHOD.
ENDCLASS.

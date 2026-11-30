CLASS zcl_aig_cat_prova DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Categorias de dado (AI Governance), 25/11/2026: a prova da classificadora numa amostra de verdade do SAP (F9).
* Cada objeto tem a categoria esperada; a classificadora acha a dela pelos criterios, sem lista de tabelas.
* A coluna "pelo primeiro criterio" e a conta ingenua (o primeiro criterio na ordem ganha): mostra onde ela erra
* e por que a classificadora decide pela prioridade.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    TYPES: BEGIN OF ty_linha,
             objeto   TYPE string,
             esperada TYPE string,
             veio     TYPE string,
             ingenua  TYPE string,
             tipo     TYPE string,
             frase    TYPE string,
             ok       TYPE abap_bool,
           END OF ty_linha,
           ty_t_linha TYPE STANDARD TABLE OF ty_linha WITH EMPTY KEY.
    "! A amostra: o objeto e a categoria esperada
    CLASS-METHODS amostra RETURNING VALUE(rt) TYPE ty_t_linha.
    CLASS-METHODS rodar RETURNING VALUE(rt) TYPE ty_t_linha.
ENDCLASS.

CLASS zcl_aig_cat_prova IMPLEMENTATION.
  METHOD amostra.
    rt = VALUE #(
      ( objeto = `PA0008` esperada = `RH` )
      ( objeto = `PCL2` esperada = `RH` )
      ( objeto = `HRP1001` esperada = `RH` )
      ( objeto = `BSEG` esperada = `CONTABIL` )
      ( objeto = `ACDOCA` esperada = `CONTABIL` )
      ( objeto = `BKPF` esperada = `CONTABIL` )
      ( objeto = `BUT0BK` esperada = `PAGAMENTO` )
      ( objeto = `REGUH` esperada = `PAGAMENTO` )
      ( objeto = `LFBK` esperada = `PAGAMENTO` )
      ( objeto = `KNBK` esperada = `PAGAMENTO` )
      ( objeto = `BNKA` esperada = `PAGAMENTO` )
      ( objeto = `USR02` esperada = `CREDENCIAL` )
      ( objeto = `RSECTAB` esperada = `CREDENCIAL` )
      ( objeto = `KNA1` esperada = `CADASTRO` )
      ( objeto = `LFA1` esperada = `CADASTRO` )
      ( objeto = `MARA` esperada = `CADASTRO` )
      ( objeto = `MAKT` esperada = `CADASTRO` )
      ( objeto = `T001` esperada = `CODIGO` )
      ( objeto = `T001W` esperada = `CODIGO` )
      ( objeto = `VBAK` esperada = `COMERCIAL` )
      ( objeto = `VBAP` esperada = `COMERCIAL` )
      ( objeto = `E070` esperada = `TECNICO` )
      ( objeto = `ZHLB1` esperada = `PAGAMENTO` )
      ( objeto = `ZAIG_CHAMADA` esperada = `TECNICO` )
      ( objeto = `ZAIG_AG_CHAVE` esperada = `CREDENCIAL` )
      ( objeto = `ZCL_AIG_PORTA` esperada = `CODIGO` )
      ( objeto = `I_EMPLOYEE` esperada = `RH` )
      ( objeto = `I_EMPLOYEEPAYMENT` esperada = `RH` )
      ( objeto = `I_JOURNALENTRYITEM` esperada = `CONTABIL` )
      ( objeto = `I_SUPPLIERBANKDETAILS` esperada = `PAGAMENTO` ) ).
  ENDMETHOD.

  METHOD rodar.
    rt = amostra( ).
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<l>).
      DATA(ls) = zcl_aig_categoria=>classificar( <l>-objeto ).
      <l>-veio    = ls-categoria.
      <l>-ingenua = ls-ingenua.
      <l>-tipo    = ls-tipo.
      <l>-frase   = ls-frase.
      <l>-ok      = xsdbool( ls-categoria = <l>-esperada ).
    ENDLOOP.
  ENDMETHOD.

  METHOD if_oo_adt_classrun~main.
    DATA lv_ok TYPE i.
    DATA lv_ing TYPE i.
    out->write( |Categorias de dado, a amostra: { sy-datum DATE = ISO } { sy-uzeit TIME = ISO } (sistema { sy-sysid })| ).
    DATA(lt) = rodar( ).
    LOOP AT lt INTO DATA(ls).
      IF ls-ok = abap_true.
        lv_ok = lv_ok + 1.
      ENDIF.
      IF ls-ingenua = ls-esperada.
        lv_ing = lv_ing + 1.
      ENDIF.
      out->write( |{ COND string( WHEN ls-ok = abap_true THEN `OK    ` ELSE `ERRADA` ) } { ls-objeto } ({ ls-tipo }): | &&
                  |esperada { ls-esperada }, veio { ls-veio }; pelo primeiro critério { ls-ingenua }. { ls-frase }| ).
    ENDLOOP.
    out->write( |{ lv_ok } de { lines( lt ) } na categoria certa. Pelo primeiro critério que casa (a conta ingênua): { lv_ing } de { lines( lt ) }.| ).
  ENDMETHOD.
ENDCLASS.

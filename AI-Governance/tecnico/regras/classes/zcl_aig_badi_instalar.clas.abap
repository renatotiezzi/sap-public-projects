CLASS zcl_aig_badi_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* O motor de regras por BAdI (AI Governance), 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md, "O motor por BAdI").
* Cria pela API do Enhancement Framework da propria SAP (CL_ENH_FACTORY, a mesma da SE18 e da SE19):
*   1. o enhancement spot ZAIG_REGRAS com o BAdI ZAIG_BADI_REGRA (interface ZIF_AIG_REGRA, uso multiplo, sem
*      filtro, sem contexto);
*   2. a implementacao do produto ZAIG_REGRAS_PRODUTO: uma implementacao de BAdI por regra (ZAIG_REGRA_P01...,
*      a classe ZCL_AIG_REGRA_P01...) e a das regras da empresa (ZAIG_REGRA_EMPRESA);
*   3. a implementacao de exemplo do cliente ZAIG_REGRAS_CLIENTE (a ZCL_AIG_REGRA_EXEMPLO, a C01): o que um
*      cliente faria na SE19 para ter uma regra dele, sem mexer no nosso codigo.
* Tudo no pacote ZAIG, na ordem S4HK914348, e sobe por transporte. Pode rodar de novo: cada passo so age se faltar.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_spot     TYPE enhspotname VALUE 'ZAIG_REGRAS',
               c_badi     TYPE enhbadiid VALUE 'ZAIG_BADI_REGRA',
               c_intf     TYPE seoclsname VALUE 'ZIF_AIG_REGRA',
               c_produto  TYPE enhname VALUE 'ZAIG_REGRAS_PRODUTO',
               c_cliente  TYPE enhname VALUE 'ZAIG_REGRAS_CLIENTE',
               c_pacote   TYPE devclass VALUE 'ZAIG',
               c_ordem    TYPE trkorr VALUE 'S4HK914348'.
    TYPES: BEGIN OF ty_impl,
             nome   TYPE enh_badi_impl,
             classe TYPE seoclsname,
             texto  TYPE string,
           END OF ty_impl,
           ty_t_impl TYPE STANDARD TABLE OF ty_impl WITH EMPTY KEY.
    CLASS-METHODS do_produto
      RETURNING VALUE(rt) TYPE ty_t_impl.
  PRIVATE SECTION.
    "! Poe o objeto na ordem (RS_CORR_INSERT sem dialogo); devolve se deu certo
    METHODS ordem
      IMPORTING out      TYPE REF TO if_oo_adt_classrun_out
                iv_tipo  TYPE trobjtype
                iv_nome  TYPE sobj_name
      RETURNING VALUE(rv) TYPE abap_bool.
    METHODS spot
      IMPORTING out TYPE REF TO if_oo_adt_classrun_out.
    METHODS implementacao
      IMPORTING out      TYPE REF TO if_oo_adt_classrun_out
                iv_enh   TYPE enhname
                iv_texto TYPE string
                it_impl  TYPE ty_t_impl.
ENDCLASS.

CLASS zcl_aig_badi_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    spot( out ).
    implementacao( out = out iv_enh = c_produto iv_texto = `AI Governance: as regras do produto`
                   it_impl = do_produto( ) ).
    implementacao( out = out iv_enh = c_cliente iv_texto = `AI Governance: exemplo de regra do cliente`
                   it_impl = VALUE #( ( nome = 'ZAIG_REGRA_C01' classe = 'ZCL_CLI_RG_PEDIDO_FDS'
                                        texto = `C01 Pedido de venda no fim de semana (exemplo do cliente)` )
                                      ( nome = 'ZAIG_REGRA_C99' classe = 'ZCL_AIG_REGRA_EXEMPLO'
                                        texto = `C99 Exemplo de regra que dá erro (teste)` ) ) ).
  ENDMETHOD.

  METHOD do_produto.
    rt = VALUE #(
      ( nome = 'ZAIG_REGRA_P01' classe = 'ZCL_AIG_REGRA_P01' texto = `P01 Só entra IA cadastrada, com dono e na validade` )
      ( nome = 'ZAIG_REGRA_P02' classe = 'ZCL_AIG_REGRA_P02' texto = `P02 Cada IA com o seu usuário técnico` )
      ( nome = 'ZAIG_REGRA_P03' classe = 'ZCL_AIG_REGRA_P03' texto = `P03 Validade de no máximo 12 meses` )
      ( nome = 'ZAIG_REGRA_P04' classe = 'ZCL_AIG_REGRA_P04' texto = `P04 IA não entra em produção sem liberação` )
      ( nome = 'ZAIG_REGRA_P05' classe = 'ZCL_AIG_REGRA_P05' texto = `P05 Em produção, só no horário comercial` )
      ( nome = 'ZAIG_REGRA_P06' classe = 'ZCL_AIG_REGRA_P06' texto = `P06 Senha, credencial e segredo nunca saem` )
      ( nome = 'ZAIG_REGRA_P07' classe = 'ZCL_AIG_REGRA_P07' texto = `P07 CPF e CNPJ saem escondidos` )
      ( nome = 'ZAIG_REGRA_P08' classe = 'ZCL_AIG_REGRA_P08' texto = `P08 Dado de RH e salário nunca sai` )
      ( nome = 'ZAIG_REGRA_P09' classe = 'ZCL_AIG_REGRA_P09' texto = `P09 Dado bancário nunca sai` )
      ( nome = 'ZAIG_REGRA_P10' classe = 'ZCL_AIG_REGRA_P10' texto = `P10 Lançamento contábil só com liberação` )
      ( nome = 'ZAIG_REGRA_P11' classe = 'ZCL_AIG_REGRA_P11' texto = `P11 Teto de linhas por chamada` )
      ( nome = 'ZAIG_REGRA_P12' classe = 'ZCL_AIG_REGRA_P12' texto = `P12 E-mail e telefone saem escondidos` )
      ( nome = 'ZAIG_REGRA_P16' classe = 'ZCL_AIG_REGRA_P16' texto = `P16 Teto de chamadas por dia e por hora` )
      ( nome = 'ZAIG_REGRA_P17' classe = 'ZCL_AIG_REGRA_P17' texto = `P17 Fora do expediente, só com liberação` )
      ( nome = 'ZAIG_REGRA_P18' classe = 'ZCL_AIG_REGRA_P18' texto = `P18 Quem insiste é suspenso` )
      ( nome = 'ZAIG_REGRA_EMPRESA' classe = 'ZCL_AIG_REGRA_EMPRESA' texto = `As regras criadas pela empresa na tela (E01...)` ) ).
  ENDMETHOD.

  METHOD ordem.
    DATA lv_ordem  TYPE trkorr.
    DATA lv_pacote TYPE devclass.
    lv_ordem  = c_ordem.
    lv_pacote = c_pacote.
    CALL FUNCTION 'RS_CORR_INSERT'
      EXPORTING
        object              = iv_nome
        object_class        = iv_tipo
        mode                = 'INSERT'
        global_lock         = 'X'
        devclass            = lv_pacote
        korrnum             = lv_ordem
        master_language     = sy-langu
        suppress_dialog     = 'X'
      IMPORTING
        korrnum             = lv_ordem
      EXCEPTIONS
        cancelled           = 1
        permission_failure  = 2
        unknown_objectclass = 3
        OTHERS              = 4.
    IF sy-subrc = 0.
      out->write( |   { iv_tipo } { iv_nome } na ordem { lv_ordem }| ).
      rv = abap_true.
    ELSE.
      MESSAGE ID sy-msgid TYPE 'S' NUMBER sy-msgno WITH sy-msgv1 sy-msgv2 sy-msgv3 sy-msgv4 INTO DATA(lv_msg).
      out->write( |   ERRO ao pôr { iv_tipo } { iv_nome } na ordem { c_ordem } (sy-subrc { sy-subrc }): { lv_msg }| ).
    ENDIF.
  ENDMETHOD.

  METHOD spot.
    DATA lo_spot TYPE REF TO if_enh_spot_tool.
    DATA lv_ordem  TYPE trkorr.
    DATA lv_pacote TYPE devclass.
    SELECT SINGLE enhspotname FROM badi_spot WHERE badi_name = @c_badi INTO @DATA(lv_tem).
    IF sy-subrc = 0.
      out->write( |1. o spot { c_spot } com o BAdI { c_badi } ja existe| ).
      RETURN.
    ENDIF.
    lv_ordem  = c_ordem.
    lv_pacote = c_pacote.
    " A ordem primeiro, sem dialogo: a fabrica acha o objeto ja na ordem e nao pergunta nada
    IF ordem( out = out iv_tipo = 'ENHS' iv_nome = CONV #( c_spot ) ) = abap_false.
      RETURN.
    ENDIF.
    TRY.
        cl_enh_factory=>create_enhancement_spot(
          EXPORTING spot_name = c_spot tooltype = cl_enh_tool_badi_def=>tooltype dark = abap_true
          IMPORTING spot = lo_spot
          CHANGING  trkorr = lv_ordem devclass = lv_pacote ).
        DATA(lo_def) = CAST cl_enh_tool_badi_def( lo_spot ).
        lo_def->add_badi_def( VALUE #( badi_name = c_badi interface_name = c_intf single_use = ' ' context_mode = 'N'
                                       badi_shorttext = `AI Governance: uma regra de governança de IA` ) ).
        lo_spot->if_enh_object~save( EXPORTING run_dark = abap_true CHANGING trkorr = lv_ordem devclass = lv_pacote ).
        lo_spot->if_enh_object~activate( EXPORTING run_dark = abap_true CHANGING trkorr = lv_ordem devclass = lv_pacote ).
        lo_spot->if_enh_object~unlock( ).
        out->write( |1. criado o spot { c_spot } com o BAdI { c_badi } (interface { c_intf }), na ordem { lv_ordem }| ).
      CATCH cx_enh_root INTO DATA(lx).
        out->write( |1. ERRO no spot { c_spot }: { lx->get_text( ) }| ).
        IF lo_spot IS BOUND.
          TRY.
              lo_spot->if_enh_object~unlock( ).
            CATCH cx_enh_root.
          ENDTRY.
        ENDIF.
    ENDTRY.
  ENDMETHOD.

  METHOD implementacao.
    DATA lo_enh   TYPE REF TO if_enh_tool.
    DATA lv_ordem  TYPE trkorr.
    DATA lv_pacote TYPE devclass.
    lv_ordem  = c_ordem.
    lv_pacote = c_pacote.
    " So as classes que ja existem (a do exemplo pode ainda nao ter sido criada)
    DATA(lt_impl) = it_impl.
    LOOP AT lt_impl INTO DATA(ls_c).
      SELECT SINGLE clsname FROM seoclass WHERE clsname = @ls_c-classe INTO @DATA(lv_cls).
      IF sy-subrc <> 0.
        out->write( |   (a classe { ls_c-classe } nao existe ainda: { ls_c-nome } fica para depois)| ).
        DELETE lt_impl.
      ENDIF.
    ENDLOOP.
    IF lt_impl IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        SELECT SINGLE enhname FROM enhheader WHERE enhname = @iv_enh INTO @DATA(lv_existe).
        IF sy-subrc = 0.
          lo_enh = cl_enh_factory=>get_enhancement( enhancement_id = iv_enh lock = abap_true run_dark = abap_true ).
        ELSE.
          IF ordem( out = out iv_tipo = 'ENHO' iv_nome = CONV #( iv_enh ) ) = abap_false.
            RETURN.
          ENDIF.
          cl_enh_factory=>create_enhancement(
            EXPORTING enhname = iv_enh enhtype = cl_abstract_enh_tool_redef=>credefinition
                      enhtooltype = cl_enh_tool_badi_impl=>tooltype dark = abap_true
            IMPORTING enhancement = lo_enh
            CHANGING  trkorr = lv_ordem devclass = lv_pacote ).
        ENDIF.
        DATA(lo_impl) = CAST cl_enh_tool_badi_impl( lo_enh ).
        IF lo_impl->get_spot_name( ) IS INITIAL.
          lo_impl->set_spot_name( c_spot ).
        ENDIF.
        DATA(lt_tem) = lo_impl->get_implementations( version = 'I' ).
        IF lt_tem IS INITIAL.
          lt_tem = lo_impl->get_implementations( ).
        ENDIF.
        DATA(lv_novas) = 0.
        LOOP AT lt_impl INTO DATA(ls).
          IF line_exists( lt_tem[ impl_name = ls-nome ] ).
            CONTINUE.
          ENDIF.
          lo_impl->add_implementation( VALUE #( spot_name = c_spot badi_name = c_badi impl_name = ls-nome
                                                impl_class = ls-classe active = abap_true
                                                impl_shorttext = ls-texto ) ).
          lv_novas = lv_novas + 1.
        ENDLOOP.
        lo_enh->if_enh_object~save( EXPORTING run_dark = abap_true CHANGING trkorr = lv_ordem devclass = lv_pacote ).
        lo_enh->if_enh_object~activate( EXPORTING run_dark = abap_true CHANGING trkorr = lv_ordem devclass = lv_pacote ).
        lo_enh->if_enh_object~unlock( ).
        out->write( |2. { iv_enh }: { lv_novas } implementacao(oes) nova(s), { lines( lt_tem ) } ja havia; ativa, na ordem { lv_ordem }| ).
      CATCH cx_enh_root INTO DATA(lx).
        out->write( |2. ERRO em { iv_enh }: { lx->get_text( ) }| ).
        IF lo_enh IS BOUND.
          TRY.
              lo_enh->if_enh_object~unlock( ).
            CATCH cx_enh_root.
          ENDTRY.
        ENDIF.
    ENDTRY.
    SELECT badi_impl, class_name FROM badi_impl WHERE enhname = @iv_enh INTO TABLE @DATA(lt_rt).
    out->write( |   no runtime (BADI_IMPL): { lines( lt_rt ) } implementacao(oes) de { iv_enh }| ).
  ENDMETHOD.
ENDCLASS.

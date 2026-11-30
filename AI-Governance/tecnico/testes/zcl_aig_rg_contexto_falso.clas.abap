"! @testing ZIF_AIG_RG_CONTEXTO
CLASS zcl_aig_rg_contexto_falso DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING.
* O contexto falso das regras (AI Governance), 25/11/2026 (funcional/EF_MOTOR_DE_REGRAS.md, RF05 e CA03): implementa
* a ZIF_AIG_RG_CONTEXTO com tudo dado pelo teste (a IA, o alvo, a categoria, as funcoes, o dia, a hora, a resposta)
* e o historico respondido pelo teste (as chamadas, as barradas, as IAs do mesmo usuario, o tipo do usuario). Nada
* le o banco: e a prova de que a regra so le pelo contexto (RF04).
  PUBLIC SECTION.
    INTERFACES zif_aig_rg_contexto.
    ALIASES: achados FOR zif_aig_rg_contexto~achados.
    DATA mv_chamadas_hoje TYPE i.
    DATA mv_chamadas_hora TYPE i.
    DATA mv_barradas      TYPE i.
    DATA mv_ias_usuario   TYPE i VALUE 1.
    DATA mv_tipo_usuario  TYPE string VALUE `B`.
    DATA mt_usadas_hoje   TYPE string_table.
    DATA mt_isentas       TYPE string_table.
    DATA mt_regras        TYPE zif_aig_rg_contexto=>ty_t_estado.
    METHODS constructor
      IMPORTING iv_momento   TYPE c DEFAULT zif_aig_rg_contexto=>c_antes
                it_regras    TYPE zif_aig_rg_contexto=>ty_t_estado
                is_agente    TYPE zaig_agente OPTIONAL
                is_perfil    TYPE zaig_perfil OPTIONAL
                iv_ferramenta TYPE clike DEFAULT `sap_ler_tabela`
                iv_alvo      TYPE clike OPTIONAL
                iv_categoria TYPE clike OPTIONAL
                iv_frase     TYPE clike OPTIONAL
                it_funcoes   TYPE string_table OPTIONAL
                iv_sistema   TYPE clike DEFAULT `DEV`
                iv_dia       TYPE d DEFAULT sy-datum
                iv_hora      TYPE t DEFAULT sy-uzeit
                iv_linhas    TYPE i OPTIONAL
                iv_resposta  TYPE string OPTIONAL
                is_registro  TYPE zaig_chamada OPTIONAL.
    "! Uma regra ligada, para o teste
    CLASS-METHODS ligada
      IMPORTING iv_id     TYPE zaig_regra-regra_id
                iv_efeito TYPE c DEFAULT zif_aig_rg_contexto=>c_barrar
                iv_params TYPE string OPTIONAL
                iv_funcao TYPE string OPTIONAL
      RETURNING VALUE(rt) TYPE zif_aig_rg_contexto=>ty_t_estado.
ENDCLASS.

CLASS zcl_aig_rg_contexto_falso IMPLEMENTATION.
  METHOD constructor.
    zif_aig_rg_contexto~momento    = iv_momento.
    zif_aig_rg_contexto~agente     = is_agente.
    zif_aig_rg_contexto~perfil     = is_perfil.
    zif_aig_rg_contexto~ferramenta = iv_ferramenta.
    zif_aig_rg_contexto~alvo       = to_upper( iv_alvo ).
    zif_aig_rg_contexto~categoria  = iv_categoria.
    zif_aig_rg_contexto~frase      = iv_frase.
    zif_aig_rg_contexto~funcoes    = it_funcoes.
    zif_aig_rg_contexto~sistema    = iv_sistema.
    zif_aig_rg_contexto~dia        = iv_dia.
    zif_aig_rg_contexto~hora       = iv_hora.
    zif_aig_rg_contexto~linhas     = iv_linhas.
    zif_aig_rg_contexto~resposta   = iv_resposta.
    zif_aig_rg_contexto~registro   = is_registro.
    IF iv_alvo IS NOT INITIAL.
      zif_aig_rg_contexto~objetos = VALUE #( ( nome = to_upper( iv_alvo ) categoria = iv_categoria frase = iv_frase ) ).
    ENDIF.
    mt_regras = it_regras.
  ENDMETHOD.

  METHOD ligada.
    rt = VALUE #( ( id = iv_id titulo = |Titulo { iv_id }| efeito = iv_efeito funcao = iv_funcao
                    params = zcl_aig_regras=>ler_params( iv_params ) ) ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~vale.
    rv = xsdbool( line_exists( mt_regras[ id = CONV zaig_regra-regra_id( iv_regra ) ] )
                  AND NOT line_exists( mt_isentas[ table_line = CONV string( iv_regra ) ] ) ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~regra.
    rs = VALUE #( mt_regras[ id = CONV zaig_regra-regra_id( iv_regra ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~par.
    DATA(ls_r) = zif_aig_rg_contexto~regra( iv_regra ).
    rv = VALUE #( ls_r-params[ nome = to_upper( CONV string( iv_nome ) ) ]-valor OPTIONAL ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~regras.
    rt = mt_regras.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~exerce.
    rv = xsdbool( line_exists( zif_aig_rg_contexto~funcoes[ table_line = CONV string( iv_funcao ) ] ) ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~chamadas.
    rv = COND #( WHEN iv_segundos <= 0 THEN mv_chamadas_hoje ELSE mv_chamadas_hora ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~barradas.
    rv = mv_barradas.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~usou_hoje.
    rv = xsdbool( line_exists( mt_usadas_hoje[ table_line = CONV string( iv_funcao ) ] ) ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~ias_do_usuario.
    rv = mv_ias_usuario.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~tipo_do_usuario.
    rv = mv_tipo_usuario.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~titulo_da_funcao.
    rv = |Funcao { iv_funcao }|.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~trechos.
    FIND ALL OCCURRENCES OF PCRE iv_pcre IN zif_aig_rg_contexto~resposta RESULTS DATA(lt).
    LOOP AT lt INTO DATA(ls).
      DATA(lv_trecho) = substring( val = zif_aig_rg_contexto~resposta off = ls-offset len = ls-length ).
      APPEND VALUE #( offset = ls-offset length = ls-length
                      mascara = replace( val = lv_trecho pcre = `[A-Za-z0-9]` with = `*` occ = 0 ) ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~achou.
    IF zif_aig_rg_contexto~vale( iv_regra ) = abap_false.
      RETURN.
    ENDIF.
    DATA(ls_r) = zif_aig_rg_contexto~regra( iv_regra ).
    IF zif_aig_rg_contexto~momento = zif_aig_rg_contexto=>c_antes AND ls_r-efeito = zif_aig_rg_contexto=>c_esconder.
      RETURN.
    ENDIF.
    " Como o contexto do produto: sem objetos, vale o alvo da chamada
    DATA(lt_obj) = it_objetos.
    IF lt_obj IS INITIAL AND zif_aig_rg_contexto~alvo IS NOT INITIAL.
      lt_obj = VALUE #( ( zif_aig_rg_contexto~alvo ) ).
    ENDIF.
    APPEND VALUE #( regra = ls_r-id versao = iv_versao efeito = ls_r-efeito qtd = iv_qtd objetos = lt_obj
                    trechos = it_trechos
                    texto = COND #( WHEN iv_inteiro = abap_true THEN iv_texto ELSE |{ ls_r-id } { ls_r-titulo }: { iv_texto }| ) )
           TO achados.
  ENDMETHOD.
ENDCLASS.

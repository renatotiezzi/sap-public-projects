CLASS zcl_aig_rg_contexto DEFINITION PUBLIC FINAL CREATE PUBLIC.
* O contexto de uma regra (AI Governance), 25/11/2026: a implementacao do produto da ZIF_AIG_RG_CONTEXTO
* (funcional/EF_MOTOR_DE_REGRAS.md, RF04, RF05 e RF09). O motor (ZCL_AIG_REGRAS) monta um por momento da chamada
* e o passa a cada classe de regra (a ZIF_AIG_REGRA); a regra so le por ele. O historico (as chamadas, as barradas, as funcoes do
* dia, as IAs do mesmo usuario) e lido aqui, e nao na regra: e o que deixa o AVALIAR puro e o teste com dublê.
* Quem decide o efeito e o estado da regra na empresa (ZAIG_RG_EST) e a excecao (ZAIG_RG_EXC), nunca a classe.
* Os tipos e as constantes moram na interface; os nomes antigos daqui (zcl_aig_rg_contexto=>ty_...) seguem valendo.
  PUBLIC SECTION.
    INTERFACES zif_aig_rg_contexto.
    ALIASES: momento    FOR zif_aig_rg_contexto~momento,
             agente     FOR zif_aig_rg_contexto~agente,
             perfil     FOR zif_aig_rg_contexto~perfil,
             ferramenta FOR zif_aig_rg_contexto~ferramenta,
             alvo       FOR zif_aig_rg_contexto~alvo,
             objetos    FOR zif_aig_rg_contexto~objetos,
             categoria  FOR zif_aig_rg_contexto~categoria,
             frase      FOR zif_aig_rg_contexto~frase,
             funcoes    FOR zif_aig_rg_contexto~funcoes,
             sistema    FOR zif_aig_rg_contexto~sistema,
             dia        FOR zif_aig_rg_contexto~dia,
             hora       FOR zif_aig_rg_contexto~hora,
             linhas     FOR zif_aig_rg_contexto~linhas,
             resposta   FOR zif_aig_rg_contexto~resposta,
             registro   FOR zif_aig_rg_contexto~registro,
             achados    FOR zif_aig_rg_contexto~achados,
             vale       FOR zif_aig_rg_contexto~vale,
             regra      FOR zif_aig_rg_contexto~regra,
             par        FOR zif_aig_rg_contexto~par,
             regras     FOR zif_aig_rg_contexto~regras,
             exerce     FOR zif_aig_rg_contexto~exerce,
             chamadas   FOR zif_aig_rg_contexto~chamadas,
             barradas   FOR zif_aig_rg_contexto~barradas,
             usou_hoje  FOR zif_aig_rg_contexto~usou_hoje,
             trechos    FOR zif_aig_rg_contexto~trechos,
             achou      FOR zif_aig_rg_contexto~achou.
    CONSTANTS: c_antes     TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_antes,
               c_depois    TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_depois,
               c_registro  TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_registro,
               c_barrar    TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_barrar,
               c_alertar   TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_alertar,
               c_esconder  TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_esconder,
               c_suspender TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_suspender,
               c_observar  TYPE c LENGTH 1 VALUE zif_aig_rg_contexto=>c_observar.
    TYPES: ty_par          TYPE zif_aig_rg_contexto=>ty_par,
           ty_t_par        TYPE zif_aig_rg_contexto=>ty_t_par,
           ty_estado       TYPE zif_aig_rg_contexto=>ty_estado,
           ty_t_estado     TYPE zif_aig_rg_contexto=>ty_t_estado,
           ty_trecho       TYPE zif_aig_rg_contexto=>ty_trecho,
           ty_t_trecho     TYPE zif_aig_rg_contexto=>ty_t_trecho,
           ty_achado       TYPE zif_aig_rg_contexto=>ty_achado,
           ty_t_achado     TYPE zif_aig_rg_contexto=>ty_t_achado,
           ty_objeto       TYPE zif_aig_rg_contexto=>ty_objeto,
           ty_t_objeto     TYPE zif_aig_rg_contexto=>ty_t_objeto,
           ty_parametro    TYPE zif_aig_rg_contexto=>ty_parametro,
           ty_t_parametro  TYPE zif_aig_rg_contexto=>ty_t_parametro,
           ty_descricao    TYPE zif_aig_rg_contexto=>ty_descricao,
           ty_t_descricao  TYPE zif_aig_rg_contexto=>ty_t_descricao.

    METHODS constructor
      IMPORTING iv_momento    TYPE c
                it_regras     TYPE ty_t_estado
                is_agente     TYPE zaig_agente OPTIONAL
                is_perfil     TYPE zaig_perfil OPTIONAL
                iv_ferramenta TYPE clike OPTIONAL
                iv_alvo       TYPE clike OPTIONAL
                iv_linhas     TYPE i OPTIONAL
                iv_resposta   TYPE string OPTIONAL
                is_registro   TYPE zaig_chamada OPTIONAL
                iv_categoria  TYPE clike OPTIONAL
                iv_dia        TYPE d OPTIONAL
                iv_hora       TYPE t OPTIONAL.
    "! A regra do cliente deu erro (RF08): o motor registra o achado "deu erro", que alerta e nunca barra
    METHODS erro
      IMPORTING iv_regra TYPE clike
                iv_texto TYPE string.
    "! Esquece os achados (o motor refaz o AVALIAR de cada regra, uma a uma, quando uma deu erro)
    METHODS limpar.
    "! Agora esta dentro da faixa de horario? (de > ate atravessa a meia-noite; as duas vazias = sempre)
    CLASS-METHODS dentro
      IMPORTING iv_de     TYPE t
                iv_ate    TYPE t
                iv_agora  TYPE t OPTIONAL
      RETURNING VALUE(rv) TYPE abap_bool.
    "! "20h00"
    CLASS-METHODS hhmm
      IMPORTING iv        TYPE t
      RETURNING VALUE(rv) TYPE string.
    "! O nome esta na lista "A,B,C*"?
    CLASS-METHODS na_lista
      IMPORTING iv_nome   TYPE clike
                iv_lista  TYPE clike
      RETURNING VALUE(rv) TYPE abap_bool.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_isencao,
             id     TYPE zaig_regra-regra_id,
             isenta TYPE abap_bool,
           END OF ty_isencao.
    DATA mt_regras  TYPE ty_t_estado.
    DATA mt_isencao TYPE HASHED TABLE OF ty_isencao WITH UNIQUE KEY id.
    CLASS-DATA gt_descr TYPE ty_t_descricao.
    CLASS-DATA gv_descr TYPE abap_bool.
    METHODS descricao_da_classe
      IMPORTING iv_regra  TYPE clike
      RETURNING VALUE(rs) TYPE ty_descricao.
ENDCLASS.

CLASS zcl_aig_rg_contexto IMPLEMENTATION.
  METHOD constructor.
    momento    = iv_momento.
    mt_regras  = it_regras.
    agente     = is_agente.
    perfil     = is_perfil.
    ferramenta = iv_ferramenta.
    alvo       = to_upper( condense( CONV string( iv_alvo ) ) ).
    linhas     = iv_linhas.
    resposta   = iv_resposta.
    registro   = is_registro.
    dia        = COND #( WHEN iv_dia IS NOT INITIAL THEN iv_dia ELSE sy-datum ).
    hora       = COND #( WHEN iv_hora IS NOT INITIAL OR iv_dia IS NOT INITIAL THEN iv_hora ELSE sy-uzeit ).
    sistema    = zcl_aig_politica=>sistema_atual( ).
    IF momento <> c_antes.
      RETURN.
    ENDIF.
    " A categoria do alvo (pelo que o SAP sabe dele; a simulacao no historico traz a gravada) e as funcoes exercidas
    IF alvo IS NOT INITIAL AND alvo NA '*%'.
      IF iv_categoria IS SUPPLIED.
        categoria = iv_categoria.
      ELSE.
        DATA(ls_cat) = zcl_aig_categoria=>de( alvo ).
        categoria = ls_cat-categoria.
        frase     = ls_cat-frase.
      ENDIF.
      APPEND VALUE #( nome = alvo categoria = categoria frase = frase ) TO objetos.
    ENDIF.
    funcoes = zcl_aig_funcao=>exercidas( iv_ferramenta = ferramenta iv_categoria = categoria
                                         iv_linhas = linhas iv_sistema = sistema ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~vale.
    DATA(lv_id) = CONV zaig_regra-regra_id( iv_regra ).
    IF NOT line_exists( mt_regras[ id = lv_id ] ).
      RETURN.
    ENDIF.
    READ TABLE mt_isencao INTO DATA(ls_i) WITH TABLE KEY id = lv_id.
    IF sy-subrc <> 0.
      ls_i-id = lv_id.
      IF agente-agente_id IS NOT INITIAL.
        " O silencio (tipo S, EF dos oito objetos) nao isenta: a regra vale, o achado fica, so o caso nao abre
        SELECT SINGLE valido_ate FROM zaig_rg_exc WHERE regra_id = @lv_id AND agente_id = @agente-agente_id AND tipo <> 'S'
          INTO @DATA(lv_ate).
        ls_i-isenta = xsdbool( sy-subrc = 0 AND ( lv_ate IS INITIAL OR lv_ate >= sy-datum ) ).
      ENDIF.
      INSERT ls_i INTO TABLE mt_isencao.
    ENDIF.
    rv = xsdbool( ls_i-isenta = abap_false ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~regra.
    rs = VALUE #( mt_regras[ id = CONV zaig_regra-regra_id( iv_regra ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~par.
    DATA(ls_r) = regra( iv_regra ).
    rv = VALUE #( ls_r-params[ nome = to_upper( condense( CONV string( iv_nome ) ) ) ]-valor OPTIONAL ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~regras.
    rt = mt_regras.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~exerce.
    rv = xsdbool( line_exists( funcoes[ table_line = condense( CONV string( iv_funcao ) ) ] ) ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~chamadas.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    IF iv_segundos <= 0.
      SELECT COUNT(*) FROM zaig_chamada
        WHERE agente_id = @agente-agente_id AND dia = @dia AND metodo = 'tools/call' AND resultado = 'P'
        INTO @rv.
    ELSE.
      DATA(lv_desde) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = iv_segundos ).
      SELECT COUNT(*) FROM zaig_chamada
        WHERE agente_id = @agente-agente_id AND carimbo >= @lv_desde AND metodo = 'tools/call' AND resultado = 'P'
        INTO @rv.
    ENDIF.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~barradas.
    DATA(lv_ag) = COND #( WHEN agente-agente_id IS NOT INITIAL THEN agente-agente_id ELSE registro-agente_id ).
    SELECT COUNT(*) FROM zaig_chamada
      WHERE agente_id = @lv_ag AND resultado = 'B' AND carimbo >= @iv_desde
      INTO @rv.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~usou_hoje.
    rv = zcl_aig_funcao=>usou_hoje( iv_agente = agente-agente_id iv_funcao = iv_funcao ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~ias_do_usuario.
    SELECT COUNT(*) FROM zaig_agente WHERE usuario = @agente-usuario INTO @rv.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~tipo_do_usuario.
    SELECT SINGLE ustyp FROM usr02 WHERE bname = @agente-usuario INTO @DATA(lv_tipo).
    rv = lv_tipo.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~titulo_da_funcao.
    rv = zcl_aig_funcao=>titulo( iv_funcao ).
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~trechos.
    FIND ALL OCCURRENCES OF PCRE iv_pcre IN resposta RESULTS DATA(lt).
    LOOP AT lt INTO DATA(ls).
      DATA(lv_trecho) = substring( val = resposta off = ls-offset len = ls-length ).
      APPEND VALUE #( offset = ls-offset length = ls-length
                      mascara = replace( val = lv_trecho pcre = `[A-Za-z0-9]` with = `*` occ = 0 ) ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD zif_aig_rg_contexto~achou.
    IF vale( iv_regra ) = abap_false.
      RETURN.  " desligada, ou a IA tem excecao: a regra nao conta
    ENDIF.
    DATA(ls_r) = regra( iv_regra ).
    IF momento = c_antes AND ls_r-efeito = c_esconder.
      RETURN.  " esconder e depois da ferramenta
    ENDIF.
    DATA(lv_titulo) = ls_r-titulo.
    DATA(lv_versao) = iv_versao.
    IF lv_titulo IS INITIAL OR lv_versao IS INITIAL.
      DATA(ls_d) = descricao_da_classe( iv_regra ).
      lv_titulo = COND #( WHEN lv_titulo IS INITIAL THEN ls_d-titulo ELSE lv_titulo ).
      lv_versao = COND #( WHEN lv_versao IS INITIAL THEN nmax( val1 = ls_d-versao val2 = 1 ) ELSE lv_versao ).
    ENDIF.
    DATA(lt_obj) = it_objetos.
    IF lt_obj IS INITIAL AND alvo IS NOT INITIAL.
      lt_obj = VALUE #( ( alvo ) ).
    ENDIF.
    APPEND VALUE #( regra = ls_r-id versao = lv_versao efeito = ls_r-efeito qtd = iv_qtd objetos = lt_obj
                    trechos = it_trechos
                    texto = COND #( WHEN iv_inteiro = abap_true THEN iv_texto
                                    ELSE |{ ls_r-id } { lv_titulo }: { iv_texto }| ) ) TO achados.
  ENDMETHOD.

  METHOD erro.
    " Alerta sempre, mesmo que a regra esteja em barrar: a regra que falha nao barra (decisao de 10/11)
    APPEND VALUE #( regra = iv_regra efeito = c_alertar erro = abap_true qtd = 1
                    texto = |A regra { iv_regra } deu erro e não foi aplicada: { iv_texto }| ) TO achados.
  ENDMETHOD.

  METHOD limpar.
    CLEAR achados.
  ENDMETHOD.

  METHOD descricao_da_classe.
    " A regra do cliente nao esta no catalogo do produto: o titulo e a versao vem do DESCREVER dela (uma vez por
    " sessao). Chamada dinamica: o motor usa este contexto, e o contexto nao depende dele para ativar
    IF gv_descr = abap_false.
      gv_descr = abap_true.
      TRY.
          CALL METHOD ('ZCL_AIG_REGRAS')=>('DESCREVER') RECEIVING rt = gt_descr.
        CATCH cx_sy_dyn_call_error.
          CLEAR gt_descr.
      ENDTRY.
    ENDIF.
    rs = VALUE #( gt_descr[ id = CONV zaig_regra-regra_id( iv_regra ) ] OPTIONAL ).
  ENDMETHOD.

  METHOD dentro.
    DATA(lv_agora) = COND t( WHEN iv_agora IS SUPPLIED THEN iv_agora ELSE sy-uzeit ).
    IF iv_de IS INITIAL AND iv_ate IS INITIAL.
      rv = abap_true.
    ELSEIF iv_de <= iv_ate.
      rv = xsdbool( lv_agora >= iv_de AND lv_agora <= iv_ate ).
    ELSE.
      rv = xsdbool( lv_agora >= iv_de OR lv_agora <= iv_ate ).
    ENDIF.
  ENDMETHOD.

  METHOD hhmm.
    rv = |{ iv(2) }h{ iv+2(2) }|.
  ENDMETHOD.

  METHOD na_lista.
    rv = zcl_aig_ferramentas=>na_lista( iv_nome = iv_nome iv_lista = iv_lista ).
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_regras DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Regras de governanca (AI Governance), 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md): o motor das regras.
* A regra e deterministica e global: vale para toda IA, menos as excecoes nomeadas (ZAIG_RG_EXC, com validade).
* A porta (ZCL_AIG_PORTA) chama este motor POR CIMA do acesso de cada IA (as ferramentas e a lista do perfil),
* que continua valendo por baixo. As tabelas:
*   ZAIG_REGRA (o catalogo do produto) + ZAIG_RG_PAR (os parametros com o valor recomendado);
*   ZAIG_RG_EST (o estado na empresa: ligada, efeito, parametros, quem e quando);
*   ZAIG_RG_EMP (as regras criadas pela empresa, E01...); ZAIG_RG_EXC (as excecoes);
*   ZAIG_RG_RISCO (o alerta que nao barrou: um por dia, IA e regra, com o numero de vezes).
* Os efeitos: B barrar, A alertar (passa e vira risco), M esconder (mascara o campo), S alertar e suspender (P18).
* 25/11/2026, catalogo unico: os IDs da porta sao P01 a P18 (eram R01 a R18); as L sao do Raio-X e a F01 do
* ZCL_AIG_BLOQUEIO.
* 25/11/2026, o motor por classe (item 2 da docs/AUDITORIA_DE_PRODUTO.md; funcional/EF_MOTOR_DE_REGRAS.md 1.3):
* cada regra e uma classe Z que implementa a interface ZIF_AIG_REGRA. O produto entrega as P (uma classe por regra,
* ZCL_AIG_REGRA_P01...) e as da empresa (ZCL_AIG_REGRA_EMPRESA); o cliente escreve as dele, no namespace dele, sem
* mexer neste codigo (exemplo: ZCL_CLI_RG_PEDIDO_FDS). Sem BAdI nem enhancement, que servem para adaptar o
* standard (decisao de 25/11). O motor acha as regras pelo dicionario do proprio SAP (SEOMETAREL: as classes que
* implementam a interface e as subclasses delas, menos as abstratas e as de teste), monta o contexto
* (ZCL_AIG_RG_CONTEXTO), chama o AVALIAR de cada uma e aplica o efeito que a empresa escolheu.
* 25/11/2026, funcional/EF_MOTOR_DE_REGRAS.md: o efeito observar (RF06: registra, nao alerta nem barra); simular no
* historico (RF07); a regra que da erro nao derruba nem barra (RF08: refaz uma a uma e vira o achado "deu erro"); o
* as classes de regra lidas uma vez por chamada (RF12); a regra e pura (RF04): quem suspende a IA da P18 e este motor.
* 25/11/2026, o desempenho (item 10): as regras ligadas sao lidas uma vez por chamada (o ANTES le e guarda; o
* DEPOIS e o REGISTRAR da mesma chamada usam o guardado; o REGISTRAR solta no fim).
  PUBLIC SECTION.
    CONSTANTS: c_barrar    TYPE c LENGTH 1 VALUE 'B',
               c_alertar   TYPE c LENGTH 1 VALUE 'A',
               c_esconder  TYPE c LENGTH 1 VALUE 'M',
               c_suspender TYPE c LENGTH 1 VALUE 'S',
               c_observar  TYPE c LENGTH 1 VALUE 'O',
               c_motivo    TYPE string VALUE `REGRA_DE_GOVERNANCA`,
               c_interface TYPE seoclsname VALUE 'ZIF_AIG_REGRA'.
    TYPES: ty_par      TYPE zcl_aig_rg_contexto=>ty_par,
           ty_t_par    TYPE zcl_aig_rg_contexto=>ty_t_par,
           ty_regra    TYPE zcl_aig_rg_contexto=>ty_estado,
           ty_t_regra  TYPE zcl_aig_rg_contexto=>ty_t_estado,
           BEGIN OF ty_achado,
             regra   TYPE zaig_regra-regra_id,
             efeito  TYPE c LENGTH 1,
             texto   TYPE string,
             versao  TYPE i,
             qtd     TYPE i,
             objetos TYPE string_table,
           END OF ty_achado,
           ty_t_achado TYPE STANDARD TABLE OF ty_achado WITH EMPTY KEY,
           "! Simular no historico (RF07): o que a regra teria pegado
           BEGIN OF ty_pego,
             chamada_id TYPE sysuuid_x16,
             dia        TYPE d,
             hora       TYPE t,
             agente_id  TYPE zaig_agente-agente_id,
             ferramenta TYPE string,
             alvo       TYPE string,
             texto      TYPE string,
           END OF ty_pego,
           ty_t_pego TYPE STANDARD TABLE OF ty_pego WITH EMPTY KEY,
           BEGIN OF ty_simulacao,
             regra    TYPE zaig_regra-regra_id,
             dias     TYPE i,
             chamadas TYPE i,
             pegas    TYPE i,
             ias      TYPE i,
             depois   TYPE abap_bool,
             aviso    TYPE string,
             lista    TYPE ty_t_pego,
           END OF ty_simulacao.
    "! As regras ligadas agora (do catalogo, disponiveis, as da empresa e as do cliente por classe), com os
    "! parametros ja resolvidos
    CLASS-METHODS ligadas
      RETURNING VALUE(rt) TYPE ty_t_regra.
    "! As classes de regra: as que implementam a ZIF_AIG_REGRA e as subclasses delas, menos as abstratas e as de
    "! teste, pelo dicionario do SAP (SEOMETAREL e SEOCLASSDF). RF13 da EF do motor
    CLASS-METHODS classes
      RETURNING VALUE(rt) TYPE string_table.
    "! Todas as regras (as do produto e as do cliente), pelo DESCREVER de cada classe de regra
    CLASS-METHODS descrever
      RETURNING VALUE(rt) TYPE zcl_aig_rg_contexto=>ty_t_descricao.
    "! A IA tem excecao valida para a regra?
    CLASS-METHODS isenta
      IMPORTING iv_regra    TYPE clike
                iv_agente   TYPE clike
      RETURNING VALUE(rv)   TYPE abap_bool.
    "! Antes da ferramenta: a primeira regra que barra (es_barra) e os alertas que nao barram
    CLASS-METHODS antes
      IMPORTING is_agente     TYPE zaig_agente
                iv_ferramenta TYPE clike
                iv_alvo       TYPE clike
                iv_linhas     TYPE i OPTIONAL
      EXPORTING es_barra      TYPE ty_achado
                et_alertas    TYPE ty_t_achado
                ev_categoria  TYPE string.
    "! Depois da ferramenta: CPF e CNPJ (P07, junto com o campo cpf_cnpj do perfil), e-mail e telefone (P12) e as
    "! regras do cliente que olham a resposta
    CLASS-METHODS depois
      IMPORTING is_agente  TYPE zaig_agente
                is_perfil  TYPE zaig_perfil
      EXPORTING es_barra   TYPE ty_achado
                es_esconde TYPE ty_achado
                et_alertas TYPE ty_t_achado
      CHANGING  cv_texto   TYPE string.
    "! Grava os riscos (os alertas) de uma chamada ja registrada e, se ela foi barrada, aplica a P18
    CLASS-METHODS registrar
      IMPORTING is_reg     TYPE zaig_chamada
                it_alertas TYPE ty_t_achado.
    "! O ID da regra que uma recusa do acesso concretiza (so se a regra estiver ligada; P01 sempre)
    CLASS-METHODS regra_do_motivo
      IMPORTING iv_motivo  TYPE clike
                iv_agente  TYPE clike
      RETURNING VALUE(rv)  TYPE zaig_regra-regra_id.
    "! Esconde e-mail e telefone; devolve quantos achou
    CLASS-METHODS mascarar_contatos
      CHANGING  cv_texto      TYPE string
      RETURNING VALUE(rv_qtd) TYPE i.
    "! "CHAVE=valor;CHAVE=valor" em tabela, e de volta
    CLASS-METHODS ler_params
      IMPORTING iv        TYPE clike
      RETURNING VALUE(rt) TYPE ty_t_par.
    CLASS-METHODS juntar_params
      IMPORTING it        TYPE ty_t_par
      RETURNING VALUE(rv) TYPE string.
    "! Esquece as regras guardadas (a proxima leitura vai ao banco)
    CLASS-METHODS esquecer.
    "! Simular no historico (RF07): a regra rodada sobre as chamadas dos ultimos N dias, sem efeito e sem gravar.
    "! A regra do momento DEPOIS nao simula: a resposta nao e guardada.
    CLASS-METHODS simular_historico
      IMPORTING iv_regra  TYPE clike
                iv_dias   TYPE i DEFAULT 7
                iv_params TYPE clike OPTIONAL
      RETURNING VALUE(rs) TYPE ty_simulacao.
  PRIVATE SECTION.
    CLASS-DATA gt_cache    TYPE ty_t_regra.
    CLASS-DATA gv_cache    TYPE abap_bool.
    CLASS-DATA gv_cache_em TYPE timestampl.
    CLASS-DATA gt_regras   TYPE STANDARD TABLE OF REF TO zif_aig_regra WITH EMPTY KEY.
    "! Os achados em observar (CA07): ficam so no risco, nunca vao a porta, que marcaria a regra na chamada
    CLASS-DATA gt_observados TYPE ty_t_achado.
    CLASS-DATA gt_nomes    TYPE string_table.
    CLASS-DATA gv_regras   TYPE abap_bool.
    "! As classes de regra instanciadas, uma vez por sessao (RF12)
    CLASS-METHODS instancias.
    "! As ligadas guardadas nesta chamada, ou lidas agora
    CLASS-METHODS guardadas
      RETURNING VALUE(rt) TYPE ty_t_regra.
    "! Chama o AVALIAR de todas as classes de regra, cada uma isolada (RF08)
    CLASS-METHODS avaliar
      IMPORTING io TYPE REF TO zcl_aig_rg_contexto.
    "! Aplica os trechos (do fim para o comeco); os que encostam num trecho ja escondido nao contam
    CLASS-METHODS esconder
      IMPORTING it_trechos TYPE zcl_aig_rg_contexto=>ty_t_trecho
      CHANGING  cv_texto   TYPE string
                ct_usados  TYPE zcl_aig_rg_contexto=>ty_t_trecho
      RETURNING VALUE(rv)  TYPE i.
ENDCLASS.

CLASS zcl_aig_regras IMPLEMENTATION.
  METHOD ler_params.
    DATA lt TYPE string_table.
    SPLIT CONV string( iv ) AT `;` INTO TABLE lt.
    LOOP AT lt INTO DATA(lv).
      SPLIT lv AT `=` INTO DATA(lv_nome) DATA(lv_valor).
      lv_nome = to_upper( condense( lv_nome ) ).
      IF lv_nome IS NOT INITIAL.
        INSERT VALUE #( nome = lv_nome valor = condense( lv_valor ) ) INTO TABLE rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD juntar_params.
    LOOP AT it INTO DATA(ls).
      rv = rv && COND string( WHEN rv IS NOT INITIAL THEN `;` ) && ls-nome && `=` && ls-valor.
    ENDLOOP.
  ENDMETHOD.

  METHOD ligadas.
    SELECT r~regra_id, r~titulo, r~efeito_padrao, r~funcao, e~efeito, e~parametros
      FROM zaig_regra AS r INNER JOIN zaig_rg_est AS e ON e~regra_id = r~regra_id
      WHERE e~ligada = 'X' AND r~disponivel = 'X' AND ( r~vigia = 'P' OR r~vigia = ' ' )  " sem vigia = da porta
      INTO TABLE @DATA(lt_cat).
    SELECT p~regra_id, e~efeito, e~parametros, p~titulo, p~cond_ferram, p~cond_alvo, p~cond_sistema,
           p~cond_hora_de, p~cond_hora_ate, p~cond_volume, p~porque, p~criado_por, p~criado_em,
           p~funcao1, p~funcao2, p~cond_agente
      FROM zaig_rg_emp AS p INNER JOIN zaig_rg_est AS e ON e~regra_id = p~regra_id
      WHERE e~ligada = 'X'
      INTO TABLE @DATA(lt_emp).
    " A regra do cliente por classe: nao esta no catalogo nem na ZAIG_RG_EMP; o estado e o mesmo da tela
    SELECT e~regra_id, e~efeito, e~parametros FROM zaig_rg_est AS e
      WHERE e~ligada = 'X'
        AND NOT EXISTS ( SELECT regra_id FROM zaig_regra WHERE regra_id = e~regra_id )
        AND NOT EXISTS ( SELECT regra_id FROM zaig_rg_emp WHERE regra_id = e~regra_id )
      INTO TABLE @DATA(lt_cli).
    SELECT regra_id, param, recomendado FROM zaig_rg_par INTO TABLE @DATA(lt_par).
    LOOP AT lt_cat INTO DATA(ls_c).
      DATA(ls_r) = VALUE ty_regra( id = ls_c-regra_id titulo = ls_c-titulo funcao = condense( CONV string( ls_c-funcao ) )
                                   efeito = COND #( WHEN ls_c-efeito IS NOT INITIAL THEN ls_c-efeito ELSE ls_c-efeito_padrao )
                                   params = ler_params( ls_c-parametros ) ).
      " O parametro que a empresa nao mudou vale o recomendado
      LOOP AT lt_par INTO DATA(ls_p) WHERE regra_id = ls_c-regra_id.
        IF NOT line_exists( ls_r-params[ nome = to_upper( condense( CONV string( ls_p-param ) ) ) ] ).
          INSERT VALUE #( nome = to_upper( condense( CONV string( ls_p-param ) ) ) valor = condense( CONV string( ls_p-recomendado ) ) )
                 INTO TABLE ls_r-params.
        ENDIF.
      ENDLOOP.
      INSERT ls_r INTO TABLE rt.
    ENDLOOP.
    LOOP AT lt_emp INTO DATA(ls_e).
      DATA(ls_re) = VALUE ty_regra( id = ls_e-regra_id titulo = ls_e-titulo
                                    efeito = COND #( WHEN ls_e-efeito IS NOT INITIAL THEN ls_e-efeito ELSE c_barrar ) ).
      ls_re-empresa = CORRESPONDING #( ls_e ).
      INSERT ls_re INTO TABLE rt.
    ENDLOOP.
    " O titulo da regra do cliente vem do DESCREVER dela, so quando ela acha (ZCL_AIG_RG_CONTEXTO->ACHOU)
    LOOP AT lt_cli INTO DATA(ls_cl).
      INSERT VALUE ty_regra( id = ls_cl-regra_id params = ler_params( ls_cl-parametros )
                             efeito = COND #( WHEN ls_cl-efeito IS NOT INITIAL THEN ls_cl-efeito ELSE c_alertar ) )
             INTO TABLE rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD guardadas.
    IF gv_cache = abap_false.
      gt_cache = ligadas( ).
      gv_cache = abap_true.
      GET TIME STAMP FIELD gv_cache_em.
    ENDIF.
    rt = gt_cache.
  ENDMETHOD.

  METHOD esquecer.
    CLEAR: gt_cache, gv_cache, gv_cache_em.
  ENDMETHOD.

  METHOD descrever.
    " Cada classe de regra se descreve; a classe e de onde ela vem (produto ou cliente) ficam na linha
    LOOP AT classes( ) INTO DATA(lv_classe).
      DATA lo TYPE REF TO zif_aig_regra.
      DATA lt_uma TYPE zcl_aig_rg_contexto=>ty_t_descricao.
      CLEAR: lo, lt_uma.
      TRY.
          CREATE OBJECT lo TYPE (lv_classe).
          lo->descrever( CHANGING ct_regras = lt_uma ).
        CATCH cx_root.
          CONTINUE.  " uma classe quebrada nao derruba a lista
      ENDTRY.
      LOOP AT lt_uma ASSIGNING FIELD-SYMBOL(<d>).
        <d>-classe  = lv_classe.
        <d>-produto = xsdbool( lv_classe CP 'ZCL_AIG_REGRA_*' ).
        IF NOT line_exists( rt[ id = <d>-id ] ).
          APPEND <d> TO rt.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD classes.
    " As que implementam a interface; depois, as subclasses delas, em quantos niveis houver
    SELECT clsname FROM seometarel WHERE refclsname = @c_interface AND reltype = '1' AND version = '1'
      INTO TABLE @DATA(lt_nivel).
    DATA lt_todas TYPE SORTED TABLE OF seoclsname WITH UNIQUE KEY table_line.
    WHILE lt_nivel IS NOT INITIAL.
      DATA lt_prox LIKE lt_nivel.
      CLEAR lt_prox.
      LOOP AT lt_nivel INTO DATA(ls_n).
        INSERT ls_n-clsname INTO TABLE lt_todas.
      ENDLOOP.
      IF lines( lt_todas ) > 500.
        EXIT.
      ENDIF.
      SELECT clsname FROM seometarel FOR ALL ENTRIES IN @lt_nivel
        WHERE refclsname = @lt_nivel-clsname AND reltype = '2' AND version = '1'
        INTO TABLE @lt_prox.
      DELETE lt_prox WHERE table_line IS INITIAL.
      LOOP AT lt_prox INTO DATA(ls_p).
        IF line_exists( lt_todas[ table_line = ls_p-clsname ] ).
          DELETE lt_prox.
        ENDIF.
      ENDLOOP.
      lt_nivel = lt_prox.
    ENDWHILE.
    IF lt_todas IS INITIAL.
      RETURN.
    ENDIF.
    " Fora: a abstrata (a base do produto) e a de teste
    SELECT clsname, clsabstrct, category FROM seoclassdf FOR ALL ENTRIES IN @lt_todas
      WHERE clsname = @lt_todas-table_line AND version = '1'
      INTO TABLE @DATA(lt_df).
    LOOP AT lt_todas INTO DATA(lv_cls).
      DATA(ls_df) = VALUE #( lt_df[ clsname = lv_cls ] OPTIONAL ).
      IF ls_df-clsname IS INITIAL OR ls_df-clsabstrct = abap_true OR ls_df-category = '05'.
        CONTINUE.
      ENDIF.
      APPEND CONV string( lv_cls ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD instancias.
    IF gv_regras = abap_true.
      RETURN.
    ENDIF.
    gv_regras = abap_true.
    LOOP AT classes( ) INTO DATA(lv_classe).
      DATA lo TYPE REF TO zif_aig_regra.
      CLEAR lo.
      TRY.
          CREATE OBJECT lo TYPE (lv_classe).
          APPEND lo TO gt_regras.
          APPEND lv_classe TO gt_nomes.
        CATCH cx_root.
          CONTINUE.  " a classe que nem instancia fica de fora; as outras seguem
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD isenta.
    " O silencio (tipo S, EF dos oito objetos) nao isenta: a regra vale, so o caso nao abre
    SELECT SINGLE valido_ate FROM zaig_rg_exc WHERE regra_id = @iv_regra AND agente_id = @iv_agente AND tipo <> 'S'
      INTO @DATA(lv_ate).
    rv = xsdbool( sy-subrc = 0 AND ( lv_ate IS INITIAL OR lv_ate >= sy-datum ) ).
  ENDMETHOD.

  METHOD avaliar.
    " RF12: as classes de regra instanciadas uma vez por sessao (a sessao da porta e a chamada)
    instancias( ).
    LOOP AT gt_regras INTO DATA(lo_regra).
      DATA(lv_i) = sy-tabix.
      TRY.
          lo_regra->avaliar( io ).
        CATCH cx_root INTO DATA(lx).
          " RF08: a regra que da erro nao derruba a porta: vira o achado "a regra X deu erro", que alerta e
          " nunca barra (decisao de 10/11); as outras regras seguem
          DATA lt_d TYPE zif_aig_rg_contexto=>ty_t_descricao.
          CLEAR lt_d.
          TRY.
              lo_regra->descrever( CHANGING ct_regras = lt_d ).
            CATCH cx_root.
              CLEAR lt_d.
          ENDTRY.
          LOOP AT lt_d INTO DATA(ls_d).
            IF io->vale( ls_d-id ) = abap_true.
              io->erro( iv_regra = ls_d-id iv_texto = |{ gt_nomes[ lv_i ] }: { lx->get_text( ) }| ).
            ENDIF.
          ENDLOOP.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD simular_historico.
    rs-regra = iv_regra.
    rs-dias  = iv_dias.
    DATA(lt_d) = descrever( ).
    DATA(ls_d) = VALUE zif_aig_rg_contexto=>ty_descricao( lt_d[ id = CONV zaig_regra-regra_id( iv_regra ) ] OPTIONAL ).
    IF ls_d-momento = zif_aig_rg_contexto=>c_depois.
      rs-depois = abap_true.
      rs-aviso  = `Esta regra olha a resposta, e a resposta não é guardada: ela não simula no histórico.`.
      RETURN.
    ENDIF.
    " O estado como a empresa deixaria: os parametros pedidos, senao os de hoje, senao os recomendados
    SELECT SINGLE parametros FROM zaig_rg_est WHERE regra_id = @iv_regra INTO @DATA(lv_par).
    DATA(ls_e) = VALUE zif_aig_rg_contexto=>ty_estado( id = iv_regra titulo = ls_d-titulo efeito = c_alertar
                   params = ler_params( COND string( WHEN iv_params IS NOT INITIAL THEN iv_params ELSE lv_par ) ) ).
    LOOP AT ls_d-parametros INTO DATA(ls_p).
      IF NOT line_exists( ls_e-params[ nome = to_upper( ls_p-nome ) ] ).
        INSERT VALUE #( nome = to_upper( ls_p-nome ) valor = ls_p-recomendado ) INTO TABLE ls_e-params.
      ENDIF.
    ENDLOOP.
    SELECT SINGLE funcao FROM zaig_regra WHERE regra_id = @iv_regra INTO @DATA(lv_funcao).
    ls_e-funcao = condense( CONV string( lv_funcao ) ).
    DATA(lv_desde) = CONV d( sy-datum - iv_dias + 1 ).
    SELECT id, dia, hora, agente_id, ferramenta, alvo, linhas, categoria FROM zaig_chamada
      WHERE dia >= @lv_desde AND metodo = 'tools/call' AND agente_id <> ' '
      ORDER BY carimbo INTO TABLE @DATA(lt_ch).
    SELECT * FROM zaig_agente INTO TABLE @DATA(lt_ag).
    DATA lt_ias TYPE SORTED TABLE OF zaig_agente-agente_id WITH UNIQUE KEY table_line.
    LOOP AT lt_ch INTO DATA(ls_ch).
      rs-chamadas = rs-chamadas + 1.
      DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zif_aig_rg_contexto=>c_antes it_regras = VALUE #( ( ls_e ) )
                   is_agente = VALUE #( lt_ag[ agente_id = ls_ch-agente_id ] OPTIONAL )
                   iv_ferramenta = ls_ch-ferramenta iv_alvo = ls_ch-alvo iv_linhas = ls_ch-linhas
                   iv_categoria = ls_ch-categoria iv_dia = ls_ch-dia iv_hora = ls_ch-hora ).
      avaliar( lo ).
      READ TABLE lo->achados INTO DATA(ls_a) WITH KEY regra = ls_e-id.
      IF sy-subrc = 0 AND ls_a-erro = abap_false.
        rs-pegas = rs-pegas + 1.
        INSERT ls_ch-agente_id INTO TABLE lt_ias.
        APPEND VALUE #( chamada_id = ls_ch-id dia = ls_ch-dia hora = ls_ch-hora agente_id = ls_ch-agente_id
                        ferramenta = ls_ch-ferramenta alvo = ls_ch-alvo texto = ls_a-texto ) TO rs-lista.
      ENDIF.
    ENDLOOP.
    rs-ias = lines( lt_ias ).
  ENDMETHOD.

  METHOD antes.
    CLEAR: es_barra, et_alertas, ev_categoria.
    " A chamada comeca aqui: as regras sao lidas de novo e guardadas para o DEPOIS e o REGISTRAR
    esquecer( ).
    CLEAR gt_observados.
    DATA(lt) = guardadas( ).
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_antes it_regras = lt
                                        is_agente = is_agente iv_ferramenta = iv_ferramenta
                                        iv_alvo = iv_alvo iv_linhas = iv_linhas ).
    ev_categoria = lo->categoria.
    IF lt IS INITIAL.
      RETURN.
    ENDIF.
    avaliar( lo ).
    " Na ordem dos IDs: a primeira que barra e a que conta; as outras viram alerta
    DATA(lt_ach) = lo->achados.
    SORT lt_ach STABLE BY regra.
    LOOP AT lt_ach INTO DATA(ls).
      IF ls-efeito = c_barrar.
        IF es_barra IS INITIAL.
          es_barra = VALUE #( regra = ls-regra efeito = ls-efeito texto = ls-texto versao = ls-versao qtd = ls-qtd
                              objetos = ls-objetos ).
        ENDIF.
      ELSEIF ls-efeito = c_observar.
        APPEND VALUE #( regra = ls-regra efeito = ls-efeito texto = ls-texto versao = ls-versao qtd = ls-qtd
                        objetos = ls-objetos ) TO gt_observados.
      ELSE.
        APPEND VALUE #( regra = ls-regra efeito = ls-efeito texto = ls-texto versao = ls-versao qtd = ls-qtd
                        objetos = ls-objetos ) TO et_alertas.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD depois.
    CLEAR: es_barra, es_esconde, et_alertas.
    DATA(lt) = guardadas( ).
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_depois it_regras = lt
                                        is_agente = is_agente is_perfil = is_perfil iv_resposta = cv_texto ).
    IF lt IS NOT INITIAL.
      avaliar( lo ).
    ENDIF.
    DATA(lt_ach) = lo->achados.
    SORT lt_ach STABLE BY regra.
    DATA lt_usados TYPE zcl_aig_rg_contexto=>ty_t_trecho.
    DATA(lv_texto) = cv_texto.

    " CPF e CNPJ: a regra P07 por cima e o campo cpf_cnpj do perfil por baixo
    DATA(ls_07) = VALUE zcl_aig_rg_contexto=>ty_achado( lt_ach[ regra = 'P07' ] OPTIONAL ).
    DATA(lv_e07) = ls_07-efeito.
    DATA(lt_docs) = ls_07-trechos.
    IF lt_docs IS INITIAL AND is_perfil-cpf_cnpj IS NOT INITIAL.
      lt_docs = zcl_aig_politica=>trechos_documentos( cv_texto ).
    ENDIF.
    DATA(lv_docs) = lines( lt_docs ).
    IF lv_docs > 0.
      IF lv_e07 = c_barrar.
        es_barra = VALUE #( regra = 'P07' efeito = c_barrar
                            texto = |P07 CPF e CNPJ saem escondidos: a resposta trazia { lv_docs } CPF ou CNPJ, e a regra barra.| ).
        RETURN.
      ELSEIF is_perfil-cpf_cnpj = zcl_aig_politica=>c_cpf_barrar.
        es_barra = VALUE #( efeito = c_barrar
                            texto = |A resposta trazia { lv_docs } CPF ou CNPJ, e a política { is_perfil-perfil_id } barra.| ).
        RETURN.
      ELSEIF lv_e07 = c_esconder OR is_perfil-cpf_cnpj = zcl_aig_politica=>c_cpf_mascarar.
        esconder( EXPORTING it_trechos = lt_docs CHANGING cv_texto = lv_texto ct_usados = lt_usados ).
        es_esconde = VALUE #( regra = COND #( WHEN lv_e07 = c_esconder THEN 'P07' ) efeito = c_esconder
                              texto = |{ lv_docs } CPF ou CNPJ escondidos na resposta| &&
                                      COND string( WHEN lv_e07 = c_esconder THEN ` pela regra P07.` ELSE | pela política { is_perfil-perfil_id }.| ) ).
      ELSEIF lv_e07 = c_observar.
        APPEND VALUE #( regra = 'P07' efeito = c_observar texto = |P07: a resposta levou { lv_docs } CPF ou CNPJ (observando).|
                        qtd = lv_docs versao = ls_07-versao ) TO gt_observados.
      ELSEIF lv_e07 = c_alertar.
        APPEND VALUE #( regra = 'P07' efeito = lv_e07 texto = |P07: a resposta levou { lv_docs } CPF ou CNPJ (só alerta).| qtd = lv_docs versao = ls_07-versao ) TO et_alertas.
      ENDIF.
    ENDIF.

    " E-mail e telefone (P12): o que ja saiu escondido como CPF ou CNPJ nao conta de novo
    DATA(ls_12) = VALUE zcl_aig_rg_contexto=>ty_achado( lt_ach[ regra = 'P12' ] OPTIONAL ).
    IF ls_12-trechos IS NOT INITIAL.
      DATA(lt_usados_12) = lt_usados.
      DATA(lv_c2) = lv_texto.
      DATA(lv_cont) = esconder( EXPORTING it_trechos = ls_12-trechos CHANGING cv_texto = lv_c2 ct_usados = lt_usados_12 ).
      IF lv_cont > 0 AND ls_12-efeito = c_esconder.
        lv_texto  = lv_c2.
        lt_usados = lt_usados_12.
        IF es_esconde IS INITIAL.
          es_esconde = VALUE #( regra = 'P12' efeito = c_esconder texto = |{ lv_cont } e-mails ou telefones escondidos pela regra P12.| ).
        ELSE.
          es_esconde-texto = es_esconde-texto && | E { lv_cont } e-mails ou telefones pela P12.|.
        ENDIF.
      ELSEIF lv_cont > 0 AND ls_12-efeito = c_observar.
        APPEND VALUE #( regra = 'P12' efeito = c_observar texto = |P12: a resposta levou { lv_cont } e-mails ou telefones (observando).|
                        qtd = lv_cont versao = ls_12-versao ) TO gt_observados.
      ELSEIF lv_cont > 0.
        APPEND VALUE #( regra = 'P12' efeito = COND #( WHEN ls_12-efeito = c_observar THEN c_observar ELSE c_alertar ) texto = |P12: a resposta levou { lv_cont } e-mails ou telefones (só alerta).| qtd = lv_cont versao = ls_12-versao ) TO et_alertas.
      ENDIF.
    ENDIF.

    " As regras do cliente que olham a resposta: barrar, esconder os trechos que ela achou ou alertar
    LOOP AT lt_ach INTO DATA(ls) WHERE regra <> 'P07' AND regra <> 'P12'.
      CASE ls-efeito.
        WHEN c_barrar.
          es_barra = VALUE #( regra = ls-regra efeito = c_barrar texto = ls-texto ).
          cv_texto = lv_texto.
          RETURN.
        WHEN c_esconder.
          DATA(lv_n) = esconder( EXPORTING it_trechos = ls-trechos CHANGING cv_texto = lv_texto ct_usados = lt_usados ).
          IF lv_n > 0.
            es_esconde = VALUE #( BASE es_esconde regra = COND #( WHEN es_esconde-regra IS INITIAL THEN ls-regra ELSE es_esconde-regra )
                                  efeito = c_esconder
                                  texto = |{ es_esconde-texto }{ COND string( WHEN es_esconde-texto IS NOT INITIAL THEN ` ` ) }{ ls-texto }| ).
          ENDIF.
        WHEN c_observar.
          APPEND VALUE #( regra = ls-regra efeito = ls-efeito texto = ls-texto versao = ls-versao qtd = ls-qtd
                          objetos = ls-objetos ) TO gt_observados.
        WHEN OTHERS.
          APPEND VALUE #( regra = ls-regra efeito = ls-efeito texto = ls-texto versao = ls-versao qtd = ls-qtd
                          objetos = ls-objetos ) TO et_alertas.
      ENDCASE.
    ENDLOOP.
    cv_texto = lv_texto.
  ENDMETHOD.

  METHOD esconder.
    DATA(lt) = it_trechos.
    SORT lt BY offset DESCENDING.
    LOOP AT lt INTO DATA(ls).
      " O trecho que encosta num ja escondido (o CPF que tambem parece telefone) nao conta duas vezes
      DATA(lv_encosta) = abap_false.
      LOOP AT ct_usados INTO DATA(ls_u).
        IF ls_u-offset < ls-offset + ls-length AND ls_u-offset + ls_u-length > ls-offset.
          lv_encosta = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
      IF lv_encosta = abap_true.
        CONTINUE.
      ENDIF.
      cv_texto = substring( val = cv_texto len = ls-offset ) && ls-mascara
              && substring( val = cv_texto off = ls-offset + ls-length ).
      APPEND ls TO ct_usados.
      rv = rv + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD mascarar_contatos.
    DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_depois it_regras = VALUE #( )
                                        iv_resposta = cv_texto ).
    DATA lt_usados TYPE zcl_aig_rg_contexto=>ty_t_trecho.
    rv_qtd = esconder( EXPORTING it_trechos = lo->trechos( zcl_aig_regra_p12=>contato( ) )
                       CHANGING cv_texto = cv_texto ct_usados = lt_usados ).
  ENDMETHOD.

  METHOD registrar.
    DATA lv_agora TYPE timestampl.
    DATA ls_risco TYPE zaig_rg_risco.
    IF is_reg-agente_id IS INITIAL.
      esquecer( ).
      RETURN.
    ENDIF.
    GET TIME STAMP FIELD lv_agora.
    DATA(lt_alertas) = it_alertas.
    " Os achados em observar desta chamada vao so para o risco (CA07: a chamada nao marca a regra)
    APPEND LINES OF gt_observados TO lt_alertas.
    CLEAR gt_observados.

    " As regras do momento do registro (a P18: quem insiste e suspenso). O guardado so vale se o ANTES desta
    " mesma chamada leu (a chamada barrada antes das regras le agora)
    IF gv_cache = abap_true AND gv_cache_em < is_reg-carimbo.
      esquecer( ).
    ENDIF.
    DATA(lt) = guardadas( ).
    IF lt IS NOT INITIAL.
      SELECT SINGLE * FROM zaig_agente WHERE agente_id = @is_reg-agente_id INTO @DATA(ls_agente).
      DATA(lo) = NEW zcl_aig_rg_contexto( iv_momento = zcl_aig_rg_contexto=>c_registro it_regras = lt
                                          is_agente = ls_agente is_registro = is_reg ).
      avaliar( lo ).
      DATA(lt_ach) = lo->achados.
      SORT lt_ach STABLE BY regra.
      LOOP AT lt_ach INTO DATA(ls_r).
        " A P18 (ou a regra do cliente no registro) em suspender: a regra so achou; quem suspende e o motor (RF04)
        IF ls_r-efeito = c_suspender AND ls_r-erro = abap_false.
          UPDATE zaig_agente SET estado = 'S', motivo = @ls_r-texto, alterado_por = @sy-uname, alterado_em = @lv_agora,
                                 local_alterado_em = @lv_agora
            WHERE agente_id = @is_reg-agente_id.
          ls_r-texto = ls_r-texto && ` A IA foi suspensa.`.
        ENDIF.
        APPEND VALUE #( regra = ls_r-regra efeito = ls_r-efeito texto = ls_r-texto versao = ls_r-versao qtd = ls_r-qtd
                        objetos = ls_r-objetos ) TO lt_alertas.
      ENDLOOP.
    ENDIF.
    esquecer( ).

    " Um risco por dia, IA e regra, com o numero de vezes
    LOOP AT lt_alertas INTO DATA(ls_a) WHERE regra IS NOT INITIAL.
      SELECT SINGLE * FROM zaig_rg_risco
        WHERE dia = @is_reg-dia AND agente_id = @is_reg-agente_id AND regra_id = @ls_a-regra INTO @ls_risco.
      IF sy-subrc <> 0.
        ls_risco = VALUE #( dia = is_reg-dia agente_id = is_reg-agente_id regra_id = ls_a-regra primeira = lv_agora ).
      ENDIF.
      ls_risco-vezes      = ls_risco-vezes + 1.
      ls_risco-ultima     = lv_agora.
      ls_risco-chamada_id = is_reg-id.
      ls_risco-ferramenta = is_reg-ferramenta.
      ls_risco-alvo       = is_reg-alvo.
      ls_risco-texto      = ls_a-texto.
      " RF09 (EF do motor 1.2): a ultima ocorrencia do dia, com a versao da regra, o efeito aplicado (o O de
      " observar fica aqui, e nao no texto), a quantidade e os objetos; a chamada_id liga ao registro
      ls_risco-versao     = ls_a-versao.
      ls_risco-efeito     = ls_a-efeito.
      ls_risco-qtd        = ls_a-qtd.
      ls_risco-objetos    = concat_lines_of( table = ls_a-objetos sep = `,` ).
      MODIFY zaig_rg_risco FROM @ls_risco.
    ENDLOOP.

    " Os oito objetos (funcional/EF_OS_OITO_OBJETOS.md, A025): o fato, o achado e o caso de cada chamada vao para a
    " ZCL_AIG_OBJETOS. Chamada dinamica: o motor nao depende dela para ativar; se ela faltar ou falhar, a porta segue
    TRY.
        CALL METHOD ('ZCL_AIG_OBJETOS')=>('REGISTRAR_CHAMADA') EXPORTING is_reg = is_reg it_achados = lt_alertas.
      CATCH cx_root.
        RETURN.
    ENDTRY.
  ENDMETHOD.

  METHOD regra_do_motivo.
    DATA(lv_m) = CONV string( iv_motivo ).
    IF lv_m = `NAO_E_AGENTE` OR lv_m = `AGENTE_VENCIDO`.
      rv = 'P01'.
      RETURN.
    ENDIF.
    IF lv_m = `AGENTE_SUSPENSO`.
      SELECT SINGLE motivo FROM zaig_agente WHERE agente_id = @iv_agente INTO @DATA(lv_mot).
      rv = COND #( WHEN lv_mot CP 'P18*' THEN 'P18' ELSE 'P01' ).
      RETURN.
    ENDIF.
    DATA(lv_r) = SWITCH zaig_regra-regra_id( lv_m
      WHEN `SISTEMA_NAO_PERMITIDO` THEN 'P04'
      WHEN `LIMITE_DIA_ESTOURADO` OR `ORCAMENTO_ESTOURADO` THEN 'P16'
      WHEN `FORA_DO_HORARIO` THEN 'P17'
      WHEN `CPF_CNPJ_NA_RESPOSTA` OR `CPF_CNPJ_MASCARADO` THEN 'P07' ).
    IF lv_r IS NOT INITIAL.
      SELECT SINGLE ligada FROM zaig_rg_est WHERE regra_id = @lv_r INTO @DATA(lv_lig).
      IF lv_lig = abap_true.
        rv = lv_r.
      ENDIF.
    ENDIF.
  ENDMETHOD.
ENDCLASS.

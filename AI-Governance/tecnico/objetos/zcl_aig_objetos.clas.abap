CLASS zcl_aig_objetos DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (funcional/EF_OS_OITO_OBJETOS.md, A025): os oito objetos do produto.
* Identidade (ZAIG_AGENTE), Regra (ZAIG_REGRA, ZAIG_RG_EST), Controle (ZAIG_CONTROLE, ZAIG_CTRL_REGRA, ZAIG_CTRL_NORMA),
* Risco (ZAIG_RISCOS, ZAIG_RISCO_CTRL), Caso (ZAIG_CASO, ZAIG_CASO_ACH), Pendencia (ZAIG_PEND), Excecao (ZAIG_RG_EXC)
* e Evidencia (ZAIG_EVID, so inclusao). O fato de cada chamada: ZAIG_CH_FATO (o que tocou, sem titular) e
* ZAIG_CH_ACHADO (o que cada regra achou). Um objeto, uma tabela, um dono: os apps leem por aqui ou pelos CDS ZI_AIG_*.
* O nucleo de cada objeto (as transicoes, a saude, o residual, os pontos) e puro (metodos CALC_*), para o teste.
* Nada aqui barra a chamada (o portao nao barra por padrao): o caso e a pendencia sao consequencia.
  PUBLIC SECTION.
    CONSTANTS:
      "! Estados do caso
      c_caso_novo     TYPE c LENGTH 1 VALUE 'N',
      c_caso_analise  TYPE c LENGTH 1 VALUE 'A',
      c_caso_fechado  TYPE c LENGTH 1 VALUE 'F',
      "! Estados da pendencia
      c_pend_aberta   TYPE c LENGTH 1 VALUE 'A',
      c_pend_correcao TYPE c LENGTH 1 VALUE 'C',
      c_pend_verif    TYPE c LENGTH 1 VALUE 'V',
      c_pend_fechada  TYPE c LENGTH 1 VALUE 'F',
      "! Estados da evidencia
      c_ev_coletada   TYPE c LENGTH 1 VALUE 'C',
      c_ev_validacao  TYPE c LENGTH 1 VALUE 'E',
      c_ev_validada   TYPE c LENGTH 1 VALUE 'V',
      c_ev_reprovada  TYPE c LENGTH 1 VALUE 'R',
      c_ev_congelada  TYPE c LENGTH 1 VALUE 'G',
      "! Saude do controle
      c_saudavel      TYPE c LENGTH 1 VALUE 'S',
      c_em_risco      TYPE c LENGTH 1 VALUE 'R',
      c_critico       TYPE c LENGTH 1 VALUE 'C',
      "! Tipo da excecao
      c_exc_excecao   TYPE c LENGTH 1 VALUE 'E',
      c_exc_silencio  TYPE c LENGTH 1 VALUE 'S',
      c_dias_padrao   TYPE i VALUE 365,
      c_limiar_padrao TYPE i VALUE 10.

    TYPES:
      BEGIN OF ty_resultado,
        ok    TYPE abap_bool,
        texto TYPE string,
        id    TYPE sysuuid_x16,
      END OF ty_resultado,
      BEGIN OF ty_saude,
        estado TYPE c LENGTH 1,
        texto  TYPE string,
      END OF ty_saude,
      BEGIN OF ty_residual,
        inerente TYPE i,
        residual TYPE i,
        texto    TYPE string,
      END OF ty_residual,
      BEGIN OF ty_apagado,
        tabela TYPE tabname,
        linhas TYPE i,
      END OF ty_apagado,
      ty_t_apagado TYPE STANDARD TABLE OF ty_apagado WITH EMPTY KEY,
      BEGIN OF ty_pontuado,
        origem  TYPE c LENGTH 1,
        ref     TYPE c LENGTH 80,
        regra   TYPE c LENGTH 6,
        momento TYPE timestampl,
        pontos  TYPE i,
        efeito  TYPE c LENGTH 1,
      END OF ty_pontuado,
      ty_t_pontuado TYPE STANDARD TABLE OF ty_pontuado WITH EMPTY KEY,
      BEGIN OF ty_transicao,
        ok     TYPE abap_bool,
        estado TYPE c LENGTH 1,
        texto  TYPE string,
      END OF ty_transicao.

    "! O fim da chamada: o humano dono, o fato (o que tocou), os achados com os pontos e o caso.
    "! Chamado pelo ZCL_AIG_REGRAS=>REGISTRAR. Um erro aqui vira aviso, nunca barra.
    CLASS-METHODS registrar_chamada
      IMPORTING is_reg     TYPE zaig_chamada
                it_achados TYPE zcl_aig_regras=>ty_t_achado.
    "! O caso de uma identidade: soma os pontos das ultimas 24 horas (a porta e o Raio-X) e abre ou cresce o caso
    CLASS-METHODS avaliar_caso
      IMPORTING iv_agente   TYPE clike
                iv_agora    TYPE timestampl OPTIONAL
      RETURNING VALUE(rv)   TYPE sysuuid_x16.
    "! Os achados do Raio-X das ultimas 24 horas, por identidade, no mesmo caso
    CLASS-METHODS avaliar_raiox
      IMPORTING iv_agora    TYPE timestampl OPTIONAL
      RETURNING VALUE(rv)   TYPE i.
    CLASS-METHODS caso_analisar
      IMPORTING iv_id       TYPE sysuuid_x16
      RETURNING VALUE(rs)   TYPE ty_resultado.
    "! Fechar pede a classificacao: E esperado, F falso positivo, T tratado, P virou pendencia, S escalado
    CLASS-METHODS caso_fechar
      IMPORTING iv_id            TYPE sysuuid_x16
                iv_classificacao TYPE clike
                iv_nota          TYPE clike OPTIONAL
                iv_dono          TYPE clike OPTIONAL
                iv_prazo         TYPE d OPTIONAL
      RETURNING VALUE(rs)        TYPE ty_resultado.
    "! Origem: C caso, R controle em risco, X excecao vencendo
    CLASS-METHODS pend_criar
      IMPORTING iv_origem     TYPE clike
                iv_ref        TYPE clike
                iv_titulo     TYPE clike
                iv_dono       TYPE clike
                iv_prazo      TYPE d
                iv_passo      TYPE clike OPTIONAL
                iv_id         TYPE sysuuid_x16 OPTIONAL
      RETURNING VALUE(rv)     TYPE sysuuid_x16.
    CLASS-METHODS pend_iniciar
      IMPORTING iv_id         TYPE sysuuid_x16
      RETURNING VALUE(rs)     TYPE ty_resultado.
    CLASS-METHODS pend_corrigir
      IMPORTING iv_id         TYPE sysuuid_x16
                iv_prova      TYPE clike
      RETURNING VALUE(rs)     TYPE ty_resultado.
    "! Fechar exige a prova (quem corrigiu pode fechar; "outra pessoa confere" e opcao); fechar gera a evidencia
    CLASS-METHODS pend_fechar
      IMPORTING iv_id         TYPE sysuuid_x16
                iv_motivo     TYPE clike
                iv_prova      TYPE clike OPTIONAL
      RETURNING VALUE(rs)     TYPE ty_resultado.
    "! A evidencia: so inclusao
    CLASS-METHODS evid_coletar
      IMPORTING iv_tipo       TYPE clike
                iv_origem     TYPE clike
                iv_ref        TYPE clike OPTIONAL
                iv_controle   TYPE clike OPTIONAL
                iv_titulo     TYPE clike
                iv_conteudo   TYPE clike OPTIONAL
                iv_id         TYPE sysuuid_x16 OPTIONAL
      RETURNING VALUE(rv)     TYPE sysuuid_x16.
    "! Quem coletou nao valida. iv_aprova = false reprova
    CLASS-METHODS evid_validar
      IMPORTING iv_id         TYPE sysuuid_x16
                iv_aprova     TYPE abap_bool DEFAULT abap_true
      RETURNING VALUE(rs)     TYPE ty_resultado.
    "! O estado da evidencia, calculado das linhas de validacao e de congelamento (a evidencia nunca muda)
    CLASS-METHODS estado_evid
      IMPORTING iv_id         TYPE sysuuid_x16
      RETURNING VALUE(rv)     TYPE char1.
    "! Congela as evidencias validadas de um periodo (AAAAMM) ate a data
    CLASS-METHODS evid_congelar
      IMPORTING iv_periodo    TYPE zaig_evid-periodo
                iv_ate        TYPE d
      RETURNING VALUE(rv)     TYPE i.
    CLASS-METHODS saude_controle
      IMPORTING iv_controle   TYPE clike
      RETURNING VALUE(rs)     TYPE ty_saude.
    CLASS-METHODS residual_risco
      IMPORTING iv_risco      TYPE clike
      RETURNING VALUE(rs)     TYPE ty_residual.
    "! G gerenciada, D descoberta, S suspensa, V vencida
    CLASS-METHODS estado_identidade
      IMPORTING is_agente     TYPE zaig_agente
      RETURNING VALUE(rv)     TYPE char1.
    "! V vigente, B vence em breve, X vencida, P sem prova (o compensatorio sem evidencia no periodo)
    CLASS-METHODS estado_excecao
      IMPORTING is_exc        TYPE zaig_rg_exc
      RETURNING VALUE(rv)     TYPE char1.
    "! A situacao do prazo (nao e estado): No prazo, Vence esta semana, Vencida
    CLASS-METHODS situacao_prazo
      IMPORTING iv_prazo      TYPE d
                iv_hoje       TYPE d OPTIONAL
      RETURNING VALUE(rv)     TYPE string.
    "! O job ZAIG_LIMPEZA: apaga o vencido de cada tabela pelo prazo da ZAIG_CONFIG e grava quanto apagou
    CLASS-METHODS limpar
      IMPORTING iv_hoje       TYPE d OPTIONAL
      RETURNING VALUE(rt)     TYPE ty_t_apagado.
    "! A regra tem silencio valido para esta identidade?
    CLASS-METHODS silenciada
      IMPORTING iv_regra      TYPE clike
                iv_agente     TYPE clike
      RETURNING VALUE(rv)     TYPE abap_bool.

    "! O nucleo puro (o teste de cada objeto)
    CLASS-METHODS calc_pontos
      IMPORTING iv_gravidade  TYPE clike
                iv_efeito     TYPE clike OPTIONAL
      RETURNING VALUE(rv)     TYPE i.
    CLASS-METHODS calc_abre_caso
      IMPORTING it_achados    TYPE ty_t_pontuado
                iv_limiar     TYPE i
      RETURNING VALUE(rv)     TYPE abap_bool.
    CLASS-METHODS calc_gravidade_caso
      IMPORTING iv_pontos     TYPE i
                iv_limiar     TYPE i
      RETURNING VALUE(rv)     TYPE string.
    "! A gravidade do caso (27/11/2026, MATRIZ 1.4): os pontos da pior janela de 24 h corridas dos achados do caso,
    "! a mesma janela do gatilho. O acumulado fica no caso so como informacao: a IA que segue igual nao vira
    "! critica so porque ninguem analisou.
    TYPES: BEGIN OF ty_momento,
             momento TYPE timestampl,
             pontos  TYPE i,
           END OF ty_momento,
           ty_t_momento TYPE STANDARD TABLE OF ty_momento WITH EMPTY KEY.
    CLASS-METHODS calc_pior_janela
      IMPORTING it_achados    TYPE ty_t_momento
      RETURNING VALUE(rv)     TYPE i.
    CLASS-METHODS calc_caso
      IMPORTING iv_estado        TYPE clike
                iv_acao          TYPE clike
                iv_classificacao TYPE clike OPTIONAL
      RETURNING VALUE(rs)        TYPE ty_transicao.
    CLASS-METHODS calc_pend
      IMPORTING iv_estado        TYPE clike
                iv_acao          TYPE clike
                iv_usuario       TYPE clike
                iv_corrigido_por TYPE clike OPTIONAL
                iv_motivo        TYPE clike OPTIONAL
                iv_prova         TYPE clike OPTIONAL
                iv_conferir      TYPE abap_bool DEFAULT abap_false
      RETURNING VALUE(rs)        TYPE ty_transicao.
    "! A opcao "outra pessoa confere antes de fechar" esta ligada para esta origem (C, R, X)? Desligada de fabrica
    CLASS-METHODS conferir_ligado
      IMPORTING iv_origem     TYPE clike
      RETURNING VALUE(rv)     TYPE abap_bool.
    CLASS-METHODS calc_evid
      IMPORTING iv_estado       TYPE clike
                iv_acao         TYPE clike
                iv_usuario      TYPE clike
                iv_coletado_por TYPE clike
      RETURNING VALUE(rs)       TYPE ty_transicao.
    CLASS-METHODS calc_saude
      IMPORTING iv_regras        TYPE i
                iv_ligadas       TYPE i
                iv_abertos       TYPE i
                iv_ultima_evid   TYPE d
                iv_frequencia    TYPE i
                iv_hoje          TYPE d
      RETURNING VALUE(rs)        TYPE ty_saude.
    CLASS-METHODS calc_residual
      IMPORTING iv_prob          TYPE i
                iv_impacto       TYPE i
                iv_reducao       TYPE i
      RETURNING VALUE(rs)        TYPE ty_residual.
    CLASS-METHODS calc_identidade
      IMPORTING iv_dono         TYPE clike
                iv_estado       TYPE clike
                iv_valido_ate   TYPE d
                iv_origem       TYPE clike
                iv_hoje         TYPE d
      RETURNING VALUE(rv)       TYPE char1.
    CLASS-METHODS calc_excecao
      IMPORTING iv_valido_ate    TYPE d
                iv_compensatorio TYPE clike
                iv_tem_prova     TYPE abap_bool
                iv_hoje          TYPE d
      RETURNING VALUE(rv)        TYPE char1.
    "! O prazo de cada tabela, em dias (0 ou vazio = o padrao de 365)
    CLASS-METHODS dias
      IMPORTING iv            TYPE i
      RETURNING VALUE(rv)     TYPE i.
  PRIVATE SECTION.
    CLASS-DATA gt_grav TYPE HASHED TABLE OF zaig_regra WITH UNIQUE KEY regra_id.
    CLASS-METHODS gravidade
      IMPORTING iv_regra      TYPE clike
      RETURNING VALUE(rv)     TYPE string.
    CLASS-METHODS config
      RETURNING VALUE(rs)     TYPE zaig_config.
    CLASS-METHODS agora
      RETURNING VALUE(rv)     TYPE timestampl.
    CLASS-METHODS numero
      IMPORTING iv_prefixo    TYPE clike
                iv_id         TYPE sysuuid_x16
      RETURNING VALUE(rv)     TYPE string.
    CLASS-METHODS achados_24h
      IMPORTING iv_agente     TYPE clike
                iv_usuario    TYPE clike
                iv_desde      TYPE timestampl
      RETURNING VALUE(rt)     TYPE ty_t_pontuado.
ENDCLASS.



CLASS zcl_aig_objetos IMPLEMENTATION.

  METHOD agora.
    GET TIME STAMP FIELD rv.
  ENDMETHOD.

  METHOD config.
    SELECT SINGLE * FROM zaig_config WHERE id = 'ATUAL' INTO @rs.
  ENDMETHOD.

  METHOD dias.
    rv = COND #( WHEN iv > 0 THEN iv ELSE c_dias_padrao ).
  ENDMETHOD.

  METHOD numero.
    " Um numero curto para a tela (o ID de verdade e o UUID)
    DATA(lv_hex) = CONV string( iv_id ).
    rv = |{ iv_prefixo }-{ substring( val = lv_hex off = strlen( lv_hex ) - 6 len = 6 ) }|.
  ENDMETHOD.

  METHOD gravidade.
    " A gravidade da regra: a do catalogo (ZAIG_REGRA); a regra sem gravidade no catalogo vale pelo DESCREVER
    IF gt_grav IS INITIAL.
      SELECT * FROM zaig_regra INTO TABLE @gt_grav.
      TRY.
          LOOP AT zcl_aig_regras=>descrever( ) INTO DATA(ls_d).
            READ TABLE gt_grav ASSIGNING FIELD-SYMBOL(<g>) WITH TABLE KEY regra_id = ls_d-id.
            IF sy-subrc = 0 AND <g>-gravidade IS INITIAL.
              <g>-gravidade = to_upper( ls_d-gravidade ).
            ELSEIF sy-subrc <> 0.
              INSERT VALUE #( regra_id = ls_d-id gravidade = to_upper( ls_d-gravidade ) ) INTO TABLE gt_grav.
            ENDIF.
          ENDLOOP.
        CATCH cx_root.
          CLEAR ls_d.
      ENDTRY.
    ENDIF.
    READ TABLE gt_grav INTO DATA(ls) WITH TABLE KEY regra_id = iv_regra.
    rv = COND #( WHEN sy-subrc = 0 AND ls-gravidade IS NOT INITIAL THEN ls-gravidade ELSE `MEDIA` ).
  ENDMETHOD.

  METHOD calc_pontos.
    " Observar registra e nao pesa; os pontos seguem a gravidade (baixa 1, media 3, alta 5, critica 10)
    IF iv_efeito = zcl_aig_regras=>c_observar.
      rv = 0.
      RETURN.
    ENDIF.
    DATA(lv_g) = to_upper( condense( iv_gravidade ) ).
    rv = COND #( WHEN lv_g CP 'CRIT*' THEN 10
                 WHEN lv_g = 'ALTA' THEN 5
                 WHEN lv_g CP 'M*DIA' THEN 3
                 WHEN lv_g = 'BAIXA' THEN 1
                 ELSE 3 ).
  ENDMETHOD.

  METHOD calc_abre_caso.
    " Abre pela soma dos pontos na janela, ou sozinho com um achado de barrar
    DATA lv_soma TYPE i.
    LOOP AT it_achados INTO DATA(ls).
      IF ls-efeito = zcl_aig_regras=>c_barrar.
        rv = abap_true.
        RETURN.
      ENDIF.
      lv_soma = lv_soma + ls-pontos.
    ENDLOOP.
    rv = xsdbool( iv_limiar > 0 AND lv_soma >= iv_limiar ).
  ENDMETHOD.

  METHOD calc_gravidade_caso.
    rv = COND #( WHEN iv_pontos >= 3 * iv_limiar THEN `CRITICA`
                 WHEN iv_pontos >= 2 * iv_limiar THEN `ALTA`
                 ELSE `MEDIA` ).
  ENDMETHOD.

  METHOD calc_pior_janela.
    " Janela deslizante de 24 h (86.400 s) sobre os achados em ordem de momento: a maior soma
    DATA(lt) = it_achados.
    SORT lt BY momento.
    DATA lv_ini  TYPE i VALUE 1.
    DATA lv_soma TYPE i.
    LOOP AT lt INTO DATA(ls) .
      DATA(lv_fim) = sy-tabix.
      lv_soma = lv_soma + ls-pontos.
      WHILE lv_ini < lv_fim AND cl_abap_tstmp=>subtract( tstmp1 = ls-momento tstmp2 = lt[ lv_ini ]-momento ) >= 86400.
        lv_soma = lv_soma - lt[ lv_ini ]-pontos.
        lv_ini = lv_ini + 1.
      ENDWHILE.
      IF lv_soma > rv.
        rv = lv_soma.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD calc_caso.
    " Novo -> Em analise -> Fechado; fechar pede a classificacao
    rs-estado = iv_estado.
    CASE iv_acao.
      WHEN 'ANALISAR'.
        IF iv_estado <> c_caso_novo.
          rs-texto = zcl_aig_txt=>t( iv_id = `CASO_SO_NOVO` ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_caso_analise ).
      WHEN 'FECHAR'.
        IF iv_estado = c_caso_fechado.
          rs-texto = zcl_aig_txt=>t( iv_id = `CASO_FECHADO` ).
          RETURN.
        ENDIF.
        IF NOT ( iv_classificacao = 'E' OR iv_classificacao = 'F' OR iv_classificacao = 'T'
              OR iv_classificacao = 'P' OR iv_classificacao = 'S' ).
          rs-texto = zcl_aig_txt=>t( iv_id = `CASO_CLASSIF` ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_caso_fechado ).
      WHEN OTHERS.
        rs-texto = |A acao { iv_acao } nao existe no caso.|.
    ENDCASE.
  ENDMETHOD.

  METHOD conferir_ligado.
    DATA(lv_tipos) = config( )-pend_conferir.
    rv = xsdbool( lv_tipos CS '*' OR ( strlen( condense( iv_origem ) ) > 0 AND lv_tipos CS condense( iv_origem ) ) ).
  ENDMETHOD.

  METHOD calc_pend.
    " Aberta -> Em correcao -> Aguardando verificacao -> Fechada. Fechar exige a prova. Nunca se apaga.
    rs-estado = iv_estado.
    CASE iv_acao.
      WHEN 'INICIAR'.
        IF iv_estado <> c_pend_aberta.
          rs-texto = zcl_aig_txt=>t( iv_id = `PEND_SO_ABERTA` ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_pend_correcao ).
      WHEN 'CORRIGIR'.
        IF iv_estado <> c_pend_aberta AND iv_estado <> c_pend_correcao.
          rs-texto = zcl_aig_txt=>t( iv_id = `PEND_SO_CORR` ).
          RETURN.
        ENDIF.
        IF strlen( condense( iv_prova ) ) = 0.
          rs-texto = zcl_aig_txt=>t( iv_id = `PEND_PROVA` ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_pend_verif ).
      WHEN 'FECHAR'.
        " EF 1.4 (menos e mais): fechar exige a prova; quem corrigiu pode fechar. A opcao "outra pessoa confere",
        " quando a empresa a liga para o tipo, pede a correcao registrada e outra pessoa no fechamento
        IF iv_estado = c_pend_fechada.
          rs-texto = zcl_aig_txt=>t( iv_id = `PEND_FECHADA` ).
          RETURN.
        ENDIF.
        IF strlen( condense( iv_prova ) ) = 0 AND strlen( condense( iv_motivo ) ) = 0.
          rs-texto = zcl_aig_txt=>t( iv_id = `PEND_FECHAR_PROVA` ).
          RETURN.
        ENDIF.
        IF iv_conferir = abap_true.
          IF iv_estado <> c_pend_verif.
            rs-texto = zcl_aig_txt=>t( iv_id = `PEND_OUTRA_ANTES` ).
            RETURN.
          ENDIF.
          IF to_upper( condense( iv_usuario ) ) = to_upper( condense( iv_corrigido_por ) ).
            rs-texto = zcl_aig_txt=>t( iv_id = `PEND_OUTRA` iv_1 = iv_corrigido_por ).
            RETURN.
          ENDIF.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_pend_fechada ).
      WHEN OTHERS.
        rs-texto = |A acao { iv_acao } nao existe na pendencia.|.
    ENDCASE.
  ENDMETHOD.

  METHOD calc_evid.
    " Coletada -> Validada ou Reprovada -> Congelada no periodo. Quem coletou nao valida.
    rs-estado = iv_estado.
    CASE iv_acao.
      WHEN 'VALIDAR' OR 'REPROVAR'.
        IF iv_estado <> c_ev_coletada AND iv_estado <> c_ev_validacao.
          rs-texto = zcl_aig_txt=>t( iv_id = `EVID_SO_COLETADA` ).
          RETURN.
        ENDIF.
        IF to_upper( condense( iv_usuario ) ) = to_upper( condense( iv_coletado_por ) ).
          rs-texto = zcl_aig_txt=>t( iv_id = `EVID_QUEM_COLETOU` iv_1 = iv_coletado_por ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = COND #( WHEN iv_acao = 'VALIDAR' THEN c_ev_validada ELSE c_ev_reprovada ) ).
      WHEN 'CONGELAR'.
        IF iv_estado <> c_ev_validada.
          rs-texto = zcl_aig_txt=>t( iv_id = `EVID_SO_VALIDADA` ).
          RETURN.
        ENDIF.
        rs = VALUE #( ok = abap_true estado = c_ev_congelada ).
      WHEN 'ALTERAR' OR 'APAGAR'.
        rs-texto = zcl_aig_txt=>t( iv_id = `EVID_SO_INCLUI` ).
      WHEN OTHERS.
        rs-texto = zcl_aig_txt=>t( iv_id = `EVID_ACAO` iv_1 = iv_acao ).
    ENDCASE.
  ENDMETHOD.

  METHOD calc_saude.
    " Calculada, nunca gravada a mao: as regras ligadas, os achados sem tratamento e a idade da ultima evidencia
    IF iv_regras = 0.
      rs = VALUE #( estado = c_critico texto = zcl_aig_txt=>t( iv_id = `SAUDE_SEM_REGRA` ) ).
      RETURN.
    ENDIF.
    IF iv_ligadas = 0.
      rs = VALUE #( estado = c_critico texto = zcl_aig_txt=>t( iv_id = `SAUDE_DESLIGADAS` iv_1 = iv_regras ) ).
      RETURN.
    ENDIF.
    DATA lt_porque TYPE string_table.
    IF iv_ligadas < iv_regras.
      APPEND zcl_aig_txt=>t( iv_id = `SAUDE_PQ_DESLIG` iv_1 = CONV i( iv_regras - iv_ligadas ) iv_2 = iv_regras ) TO lt_porque.
    ENDIF.
    IF iv_abertos > 0.
      APPEND zcl_aig_txt=>t( iv_id = `SAUDE_PQ_ACHADOS` iv_1 = iv_abertos ) TO lt_porque.
    ENDIF.
    DATA(lv_freq) = COND i( WHEN iv_frequencia > 0 THEN iv_frequencia ELSE 30 ).
    IF iv_ultima_evid IS INITIAL.
      APPEND zcl_aig_txt=>t( iv_id = `SAUDE_PQ_SEM_EVID` ) TO lt_porque.
    ELSEIF iv_hoje - iv_ultima_evid > lv_freq.
      APPEND zcl_aig_txt=>t( iv_id = `SAUDE_PQ_EVID_VELHA` iv_1 = CONV i( iv_hoje - iv_ultima_evid ) iv_2 = lv_freq ) TO lt_porque.
    ENDIF.
    IF lt_porque IS INITIAL.
      rs = VALUE #( estado = c_saudavel
                    texto = zcl_aig_txt=>t( iv_id = `SAUDE_OK` iv_1 = iv_ligadas iv_2 = CONV i( iv_hoje - iv_ultima_evid ) ) ).
    ELSE.
      rs = VALUE #( estado = c_em_risco texto = zcl_aig_txt=>t( iv_id = `SAUDE_RISCO` iv_1 = concat_lines_of( table = lt_porque sep = `; ` ) ) ).
    ENDIF.
  ENDMETHOD.

  METHOD calc_residual.
    " Inerente = probabilidade x impacto (1 a 5 cada); cai so pelo que os controles saudaveis reduzem
    rs-inerente = iv_prob * iv_impacto.
    rs-residual = nmax( val1 = 1 val2 = rs-inerente - iv_reducao ).
    IF rs-inerente = 0.
      rs-residual = 0.
    ENDIF.
    rs-texto = COND #( WHEN iv_reducao = 0 THEN |Residual { rs-residual }: nenhum controle saudavel reduz este risco.|
                       ELSE |Residual { rs-residual } (inerente { rs-inerente }, os controles saudaveis tiram { iv_reducao }).| ).
  ENDMETHOD.

  METHOD calc_identidade.
    IF iv_origem = 'D' AND strlen( condense( iv_dono ) ) = 0.
      rv = 'D'.
    ELSEIF iv_valido_ate IS NOT INITIAL AND iv_valido_ate < iv_hoje.
      rv = 'V'.
    ELSEIF iv_estado = 'S'.
      rv = 'S'.
    ELSEIF strlen( condense( iv_dono ) ) = 0.
      rv = 'D'.
    ELSE.
      rv = 'G'.
    ENDIF.
  ENDMETHOD.

  METHOD calc_excecao.
    IF iv_valido_ate IS NOT INITIAL AND iv_valido_ate < iv_hoje.
      rv = 'X'.
    ELSEIF strlen( condense( iv_compensatorio ) ) > 0 AND iv_tem_prova = abap_false.
      rv = 'P'.
    ELSEIF iv_valido_ate IS NOT INITIAL AND iv_valido_ate - iv_hoje <= 7.
      rv = 'B'.
    ELSE.
      rv = 'V'.
    ENDIF.
  ENDMETHOD.

  METHOD situacao_prazo.
    DATA(lv_hoje) = COND d( WHEN iv_hoje IS INITIAL THEN sy-datum ELSE iv_hoje ).
    rv = COND #( WHEN iv_prazo IS INITIAL THEN zcl_aig_txt=>t( iv_id = `PRAZO_SEM` )
                 WHEN iv_prazo < lv_hoje THEN zcl_aig_txt=>t( iv_id = `PRAZO_VENCIDA` )
                 WHEN iv_prazo - lv_hoje <= 7 THEN zcl_aig_txt=>t( iv_id = `PRAZO_SEMANA` )
                 ELSE zcl_aig_txt=>t( iv_id = `PRAZO_OK` ) ).
  ENDMETHOD.

  METHOD silenciada.
    SELECT SINGLE valido_ate FROM zaig_rg_exc
      WHERE regra_id = @iv_regra AND agente_id = @iv_agente AND tipo = @c_exc_silencio
      INTO @DATA(lv_ate).
    rv = xsdbool( sy-subrc = 0 AND ( lv_ate IS INITIAL OR lv_ate >= sy-datum ) ).
  ENDMETHOD.

  METHOD registrar_chamada.
    DATA lt_fato TYPE STANDARD TABLE OF zaig_ch_fato WITH EMPTY KEY.
    DATA lt_ach  TYPE STANDARD TABLE OF zaig_ch_achado WITH EMPTY KEY.
    IF is_reg-id IS INITIAL OR is_reg-agente_id IS INITIAL.
      RETURN.
    ENDIF.
    TRY.
        " O humano que acionou: o dono cadastrado da IA neste momento; nunca um campo do pedido
        SELECT SINGLE dono FROM zaig_agente WHERE agente_id = @is_reg-agente_id INTO @DATA(lv_dono).
        IF lv_dono IS NOT INITIAL.
          UPDATE zaig_chamada SET humano = @lv_dono WHERE id = @is_reg-id.
        ENDIF.

        " O fato: o objeto tocado, o tipo e a categoria; sem titular, sem CPF, sem valor de campo
        IF is_reg-alvo IS NOT INITIAL.
          SPLIT is_reg-alvo AT space INTO DATA(lv_obj) DATA(lv_resto).
          CLEAR lv_resto.
          APPEND VALUE #( chamada_id = is_reg-id objeto = to_upper( lv_obj )
                          tipo = COND #( WHEN is_reg-ferramenta CS 'tabela' THEN 'TABELA' ELSE 'OBJETO' )
                          categoria = is_reg-categoria
                          cat_origem = COND #( WHEN is_reg-categoria IS NOT INITIAL THEN 'ZAIG_CATEG' )
                          dia = is_reg-dia agente_id = is_reg-agente_id ) TO lt_fato.
        ENDIF.
        DATA lv_agora TYPE timestampl.
        lv_agora = COND #( WHEN is_reg-carimbo IS NOT INITIAL THEN is_reg-carimbo ELSE agora( ) ).
        DATA(lt_a) = it_achados.
        IF is_reg-resultado = 'B' AND is_reg-regra IS NOT INITIAL AND NOT line_exists( lt_a[ regra = is_reg-regra ] ).
          APPEND VALUE #( regra = is_reg-regra efeito = zcl_aig_regras=>c_barrar texto = is_reg-texto qtd = 1 ) TO lt_a.
        ENDIF.
        LOOP AT lt_a INTO DATA(ls_a) WHERE regra IS NOT INITIAL.
          LOOP AT ls_a-objetos INTO DATA(lv_o).
            DATA(lv_ob) = CONV zaig_ch_fato-objeto( to_upper( lv_o ) ).
            IF lv_ob IS NOT INITIAL AND NOT line_exists( lt_fato[ objeto = lv_ob ] ).
              APPEND VALUE #( chamada_id = is_reg-id objeto = lv_ob tipo = 'OBJETO' dia = is_reg-dia
                              agente_id = is_reg-agente_id ) TO lt_fato.
            ENDIF.
          ENDLOOP.
          IF line_exists( lt_ach[ regra_id = ls_a-regra ] ).
            CONTINUE.
          ENDIF.
          DATA(lv_pontos) = calc_pontos( iv_gravidade = gravidade( ls_a-regra ) iv_efeito = ls_a-efeito ).
          " A P02 (usuario compartilhado) soma no maximo uma vez por IA por dia de calendario (D3 da
          " APROVACAO_DAS_QUATRO_TELAS 1.1, paragrafo 5): as outras chamadas do dia ficam registradas, com 0 ponto
          IF ls_a-regra = 'P02' AND lv_pontos > 0.
            SELECT SINGLE @abap_true FROM zaig_ch_achado
              WHERE agente_id = @is_reg-agente_id AND dia = @is_reg-dia AND regra_id = 'P02' AND pontos > 0
              INTO @DATA(lv_ja_somou).
            IF lv_ja_somou = abap_true.
              lv_pontos = 0.
            ENDIF.
            CLEAR lv_ja_somou.
          ENDIF.
          APPEND VALUE #( chamada_id = is_reg-id regra_id = ls_a-regra agente_id = is_reg-agente_id dia = is_reg-dia
                          carimbo = lv_agora versao = ls_a-versao efeito = ls_a-efeito qtd = ls_a-qtd
                          pontos = lv_pontos
                          silenciado = silenciada( iv_regra = ls_a-regra iv_agente = is_reg-agente_id )
                          texto = ls_a-texto ) TO lt_ach.
        ENDLOOP.
        " Tudo num INSERT em bloco, sem trava a mais
        IF lt_fato IS NOT INITIAL.
          INSERT zaig_ch_fato FROM TABLE @lt_fato ACCEPTING DUPLICATE KEYS.
        ENDIF.
        IF lt_ach IS NOT INITIAL.
          INSERT zaig_ch_achado FROM TABLE @lt_ach ACCEPTING DUPLICATE KEYS.
          avaliar_caso( iv_agente = is_reg-agente_id iv_agora = lv_agora ).
        ENDIF.
      CATCH cx_root INTO DATA(lx).
        " O erro na gravacao vira aviso visivel, sem barrar
        MESSAGE lx->get_text( ) TYPE 'S'.
    ENDTRY.
  ENDMETHOD.

  METHOD achados_24h.
    " Os achados nao silenciados da identidade na janela: os da porta e os do Raio-X do usuario dela
    DATA(lv_dia) = CONV d( sy-datum - 1 ).
    SELECT chamada_id, regra_id, carimbo, pontos, efeito FROM zaig_ch_achado
      WHERE agente_id = @iv_agente AND dia >= @lv_dia AND carimbo >= @iv_desde AND silenciado = @abap_false
      INTO TABLE @DATA(lt_p).
    LOOP AT lt_p INTO DATA(ls_p).
      APPEND VALUE #( origem = 'P' ref = |{ ls_p-chamada_id }/{ ls_p-regra_id }| regra = ls_p-regra_id
                      momento = ls_p-carimbo pontos = ls_p-pontos efeito = ls_p-efeito ) TO rt.
    ENDLOOP.
    IF iv_usuario IS INITIAL.
      RETURN.
    ENDIF.
    SELECT dia, hora, regra, usuario, ip, gravidade FROM zaig_rx_achado
      WHERE usuario = @iv_usuario AND dia >= @lv_dia INTO TABLE @DATA(lt_x).
    LOOP AT lt_x INTO DATA(ls_x).
      DATA lv_m TYPE timestampl.
      CONVERT DATE ls_x-dia TIME ls_x-hora INTO TIME STAMP lv_m TIME ZONE sy-zonlo.
      IF lv_m < iv_desde.
        CONTINUE.
      ENDIF.
      SELECT SINGLE regra_id FROM zaig_rg_depara WHERE id_antigo = @ls_x-regra INTO @DATA(lv_novo).
      DATA(lv_regra) = COND string( WHEN sy-subrc = 0 AND lv_novo IS NOT INITIAL THEN lv_novo ELSE ls_x-regra ).
      IF silenciada( iv_regra = lv_regra iv_agente = iv_agente ).
        CONTINUE.
      ENDIF.
      APPEND VALUE #( origem = 'X' ref = |{ ls_x-dia }{ ls_x-hora }/{ ls_x-regra }/{ ls_x-usuario }/{ ls_x-ip }|
                      regra = lv_regra momento = lv_m pontos = calc_pontos( ls_x-gravidade ) ) TO rt.
    ENDLOOP.
  ENDMETHOD.

  METHOD avaliar_caso.
    DATA(lv_agora) = COND timestampl( WHEN iv_agora IS NOT INITIAL THEN iv_agora ELSE agora( ) ).
    DATA(lv_desde) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = 86400 ).
    DATA(ls_cfg) = config( ).
    DATA(lv_limiar) = COND i( WHEN ls_cfg-caso_limiar > 0 THEN ls_cfg-caso_limiar ELSE c_limiar_padrao ).

    " A identidade: o agente; o usuario SAP dele so empresta o Raio-X se for so dele (o usuario compartilhado nao)
    DATA lv_usuario TYPE zaig_agente-usuario.
    SELECT SINGLE usuario, dono FROM zaig_agente WHERE agente_id = @iv_agente INTO @DATA(ls_ag).
    IF sy-subrc = 0.
      SELECT COUNT(*) FROM zaig_agente WHERE usuario = @ls_ag-usuario.
      IF sy-dbcnt = 1.
        lv_usuario = ls_ag-usuario.
      ENDIF.
    ELSE.
      lv_usuario = iv_agente.
    ENDIF.
    " A identidade do achado do Raio-X (EF 1.3): o usuario de uma IA so e dela (acima); o de mais de uma e o
    " proprio usuario, marcado compartilhado, nunca uma IA ao acaso; o de nenhuma entra como Descoberta
    DATA lv_ident TYPE string.
    IF ls_ag IS INITIAL.
      SELECT COUNT(*) FROM zaig_agente WHERE usuario = @iv_agente INTO @DATA(lv_nias).
      lv_ident = COND #( WHEN lv_nias > 1 THEN |Usuario compartilhado ({ lv_nias } IAs): |
                         ELSE `Identidade descoberta (sem IA cadastrada): ` ).
    ENDIF.
    DATA(lt_todos) = achados_24h( iv_agente = iv_agente iv_usuario = lv_usuario iv_desde = lv_desde ).

    " O caso aberto da identidade cresce; os achados ja num caso nao contam de novo
    SELECT SINGLE caso_id, pontos FROM zaig_caso
      WHERE agente_id = @iv_agente AND estado <> @c_caso_fechado INTO @DATA(ls_aberto).
    IF lt_todos IS INITIAL.
      RETURN.
    ENDIF.
    SELECT caso_id, origem, ref FROM zaig_caso_ach
      FOR ALL ENTRIES IN @lt_todos WHERE origem = @lt_todos-origem AND ref = @lt_todos-ref
      INTO TABLE @DATA(lt_usados).
    DATA lt_novos TYPE ty_t_pontuado.
    LOOP AT lt_todos INTO DATA(ls_t).
      IF NOT line_exists( lt_usados[ origem = ls_t-origem ref = ls_t-ref ] ).
        APPEND ls_t TO lt_novos.
      ENDIF.
    ENDLOOP.
    IF lt_novos IS INITIAL.
      RETURN.
    ENDIF.
    DATA ls_caso TYPE zaig_caso.
    IF ls_aberto-caso_id IS NOT INITIAL.
      SELECT SINGLE * FROM zaig_caso WHERE caso_id = @ls_aberto-caso_id INTO @ls_caso.
    ELSE.
      " Abre so pela soma da janela inteira (os achados ja tratados num caso fechado nao reabrem)
      IF calc_abre_caso( it_achados = lt_novos iv_limiar = lv_limiar ) = abap_false.
        RETURN.
      ENDIF.
      ls_caso = VALUE #( caso_id = cl_system_uuid=>create_uuid_x16_static( ) agente_id = iv_agente humano = ls_ag-dono
                         aberto_em = lv_agora janela_ini = lv_desde limiar = lv_limiar estado = c_caso_novo ).
      ls_caso-numero = numero( iv_prefixo = 'CASO' iv_id = ls_caso-caso_id ).
    ENDIF.
    DATA lt_ca TYPE STANDARD TABLE OF zaig_caso_ach WITH EMPTY KEY.
    DATA lv_soma TYPE i.
    LOOP AT lt_novos INTO ls_t.
      APPEND VALUE #( caso_id = ls_caso-caso_id origem = ls_t-origem ref = ls_t-ref regra_id = ls_t-regra
                      momento = ls_t-momento pontos = ls_t-pontos efeito = ls_t-efeito ) TO lt_ca.
      lv_soma = lv_soma + ls_t-pontos.
    ENDLOOP.
    ls_caso-pontos     = ls_caso-pontos + lv_soma.
    ls_caso-janela_fim = lv_agora.
    " A gravidade pela pior janela de 24 h dos achados do caso (os de antes e os de agora); o acumulado so informa
    DATA lt_mom TYPE ty_t_momento.
    SELECT momento, pontos FROM zaig_caso_ach WHERE caso_id = @ls_caso-caso_id INTO CORRESPONDING FIELDS OF TABLE @lt_mom.
    LOOP AT lt_ca INTO DATA(ls_ca).
      APPEND VALUE #( momento = ls_ca-momento pontos = ls_ca-pontos ) TO lt_mom.
    ENDLOOP.
    DATA(lv_pior) = calc_pior_janela( lt_mom ).
    ls_caso-gravidade  = calc_gravidade_caso( iv_pontos = lv_pior iv_limiar = ls_caso-limiar ).
    CONVERT TIME STAMP ls_caso-aberto_em TIME ZONE sy-zonlo INTO DATE DATA(lv_aberto_d).
    DATA(lv_desde_txt) = |{ lv_aberto_d DATE = USER }|.
    ls_caso-motivo     = lv_ident && COND string( WHEN line_exists( lt_novos[ efeito = zcl_aig_regras=>c_barrar ] )
                                 THEN |Uma regra barrou; { lv_pior } pontos na pior janela de 24 horas, { ls_caso-pontos } desde { lv_desde_txt }.|
                                 ELSE |{ lv_pior } pontos na pior janela de 24 horas (o limiar e { ls_caso-limiar }); { ls_caso-pontos } desde { lv_desde_txt }.| ).
    MODIFY zaig_caso FROM @ls_caso.
    INSERT zaig_caso_ach FROM TABLE @lt_ca ACCEPTING DUPLICATE KEYS.
    rv = ls_caso-caso_id.
  ENDMETHOD.

  METHOD avaliar_raiox.
    " Cada usuario com achado do Raio-X nas ultimas 24 horas: o agente, se o usuario e so dele; senao o proprio usuario
    DATA(lv_dia) = CONV d( sy-datum - 1 ).
    SELECT DISTINCT usuario FROM zaig_rx_achado WHERE dia >= @lv_dia AND usuario <> '' INTO TABLE @DATA(lt_u).
    LOOP AT lt_u INTO DATA(ls_u).
      DATA(lv_id) = CONV zaig_agente-agente_id( ls_u-usuario ).
      SELECT agente_id FROM zaig_agente WHERE usuario = @ls_u-usuario INTO TABLE @DATA(lt_ag).
      IF lines( lt_ag ) = 1.
        lv_id = lt_ag[ 1 ]-agente_id.
      ENDIF.
      IF avaliar_caso( iv_agente = lv_id iv_agora = iv_agora ) IS NOT INITIAL.
        rv = rv + 1.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD caso_analisar.
    SELECT SINGLE * FROM zaig_caso WHERE caso_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `CASO_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lt) = calc_caso( iv_estado = ls-estado iv_acao = 'ANALISAR' ).
    rs = VALUE #( ok = lt-ok texto = lt-texto id = iv_id ).
    IF lt-ok = abap_true.
      UPDATE zaig_caso SET estado = @lt-estado, analista = @sy-uname, analise_em = @( agora( ) ) WHERE caso_id = @iv_id.
    ENDIF.
  ENDMETHOD.

  METHOD caso_fechar.
    SELECT SINGLE * FROM zaig_caso WHERE caso_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `CASO_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lt) = calc_caso( iv_estado = ls-estado iv_acao = 'FECHAR' iv_classificacao = iv_classificacao ).
    rs = VALUE #( ok = lt-ok texto = lt-texto id = iv_id ).
    IF lt-ok = abap_false.
      RETURN.
    ENDIF.
    ls-estado = lt-estado.
    ls-classificacao = iv_classificacao.
    ls-nota = iv_nota.
    ls-fechado_por = sy-uname.
    ls-fechado_em = agora( ).
    IF ls-analista IS INITIAL.
      ls-analista = sy-uname.
    ENDIF.
    IF iv_classificacao = 'P'.
      ls-pend_id = pend_criar( iv_origem = 'C' iv_ref = ls-numero
                               iv_titulo = |Tratar o { ls-numero } da { ls-agente_id }|
                               iv_dono = COND #( WHEN iv_dono IS NOT INITIAL THEN iv_dono ELSE sy-uname )
                               iv_prazo = COND #( WHEN iv_prazo IS NOT INITIAL THEN iv_prazo ELSE sy-datum + 7 )
                               iv_passo = COND #( WHEN iv_nota IS NOT INITIAL THEN iv_nota ELSE ls-motivo ) ).
      rs-id = ls-pend_id.
    ENDIF.
    MODIFY zaig_caso FROM @ls.
  ENDMETHOD.

  METHOD pend_criar.
    rv = COND #( WHEN iv_id IS NOT INITIAL THEN iv_id ELSE cl_system_uuid=>create_uuid_x16_static( ) ).
    DATA(ls) = VALUE zaig_pend( pend_id = rv origem = iv_origem origem_ref = iv_ref titulo = iv_titulo dono = iv_dono
                                prazo = iv_prazo passo = iv_passo estado = c_pend_aberta criado_por = sy-uname
                                criado_em = agora( ) ).
    ls-numero = numero( iv_prefixo = 'PEND' iv_id = rv ).
    INSERT zaig_pend FROM @ls.
  ENDMETHOD.

  METHOD pend_iniciar.
    SELECT SINGLE * FROM zaig_pend WHERE pend_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `PEND_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lt) = calc_pend( iv_estado = ls-estado iv_acao = 'INICIAR' iv_usuario = sy-uname ).
    rs = VALUE #( ok = lt-ok texto = lt-texto id = iv_id ).
    IF lt-ok = abap_true.
      UPDATE zaig_pend SET estado = @lt-estado WHERE pend_id = @iv_id.
    ENDIF.
  ENDMETHOD.

  METHOD pend_corrigir.
    SELECT SINGLE * FROM zaig_pend WHERE pend_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `PEND_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lt) = calc_pend( iv_estado = ls-estado iv_acao = 'CORRIGIR' iv_usuario = sy-uname iv_prova = iv_prova ).
    rs = VALUE #( ok = lt-ok texto = lt-texto id = iv_id ).
    IF lt-ok = abap_true.
      UPDATE zaig_pend SET estado = @lt-estado, corrigido_por = @sy-uname, corrigido_em = @( agora( ) ),
                           prova = @iv_prova WHERE pend_id = @iv_id.
    ENDIF.
  ENDMETHOD.

  METHOD pend_fechar.
    SELECT SINGLE * FROM zaig_pend WHERE pend_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `PEND_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lv_prova) = COND string( WHEN strlen( condense( iv_prova ) ) > 0 THEN iv_prova ELSE ls-prova ).
    DATA(lt) = calc_pend( iv_estado = ls-estado iv_acao = 'FECHAR' iv_usuario = sy-uname
                          iv_corrigido_por = ls-corrigido_por iv_motivo = iv_motivo iv_prova = lv_prova
                          iv_conferir = conferir_ligado( ls-origem ) ).
    rs = VALUE #( ok = lt-ok texto = lt-texto ).
    IF lt-ok = abap_false.
      RETURN.
    ENDIF.
    " Fechou sem a correcao registrada antes: quem fecha e quem corrigiu, com a prova anexada agora
    IF ls-corrigido_por IS INITIAL.
      ls-corrigido_por = sy-uname.
      ls-prova = COND #( WHEN strlen( condense( lv_prova ) ) > 0 THEN lv_prova ELSE iv_motivo ).
      UPDATE zaig_pend SET corrigido_por = @ls-corrigido_por, corrigido_em = @( agora( ) ), prova = @ls-prova
        WHERE pend_id = @iv_id.
    ENDIF.
    " Fechar gera a evidencia: a correcao provada, coletada por quem fechou
    DATA(lv_ev) = evid_coletar( iv_tipo = 'PENDENCIA' iv_origem = 'P' iv_ref = ls-numero
                                iv_titulo = |{ ls-numero } fechada: { ls-titulo }|
                                iv_conteudo = |Corrigido por { ls-corrigido_por }: { ls-prova }. Fechado por { sy-uname }: { iv_motivo }| ).
    UPDATE zaig_pend SET estado = @lt-estado, fechado_por = @sy-uname, fechado_em = @( agora( ) ),
                         motivo = @iv_motivo, evid_id = @lv_ev WHERE pend_id = @iv_id.
    rs-id = lv_ev.
  ENDMETHOD.

  METHOD evid_coletar.
    rv = COND #( WHEN iv_id IS NOT INITIAL THEN iv_id ELSE cl_system_uuid=>create_uuid_x16_static( ) ).
    DATA(ls) = VALUE zaig_evid( evid_id = rv tipo = iv_tipo origem = iv_origem origem_ref = iv_ref
                                controle_id = iv_controle periodo = sy-datum(6) titulo = iv_titulo
                                conteudo = iv_conteudo estado = c_ev_coletada coletado_por = sy-uname
                                coletado_em = agora( ) ).
    INSERT zaig_evid FROM @ls.
  ENDMETHOD.

  METHOD estado_evid.
    " So inclusao: validar, reprovar e congelar sao linhas novas; o estado sai delas
    SELECT SINGLE tipo, estado, periodo FROM zaig_evid WHERE evid_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    IF ls-tipo = 'VALIDACAO' OR ls-tipo = 'CONGELA'.
      rv = ls-estado.
      RETURN.
    ENDIF.
    rv = c_ev_coletada.
    DATA(lv_ref) = CONV zaig_evid-origem_ref( iv_id ).
    SELECT estado, coletado_em FROM zaig_evid WHERE tipo = 'VALIDACAO' AND origem_ref = @lv_ref
      ORDER BY coletado_em DESCENDING INTO TABLE @DATA(lt_v) UP TO 1 ROWS.
    IF lt_v IS NOT INITIAL.
      rv = lt_v[ 1 ]-estado.
    ENDIF.
    IF rv = c_ev_validada.
      SELECT SINGLE @abap_true FROM zaig_evid
        WHERE tipo = 'CONGELA' AND periodo = @ls-periodo AND congelado_ate >= @sy-datum INTO @DATA(lv_g).
      IF lv_g = abap_true.
        rv = c_ev_congelada.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD evid_validar.
    SELECT SINGLE * FROM zaig_evid WHERE evid_id = @iv_id INTO @DATA(ls).
    IF sy-subrc <> 0 OR ls-tipo = 'VALIDACAO' OR ls-tipo = 'CONGELA'.
      rs-texto = zcl_aig_txt=>t( iv_id = `EVID_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    DATA(lt) = calc_evid( iv_estado = estado_evid( iv_id ) iv_acao = COND #( WHEN iv_aprova = abap_true THEN 'VALIDAR' ELSE 'REPROVAR' )
                          iv_usuario = sy-uname iv_coletado_por = ls-coletado_por ).
    rs = VALUE #( ok = lt-ok texto = lt-texto ).
    IF lt-ok = abap_false.
      RETURN.
    ENDIF.
    " A validacao e uma linha nova (a evidencia original nunca muda)
    DATA(ls_v) = VALUE zaig_evid( evid_id = cl_system_uuid=>create_uuid_x16_static( ) tipo = 'VALIDACAO' origem = 'V'
                                  origem_ref = CONV #( iv_id ) controle_id = ls-controle_id periodo = ls-periodo
                                  titulo = |{ COND string( WHEN iv_aprova = abap_true THEN `Validada` ELSE `Reprovada` ) }: { ls-titulo }|
                                  estado = lt-estado coletado_por = sy-uname coletado_em = agora( ) ).
    INSERT zaig_evid FROM @ls_v.
    rs-id = ls_v-evid_id.
  ENDMETHOD.

  METHOD evid_congelar.
    " Uma linha de congelamento por periodo; as validadas do periodo passam a congeladas ate a data
    SELECT evid_id FROM zaig_evid WHERE periodo = @iv_periodo AND tipo <> 'VALIDACAO' AND tipo <> 'CONGELA'
      INTO TABLE @DATA(lt).
    LOOP AT lt INTO DATA(ls).
      IF estado_evid( ls-evid_id ) = c_ev_validada.
        rv = rv + 1.
      ENDIF.
    ENDLOOP.
    DATA(ls_g) = VALUE zaig_evid( evid_id = cl_system_uuid=>create_uuid_x16_static( ) tipo = 'CONGELA' origem = 'G'
                                  periodo = iv_periodo congelado_ate = iv_ate estado = c_ev_congelada
                                  titulo = |O periodo { iv_periodo } congelado ate { iv_ate DATE = ISO } ({ rv } evidencia(s) validada(s))|
                                  coletado_por = sy-uname coletado_em = agora( ) ).
    INSERT zaig_evid FROM @ls_g.
  ENDMETHOD.

  METHOD saude_controle.
    SELECT SINGLE * FROM zaig_controle WHERE controle_id = @iv_controle INTO @DATA(ls_c).
    IF sy-subrc <> 0.
      rs = VALUE #( estado = c_critico texto = zcl_aig_txt=>t( iv_id = `CONTROLE_NAO_EXISTE` ) ).
      RETURN.
    ENDIF.
    SELECT regra_id FROM zaig_ctrl_regra WHERE controle_id = @iv_controle AND ativa = @abap_true
      INTO TABLE @DATA(lt_r).
    DATA lv_lig TYPE i.
    DATA lv_abertos TYPE i.
    LOOP AT lt_r INTO DATA(ls_r).
      SELECT SINGLE ligada, efeito FROM zaig_rg_est WHERE regra_id = @ls_r-regra_id INTO @DATA(ls_e).
      IF sy-subrc = 0 AND ls_e-ligada = abap_true AND ls_e-efeito <> zcl_aig_regras=>c_observar.
        lv_lig = lv_lig + 1.
      ENDIF.
      " Os achados sem tratamento: os que estao num caso ainda nao fechado
      SELECT caso_id FROM zaig_caso_ach WHERE regra_id = @ls_r-regra_id INTO TABLE @DATA(lt_ca).
      LOOP AT lt_ca INTO DATA(ls_ca).
        SELECT SINGLE estado FROM zaig_caso WHERE caso_id = @ls_ca-caso_id INTO @DATA(lv_est).
        IF sy-subrc = 0 AND lv_est <> c_caso_fechado.
          lv_abertos = lv_abertos + 1.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
    DATA lv_ult TYPE d.
    DATA lv_ts TYPE timestampl.
    SELECT evid_id, coletado_em FROM zaig_evid
      WHERE controle_id = @iv_controle AND tipo <> 'VALIDACAO' AND tipo <> 'CONGELA'
      ORDER BY coletado_em DESCENDING INTO TABLE @DATA(lt_ev).
    LOOP AT lt_ev INTO DATA(ls_ev).
      IF estado_evid( ls_ev-evid_id ) <> c_ev_reprovada.
        lv_ts = ls_ev-coletado_em.
        EXIT.
      ENDIF.
    ENDLOOP.
    IF lv_ts IS NOT INITIAL.
      CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_ult.
    ENDIF.
    rs = calc_saude( iv_regras = lines( lt_r ) iv_ligadas = lv_lig iv_abertos = lv_abertos iv_ultima_evid = lv_ult
                     iv_frequencia = ls_c-frequencia_dias iv_hoje = sy-datum ).
  ENDMETHOD.

  METHOD residual_risco.
    SELECT SINGLE * FROM zaig_riscos WHERE risco_id = @iv_risco INTO @DATA(ls).
    IF sy-subrc <> 0.
      rs-texto = zcl_aig_txt=>t( iv_id = `RISCO_NAO_EXISTE` ).
      RETURN.
    ENDIF.
    SELECT controle_id, reducao FROM zaig_risco_ctrl WHERE risco_id = @iv_risco INTO TABLE @DATA(lt).
    DATA lv_red TYPE i.
    LOOP AT lt INTO DATA(ls_c).
      IF saude_controle( ls_c-controle_id )-estado = c_saudavel.
        lv_red = lv_red + ls_c-reducao.
      ENDIF.
    ENDLOOP.
    rs = calc_residual( iv_prob = CONV #( ls-probabilidade ) iv_impacto = CONV #( ls-impacto ) iv_reducao = lv_red ).
  ENDMETHOD.

  METHOD estado_identidade.
    rv = calc_identidade( iv_dono = is_agente-dono iv_estado = is_agente-estado iv_valido_ate = is_agente-valido_ate
                          iv_origem = is_agente-origem iv_hoje = sy-datum ).
  ENDMETHOD.

  METHOD estado_excecao.
    DATA lv_prova TYPE abap_bool.
    IF is_exc-compensatorio IS NOT INITIAL.
      DATA lv_per TYPE zaig_evid-periodo.
      lv_per = sy-datum(6).
      SELECT evid_id FROM zaig_evid
        WHERE controle_id = @is_exc-compensatorio AND periodo = @lv_per AND tipo <> 'VALIDACAO' AND tipo <> 'CONGELA'
        INTO TABLE @DATA(lt_ev).
      LOOP AT lt_ev INTO DATA(ls_ev).
        IF estado_evid( ls_ev-evid_id ) <> c_ev_reprovada.
          lv_prova = abap_true.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.
    rv = calc_excecao( iv_valido_ate = is_exc-valido_ate iv_compensatorio = is_exc-compensatorio
                       iv_tem_prova = lv_prova iv_hoje = sy-datum ).
  ENDMETHOD.

  METHOD limpar.
    " Nunca roda na chamada da IA: so o job ZAIG_LIMPEZA chama. O que nao se apaga: a pendencia (nunca),
    " o caso aberto e a evidencia de um periodo congelado ainda nao vencido.
    DATA(lv_hoje) = COND d( WHEN iv_hoje IS INITIAL THEN sy-datum ELSE iv_hoje ).
    DATA(ls_cfg) = config( ).
    DATA lv_ts TYPE timestampl.

    DATA(lv_corte) = CONV d( lv_hoje - dias( ls_cfg-ret_chamada ) ).
    DELETE FROM zaig_chamada WHERE dia < @lv_corte.
    APPEND VALUE #( tabela = 'ZAIG_CHAMADA' linhas = sy-dbcnt ) TO rt.

    lv_corte = lv_hoje - dias( ls_cfg-ret_fato ).
    DELETE FROM zaig_ch_fato WHERE dia < @lv_corte.
    APPEND VALUE #( tabela = 'ZAIG_CH_FATO' linhas = sy-dbcnt ) TO rt.

    lv_corte = lv_hoje - dias( ls_cfg-ret_achado ).
    DELETE FROM zaig_ch_achado WHERE dia < @lv_corte.
    APPEND VALUE #( tabela = 'ZAIG_CH_ACHADO' linhas = sy-dbcnt ) TO rt.

    lv_corte = lv_hoje - dias( ls_cfg-ret_caso ).
    CONVERT DATE lv_corte TIME '000000' INTO TIME STAMP lv_ts TIME ZONE sy-zonlo.
    SELECT caso_id FROM zaig_caso WHERE estado = @c_caso_fechado AND fechado_em < @lv_ts
      INTO TABLE @DATA(lt_casos).
    IF lt_casos IS NOT INITIAL.
      LOOP AT lt_casos INTO DATA(ls_cs).
        DELETE FROM zaig_caso_ach WHERE caso_id = @ls_cs-caso_id.
      ENDLOOP.
      DELETE FROM zaig_caso WHERE estado = @c_caso_fechado AND fechado_em < @lv_ts.
    ENDIF.
    APPEND VALUE #( tabela = 'ZAIG_CASO' linhas = lines( lt_casos ) ) TO rt.

    lv_corte = lv_hoje - dias( ls_cfg-ret_evid ).
    CONVERT DATE lv_corte TIME '000000' INTO TIME STAMP lv_ts TIME ZONE sy-zonlo.
    " O periodo congelado ainda nao vencido fica inteiro (as evidencias, as validacoes e o congelamento)
    DATA lr_per TYPE RANGE OF zaig_evid-periodo.
    SELECT DISTINCT periodo FROM zaig_evid WHERE tipo = 'CONGELA' AND congelado_ate >= @lv_hoje INTO TABLE @DATA(lt_per).
    lr_per = VALUE #( FOR p IN lt_per ( sign = 'I' option = 'EQ' low = p-periodo ) ).
    IF lr_per IS INITIAL.
      DELETE FROM zaig_evid WHERE coletado_em < @lv_ts AND tipo <> 'LIMPEZA'.
    ELSE.
      DELETE FROM zaig_evid WHERE coletado_em < @lv_ts AND tipo <> 'LIMPEZA' AND periodo NOT IN @lr_per.
    ENDIF.
    APPEND VALUE #( tabela = 'ZAIG_EVID' linhas = sy-dbcnt ) TO rt.

    lv_corte = lv_hoje - dias( ls_cfg-ret_rx ).
    DELETE FROM zaig_rx_achado WHERE dia < @lv_corte.
    APPEND VALUE #( tabela = 'ZAIG_RX_ACHADO' linhas = sy-dbcnt ) TO rt.

    " A eliminacao fica no rastro: uma evidencia por rodada, com quanto saiu de cada tabela
    DATA lt_txt TYPE string_table.
    LOOP AT rt INTO DATA(ls_r).
      APPEND |{ ls_r-tabela }={ ls_r-linhas }| TO lt_txt.
    ENDLOOP.
    evid_coletar( iv_tipo = 'LIMPEZA' iv_origem = 'J' iv_ref = 'ZAIG_LIMPEZA'
                  iv_titulo = |A retencao de { lv_hoje DATE = ISO }: o vencido apagado pelo job|
                  iv_conteudo = concat_lines_of( table = lt_txt sep = `;` ) ).
    COMMIT WORK.
  ENDMETHOD.

ENDCLASS.

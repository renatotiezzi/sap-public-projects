CLASS zcl_aig_mon_api DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Monitor MCP 3.0 (AI Governance), 25/11/2026: os dados das telas do Monitor, em JSON, para o handler
* /sap/bc/zaig/monitor (ZCL_AIG_MON_HTTP). Le o que a coleta do Raio-X e a porta gravaram:
*   os casos (ZAIG_RX_I_CASO), os achados (ZI_AIG_RX_ACHADOS), as chamadas (ZAIG_CHAMADA), as entradas
*   por fora (ZAIG_FORA), os pareceres (ZAIG_AG_RELAT), as excecoes (ZAIG_RX_EXC) e a saude (ZCL_AIG_RX_VIGIA).
* As atividades e o dossie sao dado pessoal: abrir registra a abertura (ZCL_AIG_RX_VIGIA=>REGISTRAR_DOSSIE).
  PUBLIC SECTION.
    CLASS-METHODS pode_ler RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS resumo   IMPORTING iv_de TYPE d iv_ate TYPE d RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS frase    IMPORTING iv_dia TYPE d iv_usuario TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS caso     IMPORTING iv_dia TYPE d iv_usuario TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS dossie   IMPORTING iv_dia TYPE d iv_usuario TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS chamadas IMPORTING iv_de TYPE d iv_ate TYPE d RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS saude    RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS json     IMPORTING ia_dados TYPE any RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS data_de  IMPORTING iv TYPE csequence iv_padrao TYPE d RETURNING VALUE(rv) TYPE d.
    "! As atividades do dia, guardadas na ZAIG_MON_ATIV: o dossie de um usuario movimentado leva ~30 s para ler.
    "! Dia passado nao muda; o dia de hoje vale por 30 minutos.
    CLASS-METHODS atividades
      IMPORTING iv_dia TYPE d iv_usuario TYPE csequence iv_forcar TYPE abap_bool DEFAULT abap_false
      EXPORTING ev_frase TYPE string
      RETURNING VALUE(rt) TYPE zcl_aig_mon_atividade=>ty_t_atividade.
    "! O job ZAIG_MON_AQUECER: calcula antes as atividades dos casos de hoje e de ontem (os cartoes abrem na hora)
    CLASS-METHODS aquecer IMPORTING iv_max TYPE i DEFAULT 60 RETURNING VALUE(rv) TYPE i.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_num,
             chave TYPE string,
             valor TYPE i,
           END OF ty_num,
           ty_t_num TYPE STANDARD TABLE OF ty_num WITH EMPTY KEY.
    TYPES: BEGIN OF ty_ponto,
             rotulo     TYPE string,
             casos      TYPE i,
             graves     TYPE i,
             permitidas TYPE i,
             barradas   TYPE i,
             fora       TYPE i,
           END OF ty_ponto,
           ty_t_ponto TYPE STANDARD TABLE OF ty_ponto WITH EMPTY KEY.
    TYPES: BEGIN OF ty_regra_caso,
             regra     TYPE string,
             nome      TYPE string,
             gravidade TYPE string,
             vezes     TYPE i,
           END OF ty_regra_caso,
           ty_t_regra_caso TYPE STANDARD TABLE OF ty_regra_caso WITH EMPTY KEY.
    TYPES: BEGIN OF ty_caso,
             dia          TYPE string,
             dia_txt      TYPE string,
             usuario      TYPE string,
             tipo         TYPE string,
             agente       TYPE string,
             gravidade    TYPE string,
             gravidade_num TYPE i,
             regras       TYPE ty_t_regra_caso,
             frase        TYPE string,
             porque       TYPE string,
             vezes        TYPE i,
             de           TYPE string,
             ate          TYPE string,
             parecer      TYPE string,
           END OF ty_caso,
           ty_t_caso TYPE STANDARD TABLE OF ty_caso WITH EMPTY KEY.
    TYPES: BEGIN OF ty_evento,
             dia      TYPE string,
             hora     TYPE string,
             ordem    TYPE string,
             tipo     TYPE string,
             cor      TYPE string,
             icone    TYPE string,
             quem     TYPE string,
             titulo   TYPE string,
             detalhe  TYPE string,
           END OF ty_evento,
           ty_t_evento TYPE STANDARD TABLE OF ty_evento WITH EMPTY KEY.
    CLASS-METHODS dia_txt   IMPORTING iv TYPE d RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS dia_iso   IMPORTING iv TYPE d RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS hora_txt  IMPORTING iv TYPE t RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS hora_de14 IMPORTING iv TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS tipo_de
      IMPORTING iv_usuario TYPE csequence iv_tipo TYPE csequence
      EXPORTING ev_tipo TYPE string ev_agente TYPE string.
    CLASS-METHODS grav_txt  IMPORTING iv TYPE i RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS legivel   IMPORTING iv TYPE csequence RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS acao      IMPORTING iv_metodo TYPE csequence iv_ferramenta TYPE csequence RETURNING VALUE(rv) TYPE string.
ENDCLASS.

CLASS zcl_aig_mon_api IMPLEMENTATION.
  METHOD pode_ler.
    " Desde 27/11/2026 (P1): ZAIG_GOV VER, ou o S_ADMI_FCD AUDD de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_ver ).
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia_dados compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.

  METHOD data_de.
    DATA(lv) = replace( val = CONV string( iv ) sub = `-` with = `` occ = 0 ).
    IF strlen( lv ) = 8 AND lv CO '0123456789'.
      rv = lv.
    ELSE.
      rv = iv_padrao.
    ENDIF.
  ENDMETHOD.

  METHOD dia_txt.
    DATA(lt) = VALUE string_table( ( `dom` ) ( `seg` ) ( `ter` ) ( `qua` ) ( `qui` ) ( `sex` ) ( `sáb` ) ).
    DATA lv_dow TYPE p.
    " 01.01.1900 foi segunda-feira
    lv_dow = ( iv - CONV d( '19000101' ) ) MOD 7.
    DATA(lv_idx) = CONV i( ( lv_dow + 1 ) MOD 7 + 1 ).
    rv = |{ iv+6(2) }/{ iv+4(2) } { lt[ lv_idx ] }|.
  ENDMETHOD.

  METHOD dia_iso.
    rv = |{ iv(4) }-{ iv+4(2) }-{ iv+6(2) }|.
  ENDMETHOD.

  METHOD hora_txt.
    rv = |{ iv(2) }:{ iv+2(2) }|.
  ENDMETHOD.

  METHOD hora_de14.
    " AAAAMMDDHHMMSS -> HH:MM
    IF strlen( iv ) >= 12.
      rv = |{ iv+8(2) }:{ iv+10(2) }|.
    ENDIF.
  ENDMETHOD.

  METHOD legivel.
    " O PCRE do ABAP liga o modo estendido (o espaco no padrao e ignorado): espaco no padrao e \s.
    " Os textos da saude vem da vigia sem acento e com o carimbo cheio: aqui ficam legiveis
    rv = condense( CONV string( iv ) ).
    DATA(lt_par) = VALUE string_table(
      ( `\bLicenca\b|Licença` ) ( `\bValida\b|Válida` ) ( `\bExcecoes\b|Exceções` ) ( `\bexcecao\(oes\)|exceção(ões)` )
      ( `\bexcecao\b|exceção` ) ( `\bultima\b|última` ) ( `\bultimas\b|últimas` ) ( `\bUltima\b|Última` )
      ( `\bentao\b|então` ) ( `\bnao\b|não` ) ( `\bConfiguracao\b|Configuração` ) ( `\bconfiguracao\b|configuração` )
      ( `\bproxima\b|próxima` ) ( `\bDossie\b|Dossiê` ) ( `\bdossie\b|dossiê` ) ( `\bate\b|até` ) ( `\bdia\(s\)\)|dia(s))` )
      ( `\bja\b|já` ) ( `\bmais\svelha\se\sde\b|mais velha é de` )
      ( `\bguarda\se\sde\b|guarda é de` ) ( `\bnumero\b|número` )
      ( `RIEVO\s*\(laboratorio\)|o ambiente de teste (laboratório)` ) ( `\blaboratorio\b|laboratório` ) ).
    LOOP AT lt_par INTO DATA(lv_par).
      SPLIT lv_par AT `|` INTO DATA(lv_de) DATA(lv_para).
      REPLACE ALL OCCURRENCES OF PCRE lv_de IN rv WITH lv_para.
    ENDLOOP.
    " 25.11.2026 08:22:00,9103200 -> 25.11.2026 08:22
    REPLACE ALL OCCURRENCES OF PCRE `(\d{2}:\d{2}):\d{2},\d+` IN rv WITH `$1`.
  ENDMETHOD.

  METHOD acao.
    " A chamada de protocolo (sem ferramenta) em frase: abrir a conexao, pedir a lista de ferramentas
    IF iv_ferramenta IS NOT INITIAL.
      rv = iv_ferramenta.
      RETURN.
    ENDIF.
    rv = SWITCH #( condense( CONV string( iv_metodo ) )
      WHEN `initialize`                THEN `Abriu a conexão`
      WHEN `tools/list`                THEN `Pediu a lista de ferramentas`
      WHEN `notifications/initialized` THEN `Confirmou a conexão`
      WHEN `ping`                      THEN `Conferiu se a porta responde`
      WHEN `server/discover`           THEN `Procurou os dados do servidor`
      WHEN `resources/list`            THEN `Pediu a lista de recursos`
      WHEN `prompts/list`              THEN `Pediu a lista de prompts`
      WHEN ``                          THEN `Chamada sem método`
      ELSE iv_metodo ).
  ENDMETHOD.

  METHOD grav_txt.
    rv = SWITCH #( iv WHEN 3 THEN `Crítica` WHEN 2 THEN `Alta` WHEN 1 THEN `Média` ELSE `Baixa` ).
  ENDMETHOD.

  METHOD tipo_de.
    " IA cadastrada so quando o usuario nao e de uma pessoa: o usuario de dialogo de uma pessoa que tambem
    " serve a uma IA de teste continua sendo a pessoa (a IA aparece como nota)
    ev_tipo = iv_tipo.
    SELECT SINGLE nome FROM zaig_agente WHERE usuario = @iv_usuario INTO @DATA(lv_nome).
    IF sy-subrc = 0.
      ev_agente = lv_nome.
      IF iv_tipo <> `Pessoa`.
        ev_tipo = `IA cadastrada`.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD resumo.
    DATA lt_casos   TYPE ty_t_caso.
    DATA lt_eventos TYPE ty_t_evento.
    DATA lt_serie   TYPE ty_t_ponto.
    DATA(lv_um_dia) = xsdbool( iv_de = iv_ate ).

    " Os casos do periodo (um usuario num dia, so o que esta em aberto)
    SELECT Dia, Usuario, TipoUsuario, GravidadeNum, Regras, Vezes, Primeiro, Ultimo
           FROM zaig_rx_i_caso WHERE Dia BETWEEN @iv_de AND @iv_ate
           ORDER BY GravidadeNum DESCENDING, Vezes DESCENDING
           INTO TABLE @DATA(lt_c).
    SELECT Dia, Usuario, Regra, MAX( GravidadeNum ) AS g, SUM( Quantidade ) AS q
           FROM zi_aig_rx_achados WITH PRIVILEGED ACCESS
           WHERE Dia BETWEEN @iv_de AND @iv_ate AND Situacao = 'Aberto'
           GROUP BY Dia, Usuario, Regra
           INTO TABLE @DATA(lt_r).
    SORT lt_r BY Dia Usuario g DESCENDING q DESCENDING.
    SELECT objeto_id, titulo, veredito FROM zaig_ag_relat
           WHERE dia BETWEEN @iv_de AND @iv_ate INTO TABLE @DATA(lt_par).

    DATA lv_graves TYPE i.
    LOOP AT lt_c INTO DATA(ls_c).
      IF ls_c-GravidadeNum >= 2.
        lv_graves += 1.
      ENDIF.
      IF lines( lt_casos ) >= 120.
        CONTINUE.
      ENDIF.
      DATA(ls_caso) = VALUE ty_caso( dia = dia_iso( ls_c-Dia ) dia_txt = dia_txt( ls_c-Dia ) usuario = ls_c-Usuario
                                     gravidade_num = ls_c-GravidadeNum gravidade = grav_txt( CONV #( ls_c-GravidadeNum ) )
                                     vezes = ls_c-Vezes de = hora_de14( ls_c-Primeiro ) ate = hora_de14( ls_c-Ultimo ) ).
      tipo_de( EXPORTING iv_usuario = ls_c-Usuario iv_tipo = ls_c-TipoUsuario
               IMPORTING ev_tipo = ls_caso-tipo ev_agente = ls_caso-agente ).
      DATA lv_nomes TYPE string.
      CLEAR lv_nomes.
      LOOP AT lt_r INTO DATA(ls_r) WHERE Dia = ls_c-Dia AND Usuario = ls_c-Usuario.
        DATA(ls_def) = zcl_aig_mon_porque=>regra( ls_r-Regra ).
        APPEND VALUE #( regra = ls_r-Regra nome = ls_def-nome gravidade = grav_txt( CONV #( ls_r-g ) ) vezes = ls_r-q ) TO ls_caso-regras.
        IF lines( ls_caso-regras ) = 1.
          ls_caso-porque = ls_def-porque.
        ENDIF.
        IF lines( ls_caso-regras ) <= 3.
          lv_nomes = COND #( WHEN lv_nomes IS INITIAL THEN to_lower( ls_def-nome ) ELSE |{ lv_nomes }; { to_lower( ls_def-nome ) }| ).
        ENDIF.
      ENDLOOP.
      ls_caso-frase = |{ ls_caso-de } a { ls_caso-ate }: { lv_nomes }|.
      DATA(lv_obj) = |{ ls_c-Dia }/{ ls_c-Usuario }|.
      READ TABLE lt_par INTO DATA(ls_p) WITH KEY objeto_id = lv_obj.
      IF sy-subrc = 0.
        ls_caso-parecer = |{ ls_p-veredito }: { ls_p-titulo }|.
      ENDIF.
      APPEND ls_caso TO lt_casos.
    ENDLOOP.

    " As chamadas pela porta e as entradas por fora
    SELECT dia, hora, agente_id, usuario, ferramenta, alvo, resultado, motivo, regra FROM zaig_chamada
           WHERE dia BETWEEN @iv_de AND @iv_ate
             AND ( metodo = 'tools/call' OR resultado = 'B' ) " a regra unica de chamada (F6, 25/11)
           INTO TABLE @DATA(lt_ch).
    SELECT dia, hora, agente_id, usuario, regra, nome_regra, gravidade, qtd, detalhe FROM zaig_fora
           WHERE dia BETWEEN @iv_de AND @iv_ate INTO TABLE @DATA(lt_fo).
    SELECT agente_id, nome FROM zaig_agente INTO TABLE @DATA(lt_ag).
    DATA lv_perm TYPE i.
    DATA lv_barr TYPE i.
    DATA lv_fora TYPE i.
    LOOP AT lt_ch INTO DATA(ls_ch).
      IF ls_ch-resultado = 'B'.
        lv_barr += 1.
      ELSEIF ls_ch-resultado = 'P'.
        lv_perm += 1.
      ENDIF.
    ENDLOOP.
    lv_fora = lines( lt_fo ).

    " A serie: por hora num dia, por dia num periodo
    IF lv_um_dia = abap_true.
      DO 24 TIMES.
        APPEND VALUE #( rotulo = |{ sy-index - 1 }| ) TO lt_serie.
      ENDDO.
      SELECT Hora, GravidadeNum FROM zi_aig_rx_achados WITH PRIVILEGED ACCESS
             WHERE Dia = @iv_de AND Situacao = 'Aberto' INTO TABLE @DATA(lt_ah).
      LOOP AT lt_ah INTO DATA(ls_ah).
        DATA(lv_i) = CONV i( ls_ah-Hora(2) ) + 1.
        lt_serie[ lv_i ]-casos += 1.
        IF ls_ah-GravidadeNum >= 2.
          lt_serie[ lv_i ]-graves += 1.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_ch INTO ls_ch.
        lv_i = CONV i( ls_ch-hora(2) ) + 1.
        IF ls_ch-resultado = 'B'.
          lt_serie[ lv_i ]-barradas += 1.
        ELSE.
          lt_serie[ lv_i ]-permitidas += 1.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_fo INTO DATA(ls_fo).
        lv_i = CONV i( ls_fo-hora(2) ) + 1.
        lt_serie[ lv_i ]-fora += 1.
      ENDLOOP.
    ELSE.
      DATA(lv_d) = iv_de.
      WHILE lv_d <= iv_ate.
        DATA(ls_pt) = VALUE ty_ponto( rotulo = dia_txt( lv_d ) ).
        LOOP AT lt_c INTO ls_c WHERE Dia = lv_d.
          ls_pt-casos += 1.
          IF ls_c-GravidadeNum >= 2.
            ls_pt-graves += 1.
          ENDIF.
        ENDLOOP.
        LOOP AT lt_ch INTO ls_ch WHERE dia = lv_d.
          IF ls_ch-resultado = 'B'.
            ls_pt-barradas += 1.
          ELSE.
            ls_pt-permitidas += 1.
          ENDIF.
        ENDLOOP.
        LOOP AT lt_fo INTO ls_fo WHERE dia = lv_d.
          ls_pt-fora += 1.
        ENDLOOP.
        APPEND ls_pt TO lt_serie.
        lv_d += 1.
      ENDWHILE.
    ENDIF.

    " A linha do tempo: os achados graves, as barradas e as entradas por fora, os mais recentes
    SELECT Dia, Hora, Usuario, Regra, GravidadeNum, Quantidade, Detalhe FROM zi_aig_rx_achados WITH PRIVILEGED ACCESS
           WHERE Dia BETWEEN @iv_de AND @iv_ate AND Situacao = 'Aberto' AND GravidadeNum >= 2
           ORDER BY Dia DESCENDING, Hora DESCENDING
           INTO TABLE @DATA(lt_ev) UP TO 40 ROWS.
    LOOP AT lt_ev INTO DATA(ls_ev).
      DATA(ls_rg) = zcl_aig_mon_porque=>regra( ls_ev-Regra ).
      APPEND VALUE #( dia = dia_txt( ls_ev-Dia ) hora = hora_txt( ls_ev-Hora ) ordem = |{ ls_ev-Dia }{ ls_ev-Hora }|
                      tipo = `Raio-X` cor = COND #( WHEN ls_ev-GravidadeNum = 3 THEN `vermelho` ELSE `laranja` )
                      icone = ls_rg-icone quem = ls_ev-Usuario
                      titulo = |{ ls_ev-Regra } { ls_rg-nome } ({ ls_ev-Quantidade }x)| detalhe = ls_ev-Detalhe ) TO lt_eventos.
    ENDLOOP.
    LOOP AT lt_ch INTO ls_ch WHERE resultado = 'B'.
      APPEND VALUE #( dia = dia_txt( ls_ch-dia ) hora = hora_txt( ls_ch-hora ) ordem = |{ ls_ch-dia }{ ls_ch-hora }|
                      tipo = `Porta MCP` cor = `vermelho` icone = `sap-icon://decline`
                      quem = VALUE #( lt_ag[ agente_id = ls_ch-agente_id ]-nome DEFAULT ls_ch-agente_id )
                      titulo = |Barrada: { ls_ch-ferramenta } { ls_ch-alvo }|
                      detalhe = COND #( WHEN ls_ch-regra IS NOT INITIAL
                                        THEN |{ zcl_aig_catalogo=>rotulo( iv_id = ls_ch-regra iv_origem = zcl_aig_catalogo=>c_porta ) }. { zcl_aig_mon_porque=>motivo( ls_ch-motivo ) }|
                                        ELSE zcl_aig_mon_porque=>motivo( ls_ch-motivo ) ) ) TO lt_eventos.
    ENDLOOP.
    LOOP AT lt_fo INTO ls_fo.
      APPEND VALUE #( dia = dia_txt( ls_fo-dia ) hora = hora_txt( ls_fo-hora ) ordem = |{ ls_fo-dia }{ ls_fo-hora }|
                      tipo = `Por fora da porta` cor = `laranja` icone = `sap-icon://journey-arrive`
                      quem = VALUE #( lt_ag[ agente_id = ls_fo-agente_id ]-nome DEFAULT ls_fo-agente_id )
                      titulo = |F01 { zcl_aig_catalogo=>titulo( 'F01' ) }: pela { zcl_aig_catalogo=>rotulo( iv_id = ls_fo-regra iv_origem = zcl_aig_catalogo=>c_log ) } ({ ls_fo-qtd }x)|
                      detalhe = ls_fo-detalhe ) TO lt_eventos.
    ENDLOOP.
    SORT lt_eventos BY ordem DESCENDING.
    DELETE lt_eventos FROM 41.

    " A ultima coleta
    SELECT MAX( coletado_em ) FROM zaig_rx_achado INTO @DATA(lv_col).
    DATA lv_ts TYPE timestamp.
    lv_ts = lv_col.
    CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE DATA(lv_cd) TIME DATA(lv_ct).

    TYPES: BEGIN OF ty_out,
             de        TYPE string,
             ate       TYPE string,
             periodo   TYPE string,
             um_dia    TYPE abap_bool,
             coleta    TYPE string,
             numeros   TYPE ty_t_num,
             serie     TYPE ty_t_ponto,
             eventos   TYPE ty_t_evento,
             casos     TYPE ty_t_caso,
             total_casos TYPE i,
           END OF ty_out.
    DATA(ls_out) = VALUE ty_out(
      de = dia_iso( iv_de ) ate = dia_iso( iv_ate ) um_dia = lv_um_dia
      periodo = COND #( WHEN lv_um_dia = abap_true THEN |{ iv_de+6(2) }/{ iv_de+4(2) }/{ iv_de(4) }|
                        ELSE |{ iv_de+6(2) }/{ iv_de+4(2) } a { iv_ate+6(2) }/{ iv_ate+4(2) }/{ iv_ate(4) }| )
      coleta = COND #( WHEN lv_ts IS INITIAL THEN `` ELSE |{ lv_cd+6(2) }/{ lv_cd+4(2) } { lv_ct(2) }:{ lv_ct+2(2) }| )
      numeros = VALUE #( ( chave = `casos` valor = lines( lt_c ) ) ( chave = `graves` valor = lv_graves )
                         ( chave = `permitidas` valor = lv_perm ) ( chave = `barradas` valor = lv_barr )
                         ( chave = `fora` valor = lv_fora ) )
      serie = lt_serie eventos = lt_eventos casos = lt_casos total_casos = lines( lt_c ) ).
    rv = json( ls_out ).
  ENDMETHOD.

  METHOD atividades.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    SELECT SINGLE calculado, frase, dados FROM zaig_mon_ativ WHERE dia = @iv_dia AND usuario = @iv_usuario INTO @DATA(ls_c).
    IF sy-subrc = 0 AND iv_forcar = abap_false
       AND ( iv_dia < sy-datum OR cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = ls_c-calculado ) < 1800 ).
      /ui2/cl_json=>deserialize( EXPORTING json = ls_c-dados CHANGING data = rt ).
      ev_frase = ls_c-frase.
      RETURN.
    ENDIF.
    rt = zcl_aig_mon_atividade=>do_dia( iv_usuario = CONV #( iv_usuario ) iv_dia = iv_dia ).
    " A frase do cartao: o bloco com mais registros, a primeira acao dele, curta
    DATA(lt_ord) = rt.
    SORT lt_ord BY vezes DESCENDING.
    READ TABLE lt_ord INTO DATA(ls_top) INDEX 1.
    IF sy-subrc = 0.
      DATA(lv_res) = condense( CONV string( ls_top-resumo ) ).
      SPLIT lv_res AT ';' INTO DATA(lv_1) DATA(lv_2) DATA(lv_resto).
      DATA(lv_canal) = condense( CONV string( ls_top-canal ) ).
      " o canal vem em ate 40 letras ("RFC + Log de auditoria + Processo em fun"): fica so o primeiro
      SPLIT lv_canal AT ` + ` INTO lv_canal DATA(lv_outros).
      IF lv_outros IS NOT INITIAL.
        lv_canal = |{ lv_canal } e outros|.
      ENDIF.
      ev_frase = |{ ls_top-de(5) } a { ls_top-ate(5) } · { lv_canal }: { condense( lv_1 ) }|.
      IF lv_2 IS NOT INITIAL.
        ev_frase = |{ ev_frase }; { condense( lv_2 ) }|.
      ENDIF.
      IF lines( rt ) > 1.
        ev_frase = |{ ev_frase } (e mais { lines( rt ) - 1 } bloco(s))|.
      ENDIF.
      IF strlen( ev_frase ) > 250.
        ev_frase = ev_frase(247) && `...`.
      ENDIF.
    ENDIF.
    DATA(ls_novo) = VALUE zaig_mon_ativ( dia = iv_dia usuario = iv_usuario calculado = lv_agora blocos = lines( rt )
                                         frase = ev_frase dados = /ui2/cl_json=>serialize( data = rt ) ).
    MODIFY zaig_mon_ativ FROM @ls_novo.
    COMMIT WORK.
  ENDMETHOD.

  METHOD aquecer.
    DATA(lv_ontem) = CONV d( sy-datum - 1 ).
    SELECT Dia, Usuario FROM zaig_rx_i_caso WHERE Dia BETWEEN @lv_ontem AND @sy-datum
           ORDER BY GravidadeNum DESCENDING, Vezes DESCENDING
           INTO TABLE @DATA(lt_c) UP TO @iv_max ROWS.
    LOOP AT lt_c INTO DATA(ls_c).
      atividades( iv_dia = ls_c-Dia iv_usuario = ls_c-Usuario ).
      rv += 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD frase.
    " A frase do cartao (dado pessoal: registra a abertura)
    DATA lv_txt TYPE string.
    DATA(lt_at) = atividades( EXPORTING iv_dia = iv_dia iv_usuario = iv_usuario IMPORTING ev_frase = lv_txt ).
    zcl_aig_rx_vigia=>registrar_dossie( iv_usuario = iv_usuario iv_dia = iv_dia iv_de = '000000' iv_ate = '235959'
                                        iv_linhas = lines( lt_at ) ).
    TYPES: BEGIN OF ty_f, frase TYPE string, blocos TYPE i, END OF ty_f.
    rv = json( VALUE ty_f( frase = lv_txt blocos = lines( lt_at ) ) ).
  ENDMETHOD.

  METHOD caso.
    TYPES: BEGIN OF ty_ativ,
             de     TYPE string,
             ate    TYPE string,
             canal  TYPE string,
             icone  TYPE string,
             resumo TYPE string,
             vezes  TYPE i,
             ip     TYPE string,
           END OF ty_ativ.
    TYPES: BEGIN OF ty_ach,
             hora      TYPE string,
             regra     TYPE string,
             nome      TYPE string,
             gravidade TYPE string,
             cor       TYPE string,
             icone     TYPE string,
             vezes     TYPE i,
             ip        TYPE string,
             detalhe   TYPE string,
             aceito    TYPE abap_bool,
             porque    TYPE string,
             o_que_ver TYPE string,
           END OF ty_ach.
    TYPES: BEGIN OF ty_ch,
             hora       TYPE string,
             ferramenta TYPE string,
             alvo       TYPE string,
             barrada    TYPE abap_bool,
             motivo     TYPE string,
           END OF ty_ch.
    TYPES: BEGIN OF ty_par,
             veredito     TYPE string,
             gravidade    TYPE string,
             titulo       TYPE string,
             texto        TYPE string,
             recomendacao TYPE string,
           END OF ty_par.
    TYPES: BEGIN OF ty_out,
             dia        TYPE string,
             dia_txt    TYPE string,
             usuario    TYPE string,
             tipo       TYPE string,
             agente     TYPE string,
             gravidade  TYPE string,
             gravidade_num TYPE i,
             resumo     TYPE string,
             atividades TYPE STANDARD TABLE OF ty_ativ WITH EMPTY KEY,
             achados    TYPE STANDARD TABLE OF ty_ach WITH EMPTY KEY,
             chamadas   TYPE STANDARD TABLE OF ty_ch WITH EMPTY KEY,
             parecer    TYPE ty_par,
             tem_parecer TYPE abap_bool,
           END OF ty_out.
    DATA ls_out TYPE ty_out.
    ls_out-dia = dia_iso( iv_dia ).
    DATA(lv_sem) = substring( val = dia_txt( iv_dia ) off = 6 ).
    ls_out-dia_txt = |{ lv_sem }, { iv_dia+6(2) }/{ iv_dia+4(2) }/{ iv_dia(4) }|.
    ls_out-usuario = iv_usuario.

    " Os achados (abertos e aceitos), com o porque de cada regra
    SELECT Hora, Regra, GravidadeNum, Quantidade, Ip, Detalhe, Situacao, TipoUsuario
           FROM zi_aig_rx_achados WITH PRIVILEGED ACCESS
           WHERE Dia = @iv_dia AND Usuario = @iv_usuario
           ORDER BY GravidadeNum DESCENDING, Hora
           INTO TABLE @DATA(lt_a).
    " Um cartao por regra (e situacao): as horas, as origens e os detalhes juntos
    DATA lv_tipo TYPE string.
    LOOP AT lt_a INTO DATA(ls_a).
      lv_tipo = ls_a-TipoUsuario.
      DATA(lv_aceito) = xsdbool( ls_a-Situacao <> 'Aberto' ).
      IF lv_aceito = abap_false AND ls_a-GravidadeNum > ls_out-gravidade_num.
        ls_out-gravidade_num = ls_a-GravidadeNum.
      ENDIF.
      READ TABLE ls_out-achados ASSIGNING FIELD-SYMBOL(<ach>) WITH KEY regra = ls_a-Regra aceito = lv_aceito.
      IF sy-subrc <> 0.
        DATA(ls_rg) = zcl_aig_mon_porque=>regra( ls_a-Regra ).
        APPEND VALUE #( regra = ls_a-Regra nome = ls_rg-nome gravidade = grav_txt( CONV #( ls_a-GravidadeNum ) )
                        cor = SWITCH #( ls_a-GravidadeNum WHEN 3 THEN `vermelho` WHEN 2 THEN `laranja` WHEN 1 THEN `amarelo` ELSE `cinza` )
                        icone = ls_rg-icone aceito = lv_aceito porque = ls_rg-porque o_que_ver = ls_rg-o_que_ver ) TO ls_out-achados ASSIGNING <ach>.
      ENDIF.
      <ach>-vezes += ls_a-Quantidade.
      DATA(lv_h) = hora_txt( ls_a-Hora ).
      IF NOT <ach>-hora CS lv_h.
        <ach>-hora = COND #( WHEN <ach>-hora IS INITIAL THEN lv_h ELSE |{ <ach>-hora }, { lv_h }| ).
      ENDIF.
      DATA(lv_ip) = condense( CONV string( ls_a-Ip ) ).
      IF lv_ip IS NOT INITIAL AND NOT <ach>-ip CS lv_ip.
        <ach>-ip = COND #( WHEN <ach>-ip IS INITIAL THEN lv_ip ELSE |{ <ach>-ip }, { lv_ip }| ).
      ENDIF.
      DATA(lv_det) = condense( CONV string( ls_a-Detalhe ) ).
      IF lv_det IS NOT INITIAL AND NOT <ach>-detalhe CS lv_det AND strlen( <ach>-detalhe ) < 400.
        <ach>-detalhe = COND #( WHEN <ach>-detalhe IS INITIAL THEN lv_det ELSE |{ <ach>-detalhe } · { lv_det }| ).
      ENDIF.
    ENDLOOP.
    ls_out-gravidade = grav_txt( ls_out-gravidade_num ).
    tipo_de( EXPORTING iv_usuario = iv_usuario iv_tipo = lv_tipo IMPORTING ev_tipo = ls_out-tipo ev_agente = ls_out-agente ).

    " As atividades do dia (o dossie em blocos); abrir registra
    DATA(lt_at) = atividades( iv_dia = iv_dia iv_usuario = iv_usuario ).
    zcl_aig_rx_vigia=>registrar_dossie( iv_usuario = iv_usuario iv_dia = iv_dia iv_de = '000000' iv_ate = '235959'
                                        iv_linhas = lines( lt_at ) ).
    LOOP AT lt_at INTO DATA(ls_at).
      DATA(lv_canal) = condense( CONV string( ls_at-canal ) ).
      APPEND VALUE #( de = ls_at-de(5) ate = ls_at-ate(5) canal = lv_canal resumo = condense( CONV string( ls_at-resumo ) )
                      vezes = ls_at-vezes ip = condense( CONV string( ls_at-ip ) )
                      icone = COND #( WHEN lv_canal CS `Eclipse` OR lv_canal CS `ADT` THEN `sap-icon://source-code`
                                      WHEN lv_canal CS `GUI` THEN `sap-icon://sys-monitor`
                                      WHEN lv_canal CS `RFC` THEN `sap-icon://connected`
                                      WHEN lv_canal CS `OData` OR lv_canal CS `Fiori` THEN `sap-icon://cloud`
                                      WHEN lv_canal CS `MCP` OR lv_canal CS `IA` THEN `sap-icon://da-2`
                                      ELSE `sap-icon://activity-items` ) ) TO ls_out-atividades.
    ENDLOOP.

    " O resumo em frase
    DATA(lv_abertos) = REDUCE i( INIT n = 0 FOR a IN ls_out-achados WHERE ( aceito = abap_false ) NEXT n = n + 1 ).
    ls_out-resumo = |{ COND #( WHEN ls_out-tipo = `IA cadastrada` THEN ls_out-agente ELSE iv_usuario ) } teve |
                 && |{ lines( ls_out-atividades ) } bloco(s) de atividade e { lv_abertos } regra(s) do Raio-X em aberto|.
    IF ls_out-achados IS NOT INITIAL AND ls_out-achados[ 1 ]-aceito = abap_false.
      ls_out-resumo = |{ ls_out-resumo }. O mais grave: { ls_out-achados[ 1 ]-nome }.|.
    ELSE.
      ls_out-resumo = |{ ls_out-resumo }.|.
    ENDIF.

    " As chamadas pela porta do usuario no dia
    SELECT hora, metodo, ferramenta, alvo, resultado, motivo FROM zaig_chamada
           WHERE dia = @iv_dia AND usuario = @iv_usuario ORDER BY hora DESCENDING
           INTO TABLE @DATA(lt_ch) UP TO 100 ROWS.
    LOOP AT lt_ch INTO DATA(ls_ch).
      APPEND VALUE #( hora = hora_txt( ls_ch-hora ) ferramenta = acao( iv_metodo = ls_ch-metodo iv_ferramenta = ls_ch-ferramenta ) alvo = ls_ch-alvo
                      barrada = xsdbool( ls_ch-resultado = 'B' ) motivo = zcl_aig_mon_porque=>motivo( ls_ch-motivo ) ) TO ls_out-chamadas.
    ENDLOOP.

    " O parecer do Investigador, se houver
    DATA(lv_obj) = |{ iv_dia }/{ iv_usuario }|.
    SELECT veredito, gravidade, titulo, texto, recomendacao FROM zaig_ag_relat
           WHERE objeto_id = @lv_obj ORDER BY criado DESCENDING
           INTO TABLE @DATA(lt_p) UP TO 1 ROWS.
    IF lt_p IS NOT INITIAL.
      ls_out-tem_parecer = abap_true.
      ls_out-parecer = CORRESPONDING #( lt_p[ 1 ] ).
    ENDIF.
    rv = json( ls_out ).
  ENDMETHOD.

  METHOD dossie.
    TYPES: BEGIN OF ty_l, quando TYPE string, fonte TYPE string, ip TYPE string, o_que TYPE string, END OF ty_l.
    DATA lt_out TYPE STANDARD TABLE OF ty_l WITH EMPTY KEY.
    DATA lt_lin TYPE zcl_aig_rx_regras=>ty_t_dossie.
    DATA lv_f   TYPE string.
    zcl_aig_rx_regras=>dossie( EXPORTING iv_usuario = CONV #( iv_usuario ) iv_de = iv_dia iv_hora_de = '000000'
                                         iv_ate = iv_dia iv_hora_ate = '235959'
                               IMPORTING et_linhas = lt_lin ev_filtro_sal = lv_f ).
    IF zcl_aig_rx_vigia=>registrar_dossie( iv_usuario = iv_usuario iv_dia = iv_dia iv_de = '000000' iv_ate = '235959'
                                           iv_linhas = lines( lt_lin ) ) = abap_false.
      rv = `{"linhas":[],"total":0,"mensagem":"Não foi possível registrar a abertura; por isso o dossiê não foi mostrado."}`.
      RETURN.
    ENDIF.
    LOOP AT lt_lin INTO DATA(ls) TO 500.
      APPEND VALUE #( quando = ls-quando fonte = ls-fonte ip = ls-ip o_que = ls-o_que ) TO lt_out.
    ENDLOOP.
    TYPES: BEGIN OF ty_o, linhas LIKE lt_out, total TYPE i, mensagem TYPE string, END OF ty_o.
    rv = json( VALUE ty_o( linhas = lt_out total = lines( lt_lin )
                           mensagem = COND #( WHEN lines( lt_lin ) > 500 THEN |Mostrando 500 de { lines( lt_lin ) } linhas.| ) ) ).
  ENDMETHOD.

  METHOD chamadas.
    TYPES: BEGIN OF ty_ch,
             dia        TYPE string,
             hora       TYPE string,
             agente     TYPE string,
             usuario    TYPE string,
             ferramenta TYPE string,
             alvo       TYPE string,
             resultado  TYPE string,
             cor        TYPE string,
             motivo     TYPE string,
             linhas     TYPE i,
             ms         TYPE i,
           END OF ty_ch.
    TYPES: BEGIN OF ty_ag, agente TYPE string, permitidas TYPE i, barradas TYPE i, erros TYPE i, END OF ty_ag.
    TYPES: BEGIN OF ty_out,
             serie   TYPE ty_t_ponto,
             lista   TYPE STANDARD TABLE OF ty_ch WITH EMPTY KEY,
             agentes TYPE STANDARD TABLE OF ty_ag WITH EMPTY KEY,
             total   TYPE i,
             permitidas TYPE i,
             barradas TYPE i,
             erros   TYPE i,
           END OF ty_out.
    DATA ls_out TYPE ty_out.
    DO 24 TIMES.
      APPEND VALUE #( rotulo = |{ sy-index - 1 }| ) TO ls_out-serie.
    ENDDO.
    SELECT agente_id, nome FROM zaig_agente INTO TABLE @DATA(lt_ag).
    SELECT dia, hora, agente_id, usuario, metodo, ferramenta, alvo, resultado, motivo, linhas, duracao_ms FROM zaig_chamada
           WHERE dia BETWEEN @iv_de AND @iv_ate AND ( metodo = 'tools/call' OR resultado = 'B' )
           ORDER BY dia DESCENDING, hora DESCENDING INTO TABLE @DATA(lt_ch).
    LOOP AT lt_ch INTO DATA(ls).
      DATA(lv_i) = CONV i( ls-hora(2) ) + 1.
      DATA(lv_nome) = CONV string( VALUE #( lt_ag[ agente_id = ls-agente_id ]-nome DEFAULT ls-agente_id ) ).
      " Sem agente na chamada: o mesmo grupo das outras telas (auditoria de 25/11: aparecia sem nome no grafico)
      IF ls-motivo = 'SEM_LICENCA'.
        lv_nome = `(sem licença)`.
      ELSEIF lv_nome IS INITIAL.
        lv_nome = COND #( WHEN ls-usuario IS INITIAL THEN `(sem agente)` ELSE |Usuário { ls-usuario } (sem cadastro)| ).
      ENDIF.
      READ TABLE ls_out-agentes ASSIGNING FIELD-SYMBOL(<ag>) WITH KEY agente = lv_nome.
      IF sy-subrc <> 0.
        APPEND VALUE #( agente = lv_nome ) TO ls_out-agentes ASSIGNING <ag>.
      ENDIF.
      CASE ls-resultado.
        WHEN 'B'.
          ls_out-serie[ lv_i ]-barradas += 1. ls_out-barradas += 1. <ag>-barradas += 1.
        WHEN 'P'.
          ls_out-serie[ lv_i ]-permitidas += 1. ls_out-permitidas += 1. <ag>-permitidas += 1.
        WHEN OTHERS.
          ls_out-serie[ lv_i ]-fora += 1. ls_out-erros += 1. <ag>-erros += 1.
      ENDCASE.
      IF lines( ls_out-lista ) < 200.
        APPEND VALUE #( dia = dia_txt( ls-dia ) hora = hora_txt( ls-hora ) agente = lv_nome usuario = ls-usuario
                        ferramenta = acao( iv_metodo = ls-metodo iv_ferramenta = ls-ferramenta ) alvo = ls-alvo
                        resultado = SWITCH #( ls-resultado WHEN 'B' THEN `Barrada` WHEN 'P' THEN `Permitida` ELSE `Erro` )
                        cor = SWITCH #( ls-resultado WHEN 'B' THEN `vermelho` WHEN 'P' THEN `verde` ELSE `cinza` )
                        motivo = zcl_aig_mon_porque=>motivo( ls-motivo ) linhas = ls-linhas ms = ls-duracao_ms ) TO ls_out-lista.
      ENDIF.
    ENDLOOP.
    ls_out-total = lines( lt_ch ).
    SORT ls_out-agentes BY permitidas DESCENDING.
    rv = json( ls_out ).
  ENDMETHOD.

  METHOD saude.
    TYPES: BEGIN OF ty_s, item TYPE string, situacao TYPE string, cor TYPE string, detalhe TYPE string, END OF ty_s.
    TYPES: BEGIN OF ty_e, regra TYPE string, nome TYPE string, usuario TYPE string, motivo TYPE string,
                          valido_ate TYPE string, dias TYPE i, cor TYPE string, criado_por TYPE string, END OF ty_e.
    TYPES: BEGIN OF ty_out,
             saude     TYPE STANDARD TABLE OF ty_s WITH EMPTY KEY,
             excecoes  TYPE STANDARD TABLE OF ty_e WITH EMPTY KEY,
             regras    TYPE zcl_aig_mon_porque=>ty_t_regra,
           END OF ty_out.
    DATA ls_out TYPE ty_out.
    DATA(lt_s) = zcl_aig_rx_vigia=>saude( ).
    LOOP AT lt_s INTO DATA(ls_s).
      APPEND VALUE #( item = legivel( ls_s-item ) situacao = legivel( ls_s-situacao )
                      cor = SWITCH #( ls_s-criticidade WHEN 1 THEN `vermelho` WHEN 2 THEN `laranja` WHEN 3 THEN `verde` ELSE `cinza` )
                      detalhe = legivel( ls_s-detalhe ) ) TO ls_out-saude.
    ENDLOOP.
    " Desde 25/11/2026 (catalogo unico): as excecoes das regras do log moram na ZAIG_RG_EXC (o sujeito e o usuario SAP)
    SELECT regra_id AS regra, agente_id AS usuario, motivo, valido_ate, criado_por FROM zaig_rg_exc
      WHERE regra_id LIKE 'L%' ORDER BY valido_ate INTO TABLE @DATA(lt_e).
    LOOP AT lt_e INTO DATA(ls_e).
      IF ls_e-regra = 'L*'.
        ls_e-regra = '*'.
      ENDIF.
      DATA(lv_dias) = CONV i( ls_e-valido_ate - sy-datum ).
      APPEND VALUE #( regra = ls_e-regra
                      nome = COND #( WHEN ls_e-regra = '*' THEN `Todas as regras` ELSE zcl_aig_mon_porque=>regra( ls_e-regra )-nome )
                      usuario = COND #( WHEN ls_e-usuario IS INITIAL OR ls_e-usuario = '*' THEN `Todos os usuários` ELSE ls_e-usuario ) motivo = ls_e-motivo
                      valido_ate = |{ ls_e-valido_ate+6(2) }/{ ls_e-valido_ate+4(2) }/{ ls_e-valido_ate(4) }| dias = lv_dias
                      cor = COND #( WHEN lv_dias < 0 THEN `cinza` WHEN lv_dias <= 7 THEN `laranja` ELSE `verde` )
                      criado_por = ls_e-criado_por ) TO ls_out-excecoes.
    ENDLOOP.
    ls_out-regras = zcl_aig_mon_porque=>regras( ).
    rv = json( ls_out ).
  ENDMETHOD.
ENDCLASS.

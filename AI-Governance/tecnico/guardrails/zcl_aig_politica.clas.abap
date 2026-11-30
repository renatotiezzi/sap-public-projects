CLASS zcl_aig_politica DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026: a politica (o perfil da porta) em linguagem simples, e as regras dela que
* valem para o agente inteiro: o limite por dia, os sistemas permitidos, o horario e o CPF/CNPJ.
* A politica E o perfil (ZAIG_PERFIL + ZAIG_PERMIS): um lugar so, sem copia.
  PUBLIC SECTION.
    CONSTANTS: c_cpf_mascarar TYPE c LENGTH 1 VALUE 'M',
               c_cpf_barrar   TYPE c LENGTH 1 VALUE 'B'.
    "! As frases da politica, uma por regra, na ordem em que a porta confere
    CLASS-METHODS frases
      IMPORTING iv_perfil_id  TYPE zaig_perfil-perfil_id
      RETURNING VALUE(rt)     TYPE string_table.
    "! As frases de uma linha (o que a politica libera de uma ferramenta)
    CLASS-METHODS frase_permis
      IMPORTING is_permis     TYPE zaig_permis
      RETURNING VALUE(rv)     TYPE string.
    "! As frases das regras gerais da politica (as que valem para o agente inteiro)
    CLASS-METHODS frases_gerais
      IMPORTING is_perfil     TYPE zaig_perfil
      RETURNING VALUE(rt)     TYPE string_table.
    "! O papel deste sistema: DEV, QAS ou PRD (a variavel ZAIG_SISTEMA da STVARV manda; senao, a T000)
    CLASS-METHODS sistema_atual
      RETURNING VALUE(rv)     TYPE string.
    "! O sistema esta na lista? (lista vazia = todos)
    CLASS-METHODS sistema_permitido
      IMPORTING iv_lista      TYPE clike
      RETURNING VALUE(rv_sim) TYPE abap_bool.
    "! Esconde cada CPF e CNPJ valido do texto e devolve quantos achou
    CLASS-METHODS mascarar_documentos
      CHANGING  cv_texto      TYPE string
      RETURNING VALUE(rv_qtd) TYPE i.
    "! CPF (11) ou CNPJ (14) digitos, juntos ou com um separador (espaco, ponto, hifen, barra) entre eles
    CONSTANTS c_documento TYPE string
      VALUE `(?<!\d)(?<!\d[ ./\-])(?:\d(?:[ ./\-]?\d){13}|\d(?:[ ./\-]?\d){10})(?![ ./\-]?\d)`.
    "! Onde estao os CPF e CNPJ validos do texto, cada um com a mascara (o digito vira *)
    CLASS-METHODS trechos_documentos
      IMPORTING iv_texto      TYPE string
      RETURNING VALUE(rt)     TYPE zcl_aig_rg_contexto=>ty_t_trecho.
    "! O codigo da regra quebrada em linguagem simples
    CLASS-METHODS regra_texto
      IMPORTING iv_motivo     TYPE clike
      RETURNING VALUE(rv)     TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS cpf_valido
      IMPORTING iv_num        TYPE string
      RETURNING VALUE(rv_sim) TYPE abap_bool.
    CLASS-METHODS cnpj_valido
      IMPORTING iv_num        TYPE string
      RETURNING VALUE(rv_sim) TYPE abap_bool.
    CLASS-METHODS hora
      IMPORTING iv            TYPE t
      RETURNING VALUE(rv)     TYPE string.
ENDCLASS.

CLASS zcl_aig_politica IMPLEMENTATION.
  METHOD frases.
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @iv_perfil_id INTO @DATA(ls_perfil).
    SELECT * FROM zaig_permis WHERE perfil_id = @iv_perfil_id ORDER BY ferramenta INTO TABLE @DATA(lt_permis).
    IF lt_permis IS INITIAL.
      APPEND `Não libera nada: a IA com este acesso não entra no SAP.` TO rt.
      RETURN.
    ENDIF.
    LOOP AT lt_permis INTO DATA(ls_permis).
      APPEND frase_permis( ls_permis ) TO rt.
    ENDLOOP.
    APPEND LINES OF frases_gerais( ls_perfil ) TO rt.
  ENDMETHOD.

  METHOD frase_permis.
    SELECT SINGLE titulo FROM zaig_ferram WHERE ferramenta = @is_permis-ferramenta INTO @DATA(lv_titulo).
    IF lv_titulo IS INITIAL.
      lv_titulo = is_permis-ferramenta.
    ENDIF.
    " 25/11/2026: o que a ferramenta alcanca sao as categorias das funcoes do acesso, nao uma lista de tabelas
    DATA(lv_cats) = ``.
    LOOP AT zcl_aig_funcao=>do_acesso( is_permis-perfil_id ) INTO DATA(ls_f).
      CHECK zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = is_permis-ferramenta
                                   iv_categoria = COND string( WHEN ls_f-categorias = '*' THEN `SEM`
                                                               ELSE segment( val = condense( CONV string( ls_f-categorias ) ) index = 1 sep = `,` ) ) ) = abap_true.
      DATA(lv_c) = COND string( WHEN ls_f-categorias = '*' THEN `qualquer categoria`
                                ELSE zcl_aig_categoria=>frase_cat( segment( val = condense( CONV string( ls_f-categorias ) ) index = 1 sep = `,` ) ) ).
      IF lv_cats NS lv_c.
        lv_cats = lv_cats && COND string( WHEN lv_cats IS NOT INITIAL THEN `, ` ) && lv_c.
      ENDIF.
    ENDLOOP.
    rv = |{ lv_titulo }: | && COND string( WHEN lv_cats IS INITIAL THEN `nenhuma categoria` ELSE lv_cats ).
    rv = rv && |; até { COND i( WHEN is_permis-max_linhas > 0 THEN is_permis-max_linhas ELSE 100 ) } linhas|
            && |; até { COND i( WHEN is_permis-chamadas_hora > 0 THEN is_permis-chamadas_hora ELSE 60 ) } chamadas por hora|.
    IF is_permis-mascarados IS NOT INITIAL.
      rv = rv && |; esconde { condense( CONV string( is_permis-mascarados ) ) }|.
    ENDIF.
    IF is_permis-hora_de IS NOT INITIAL OR is_permis-hora_ate IS NOT INITIAL.
      rv = rv && |; só das { hora( is_permis-hora_de ) } às { hora( is_permis-hora_ate ) }|.
    ENDIF.
    rv = rv && `.`.
  ENDMETHOD.

  METHOD frases_gerais.
    IF is_perfil-limite_dia > 0.
      APPEND |No máximo { is_perfil-limite_dia } chamadas por dia, somando todas as ferramentas.| TO rt.
    ENDIF.
    IF is_perfil-sistemas IS NOT INITIAL.
      APPEND |Só nos sistemas { replace( val = condense( CONV string( is_perfil-sistemas ) ) sub = `,` with = `, ` occ = 0 ) } (este é { sistema_atual( ) }).| TO rt.
    ENDIF.
    IF is_perfil-hora_de IS NOT INITIAL OR is_perfil-hora_ate IS NOT INITIAL.
      APPEND |Só das { hora( is_perfil-hora_de ) } às { hora( is_perfil-hora_ate ) }.| TO rt.
    ENDIF.
    CASE is_perfil-cpf_cnpj.
      WHEN c_cpf_mascarar.
        APPEND `CPF e CNPJ em qualquer campo da resposta: escondidos (a IA vê ***).` TO rt.
      WHEN c_cpf_barrar.
        APPEND `CPF e CNPJ em qualquer campo da resposta: a chamada é barrada.` TO rt.
    ENDCASE.
  ENDMETHOD.

  METHOD sistema_atual.
    SELECT SINGLE low FROM tvarvc WHERE name = 'ZAIG_SISTEMA' AND type = 'P' AND numb = '0000' INTO @DATA(lv_var).
    IF lv_var IS NOT INITIAL.
      rv = to_upper( condense( CONV string( lv_var ) ) ).
      RETURN.
    ENDIF.
    SELECT SINGLE cccategory FROM t000 WHERE mandt = @sy-mandt INTO @DATA(lv_cat).
    rv = SWITCH #( lv_cat WHEN 'P' THEN `PRD` WHEN 'T' THEN `QAS` ELSE `DEV` ).
  ENDMETHOD.

  METHOD sistema_permitido.
    DATA lt_lista TYPE string_table.
    DATA(lv_lista) = condense( CONV string( iv_lista ) ).
    IF lv_lista IS INITIAL.
      rv_sim = abap_true.
      RETURN.
    ENDIF.
    DATA(lv_atual) = sistema_atual( ).
    SPLIT to_upper( CONV string( iv_lista ) ) AT ',' INTO TABLE lt_lista.
    LOOP AT lt_lista INTO DATA(lv_item).
      IF condense( lv_item ) = lv_atual.
        rv_sim = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD mascarar_documentos.
    DATA(lt) = trechos_documentos( cv_texto ).
    SORT lt BY offset DESCENDING.
    LOOP AT lt INTO DATA(ls).
      cv_texto = substring( val = cv_texto len = ls-offset ) && ls-mascara
              && substring( val = cv_texto off = ls-offset + ls-length ).
      rv_qtd = rv_qtd + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD trechos_documentos.
    " Em qualquer formato (decisao de 24/11; item 5 da auditoria v2, 25/11/2026): 14 (CNPJ) ou 11 (CPF) digitos,
    " juntos ou separados por espaco, ponto, hifen ou barra ("123 456 789 09", "123.456.789-09", "12345678909",
    " "11.222.333/0001-81"), com o digito verificador conferido. O numero colado a outro digito nao conta.
    FIND ALL OCCURRENCES OF PCRE c_documento
      IN iv_texto RESULTS DATA(lt_achados).
    LOOP AT lt_achados INTO DATA(ls_achado).
      DATA(lv_trecho) = substring( val = iv_texto off = ls_achado-offset len = ls_achado-length ).
      DATA(lv_num) = replace( val = lv_trecho pcre = `\D` with = `` occ = 0 ).
      DATA(lv_valido) = COND abap_bool( WHEN strlen( lv_num ) = 11 THEN cpf_valido( lv_num )
                                        WHEN strlen( lv_num ) = 14 THEN cnpj_valido( lv_num )
                                        ELSE abap_false ).
      IF lv_valido = abap_true.
        APPEND VALUE #( offset = ls_achado-offset length = ls_achado-length
                        mascara = replace( val = lv_trecho pcre = `\d` with = `*` occ = 0 ) ) TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD cpf_valido.
    DATA lv_soma TYPE i.
    DATA lv_dv   TYPE i.
    IF iv_num CO '0' OR iv_num = repeat( val = iv_num(1) occ = 11 ).
      RETURN.
    ENDIF.
    DO 2 TIMES.
      DATA(lv_n) = 8 + sy-index.          " 9 digitos para o 1o, 10 para o 2o
      lv_soma = 0.
      DO lv_n TIMES.
        DATA(lv_pos) = sy-index - 1.
        lv_soma = lv_soma + CONV i( iv_num+lv_pos(1) ) * ( lv_n + 2 - sy-index ).
      ENDDO.
      lv_dv = ( lv_soma * 10 ) MOD 11.
      IF lv_dv = 10.
        lv_dv = 0.
      ENDIF.
      IF lv_dv <> CONV i( iv_num+lv_n(1) ).
        RETURN.
      ENDIF.
    ENDDO.
    rv_sim = abap_true.
  ENDMETHOD.

  METHOD cnpj_valido.
    DATA lv_soma TYPE i.
    DATA lv_dv   TYPE i.
    DATA(lt_p1) = VALUE int4_table( ( 5 ) ( 4 ) ( 3 ) ( 2 ) ( 9 ) ( 8 ) ( 7 ) ( 6 ) ( 5 ) ( 4 ) ( 3 ) ( 2 ) ).
    DATA(lt_p2) = VALUE int4_table( ( 6 ) ( 5 ) ( 4 ) ( 3 ) ( 2 ) ( 9 ) ( 8 ) ( 7 ) ( 6 ) ( 5 ) ( 4 ) ( 3 ) ( 2 ) ).
    IF iv_num = repeat( val = iv_num(1) occ = 14 ).
      RETURN.
    ENDIF.
    DO 2 TIMES.
      DATA(lt_p) = COND int4_table( WHEN sy-index = 1 THEN lt_p1 ELSE lt_p2 ).
      lv_soma = 0.
      LOOP AT lt_p INTO DATA(lv_peso).
        DATA(lv_pos) = sy-tabix - 1.
        lv_soma = lv_soma + CONV i( iv_num+lv_pos(1) ) * lv_peso.
      ENDLOOP.
      lv_dv = lv_soma MOD 11.
      lv_dv = COND #( WHEN lv_dv < 2 THEN 0 ELSE 11 - lv_dv ).
      DATA(lv_onde) = lines( lt_p ).
      IF lv_dv <> CONV i( iv_num+lv_onde(1) ).
        RETURN.
      ENDIF.
    ENDDO.
    rv_sim = abap_true.
  ENDMETHOD.

  METHOD regra_texto.
    rv = SWITCH #( iv_motivo
      WHEN `ALVO_FORA_DA_LISTA`        THEN `Pediu uma tabela ou objeto fora da lista do acesso`
      WHEN `CATEGORIA_FORA_DO_ACESSO`  THEN `Pediu um dado de categoria que nenhuma função do acesso libera`
      WHEN `FERRAMENTA_FORA_DO_PERFIL` THEN `Usou uma ferramenta que o acesso não libera`
      WHEN `FORA_DO_HORARIO`           THEN `Chamou fora do horário do acesso`
      WHEN `ORCAMENTO_ESTOURADO`       THEN `Passou do limite de chamadas por hora`
      WHEN `LIMITE_DIA_ESTOURADO`      THEN `Passou do limite de chamadas por dia`
      WHEN `SISTEMA_NAO_PERMITIDO`     THEN `Entrou num sistema que o acesso não permite`
      WHEN `CPF_CNPJ_NA_RESPOSTA`      THEN `A resposta trazia CPF ou CNPJ, e o acesso barra`
      WHEN `CAMPO_MASCARADO`           THEN `Pediu um campo que o acesso esconde`
      WHEN `SEM_AUTORIZACAO_SAP`       THEN `O usuário do agente não tem a autorização do SAP`
      WHEN `PERFIL_BLOQUEADO`          THEN `O acesso dele não libera nada`
      WHEN `AGENTE_SUSPENSO`           THEN `O agente está suspenso`
      WHEN `AGENTE_VENCIDO`            THEN `O agente passou da validade`
      WHEN `NAO_E_AGENTE`              THEN `Usuário que não é agente cadastrado`
      WHEN `SEM_LICENCA`               THEN `O produto estava sem licença`
      WHEN `REGRA_DE_GOVERNANCA`       THEN `Quebrou uma regra de governança (vale para toda IA)`
      WHEN `CONTATO_MASCARADO`         THEN `E-mail ou telefone escondido pela regra`
      ELSE iv_motivo ).
  ENDMETHOD.

  METHOD hora.
    rv = |{ iv(2) }:{ iv+2(2) }|.
  ENDMETHOD.
ENDCLASS.

CLASS zcl_aig_funcao DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Funcoes de IA (AI Governance), 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md, "As funcoes de IA"): o que a IA faz,
* em linguagem de negocio, como a funcao do GRC Access Control. Mora na ZAIG_FUNCAO; tres tipos:
*   C  sobre categorias de dado e ferramentas ("Ler dado de RH" = a categoria RH com ler e descrever tabela);
*   V  volume: a chamada pede mais linhas que o teto ("Exportar volume");
*   P  producao: a chamada entra num sistema da lista ("Entrar em producao").
* O produto entrega as de fabrica; a empresa cria outras combinando categorias e ferramentas.
* Duas coisas usam a funcao:
*   o acesso de cada IA (ZAIG_PERF_FUN): a porta so deixa passar o que uma funcao do acesso libera;
*   as regras (ZAIG_REGRA-FUNCAO e ZAIG_RG_EMP-FUNCAO1/2): a regra pega a chamada que exerce a funcao.
  PUBLIC SECTION.
    CONSTANTS: c_categoria TYPE c LENGTH 1 VALUE 'C',
               c_volume    TYPE c LENGTH 1 VALUE 'V',
               c_producao  TYPE c LENGTH 1 VALUE 'P'.
    TYPES ty_t_fun TYPE STANDARD TABLE OF zaig_funcao WITH EMPTY KEY.
    CLASS-METHODS fabrica
      RETURNING VALUE(rt) TYPE ty_t_fun.
    "! As funcoes na ordem (as de fabrica e as da empresa)
    CLASS-METHODS todas
      RETURNING VALUE(rt) TYPE ty_t_fun.
    CLASS-METHODS uma
      IMPORTING iv        TYPE clike
      RETURNING VALUE(rs) TYPE zaig_funcao.
    CLASS-METHODS titulo
      IMPORTING iv        TYPE clike
      RETURNING VALUE(rv) TYPE string.
    "! A chamada exerce a funcao?
    CLASS-METHODS cobre
      IMPORTING is_funcao     TYPE zaig_funcao
                iv_ferramenta TYPE clike
                iv_categoria  TYPE clike
                iv_linhas     TYPE i DEFAULT 0
                iv_sistema    TYPE clike OPTIONAL
      RETURNING VALUE(rv)     TYPE abap_bool.
    "! As funcoes que a chamada exerce (os IDs)
    CLASS-METHODS exercidas
      IMPORTING iv_ferramenta TYPE clike
                iv_categoria  TYPE clike
                iv_linhas     TYPE i DEFAULT 0
                iv_sistema    TYPE clike OPTIONAL
      RETURNING VALUE(rt)     TYPE string_table.
    "! A IA ja exerceu a funcao hoje (numa chamada que passou)?
    CLASS-METHODS usou_hoje
      IMPORTING iv_agente     TYPE clike
                iv_funcao     TYPE clike
      RETURNING VALUE(rv)     TYPE abap_bool.
    "! As funcoes do acesso (o perfil) de uma IA
    CLASS-METHODS do_acesso
      IMPORTING iv_perfil     TYPE clike
      RETURNING VALUE(rt)     TYPE ty_t_fun.
    "! A funcao do acesso que libera a ferramenta nesta categoria (vazia = nenhuma libera)
    CLASS-METHODS libera
      IMPORTING iv_perfil     TYPE clike
                iv_ferramenta TYPE clike
                iv_categoria  TYPE clike
      RETURNING VALUE(rs)     TYPE zaig_funcao.
    "! O objeto achado pela busca entra na resposta? (a categoria dele e liberada pelo acesso)
    CLASS-METHODS libera_objeto
      IMPORTING iv_perfil     TYPE clike
                iv_ferramenta TYPE clike
                iv_objeto     TYPE clike
      RETURNING VALUE(rv)     TYPE abap_bool.
    "! As ferramentas que um conjunto de funcoes usa (a uniao, em minusculas)
    CLASS-METHODS ferramentas_de
      IMPORTING it_funcoes    TYPE string_table
      RETURNING VALUE(rt)     TYPE string_table.
    "! Grava as funcoes de um acesso (substitui as que havia)
    CLASS-METHODS gravar_acesso
      IMPORTING iv_perfil     TYPE clike
                it_funcoes    TYPE string_table.
    "! A frase do acesso: "Ler cadastro mestre, Ler comercial"
    CLASS-METHODS frase_acesso
      IMPORTING iv_perfil     TYPE clike
      RETURNING VALUE(rv)     TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS na_lista
      IMPORTING iv_nome   TYPE clike
                iv_lista  TYPE clike
      RETURNING VALUE(rv) TYPE abap_bool.
ENDCLASS.

CLASS zcl_aig_funcao IMPLEMENTATION.
  METHOD fabrica.
    DATA(lv_ler) = CONV zaig_funcao-ferramentas( 'sap_ler_tabela,sap_descrever_tabela' ).
    rt = VALUE #( fabrica = 'X'
      ( funcao_id = 'LER_RH' ordem = 1 titulo = 'Ler dado de RH' categorias = 'RH' ferramentas = lv_ler icone = 'sap-icon://employee'
        descricao = 'Ler funcionário, salário, folha, ponto e a estrutura da organização.' )
      ( funcao_id = 'LER_PAGAMENTO' ordem = 2 titulo = 'Ler pagamento e dado bancário' categorias = 'PAGAMENTO' ferramentas = lv_ler
        icone = 'sap-icon://money-bills' descricao = 'Ler conta bancária, banco e os pagamentos a fornecedor e de cliente.' )
      ( funcao_id = 'LER_CONTABIL' ordem = 3 titulo = 'Ler contábil' categorias = 'CONTABIL' ferramentas = lv_ler
        icone = 'sap-icon://lead' descricao = 'Ler lançamento, razão, centro de custo e resultado.' )
      ( funcao_id = 'LER_CREDENCIAL' ordem = 4 titulo = 'Ler credencial' categorias = 'CREDENCIAL' ferramentas = lv_ler
        icone = 'sap-icon://key' descricao = 'Ler senha, hash, chave, certificado ou o cofre de segredos.' )
      ( funcao_id = 'LER_PESSOAL' ordem = 5 titulo = 'Ler dado pessoal' categorias = 'PESSOAL' ferramentas = lv_ler
        icone = 'sap-icon://person-placeholder' descricao = 'Ler documento, e-mail, telefone e endereço de pessoas.' )
      ( funcao_id = 'LER_CADASTRO' ordem = 6 titulo = 'Ler cadastro mestre' categorias = 'CADASTRO' ferramentas = lv_ler
        icone = 'sap-icon://product' descricao = 'Ler material, cliente, fornecedor e parceiro de negócio.' )
      ( funcao_id = 'LER_COMERCIAL' ordem = 7 titulo = 'Ler comercial' categorias = 'COMERCIAL' ferramentas = lv_ler
        icone = 'sap-icon://sales-order' descricao = 'Ler pedido de venda, cotação, compra, preço e entrega.' )
      ( funcao_id = 'LER_CONFIG' ordem = 8 titulo = 'Ler configuração' categorias = 'CODIGO' ferramentas = lv_ler
        icone = 'sap-icon://action-settings' descricao = 'Ler as tabelas de customizing: empresa, centro, país, unidade.' )
      ( funcao_id = 'LER_CODIGO' ordem = 9 titulo = 'Ler código' categorias = 'CODIGO' ferramentas = 'sap_ler_fonte,sap_buscar_objeto'
        icone = 'sap-icon://source-code' descricao = 'Ler e buscar programa, classe e CDS.' )
      ( funcao_id = 'LER_TECNICO' ordem = 10 titulo = 'Ler técnico do sistema' categorias = 'TECNICO' ferramentas = lv_ler
        icone = 'sap-icon://it-system' descricao = 'Ler ordem de transporte, job, log e os registros do AI Governance.' )
      ( funcao_id = 'DESCREVER' ordem = 11 titulo = 'Ver a estrutura das tabelas' categorias = '*' ferramentas = 'sap_descrever_tabela'
        icone = 'sap-icon://detail-view' descricao = 'Ver os campos de qualquer tabela, sem ler nenhum dado.' )
      ( funcao_id = 'EXPORTAR_VOLUME' ordem = 12 tipo = c_volume teto = 500 titulo = 'Exportar volume'
        icone = 'sap-icon://download' descricao = 'Pedir mais linhas numa chamada do que o teto (500): é exportação, não consulta.' )
      ( funcao_id = 'ENTRAR_PRD' ordem = 13 tipo = c_producao sistemas = 'PRD' titulo = 'Entrar em produção'
        icone = 'sap-icon://factory' descricao = 'Chamar o SAP de produção, onde está o dado real.' ) ).
    LOOP AT rt ASSIGNING FIELD-SYMBOL(<f>) WHERE tipo IS INITIAL.
      <f>-tipo = c_categoria.
    ENDLOOP.
  ENDMETHOD.

  METHOD todas.
    SELECT * FROM zaig_funcao ORDER BY ordem, funcao_id INTO TABLE @rt.
    IF rt IS INITIAL.
      rt = fabrica( ).
    ENDIF.
  ENDMETHOD.

  METHOD uma.
    DATA(lv) = to_upper( condense( CONV string( iv ) ) ).
    SELECT SINGLE * FROM zaig_funcao WHERE funcao_id = @lv INTO @rs.
    IF sy-subrc <> 0.
      DATA(lt) = fabrica( ).
      READ TABLE lt INTO rs WITH KEY funcao_id = lv.
    ENDIF.
  ENDMETHOD.

  METHOD titulo.
    rv = uma( iv )-titulo.
    IF rv IS INITIAL.
      rv = iv.
    ENDIF.
  ENDMETHOD.

  METHOD na_lista.
    DATA lt TYPE string_table.
    DATA(lv_n) = to_upper( condense( CONV string( iv_nome ) ) ).
    SPLIT to_upper( CONV string( iv_lista ) ) AT `,` INTO TABLE lt.
    LOOP AT lt INTO DATA(lv_i).
      lv_i = condense( lv_i ).
      IF lv_i IS NOT INITIAL AND ( lv_n = lv_i OR ( lv_i CA '*' AND lv_n CP lv_i ) ).
        rv = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD cobre.
    CASE is_funcao-tipo.
      WHEN c_volume.
        rv = xsdbool( is_funcao-teto > 0 AND iv_linhas > is_funcao-teto ).
      WHEN c_producao.
        rv = xsdbool( is_funcao-sistemas IS NOT INITIAL AND na_lista( iv_nome = iv_sistema iv_lista = is_funcao-sistemas ) = abap_true ).
      WHEN OTHERS.
        IF iv_categoria IS INITIAL.
          RETURN.
        ENDIF.
        IF is_funcao-ferramentas IS NOT INITIAL AND na_lista( iv_nome = iv_ferramenta iv_lista = is_funcao-ferramentas ) = abap_false.
          RETURN.
        ENDIF.
        rv = xsdbool( condense( is_funcao-categorias ) = `*`
                      OR na_lista( iv_nome = iv_categoria iv_lista = is_funcao-categorias ) = abap_true ).
    ENDCASE.
  ENDMETHOD.

  METHOD exercidas.
    LOOP AT todas( ) INTO DATA(ls).
      IF cobre( is_funcao = ls iv_ferramenta = iv_ferramenta iv_categoria = iv_categoria
                iv_linhas = iv_linhas iv_sistema = iv_sistema ) = abap_true.
        APPEND CONV string( ls-funcao_id ) TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD usou_hoje.
    DATA(ls_f) = uma( iv_funcao ).
    IF ls_f IS INITIAL.
      RETURN.
    ENDIF.
    SELECT ferramenta, categoria, linhas FROM zaig_chamada
      WHERE agente_id = @iv_agente AND dia = @sy-datum AND metodo = 'tools/call' AND resultado = 'P'
      INTO TABLE @DATA(lt).
    DATA(lv_sist) = zcl_aig_politica=>sistema_atual( ).
    LOOP AT lt INTO DATA(ls).
      IF cobre( is_funcao = ls_f iv_ferramenta = ls-ferramenta iv_categoria = ls-categoria
                iv_linhas = ls-linhas iv_sistema = lv_sist ) = abap_true.
        rv = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD do_acesso.
    SELECT funcao_id FROM zaig_perf_fun WHERE perfil_id = @iv_perfil INTO TABLE @DATA(lt_ids).
    DATA(lt_todas) = todas( ).
    LOOP AT lt_todas INTO DATA(ls).
      IF line_exists( lt_ids[ funcao_id = ls-funcao_id ] ).
        APPEND ls TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD libera.
    LOOP AT do_acesso( iv_perfil ) INTO DATA(ls) WHERE tipo = c_categoria OR tipo = space.
      IF cobre( is_funcao = ls iv_ferramenta = iv_ferramenta iv_categoria = iv_categoria ) = abap_true.
        rs = ls.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD libera_objeto.
    DATA(ls_cat) = zcl_aig_categoria=>de( iv_objeto ).
    rv = xsdbool( libera( iv_perfil = iv_perfil iv_ferramenta = iv_ferramenta iv_categoria = ls_cat-categoria ) IS NOT INITIAL ).
  ENDMETHOD.

  METHOD ferramentas_de.
    DATA lt TYPE string_table.
    DATA(lt_todas) = todas( ).
    LOOP AT it_funcoes INTO DATA(lv_id).
      READ TABLE lt_todas INTO DATA(ls) WITH KEY funcao_id = to_upper( lv_id ).
      CHECK sy-subrc = 0 AND ( ls-tipo = c_categoria OR ls-tipo = space ).
      SPLIT to_lower( CONV string( ls-ferramentas ) ) AT `,` INTO TABLE lt.
      LOOP AT lt INTO DATA(lv_f).
        lv_f = condense( lv_f ).
        IF lv_f IS NOT INITIAL AND NOT line_exists( rt[ table_line = lv_f ] ).
          APPEND lv_f TO rt.
        ENDIF.
      ENDLOOP.
    ENDLOOP.
  ENDMETHOD.

  METHOD gravar_acesso.
    DATA lt TYPE STANDARD TABLE OF zaig_perf_fun WITH EMPTY KEY.
    DATA lv_agora TYPE timestampl.
    GET TIME STAMP FIELD lv_agora.
    LOOP AT it_funcoes INTO DATA(lv_id).
      lv_id = to_upper( condense( lv_id ) ).
      CHECK lv_id IS NOT INITIAL AND NOT line_exists( lt[ funcao_id = lv_id ] ).
      APPEND VALUE #( perfil_id = iv_perfil funcao_id = lv_id alterado_por = sy-uname alterado_em = lv_agora ) TO lt.
    ENDLOOP.
    DELETE FROM zaig_perf_fun WHERE perfil_id = @iv_perfil.
    INSERT zaig_perf_fun FROM TABLE @lt.
  ENDMETHOD.

  METHOD frase_acesso.
    LOOP AT do_acesso( iv_perfil ) INTO DATA(ls).
      rv = rv && COND string( WHEN rv IS NOT INITIAL THEN `, ` ) && ls-titulo.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

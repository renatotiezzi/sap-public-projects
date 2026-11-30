CLASS zcl_aig_categoria DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Categorias de dado (AI Governance), 25/11/2026 (docs/REGRAS_DE_GOVERNANCA.md, "As categorias de dado").
* Diz o que um objeto do SAP e (dado de RH, pagamento, credencial...) sem lista de tabelas: pelo que o proprio
* SAP ja sabe dele. Os criterios moram na ZAIG_CAT_CRIT (criterio, valor, categoria, prioridade), nesta ordem:
*   EXCECAO     a excecao gravada pela empresa (ZAIG_CAT_EXC): ganha sempre;
*   GRUPO       o grupo de autorizacao da tabela (TDDAT, o mesmo da S_TABU_DIS);
*   COMPONENTE  o componente de aplicacao do pacote (TADIR > TDEVC > DF14L); PACOTE, o proprio pacote;
*   DOMINIO, ELEMENTO, CAMPO  o dominio, o elemento de dados e o nome de cada campo (DD03L);
*   BASE        a tabela de base da view (DD26S) ou do CDS (o fonte do DDL): ler a view e ler a tabela;
*   ENTREGA     a classe de entrega (C customizing, W e S sistema); TIPO, o tipo do objeto (CLAS, PROG...).
* Cada criterio que casa da uma candidata com a prioridade dele. Ganha a de maior prioridade; no empate, a do
* criterio que vem antes na ordem. Nao e "o primeiro que casa": o grupo FA cobre o razao, o fornecedor e o banco
* ao mesmo tempo, e o componente FI cobre a T001 (customizing). A conta pelo primeiro que casa sai em "ingenua",
* para comparar (a prova da amostra mostra onde ela erra).
* O resultado fica na ZAIG_CAT_CACHE por 7 dias, ou ate mudar um criterio ou uma excecao (limpar_cache).
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_evidencia,
             criterio   TYPE string,
             valor      TYPE string,
             categoria  TYPE string,
             prioridade TYPE i,
             texto      TYPE string,
           END OF ty_evidencia,
           ty_t_evidencia TYPE STANDARD TABLE OF ty_evidencia WITH EMPTY KEY,
           BEGIN OF ty_resultado,
             objeto     TYPE string,
             tipo       TYPE string,
             pacote     TYPE string,
             componente TYPE string,
             categoria  TYPE string,
             titulo     TYPE string,
             criterio   TYPE string,
             valor      TYPE string,
             prioridade TYPE i,
             texto      TYPE string,
             frase      TYPE string,
             ingenua    TYPE string,
             evidencias TYPE ty_t_evidencia,
           END OF ty_resultado,
           ty_t_crit  TYPE STANDARD TABLE OF zaig_cat_crit WITH EMPTY KEY,
           ty_t_categ TYPE STANDARD TABLE OF zaig_categ WITH EMPTY KEY.
    CONSTANTS c_sem TYPE string VALUE `SEM`.
    "! Classifica agora, pelos criterios (sem o resultado guardado)
    CLASS-METHODS classificar
      IMPORTING iv_objeto   TYPE clike
                iv_nivel    TYPE i DEFAULT 0
      RETURNING VALUE(rs)   TYPE ty_resultado.
    "! A categoria pelo resultado guardado (7 dias); classifica e guarda quando falta
    CLASS-METHODS de
      IMPORTING iv_objeto   TYPE clike
      RETURNING VALUE(rs)   TYPE ty_resultado.
    "! "Dado de RH"
    CLASS-METHODS titulo
      IMPORTING iv          TYPE clike
      RETURNING VALUE(rv)   TYPE string.
    "! "dado de RH" (para a frase: "PA0008 e dado de RH")
    CLASS-METHODS frase_cat
      IMPORTING iv          TYPE clike
      RETURNING VALUE(rv)   TYPE string.
    "! De onde o SAP tirou: "grupo de autorizacao PA"
    CLASS-METHODS texto_criterio
      IMPORTING iv_criterio TYPE clike
                iv_valor    TYPE clike
      RETURNING VALUE(rv)   TYPE string.
    "! O nome do criterio na tela: "Grupo de autorizacao"
    CLASS-METHODS nome_criterio
      IMPORTING iv          TYPE clike
      RETURNING VALUE(rv)   TYPE string.
    "! Apaga o resultado guardado (depois de mudar um criterio ou uma excecao)
    CLASS-METHODS limpar_cache.
    CLASS-METHODS categorias
      RETURNING VALUE(rt)   TYPE ty_t_categ.
    CLASS-METHODS criterios
      RETURNING VALUE(rt)   TYPE ty_t_crit.
    "! O conteudo de fabrica (o instalador grava; o teste injeta)
    CLASS-METHODS fabrica_categorias
      RETURNING VALUE(rt)   TYPE ty_t_categ.
    CLASS-METHODS fabrica_criterios
      RETURNING VALUE(rt)   TYPE ty_t_crit.
  PRIVATE SECTION.
    CLASS-METHODS ordem
      IMPORTING iv          TYPE clike
      RETURNING VALUE(rv)   TYPE i.
    CLASS-METHODS casa
      IMPORTING iv_nome     TYPE clike
                iv_padrao   TYPE clike
      RETURNING VALUE(rv)   TYPE abap_bool.
    CLASS-METHODS candidatar
      IMPORTING it_crit     TYPE ty_t_crit
                iv_criterio TYPE string
                iv_nome     TYPE clike
                iv_texto    TYPE string OPTIONAL
      CHANGING  ct_ev       TYPE ty_t_evidencia.
    CLASS-METHODS bases_do_cds
      IMPORTING iv_ddl      TYPE clike
      RETURNING VALUE(rt)   TYPE string_table.
ENDCLASS.

CLASS zcl_aig_categoria IMPLEMENTATION.
  METHOD fabrica_categorias.
    rt = VALUE #(
      ( categoria_id = 'RH' ordem = 1 sensivel = 'X' icone = 'sap-icon://employee' titulo = 'Dado de RH' frase = 'dado de RH'
        descricao = 'Funcionário, salário, folha de pagamento, ponto e a estrutura da organização.' )
      ( categoria_id = 'PAGAMENTO' ordem = 2 sensivel = 'X' icone = 'sap-icon://money-bills' titulo = 'Pagamento e dado bancário'
        frase = 'pagamento e dado bancário' descricao = 'Conta bancária, banco, o pagamento a fornecedor e o recebimento de cliente.' )
      ( categoria_id = 'CONTABIL' ordem = 3 sensivel = 'X' icone = 'sap-icon://lead' titulo = 'Contábil'
        frase = 'dado contábil' descricao = 'Lançamento, razão, centro de custo e resultado.' )
      ( categoria_id = 'CREDENCIAL' ordem = 4 sensivel = 'X' icone = 'sap-icon://key' titulo = 'Credencial e segredo'
        frase = 'credencial e segredo' descricao = 'Senha, hash de senha, chave, certificado e o cofre de segredos do SAP.' )
      ( categoria_id = 'PESSOAL' ordem = 5 sensivel = 'X' icone = 'sap-icon://person-placeholder' titulo = 'Dado pessoal'
        frase = 'dado pessoal' descricao = 'Documento (CPF, CNPJ), e-mail, telefone, endereço e data de nascimento.' )
      ( categoria_id = 'CADASTRO' ordem = 6 icone = 'sap-icon://product' titulo = 'Cadastro mestre' frase = 'cadastro mestre'
        descricao = 'Material, cliente, fornecedor e parceiro de negócio.' )
      ( categoria_id = 'COMERCIAL' ordem = 7 icone = 'sap-icon://sales-order' titulo = 'Comercial' frase = 'dado comercial'
        descricao = 'Pedido de venda, cotação, compra, preço e entrega.' )
      ( categoria_id = 'CODIGO' ordem = 8 icone = 'sap-icon://source-code' titulo = 'Código e configuração' frase = 'código e configuração'
        descricao = 'Programa, classe, CDS e as tabelas de customizing (empresa, centro, país, unidade).' )
      ( categoria_id = 'TECNICO' ordem = 9 icone = 'sap-icon://it-system' titulo = 'Técnico do sistema' frase = 'técnico do sistema'
        descricao = 'Ordem de transporte, job, log e os registros do próprio AI Governance.' )
      ( categoria_id = 'SEM' ordem = 10 icone = 'sap-icon://question-mark' titulo = 'Sem categoria' frase = 'sem categoria'
        descricao = 'Nenhum critério reconheceu o objeto. A empresa diz o que ele é pela exceção.' ) ).
  ENDMETHOD.

  METHOD fabrica_criterios.
    " A prioridade: credencial 90, RH 80, pagamento 70, contabil especifico 60, customizing 55, cadastro 50,
    " contabil amplo 40 a 45, comercial 45, pessoal 35, tecnico 25 a 30
    rt = VALUE #( fabrica = 'X'
      ( criterio = 'GRUPO' valor = 'SPWD' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O grupo das tabelas de senha do SAP.' )
      ( criterio = 'GRUPO' valor = 'SPSE' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O grupo do cofre de segredos (secure storage).' )
      ( criterio = 'COMPONENTE' valor = 'BC-SEC-LGN*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'Logon e senha do usuário.' )
      ( criterio = 'COMPONENTE' valor = 'BC-SEC-STO*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O cofre de segredos do SAP.' )
      ( criterio = 'COMPONENTE' valor = 'BC-SEC-SSF*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'Certificados e PSE.' )
      ( criterio = 'DOMINIO' valor = 'XUCODE' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O hash da senha do usuário.' )
      ( criterio = 'DOMINIO' valor = 'SHA1_HASH' categoria = 'CREDENCIAL' prioridade = 90 porque = 'Hash de senha.' )
      ( criterio = 'DOMINIO' valor = 'PWD_SALTED_HASH*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'Hash de senha com sal.' )
      ( criterio = 'CAMPO' valor = 'SEGREDO' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O campo guarda um segredo.' )
      ( criterio = 'CAMPO' valor = '*CLIENT_SECRET*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'Segredo de OAuth.' )
      ( criterio = 'CAMPO' valor = '*PASSWORD*' categoria = 'CREDENCIAL' prioridade = 90 porque = 'O campo guarda uma senha.' )
      ( criterio = 'GRUPO' valor = 'PA' categoria = 'RH' prioridade = 80 porque = 'O grupo dos infotipos e da folha (HCM).' )
      ( criterio = 'GRUPO' valor = 'PB' categoria = 'RH' prioridade = 80 porque = 'O grupo do recrutamento (candidatos).' )
      ( criterio = 'GRUPO' valor = 'PC' categoria = 'RH' prioridade = 80 porque = 'O grupo dos clusters da folha.' )
      ( criterio = 'COMPONENTE' valor = 'PA*' categoria = 'RH' prioridade = 80 porque = 'Administração de pessoal.' )
      ( criterio = 'COMPONENTE' valor = 'PY*' categoria = 'RH' prioridade = 80 porque = 'Folha de pagamento.' )
      ( criterio = 'COMPONENTE' valor = 'PT*' categoria = 'RH' prioridade = 80 porque = 'Gestão de tempo (ponto).' )
      ( criterio = 'COMPONENTE' valor = 'PE*' categoria = 'RH' prioridade = 80 porque = 'Treinamento e eventos.' )
      ( criterio = 'COMPONENTE' valor = 'BC-BMT-OM*' categoria = 'RH' prioridade = 80 porque = 'A estrutura da organização (OM de RH).' )
      ( criterio = 'COMPONENTE' valor = 'CA-WFD*' categoria = 'RH' prioridade = 80 porque = 'A força de trabalho (os empregados no S/4).' )
      ( criterio = 'PACOTE' valor = '*SHCM*' categoria = 'RH' prioridade = 80 porque = 'Os pacotes do RH do S/4 (SHCM).' )
      ( criterio = 'COMPONENTE' valor = 'CA-BK*' categoria = 'PAGAMENTO' prioridade = 70 porque = 'O cadastro de bancos.' )
      ( criterio = 'COMPONENTE' valor = 'FI-AP-AP-B*' categoria = 'PAGAMENTO' prioridade = 70 porque = 'O programa de pagamento.' )
      ( criterio = 'COMPONENTE' valor = 'FI-BL*' categoria = 'PAGAMENTO' prioridade = 70 porque = 'A contabilidade bancária.' )
      ( criterio = 'DOMINIO' valor = 'BANKN' categoria = 'PAGAMENTO' prioridade = 70 porque = 'Número de conta bancária.' )
      ( criterio = 'DOMINIO' valor = 'IBAN' categoria = 'PAGAMENTO' prioridade = 70 porque = 'Conta bancária internacional (IBAN).' )
      ( criterio = 'DOMINIO' valor = 'BANKK' categoria = 'PAGAMENTO' prioridade = 70 porque = 'Código do banco.' )
      ( criterio = 'ELEMENTO' valor = '*BANKN' categoria = 'PAGAMENTO' prioridade = 70 porque = 'Número de conta bancária (elemento de dados).' )
      ( criterio = 'ELEMENTO' valor = '*BANKK' categoria = 'PAGAMENTO' prioridade = 70 porque = 'Código do banco (elemento de dados).' )
      ( criterio = 'ELEMENTO' valor = '*IBAN' categoria = 'PAGAMENTO' prioridade = 70 porque = 'IBAN (elemento de dados).' )
      ( criterio = 'COMPONENTE' valor = 'FI-GL*' categoria = 'CONTABIL' prioridade = 60 porque = 'O razão geral.' )
      ( criterio = 'COMPONENTE' valor = 'CO*' categoria = 'CONTABIL' prioridade = 60 porque = 'Controladoria (custo e resultado).' )
      ( criterio = 'COMPONENTE' valor = 'FI*' categoria = 'CONTABIL' prioridade = 45 porque = 'Finanças, sem um componente mais preciso.' )
      ( criterio = 'GRUPO' valor = 'FA' categoria = 'CONTABIL' prioridade = 40
        porque = 'O grupo amplo de finanças: cobre também fornecedor e banco, por isso pesa pouco.' )
      ( criterio = 'ENTREGA' valor = 'C' categoria = 'CODIGO' prioridade = 55 porque = 'Tabela de customizing (a configuração do SAP).' )
      ( criterio = 'ENTREGA' valor = 'G' categoria = 'CODIGO' prioridade = 55 porque = 'Tabela de customizing protegida.' )
      ( criterio = 'ENTREGA' valor = 'E' categoria = 'CODIGO' prioridade = 55 porque = 'Tabela de controle do sistema.' )
      ( criterio = 'TIPO' valor = 'CLAS' categoria = 'CODIGO' prioridade = 55 porque = 'Classe ABAP.' )
      ( criterio = 'TIPO' valor = 'INTF' categoria = 'CODIGO' prioridade = 55 porque = 'Interface ABAP.' )
      ( criterio = 'TIPO' valor = 'PROG' categoria = 'CODIGO' prioridade = 55 porque = 'Programa ABAP.' )
      ( criterio = 'TIPO' valor = 'FUGR' categoria = 'CODIGO' prioridade = 55 porque = 'Grupo de funções.' )
      ( criterio = 'TIPO' valor = 'BDEF' categoria = 'CODIGO' prioridade = 55 porque = 'Comportamento RAP.' )
      ( criterio = 'TIPO' valor = 'SRVD' categoria = 'CODIGO' prioridade = 55 porque = 'Definição de serviço.' )
      ( criterio = 'TIPO' valor = 'ENHO' categoria = 'CODIGO' prioridade = 55 porque = 'Ampliação.' )
      ( criterio = 'COMPONENTE' valor = 'LO-MD*' categoria = 'CADASTRO' prioridade = 50 porque = 'Os dados mestre de logística.' )
      ( criterio = 'COMPONENTE' valor = 'SD-MD*' categoria = 'CADASTRO' prioridade = 50 porque = 'Os dados mestre de vendas.' )
      ( criterio = 'COMPONENTE' valor = 'AP-MD*' categoria = 'CADASTRO' prioridade = 50 porque = 'O parceiro de negócio.' )
      ( criterio = 'GRUPO' valor = 'MA' categoria = 'CADASTRO' prioridade = 50 porque = 'O grupo do cadastro de material.' )
      ( criterio = 'COMPONENTE' valor = 'SD*' categoria = 'COMERCIAL' prioridade = 45 porque = 'Vendas e distribuição.' )
      ( criterio = 'COMPONENTE' valor = 'MM-PUR*' categoria = 'COMERCIAL' prioridade = 45 porque = 'Compras.' )
      ( criterio = 'GRUPO' valor = 'VA' categoria = 'COMERCIAL' prioridade = 45 porque = 'O grupo de vendas.' )
      ( criterio = 'GRUPO' valor = 'MB' categoria = 'COMERCIAL' prioridade = 45 porque = 'O grupo de compras.' )
      ( criterio = 'DOMINIO' valor = 'STCD1' categoria = 'PESSOAL' prioridade = 35 porque = 'Número fiscal (CPF ou CNPJ).' )
      ( criterio = 'DOMINIO' valor = 'STCD2' categoria = 'PESSOAL' prioridade = 35 porque = 'Número fiscal 2.' )
      ( criterio = 'DOMINIO' valor = 'J_1BCPF' categoria = 'PESSOAL' prioridade = 35 porque = 'CPF.' )
      ( criterio = 'DOMINIO' valor = 'J_1BCGC' categoria = 'PESSOAL' prioridade = 35 porque = 'CNPJ.' )
      ( criterio = 'DOMINIO' valor = 'AD_SMTPADR' categoria = 'PESSOAL' prioridade = 35 porque = 'Endereço de e-mail.' )
      ( criterio = 'DOMINIO' valor = 'AD_TLNMBR' categoria = 'PESSOAL' prioridade = 35 porque = 'Número de telefone.' )
      ( criterio = 'COMPONENTE' valor = 'BC-SRV-ADR*' categoria = 'PESSOAL' prioridade = 35 porque = 'O cadastro de endereços.' )
      ( criterio = 'PACOTE' valor = 'ZAIG*' categoria = 'TECNICO' prioridade = 30 porque = 'Os registros do próprio AI Governance.' )
      ( criterio = 'ENTREGA' valor = 'W' categoria = 'TECNICO' prioridade = 30 porque = 'Tabela do sistema (transporte, log).' )
      ( criterio = 'ENTREGA' valor = 'S' categoria = 'TECNICO' prioridade = 30 porque = 'Tabela do sistema.' )
      ( criterio = 'ENTREGA' valor = 'L' categoria = 'TECNICO' prioridade = 30 porque = 'Tabela temporária.' )
      ( criterio = 'COMPONENTE' valor = 'BC*' categoria = 'TECNICO' prioridade = 25 porque = 'A base técnica do SAP (Basis).' ) ).
  ENDMETHOD.

  METHOD categorias.
    SELECT * FROM zaig_categ ORDER BY ordem INTO TABLE @rt.
    IF rt IS INITIAL.
      rt = fabrica_categorias( ).
    ENDIF.
  ENDMETHOD.

  METHOD criterios.
    " (27/11/2026, aprovacao 2.9) os de fabrica (ZAIG_CAT_CRIT, classe S) e os do cliente (ZAIG_CAT_CRIT_C, classe C), com
    " a mesma chave: na mesma chave, o do cliente ganha
    SELECT * FROM zaig_cat_crit INTO TABLE @rt.
    SELECT * FROM zaig_cat_crit_c INTO TABLE @DATA(lt_cliente).
    LOOP AT lt_cliente INTO DATA(ls_c).
      DATA(ls_r) = CORRESPONDING zaig_cat_crit( ls_c ).
      READ TABLE rt TRANSPORTING NO FIELDS WITH KEY criterio = ls_r-criterio valor = ls_r-valor.
      IF sy-subrc = 0.
        MODIFY rt FROM ls_r INDEX sy-tabix.
      ELSE.
        APPEND ls_r TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD titulo.
    DATA(lv) = to_upper( condense( CONV string( iv ) ) ).
    DATA lv_t TYPE zaig_categ-titulo.
    SELECT SINGLE titulo FROM zaig_categ WHERE categoria_id = @lv INTO @lv_t.
    rv = lv_t.
    IF lv_t IS INITIAL.
      DATA(lt_fab) = fabrica_categorias( ).
      READ TABLE lt_fab INTO DATA(ls_fab) WITH KEY categoria_id = lv.
      rv = ls_fab-titulo.
    ENDIF.
    IF rv IS INITIAL.
      rv = lv.
    ENDIF.
  ENDMETHOD.

  METHOD frase_cat.
    DATA(lv) = to_upper( condense( CONV string( iv ) ) ).
    DATA lv_f TYPE zaig_categ-frase.
    SELECT SINGLE frase FROM zaig_categ WHERE categoria_id = @lv INTO @lv_f.
    rv = lv_f.
    IF lv_f IS INITIAL.
      DATA(lt_fab) = fabrica_categorias( ).
      READ TABLE lt_fab INTO DATA(ls_fab) WITH KEY categoria_id = lv.
      rv = ls_fab-frase.
    ENDIF.
    IF rv IS INITIAL.
      rv = to_lower( lv ).
    ENDIF.
  ENDMETHOD.

  METHOD nome_criterio.
    rv = SWITCH #( iv
      WHEN 'EXCECAO'    THEN `Exceção da empresa`
      WHEN 'GRUPO'      THEN `Grupo de autorização da tabela`
      WHEN 'COMPONENTE' THEN `Componente de aplicação do pacote`
      WHEN 'PACOTE'     THEN `Pacote`
      WHEN 'DOMINIO'    THEN `Domínio de um campo`
      WHEN 'ELEMENTO'   THEN `Elemento de dados de um campo`
      WHEN 'CAMPO'      THEN `Nome de um campo`
      WHEN 'BASE'       THEN `Tabela de base da view ou do CDS`
      WHEN 'ENTREGA'    THEN `Classe de entrega da tabela`
      WHEN 'TIPO'       THEN `Tipo do objeto`
      ELSE CONV string( iv ) ).
  ENDMETHOD.

  METHOD texto_criterio.
    DATA(lv_v) = condense( CONV string( iv_valor ) ).
    rv = SWITCH #( iv_criterio
      WHEN 'EXCECAO'    THEN |exceção gravada pela empresa|
      WHEN 'GRUPO'      THEN |grupo de autorização { lv_v }|
      WHEN 'COMPONENTE' THEN |componente { lv_v }|
      WHEN 'PACOTE'     THEN |pacote { lv_v }|
      WHEN 'DOMINIO'    THEN |domínio { lv_v }|
      WHEN 'ELEMENTO'   THEN |elemento de dados { lv_v }|
      WHEN 'CAMPO'      THEN |campo { lv_v }|
      WHEN 'BASE'       THEN |lê a tabela { lv_v }|
      WHEN 'ENTREGA'    THEN |classe de entrega { lv_v }|
      WHEN 'TIPO'       THEN |objeto do tipo { lv_v }|
      ELSE |{ iv_criterio } { lv_v }| ).
  ENDMETHOD.

  METHOD ordem.
    rv = SWITCH #( iv WHEN 'EXCECAO' THEN 0 WHEN 'GRUPO' THEN 1 WHEN 'COMPONENTE' THEN 2 WHEN 'PACOTE' THEN 3
                      WHEN 'DOMINIO' THEN 4 WHEN 'ELEMENTO' THEN 5 WHEN 'CAMPO' THEN 6 WHEN 'BASE' THEN 7
                      WHEN 'ENTREGA' THEN 8 WHEN 'TIPO' THEN 9 ELSE 10 ).
  ENDMETHOD.

  METHOD casa.
    DATA(lv_n) = to_upper( condense( CONV string( iv_nome ) ) ).
    DATA(lv_p) = to_upper( condense( CONV string( iv_padrao ) ) ).
    IF lv_n IS INITIAL OR lv_p IS INITIAL.
      RETURN.
    ENDIF.
    IF lv_p CA '*+'.
      rv = xsdbool( lv_n CP lv_p ).
    ELSE.
      rv = xsdbool( lv_n = lv_p ).
    ENDIF.
  ENDMETHOD.

  METHOD candidatar.
    " Um criterio, uma candidata por nome: a linha que casa com a maior prioridade (a da empresa ganha da de fabrica)
    DATA ls_melhor TYPE zaig_cat_crit.
    LOOP AT it_crit INTO DATA(ls_c) WHERE criterio = iv_criterio.
      IF casa( iv_nome = iv_nome iv_padrao = ls_c-valor ) = abap_true
         AND ( ls_melhor IS INITIAL OR ls_c-prioridade > ls_melhor-prioridade ).
        ls_melhor = ls_c.
      ENDIF.
    ENDLOOP.
    IF ls_melhor IS NOT INITIAL.
      APPEND VALUE #( criterio = iv_criterio valor = condense( CONV string( iv_nome ) ) categoria = ls_melhor-categoria
                      prioridade = ls_melhor-prioridade
                      texto = COND #( WHEN iv_texto IS NOT INITIAL THEN iv_texto
                                      ELSE texto_criterio( iv_criterio = iv_criterio iv_valor = iv_nome ) ) ) TO ct_ev.
    ENDIF.
  ENDMETHOD.

  METHOD bases_do_cds.
    SELECT SINGLE source FROM ddddlsrc WHERE ddlname = @iv_ddl AND as4local = 'A' INTO @DATA(lv_src).
    IF sy-subrc <> 0.
      RETURN.
    ENDIF.
    " Tira os comentarios antes de procurar o FROM e o JOIN
    lv_src = replace( val = lv_src pcre = `//[^\n]*` with = ` ` occ = 0 ).
    lv_src = replace( val = lv_src pcre = `/\*[\s\S]*?\*/` with = ` ` occ = 0 ).
    FIND ALL OCCURRENCES OF PCRE `(?i)\b(?:from|join)\s+([a-z0-9_/]+)` IN lv_src RESULTS DATA(lt_achados).
    LOOP AT lt_achados INTO DATA(ls_a).
      READ TABLE ls_a-submatches INTO DATA(ls_s) INDEX 1.
      CHECK sy-subrc = 0.
      DATA(lv_nome) = to_upper( substring( val = lv_src off = ls_s-offset len = ls_s-length ) ).
      IF NOT line_exists( rt[ table_line = lv_nome ] ) AND lines( rt ) < 8.
        APPEND lv_nome TO rt.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD classificar.
    DATA lv_obj_tadir TYPE tadir-object.
    DATA lv_nome_tadir TYPE tadir-obj_name.
    DATA lt_bases TYPE string_table.
    DATA lv_ddl TYPE string.
    rs-objeto = to_upper( condense( CONV string( iv_objeto ) ) ).
    DATA(lt_crit) = criterios( ).
    IF lt_crit IS INITIAL.
      lt_crit = fabrica_criterios( ).
    ENDIF.

    IF rs-objeto IS INITIAL OR rs-objeto CA '*%'.
      rs-tipo = `PADRAO`.
    ELSE.
      " 0. A excecao da empresa
      SELECT SINGLE categoria, motivo FROM zaig_cat_exc WHERE objeto = @rs-objeto INTO @DATA(ls_exc).
      IF sy-subrc = 0.
        APPEND VALUE #( criterio = `EXCECAO` valor = rs-objeto categoria = ls_exc-categoria prioridade = 1000
                        texto = |exceção gravada pela empresa: { condense( CONV string( ls_exc-motivo ) ) }| ) TO rs-evidencias.
      ENDIF.

      " O que o objeto e: tabela, view, estrutura, CDS ou codigo
      SELECT SINGLE tabclass, contflag FROM dd02l WHERE tabname = @rs-objeto AND as4local = 'A' INTO @DATA(ls_dd).
      IF sy-subrc = 0.
        rs-tipo = SWITCH #( ls_dd-tabclass WHEN 'VIEW' THEN `VIEW` WHEN 'INTTAB' OR 'APPEND' THEN `ESTRUTURA` ELSE `TABELA` ).
        lv_obj_tadir  = COND #( WHEN ls_dd-tabclass = 'VIEW' THEN 'VIEW' ELSE 'TABL' ).
        lv_nome_tadir = rs-objeto.
        IF ls_dd-tabclass = 'VIEW'.
          SELECT SINGLE ddlname FROM ddldependency WHERE objectname = @rs-objeto AND state = 'A' INTO @lv_ddl.
        ENDIF.
      ELSE.
        SELECT SINGLE ddlname FROM ddldependency WHERE objectname = @rs-objeto AND state = 'A' INTO @lv_ddl.
        IF sy-subrc = 0.
          rs-tipo = `CDS`.
          lv_obj_tadir  = 'DDLS'.
          lv_nome_tadir = lv_ddl.
        ELSE.
          SELECT object FROM tadir
            WHERE pgmid = 'R3TR' AND obj_name = @rs-objeto
              AND object IN ('CLAS','INTF','PROG','FUGR','DDLS','BDEF','SRVD','SRVB','ENHO','XSLT','DCLS','TRAN','DTEL','DOMA','TTYP')
            ORDER BY object INTO TABLE @DATA(lt_obj) UP TO 1 ROWS.
          IF lt_obj IS NOT INITIAL.
            lv_obj_tadir  = lt_obj[ 1 ]-object.
            lv_nome_tadir = rs-objeto.
            rs-tipo = COND #( WHEN lv_obj_tadir = 'DDLS' THEN `CDS` ELSE `CODIGO` ).
            IF lv_obj_tadir = 'DDLS'.
              lv_ddl = rs-objeto.
            ENDIF.
          ELSE.
            rs-tipo = `DESCONHECIDO`.
          ENDIF.
        ENDIF.
      ENDIF.

      " 1. O grupo de autorizacao (tabela e view)
      IF rs-tipo = `TABELA` OR rs-tipo = `VIEW`.
        SELECT SINGLE cclass FROM tddat WHERE tabname = @rs-objeto INTO @DATA(lv_grupo).
        IF sy-subrc = 0 AND lv_grupo IS NOT INITIAL.
          candidatar( EXPORTING it_crit = lt_crit iv_criterio = `GRUPO` iv_nome = lv_grupo CHANGING ct_ev = rs-evidencias ).
        ENDIF.
      ENDIF.

      " 2. O pacote e o componente de aplicacao dele
      IF lv_obj_tadir IS NOT INITIAL.
        SELECT SINGLE devclass FROM tadir WHERE pgmid = 'R3TR' AND object = @lv_obj_tadir AND obj_name = @lv_nome_tadir
          INTO @DATA(lv_pacote).
        IF sy-subrc = 0 AND lv_pacote IS NOT INITIAL.
          rs-pacote = lv_pacote.
          SELECT SINGLE component FROM tdevc WHERE devclass = @lv_pacote INTO @DATA(lv_comp_id).
          IF lv_comp_id IS NOT INITIAL.
            SELECT SINGLE ps_posid FROM df14l WHERE fctr_id = @lv_comp_id AND as4local = 'A' INTO @DATA(lv_comp).
            rs-componente = lv_comp.
          ENDIF.
          IF rs-componente IS NOT INITIAL.
            candidatar( EXPORTING it_crit = lt_crit iv_criterio = `COMPONENTE` iv_nome = rs-componente
                                  iv_texto = |componente { rs-componente } (pacote { lv_pacote })| CHANGING ct_ev = rs-evidencias ).
          ENDIF.
          candidatar( EXPORTING it_crit = lt_crit iv_criterio = `PACOTE` iv_nome = lv_pacote CHANGING ct_ev = rs-evidencias ).
        ENDIF.
      ENDIF.

      " 3. Os campos: o dominio, o elemento de dados e o nome (o primeiro campo que casa em cada criterio)
      IF rs-tipo = `TABELA` OR rs-tipo = `VIEW` OR rs-tipo = `ESTRUTURA`.
        SELECT fieldname, rollname, domname FROM dd03l
          WHERE tabname = @rs-objeto AND as4local = 'A' AND fieldname NOT LIKE '.%'
          ORDER BY position INTO TABLE @DATA(lt_campo).
        DATA lt_ev_campo TYPE ty_t_evidencia.
        TYPES: BEGIN OF ty_conta,
                 categoria TYPE string,
                 n         TYPE i,
               END OF ty_conta.
        DATA lt_conta TYPE STANDARD TABLE OF ty_conta WITH EMPTY KEY.
        " Cada campo vale pelo criterio mais forte que casa com ele (o dominio, o elemento de dados ou o nome)
        LOOP AT lt_campo INTO DATA(ls_campo).
          DATA ls_melhor TYPE ty_evidencia.
          CLEAR ls_melhor.
          LOOP AT lt_crit INTO DATA(ls_cr) WHERE criterio = `DOMINIO` OR criterio = `ELEMENTO` OR criterio = `CAMPO`.
            DATA(lv_nome_c) = SWITCH string( ls_cr-criterio WHEN `DOMINIO` THEN CONV string( ls_campo-domname )
                                                            WHEN `ELEMENTO` THEN CONV string( ls_campo-rollname )
                                                            ELSE CONV string( ls_campo-fieldname ) ).
            CHECK casa( iv_nome = lv_nome_c iv_padrao = ls_cr-valor ) = abap_true.
            CHECK ls_cr-prioridade > ls_melhor-prioridade.
            ls_melhor = VALUE #( criterio = ls_cr-criterio valor = lv_nome_c categoria = ls_cr-categoria prioridade = ls_cr-prioridade
                                 texto = SWITCH #( ls_cr-criterio
                                   WHEN `DOMINIO`  THEN |campo { ls_campo-fieldname } com o domínio { ls_campo-domname }|
                                   WHEN `ELEMENTO` THEN |campo { ls_campo-fieldname } com o elemento de dados { ls_campo-rollname }|
                                   ELSE |campo { ls_campo-fieldname }| ) ).
          ENDLOOP.
          CHECK ls_melhor-categoria IS NOT INITIAL.
          READ TABLE lt_conta ASSIGNING FIELD-SYMBOL(<n>) WITH KEY categoria = ls_melhor-categoria.
          IF sy-subrc <> 0.
            APPEND VALUE #( categoria = ls_melhor-categoria ) TO lt_conta ASSIGNING <n>.
          ENDIF.
          <n>-n = <n>-n + 1.
          READ TABLE lt_ev_campo ASSIGNING FIELD-SYMBOL(<ev>) WITH KEY categoria = ls_melhor-categoria.
          IF sy-subrc <> 0.
            APPEND ls_melhor TO lt_ev_campo.
          ELSEIF <ev>-prioridade < ls_melhor-prioridade.
            <ev> = ls_melhor.
          ENDIF.
        ENDLOOP.
        " Um campo so e sinal fraco (a BKPF tem o IBAN do recebedor e nao e tabela de banco): pesa 30 a menos.
        " Dois campos ou mais da mesma categoria dizem do que a tabela trata.
        LOOP AT lt_ev_campo ASSIGNING <ev>.
          DATA(lv_n) = VALUE i( lt_conta[ categoria = <ev>-categoria ]-n OPTIONAL ).
          IF lv_n < 2.
            <ev>-prioridade = <ev>-prioridade - 30.
            <ev>-texto = <ev>-texto && `, um campo só`.
          ELSE.
            <ev>-texto = |{ lv_n } campos, como o { <ev>-texto }|.
          ENDIF.
        ENDLOOP.
        APPEND LINES OF lt_ev_campo TO rs-evidencias.
      ENDIF.

      " 4. A tabela de base: a view (DD26S) e o CDS (o fonte do DDL)
      IF iv_nivel < 2.
        IF rs-tipo = `VIEW` AND lv_ddl IS INITIAL.
          SELECT tabname FROM dd26s WHERE viewname = @rs-objeto AND as4local = 'A' INTO TABLE @DATA(lt_dd26).
          LOOP AT lt_dd26 INTO DATA(ls_26).
            APPEND CONV string( ls_26-tabname ) TO lt_bases.
          ENDLOOP.
        ENDIF.
        IF lv_ddl IS NOT INITIAL.
          lt_bases = bases_do_cds( lv_ddl ).
        ENDIF.
        LOOP AT lt_bases INTO DATA(lv_base) WHERE table_line <> rs-objeto.
          DATA(ls_b) = classificar( iv_objeto = lv_base iv_nivel = iv_nivel + 1 ).
          IF ls_b-categoria IS NOT INITIAL AND ls_b-categoria <> c_sem.
            APPEND VALUE #( criterio = `BASE` valor = lv_base categoria = ls_b-categoria
                            prioridade = COND #( WHEN ls_b-prioridade >= 1000 THEN 95 ELSE ls_b-prioridade )
                            texto = |lê a tabela { lv_base }, que é { frase_cat( ls_b-categoria ) } ({ ls_b-texto })| ) TO rs-evidencias.
          ENDIF.
        ENDLOOP.
      ENDIF.

      " 5. A classe de entrega da tabela e o tipo do objeto
      IF ls_dd-contflag IS NOT INITIAL AND ( rs-tipo = `TABELA` ).
        candidatar( EXPORTING it_crit = lt_crit iv_criterio = `ENTREGA` iv_nome = ls_dd-contflag CHANGING ct_ev = rs-evidencias ).
      ENDIF.
      IF rs-tipo = `CODIGO`.
        candidatar( EXPORTING it_crit = lt_crit iv_criterio = `TIPO` iv_nome = lv_obj_tadir CHANGING ct_ev = rs-evidencias ).
      ENDIF.
    ENDIF.

    " A vencedora: a maior prioridade; no empate, o criterio que vem antes. A ingenua: o primeiro na ordem.
    DATA lv_melhor TYPE i VALUE -1.
    DATA lv_ordem_melhor TYPE i VALUE 99.
    DATA lv_ordem_ing TYPE i VALUE 99.
    LOOP AT rs-evidencias INTO DATA(ls_e).
      DATA(lv_o) = ordem( ls_e-criterio ).
      IF ls_e-prioridade > lv_melhor OR ( ls_e-prioridade = lv_melhor AND lv_o < lv_ordem_melhor ).
        lv_melhor = ls_e-prioridade.
        lv_ordem_melhor = lv_o.
        rs-categoria  = ls_e-categoria.
        rs-criterio   = ls_e-criterio.
        rs-valor      = ls_e-valor.
        rs-prioridade = ls_e-prioridade.
        rs-texto      = ls_e-texto.
      ENDIF.
      IF lv_o < lv_ordem_ing.
        lv_ordem_ing = lv_o.
        rs-ingenua = ls_e-categoria.
      ENDIF.
    ENDLOOP.
    IF rs-categoria IS INITIAL.
      rs-categoria = c_sem.
      rs-ingenua   = c_sem.
      rs-texto = SWITCH #( rs-tipo
        WHEN `PADRAO`       THEN `é um padrão de busca, não um objeto`
        WHEN `DESCONHECIDO` THEN `não existe neste SAP`
        ELSE `nenhum critério reconheceu o objeto` ).
    ENDIF.
    rs-titulo = titulo( rs-categoria ).
    rs-frase  = |{ rs-objeto } é { frase_cat( rs-categoria ) } ({ rs-texto })|.
  ENDMETHOD.

  METHOD de.
    DATA lv_agora TYPE timestampl.
    DATA ls_c TYPE zaig_cat_cache.
    DATA(lv) = to_upper( condense( CONV string( iv_objeto ) ) ).
    IF lv IS INITIAL OR lv CA '*%' OR strlen( lv ) > 40.
      rs = classificar( lv ).
      RETURN.
    ENDIF.
    GET TIME STAMP FIELD lv_agora.
    DATA(lv_validade) = cl_abap_tstmp=>subtractsecs( tstmp = lv_agora secs = 7 * 86400 ).
    SELECT SINGLE * FROM zaig_cat_cache WHERE objeto = @lv INTO @ls_c.
    IF sy-subrc = 0 AND ls_c-calculado_em >= lv_validade.
      rs = VALUE #( objeto = lv categoria = ls_c-categoria criterio = ls_c-criterio valor = ls_c-valor texto = ls_c-texto
                    titulo = titulo( ls_c-categoria ) ).
      rs-frase = |{ lv } é { frase_cat( rs-categoria ) } ({ rs-texto })|.
      RETURN.
    ENDIF.
    rs = classificar( lv ).
    ls_c = VALUE #( objeto = lv categoria = rs-categoria criterio = rs-criterio valor = rs-valor texto = rs-texto
                    calculado_em = lv_agora ).
    MODIFY zaig_cat_cache FROM @ls_c.
  ENDMETHOD.

  METHOD limpar_cache.
    DELETE FROM zaig_cat_cache WHERE objeto <> ' '.
  ENDMETHOD.
ENDCLASS.

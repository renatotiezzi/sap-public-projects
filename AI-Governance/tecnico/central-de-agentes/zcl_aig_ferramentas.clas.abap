CLASS zcl_aig_ferramentas DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: as ferramentas do catalogo, todas de leitura.
* Cada ferramenta do catalogo (ZAIG_FERRAM) aponta para uma implementacao daqui. Quem chama e a porta
* (ZCL_AIG_PORTA), depois de conferir o agente, o perfil, a categoria do alvo (as funcoes do acesso) e o orcamento.
* Aqui ficam o limite de linhas, a mascara de campos e o AUTHORITY-CHECK do proprio usuario.
  PUBLIC SECTION.
    CONSTANTS: c_padrao_linhas TYPE i VALUE 100,
               c_padrao_hora   TYPE i VALUE 60.
    TYPES: BEGIN OF ty_filtro,
             campo    TYPE string,
             operador TYPE string,
             valor    TYPE string,
           END OF ty_filtro,
           ty_t_filtro TYPE STANDARD TABLE OF ty_filtro WITH EMPTY KEY,
           BEGIN OF ty_args,
             tabela     TYPE string,
             campos     TYPE string_table,
             filtros    TYPE ty_t_filtro,
             max_linhas TYPE i,
             tipo       TYPE string,
             nome       TYPE string,
             da_linha   TYPE i,
             consulta   TYPE string,
           END OF ty_args,
           BEGIN OF ty_saida,
             motivo TYPE string,
             texto  TYPE string,
             linhas TYPE i,
           END OF ty_saida.
    "! O esquema JSON dos argumentos de uma implementacao (para o tools/list)
    CLASS-METHODS esquema
      IMPORTING iv_implementacao TYPE clike
      RETURNING VALUE(rv_json)   TYPE string.
    "! O alvo da chamada: a tabela, o objeto ou a consulta
    CLASS-METHODS alvo
      IMPORTING iv_implementacao TYPE clike
                is_args          TYPE ty_args
      RETURNING VALUE(rv_alvo)   TYPE string.
    "! O nome esta na lista? Lista vazia libera nada; * libera tudo; aceita padrao com *
    CLASS-METHODS na_lista
      IMPORTING iv_nome       TYPE clike
                iv_lista      TYPE clike
      RETURNING VALUE(rv_sim) TYPE abap_bool.
    "! Roda a ferramenta. motivo vazio = executou; senao, o codigo da recusa e o texto
    CLASS-METHODS executar
      IMPORTING iv_implementacao TYPE clike
                is_args          TYPE ty_args
                is_perm          TYPE zaig_permis
      RETURNING VALUE(rs_saida)  TYPE ty_saida.
  PRIVATE SECTION.
    CLASS-METHODS limite
      IMPORTING is_args       TYPE ty_args
                is_perm       TYPE zaig_permis
      RETURNING VALUE(rv_max) TYPE i.
    CLASS-METHODS ler_tabela
      IMPORTING is_args         TYPE ty_args
                is_perm         TYPE zaig_permis
      RETURNING VALUE(rs_saida) TYPE ty_saida.
    CLASS-METHODS descrever_tabela
      IMPORTING is_args         TYPE ty_args
                is_perm         TYPE zaig_permis
      RETURNING VALUE(rs_saida) TYPE ty_saida.
    CLASS-METHODS ler_fonte
      IMPORTING is_args         TYPE ty_args
                is_perm         TYPE zaig_permis
      RETURNING VALUE(rs_saida) TYPE ty_saida.
    CLASS-METHODS buscar_objeto
      IMPORTING is_args         TYPE ty_args
                is_perm         TYPE zaig_permis
      RETURNING VALUE(rs_saida) TYPE ty_saida.
ENDCLASS.

CLASS zcl_aig_ferramentas IMPLEMENTATION.
  METHOD esquema.
    CASE iv_implementacao.
      WHEN 'LER_TABELA'.
        rv_json = `{"type":"object","properties":{`
          && `"tabela":{"type":"string","description":"Nome da tabela (ex.: T001)"},`
          && `"campos":{"type":"array","items":{"type":"string"},"description":"Campos a trazer (vazio = todos os liberados)"},`
          && `"filtros":{"type":"array","description":"Condições, todas juntas (E)","items":{"type":"object","properties":{`
          && `"campo":{"type":"string"},"operador":{"type":"string","enum":["EQ","NE","GT","GE","LT","LE","LIKE"]},"valor":{"type":"string"}},`
          && `"required":["campo","operador","valor"]}},`
          && `"max_linhas":{"type":"integer","description":"Máximo de linhas (o perfil limita)"}},`
          && `"required":["tabela"]}`.
      WHEN 'DESCREVER_TABELA'.
        rv_json = `{"type":"object","properties":{`
          && `"tabela":{"type":"string","description":"Nome da tabela (ex.: T001)"}},`
          && `"required":["tabela"]}`.
      WHEN 'LER_FONTE'.
        rv_json = `{"type":"object","properties":{`
          && `"tipo":{"type":"string","enum":["PROG","CLAS","INTF"],"description":"Tipo do objeto (padrão PROG)"},`
          && `"nome":{"type":"string","description":"Nome do programa, da classe ou da interface"},`
          && `"da_linha":{"type":"integer","description":"Primeira linha a trazer (padrão 1)"},`
          && `"max_linhas":{"type":"integer","description":"Máximo de linhas (o perfil limita)"}},`
          && `"required":["nome"]}`.
      WHEN 'BUSCAR_OBJETO'.
        rv_json = `{"type":"object","properties":{`
          && `"consulta":{"type":"string","description":"Nome ou padrão com * (ex.: ZCL_FI*)"},`
          && `"tipo":{"type":"string","description":"Opcional: o tipo do objeto (PROG, CLAS, INTF, TABL, DDLS...)"},`
          && `"max_linhas":{"type":"integer","description":"Máximo de objetos (o perfil limita)"}},`
          && `"required":["consulta"]}`.
      WHEN OTHERS.
        rv_json = `{"type":"object","properties":{}}`.
    ENDCASE.
  ENDMETHOD.

  METHOD alvo.
    CASE iv_implementacao.
      WHEN 'LER_TABELA' OR 'DESCREVER_TABELA'.
        rv_alvo = is_args-tabela.
      WHEN 'LER_FONTE'.
        rv_alvo = is_args-nome.
      WHEN 'BUSCAR_OBJETO'.
        rv_alvo = is_args-consulta.
    ENDCASE.
    rv_alvo = to_upper( condense( rv_alvo ) ).
  ENDMETHOD.

  METHOD na_lista.
    DATA lv_lista TYPE string.
    DATA lv_nome  TYPE string.
    DATA lt_itens TYPE string_table.
    lv_lista = iv_lista.
    lv_nome  = iv_nome.
    lv_lista = to_upper( lv_lista ).
    lv_nome  = to_upper( condense( lv_nome ) ).
    IF lv_nome IS INITIAL.
      RETURN.
    ENDIF.
    REPLACE ALL OCCURRENCES OF `;` IN lv_lista WITH `,`.
    SPLIT lv_lista AT `,` INTO TABLE lt_itens.
    LOOP AT lt_itens INTO DATA(lv_item).
      lv_item = condense( lv_item ).
      IF lv_item IS INITIAL.
        CONTINUE.
      ENDIF.
      IF lv_nome CP lv_item.
        rv_sim = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD limite.
    rv_max = is_perm-max_linhas.
    IF rv_max <= 0.
      rv_max = c_padrao_linhas.
    ENDIF.
    IF is_args-max_linhas > 0 AND is_args-max_linhas < rv_max.
      rv_max = is_args-max_linhas.
    ENDIF.
  ENDMETHOD.

  METHOD executar.
    TRY.
        CASE iv_implementacao.
          WHEN 'LER_TABELA'.
            rs_saida = ler_tabela( is_args = is_args is_perm = is_perm ).
          WHEN 'DESCREVER_TABELA'.
            rs_saida = descrever_tabela( is_args = is_args is_perm = is_perm ).
          WHEN 'LER_FONTE'.
            rs_saida = ler_fonte( is_args = is_args is_perm = is_perm ).
          WHEN 'BUSCAR_OBJETO'.
            rs_saida = buscar_objeto( is_args = is_args is_perm = is_perm ).
          WHEN OTHERS.
            rs_saida-motivo = `IMPLEMENTACAO_DESCONHECIDA`.
            rs_saida-texto  = |A implementação { iv_implementacao } não existe nesta versão da Central de Agentes.|.
        ENDCASE.
      CATCH cx_root INTO DATA(lx_erro).
        CLEAR rs_saida.
        rs_saida-motivo = `ERRO_DE_EXECUCAO`.
        rs_saida-texto  = lx_erro->get_text( ).
    ENDTRY.
  ENDMETHOD.

  METHOD ler_tabela.
    DATA lv_tab        TYPE tabname.
    DATA lv_campo      TYPE string.
    DATA lt_campos     TYPE string_table.
    DATA lt_sel        TYPE string_table.
    DATA lt_mascarados TYPE string_table.
    DATA lt_comp       TYPE cl_abap_structdescr=>component_table.
    DATA lt_where      TYPE string_table.
    DATA lr_dados      TYPE REF TO data.
    FIELD-SYMBOLS <lt_dados> TYPE STANDARD TABLE.

    lv_tab = to_upper( condense( is_args-tabela ) ).
    SELECT SINGLE tabclass FROM dd02l
      WHERE tabname = @lv_tab AND as4local = 'A' AND as4vers = '0000'
      INTO @DATA(lv_classe).
    IF sy-subrc <> 0 OR lv_classe <> 'TRANSP'.
      rs_saida-motivo = `ALVO_INVALIDO`.
      rs_saida-texto  = |{ lv_tab } não é uma tabela transparente do dicionário.|.
      RETURN.
    ENDIF.

    " A autorizacao do proprio usuario para a tabela (S_TABU_NAM ou S_TABU_DIS)
    CALL FUNCTION 'VIEW_AUTHORITY_CHECK'
      EXPORTING
        view_action                = 'S'
        view_name                  = lv_tab
        no_warning_for_clientindep = 'X'
      EXCEPTIONS
        OTHERS                     = 1.
    IF sy-subrc <> 0.
      rs_saida-motivo = `SEM_AUTORIZACAO_SAP`.
      rs_saida-texto  = |O usuário { sy-uname } não tem a autorização do SAP para ler a tabela { lv_tab }.|.
      RETURN.
    ENDIF.

    DATA(lo_estrutura) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_name( lv_tab ) ).
    DATA(lt_ddic) = lo_estrutura->get_ddic_field_list( ).

    IF is_args-campos IS INITIAL.
      LOOP AT lt_ddic INTO DATA(ls_ddic).
        lv_campo = ls_ddic-fieldname.
        APPEND lv_campo TO lt_campos.
      ENDLOOP.
    ELSE.
      LOOP AT is_args-campos INTO lv_campo.
        lv_campo = to_upper( condense( lv_campo ) ).
        READ TABLE lt_ddic TRANSPORTING NO FIELDS WITH KEY fieldname = lv_campo.
        IF sy-subrc <> 0.
          rs_saida-motivo = `ARGUMENTO_INVALIDO`.
          rs_saida-texto  = |O campo { lv_campo } não existe na tabela { lv_tab }.|.
          RETURN.
        ENDIF.
        APPEND lv_campo TO lt_campos.
      ENDLOOP.
    ENDIF.

    " Campo mascarado nao entra no SELECT: o dado nao sai do banco
    LOOP AT lt_campos INTO lv_campo.
      IF na_lista( iv_nome = lv_campo iv_lista = is_perm-mascarados ) = abap_true.
        APPEND lv_campo TO lt_mascarados.
        CONTINUE.
      ENDIF.
      APPEND lv_campo TO lt_sel.
      APPEND VALUE #( name = lv_campo type = lo_estrutura->get_component_type( lv_campo ) ) TO lt_comp.
    ENDLOOP.
    IF lt_sel IS INITIAL.
      rs_saida-motivo = `CAMPO_MASCARADO`.
      rs_saida-texto  = |Todos os campos pedidos da tabela { lv_tab } são mascarados neste perfil.|.
      RETURN.
    ENDIF.

    " O filtro e uma lista de condicoes (campo, operador, valor), nunca SQL livre
    LOOP AT is_args-filtros INTO DATA(ls_filtro).
      DATA(lv_fcampo) = to_upper( condense( ls_filtro-campo ) ).
      DATA(lv_fop)    = to_upper( condense( ls_filtro-operador ) ).
      READ TABLE lt_ddic TRANSPORTING NO FIELDS WITH KEY fieldname = lv_fcampo.
      IF sy-subrc <> 0.
        rs_saida-motivo = `ARGUMENTO_INVALIDO`.
        rs_saida-texto  = |O campo { lv_fcampo } do filtro não existe na tabela { lv_tab }.|.
        RETURN.
      ENDIF.
      IF na_lista( iv_nome = lv_fcampo iv_lista = is_perm-mascarados ) = abap_true.
        rs_saida-motivo = `CAMPO_MASCARADO`.
        rs_saida-texto  = |O campo { lv_fcampo } é mascarado neste perfil e não pode ser usado em filtro.|.
        RETURN.
      ENDIF.
      IF lv_fop <> 'EQ' AND lv_fop <> 'NE' AND lv_fop <> 'GT' AND lv_fop <> 'GE'
         AND lv_fop <> 'LT' AND lv_fop <> 'LE' AND lv_fop <> 'LIKE'.
        rs_saida-motivo = `ARGUMENTO_INVALIDO`.
        rs_saida-texto  = |Operador { lv_fop } não aceito. Use EQ, NE, GT, GE, LT, LE ou LIKE.|.
        RETURN.
      ENDIF.
      APPEND |{ lv_fcampo } { lv_fop } { cl_abap_dyn_prg=>quote( ls_filtro-valor ) }| TO lt_where.
    ENDLOOP.
    DATA(lv_where)  = concat_lines_of( table = lt_where sep = ` AND ` ).
    DATA(lv_campos) = concat_lines_of( table = lt_sel sep = `, ` ).
    DATA(lv_max)    = limite( is_args = is_args is_perm = is_perm ).

    DATA(lo_linha)  = cl_abap_structdescr=>create( lt_comp ).
    DATA(lo_tabela) = cl_abap_tabledescr=>create( lo_linha ).
    CREATE DATA lr_dados TYPE HANDLE lo_tabela.
    ASSIGN lr_dados->* TO <lt_dados>.

    SELECT (lv_campos) FROM (lv_tab) WHERE (lv_where)
      INTO CORRESPONDING FIELDS OF TABLE @<lt_dados> UP TO @lv_max ROWS.

    rs_saida-linhas = lines( <lt_dados> ).
    rs_saida-texto = `{"tabela":"` && lv_tab && `","linhas":` && |{ rs_saida-linhas }|
      && `,"limite":` && |{ lv_max }|
      && `,"campos_mascarados":` && /ui2/cl_json=>serialize( data = lt_mascarados )
      && `,"dados":` && /ui2/cl_json=>serialize( data = <lt_dados> ) && `}`.
  ENDMETHOD.

  METHOD descrever_tabela.
    TYPES: BEGIN OF ty_campo,
             campo     TYPE string,
             chave     TYPE abap_bool,
             tipo      TYPE string,
             tamanho   TYPE i,
             decimais  TYPE i,
             descricao TYPE string,
             mascarado TYPE abap_bool,
           END OF ty_campo.
    DATA lt_campos TYPE STANDARD TABLE OF ty_campo WITH EMPTY KEY.
    DATA lv_tab    TYPE tabname.
    DATA lv_tipo   TYPE trobjtype VALUE 'TABL'.
    DATA lv_obj    TYPE sobj_name.

    lv_tab = to_upper( condense( is_args-tabela ) ).
    SELECT SINGLE tabclass FROM dd02l
      WHERE tabname = @lv_tab AND as4local = 'A' AND as4vers = '0000'
      INTO @DATA(lv_classe).
    IF sy-subrc <> 0.
      rs_saida-motivo = `ALVO_INVALIDO`.
      rs_saida-texto  = |{ lv_tab } não existe no dicionário.|.
      RETURN.
    ENDIF.
    lv_obj = lv_tab.
    " O pacote do objeto tambem (25/11/2026, item 4 da auditoria v2): a S_DEVELOP fechando um pacote vale aqui
    SELECT SINGLE devclass FROM tadir WHERE pgmid = 'R3TR' AND object = @lv_tipo AND obj_name = @lv_obj
      INTO @DATA(lv_pac_tab).
    AUTHORITY-CHECK OBJECT 'S_DEVELOP'
      ID 'DEVCLASS' FIELD lv_pac_tab
      ID 'OBJTYPE'  FIELD lv_tipo
      ID 'OBJNAME'  FIELD lv_obj
      ID 'P_GROUP'  DUMMY
      ID 'ACTVT'    FIELD '03'.
    IF sy-subrc <> 0.
      rs_saida-motivo = `SEM_AUTORIZACAO_SAP`.
      rs_saida-texto  = |O usuário { sy-uname } não tem a autorização do SAP para ver o dicionário ({ lv_tab }).|.
      RETURN.
    ENDIF.

    DATA(lo_estrutura) = CAST cl_abap_structdescr( cl_abap_typedescr=>describe_by_name( lv_tab ) ).
    LOOP AT lo_estrutura->get_ddic_field_list( ) INTO DATA(ls_ddic).
      APPEND VALUE #( campo     = ls_ddic-fieldname
                      chave     = ls_ddic-keyflag
                      tipo      = ls_ddic-datatype
                      tamanho   = ls_ddic-leng
                      decimais  = ls_ddic-decimals
                      descricao = ls_ddic-fieldtext
                      mascarado = na_lista( iv_nome = ls_ddic-fieldname iv_lista = is_perm-mascarados ) ) TO lt_campos.
    ENDLOOP.
    SELECT SINGLE ddtext FROM dd02t
      WHERE tabname = @lv_tab AND ddlanguage = @sy-langu AND as4local = 'A' AND as4vers = '0000'
      INTO @DATA(lv_texto).
    rs_saida-linhas = lines( lt_campos ).
    rs_saida-texto = `{"tabela":"` && lv_tab && `","categoria":"` && lv_classe && `","descricao":"`
      && escape( val = CONV string( lv_texto ) format = cl_abap_format=>e_json_string ) && `","campos":`
      && /ui2/cl_json=>serialize( data = lt_campos pretty_name = /ui2/cl_json=>pretty_mode-low_case ) && `}`.
  ENDMETHOD.

  METHOD ler_fonte.
    DATA lv_tipo   TYPE trobjtype.
    DATA lv_nome   TYPE sobj_name.
    DATA lv_prog   TYPE progname.
    DATA lt_fonte  TYPE string_table.
    DATA lv_de     TYPE i.
    DATA lv_ate    TYPE i.

    lv_tipo = to_upper( condense( is_args-tipo ) ).
    IF lv_tipo IS INITIAL.
      lv_tipo = 'PROG'.
    ENDIF.
    lv_nome = to_upper( condense( is_args-nome ) ).
    IF lv_tipo <> 'PROG' AND lv_tipo <> 'CLAS' AND lv_tipo <> 'INTF'.
      rs_saida-motivo = `ARGUMENTO_INVALIDO`.
      rs_saida-texto  = |Tipo { lv_tipo } não aceito. Use PROG, CLAS ou INTF.|.
      RETURN.
    ENDIF.
    SELECT SINGLE devclass FROM tadir
      WHERE pgmid = 'R3TR' AND object = @lv_tipo AND obj_name = @lv_nome
      INTO @DATA(lv_pacote).
    IF sy-subrc <> 0.
      rs_saida-motivo = `ALVO_INVALIDO`.
      rs_saida-texto  = |{ lv_tipo } { lv_nome } não existe no repositório.|.
      RETURN.
    ENDIF.
    AUTHORITY-CHECK OBJECT 'S_DEVELOP'
      ID 'DEVCLASS' FIELD lv_pacote
      ID 'OBJTYPE'  FIELD lv_tipo
      ID 'OBJNAME'  FIELD lv_nome
      ID 'P_GROUP'  DUMMY
      ID 'ACTVT'    FIELD '03'.
    IF sy-subrc <> 0.
      rs_saida-motivo = `SEM_AUTORIZACAO_SAP`.
      rs_saida-texto  = |O usuário { sy-uname } não tem a autorização do SAP para ler o código de { lv_tipo } { lv_nome }.|.
      RETURN.
    ENDIF.

    IF lv_tipo = 'PROG'.
      lv_prog = lv_nome.
      READ REPORT lv_prog INTO lt_fonte.
    ELSE.
      DATA(lo_fonte) = cl_oo_factory=>create_instance( )->create_clif_source( clif_name = lv_nome version = 'A' ).
      lo_fonte->get_source( IMPORTING source = lt_fonte ).
    ENDIF.
    IF lt_fonte IS INITIAL.
      rs_saida-motivo = `ALVO_INVALIDO`.
      rs_saida-texto  = |{ lv_tipo } { lv_nome } não tem código ativo para ler.|.
      RETURN.
    ENDIF.

    lv_de = is_args-da_linha.
    IF lv_de < 1.
      lv_de = 1.
    ENDIF.
    lv_ate = lv_de + limite( is_args = is_args is_perm = is_perm ) - 1.
    IF lv_ate > lines( lt_fonte ).
      lv_ate = lines( lt_fonte ).
    ENDIF.
    rs_saida-texto = |{ lv_tipo } { lv_nome }: linhas { lv_de } a { lv_ate } de { lines( lt_fonte ) }|.
    LOOP AT lt_fonte INTO DATA(lv_linha) FROM lv_de TO lv_ate.
      rs_saida-texto = rs_saida-texto && cl_abap_char_utilities=>newline && lv_linha.
      rs_saida-linhas = rs_saida-linhas + 1.
    ENDLOOP.
  ENDMETHOD.

  METHOD buscar_objeto.
    TYPES: BEGIN OF ty_obj,
             tipo   TYPE string,
             nome   TYPE string,
             pacote TYPE string,
           END OF ty_obj.
    DATA lt_saida  TYPE STANDARD TABLE OF ty_obj WITH EMPTY KEY.
    DATA lv_padrao TYPE string.
    DATA lv_tipo   TYPE trobjtype.

    lv_padrao = to_upper( condense( is_args-consulta ) ).
    IF strlen( lv_padrao ) < 2.
      rs_saida-motivo = `ARGUMENTO_INVALIDO`.
      rs_saida-texto  = `A consulta precisa de pelo menos 2 caracteres.`.
      RETURN.
    ENDIF.
    REPLACE ALL OCCURRENCES OF `*` IN lv_padrao WITH `%`.
    IF lv_padrao NS `%`.
      lv_padrao = lv_padrao && `%`.
    ENDIF.
    lv_tipo = to_upper( condense( is_args-tipo ) ).

    " A porta de entrada: sem ver o repositorio em nenhum pacote, nem busca
    AUTHORITY-CHECK OBJECT 'S_DEVELOP'
      ID 'DEVCLASS' DUMMY
      ID 'OBJTYPE'  DUMMY
      ID 'OBJNAME'  DUMMY
      ID 'P_GROUP'  DUMMY
      ID 'ACTVT'    FIELD '03'.
    IF sy-subrc <> 0.
      rs_saida-motivo = `SEM_AUTORIZACAO_SAP`.
      rs_saida-texto  = |O usuário { sy-uname } não tem a autorização do SAP para ver o repositório.|.
      RETURN.
    ENDIF.

    SELECT object, obj_name, devclass FROM tadir
      WHERE pgmid = 'R3TR' AND obj_name LIKE @lv_padrao AND delflag = @space
      ORDER BY obj_name, object
      INTO TABLE @DATA(lt_tadir) UP TO 5000 ROWS.
    DATA(lv_max) = limite( is_args = is_args is_perm = is_perm ).
    DATA(lv_fechados) = 0.
    LOOP AT lt_tadir INTO DATA(ls_tadir).
      IF lv_tipo IS NOT INITIAL AND ls_tadir-object <> lv_tipo.
        CONTINUE.
      ENDIF.
      " Cada objeto com o pacote, o tipo e o nome dele (25/11/2026, item 4 da auditoria v2): o pacote que a
      " S_DEVELOP fecha para o usuario da IA (o ZAIG, pela decisao de 25/11) nao aparece na busca
      AUTHORITY-CHECK OBJECT 'S_DEVELOP'
        ID 'DEVCLASS' FIELD ls_tadir-devclass
        ID 'OBJTYPE'  FIELD ls_tadir-object
        ID 'OBJNAME'  FIELD ls_tadir-obj_name
        ID 'P_GROUP'  DUMMY
        ID 'ACTVT'    FIELD '03'.
      IF sy-subrc <> 0.
        lv_fechados = lv_fechados + 1.
        CONTINUE.
      ENDIF.
      " So devolve o objeto cuja categoria uma funcao do acesso libera para a busca (25/11: sem lista de alvos)
      IF zcl_aig_funcao=>libera_objeto( iv_perfil = is_perm-perfil_id iv_ferramenta = is_perm-ferramenta
                                        iv_objeto = ls_tadir-obj_name ) = abap_false.
        CONTINUE.
      ENDIF.
      APPEND VALUE #( tipo = ls_tadir-object nome = ls_tadir-obj_name pacote = ls_tadir-devclass ) TO lt_saida.
      IF lines( lt_saida ) >= lv_max.
        EXIT.
      ENDIF.
    ENDLOOP.
    rs_saida-linhas = lines( lt_saida ).
    rs_saida-texto = `{"consulta":"` && escape( val = lv_padrao format = cl_abap_format=>e_json_string )
      && `","objetos":` && /ui2/cl_json=>serialize( data = lt_saida pretty_name = /ui2/cl_json=>pretty_mode-low_case )
      && `,"semAutorizacao":` && |{ lv_fechados }| && `}`.
  ENDMETHOD.
ENDCLASS.

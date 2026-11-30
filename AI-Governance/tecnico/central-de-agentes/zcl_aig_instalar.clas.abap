CLASS zcl_aig_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Central de Agentes (AI Governance), 20/11/2026: a instalacao.
* Grava o catalogo inicial (so leitura), os tres perfis pre-definidos e a configuracao (tudo desligado),
* e cria o servico SICF /sap/bc/zaig/mcp. Pode rodar de novo: so grava o que falta e nunca
* sobrescreve o que o cliente adaptou.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CONSTANTS: c_pacote TYPE devclass VALUE 'ZAIG',
               c_ordem  TYPE trkorr VALUE 'S4HK914283'.
    CLASS-METHODS instalar
      RETURNING VALUE(rt_log) TYPE string_table.
  PRIVATE SECTION.
    CLASS-DATA gt_log TYPE string_table.
    CLASS-METHODS catalogo.
    CLASS-METHODS perfis.
    CLASS-METHODS configuracao.
    CLASS-METHODS servico.
    CLASS-METHODS ferramenta
      IMPORTING iv_nome TYPE clike iv_titulo TYPE clike iv_descricao TYPE clike
                iv_risco TYPE clike iv_implementacao TYPE clike.
    CLASS-METHODS perfil
      IMPORTING iv_id TYPE clike iv_nome TYPE clike iv_descricao TYPE clike
      RETURNING VALUE(rv_novo) TYPE abap_bool.
    CLASS-METHODS permissao
      IMPORTING iv_perfil TYPE clike iv_ferramenta TYPE clike iv_alvos TYPE clike
                iv_mascarados TYPE clike OPTIONAL iv_max_linhas TYPE i iv_chamadas_hora TYPE i.
    CLASS-METHODS no
      IMPORTING iv_pai TYPE icfparguid iv_nome TYPE icfname iv_texto TYPE clike iv_handler TYPE clike OPTIONAL
      RETURNING VALUE(rv_guid) TYPE icfnodguid.
ENDCLASS.

CLASS zcl_aig_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT instalar( ) INTO DATA(lv_linha).
      out->write( lv_linha ).
    ENDLOOP.
  ENDMETHOD.

  METHOD instalar.
    CLEAR gt_log.
    catalogo( ).
    perfis( ).
    configuracao( ).
    COMMIT WORK.
    servico( ).
    rt_log = gt_log.
  ENDMETHOD.

  METHOD catalogo.
    ferramenta( iv_nome = 'sap_ler_tabela' iv_titulo = 'Ler tabela' iv_risco = 'M' iv_implementacao = 'LER_TABELA'
      iv_descricao = 'Lê linhas de uma tabela do SAP, com filtro por campo. Só as tabelas que o perfil libera; campos mascarados não são devolvidos.' ).
    ferramenta( iv_nome = 'sap_descrever_tabela' iv_titulo = 'Descrever tabela' iv_risco = 'B' iv_implementacao = 'DESCREVER_TABELA'
      iv_descricao = 'Os campos de uma tabela no dicionário do SAP: nome, chave, tipo, tamanho e descrição.' ).
    ferramenta( iv_nome = 'sap_ler_fonte' iv_titulo = 'Ler código ABAP' iv_risco = 'M' iv_implementacao = 'LER_FONTE'
      iv_descricao = 'O código-fonte ativo de um programa, de uma classe ou de uma interface ABAP.' ).
    ferramenta( iv_nome = 'sap_buscar_objeto' iv_titulo = 'Buscar objeto' iv_risco = 'B' iv_implementacao = 'BUSCAR_OBJETO'
      iv_descricao = 'Acha objetos do repositório ABAP pelo nome, com * como curinga.' ).
  ENDMETHOD.

  METHOD ferramenta.
    DATA ls TYPE zaig_ferram.
    ls-ferramenta = iv_nome.
    SELECT SINGLE ferramenta FROM zaig_ferram WHERE ferramenta = @ls-ferramenta INTO @DATA(lv_existe).
    IF sy-subrc = 0.
      APPEND |ferramenta { iv_nome }: ja existe, mantida| TO gt_log.
      RETURN.
    ENDIF.
    ls-titulo        = iv_titulo.
    ls-descricao     = iv_descricao.
    ls-tipo          = 'L'.
    ls-risco         = iv_risco.
    ls-implementacao = iv_implementacao.
    ls-ativa         = 'X'.
    INSERT zaig_ferram FROM @ls.
    APPEND |ferramenta { iv_nome }: gravada| TO gt_log.
  ENDMETHOD.

  METHOD perfis.
    CONSTANTS lc_mascara TYPE string
      VALUE `STCD*, STCEG, TELF*, TELTX, TELX1, STRAS, PSTLZ, PFACH, ADRNR, NAME2, NAME3, NAME4, SMTP_ADDR, BANKN, BANKL, IBAN`.
    CONSTANTS lc_tabelas TYPE string VALUE `T001, T001W, T005T, T006A, MARA, MAKT, KNA1, LFA1`.

    IF perfil( iv_id = 'CONSULTA' iv_nome = 'Consulta'
               iv_descricao = 'Só leitura de uma lista curta de tabelas, com máscara nos campos de dado pessoal (documento, telefone, endereço, e-mail, banco).' ) = abap_true.
      permissao( iv_perfil = 'CONSULTA' iv_ferramenta = 'sap_ler_tabela' iv_alvos = lc_tabelas
                 iv_mascarados = lc_mascara iv_max_linhas = 100 iv_chamadas_hora = 60 ).
      permissao( iv_perfil = 'CONSULTA' iv_ferramenta = 'sap_descrever_tabela' iv_alvos = lc_tabelas
                 iv_mascarados = lc_mascara iv_max_linhas = 500 iv_chamadas_hora = 60 ).
    ENDIF.

    IF perfil( iv_id = 'DESENVOLVEDOR' iv_nome = 'Desenvolvedor em DEV'
               iv_descricao = 'Ler código ABAP do cliente (Z e Y), buscar objeto e ler o dicionário. Nenhuma leitura de dado e nenhuma escrita.' ) = abap_true.
      permissao( iv_perfil = 'DESENVOLVEDOR' iv_ferramenta = 'sap_ler_fonte' iv_alvos = 'Z*, Y*'
                 iv_max_linhas = 2000 iv_chamadas_hora = 120 ).
      permissao( iv_perfil = 'DESENVOLVEDOR' iv_ferramenta = 'sap_buscar_objeto' iv_alvos = 'Z*, Y*'
                 iv_max_linhas = 200 iv_chamadas_hora = 120 ).
      permissao( iv_perfil = 'DESENVOLVEDOR' iv_ferramenta = 'sap_descrever_tabela' iv_alvos = '*'
                 iv_max_linhas = 500 iv_chamadas_hora = 120 ).
    ENDIF.

    perfil( iv_id = 'BLOQUEADO' iv_nome = 'Bloqueado'
            iv_descricao = 'Não libera nada: o agente fica no cadastro, mas não entra.' ).
  ENDMETHOD.

  METHOD perfil.
    DATA ls TYPE zaig_perfil.
    ls-perfil_id = iv_id.
    SELECT SINGLE perfil_id FROM zaig_perfil WHERE perfil_id = @ls-perfil_id INTO @DATA(lv_existe).
    IF sy-subrc = 0.
      APPEND |perfil { iv_id }: ja existe, mantido como o cliente deixou| TO gt_log.
      RETURN.
    ENDIF.
    ls-nome        = iv_nome.
    ls-descricao   = iv_descricao.
    ls-predefinido = 'X'.
    ls-criado_por  = sy-uname.
    GET TIME STAMP FIELD ls-criado_em.
    ls-alterado_por      = sy-uname.
    ls-alterado_em       = ls-criado_em.
    ls-local_alterado_em = ls-criado_em.
    INSERT zaig_perfil FROM @ls.
    rv_novo = abap_true.
    APPEND |perfil { iv_id }: gravado| TO gt_log.
  ENDMETHOD.

  METHOD permissao.
    DATA ls TYPE zaig_permis.
    ls-perfil_id     = iv_perfil.
    ls-ferramenta    = iv_ferramenta.
    ls-alvos         = iv_alvos.
    ls-mascarados    = iv_mascarados.
    ls-max_linhas    = iv_max_linhas.
    ls-chamadas_hora = iv_chamadas_hora.
    GET TIME STAMP FIELD ls-local_alterado_em.
    INSERT zaig_permis FROM @ls.
    APPEND |  { iv_perfil } libera { iv_ferramenta }: { iv_alvos }| TO gt_log.
  ENDMETHOD.

  METHOD configuracao.
    DATA ls TYPE zaig_config.
    SELECT SINGLE id FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(lv_existe).
    IF sy-subrc = 0.
      APPEND |configuracao: ja existe, mantida| TO gt_log.
      RETURN.
    ENDIF.
    ls-id            = 'ATUAL'.
    ls-modo_bloqueio = 'D'.
    ls-simulacao     = 'X'.
    ls-guarda_dias   = 30.
    ls-alterado_por  = sy-uname.
    GET TIME STAMP FIELD ls-alterado_em.
    ls-local_alterado_em = ls-alterado_em.
    INSERT zaig_config FROM @ls.
    APPEND |configuracao: bloqueio desligado, simulacao ligada, guarda de 30 dias| TO gt_log.
  ENDMETHOD.

  METHOD servico.
    DATA lv_guid  TYPE icfnodguid.
    DATA lv_nome  TYPE icfname.
    DATA lv_pai   TYPE icfparguid.
    DATA lv_ativo TYPE char1.
    DATA lv_resto TYPE string.

    cl_icf_tree=>if_icf_tree~service_from_url(
      EXPORTING url = `/sap/bc/zaig/mcp` hostnumber = 0 authority_check = space
      IMPORTING icfnodguid = lv_guid icf_name = lv_nome
      EXCEPTIONS OTHERS = 1 ).
    IF sy-subrc <> 0.
      APPEND |SICF: nao achei /sap/bc (rc { sy-subrc })| TO gt_log.
      RETURN.
    ENDIF.
    lv_nome = to_upper( lv_nome ).
    IF lv_nome = 'BC'.
      lv_pai  = lv_guid.
      lv_guid = no( iv_pai = lv_pai iv_nome = 'ZAIG' iv_texto = 'AI Governance' ).
      IF lv_guid IS INITIAL.
        RETURN.
      ENDIF.
      lv_nome = 'ZAIG'.
    ENDIF.
    IF lv_nome = 'ZAIG'.
      lv_pai = lv_guid.
      no( iv_pai = lv_pai iv_nome = 'MCP' iv_texto = 'Central de Agentes: servidor MCP' iv_handler = 'ZCL_AIG_MCP_HTTP' ).
    ELSEIF lv_nome = 'MCP'.
      APPEND |SICF: /sap/bc/zaig/mcp ja existe| TO gt_log.
    ELSE.
      APPEND |SICF: no inesperado { lv_nome }| TO gt_log.
    ENDIF.
    cl_icf_tree=>if_icf_tree~check_service_active(
      EXPORTING url = `/sap/bc/zaig/mcp` hostnr = 0
      IMPORTING active = lv_ativo urlsuffix = lv_resto
      EXCEPTIONS OTHERS = 1 ).
    APPEND |SICF: /sap/bc/zaig/mcp ativo = "{ lv_ativo }" resto = "{ lv_resto }"| TO gt_log.
  ENDMETHOD.

  METHOD no.
    DATA ls_docu     TYPE icfdocu.
    DATA lt_handlers TYPE icfhndlist.
    DATA lv_ordem    TYPE trkorr.
    ls_docu-icf_docu = iv_texto.
    IF iv_handler IS NOT INITIAL.
      APPEND iv_handler TO lt_handlers.
    ENDIF.
    lv_ordem = c_ordem.
    cl_icf_tree=>if_icf_tree~insert_node(
      EXPORTING
        icf_name         = iv_nome
        icfparguid       = iv_pai
        icfdocu          = ls_docu
        doculang         = sy-langu
        icfhandlst       = lt_handlers
        icfactive        = 'X'
        package          = c_pacote
        application      = space
        i_dark_transport = abap_true
      IMPORTING
        icfnodguid       = rv_guid
      CHANGING
        transport        = lv_ordem
      EXCEPTIONS
        OTHERS           = 1 ).
    IF sy-subrc <> 0.
      APPEND |SICF: criar { iv_nome } falhou: rc { sy-subrc } { sy-msgid } { sy-msgno } { sy-msgv1 } { sy-msgv2 }| TO gt_log.
      CLEAR rv_guid.
      RETURN.
    ENDIF.
    APPEND |SICF: no { iv_nome } criado e ativo (ordem { lv_ordem })| TO gt_log.
  ENDMETHOD.
ENDCLASS.

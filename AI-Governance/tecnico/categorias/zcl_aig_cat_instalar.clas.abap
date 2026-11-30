CLASS zcl_aig_cat_instalar DEFINITION PUBLIC FINAL CREATE PUBLIC.
* Categorias de dado e funcoes de IA (AI Governance), 25/11/2026: instala o conteudo de fabrica e migra o que
* era lista de tabelas (F9). Pode rodar de novo:
*   as categorias, os criterios de fabrica e as funcoes de fabrica sao do produto e sao regravados; o criterio,
*   a funcao e a excecao criados pela empresa ficam;
*   o catalogo de regras (ZCL_AIG_RG_INSTALAR): P06, P08, P09 e P10 passam a olhar a funcao, sem o parametro TABELAS;
*   o acesso de cada IA: o perfil que ainda nao tem funcao ganha as funcoes que cobrem a lista antiga (cada tabela
*   da lista e classificada e vira a funcao que libera a categoria dela com a mesma ferramenta). A lista sai;
*   a regra da empresa montada com tabelas (a E01) passa a ser a funcao da categoria delas.
  PUBLIC SECTION.
    INTERFACES if_oo_adt_classrun.
    CLASS-METHODS instalar
      RETURNING VALUE(rt) TYPE string_table.
    "! As funcoes que cobrem a lista antiga de uma ferramenta (o caminho da migracao)
    CLASS-METHODS funcoes_da_lista
      IMPORTING iv_ferramenta TYPE clike
                iv_lista      TYPE clike
      EXPORTING et_funcoes    TYPE string_table
                et_explica    TYPE string_table.
ENDCLASS.

CLASS zcl_aig_cat_instalar IMPLEMENTATION.
  METHOD if_oo_adt_classrun~main.
    LOOP AT instalar( ) INTO DATA(lv).
      out->write( lv ).
    ENDLOOP.
  ENDMETHOD.

  METHOD funcoes_da_lista.
    DATA lt_itens TYPE string_table.
    CLEAR: et_funcoes, et_explica.
    DATA(lv_ferr) = to_lower( condense( CONV string( iv_ferramenta ) ) ).
    DATA(lt_fun) = zcl_aig_funcao=>todas( ).
    SPLIT replace( val = to_upper( CONV string( iv_lista ) ) sub = `;` with = `,` occ = 0 ) AT `,` INTO TABLE lt_itens.
    LOOP AT lt_itens INTO DATA(lv_item).
      lv_item = condense( lv_item ).
      CHECK lv_item IS NOT INITIAL.
      DATA(lv_achou) = ``.
      IF lv_item CA '*'.
        " Um padrao: o * vira a funcao de categoria * (Ver a estrutura); Z*, Y* em fonte e busca viram Ler codigo
        LOOP AT lt_fun INTO DATA(ls_f) WHERE tipo = zcl_aig_funcao=>c_categoria
                                         AND categorias = COND #( WHEN lv_item = `*` THEN '*' ELSE 'CODIGO' ).
          IF zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = lv_ferr
                                    iv_categoria = COND #( WHEN lv_item = `*` THEN `SEM` ELSE `CODIGO` ) ) = abap_true.
            lv_achou = ls_f-funcao_id.
            EXIT.
          ENDIF.
        ENDLOOP.
        APPEND |{ lv_item } ({ lv_ferr }): padrão de nome, vira { COND string( WHEN lv_achou IS INITIAL THEN `nenhuma função` ELSE zcl_aig_funcao=>titulo( lv_achou ) ) }| TO et_explica.
      ELSE.
        DATA(ls_cat) = zcl_aig_categoria=>classificar( lv_item ).
        " A funcao mais especifica que libera a categoria com a mesma ferramenta (a de categoria * so por ultimo)
        LOOP AT lt_fun INTO ls_f WHERE tipo = zcl_aig_funcao=>c_categoria AND categorias <> '*'.
          IF zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = lv_ferr iv_categoria = ls_cat-categoria ) = abap_true.
            lv_achou = ls_f-funcao_id.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_achou IS INITIAL.
          LOOP AT lt_fun INTO ls_f WHERE tipo = zcl_aig_funcao=>c_categoria AND categorias = '*'.
            IF zcl_aig_funcao=>cobre( is_funcao = ls_f iv_ferramenta = lv_ferr iv_categoria = ls_cat-categoria ) = abap_true.
              lv_achou = ls_f-funcao_id.
              EXIT.
            ENDIF.
          ENDLOOP.
        ENDIF.
        APPEND |{ ls_cat-frase } ({ lv_ferr }): vira { COND string( WHEN lv_achou IS INITIAL THEN `nenhuma função` ELSE zcl_aig_funcao=>titulo( lv_achou ) ) }| TO et_explica.
      ENDIF.
      IF lv_achou IS NOT INITIAL AND NOT line_exists( et_funcoes[ table_line = lv_achou ] ).
        APPEND lv_achou TO et_funcoes.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD instalar.
    DATA lv_agora TYPE timestampl.
    DATA lt_crit TYPE STANDARD TABLE OF zaig_cat_crit WITH EMPTY KEY.
    DATA lt_fun  TYPE STANDARD TABLE OF zaig_funcao WITH EMPTY KEY.
    GET TIME STAMP FIELD lv_agora.

    " 1. As categorias e os criterios de fabrica
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    MODIFY zaig_categ FROM TABLE @lt_cat.
    APPEND |Categorias: { lines( lt_cat ) }.| TO rt.
    lt_crit = zcl_aig_categoria=>fabrica_criterios( ).
    LOOP AT lt_crit ASSIGNING FIELD-SYMBOL(<c>).
      <c>-alterado_por = sy-uname.
      <c>-alterado_em  = lv_agora.
    ENDLOOP.
    DELETE FROM zaig_cat_crit WHERE fabrica = 'X'.
    MODIFY zaig_cat_crit FROM TABLE @lt_crit.
    SELECT COUNT(*) FROM zaig_cat_crit WHERE fabrica = ' ' INTO @DATA(lv_crit_emp).
    APPEND |Critérios de fábrica: { lines( lt_crit ) }; da empresa: { lv_crit_emp }.| TO rt.

    " 2. As funcoes de fabrica
    lt_fun = zcl_aig_funcao=>fabrica( ).
    LOOP AT lt_fun ASSIGNING FIELD-SYMBOL(<f>).
      <f>-criado_por = sy-uname.
      <f>-criado_em  = lv_agora.
    ENDLOOP.
    MODIFY zaig_funcao FROM TABLE @lt_fun.
    SELECT COUNT(*) FROM zaig_funcao WHERE fabrica = ' ' INTO @DATA(lv_fun_emp).
    APPEND |Funções de fábrica: { lines( lt_fun ) }; da empresa: { lv_fun_emp }.| TO rt.
    zcl_aig_categoria=>limpar_cache( ).
    COMMIT WORK AND WAIT.

    " 3. O catalogo de regras: P06, P08, P09 e P10 pela funcao
    APPEND LINES OF zcl_aig_rg_instalar=>instalar( ) TO rt.
    SELECT regra_id, funcao FROM zaig_regra WHERE funcao <> ' ' ORDER BY regra_id INTO TABLE @DATA(lt_rf).
    LOOP AT lt_rf INTO DATA(ls_rf).
      APPEND |  { ls_rf-regra_id } olha a função { zcl_aig_funcao=>titulo( ls_rf-funcao ) }.| TO rt.
    ENDLOOP.

    " 4. O acesso de cada IA: da lista de tabelas para as funcoes (so o perfil que ainda nao tem funcao)
    SELECT * FROM zaig_perfil ORDER BY perfil_id INTO TABLE @DATA(lt_perfil).
    LOOP AT lt_perfil INTO DATA(ls_p).
      SELECT COUNT(*) FROM zaig_perf_fun WHERE perfil_id = @ls_p-perfil_id INTO @DATA(lv_tem).
      IF lv_tem > 0.
        APPEND |Acesso { ls_p-perfil_id }: já tem funções ({ zcl_aig_funcao=>frase_acesso( ls_p-perfil_id ) }).| TO rt.
        CONTINUE.
      ENDIF.
      SELECT * FROM zaig_permis WHERE perfil_id = @ls_p-perfil_id INTO TABLE @DATA(lt_pm).
      DATA lt_ids TYPE string_table.
      CLEAR lt_ids.
      LOOP AT lt_pm INTO DATA(ls_pm).
        funcoes_da_lista( EXPORTING iv_ferramenta = ls_pm-ferramenta iv_lista = ls_pm-alvos
                          IMPORTING et_funcoes = DATA(lt_f) et_explica = DATA(lt_x) ).
        LOOP AT lt_f INTO DATA(lv_f).
          IF NOT line_exists( lt_ids[ table_line = lv_f ] ).
            APPEND lv_f TO lt_ids.
          ENDIF.
        ENDLOOP.
        LOOP AT lt_x INTO DATA(lv_x).
          APPEND |    { lv_x }| TO rt.
        ENDLOOP.
      ENDLOOP.
      zcl_aig_funcao=>gravar_acesso( iv_perfil = ls_p-perfil_id it_funcoes = lt_ids ).
      UPDATE zaig_permis SET alvos = ' ' WHERE perfil_id = @ls_p-perfil_id.
      APPEND |Acesso { ls_p-perfil_id }: { COND string( WHEN lt_ids IS INITIAL THEN `nenhuma função (não libera nada)`
                                                  ELSE zcl_aig_funcao=>frase_acesso( ls_p-perfil_id ) ) }.| TO rt.
    ENDLOOP.

    " O acerto da primeira migracao (25/11, 17h): o * da descricao de estrutura do DESENVOLVEDOR tinha virado
    " Ler dado de RH; o certo e Ver a estrutura das tabelas (qualquer categoria, sem ler dado)
    SELECT SINGLE @abap_true FROM zaig_perf_fun WHERE perfil_id = 'DESENVOLVEDOR' AND funcao_id = 'LER_RH' INTO @DATA(lv_errado).
    IF lv_errado = abap_true.
      DELETE FROM zaig_perf_fun WHERE perfil_id = 'DESENVOLVEDOR' AND funcao_id = 'LER_RH'.
      zcl_aig_funcao=>gravar_acesso( iv_perfil = 'DESENVOLVEDOR'
        it_funcoes = VALUE #( ( `LER_CODIGO` ) ( `DESCREVER` ) ) ).
      APPEND |Acerto: o acesso DESENVOLVEDOR fica com { zcl_aig_funcao=>frase_acesso( 'DESENVOLVEDOR' ) } (o * da estrutura não é Ler dado de RH).| TO rt.
    ENDIF.

    " 5. A regra da empresa montada com tabelas: a funcao da categoria delas
    SELECT * FROM zaig_rg_emp WHERE cond_alvo <> ' ' INTO TABLE @DATA(lt_emp).
    LOOP AT lt_emp INTO DATA(ls_e).
      funcoes_da_lista( EXPORTING iv_ferramenta = COND #( WHEN ls_e-cond_ferram IS INITIAL OR ls_e-cond_ferram CA '*'
                                                          THEN `sap_ler_tabela` ELSE to_lower( ls_e-cond_ferram ) )
                                  iv_lista = ls_e-cond_alvo
                        IMPORTING et_funcoes = DATA(lt_fe) ).
      ls_e-funcao1 = VALUE #( lt_fe[ 1 ] OPTIONAL ).
      ls_e-funcao2 = ''.
      CLEAR: ls_e-cond_alvo, ls_e-cond_ferram.
      IF ls_e-regra_id = 'E01'.
        ls_e-titulo = 'Comercial fora do expediente'.
        ls_e-porque = 'Pedido, cotação e preço são o segredo do negócio; fora do expediente ninguém está olhando.'.
      ENDIF.
      MODIFY zaig_rg_emp FROM @ls_e.
      APPEND |Regra { ls_e-regra_id } ({ ls_e-titulo }): agora pela função { zcl_aig_funcao=>titulo( ls_e-funcao1 ) }, sem tabela.| TO rt.
      DATA ls_log TYPE zaig_rg_log.
      TRY.
          ls_log = VALUE #( id = cl_system_uuid=>create_uuid_x16_static( ) carimbo = lv_agora usuario = sy-uname
                            regra_id = ls_e-regra_id acao = 'MIGROU'
                            texto = |A lista de tabelas virou a função { zcl_aig_funcao=>titulo( ls_e-funcao1 ) }| ).
          INSERT zaig_rg_log FROM @ls_log.
        CATCH cx_uuid_error.
      ENDTRY.
    ENDLOOP.
    zcl_aig_categoria=>limpar_cache( ).
    COMMIT WORK AND WAIT.
    APPEND `Pronto: nenhuma regra e nenhum acesso olham lista de tabelas.` TO rt.
  ENDMETHOD.
ENDCLASS.

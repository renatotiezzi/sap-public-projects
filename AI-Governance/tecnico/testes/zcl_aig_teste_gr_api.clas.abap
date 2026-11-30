"! @testing ZCL_AIG_GR_API
CLASS zcl_aig_teste_gr_api DEFINITION PUBLIC FINAL CREATE PUBLIC FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
* Os testes do que a API de Guardrails (ZCL_AIG_GR_API) faz, 25/11/2026: o resumo, montar (sem gravar), simular
* (passa ou barra), salvar (grava o perfil, as permissoes e as funcoes), apagar (so o acesso sem IA ligada) e a
* configuracao. Cada metodo com um caso que funciona e um que e recusado.
* Todas as tabelas que a API le ou grava sao dubles (ABAP SQL test double): nada e lido nem gravado no banco real.
* O sistema atual vem do duble da TVARVC (ZAIG_SISTEMA = DEV); a categoria de cada alvo vem do duble da
* ZAIG_CAT_CACHE (calculada agora), para o teste nao depender do dicionario.
* A autorizacao (AUDD ve, AUDA muda) tem o teste dela: ZCL_AIG_TESTE_AUTORIZ.
* Classe de teste global (e nao o include de testes): o include novo nao sobe pelo Speed Up.
  PRIVATE SECTION.
    CLASS-DATA go_env TYPE REF TO if_osql_test_environment.
    CLASS-METHODS class_setup.
    CLASS-METHODS class_teardown.
    METHODS setup.
    METHODS simular
      IMPORTING iv_politica TYPE string
                iv_ferr     TYPE string DEFAULT `sap_ler_tabela`
                iv_alvo     TYPE string DEFAULT `T001`
                iv_campos   TYPE string OPTIONAL
      RETURNING VALUE(rs)   TYPE zcl_aig_gr_api=>ty_sim_out.
    METHODS retorno
      IMPORTING iv_json   TYPE string
      RETURNING VALUE(rs) TYPE zcl_aig_gr_api=>ty_retorno.
    METHODS perfis RETURNING VALUE(rv) TYPE i.
    METHODS resumo_numeros_e_politicas FOR TESTING.
    METHODS resumo_suspensa_e_licenca  FOR TESTING.
    METHODS montar_sem_gravar          FOR TESTING.
    METHODS montar_sem_ferramenta      FOR TESTING.
    METHODS simular_passa              FOR TESTING.
    METHODS simular_barra              FOR TESTING.
    METHODS salvar_grava               FOR TESTING.
    METHODS salvar_recusa              FOR TESTING.
    METHODS apagar_acesso_sem_ia       FOR TESTING.
    METHODS apagar_recusa              FOR TESTING.
    METHODS config_grava               FOR TESTING.
    METHODS config_recusa              FOR TESTING.
ENDCLASS.

CLASS zcl_aig_teste_gr_api IMPLEMENTATION.
  METHOD class_setup.
    go_env = cl_osql_test_environment=>create( i_dependency_list = VALUE #(
      ( 'ZAIG_PERFIL' ) ( 'ZAIG_PERMIS' ) ( 'ZAIG_PERFIL_D' ) ( 'ZAIG_PERF_FUN' ) ( 'ZAIG_AGENTE' ) ( 'ZAIG_CHAMADA' )
      ( 'ZAIG_FORA' ) ( 'ZAIG_FERRAM' ) ( 'ZAIG_CONFIG' ) ( 'USR02' ) ( 'TVARVC' )
      ( 'ZAIG_AG_CAD' ) ( 'ZAIG_AG_CHAVE' ) ( 'ZAIG_AG_EXEC' ) ( 'ZAIG_AG_RELAT' ) ( 'ZAIG_AG_FILA' )
      ( 'ZAIG_FUNCAO' ) ( 'ZAIG_CATEG' ) ( 'ZAIG_CAT_CACHE' ) ( 'ZAIG_CAT_EXC' ) ( 'ZAIG_CAT_CRIT' ) ( 'ZAIG_CAT_CRIT_C' )
      ( 'ZAIG_REGRA' ) ( 'ZAIG_RG_EST' ) ( 'ZAIG_RG_EMP' ) ( 'ZAIG_RG_PAR' ) ( 'ZAIG_RG_DEPARA' ) ) ).
  ENDMETHOD.

  METHOD class_teardown.
    go_env->destroy( ).
  ENDMETHOD.

  METHOD setup.
    DATA lt_perfil TYPE STANDARD TABLE OF zaig_perfil WITH EMPTY KEY.
    DATA lt_permis TYPE STANDARD TABLE OF zaig_permis WITH EMPTY KEY.
    DATA lt_pf     TYPE STANDARD TABLE OF zaig_perf_fun WITH EMPTY KEY.
    DATA lt_ag     TYPE STANDARD TABLE OF zaig_agente WITH EMPTY KEY.
    DATA lt_ferr   TYPE STANDARD TABLE OF zaig_ferram WITH EMPTY KEY.
    DATA lt_cache  TYPE STANDARD TABLE OF zaig_cat_cache WITH EMPTY KEY.
    DATA lt_cfg    TYPE STANDARD TABLE OF zaig_config WITH EMPTY KEY.
    DATA lt_ch     TYPE STANDARD TABLE OF zaig_chamada WITH EMPTY KEY.
    DATA lt_us     TYPE STANDARD TABLE OF usr02 WITH EMPTY KEY.
    DATA lt_tv     TYPE STANDARD TABLE OF tvarvc WITH EMPTY KEY.
    DATA lv_agora  TYPE timestampl.
    go_env->clear_doubles( ).
    zcl_aig_catalogo=>limpar( ).
    GET TIME STAMP FIELD lv_agora.
    lt_perfil = VALUE #( ( perfil_id = 'P-UNIT' nome = 'Acesso do teste' )
                         ( perfil_id = 'P-PROD' nome = 'Acesso do produto' predefinido = 'X' )
                         ( perfil_id = 'P-LIVRE' nome = 'Acesso sem IA' ) ).
    lt_permis = VALUE #( ( perfil_id = 'P-UNIT' ferramenta = 'sap_ler_tabela' max_linhas = 10 chamadas_hora = 50 )
                         ( perfil_id = 'P-LIVRE' ferramenta = 'sap_ler_tabela' max_linhas = 5 chamadas_hora = 10 ) ).
    lt_pf = VALUE #( ( perfil_id = 'P-UNIT' funcao_id = 'LER_CONFIG' ) ( perfil_id = 'P-LIVRE' funcao_id = 'LER_CADASTRO' ) ).
    lt_ag = VALUE #( ( agente_id = 'AG-UNIT' nome = 'Agente do teste' usuario = sy-uname perfil_id = 'P-UNIT' estado = 'A'
                       valido_ate = sy-datum + 30 dono = 'Time do teste' )
                     ( agente_id = 'AG-SUSP' nome = 'IA suspensa' usuario = 'NAOEXISTE1' perfil_id = 'P-UNIT' estado = 'S' ) ).
    lt_ferr = VALUE #( ativa = 'X' tipo = 'L'
      ( ferramenta = 'sap_ler_tabela' titulo = 'Ler tabela' implementacao = 'LER_TABELA' )
      ( ferramenta = 'sap_descrever_tabela' titulo = 'Descrever tabela' implementacao = 'DESCREVER' )
      ( ferramenta = 'sap_ler_fonte' titulo = 'Ler fonte' implementacao = 'LER_FONTE' )
      ( ferramenta = 'sap_buscar_objeto' titulo = 'Buscar objeto' implementacao = 'BUSCAR' ) ).
    lt_cache = VALUE #( criterio = 'EXCECAO' texto = 'teste' calculado_em = lv_agora
      ( objeto = 'T001' categoria = 'CODIGO' ) ( objeto = 'PA0008' categoria = 'RH' ) ( objeto = 'MARA' categoria = 'CADASTRO' ) ).
    lt_cfg = VALUE #( ( id = 'ATUAL' modo_bloqueio = 'D' guarda_dias = 30 ) ).
    " Hoje o AG-UNIT: uma chamada que passou, uma barrada pela categoria e uma barrada pela licenca;
    " o aperto de mao do MCP que passou nao conta
    lt_ch = VALUE #( dia = sy-datum agente_id = 'AG-UNIT' usuario = sy-uname
      ( id = '00000000000000000000000000000001' carimbo = lv_agora hora = '090000' metodo = 'tools/call'
        ferramenta = 'sap_ler_tabela' alvo = 'T001' resultado = 'P' )
      ( id = '00000000000000000000000000000002' carimbo = lv_agora hora = '091000' metodo = 'tools/call'
        ferramenta = 'sap_ler_tabela' alvo = 'PA0008' resultado = 'B' motivo = 'CATEGORIA_FORA_DO_ACESSO' )
      ( id = '00000000000000000000000000000003' carimbo = lv_agora hora = '092000' metodo = 'tools/call'
        ferramenta = 'sap_ler_tabela' alvo = 'T001' resultado = 'B' motivo = 'SEM_LICENCA' )
      ( id = '00000000000000000000000000000004' carimbo = lv_agora hora = '093000' metodo = 'initialize'
        resultado = 'P' ) ).
    lt_us = VALUE #( ( mandt = sy-mandt bname = sy-uname ustyp = 'B' ) ).
    lt_tv = VALUE #( ( mandt = sy-mandt name = 'ZAIG_SISTEMA' type = 'P' numb = '0000' low = 'DEV' ) ).
    go_env->insert_test_data( lt_perfil ).
    go_env->insert_test_data( lt_permis ).
    go_env->insert_test_data( lt_pf ).
    go_env->insert_test_data( lt_ag ).
    go_env->insert_test_data( lt_ferr ).
    go_env->insert_test_data( lt_cache ).
    go_env->insert_test_data( lt_cfg ).
    go_env->insert_test_data( lt_ch ).
    go_env->insert_test_data( lt_us ).
    go_env->insert_test_data( lt_tv ).
    DATA(lt_fun) = zcl_aig_funcao=>fabrica( ).
    go_env->insert_test_data( lt_fun ).
    DATA(lt_cat) = zcl_aig_categoria=>fabrica_categorias( ).
    go_env->insert_test_data( lt_cat ).
  ENDMETHOD.

  METHOD simular.
    /ui2/cl_json=>deserialize(
      EXPORTING json = zcl_aig_gr_api=>simular( `{"politica":` && iv_politica && `,"ferramenta":"` && iv_ferr &&
                                                `","alvo":"` && iv_alvo && `","campos":"` && iv_campos && `"}` )
                pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      CHANGING data = rs ).
  ENDMETHOD.

  METHOD retorno.
    /ui2/cl_json=>deserialize( EXPORTING json = iv_json pretty_name = /ui2/cl_json=>pretty_mode-camel_case CHANGING data = rs ).
  ENDMETHOD.

  METHOD perfis.
    SELECT COUNT(*) FROM zaig_perfil INTO @rv.
  ENDMETHOD.

  METHOD resumo_numeros_e_politicas.
    DATA ls TYPE zcl_aig_gr_api=>ty_resumo.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_gr_api=>resumo( ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ls ).
    cl_abap_unit_assert=>assert_equals( act = ls-sistema exp = `DEV` msg = `o sistema vem da TVARVC` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-politicas exp = 3 msg = `os 3 acessos` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-ias_cadastradas exp = 2 msg = `as 2 IAs` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-chamadas7 exp = 3 msg = `3 chamadas (o initialize que passou nao conta)` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-chamadas_cad7 exp = 3 msg = `todas de IA cadastrada` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-barradas7 exp = 2 msg = `2 barradas` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-barradas_lic7 exp = 1 msg = `1 pela licenca` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-agentes_fora_hoje exp = 1 msg = `o AG-UNIT ficou fora hoje` ).
    cl_abap_unit_assert=>assert_equals( act = ls-config-modo_bloqueio exp = `D` msg = `a configuracao` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-ferramentas ) exp = 4 msg = `as 4 ferramentas` ).
    " O acesso com as funcoes, as frases, os blocos com o porque e as IAs dele
    DATA(ls_p) = ls-politicas[ id = `P-UNIT` ].
    cl_abap_unit_assert=>assert_equals( act = lines( ls_p-agentes ) exp = 2 msg = `as 2 IAs do acesso` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-chamadas7 exp = 3 msg = `as chamadas do acesso` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-barradas7 exp = 2 msg = `as barradas do acesso` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-pct_dentro exp = 33 msg = `1 de 3 dentro` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls_p-violacoes ) exp = 2 msg = `as 2 violacoes` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls_p-funcoes[ table_line = `LER_CONFIG` ] ) ) msg = `a funcao do acesso` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_p-blocos[ titulo = `O que pode` ]-frase exp = `Pode: Ler configura*`
                                         msg = `o que pode, pela funcao` ).
    cl_abap_unit_assert=>assert_not_initial( act = ls_p-frases msg = `as frases da politica` ).
    cl_abap_unit_assert=>assert_true( act = ls-politicas[ id = `P-PROD` ]-predefinido msg = `o do produto marcado` ).
    " A IA de hoje: o uso de 7 dias e a situacao
    DATA(ls_a) = ls-agentes[ agente_id = `AG-UNIT` ].
    cl_abap_unit_assert=>assert_equals( act = ls_a-chamadas7 exp = 3 msg = `chamadas da IA` ).
    cl_abap_unit_assert=>assert_equals( act = ls_a-fora7 exp = 1 msg = `fora da politica (sem contar a licenca)` ).
    cl_abap_unit_assert=>assert_equals( act = ls_a-situacao exp = `Fora` msg = `a situacao` ).
    cl_abap_unit_assert=>assert_equals( act = ls_a-dias_validade exp = 30 msg = `a validade` ).
    cl_abap_unit_assert=>assert_initial( act = ls_a-usuario_aviso msg = `usuario tecnico so dela: sem aviso` ).
  ENDMETHOD.

  METHOD resumo_suspensa_e_licenca.
    DATA ls TYPE zcl_aig_gr_api=>ty_resumo.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_gr_api=>resumo( ) pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ls ).
    " A suspensa nao conta como coberta, e o usuario que nao existe vira aviso
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-agentes_cobertos exp = 1 msg = `so a ativa e coberta` ).
    DATA(ls_s) = ls-agentes[ agente_id = `AG-SUSP` ].
    cl_abap_unit_assert=>assert_equals( act = ls_s-estado_txt exp = `Suspenso` msg = `a suspensa` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls_s-usuario_aviso exp = `*NAOEXISTE1*` msg = `o aviso do usuario` ).
    cl_abap_unit_assert=>assert_equals( act = ls-numeros-ias_com_aviso exp = 1 msg = `1 IA com aviso` ).
    " A barrada pela licenca e falha do produto: nao poe a IA fora nem entra na lista de quem ficou fora
    cl_abap_unit_assert=>assert_equals( act = lines( ls-fora ) exp = 1 msg = `um sujeito fora` ).
    cl_abap_unit_assert=>assert_equals( act = ls-fora[ 1 ]-violacoes exp = 1 msg = `so a da categoria` ).
    cl_abap_unit_assert=>assert_equals( act = ls-fora[ 1 ]-politica exp = `P-UNIT` msg = `o acesso dela` ).
  ENDMETHOD.

  METHOD montar_sem_gravar.
    DATA ls TYPE zcl_aig_gr_api=>ty_pol.
    /ui2/cl_json=>deserialize(
      EXPORTING json = zcl_aig_gr_api=>montar( `{"id":"P-RASC","nome":"Rascunho","cpfCnpj":"M","sistemas":"DEV","limiteDia":200,` &&
                                               `"funcoes":["LER_RH"],"permissoes":[{"ferramenta":"sap_ler_tabela","maxLinhas":50,` &&
                                               `"mascarados":"PERNR"}]}` )
                pretty_name = /ui2/cl_json=>pretty_mode-camel_case
      CHANGING data = ls ).
    cl_abap_unit_assert=>assert_equals( act = ls-permissoes[ 1 ]-titulo exp = `Ler tabela` msg = `o titulo da ferramenta` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-blocos[ titulo = `O que pode` ]-frase exp = `Pode: Ler dado de RH.` msg = `a funcao` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-protege[ texto = `CPF/CNPJ escondido` ] ) ) msg = `o CPF escondido` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-protege[ texto = `200/dia` ] ) ) msg = `o teto por dia` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-protege[ texto = `Só DEV` ] ) ) msg = `so no DEV` ).
    cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls-blocos[ detalhe = `PERNR` ] ) ) msg = `os campos escondidos` ).
    cl_abap_unit_assert=>assert_equals( act = lines( ls-libera ) exp = 1 msg = `libera a ferramenta` ).
    " Montar nao grava
    cl_abap_unit_assert=>assert_equals( act = perfis( ) exp = 3 msg = `nenhum acesso novo` ).
    SELECT COUNT(*) FROM zaig_permis INTO @DATA(lv_pm).
    SELECT COUNT(*) FROM zaig_perf_fun INTO @DATA(lv_pf).
    cl_abap_unit_assert=>assert_equals( act = lv_pm exp = 2 msg = `as permissoes como estavam` ).
    cl_abap_unit_assert=>assert_equals( act = lv_pf exp = 2 msg = `as funcoes como estavam` ).
  ENDMETHOD.

  METHOD montar_sem_ferramenta.
    DATA ls TYPE zcl_aig_gr_api=>ty_pol.
    /ui2/cl_json=>deserialize( EXPORTING json = zcl_aig_gr_api=>montar( `{"id":"P-NADA","nome":"Nada"}` )
                               pretty_name = /ui2/cl_json=>pretty_mode-camel_case CHANGING data = ls ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-frases[ 1 ] exp = `*libera nada*` msg = `o acesso vazio nao entra` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-blocos[ titulo = `O que pode` ]-frase exp = `Nenhuma fun*` msg = `sem funcao` ).
    cl_abap_unit_assert=>assert_initial( act = ls-libera msg = `nao libera ferramenta` ).
  ENDMETHOD.

  METHOD simular_passa.
    DATA(ls) = simular( `{"nome":"Rascunho","funcoes":["LER_CONFIG"],"cpfCnpj":"M",` &&
                        `"permissoes":[{"ferramenta":"sap_ler_tabela","maxLinhas":20,"mascarados":"BUTXT"}]}` ).
    cl_abap_unit_assert=>assert_true( act = ls-passaria msg = |T001 pela Ler configuracao: { ls-texto }| ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-texto exp = `Passaria*20 linhas*BUTXT*CPF*` msg = ls-texto ).
    cl_abap_unit_assert=>assert_equals( act = ls-icone exp = `sap-icon://sys-enter-2` msg = `o icone de passou` ).
    " O campo que nao e escondido passa
    ls = simular( iv_politica = `{"funcoes":["LER_CONFIG"],"permissoes":[{"ferramenta":"sap_ler_tabela","mascarados":"BUTXT"}]}`
                  iv_campos = `BUKRS,LAND1` ).
    cl_abap_unit_assert=>assert_true( act = ls-passaria msg = ls-texto ).
    SELECT COUNT(*) FROM zaig_chamada INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 4 msg = `o simulador nao registra chamada` ).
  ENDMETHOD.

  METHOD simular_barra.
    DATA(lv_pol) = `{"nome":"Rascunho","funcoes":["LER_CONFIG"],"permissoes":[{"ferramenta":"sap_ler_tabela","mascarados":"BUTXT"}]}`.
    DATA(ls) = simular( iv_politica = lv_pol iv_alvo = `PA0008` ).
    cl_abap_unit_assert=>assert_false( act = ls-passaria msg = `RH sem funcao de RH` ).
    cl_abap_unit_assert=>assert_equals( act = ls-motivo exp = `CATEGORIA_FORA_DO_ACESSO` msg = ls-texto ).
    cl_abap_unit_assert=>assert_not_initial( act = ls-porque msg = `o porque da regra` ).
    ls = simular( iv_politica = lv_pol iv_ferr = `sap_ler_fonte` ).
    cl_abap_unit_assert=>assert_equals( act = ls-motivo exp = `FERRAMENTA_FORA_DO_PERFIL` msg = ls-texto ).
    ls = simular( iv_politica = lv_pol iv_campos = `BUKRS,butxt` ).
    cl_abap_unit_assert=>assert_equals( act = ls-motivo exp = `CAMPO_MASCARADO` msg = ls-texto ).
    ls = simular( `{"sistemas":"PRD","funcoes":["LER_CONFIG"],"permissoes":[{"ferramenta":"sap_ler_tabela"}]}` ).
    cl_abap_unit_assert=>assert_equals( act = ls-motivo exp = `SISTEMA_NAO_PERMITIDO` msg = ls-texto ).
    ls = simular( `{"nome":"Vazio"}` ).
    cl_abap_unit_assert=>assert_equals( act = ls-motivo exp = `PERFIL_BLOQUEADO` msg = ls-texto ).
    SELECT COUNT(*) FROM zaig_chamada INTO @DATA(lv_n).
    cl_abap_unit_assert=>assert_equals( act = lv_n exp = 4 msg = `o simulador nao registra chamada` ).
  ENDMETHOD.


  METHOD salvar_grava.
    DATA(ls) = retorno( zcl_aig_gr_api=>salvar(
      `{"politica":{"id":"p-novo","nome":"Acesso novo","cpfCnpj":"M","sistemas":"dev,qas","horaDe":"08:00","horaAte":"18:00",` &&
      `"funcoes":["LER_CADASTRO","ler_codigo"],"permissoes":[{"ferramenta":"sap_ler_tabela","maxLinhas":20,"mascarados":"stcd1"}]},` &&
      `"agentes":["ag-unit"]}` ) ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = ls-mensagem ).
    cl_abap_unit_assert=>assert_equals( act = ls-id exp = `P-NOVO` msg = `o codigo em maiusculas` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*1 IA(s) ligada(s)*` msg = ls-mensagem ).
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = 'P-NOVO' INTO @DATA(ls_p).
    cl_abap_unit_assert=>assert_subrc( exp = 0 msg = `o perfil gravado` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-sistemas exp = 'DEV,QAS' msg = `os sistemas` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-cpf_cnpj exp = 'M' msg = `o CPF` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-hora_de exp = '080000' msg = `o horario` ).
    cl_abap_unit_assert=>assert_equals( act = ls_p-criado_por exp = sy-uname msg = `quem criou` ).
    " As permissoes saem das funcoes: o teto do assistente ou o padrao de cada ferramenta
    SELECT ferramenta, max_linhas, chamadas_hora, mascarados FROM zaig_permis WHERE perfil_id = 'P-NOVO'
      ORDER BY ferramenta INTO TABLE @DATA(lt_pm).
    cl_abap_unit_assert=>assert_equals( act = lines( lt_pm ) exp = 4 msg = `as 4 ferramentas das 2 funcoes` ).
    cl_abap_unit_assert=>assert_equals( act = lt_pm[ ferramenta = 'sap_ler_tabela' ]-max_linhas exp = 20 msg = `o teto pedido` ).
    cl_abap_unit_assert=>assert_equals( act = lt_pm[ ferramenta = 'sap_ler_tabela' ]-mascarados exp = 'STCD1' msg = `o campo escondido` ).
    cl_abap_unit_assert=>assert_equals( act = lt_pm[ ferramenta = 'sap_descrever_tabela' ]-max_linhas exp = 500 msg = `o padrao de descrever` ).
    cl_abap_unit_assert=>assert_equals( act = lt_pm[ ferramenta = 'sap_ler_fonte' ]-max_linhas exp = 2000 msg = `o padrao de ler fonte` ).
    cl_abap_unit_assert=>assert_equals( act = lt_pm[ ferramenta = 'sap_buscar_objeto' ]-chamadas_hora exp = 60 msg = `o padrao por hora` ).
    SELECT COUNT(*) FROM zaig_perf_fun WHERE perfil_id = 'P-NOVO' INTO @DATA(lv_pf).
    cl_abap_unit_assert=>assert_equals( act = lv_pf exp = 2 msg = `as 2 funcoes do acesso` ).
    SELECT SINGLE perfil_id FROM zaig_agente WHERE agente_id = 'AG-UNIT' INTO @DATA(lv_perf).
    cl_abap_unit_assert=>assert_equals( act = lv_perf exp = 'P-NOVO' msg = `a IA passou para o acesso novo` ).
  ENDMETHOD.

  METHOD salvar_recusa.
    DATA(lv_fun) = `"funcoes":["LER_CADASTRO"]`.
    DATA(ls) = retorno( zcl_aig_gr_api=>salvar( `{"politica":{"id":"x","nome":"Curto",` && lv_fun && `},"agentes":["AG-UNIT"]}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `o codigo curto` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*2 a 20*` msg = ls-mensagem ).
    ls = retorno( zcl_aig_gr_api=>salvar( `{"politica":{"id":"P-NOVO",` && lv_fun && `}}` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*nome*` msg = ls-mensagem ).
    ls = retorno( zcl_aig_gr_api=>salvar( `{"politica":{"id":"P-NOVO","nome":"X","cpfCnpj":"Z",` && lv_fun && `}}` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `CPF/CNPJ*` msg = ls-mensagem ).
    " O rascunho aberto na Central (RAP) segura a gravacao
    DATA lt_d TYPE STANDARD TABLE OF zaig_perfil_d WITH EMPTY KEY.
    lt_d = VALUE #( ( mandt = sy-mandt perfilid = 'P-UNIT' nome = 'Rascunho' ) ).
    go_env->insert_test_data( lt_d ).
    ls = retorno( zcl_aig_gr_api=>salvar( `{"politica":{"id":"P-UNIT","nome":"Mudado",` && lv_fun && `}}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `o rascunho aberto` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*rascunho*` msg = ls-mensagem ).
    cl_abap_unit_assert=>assert_equals( act = perfis( ) exp = 3 msg = `nenhum acesso novo` ).
    SELECT SINGLE nome FROM zaig_perfil WHERE perfil_id = 'P-UNIT' INTO @DATA(lv_nome).
    cl_abap_unit_assert=>assert_equals( act = lv_nome exp = 'Acesso do teste' msg = `o P-UNIT como estava` ).
    SELECT SINGLE perfil_id FROM zaig_agente WHERE agente_id = 'AG-UNIT' INTO @DATA(lv_perf).
    cl_abap_unit_assert=>assert_equals( act = lv_perf exp = 'P-UNIT' msg = `a IA no acesso dela` ).
  ENDMETHOD.

  METHOD apagar_acesso_sem_ia.
    DATA(ls) = retorno( zcl_aig_gr_api=>apagar( `{"id":"p-livre"}` ) ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = ls-mensagem ).
    SELECT COUNT(*) FROM zaig_perfil WHERE perfil_id = 'P-LIVRE' INTO @DATA(lv_p).
    SELECT COUNT(*) FROM zaig_permis WHERE perfil_id = 'P-LIVRE' INTO @DATA(lv_pm).
    SELECT COUNT(*) FROM zaig_perf_fun WHERE perfil_id = 'P-LIVRE' INTO @DATA(lv_pf).
    cl_abap_unit_assert=>assert_equals( act = lv_p exp = 0 msg = `o perfil saiu` ).
    cl_abap_unit_assert=>assert_equals( act = lv_pm exp = 0 msg = `as permissoes sairam` ).
    cl_abap_unit_assert=>assert_equals( act = lv_pf exp = 0 msg = `as funcoes sairam` ).
    cl_abap_unit_assert=>assert_equals( act = perfis( ) exp = 2 msg = `os outros ficam` ).
  ENDMETHOD.

  METHOD apagar_recusa.
    DATA(ls) = retorno( zcl_aig_gr_api=>apagar( `{"id":"P-UNIT"}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `com IA ligada` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `2 IA(s)*` msg = ls-mensagem ).
    ls = retorno( zcl_aig_gr_api=>apagar( `{"id":"P-PROD"}` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*do produto*` msg = ls-mensagem ).
    ls = retorno( zcl_aig_gr_api=>apagar( `{"id":"P-NADA"}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `o que nao existe` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*P-NADA*` msg = ls-mensagem ).
    DATA lt_d TYPE STANDARD TABLE OF zaig_perfil_d WITH EMPTY KEY.
    lt_d = VALUE #( ( mandt = sy-mandt perfilid = 'P-LIVRE' nome = 'Rascunho' ) ).
    go_env->insert_test_data( lt_d ).
    ls = retorno( zcl_aig_gr_api=>apagar( `{"id":"P-LIVRE"}` ) ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*rascunho*` msg = ls-mensagem ).
    cl_abap_unit_assert=>assert_equals( act = perfis( ) exp = 3 msg = `nenhum apagado` ).
    SELECT COUNT(*) FROM zaig_permis INTO @DATA(lv_pm).
    cl_abap_unit_assert=>assert_equals( act = lv_pm exp = 2 msg = `as permissoes ficam` ).
  ENDMETHOD.

  METHOD config_grava.
    DATA(ls) = retorno( zcl_aig_gr_api=>config( `{"modoBloqueio":"B","simulacao":true}` ) ).
    cl_abap_unit_assert=>assert_true( act = ls-ok msg = ls-mensagem ).
    SELECT SINGLE * FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(ls_c).
    cl_abap_unit_assert=>assert_equals( act = ls_c-modo_bloqueio exp = 'B' msg = `o modo` ).
    cl_abap_unit_assert=>assert_equals( act = ls_c-simulacao exp = 'X' msg = `a simulacao` ).
    cl_abap_unit_assert=>assert_equals( act = ls_c-alterado_por exp = sy-uname msg = `quem mudou` ).
    cl_abap_unit_assert=>assert_equals( act = ls_c-guarda_dias exp = 30 msg = `o resto fica` ).
  ENDMETHOD.

  METHOD config_recusa.
    DATA(ls) = retorno( zcl_aig_gr_api=>config( `{"modoBloqueio":"X"}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `modo invalido` ).
    ls = retorno( zcl_aig_gr_api=>config( `{"modoBloqueio":"DA"}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `dois modos` ).
    ls = retorno( zcl_aig_gr_api=>config( `{"simulacao":true}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `sem modo` ).
    SELECT SINGLE modo_bloqueio, simulacao FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(ls_c).
    cl_abap_unit_assert=>assert_equals( act = ls_c-modo_bloqueio exp = 'D' msg = `o modo como estava` ).
    cl_abap_unit_assert=>assert_initial( act = ls_c-simulacao msg = `a simulacao como estava` ).
    " Sem a configuracao instalada: nao cria, diz que falta a instalacao
    DELETE FROM zaig_config WHERE id = 'ATUAL'.
    ls = retorno( zcl_aig_gr_api=>config( `{"modoBloqueio":"B"}` ) ).
    cl_abap_unit_assert=>assert_false( act = ls-ok msg = `sem a linha ATUAL` ).
    cl_abap_unit_assert=>assert_char_cp( act = ls-mensagem exp = `*instala*` msg = ls-mensagem ).
  ENDMETHOD.
ENDCLASS.

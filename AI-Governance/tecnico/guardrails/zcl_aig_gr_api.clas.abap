CLASS zcl_aig_gr_api DEFINITION PUBLIC FINAL CREATE PUBLIC.
* AI Governance, 25/11/2026 (Guardrails 3.0): o que o app Guardrails le e grava, em JSON.
* A politica e o perfil da porta (ZAIG_PERFIL + ZAIG_PERMIS); as frases vem da ZCL_AIG_POLITICA; o porque de
* cada regra vem da ZCL_AIG_GR_PORQUE; o simulador de um agente e o da porta (ZCL_AIG_PORTA=>simular).
* Chamado pelo handler ZCL_AIG_GR_HTTP (/sap/bc/zaig/guardrails).
* 25/11/2026, categorias e funcoes (item 1 da docs/REVISAO_DO_PRODUTO.md): o acesso de cada IA e escolhido por
* funcao ("pode: Ler cadastro mestre, Ler comercial; onde: DEV, QAS"), nunca por lista de tabelas. As ferramentas
* do acesso saem das funcoes; o "o que pode" mostra as funcoes e as categorias de cada uma; o simulador confere
* pela categoria do alvo, como a porta.
  PUBLIC SECTION.
    TYPES: BEGIN OF ty_permis,
             ferramenta    TYPE string,
             titulo        TYPE string,
             alvos         TYPE string,
             mascarados    TYPE string,
             max_linhas    TYPE i,
             chamadas_hora TYPE i,
             porque        TYPE string,
           END OF ty_permis,
           ty_t_permis TYPE STANDARD TABLE OF ty_permis WITH EMPTY KEY.
    TYPES: BEGIN OF ty_tab,
             nome     TYPE string,
             texto    TYPE string,
             area     TYPE string,
             sensivel TYPE string,
           END OF ty_tab,
           ty_t_tab TYPE STANDARD TABLE OF ty_tab WITH EMPTY KEY.
    TYPES: BEGIN OF ty_area_g,
             area    TYPE string,
             icone   TYPE string,
             tabelas TYPE ty_t_tab,
           END OF ty_area_g,
           ty_t_area_g TYPE STANDARD TABLE OF ty_area_g WITH EMPTY KEY.
    TYPES: BEGIN OF ty_bloco,
             grupo       TYPE string,
             grupo_id    TYPE string,
             tipo        TYPE string,
             icone       TYPE string,
             titulo      TYPE string,
             frase       TYPE string,
             porque      TYPE string,
             efeito      TYPE string,
             efeito_tipo TYPE string,
             detalhe     TYPE string,
             areas       TYPE ty_t_area_g,
           END OF ty_bloco,
           ty_t_bloco TYPE STANDARD TABLE OF ty_bloco WITH EMPTY KEY.
    TYPES: BEGIN OF ty_viol,
             quando     TYPE string,
             dia        TYPE string,
             agente_id  TYPE string,
             nome       TYPE string,
             usuario    TYPE string,
             ferramenta TYPE string,
             alvo       TYPE string,
             motivo     TYPE string,
             regra      TYPE string,
             tipo       TYPE string,
             porque     TYPE string,
             icone      TYPE string,
             texto      TYPE string,
           END OF ty_viol,
           ty_t_viol TYPE STANDARD TABLE OF ty_viol WITH EMPTY KEY.
    TYPES: BEGIN OF ty_ag,
             agente_id   TYPE string,
             nome        TYPE string,
             usuario     TYPE string,
             perfil_id   TYPE string,
             estado      TYPE string,
             estado_txt  TYPE string,
             chamadas7   TYPE i,
             barradas7   TYPE i,
             situacao    TYPE string,
             dono          TYPE string,
             valido_ate    TYPE string,
             dias_validade TYPE i,
             politica_nome TYPE string,
             fora7         TYPE i,
             hoje          TYPE i,
             chamadas_hoje TYPE i,
             entradas_fora7 TYPE i,
             " IAs e agentes (25/11): o tipo do cliente MCP e o aviso do usuario (de pessoa ou compartilhado)
             tipo           TYPE string,
             tipo_icone     TYPE string,
             usuario_tipo   TYPE string,
             usuario_tipo_cod TYPE string,  " o USTYP (A = de pessoa), ou - quando o usuario nao existe
             compartilhado  TYPE i,
             usuario_aviso  TYPE string,
             do_produto     TYPE abap_bool,
           END OF ty_ag,
           ty_t_ag TYPE STANDARD TABLE OF ty_ag WITH EMPTY KEY.
    TYPES: BEGIN OF ty_chip,
             texto TYPE string,
             icone TYPE string,
           END OF ty_chip,
           ty_t_chip TYPE STANDARD TABLE OF ty_chip WITH EMPTY KEY.
    TYPES: BEGIN OF ty_pol,
             id          TYPE string,
             nome        TYPE string,
             descricao   TYPE string,
             predefinido TYPE abap_bool,
             limite_dia  TYPE i,
             sistemas    TYPE string,
             cpf_cnpj    TYPE string,
             hora_de     TYPE string,
             hora_ate    TYPE string,
             permissoes  TYPE ty_t_permis,
             funcoes     TYPE string_table,
             funcoes_txt TYPE string,
             frases      TYPE string_table,
             blocos      TYPE ty_t_bloco,
             libera      TYPE ty_t_chip,
             protege     TYPE ty_t_chip,
             agentes     TYPE ty_t_ag,
             chamadas7   TYPE i,
             barradas7   TYPE i,
             pct_dentro  TYPE i,
             violacoes   TYPE ty_t_viol,
           END OF ty_pol,
           ty_t_pol TYPE STANDARD TABLE OF ty_pol WITH EMPTY KEY.
    TYPES: BEGIN OF ty_regra_n,
             regra  TYPE string,
             tipo   TYPE string,
             icone  TYPE string,
             porque TYPE string,
             n      TYPE i,
           END OF ty_regra_n,
           ty_t_regra_n TYPE STANDARD TABLE OF ty_regra_n WITH EMPTY KEY.
    TYPES: BEGIN OF ty_fora,
             sujeito       TYPE string,
             agente_id     TYPE string,
             nome          TYPE string,
             usuario       TYPE string,
             politica      TYPE string,
             politica_nome TYPE string,
             violacoes     TYPE i,
             hoje          TYPE i,
             ultima        TYPE ty_viol,
             regras        TYPE ty_t_regra_n,
             ultimas       TYPE ty_t_viol,
           END OF ty_fora,
           ty_t_fora TYPE STANDARD TABLE OF ty_fora WITH EMPTY KEY.
    TYPES: BEGIN OF ty_ferr,
             ferramenta  TYPE string,
             titulo      TYPE string,
             descricao   TYPE string,
             risco       TYPE string,
             risco_texto TYPE string,
             porque      TYPE string,
             ativa       TYPE abap_bool,
             politicas   TYPE string_table,
           END OF ty_ferr,
           ty_t_ferr TYPE STANDARD TABLE OF ty_ferr WITH EMPTY KEY.
    TYPES: BEGIN OF ty_config,
             modo_bloqueio TYPE string,
             simulacao     TYPE abap_bool,
             guarda_dias   TYPE i,
             alterado_por  TYPE string,
             modos         TYPE zcl_aig_gr_porque=>ty_t_modo,
           END OF ty_config.
    TYPES: BEGIN OF ty_numeros,
             politicas         TYPE i,
             agentes_cobertos  TYPE i,
             agentes_fora_hoje TYPE i,
             barradas7         TYPE i,
             chamadas7         TYPE i,
             ias_ativas        TYPE i,
             ias_cadastradas   TYPE i,
             chamadas_cad7     TYPE i,
             sem_agente7       TYPE i,
             barradas_lic7     TYPE i,
             prod_total        TYPE i,
             prod_prontos      TYPE i,
             prod_fila         TYPE i,
             ias_com_aviso     TYPE i,
           END OF ty_numeros.
    " Os agentes do produto (ZAIG_AG_CAD): o que fazem, o que os poe para trabalhar e o que falta
    TYPES: BEGIN OF ty_caso,
             quando TYPE string,
             tipo   TYPE string,
             objeto TYPE string,
             motivo TYPE string,
             origem TYPE string,
           END OF ty_caso,
           ty_t_caso TYPE STANDARD TABLE OF ty_caso WITH EMPTY KEY.
    TYPES: BEGIN OF ty_falta,
             texto TYPE string,
             quem  TYPE string,
             como  TYPE string,
             link  TYPE string,
           END OF ty_falta,
           ty_t_falta TYPE STANDARD TABLE OF ty_falta WITH EMPTY KEY.
    TYPES: BEGIN OF ty_prod,
             agente_id  TYPE string,
             nome       TYPE string,
             icone      TYPE string,
             faz        TYPE string,
             exemplo    TYPE string,
             gatilho    TYPE string,
             agenda     TYPE string,
             entrega    TYPE string,
             ligado     TYPE abap_bool,
             tem_classe TYPE abap_bool,
             classe     TYPE string,
             adaptador  TYPE string,
             modelo     TYPE string,
             tem_chave  TYPE abap_bool,
             execucoes  TYPE i,
             ultima     TYPE string,
             pareceres  TYPE i,
             na_fila    TYPE i,
             estado     TYPE string,
             estado_txt TYPE string,
             falta      TYPE ty_t_falta,
             casos      TYPE ty_t_caso,
           END OF ty_prod,
           ty_t_prod TYPE STANDARD TABLE OF ty_prod WITH EMPTY KEY.
    TYPES: BEGIN OF ty_usuario,
             usuario  TYPE string,
             existe   TYPE abap_bool,
             tipo     TYPE string,
             tipo_txt TYPE string,
             ias      TYPE string_table,
             aviso    TYPE string,
             nivel    TYPE string,
           END OF ty_usuario.
    TYPES: BEGIN OF ty_fun_o,
             id          TYPE string,
             titulo      TYPE string,
             descricao   TYPE string,
             icone       TYPE string,
             fabrica     TYPE abap_bool,
             categorias  TYPE string_table,
             sensivel    TYPE abap_bool,
             ferramentas TYPE string_table,
             com         TYPE string,
           END OF ty_fun_o,
           ty_t_fun_o TYPE STANDARD TABLE OF ty_fun_o WITH EMPTY KEY.
    TYPES: BEGIN OF ty_resumo,
             sistema     TYPE string,
             agora       TYPE string,
             numeros     TYPE ty_numeros,
             politicas   TYPE ty_t_pol,
             fora        TYPE ty_t_fora,
             ferramentas TYPE ty_t_ferr,
             config      TYPE ty_config,
             agentes     TYPE ty_t_ag,
             modelos     TYPE zcl_aig_gr_porque=>ty_t_modelo,
             regras      TYPE zcl_aig_gr_porque=>ty_t_regra,
             ajudas      TYPE zcl_aig_gr_porque=>ty_t_ajuda,
             produto     TYPE ty_t_prod,
             funcoes     TYPE ty_t_fun_o,
           END OF ty_resumo.
    TYPES: BEGIN OF ty_sim_in,
             agente_id  TYPE string,
             politica   TYPE ty_pol,
             ferramenta TYPE string,
             alvo       TYPE string,
             campos     TYPE string,
           END OF ty_sim_in.
    TYPES: BEGIN OF ty_sim_out,
             passaria TYPE abap_bool,
             motivo   TYPE string,
             regra    TYPE string,
             tipo     TYPE string,
             icone    TYPE string,
             porque   TYPE string,
             efeito   TYPE string,
             texto    TYPE string,
             avisos   TYPE string_table,
           END OF ty_sim_out.
    TYPES: BEGIN OF ty_salvar_in,
             politica TYPE ty_pol,
             agentes  TYPE string_table,
           END OF ty_salvar_in.
    TYPES: BEGIN OF ty_retorno,
             ok       TYPE abap_bool,
             mensagem TYPE string,
             id       TYPE string,
           END OF ty_retorno.

    CLASS-METHODS resumo    RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS tabelas   IMPORTING iv_q TYPE string RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS simular   IMPORTING iv_json TYPE string RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS salvar    IMPORTING iv_json TYPE string RETURNING VALUE(rv_json) TYPE string.
    CLASS-METHODS config    IMPORTING iv_json TYPE string RETURNING VALUE(rv_json) TYPE string.
    "! Apaga uma regra criada pela empresa, sem agente ligado (as do produto nao se apagam)
    CLASS-METHODS apagar    IMPORTING iv_json TYPE string RETURNING VALUE(rv_json) TYPE string.
    "! A politica montada (frases, blocos com o porque, chips); usada tambem pelo assistente na revisao
    CLASS-METHODS montar    IMPORTING iv_json TYPE string RETURNING VALUE(rv_json) TYPE string.
    "! O usuario SAP de uma IA: existe? e de pessoa (dialogo) ou tecnico? ja e de outra IA? (o assistente "Conectar uma IA")
    CLASS-METHODS usuario   IMPORTING iv_u TYPE string RETURNING VALUE(rv_json) TYPE string.
    "! O tipo do cliente MCP, pelo codigo e pelo nome (Claude Code, Copilot, robo, IA de prova...)
    CLASS-METHODS tipo_de   IMPORTING iv_id TYPE clike iv_nome TYPE clike EXPORTING ev_tipo TYPE string ev_icone TYPE string.
    CLASS-METHODS pode_ler  RETURNING VALUE(rv) TYPE abap_bool.
    "! Mudar a politica, o acesso ou a configuracao pede S_ADMI_FCD AUDA, como a Central (RAP); ver segue AUDD
    CLASS-METHODS pode_mudar RETURNING VALUE(rv) TYPE abap_bool.
    "! A rota grava? (montar e simular so calculam: seguem com AUDD)
    CLASS-METHODS muda IMPORTING iv_metodo TYPE clike iv_rota TYPE clike RETURNING VALUE(rv) TYPE abap_bool.
    CLASS-METHODS json      IMPORTING ia_dados TYPE any RETURNING VALUE(rv) TYPE string.
  PRIVATE SECTION.
    CLASS-METHODS ler_json  IMPORTING iv_json TYPE string CHANGING ca_dados TYPE any.
    CLASS-METHODS hora_txt  IMPORTING iv TYPE t RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS hora_de_txt IMPORTING iv TYPE string RETURNING VALUE(rv) TYPE t.
    CLASS-METHODS quando    IMPORTING iv_carimbo TYPE timestampl RETURNING VALUE(rv) TYPE string.
    CLASS-METHODS politica_de_tabela
      IMPORTING is_perfil TYPE zaig_perfil it_permis TYPE ty_t_permis RETURNING VALUE(rs) TYPE ty_pol.
    CLASS-METHODS completar CHANGING cs_pol TYPE ty_pol.
    CLASS-METHODS para_perfil IMPORTING is_pol TYPE ty_pol RETURNING VALUE(rs) TYPE zaig_perfil.
    CLASS-METHODS viol_de   IMPORTING is_ch TYPE zaig_chamada RETURNING VALUE(rs) TYPE ty_viol.
    CLASS-METHODS simular_politica IMPORTING is_in TYPE ty_sim_in RETURNING VALUE(rs) TYPE ty_sim_out.
    CLASS-METHODS produto   RETURNING VALUE(rt) TYPE ty_t_prod.
    CLASS-METHODS ustyp_txt IMPORTING iv TYPE clike RETURNING VALUE(rv) TYPE string.
    "! As funcoes que se escolhem no acesso (as de categoria), com as categorias e as ferramentas
    CLASS-METHODS funcoes_do_acesso RETURNING VALUE(rt) TYPE ty_t_fun_o.
ENDCLASS.

CLASS zcl_aig_gr_api IMPLEMENTATION.
  METHOD pode_ler.
    " Desde 27/11/2026 (P1): ZAIG_GOV VER, ou o S_ADMI_FCD AUDD de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_ver ).
  ENDMETHOD.

  METHOD pode_mudar.
    " Desde 27/11/2026 (P1): ZAIG_GOV CONF, ou o S_ADMI_FCD AUDA de antes (a transicao, na ZCL_AIG_GOV)
    rv = zcl_aig_gov=>pode( zcl_aig_gov=>c_conf ).
  ENDMETHOD.

  METHOD muda.
    DATA(lv_rota) = to_lower( iv_rota ).
    rv = xsdbool( to_upper( iv_metodo ) = `POST` AND lv_rota <> `montar` AND lv_rota <> `simular` ).
  ENDMETHOD.

  METHOD json.
    rv = /ui2/cl_json=>serialize( data = ia_dados compress = abap_false pretty_name = /ui2/cl_json=>pretty_mode-camel_case ).
  ENDMETHOD.

  METHOD ler_json.
    /ui2/cl_json=>deserialize( EXPORTING json = iv_json pretty_name = /ui2/cl_json=>pretty_mode-camel_case
                               CHANGING data = ca_dados ).
  ENDMETHOD.

  METHOD hora_txt.
    IF iv IS INITIAL.
      RETURN.
    ENDIF.
    rv = |{ iv(2) }:{ iv+2(2) }|.
  ENDMETHOD.

  METHOD hora_de_txt.
    DATA(lv) = replace( val = iv sub = `:` with = `` occ = 0 ).
    IF strlen( lv ) >= 4 AND lv(4) CO '0123456789'.
      rv = |{ lv(4) }00|.
    ENDIF.
  ENDMETHOD.

  METHOD quando.
    DATA lv_d TYPE d.
    DATA lv_t TYPE t.
    DATA lv_ts TYPE timestamp.
    lv_ts = iv_carimbo.
    CONVERT TIME STAMP lv_ts TIME ZONE sy-zonlo INTO DATE lv_d TIME lv_t.
    rv = |{ lv_d+6(2) }/{ lv_d+4(2) } { lv_t(2) }:{ lv_t+2(2) }|.
  ENDMETHOD.

  METHOD viol_de.
    rs-quando     = quando( is_ch-carimbo ).
    rs-dia        = |{ is_ch-dia+6(2) }/{ is_ch-dia+4(2) }|.
    rs-agente_id  = is_ch-agente_id.
    rs-usuario    = is_ch-usuario.
    rs-ferramenta = is_ch-ferramenta.
    rs-alvo       = is_ch-alvo.
    rs-motivo     = is_ch-motivo.
    " Desde 25/11/2026 (catalogo unico): a chamada com regra mostra o ID e o nome do catalogo ("P06 Senha...")
    rs-regra      = COND #( WHEN is_ch-regra IS NOT INITIAL
                            THEN zcl_aig_catalogo=>rotulo( iv_id = is_ch-regra iv_origem = zcl_aig_catalogo=>c_porta )
                            ELSE zcl_aig_politica=>regra_texto( is_ch-motivo ) ).
    rs-tipo       = zcl_aig_gr_porque=>tipo_do_motivo( is_ch-motivo ).
    DATA(ls_r)    = zcl_aig_gr_porque=>regra( rs-tipo ).
    rs-porque     = ls_r-porque.
    rs-icone      = COND #( WHEN ls_r-icone IS INITIAL THEN `sap-icon://error` ELSE ls_r-icone ).
    rs-texto      = is_ch-texto.
  ENDMETHOD.

  METHOD politica_de_tabela.
    rs-id          = is_perfil-perfil_id.
    rs-nome        = is_perfil-nome.
    rs-descricao   = is_perfil-descricao.
    rs-predefinido = is_perfil-predefinido.
    rs-limite_dia  = is_perfil-limite_dia.
    rs-sistemas    = condense( CONV string( is_perfil-sistemas ) ).
    rs-cpf_cnpj    = is_perfil-cpf_cnpj.
    rs-hora_de     = hora_txt( is_perfil-hora_de ).
    rs-hora_ate    = hora_txt( is_perfil-hora_ate ).
    IF is_perfil-hora_de IS INITIAL AND is_perfil-hora_ate IS INITIAL.
      CLEAR: rs-hora_de, rs-hora_ate.
    ENDIF.
    rs-permissoes  = it_permis.
    SELECT funcao_id FROM zaig_perf_fun WHERE perfil_id = @is_perfil-perfil_id INTO TABLE @DATA(lt_fid).
    rs-funcoes = VALUE #( FOR f IN lt_fid ( CONV string( f-funcao_id ) ) ).
    completar( CHANGING cs_pol = rs ).
  ENDMETHOD.

  METHOD para_perfil.
    rs-perfil_id   = to_upper( condense( is_pol-id ) ).
    rs-nome        = is_pol-nome.
    rs-descricao   = is_pol-descricao.
    rs-predefinido = is_pol-predefinido.
    rs-limite_dia  = is_pol-limite_dia.
    rs-sistemas    = to_upper( condense( is_pol-sistemas ) ).
    rs-cpf_cnpj    = is_pol-cpf_cnpj.
    rs-hora_de     = hora_de_txt( is_pol-hora_de ).
    rs-hora_ate    = hora_de_txt( is_pol-hora_ate ).
  ENDMETHOD.

  METHOD completar.
    " As frases (a mesma conta da porta), os blocos com o porque e os chips do cartao
    DATA(ls_perfil) = para_perfil( cs_pol ).
    DATA ls_permis TYPE zaig_permis.
    CLEAR: cs_pol-frases, cs_pol-blocos, cs_pol-libera, cs_pol-protege.
    LOOP AT cs_pol-permissoes ASSIGNING FIELD-SYMBOL(<p>).
      SELECT SINGLE titulo FROM zaig_ferram WHERE ferramenta = @<p>-ferramenta INTO @DATA(lv_tit).
      <p>-titulo = COND #( WHEN lv_tit IS INITIAL THEN <p>-ferramenta ELSE lv_tit ).
      <p>-porque = zcl_aig_gr_porque=>ferramenta_porque( <p>-ferramenta ).
      CLEAR lv_tit.
    ENDLOOP.
    IF cs_pol-permissoes IS INITIAL.
      APPEND `Não libera nada: o agente com esta política não entra no SAP.` TO cs_pol-frases.
    ENDIF.
    LOOP AT cs_pol-permissoes INTO DATA(ls_p).
      ls_permis = VALUE #( perfil_id = ls_perfil-perfil_id ferramenta = ls_p-ferramenta alvos = ls_p-alvos
                           mascarados = ls_p-mascarados max_linhas = ls_p-max_linhas chamadas_hora = ls_p-chamadas_hora ).
      APPEND zcl_aig_politica=>frase_permis( ls_permis ) TO cs_pol-frases.
    ENDLOOP.
    APPEND LINES OF zcl_aig_politica=>frases_gerais( ls_perfil ) TO cs_pol-frases.

    " --- os blocos, um por regra, com o porque ---
    DATA ls_b TYPE ty_bloco.
    DATA(lv_sist) = condense( cs_pol-sistemas ).
    DATA(ls_r) = zcl_aig_gr_porque=>regra( `ONDE` ).
    ls_b = CORRESPONDING #( ls_r ).
    ls_b-frase = COND #( WHEN lv_sist IS INITIAL THEN `Em qualquer sistema, inclusive produção.`
                         ELSE |Só em { replace( val = lv_sist sub = `,` with = `, ` occ = 0 ) }.| ).
    ls_b-detalhe = |Este sistema é { zcl_aig_politica=>sistema_atual( ) }.|.
    IF lv_sist IS INITIAL.
      ls_b-efeito = `Não barra: libera todos os sistemas`.
      ls_b-efeito_tipo = `avisa`.
    ENDIF.
    APPEND ls_b TO cs_pol-blocos.

    ls_r = zcl_aig_gr_porque=>regra( `QUANDO` ).
    ls_b = CORRESPONDING #( ls_r ).
    IF cs_pol-hora_de IS INITIAL AND cs_pol-hora_ate IS INITIAL.
      ls_b-frase = `A qualquer hora, todos os dias.`.
      ls_b-efeito = `Não barra: sem horário`.
      ls_b-efeito_tipo = `avisa`.
    ELSE.
      ls_b-frase = |Só das { cs_pol-hora_de } às { cs_pol-hora_ate }.|.
    ENDIF.
    APPEND ls_b TO cs_pol-blocos.

    IF cs_pol-permissoes IS INITIAL.
      ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `NADA` ) ).
      ls_b-frase = `Nenhuma ferramenta, nenhuma tabela.`.
      APPEND ls_b TO cs_pol-blocos.
    ENDIF.
    " O que pode: as funcoes do acesso (cada uma com as categorias de dado que alcanca), nunca uma lista de tabelas
    cs_pol-funcoes_txt = ``.
    LOOP AT cs_pol-funcoes INTO DATA(lv_fid).
      DATA(ls_fun) = zcl_aig_funcao=>uma( lv_fid ).
      CHECK ls_fun IS NOT INITIAL.
      cs_pol-funcoes_txt = cs_pol-funcoes_txt && COND string( WHEN cs_pol-funcoes_txt IS NOT INITIAL THEN `, ` ) && ls_fun-titulo.
    ENDLOOP.
    ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `TABELA` ) ).
    ls_b-titulo = `O que pode`.
    ls_b-icone  = `sap-icon://activity-items`.
    ls_b-frase  = COND #( WHEN cs_pol-funcoes IS INITIAL THEN `Nenhuma função: não lê nada.` ELSE |Pode: { cs_pol-funcoes_txt }.| ).
    ls_b-detalhe = `Cada função alcança as categorias de dado que o SAP reconhece; uma tabela nova entra sozinha na categoria dela.`.
    DATA lt_c_ids TYPE string_table.
    LOOP AT cs_pol-funcoes INTO lv_fid.
      ls_fun = zcl_aig_funcao=>uma( lv_fid ).
      CHECK ls_fun IS NOT INITIAL.
      APPEND VALUE #( area = ls_fun-titulo icone = COND #( WHEN ls_fun-icone IS INITIAL THEN `sap-icon://activity-items` ELSE ls_fun-icone ) )
             TO ls_b-areas ASSIGNING FIELD-SYMBOL(<ag>).
      IF condense( ls_fun-categorias ) = `*`.
        APPEND VALUE #( nome = `Qualquer categoria (só a estrutura)` area = ls_fun-titulo ) TO <ag>-tabelas.
      ELSE.
        SPLIT condense( CONV string( ls_fun-categorias ) ) AT `,` INTO TABLE lt_c_ids.
        LOOP AT lt_c_ids INTO DATA(lv_cid).
          SELECT SINGLE sensivel, descricao FROM zaig_categ WHERE categoria_id = @lv_cid INTO @DATA(ls_cs).
          APPEND VALUE #( nome = zcl_aig_categoria=>titulo( lv_cid ) area = ls_fun-titulo
                          sensivel = COND #( WHEN ls_cs-sensivel = abap_true THEN CONV string( ls_cs-descricao ) ) ) TO <ag>-tabelas.
          CLEAR ls_cs.
        ENDLOOP.
      ENDIF.
    ENDLOOP.
    APPEND ls_b TO cs_pol-blocos.
    LOOP AT cs_pol-permissoes INTO ls_p.
      APPEND VALUE #( texto = ls_p-titulo icone = SWITCH #( ls_p-ferramenta WHEN `sap_ler_tabela` THEN `sap-icon://table-view`
                                                              WHEN `sap_descrever_tabela` THEN `sap-icon://detail-view`
                                                              WHEN `sap_ler_fonte` THEN `sap-icon://source-code`
                                                              WHEN `sap_buscar_objeto` THEN `sap-icon://search`
                                                              ELSE `sap-icon://wrench` ) ) TO cs_pol-libera.
    ENDLOOP.

    " Quanto
    IF cs_pol-permissoes IS NOT INITIAL.
      " uma frase por ferramenta: cada uma tem o seu teto (ler tabela 100 linhas, descrever 500...)
      DATA lv_fr_l TYPE string.
      DATA lv_fr_h TYPE string.
      LOOP AT cs_pol-permissoes INTO ls_p.
        DATA(lv_l) = COND i( WHEN ls_p-max_linhas > 0 THEN ls_p-max_linhas ELSE 100 ).
        DATA(lv_h) = COND i( WHEN ls_p-chamadas_hora > 0 THEN ls_p-chamadas_hora ELSE 60 ).
        lv_fr_l = lv_fr_l && COND string( WHEN lv_fr_l IS NOT INITIAL THEN `; ` ) && |{ ls_p-titulo }: até { lv_l }|.
        lv_fr_h = lv_fr_h && COND string( WHEN lv_fr_h IS NOT INITIAL THEN `; ` ) && |{ ls_p-titulo }: até { lv_h }|.
      ENDLOOP.
      ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `LINHAS` ) ).
      ls_b-frase = |{ lv_fr_l } linhas por resposta.|.
      APPEND ls_b TO cs_pol-blocos.
      ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `HORA` ) ).
      ls_b-frase = |{ lv_fr_h } chamadas por hora.|.
      APPEND ls_b TO cs_pol-blocos.
      CLEAR: lv_fr_l, lv_fr_h.
      ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `DIA` ) ).
      IF cs_pol-limite_dia > 0.
        ls_b-frase = |Até { cs_pol-limite_dia } chamadas por dia, somando todas as ferramentas.|.
        APPEND VALUE #( texto = |{ cs_pol-limite_dia }/dia| icone = `sap-icon://calendar` ) TO cs_pol-protege.
      ELSE.
        ls_b-frase = `Sem teto por dia.`.
        ls_b-efeito = `Não barra: sem teto`.
        ls_b-efeito_tipo = `avisa`.
      ENDIF.
      APPEND ls_b TO cs_pol-blocos.
    ENDIF.

    " Dados protegidos
    DATA lv_masc TYPE string.
    LOOP AT cs_pol-permissoes INTO ls_p WHERE mascarados IS NOT INITIAL.
      lv_masc = COND #( WHEN lv_masc IS INITIAL THEN condense( ls_p-mascarados ) ELSE lv_masc ).
    ENDLOOP.
    IF lv_masc IS NOT INITIAL.
      ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `CAMPOS` ) ).
      ls_b-frase = `Estes campos nunca chegam à IA:`.
      ls_b-detalhe = lv_masc.
      APPEND ls_b TO cs_pol-blocos.
      APPEND VALUE #( texto = `Campos pessoais escondidos` icone = `sap-icon://hide` ) TO cs_pol-protege.
    ENDIF.
    CASE cs_pol-cpf_cnpj.
      WHEN zcl_aig_politica=>c_cpf_mascarar.
        ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `CPF_M` ) ).
        ls_b-frase = `CPF e CNPJ em qualquer campo da resposta saem como ***.`.
        APPEND ls_b TO cs_pol-blocos.
        APPEND VALUE #( texto = `CPF/CNPJ escondido` icone = `sap-icon://private` ) TO cs_pol-protege.
      WHEN zcl_aig_politica=>c_cpf_barrar.
        ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `CPF_B` ) ).
        ls_b-frase = `Resposta com CPF ou CNPJ em qualquer campo é barrada.`.
        APPEND ls_b TO cs_pol-blocos.
        APPEND VALUE #( texto = `CPF/CNPJ barra` icone = `sap-icon://private` ) TO cs_pol-protege.
      WHEN OTHERS.
        IF cs_pol-permissoes IS NOT INITIAL.
          ls_b = CORRESPONDING #( zcl_aig_gr_porque=>regra( `CPF_M` ) ).
          ls_b-frase = `CPF e CNPJ não são procurados na resposta.`.
          ls_b-efeito = `Não protege: recomendado ligar`.
          ls_b-efeito_tipo = `avisa`.
          APPEND ls_b TO cs_pol-blocos.
        ENDIF.
    ENDCASE.
    IF lv_sist IS NOT INITIAL.
      APPEND VALUE #( texto = |Só { replace( val = lv_sist sub = `,` with = `/` occ = 0 ) }| icone = `sap-icon://it-system` ) TO cs_pol-protege.
    ENDIF.
    IF cs_pol-hora_de IS NOT INITIAL OR cs_pol-hora_ate IS NOT INITIAL.
      APPEND VALUE #( texto = |{ cs_pol-hora_de }–{ cs_pol-hora_ate }| icone = `sap-icon://history` ) TO cs_pol-protege.
    ENDIF.
  ENDMETHOD.

  METHOD resumo.
    DATA ls TYPE ty_resumo.
    DATA(lv_7) = CONV d( sy-datum - 6 ).
    ls-sistema = zcl_aig_politica=>sistema_atual( ).
    ls-agora   = |{ sy-datum+6(2) }/{ sy-datum+4(2) }/{ sy-datum(4) } { sy-uzeit(2) }:{ sy-uzeit+2(2) }|.

    SELECT * FROM zaig_perfil ORDER BY predefinido DESCENDING, perfil_id INTO TABLE @DATA(lt_perfil).
    SELECT * FROM zaig_permis ORDER BY perfil_id, ferramenta INTO TABLE @DATA(lt_permis).
    SELECT * FROM zaig_agente ORDER BY agente_id INTO TABLE @DATA(lt_agente).
    SELECT * FROM zaig_chamada WHERE dia >= @lv_7 ORDER BY carimbo DESCENDING INTO TABLE @DATA(lt_ch).
    " Chamada = a acao da IA (tools/call); o aperto de mao do MCP so conta quando a porta barrou (F6, 25/11)
    DELETE lt_ch WHERE metodo <> 'tools/call' AND resultado <> 'B'.
    " As entradas por fora da porta (o Raio-X cruzado com o agente), nos mesmos 7 dias
    SELECT agente_id, dia FROM zaig_fora WHERE dia >= @lv_7 INTO TABLE @DATA(lt_fora_ent).

    " Os agentes, com o uso de 7 dias
    LOOP AT lt_agente INTO DATA(ls_a).
      DATA(ls_ag) = VALUE ty_ag( agente_id = ls_a-agente_id nome = ls_a-nome usuario = ls_a-usuario perfil_id = ls_a-perfil_id
                                 estado = ls_a-estado
                                 estado_txt = COND #( WHEN ls_a-estado <> 'A' THEN `Suspenso`
                                                      WHEN ls_a-valido_ate IS NOT INITIAL AND ls_a-valido_ate < sy-datum THEN `Vencido`
                                                      ELSE `Ativo` ) ).
      " Regras e agentes (25/11): o cartao da IA traz o dono, a validade e quantas vezes passou da regra
      ls_ag-dono          = ls_a-dono.
      ls_ag-politica_nome = VALUE #( lt_perfil[ perfil_id = ls_a-perfil_id ]-nome OPTIONAL ).
      IF ls_a-valido_ate IS NOT INITIAL.
        ls_ag-valido_ate    = |{ ls_a-valido_ate+6(2) }/{ ls_a-valido_ate+4(2) }/{ ls_a-valido_ate(4) }|.
        ls_ag-dias_validade = ls_a-valido_ate - sy-datum.
      ENDIF.
      LOOP AT lt_ch INTO DATA(ls_c) WHERE agente_id = ls_a-agente_id.
        ls_ag-chamadas7 = ls_ag-chamadas7 + 1.
        IF ls_c-dia = sy-datum.
          ls_ag-chamadas_hoje = ls_ag-chamadas_hoje + 1.
        ENDIF.
        IF ls_c-resultado = 'B'.
          ls_ag-barradas7 = ls_ag-barradas7 + 1.
          IF ls_c-motivo <> `SEM_LICENCA`.
            ls_ag-fora7 = ls_ag-fora7 + 1.
            IF ls_c-dia = sy-datum.
              ls_ag-hoje = ls_ag-hoje + 1.
            ENDIF.
          ENDIF.
        ENDIF.
      ENDLOOP.
      LOOP AT lt_fora_ent INTO DATA(ls_fe) WHERE agente_id = ls_a-agente_id.
        ls_ag-entradas_fora7 = ls_ag-entradas_fora7 + 1.
      ENDLOOP.

      ls_ag-situacao = COND #( WHEN ls_ag-barradas7 > 0 THEN `Fora` WHEN ls_ag-chamadas7 > 0 THEN `Dentro` ELSE `Sem uso` ).
      APPEND ls_ag TO ls-agentes.
      IF ls_a-estado = 'A'.
        ls-numeros-agentes_cobertos = ls-numeros-agentes_cobertos + 1.
      ENDIF.
    ENDLOOP.
    " O usuario de cada IA: de pessoa (dialogo), compartilhado com outra IA ou inexistente (a regra P02)
    IF lt_agente IS NOT INITIAL.
      SELECT bname, ustyp FROM usr02 FOR ALL ENTRIES IN @lt_agente WHERE bname = @lt_agente-usuario INTO TABLE @DATA(lt_usr).
    ENDIF.
    SELECT agente_id FROM zaig_ag_cad INTO TABLE @DATA(lt_cad_ids).
    LOOP AT ls-agentes ASSIGNING FIELD-SYMBOL(<ia>).
      tipo_de( EXPORTING iv_id = <ia>-agente_id iv_nome = <ia>-nome IMPORTING ev_tipo = <ia>-tipo ev_icone = <ia>-tipo_icone ).
      <ia>-do_produto = xsdbool( line_exists( lt_cad_ids[ agente_id = <ia>-agente_id ] ) ).
      IF <ia>-do_produto = abap_true.
        <ia>-tipo = `Agente do produto`.
        <ia>-tipo_icone = `sap-icon://it-system`.
      ENDIF.
      DATA(lv_tem_usr) = xsdbool( line_exists( lt_usr[ bname = <ia>-usuario ] ) ).
      DATA(lv_ust) = VALUE #( lt_usr[ bname = <ia>-usuario ]-ustyp OPTIONAL ).
      <ia>-usuario_tipo = COND #( WHEN lv_tem_usr = abap_false THEN `Não existe` ELSE ustyp_txt( lv_ust ) ).
      <ia>-usuario_tipo_cod = COND #( WHEN lv_tem_usr = abap_false THEN `-` ELSE CONV string( lv_ust ) ).
      LOOP AT lt_agente INTO DATA(ls_outro) WHERE usuario = <ia>-usuario.
        <ia>-compartilhado = <ia>-compartilhado + 1.
      ENDLOOP.
      IF lv_tem_usr = abap_false.
        <ia>-usuario_aviso = |O usuário { <ia>-usuario } não existe neste SAP: a IA não consegue entrar.|.
      ELSEIF lv_ust = 'A' AND <ia>-compartilhado > 1.
        <ia>-usuario_aviso = |Usa o usuário de uma pessoa ({ <ia>-usuario }, de diálogo), compartilhado com mais { <ia>-compartilhado - 1 } IA(s): | &&
                             `no log não se sabe quem fez o quê, a pessoa ou qual IA. Dê a ela um usuário técnico só dela.`.
      ELSEIF lv_ust = 'A'.
        <ia>-usuario_aviso = |Usa o usuário de uma pessoa ({ <ia>-usuario }, de diálogo): o log mistura a pessoa e a IA. Dê a ela um usuário técnico só dela.|.
      ELSEIF <ia>-compartilhado > 1.
        <ia>-usuario_aviso = |Usuário técnico compartilhado com mais { <ia>-compartilhado - 1 } IA(s): no log não se sabe qual delas fez o quê.|.
      ENDIF.
      IF <ia>-usuario_aviso IS NOT INITIAL.
        ls-numeros-ias_com_aviso = ls-numeros-ias_com_aviso + 1.
      ENDIF.
      CLEAR: lv_ust, lv_tem_usr.
    ENDLOOP.
    ls-numeros-ias_ativas      = ls-numeros-agentes_cobertos.
    ls-numeros-ias_cadastradas = lines( lt_agente ).

    " As politicas
    LOOP AT lt_perfil INTO DATA(ls_perfil).
      DATA(lt_p) = VALUE ty_t_permis( FOR ls_pm IN lt_permis WHERE ( perfil_id = ls_perfil-perfil_id )
                     ( ferramenta = ls_pm-ferramenta alvos = condense( CONV string( ls_pm-alvos ) )
                       mascarados = condense( CONV string( ls_pm-mascarados ) )
                       max_linhas = ls_pm-max_linhas chamadas_hora = ls_pm-chamadas_hora ) ).
      DATA(ls_pol) = politica_de_tabela( is_perfil = ls_perfil it_permis = lt_p ).
      LOOP AT ls-agentes INTO ls_ag WHERE perfil_id = ls_perfil-perfil_id.
        APPEND ls_ag TO ls_pol-agentes.
        ls_pol-chamadas7 = ls_pol-chamadas7 + ls_ag-chamadas7.
        ls_pol-barradas7 = ls_pol-barradas7 + ls_ag-barradas7.
        LOOP AT lt_ch INTO ls_c WHERE agente_id = ls_ag-agente_id AND resultado = 'B'.
          IF lines( ls_pol-violacoes ) < 6.
            DATA(ls_v) = viol_de( ls_c ).
            ls_v-nome = ls_ag-nome.
            APPEND ls_v TO ls_pol-violacoes.
          ENDIF.
        ENDLOOP.
      ENDLOOP.
      SORT ls_pol-violacoes BY quando DESCENDING.
      ls_pol-pct_dentro = COND #( WHEN ls_pol-chamadas7 = 0 THEN 100
                                  ELSE ( ls_pol-chamadas7 - ls_pol-barradas7 ) * 100 / ls_pol-chamadas7 ).
      APPEND ls_pol TO ls-politicas.
    ENDLOOP.
    ls-numeros-politicas = lines( ls-politicas ).

    " Os numeros e quem ficou fora (7 dias)
    DATA lt_fora_hoje TYPE SORTED TABLE OF string WITH UNIQUE KEY table_line.
    LOOP AT lt_ch INTO ls_c.
      IF ls_c-resultado <> 'E'.
        ls-numeros-chamadas7 = ls-numeros-chamadas7 + 1.
        IF line_exists( lt_agente[ agente_id = ls_c-agente_id ] ) AND ls_c-agente_id IS NOT INITIAL.
          ls-numeros-chamadas_cad7 = ls-numeros-chamadas_cad7 + 1.
        ENDIF.
      ENDIF.
      CHECK ls_c-resultado = 'B'.
      ls-numeros-barradas7 = ls-numeros-barradas7 + 1.
      " sem licenca e falha do produto, nao do agente: conta como barrada, mas nao poe ninguem fora da politica
      IF ls_c-motivo = `SEM_LICENCA`.
        ls-numeros-barradas_lic7 = ls-numeros-barradas_lic7 + 1.
      ENDIF.
      CHECK ls_c-motivo <> `SEM_LICENCA`.
      DATA(lv_suj) = COND string( WHEN ls_c-agente_id IS NOT INITIAL THEN ls_c-agente_id ELSE ls_c-usuario ).
      IF ls_c-dia = sy-datum AND ls_c-agente_id IS NOT INITIAL.
        INSERT CONV string( ls_c-agente_id ) INTO TABLE lt_fora_hoje.
      ENDIF.
      READ TABLE ls-fora ASSIGNING FIELD-SYMBOL(<f>) WITH KEY sujeito = lv_suj.
      IF sy-subrc <> 0.
        APPEND VALUE #( sujeito = lv_suj agente_id = ls_c-agente_id usuario = ls_c-usuario ultima = viol_de( ls_c ) )
               TO ls-fora ASSIGNING <f>.
        READ TABLE lt_agente INTO ls_a WITH KEY agente_id = ls_c-agente_id.
        IF sy-subrc = 0.
          <f>-nome = ls_a-nome.
          <f>-politica = ls_a-perfil_id.
          <f>-politica_nome = VALUE #( lt_perfil[ perfil_id = ls_a-perfil_id ]-nome OPTIONAL ).
        ELSE.
          <f>-nome = COND #( WHEN ls_c-agente_id IS INITIAL THEN |Usuário { ls_c-usuario } (sem cadastro)| ELSE ls_c-agente_id ).
        ENDIF.
        <f>-ultima-nome = <f>-nome.
      ENDIF.
      <f>-violacoes = <f>-violacoes + 1.
      IF lines( <f>-ultimas ) < 8.
        DATA(ls_u) = viol_de( ls_c ).
        ls_u-nome = <f>-nome.
        APPEND ls_u TO <f>-ultimas.
      ENDIF.
      IF ls_c-dia = sy-datum.
        <f>-hoje = <f>-hoje + 1.
      ENDIF.
      DATA(lv_regra) = COND string( WHEN ls_c-regra IS NOT INITIAL
                                    THEN zcl_aig_catalogo=>rotulo( iv_id = ls_c-regra iv_origem = zcl_aig_catalogo=>c_porta )
                                    ELSE zcl_aig_politica=>regra_texto( ls_c-motivo ) ).
      READ TABLE <f>-regras ASSIGNING FIELD-SYMBOL(<rn>) WITH KEY regra = lv_regra.
      IF sy-subrc <> 0.
        DATA(lv_tipo) = zcl_aig_gr_porque=>tipo_do_motivo( ls_c-motivo ).
        DATA(ls_rr) = zcl_aig_gr_porque=>regra( lv_tipo ).
        APPEND VALUE #( regra = lv_regra tipo = lv_tipo porque = ls_rr-porque
                        icone = COND #( WHEN ls_rr-icone IS INITIAL THEN `sap-icon://error` ELSE ls_rr-icone ) )
               TO <f>-regras ASSIGNING <rn>.
      ENDIF.
      <rn>-n = <rn>-n + 1.
    ENDLOOP.
    ls-numeros-agentes_fora_hoje = lines( lt_fora_hoje ).
    ls-numeros-sem_agente7 = ls-numeros-chamadas7 - ls-numeros-chamadas_cad7.
    LOOP AT ls-fora ASSIGNING <f>.
      SORT <f>-regras BY n DESCENDING.
    ENDLOOP.
    SORT ls-fora BY hoje DESCENDING violacoes DESCENDING.

    " As ferramentas e a configuracao
    SELECT * FROM zaig_ferram ORDER BY ferramenta INTO TABLE @DATA(lt_ferr).
    LOOP AT lt_ferr INTO DATA(ls_f).
      DATA(ls_fr) = VALUE ty_ferr( ferramenta = ls_f-ferramenta titulo = ls_f-titulo descricao = ls_f-descricao
                                   risco = ls_f-risco ativa = ls_f-ativa
                                   risco_texto = SWITCH #( ls_f-risco WHEN 'A' THEN `Risco alto` WHEN 'M' THEN `Risco médio` ELSE `Risco baixo` )
                                   porque = zcl_aig_gr_porque=>ferramenta_porque( ls_f-ferramenta ) ).
      LOOP AT lt_permis INTO DATA(ls_pp) WHERE ferramenta = ls_f-ferramenta.
        APPEND CONV string( ls_pp-perfil_id ) TO ls_fr-politicas.
      ENDLOOP.
      APPEND ls_fr TO ls-ferramentas.
    ENDLOOP.
    SELECT SINGLE * FROM zaig_config WHERE id = 'ATUAL' INTO @DATA(ls_cfg).
    ls-config = VALUE #( modo_bloqueio = COND #( WHEN ls_cfg-modo_bloqueio IS INITIAL THEN `D` ELSE ls_cfg-modo_bloqueio )
                         simulacao = ls_cfg-simulacao guarda_dias = ls_cfg-guarda_dias alterado_por = ls_cfg-alterado_por
                         modos = zcl_aig_gr_porque=>modos( ) ).
    ls-modelos = zcl_aig_gr_porque=>modelos( ).
    ls-regras  = zcl_aig_gr_porque=>regras( ).
    ls-ajudas  = zcl_aig_gr_porque=>ajudas( ).
    ls-produto = produto( ).
    ls-funcoes = funcoes_do_acesso( ).
    ls-numeros-prod_total = lines( ls-produto ).
    LOOP AT ls-produto INTO DATA(ls_pr).
      IF ls_pr-estado = `PRONTO`.
        ls-numeros-prod_prontos = ls-numeros-prod_prontos + 1.
      ENDIF.
      ls-numeros-prod_fila = ls-numeros-prod_fila + ls_pr-na_fila.
    ENDLOOP.
    rv_json = json( ls ).
  ENDMETHOD.

  METHOD montar.
    DATA ls_pol TYPE ty_pol.
    ler_json( EXPORTING iv_json = iv_json CHANGING ca_dados = ls_pol ).
    completar( CHANGING cs_pol = ls_pol ).
    rv_json = json( ls_pol ).
  ENDMETHOD.

  METHOD tabelas.
    DATA lt TYPE ty_t_tab.
    DATA(lv_q) = to_upper( condense( iv_q ) ).
    IF strlen( lv_q ) < 2.
      rv_json = json( lt ).
      RETURN.
    ENDIF.
    DATA(lv_nome)  = replace( val = lv_q sub = `*` with = `%` occ = 0 ).
    IF lv_nome NA `%`.
      lv_nome = lv_nome && `%`.
    ENDIF.
    DATA(lv_texto) = |%{ lv_q }%|.
    SELECT l~tabname, t~ddtext FROM dd02l AS l
           LEFT OUTER JOIN dd02t AS t ON t~tabname = l~tabname AND t~ddlanguage = @sy-langu AND t~as4local = 'A'
           WHERE l~as4local = 'A' AND l~tabclass IN ( 'TRANSP', 'CLUSTER', 'POOL' )
             AND ( l~tabname LIKE @lv_nome OR upper( t~ddtext ) LIKE @lv_texto )
           ORDER BY l~tabname
           INTO TABLE @DATA(lt_dd) UP TO 40 ROWS.
    LOOP AT lt_dd INTO DATA(ls_dd).
      APPEND VALUE #( nome = ls_dd-tabname texto = ls_dd-ddtext area = zcl_aig_gr_porque=>area_de( ls_dd-tabname )
                      sensivel = zcl_aig_gr_porque=>sensivel( ls_dd-tabname ) ) TO lt.
    ENDLOOP.
    rv_json = json( lt ).
  ENDMETHOD.

  METHOD simular.
    DATA ls_in TYPE ty_sim_in.
    DATA ls_out TYPE ty_sim_out.
    ler_json( EXPORTING iv_json = iv_json CHANGING ca_dados = ls_in ).
    IF ls_in-politica-id IS INITIAL AND ls_in-politica-permissoes IS INITIAL AND ls_in-agente_id IS NOT INITIAL.
      " O agente cadastrado: a mesma conta da porta, sem rodar nada e sem registrar
      DATA(ls_s) = zcl_aig_porta=>simular( iv_agente_id = CONV #( to_upper( ls_in-agente_id ) ) iv_ferramenta = ls_in-ferramenta
                                           iv_alvo = ls_in-alvo iv_campos = ls_in-campos ).
      ls_out = VALUE #( passaria = ls_s-passaria motivo = ls_s-motivo regra = ls_s-regra texto = ls_s-texto ).
    ELSE.
      ls_out = simular_politica( ls_in ).
    ENDIF.
    IF ls_out-passaria = abap_false.
      ls_out-tipo = zcl_aig_gr_porque=>tipo_do_motivo( ls_out-motivo ).
      DATA(ls_r) = zcl_aig_gr_porque=>regra( ls_out-tipo ).
      ls_out-porque = ls_r-porque.
      ls_out-efeito = ls_r-efeito.
      ls_out-icone  = COND #( WHEN ls_r-icone IS INITIAL THEN `sap-icon://error` ELSE ls_r-icone ).
      IF ls_out-regra IS INITIAL.
        ls_out-regra = zcl_aig_politica=>regra_texto( ls_out-motivo ).
      ENDIF.
    ELSE.
      ls_out-icone = `sap-icon://sys-enter-2`.
    ENDIF.
    DATA(lv_sens) = zcl_aig_gr_porque=>sensivel( ls_in-alvo ).
    IF lv_sens IS NOT INITIAL AND ls_in-alvo IS NOT INITIAL.
      APPEND |{ to_upper( ls_in-alvo ) } é sensível: { lv_sens }| TO ls_out-avisos.
    ENDIF.
    rv_json = json( ls_out ).
  ENDMETHOD.

  METHOD simular_politica.
    DATA lt_campos TYPE string_table.
    DATA(ls_pol) = is_in-politica.
    DATA(lv_alvo) = to_upper( condense( is_in-alvo ) ).
    DATA(lv_nome) = COND string( WHEN ls_pol-nome IS INITIAL THEN `esta política` ELSE |a política "{ ls_pol-nome }"| ).
    READ TABLE ls_pol-permissoes INTO DATA(ls_p) WITH KEY ferramenta = is_in-ferramenta.
    DATA(lv_achou_p) = sy-subrc.
    " A categoria do alvo e as funcoes do rascunho que a liberam para a ferramenta
    DATA(ls_cat) = zcl_aig_categoria=>de( lv_alvo ).
    DATA lt_libera TYPE STANDARD TABLE OF abap_bool WITH EMPTY KEY.
    LOOP AT ls_pol-funcoes INTO DATA(lv_fid).
      APPEND zcl_aig_funcao=>cobre( is_funcao = zcl_aig_funcao=>uma( lv_fid ) iv_ferramenta = is_in-ferramenta
                                    iv_categoria = ls_cat-categoria ) TO lt_libera.
    ENDLOOP.
    sy-subrc = lv_achou_p.
    IF ls_pol-permissoes IS INITIAL.
      rs-motivo = `PERFIL_BLOQUEADO`.
      rs-texto  = |{ lv_nome } não libera nenhuma ferramenta.|.
    ELSEIF sy-subrc <> 0.
      rs-motivo = `FERRAMENTA_FORA_DO_PERFIL`.
      rs-texto  = |A ferramenta "{ is_in-ferramenta }" não está liberada por { lv_nome }.|.
    ELSEIF zcl_aig_politica=>sistema_permitido( ls_pol-sistemas ) = abap_false.
      rs-motivo = `SISTEMA_NAO_PERMITIDO`.
      rs-texto  = |Este sistema é { zcl_aig_politica=>sistema_atual( ) }, e { lv_nome } só vale em { ls_pol-sistemas }.|.
    ELSEIF ( ls_pol-hora_de IS NOT INITIAL OR ls_pol-hora_ate IS NOT INITIAL )
       AND NOT ( sy-uzeit >= hora_de_txt( ls_pol-hora_de ) AND sy-uzeit <= hora_de_txt( ls_pol-hora_ate ) ).
      rs-motivo = `FORA_DO_HORARIO`.
      rs-texto  = |Agora são { sy-uzeit(2) }:{ sy-uzeit+2(2) }, e { lv_nome } só vale das { ls_pol-hora_de } às { ls_pol-hora_ate }.|.
    ELSEIF ls_p-ferramenta <> `sap_buscar_objeto` AND NOT line_exists( lt_libera[ table_line = abap_true ] ).
      rs-motivo = `CATEGORIA_FORA_DO_ACESSO`.
      rs-texto  = |{ ls_cat-frase }: { lv_nome } não tem função que libere { zcl_aig_categoria=>frase_cat( ls_cat-categoria ) } para { ls_p-ferramenta }.|.
    ELSEIF is_in-campos IS NOT INITIAL AND ls_p-mascarados IS NOT INITIAL.
      SPLIT to_upper( is_in-campos ) AT ',' INTO TABLE lt_campos.
      LOOP AT lt_campos INTO DATA(lv_c).
        lv_c = condense( lv_c ).
        IF lv_c IS NOT INITIAL AND zcl_aig_ferramentas=>na_lista( iv_nome = lv_c iv_lista = ls_p-mascarados ) = abap_true.
          rs-motivo = `CAMPO_MASCARADO`.
          rs-texto  = |O campo { lv_c } é escondido por { lv_nome }.|.
          EXIT.
        ENDIF.
      ENDLOOP.
    ENDIF.
    rs-passaria = xsdbool( rs-motivo IS INITIAL ).
    IF rs-passaria = abap_true.
      rs-texto = |Passaria: { ls_cat-frase }, e { lv_nome } libera|
              && COND string( WHEN ls_p-max_linhas > 0 THEN |, até { ls_p-max_linhas } linhas| )
              && COND string( WHEN ls_p-mascarados IS NOT INITIAL THEN |, sem os campos { ls_p-mascarados }| )
              && COND string( WHEN ls_pol-cpf_cnpj = 'M' THEN `, com CPF e CNPJ escondidos`
                              WHEN ls_pol-cpf_cnpj = 'B' THEN `; se a resposta trouxer CPF ou CNPJ, é barrada` ) && `.`.
    ENDIF.
  ENDMETHOD.

  METHOD salvar.
    DATA ls_in TYPE ty_salvar_in.
    DATA ls_ret TYPE ty_retorno.
    DATA lt_permis TYPE STANDARD TABLE OF zaig_permis WITH EMPTY KEY.
    ler_json( EXPORTING iv_json = iv_json CHANGING ca_dados = ls_in ).
    DATA(ls_perfil) = para_perfil( ls_in-politica ).
    ls_ret-id = ls_perfil-perfil_id.

    " Conferencias
    IF ls_perfil-perfil_id IS INITIAL OR NOT matches( val = CONV string( ls_perfil-perfil_id ) pcre = `[A-Z0-9_\-]{2,20}` ).
      ls_ret-mensagem = `O código do acesso deve ter de 2 a 20 letras, números, - ou _.`.
    ELSEIF ls_perfil-nome IS INITIAL.
      ls_ret-mensagem = `Dê um nome ao acesso.`.
    ELSEIF ls_perfil-cpf_cnpj NA ' MB'.
      ls_ret-mensagem = `CPF/CNPJ: use esconder (M), barrar (B) ou nada.`.
    ENDIF.
    " As ferramentas do acesso saem das funcoes escolhidas; o teto de cada uma vem do assistente (ou o padrao)
    DATA(lt_ferr) = zcl_aig_funcao=>ferramentas_de( ls_in-politica-funcoes ).
    DATA(lv_masc_all) = ``.
    LOOP AT ls_in-politica-permissoes INTO DATA(ls_pm0) WHERE mascarados IS NOT INITIAL.
      lv_masc_all = ls_pm0-mascarados.
      EXIT.
    ENDLOOP.
    LOOP AT lt_ferr INTO DATA(lv_fr).
      SELECT SINGLE @abap_true FROM zaig_ferram WHERE ferramenta = @lv_fr INTO @DATA(lv_tem).
      IF lv_tem = abap_false.
        ls_ret-mensagem = |A ferramenta { lv_fr } não existe no catálogo.|.
      ENDIF.
      CLEAR lv_tem.
      READ TABLE ls_in-politica-permissoes INTO DATA(ls_p) WITH KEY ferramenta = lv_fr.
      IF sy-subrc <> 0.
        CLEAR ls_p.
      ENDIF.
      APPEND VALUE #( perfil_id = ls_perfil-perfil_id ferramenta = lv_fr
                      mascarados = COND #( WHEN lv_fr = `sap_ler_tabela` OR lv_fr = `sap_descrever_tabela`
                                           THEN to_upper( condense( lv_masc_all ) ) )
                      max_linhas = COND #( WHEN ls_p-max_linhas > 0 THEN ls_p-max_linhas
                                           ELSE SWITCH #( lv_fr WHEN `sap_descrever_tabela` THEN 500 WHEN `sap_ler_fonte` THEN 2000
                                                                WHEN `sap_buscar_objeto` THEN 200 ELSE 100 ) )
                      chamadas_hora = COND #( WHEN ls_p-chamadas_hora > 0 THEN ls_p-chamadas_hora ELSE 60 ) ) TO lt_permis.
    ENDLOOP.
    SELECT SINGLE @abap_true FROM zaig_perfil_d WHERE perfilid = @ls_perfil-perfil_id INTO @DATA(lv_rasc).
    IF lv_rasc = abap_true.
      ls_ret-mensagem = |O acesso { ls_perfil-perfil_id } tem um rascunho aberto em outra tela; feche o rascunho antes.|.
    ENDIF.
    IF ls_ret-mensagem IS NOT INITIAL.
      rv_json = json( ls_ret ).
      RETURN.
    ENDIF.

    " Grava (a politica e o perfil da porta: vale na proxima chamada)
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @ls_perfil-perfil_id INTO @DATA(ls_antigo).
    IF sy-subrc = 0.
      ls_perfil-predefinido = ls_antigo-predefinido.
      ls_perfil-criado_por  = ls_antigo-criado_por.
      ls_perfil-criado_em   = ls_antigo-criado_em.
    ELSE.
      ls_perfil-criado_por = sy-uname.
      ls_perfil-criado_em  = lv_ts.
    ENDIF.
    ls_perfil-alterado_por      = sy-uname.
    ls_perfil-alterado_em       = lv_ts.
    ls_perfil-local_alterado_em = lv_ts.
    MODIFY zaig_perfil FROM @ls_perfil.
    DELETE FROM zaig_permis WHERE perfil_id = @ls_perfil-perfil_id.
    LOOP AT lt_permis ASSIGNING FIELD-SYMBOL(<pm>).
      <pm>-local_alterado_em = lv_ts.
    ENDLOOP.
    INSERT zaig_permis FROM TABLE @lt_permis.
    zcl_aig_funcao=>gravar_acesso( iv_perfil = ls_perfil-perfil_id it_funcoes = ls_in-politica-funcoes ).
    DATA lv_lig TYPE i.
    LOOP AT ls_in-agentes INTO DATA(lv_ag).
      UPDATE zaig_agente SET perfil_id = @ls_perfil-perfil_id, alterado_por = @sy-uname, alterado_em = @lv_ts,
                             local_alterado_em = @lv_ts
             WHERE agente_id = @( to_upper( lv_ag ) ).
      lv_lig = lv_lig + sy-dbcnt.
    ENDLOOP.
    COMMIT WORK.
    ls_ret-ok = abap_true.
    ls_ret-mensagem = |Acesso { ls_perfil-nome } salvo: { zcl_aig_funcao=>frase_acesso( ls_perfil-perfil_id ) }|
                   && COND string( WHEN lv_lig > 0 THEN | e { lv_lig } IA(s) ligada(s)| ) && `. Vale na próxima chamada.`.
    rv_json = json( ls_ret ).
  ENDMETHOD.

  METHOD apagar.
    TYPES: BEGIN OF ty_in,
             id TYPE string,
           END OF ty_in.
    DATA ls_in TYPE ty_in.
    DATA ls_ret TYPE ty_retorno.
    ler_json( EXPORTING iv_json = iv_json CHANGING ca_dados = ls_in ).
    DATA(lv_id) = to_upper( condense( ls_in-id ) ).
    ls_ret-id = lv_id.
    SELECT SINGLE * FROM zaig_perfil WHERE perfil_id = @lv_id INTO @DATA(ls_perfil).
    IF sy-subrc <> 0.
      ls_ret-mensagem = |O acesso { lv_id } não existe.|.
    ELSEIF ls_perfil-predefinido = abap_true.
      ls_ret-mensagem = |O acesso { lv_id } é do produto e não se apaga; ajuste-o no assistente.|.
    ELSE.
      SELECT COUNT( * ) FROM zaig_agente WHERE perfil_id = @lv_id INTO @DATA(lv_n).
      SELECT SINGLE @abap_true FROM zaig_perfil_d WHERE perfilid = @lv_id INTO @DATA(lv_rasc).
      IF lv_n > 0.
        ls_ret-mensagem = |{ lv_n } IA(s) têm o acesso { lv_id }: passe-as para outro acesso antes de apagar.|.
      ELSEIF lv_rasc = abap_true.
        ls_ret-mensagem = |O acesso { lv_id } tem um rascunho aberto em outra tela; feche o rascunho antes.|.
      ENDIF.
    ENDIF.
    IF ls_ret-mensagem IS INITIAL.
      DELETE FROM zaig_permis WHERE perfil_id = @lv_id.
      DELETE FROM zaig_perf_fun WHERE perfil_id = @lv_id.
      DELETE FROM zaig_perfil WHERE perfil_id = @lv_id.
      COMMIT WORK.
      ls_ret-ok = abap_true.
      ls_ret-mensagem = |Acesso { lv_id } apagado.|.
    ENDIF.
    rv_json = json( ls_ret ).
  ENDMETHOD.

  METHOD config.
    TYPES: BEGIN OF ty_in,
             modo_bloqueio TYPE string,
             simulacao     TYPE abap_bool,
           END OF ty_in.
    DATA ls_in TYPE ty_in.
    DATA ls_ret TYPE ty_retorno.
    ler_json( EXPORTING iv_json = iv_json CHANGING ca_dados = ls_in ).
    IF ls_in-modo_bloqueio NA 'DAB' OR strlen( ls_in-modo_bloqueio ) <> 1.
      ls_ret-mensagem = `Modo inválido.`.
      rv_json = json( ls_ret ).
      RETURN.
    ENDIF.
    DATA lv_ts TYPE timestampl.
    GET TIME STAMP FIELD lv_ts.
    UPDATE zaig_config SET modo_bloqueio = @ls_in-modo_bloqueio, simulacao = @ls_in-simulacao,
                           alterado_por = @sy-uname, alterado_em = @lv_ts, local_alterado_em = @lv_ts
           WHERE id = 'ATUAL'.
    COMMIT WORK.
    ls_ret-ok = xsdbool( sy-dbcnt > 0 ).
    ls_ret-mensagem = COND #( WHEN ls_ret-ok = abap_true THEN `Configuração salva. Vale na próxima ronda da porta.`
                              ELSE `A configuração não existe; rode a instalação da Central.` ).
    rv_json = json( ls_ret ).
  ENDMETHOD.
  METHOD ustyp_txt.
    rv = SWITCH #( iv WHEN 'A' THEN `De pessoa (diálogo)` WHEN 'B' THEN `Técnico (sistema)` WHEN 'C' THEN `Técnico (comunicação)`
                      WHEN 'S' THEN `Técnico (serviço)` WHEN 'L' THEN `Referência` ELSE `Outro` ).
  ENDMETHOD.

  METHOD tipo_de.
    DATA(lv) = to_upper( |{ iv_id } { iv_nome }| ).
    IF lv CS `CLAUDE`.
      ev_tipo = `Claude Code`.
      ev_icone = `sap-icon://source-code`.
    ELSEIF lv CS `COPILOT`.
      ev_tipo = `Copilot`.
      ev_icone = `sap-icon://collaborate`.
    ELSEIF lv CS `JOULE`.
      ev_tipo = `Joule`.
      ev_icone = `sap-icon://da`.
    ELSEIF lv CS `CHATGPT` OR lv CS `OPENAI`.
      ev_tipo = `ChatGPT`.
      ev_icone = `sap-icon://discussion-2`.
    ELSEIF lv CS `ROBO` OR lv CS `BOT` OR lv CS `SCRIPT`.
      ev_tipo = `Robô`.
      ev_icone = `sap-icon://process`.
    ELSEIF lv CS `PROVA` OR lv CS `TESTE`.
      ev_tipo = `IA de prova`.
      ev_icone = `sap-icon://lab`.
    ELSE.
      ev_tipo = `Cliente MCP`.
      ev_icone = `sap-icon://connected`.
    ENDIF.
  ENDMETHOD.

  METHOD usuario.
    DATA ls TYPE ty_usuario.
    DATA lv_bname TYPE xubname.
    ls-usuario = to_upper( condense( iv_u ) ).
    IF ls-usuario IS INITIAL OR strlen( ls-usuario ) > 12.
      rv_json = json( ls ).
      RETURN.
    ENDIF.
    lv_bname = ls-usuario.
    SELECT SINGLE ustyp FROM usr02 WHERE bname = @lv_bname INTO @DATA(lv_ust).
    ls-existe = xsdbool( sy-subrc = 0 ).
    ls-tipo = lv_ust.
    ls-tipo_txt = COND #( WHEN ls-existe = abap_false THEN `Não existe` ELSE ustyp_txt( lv_ust ) ).
    SELECT agente_id, nome FROM zaig_agente WHERE usuario = @lv_bname INTO TABLE @DATA(lt_ia).
    LOOP AT lt_ia INTO DATA(ls_ia).
      APPEND |{ ls_ia-nome } ({ ls_ia-agente_id })| TO ls-ias.
    ENDLOOP.
    IF ls-existe = abap_false.
      ls-aviso = |O usuário { ls-usuario } não existe neste SAP. Peça ao Basis criar na SU01, do tipo Sistema, só para esta IA.|.
      ls-nivel = `Error`.
    ELSEIF lt_ia IS NOT INITIAL.
      ls-aviso = |O usuário { ls-usuario } já é de { lines( lt_ia ) } IA(s): { concat_lines_of( table = ls-ias sep = `, ` ) }. | &&
                 `Um usuário técnico é de uma IA só: é por ele que a porta e o log sabem quem fez o quê.`.
      ls-nivel = `Error`.
    ELSEIF lv_ust = 'A'.
      ls-aviso = |{ ls-usuario } é um usuário de pessoa (diálogo). A IA vai entrar com o nome de alguém, e o log mistura a pessoa e a IA. | &&
                 `Use um usuário técnico (tipo Sistema) só desta IA.`.
      ls-nivel = `Warning`.
    ELSE.
      ls-aviso = |{ ls-usuario } é um usuário { to_lower( ls-tipo_txt ) } e não é de nenhuma outra IA.|.
      ls-nivel = `Success`.
    ENDIF.
    rv_json = json( ls ).
  ENDMETHOD.

  METHOD produto.
    TYPES: BEGIN OF ty_txt,
             id      TYPE string,
             icone   TYPE string,
             faz     TYPE string,
             exemplo TYPE string,
             gatilho TYPE string,
             entrega TYPE string,
           END OF ty_txt.
    DATA lt_txt TYPE STANDARD TABLE OF ty_txt WITH EMPTY KEY.
    " O que cada agente faz, em linguagem de negocio (o desenho esta em docs/AGENTES.md)
    lt_txt = VALUE #(
      ( id = `INVESTIGADOR` icone = `sap-icon://inspection`
        faz = `Pega o caso que o Raio-X ou a porta marcou, abre os objetos envolvidos e entende o que a pessoa ou a IA estava fazendo e por quê. Escreve um parecer que o gestor lê em um minuto.`
        exemplo = `O Raio-X acusa que alguém modificou uma tabela standard. O Investigador abre a ordem, o objeto e o histórico e responde: faz sentido para o trabalho dessa pessoa? É IA ou é gente? O que fazer?`
        gatilho = `Um caso novo de gravidade alta ou crítica no Raio-X; uso acima do normal; uma IA barrada 2 vezes ou mais em 24 horas ao pedir tabela sensível.`
        entrega = `O parecer ao lado do caso, na Investigação: IA ou pessoa, normal ou estranho, por quê, o que fazer, e cada fato com a linha de onde veio.` )
      ( id = `REV_MUDANCA` icone = `sap-icon://shipping-status`
        faz = `Lê o chamado e o que a ordem de transporte mexe, e responde antes da liberação: a mudança é o que o chamado pediu? O que mais ela toca? Qual o risco?`
        exemplo = `A ordem diz "ajuste no relatório de vendas", mas também mexe na tabela de preços. O Revisor aponta antes de ir para a produção.`
        gatilho = `Uma ordem de transporte foi liberada ou marcada para a produção.`
        entrega = `Por ordem: faz o que o chamado pediu? O que mais toca? O risco.` )
      ( id = `REV_CODIGO` icone = `sap-icon://source-code`
        faz = `Pega o código Z que a varredura achou perigoso e segue o dado pelos includes e chamadas para dizer se o problema é explorável de verdade. Escreve a correção para uma pessoa aprovar.`
        exemplo = `SQL montado com o que o usuário digita: o Revisor diz se alguém consegue mesmo chegar ali e qual linha trocar.`
        gatilho = `Um objeto Z foi ativado ou entrou numa ordem.`
        entrega = `Por achado: explorável ou não, por quê, e a correção pronta.` )
      ( id = `REV_ACESSOS` icone = `sap-icon://key-user-settings`
        faz = `Para cada usuário com acesso demais ou conflito de função, olha o que ele usou de fato e acha a troca: qual papel tirar e qual papel menor cobre o trabalho.`
        exemplo = `O usuário cria fornecedor e também paga. O Revisor mostra que ele não pagou nada em 90 dias e deixa pronto o pedido para tirar o papel de pagamento.`
        gatilho = `A varredura de acessos achou um conflito ou um superpoder novo.`
        entrega = `Por usuário: o que pode, o que usou, o papel a tirar, o papel menor e o pedido pronto.` )
      ( id = `MAPEADOR` icone = `sap-icon://private`
        faz = `Procura dado pessoal onde nenhuma regra conhece: nas tabelas Z e nos campos de texto livre. Lê o nome, a descrição e uma amostra, e diz onde há CPF, telefone ou e-mail.`
        exemplo = `O campo de observação de um pedido tem "cliente pediu para ligar no 11 9..., CPF ...". O Mapeador marca: telefone e CPF em texto livre.`
        gatilho = `Uma tabela Z nova foi criada.`
        entrega = `O mapa: tabela, campo, que dado pessoal e a amostra que provou (escondida).` )
      ( id = `ATACANTE` icone = `sap-icon://wounds-doc`
        faz = `Tenta dar a volta nos controles como uma IA mal-intencionada faria, só no DEV e no QAS. Mostra o que foi pego, por qual regra, e o que passou.`
        exemplo = `Pede a tabela de senhas com outro nome, em pedaços, de madrugada. Se alguma passar, é o buraco que se fecha antes de um atacante de verdade achar.`
        gatilho = `Mudou uma regra, um acesso ou o Raio-X: testa de novo.`
        entrega = `A rodada: cada tentativa, se foi pega, por qual regra, e o que passou.` ) ).

    SELECT * FROM zaig_ag_cad INTO TABLE @DATA(lt_cad).
    " Só se a chave existe: o valor nunca sai desta classe
    SELECT adaptador FROM zaig_ag_chave WHERE segredo <> @space INTO TABLE @DATA(lt_chave).
    SELECT agente_id, COUNT(*) AS n, MAX( inicio ) AS ult FROM zaig_ag_exec GROUP BY agente_id INTO TABLE @DATA(lt_exec).
    SELECT agente_id, COUNT(*) AS n FROM zaig_ag_relat GROUP BY agente_id INTO TABLE @DATA(lt_rel).
    SELECT agente_id, COUNT(*) AS n FROM zaig_ag_fila WHERE estado = 'N' GROUP BY agente_id INTO TABLE @DATA(lt_fila).

    LOOP AT lt_txt INTO DATA(ls_t).
      READ TABLE lt_cad INTO DATA(ls_c) WITH KEY agente_id = ls_t-id.
      CHECK sy-subrc = 0.
      DATA(ls_p) = VALUE ty_prod( agente_id = ls_c-agente_id nome = ls_c-nome icone = ls_t-icone faz = ls_t-faz exemplo = ls_t-exemplo
                                  entrega = ls_t-entrega ligado = xsdbool( ls_c-ligado = abap_true )
                                  classe = ls_c-classe tem_classe = xsdbool( ls_c-classe IS NOT INITIAL )
                                  adaptador = ls_c-adaptador modelo = ls_c-modelo
                                  tem_chave = xsdbool( line_exists( lt_chave[ adaptador = ls_c-adaptador ] ) ) ).
      ls_p-gatilho = COND #( WHEN ls_c-gatilho = abap_true THEN ls_t-gatilho ELSE `Sem gatilho: só pela agenda ou pelo botão.` ).
      ls_p-agenda = SWITCH #( ls_c-agenda WHEN 'SEMANAL' THEN `Uma vez por semana` WHEN 'MENSAL' THEN `Uma vez por mês`
                                          WHEN 'TRIMESTRAL' THEN `A cada trimestre (a revisão que o auditor pede)` WHEN 'DIARIA' THEN `Todo dia`
                                          ELSE `Sem agenda: trabalha quando o gatilho dispara` ).
      ls_p-execucoes = VALUE #( lt_exec[ agente_id = ls_c-agente_id ]-n OPTIONAL ).
      DATA lv_ult TYPE timestampl.
      lv_ult = VALUE #( lt_exec[ agente_id = ls_c-agente_id ]-ult OPTIONAL ).
      ls_p-ultima = COND #( WHEN lv_ult IS INITIAL THEN `Nunca rodou` ELSE quando( lv_ult ) ).
      CLEAR lv_ult.
      ls_p-pareceres = VALUE #( lt_rel[ agente_id = ls_c-agente_id ]-n OPTIONAL ).
      ls_p-na_fila = VALUE #( lt_fila[ agente_id = ls_c-agente_id ]-n OPTIONAL ).

      " O que falta para funcionar, sem esconder
      IF ls_p-tem_classe = abap_false.
        APPEND VALUE #( texto = `O agente ainda não foi construído.` quem = `O produto`
                        como = `Está no plano dos agentes; até lá ele não roda e não gasta nada.` ) TO ls_p-falta.
      ENDIF.
      IF ls_p-tem_chave = abap_false.
        APPEND VALUE #( texto = |A chave da IA ({ COND string( WHEN ls_c-adaptador = 'SAPHUB' THEN `SAP Generative AI Hub` ELSE `Anthropic` ) }) não foi cadastrada.|
                        quem = `O Renato`
                        como = `Digitar a chave no programa ZAIG_AG_CONTA (SE38). Ela fica no SAP, nunca é mostrada de volta e não passa por conversa nem por arquivo.`
                        link = `/sap/bc/gui/sap/its/webgui?~transaction=*SA38%20RS38M-PROGRAMM=ZAIG_AG_CONTA` ) TO ls_p-falta.
      ENDIF.
      IF ls_p-ligado = abap_false AND ls_p-tem_classe = abap_true.
        APPEND VALUE #( texto = `O agente está desligado.` quem = `Quem administra a governança`
                        como = `Ligar no cadastro dos agentes do produto.` ) TO ls_p-falta.
      ENDIF.
      ls_p-estado = COND #( WHEN ls_p-tem_classe = abap_false THEN `CONSTRUCAO`
                            WHEN ls_p-tem_chave = abap_false THEN `SEM_CHAVE`
                            WHEN ls_p-ligado = abap_false THEN `DESLIGADO`
                            ELSE `PRONTO` ).
      ls_p-estado_txt = SWITCH #( ls_p-estado WHEN `CONSTRUCAO` THEN `Em construção` WHEN `SEM_CHAVE` THEN `Esperando a chave da IA`
                                              WHEN `DESLIGADO` THEN `Desligado` ELSE `Funcionando` ).
      " Os casos na fila (o Investigador mostra o fluxo com eles)
      IF ls_p-na_fila > 0.
        SELECT objeto_tipo, objeto_id, motivo, origem, criado FROM zaig_ag_fila
               WHERE agente_id = @ls_c-agente_id AND estado = 'N' ORDER BY criado DESCENDING
               INTO TABLE @DATA(lt_f) UP TO 4 ROWS.
        LOOP AT lt_f INTO DATA(ls_f).
          APPEND VALUE #( quando = quando( ls_f-criado ) tipo = ls_f-objeto_tipo objeto = ls_f-objeto_id motivo = ls_f-motivo
                          origem = SWITCH #( ls_f-origem WHEN 'GATILHO' THEN `Raio-X` WHEN 'ANOMALIA' THEN `Porta MCP e uso` ELSE ls_f-origem ) )
                 TO ls_p-casos.
        ENDLOOP.
        CLEAR lt_f.
      ENDIF.
      APPEND ls_p TO rt.
      CLEAR ls_p.
    ENDLOOP.
  ENDMETHOD.
  METHOD funcoes_do_acesso.
    DATA lt TYPE string_table.
    SELECT ferramenta, titulo FROM zaig_ferram INTO TABLE @DATA(lt_fe).
    DATA(lt_cat) = zcl_aig_categoria=>categorias( ).
    LOOP AT zcl_aig_funcao=>todas( ) INTO DATA(ls_f) WHERE tipo = zcl_aig_funcao=>c_categoria.
      DATA(ls_o) = VALUE ty_fun_o( id = ls_f-funcao_id titulo = ls_f-titulo descricao = ls_f-descricao icone = ls_f-icone
                                   fabrica = ls_f-fabrica ).
      IF condense( ls_f-categorias ) = `*`.
        APPEND `Qualquer categoria (só a estrutura)` TO ls_o-categorias.
      ELSE.
        SPLIT condense( CONV string( ls_f-categorias ) ) AT `,` INTO TABLE lt.
        LOOP AT lt INTO DATA(lv_c).
          READ TABLE lt_cat INTO DATA(ls_c) WITH KEY categoria_id = condense( lv_c ).
          APPEND CONV string( ls_c-titulo ) TO ls_o-categorias.
          IF ls_c-sensivel = abap_true.
            ls_o-sensivel = abap_true.
          ENDIF.
        ENDLOOP.
      ENDIF.
      SPLIT to_lower( CONV string( ls_f-ferramentas ) ) AT `,` INTO TABLE lt.
      LOOP AT lt INTO DATA(lv_fr).
        lv_fr = condense( lv_fr ).
        APPEND lv_fr TO ls_o-ferramentas.
        DATA(lv_tit) = CONV string( VALUE #( lt_fe[ ferramenta = lv_fr ]-titulo OPTIONAL ) ).
        ls_o-com = ls_o-com && COND string( WHEN ls_o-com IS NOT INITIAL THEN `, ` )
                && COND string( WHEN lv_tit IS NOT INITIAL THEN lv_tit ELSE lv_fr ).
      ENDLOOP.
      APPEND ls_o TO rt.
    ENDLOOP.
  ENDMETHOD.
ENDCLASS.

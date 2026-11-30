CLASS zcl_aig_rx_regras DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    "! Uma suspeita: a regra que pegou, quem, de onde, quantas vezes e quando.
    TYPES: BEGIN OF ty_achado,
             regra     TYPE c LENGTH 3,
             nome      TYPE c LENGTH 60,
             gravidade TYPE c LENGTH 8,
             usuario   TYPE c LENGTH 40,
             ip        TYPE c LENGTH 45,
             terminal  TYPE c LENGTH 40,
             eventos   TYPE c LENGTH 60,
             qtd       TYPE i,
             primeiro  TYPE c LENGTH 14,
             ultimo    TYPE c LENGTH 14,
             detalhe   TYPE c LENGTH 255,
           END OF ty_achado,
           ty_t_achados TYPE STANDARD TABLE OF ty_achado WITH DEFAULT KEY.

    CONSTANTS: c_limiar_logon_falho TYPE i VALUE 5,
               c_limiar_leitura     TYPE i VALUE 20,
               c_limiar_ferramenta  TYPE i VALUE 5,
               "! L16: chamadas a um servico OData comum, na janela, que viram achado por volume
               c_limiar_odata       TYPE i VALUE 50,
               "! L01 por origem: a mesma origem errando senha em N usuarios diferentes (spray)
               c_spray_usuarios     TYPE i VALUE 5,
               "! L01 por origem: o mesmo usuario errando senha de N origens (ataque distribuido)
               c_spray_origens      TYPE i VALUE 3,
               "! L17: horas com atividade no historico para o usuario ter linha de base
               c_base_horas         TYPE i VALUE 3,
               "! L17: o volume da janela acima de N vezes a media por hora do usuario
               c_volume_fator       TYPE i VALUE 5,
               c_volume_minimo      TYPE i VALUE 200,
               "! L18: passos de dialogo seguidos e a pausa mediana (segundos) que parecem robo
               c_robo_passos        TYPE i VALUE 20,
               c_robo_pausa         TYPE i VALUE 1,
               "! Dias do perfil (linha de base) guardados na ZAIG_RX_PERFIL
               c_dias_perfil        TYPE i VALUE 30.

    "! O perfil de uso de um usuario numa janela: tipo F = funcao RFC, H = caminho HTTP (normalizado),
    "! I = IP, T = total de passos. A coleta grava por hora na ZAIG_RX_PERFIL; a L17 compara com ele.
    TYPES: BEGIN OF ty_perfil,
             usuario  TYPE c LENGTH 40,
             tipo     TYPE c LENGTH 1,
             item     TYPE c LENGTH 80,
             qtd      TYPE i,
             ip       TYPE c LENGTH 45,
             primeiro TYPE c LENGTH 14,
             ultimo   TYPE c LENGTH 14,
           END OF ty_perfil,
           ty_t_perfil TYPE HASHED TABLE OF ty_perfil WITH UNIQUE KEY usuario tipo item.

    "! Le o Security Audit Log pela API standard (RSAU_API_GET_LOG_DATA)
    CLASS-METHODS ler_sal
      IMPORTING
        iv_de       TYPE d
        iv_ate      TYPE d
        iv_hora_de  TYPE t DEFAULT '000000'
        iv_hora_ate TYPE t DEFAULT '235959'
        it_r_user   TYPE susr_t_range_4_xubname OPTIONAL
        it_r_msg    TYPE rsau_sel_opt_t_evts OPTIONAL
      EXPORTING
        et_log      TYPE rsau_t_result
        et_arquivos TYPE rsau_t_file_info
        et_retorno  TYPE bapiret2_t.

    "! Aplica as regras fixas aos eventos do SAL
    CLASS-METHODS analisar
      IMPORTING
        it_log            TYPE rsau_t_result
      RETURNING
        VALUE(rt_achados) TYPE ty_t_achados.

    "! Le o SAL da janela, hora a hora (para nao estourar a memoria), e analisa
    CLASS-METHODS executar
      IMPORTING
        iv_de       TYPE d
        iv_hora_de  TYPE t
        iv_ate      TYPE d
        iv_hora_ate TYPE t
        it_r_user   TYPE susr_t_range_4_xubname OPTIONAL
      EXPORTING
        et_achados  TYPE ty_t_achados
        ev_eventos  TYPE i
        et_retorno  TYPE bapiret2_t
        et_perfil   TYPE ty_t_perfil.

    "! Le a estatistica de workload (a mesma da STAD) e aplica as regras L10 a L16 e L18
    CLASS-METHODS analisar_estatistica
      IMPORTING
        iv_de             TYPE d
        iv_hora_de        TYPE t
        iv_ate            TYPE d
        iv_hora_ate       TYPE t
        it_r_user         TYPE susr_t_range_4_xubname OPTIONAL
      EXPORTING
        ev_registros      TYPE i
        et_achados        TYPE ty_t_achados
        et_perfil         TYPE ty_t_perfil.

    "! L17: compara o perfil da janela com a linha de base gravada (ZAIG_RX_PERFIL, antes da janela)
    CLASS-METHODS comparar_com_a_base
      IMPORTING
        it_perfil         TYPE ty_t_perfil
        iv_de             TYPE d
        iv_hora_de        TYPE t
        iv_ate            TYPE d
        iv_hora_ate       TYPE t
      RETURNING
        VALUE(rt_achados) TYPE ty_t_achados.

    "! L18: o SAP GUI scripting ligado no perfil do sistema (so leitura do parametro)
    CLASS-METHODS scripting_no_perfil
      RETURNING
        VALUE(rt_achados) TYPE ty_t_achados.

    "! O caminho HTTP reduzido ao que identifica o uso (servico OData, area do ADT)
    CLASS-METHODS caminho_normalizado
      IMPORTING
        iv_caminho        TYPE csequence
      RETURNING
        VALUE(rv_item)    TYPE string.

    "! L16: servico OData com dado de pessoa (parceiro, cliente, fornecedor, usuario, RH, banco)
    CLASS-METHODS servico_sensivel
      IMPORTING
        iv_servico  TYPE csequence
      RETURNING
        VALUE(rv_s) TYPE abap_bool.

    "! Uma linha do dossie da lupa
    TYPES: BEGIN OF ty_linha_dossie,
             quando TYPE c LENGTH 14,
             fonte  TYPE c LENGTH 4,
             ip     TYPE c LENGTH 45,
             o_que  TYPE c LENGTH 200,
           END OF ty_linha_dossie,
           ty_t_dossie TYPE STANDARD TABLE OF ty_linha_dossie WITH DEFAULT KEY.

    "! A lupa: o dossie de um suspeito com tudo o que o S/4 ja registrou, e o pedido do filtro do SAL
    CLASS-METHODS dossie
      IMPORTING
        iv_usuario    TYPE xubname
        iv_de         TYPE d
        iv_hora_de    TYPE t
        iv_ate        TYPE d
        iv_hora_ate   TYPE t
      EXPORTING
        et_linhas     TYPE ty_t_dossie
        ev_filtro_sal TYPE string.

    "! O pedido ao Basis para ligar o filtro do SAL so para o suspeito (a lupa)
    CLASS-METHODS pedido_do_filtro
      IMPORTING
        iv_usuario       TYPE xubname
      RETURNING
        VALUE(rv_pedido) TYPE string.

    "! Os eventos do SAL que as regras usam
    CLASS-METHODS eventos_das_regras
      RETURNING
        VALUE(rt_r_msg) TYPE rsau_sel_opt_t_evts.

    CLASS-METHODS tabela_sensivel
      IMPORTING
        iv_tabela   TYPE csequence
      RETURNING
        VALUE(rv_s) TYPE abap_bool.

    CLASS-METHODS tabela_do_registro
      IMPORTING
        iv_tabela   TYPE csequence
      RETURNING
        VALUE(rv_s) TYPE abap_bool.

    "! A categoria sensivel da tabela, para a frase ("dado de RH"); vazio se nao for sensivel
    CLASS-METHODS categoria_sensivel
      IMPORTING
        iv_tabela   TYPE csequence
      RETURNING
        VALUE(rv)   TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.
    TYPES: BEGIN OF ty_cat_tab,
             tabela    TYPE string,
             categoria TYPE string,
             frase     TYPE string,
           END OF ty_cat_tab.
    CLASS-DATA gt_cat_tab   TYPE HASHED TABLE OF ty_cat_tab WITH UNIQUE KEY tabela.
    CLASS-DATA gt_sensiveis TYPE HASHED TABLE OF string WITH UNIQUE KEY table_line.
    TYPES: BEGIN OF ty_acum,
             regra   TYPE c LENGTH 3,
             usuario TYPE c LENGTH 40,
             ip      TYPE c LENGTH 45,
             forte   TYPE abap_bool,
             achado  TYPE ty_achado,
           END OF ty_acum,
           ty_t_acum TYPE HASHED TABLE OF ty_acum WITH UNIQUE KEY regra usuario ip.

    CLASS-METHODS somar
      IMPORTING
        iv_regra   TYPE c
        iv_forte   TYPE abap_bool
        is_log     TYPE rsau_s_result
        iv_detalhe TYPE csequence OPTIONAL
      CHANGING
        ct_acum    TYPE ty_t_acum.

    CLASS-METHODS descrever
      IMPORTING
        iv_regra     TYPE c
      EXPORTING
        ev_nome      TYPE c
        ev_gravidade TYPE c.

    CLASS-METHODS perfil_somar
      IMPORTING
        iv_usuario TYPE csequence
        iv_tipo    TYPE c
        iv_item    TYPE csequence
        iv_ip      TYPE csequence
        iv_ts      TYPE c
      CHANGING
        ct_perfil  TYPE ty_t_perfil.
ENDCLASS.



CLASS zcl_aig_rx_regras IMPLEMENTATION.

  METHOD ler_sal.
    CLEAR: et_log, et_arquivos, et_retorno.
    CALL FUNCTION 'RSAU_API_GET_LOG_DATA'
      EXPORTING
        is_interval = VALUE rsau_sel_intv( dat_from = iv_de dat_to = iv_ate
                                           tim_from = iv_hora_de tim_to = iv_hora_ate )
        it_r_msg    = it_r_msg
        it_r_user   = it_r_user
      IMPORTING
        et_log      = et_log
        et_fstat    = et_arquivos
        et_return   = et_retorno.
  ENDMETHOD.


  METHOD eventos_das_regras.
    DATA lt_ids TYPE STANDARD TABLE OF rslgno WITH DEFAULT KEY.
    DATA lv_id  TYPE rslgno.
    lt_ids = VALUE #( ( 'AU1' ) ( 'AU2' ) ( 'AU5' ) ( 'AU6' ) ( 'AUO' ) ( 'AUM' ) ( 'BU1' )
                      ( 'BUJ' )
                      ( 'DU9' ) ( 'CUZ' )
                      ( 'CUK' ) ( 'CUL' ) ( 'CUM' ) ( 'CUN' ) ( 'CUO' ) ( 'CUP' ) ( 'FUJ' ) ( 'FUK' ) ( 'FUM' )
                      ( 'AUE' ) ( 'AUF' ) ( 'AUI' ) ( 'AUJ' ) ( 'FU0' ) ( 'BU0' ) ( 'CU0' )
                      ( 'AU7' ) ( 'AU8' ) ( 'AU9' ) ( 'AUA' ) ( 'AUB' ) ( 'AUD' ) ( 'AUN' ) ( 'BU2' )
                      ( 'AUY' ) ( 'AU3' ) ).
    LOOP AT lt_ids INTO lv_id.
      APPEND VALUE #( sign = 'I' option = 'EQ' low = lv_id ) TO rt_r_msg.
    ENDLOOP.
  ENDMETHOD.


  METHOD tabela_do_registro.
    DATA lv TYPE string.
    lv = to_upper( condense( iv_tabela ) ).
    rv_s = xsdbool( lv CP 'RSAU*' OR lv CP 'SRAL*' OR lv CP 'TSL1*' OR lv CP 'RSECTAB*' ).
  ENDMETHOD.


  METHOD tabela_sensivel.
    " Desde 25/11/2026 (catalogo unico): sem lista de tabelas. Sensivel e a tabela de categoria sensivel
    " (RH, pagamento, contabil, credencial, dado pessoal), pelo que o proprio SAP sabe dela (ZCL_AIG_CATEGORIA).
    rv_s = xsdbool( tabela_do_registro( iv_tabela ) = abap_true OR categoria_sensivel( iv_tabela ) IS NOT INITIAL ).
  ENDMETHOD.


  METHOD categoria_sensivel.
    DATA(lv) = to_upper( condense( CONV string( iv_tabela ) ) ).
    IF lv IS INITIAL OR lv CA '*%'.
      RETURN.
    ENDIF.
    IF gt_sensiveis IS INITIAL.
      LOOP AT zcl_aig_categoria=>categorias( ) INTO DATA(ls_c) WHERE sensivel = abap_true.
        INSERT CONV string( ls_c-categoria_id ) INTO TABLE gt_sensiveis.
      ENDLOOP.
      INSERT `-` INTO TABLE gt_sensiveis.  " lido: nao ler de novo
    ENDIF.
    READ TABLE gt_cat_tab INTO DATA(ls_t) WITH TABLE KEY tabela = lv.
    IF sy-subrc <> 0.
      DATA(ls_r) = zcl_aig_categoria=>de( lv ).
      ls_t = VALUE #( tabela = lv categoria = ls_r-categoria
                      frase = COND #( WHEN ls_r-categoria IS NOT INITIAL THEN zcl_aig_categoria=>frase_cat( ls_r-categoria ) ) ).
      INSERT ls_t INTO TABLE gt_cat_tab.
    ENDIF.
    IF line_exists( gt_sensiveis[ table_line = ls_t-categoria ] ).
      rv = ls_t-frase.
    ENDIF.
  ENDMETHOD.


  METHOD descrever.
    " O nome da regra e o do catalogo unico (ZAIG_REGRA): o mesmo em todas as telas
    DATA(ls_cat) = zcl_aig_catalogo=>uma( iv_regra ).
    IF ls_cat-titulo IS NOT INITIAL.
      ev_nome = ls_cat-titulo.
      ev_gravidade = COND #( WHEN ls_cat-gravidade IS NOT INITIAL THEN ls_cat-gravidade ELSE 'MEDIA' ).
      RETURN.
    ENDIF.
    CASE iv_regra.
      WHEN 'L01'. ev_nome = 'Senha errada ou logon falho repetido'.                ev_gravidade = 'ALTA'.
      WHEN 'L02'. ev_nome = 'Comunicacao sem criptografia (senha em claro)'.        ev_gravidade = 'MEDIA'.
      WHEN 'L03'. ev_nome = 'Leitura generica de tabela (porta para o dado)'.       ev_gravidade = 'ALTA'.
      WHEN 'L04'. ev_nome = 'Ferramenta de desenvolvimento usada (debug, SQL, teste)'. ev_gravidade = 'ALTA'.
      WHEN 'L05'. ev_nome = 'Usuario tecnico usado em logon de dialogo'.            ev_gravidade = 'CRITICA'.
      WHEN 'L06'. ev_nome = 'Mexeu no registro de auditoria'.                       ev_gravidade = 'CRITICA'.
      WHEN 'L07'. ev_nome = 'Usuario criado, alterado, bloqueado ou com acesso mudado'. ev_gravidade = 'MEDIA'.
      WHEN 'L08'. ev_nome = 'Download de dado para arquivo'.                        ev_gravidade = 'MEDIA'.
      WHEN 'L09'. ev_nome = 'Transacao de leitura de tabela (SE16, SE16N, SE11...)'. ev_gravidade = 'MEDIA'.
      WHEN 'L10'. ev_nome = 'SQL livre ou previa de dados pelo ADT'.              ev_gravidade = 'ALTA'.
      WHEN 'L11'. ev_nome = 'Leitor generico de tabela por RFC'.                  ev_gravidade = 'ALTA'.
      WHEN 'L12'. ev_nome = 'Mesmo usuario vindo de varios IPs'.                  ev_gravidade = 'MEDIA'.
      WHEN 'L13'. ev_nome = 'Codigo executado pelo ADT (ABAP Unit)'.             ev_gravidade = 'MEDIA'.
      WHEN 'L14'. ev_nome = 'Codigo criado ou ativado pelo ADT'.                  ev_gravidade = 'MEDIA'.
      WHEN 'L15'. ev_nome = 'Codigo ou comando do sistema executado por RFC'.     ev_gravidade = 'CRITICA'.
      WHEN 'L16'. ev_nome = 'Dado lido por OData (servico sensivel ou volume)'.   ev_gravidade = 'ALTA'.
      WHEN 'L17'. ev_nome = 'Fora do normal do usuario (novo ou volume)'.         ev_gravidade = 'MEDIA'.
      WHEN 'L18'. ev_nome = 'SAP GUI automatizado (scripting ou robo)'.           ev_gravidade = 'ALTA'.
      WHEN 'L00'.  ev_nome = 'Fonte cega: o Raio-X nao conseguiu ler'.             ev_gravidade = 'CRITICA'.
    ENDCASE.
  ENDMETHOD.


  METHOD somar.
    DATA ls_novo TYPE ty_acum.
    DATA lv_ts   TYPE c LENGTH 14.
    FIELD-SYMBOLS <a> TYPE ty_acum.

    lv_ts = |{ is_log-sal_date }{ is_log-sal_time }|.
    READ TABLE ct_acum ASSIGNING <a>
         WITH TABLE KEY regra = iv_regra usuario = is_log-slguser ip = is_log-term_ipv6.
    IF sy-subrc <> 0.
      ls_novo-regra   = iv_regra.
      ls_novo-usuario = is_log-slguser.
      ls_novo-ip      = is_log-term_ipv6.
      ls_novo-achado-regra    = iv_regra.
      ls_novo-achado-usuario  = is_log-slguser.
      ls_novo-achado-ip       = is_log-term_ipv6.
      ls_novo-achado-terminal = is_log-slgltrm2.
      ls_novo-achado-primeiro = lv_ts.
      ls_novo-achado-ultimo   = lv_ts.
      descrever( EXPORTING iv_regra = iv_regra
                 IMPORTING ev_nome = ls_novo-achado-nome ev_gravidade = ls_novo-achado-gravidade ).
      INSERT ls_novo INTO TABLE ct_acum ASSIGNING <a>.
    ENDIF.
    <a>-achado-qtd = <a>-achado-qtd + 1.
    IF iv_forte = abap_true.
      <a>-forte = abap_true.
    ENDIF.
    IF lv_ts < <a>-achado-primeiro.
      <a>-achado-primeiro = lv_ts.
    ENDIF.
    IF lv_ts > <a>-achado-ultimo.
      <a>-achado-ultimo = lv_ts.
    ENDIF.
    IF <a>-achado-eventos NS is_log-msg.
      <a>-achado-eventos = condense( |{ <a>-achado-eventos } { is_log-msg }| ).
    ENDIF.
    IF iv_detalhe IS NOT INITIAL AND <a>-achado-detalhe NS iv_detalhe AND strlen( <a>-achado-detalhe ) < 200.
      <a>-achado-detalhe = condense( |{ <a>-achado-detalhe } { iv_detalhe }| ).
    ENDIF.
  ENDMETHOD.


  METHOD analisar.
    TYPES: BEGIN OF ty_dialogo,
             bname TYPE xubname,
           END OF ty_dialogo.
    DATA lt_acum    TYPE ty_t_acum.
    DATA ls_log     TYPE rsau_s_result.
    DATA lv_tabela  TYPE string.
    DATA lt_dialogo TYPE SORTED TABLE OF ty_dialogo WITH UNIQUE KEY bname.
    DATA lt_tecnico TYPE SORTED TABLE OF xubname WITH UNIQUE KEY table_line.
    DATA lv_bname   TYPE xubname.
    DATA ls_acum    TYPE ty_acum.
    DATA lv_tc      TYPE string.
    " L01 por origem: cada par (origem, usuario) com logon falho, para contar o spray e o distribuido
    TYPES: BEGIN OF ty_falha,
             origem   TYPE c LENGTH 45,
             usuario  TYPE c LENGTH 40,
             qtd      TYPE i,
             primeiro TYPE c LENGTH 14,
             ultimo   TYPE c LENGTH 14,
           END OF ty_falha.
    DATA lt_falha   TYPE SORTED TABLE OF ty_falha WITH UNIQUE KEY origem usuario.
    DATA lv_origem  TYPE c LENGTH 45.
    DATA lv_tsf     TYPE c LENGTH 14.

    LOOP AT it_log INTO ls_log.
      lv_tabela = ls_log-param1.
      CASE ls_log-msg.
        WHEN 'AU2' OR 'AU6' OR 'AUO' OR 'BU1'.
          somar( EXPORTING iv_regra = 'L01' iv_forte = abap_false is_log = ls_log
                           iv_detalhe = |motivo { ls_log-param2 }|
                 CHANGING ct_acum = lt_acum ).
          lv_origem = COND #( WHEN ls_log-term_ipv6 IS NOT INITIAL THEN ls_log-term_ipv6 ELSE ls_log-slgltrm2 ).
          lv_tsf = |{ ls_log-sal_date }{ ls_log-sal_time }|.
          IF lv_origem IS NOT INITIAL AND ls_log-slguser IS NOT INITIAL.
            READ TABLE lt_falha ASSIGNING FIELD-SYMBOL(<f>) WITH TABLE KEY origem = lv_origem usuario = ls_log-slguser.
            IF sy-subrc <> 0.
              INSERT VALUE ty_falha( origem = lv_origem usuario = ls_log-slguser primeiro = lv_tsf ultimo = lv_tsf )
                     INTO TABLE lt_falha ASSIGNING <f>.
            ENDIF.
            <f>-qtd = <f>-qtd + 1.
            IF lv_tsf < <f>-primeiro. <f>-primeiro = lv_tsf. ENDIF.
            IF lv_tsf > <f>-ultimo.   <f>-ultimo = lv_tsf.   ENDIF.
          ENDIF.
        WHEN 'AUM'.
          somar( EXPORTING iv_regra = 'L01' iv_forte = abap_true is_log = ls_log iv_detalhe = 'usuario bloqueado'
                 CHANGING ct_acum = lt_acum ).
        WHEN 'BUJ'.
          somar( EXPORTING iv_regra = 'L02' iv_forte = abap_true is_log = ls_log iv_detalhe = lv_tabela
                 CHANGING ct_acum = lt_acum ).
        WHEN 'DU9' OR 'CUZ'.
          " As tabelas de dicionario (DD*, TVDIR) sao lidas pelo proprio ADT e pela SE11: nao contam
          IF to_upper( lv_tabela ) CP 'DD*' OR to_upper( lv_tabela ) = 'TVDIR'.
            CONTINUE.
          ENDIF.
          IF tabela_do_registro( lv_tabela ) = abap_true.
            somar( EXPORTING iv_regra = 'L06' iv_forte = abap_true is_log = ls_log iv_detalhe = lv_tabela
                   CHANGING ct_acum = lt_acum ).
          ELSE.
            DATA(lv_frase) = categoria_sensivel( lv_tabela ).
            somar( EXPORTING iv_regra = 'L03' iv_forte = xsdbool( lv_frase IS NOT INITIAL ) is_log = ls_log
                             iv_detalhe = COND string( WHEN lv_frase IS NOT INITIAL THEN |{ lv_tabela } ({ lv_frase })| ELSE lv_tabela )
                   CHANGING ct_acum = lt_acum ).
          ENDIF.
        WHEN 'CUK' OR 'CUL' OR 'CUM' OR 'CUN' OR 'CUO' OR 'CUP'.
          somar( EXPORTING iv_regra = 'L04' iv_forte = abap_true is_log = ls_log iv_detalhe = |debug { ls_log-param3 }|
                 CHANGING ct_acum = lt_acum ).
        WHEN 'FUJ' OR 'FUK' OR 'FUM'.
          somar( EXPORTING iv_regra = 'L04' iv_forte = abap_false is_log = ls_log iv_detalhe = lv_tabela
                 CHANGING ct_acum = lt_acum ).
        WHEN 'AUE' OR 'AUF' OR 'AUI' OR 'AUJ' OR 'FU0' OR 'BU0' OR 'CU0'.
          somar( EXPORTING iv_regra = 'L06' iv_forte = abap_true is_log = ls_log iv_detalhe = ls_log-msg
                 CHANGING ct_acum = lt_acum ).
        WHEN 'AU7' OR 'AU8' OR 'AU9' OR 'AUA' OR 'AUB' OR 'AUD' OR 'AUN' OR 'BU2'.
          somar( EXPORTING iv_regra = 'L07' iv_forte = abap_true is_log = ls_log iv_detalhe = lv_tabela
                 CHANGING ct_acum = lt_acum ).
        WHEN 'AUY'.
          somar( EXPORTING iv_regra = 'L08' iv_forte = abap_true is_log = ls_log iv_detalhe = ls_log-param3
                 CHANGING ct_acum = lt_acum ).
        WHEN 'AU3'.
          lv_tc = to_upper( lv_tabela ).
          IF lv_tc = 'SE16' OR lv_tc = 'SE16N' OR lv_tc = 'SE16H' OR lv_tc = 'SE17' OR lv_tc = 'SM30'
             OR lv_tc = 'SE11' OR lv_tc = 'SQVI' OR lv_tc = 'SE38' OR lv_tc = 'SA38' OR lv_tc = 'SE37'
             OR lv_tc = 'DBACOCKPIT' OR lv_tc = 'SM49' OR lv_tc = 'SM69'.
            somar( EXPORTING iv_regra = 'L09' iv_forte = abap_true is_log = ls_log iv_detalhe = lv_tc
                   CHANGING ct_acum = lt_acum ).
          ENDIF.
        WHEN 'AU1' OR 'AU5'.
          IF ls_log-param1 = 'A'.
            lv_bname = ls_log-slguser.
            INSERT VALUE ty_dialogo( bname = lv_bname ) INTO TABLE lt_dialogo.
          ENDIF.
      ENDCASE.
    ENDLOOP.

    " L05: usuario de sistema (B) ou de servico (S) que entrou em dialogo
    IF lt_dialogo IS NOT INITIAL.
      SELECT bname FROM usr02 FOR ALL ENTRIES IN @lt_dialogo
             WHERE bname = @lt_dialogo-bname AND ( ustyp = 'B' OR ustyp = 'S' )
             INTO TABLE @lt_tecnico.
      IF lt_tecnico IS NOT INITIAL.
        LOOP AT it_log INTO ls_log WHERE ( msg = 'AU1' OR msg = 'AU5' ) AND param1 = 'A'.
          lv_bname = ls_log-slguser.
          READ TABLE lt_tecnico TRANSPORTING NO FIELDS WITH TABLE KEY table_line = lv_bname.
          IF sy-subrc = 0.
            somar( EXPORTING iv_regra = 'L05' iv_forte = abap_true is_log = ls_log iv_detalhe = 'logon de dialogo'
                   CHANGING ct_acum = lt_acum ).
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDIF.

    " Os limiares: a regra fraca so vira achado quando passa do limiar
    LOOP AT lt_acum INTO ls_acum.
      IF ls_acum-forte = abap_false.
        CASE ls_acum-regra.
          WHEN 'L01'.
            IF ls_acum-achado-qtd < zcl_aig_catalogo=>par_i( iv_id = 'L01' iv_nome = 'LIMIAR' iv_padrao = c_limiar_logon_falho ). CONTINUE. ENDIF.
          WHEN 'L03'.
            IF ls_acum-achado-qtd < zcl_aig_catalogo=>par_i( iv_id = 'L03' iv_nome = 'LIMIAR' iv_padrao = c_limiar_leitura ). CONTINUE. ENDIF.
          WHEN 'L04'.
            IF ls_acum-achado-qtd < zcl_aig_catalogo=>par_i( iv_id = 'L04' iv_nome = 'LIMIAR' iv_padrao = c_limiar_ferramenta ). CONTINUE. ENDIF.
        ENDCASE.
      ENDIF.
      APPEND ls_acum-achado TO rt_achados.
    ENDLOOP.

    " L01 por origem (spray): a mesma origem errando senha em muitos usuarios, cada um abaixo do limiar.
    " A chave regra + usuario + IP nao ve isso: aqui a conta e por origem.
    DATA ls_f     TYPE ty_falha.
    DATA ls_sp    TYPE ty_achado.
    DATA lv_us    TYPE i.
    DATA lv_lst   TYPE string.
    DATA lv_ult_o TYPE c LENGTH 45.
    LOOP AT lt_falha INTO ls_f.
      IF ls_f-origem <> lv_ult_o.
        IF lv_us >= zcl_aig_catalogo=>par_i( iv_id = 'L01' iv_nome = 'SPRAY_USUARIOS' iv_padrao = c_spray_usuarios ).
          ls_sp-detalhe = |spray: { lv_us } usuarios: { lv_lst }|.
          APPEND ls_sp TO rt_achados.
        ENDIF.
        CLEAR: ls_sp, lv_us, lv_lst.
        lv_ult_o = ls_f-origem.
        ls_sp-regra = 'L01'.
        ls_sp-nome = 'Mesma origem errando senha em muitos usuarios'.
        ls_sp-gravidade = 'ALTA'.
        ls_sp-usuario = '(varios)'.
        ls_sp-ip = ls_f-origem.
        ls_sp-eventos = 'AU2'.
        ls_sp-primeiro = ls_f-primeiro.
        ls_sp-ultimo = ls_f-ultimo.
      ENDIF.
      lv_us = lv_us + 1.
      ls_sp-qtd = ls_sp-qtd + ls_f-qtd.
      IF ls_f-primeiro < ls_sp-primeiro. ls_sp-primeiro = ls_f-primeiro. ENDIF.
      IF ls_f-ultimo > ls_sp-ultimo.     ls_sp-ultimo = ls_f-ultimo.     ENDIF.
      IF strlen( lv_lst ) < 180.
        lv_lst = condense( |{ lv_lst } { ls_f-usuario }| ).
      ENDIF.
    ENDLOOP.
    IF lv_us >= zcl_aig_catalogo=>par_i( iv_id = 'L01' iv_nome = 'SPRAY_USUARIOS' iv_padrao = c_spray_usuarios ).
      ls_sp-detalhe = |spray: { lv_us } usuarios: { lv_lst }|.
      APPEND ls_sp TO rt_achados.
    ENDIF.

    " O contrario: o mesmo usuario errando de varias origens, poucas vezes em cada uma (distribuido)
    TYPES: BEGIN OF ty_dist,
             usuario TYPE c LENGTH 40,
             origens TYPE i,
             qtd     TYPE i,
             lista   TYPE string,
             primeiro TYPE c LENGTH 14,
             ultimo  TYPE c LENGTH 14,
           END OF ty_dist.
    DATA lt_dist TYPE HASHED TABLE OF ty_dist WITH UNIQUE KEY usuario.
    LOOP AT lt_falha INTO ls_f.
      READ TABLE lt_dist ASSIGNING FIELD-SYMBOL(<d>) WITH TABLE KEY usuario = ls_f-usuario.
      IF sy-subrc <> 0.
        INSERT VALUE ty_dist( usuario = ls_f-usuario primeiro = ls_f-primeiro ultimo = ls_f-ultimo )
               INTO TABLE lt_dist ASSIGNING <d>.
      ENDIF.
      <d>-origens = <d>-origens + 1.
      <d>-qtd = <d>-qtd + ls_f-qtd.
      IF strlen( <d>-lista ) < 180.
        <d>-lista = condense( |{ <d>-lista } { ls_f-origem }| ).
      ENDIF.
      IF ls_f-primeiro < <d>-primeiro. <d>-primeiro = ls_f-primeiro. ENDIF.
      IF ls_f-ultimo > <d>-ultimo.     <d>-ultimo = ls_f-ultimo.     ENDIF.
    ENDLOOP.
    DATA(lv_sp_or)  = zcl_aig_catalogo=>par_i( iv_id = 'L01' iv_nome = 'SPRAY_ORIGENS' iv_padrao = c_spray_origens ).
    DATA(lv_sp_lim) = zcl_aig_catalogo=>par_i( iv_id = 'L01' iv_nome = 'LIMIAR' iv_padrao = c_limiar_logon_falho ).
    LOOP AT lt_dist INTO DATA(ls_d) WHERE origens >= lv_sp_or AND qtd >= lv_sp_lim.
      APPEND VALUE ty_achado( regra = 'L01' nome = 'Mesmo usuario errando senha de varias origens' gravidade = 'ALTA'
                              usuario = ls_d-usuario ip = '(varias)' eventos = 'AU2' qtd = ls_d-qtd
                              primeiro = ls_d-primeiro ultimo = ls_d-ultimo
                              detalhe = |distribuido: { ls_d-origens } origens: { ls_d-lista }| ) TO rt_achados.
    ENDLOOP.
    SORT rt_achados BY gravidade regra usuario.
  ENDMETHOD.


  METHOD analisar_estatistica.
    " O kernel carimba a estatistica em UTC; o relogio do sistema esta em outro fuso.
    " A janela pedida (hora do sistema) vira UTC pela diferenca medida agora.
    TYPES: BEGIN OF ty_ip,
             usuario TYPE c LENGTH 40,
             ip      TYPE c LENGTH 45,
           END OF ty_ip.
    DATA lv_agora   TYPE timestamp.
    DATA lv_local   TYPE timestamp.
    DATA lv_ts_de   TYPE timestamp.
    DATA lv_ts_ate  TYPE timestamp.
    DATA lv_dif     TYPE tzntstmpl.
    DATA lv_d0      TYPE d.
    DATA lv_t0      TYPE t.
    DATA lv_d1      TYPE d.
    DATA lv_t1      TYPE t.
    DATA lt_main    TYPE swnc_t_mainrec.
    DATA lt_rfcs    TYPE swnc_t_subrfcs.
    DATA lt_http    TYPE swnc_t_subhttps.
    DATA lt_idx     TYPE swnc_t_statindex.
    DATA ls_m       TYPE swncmainrec.
    DATA ls_i       TYPE swncstatindex.
    DATA ls_r       TYPE swncsubrfcs.
    DATA ls_h       TYPE swncsubhttps.
    DATA ls_ev      TYPE rsau_s_result.
    DATA lt_acum    TYPE ty_t_acum.
    DATA ls_acum    TYPE ty_acum.
    DATA lv_n       TYPE i.
    DATA lv_b       TYPE i.
    DATA lv_e       TYPE i.
    DATA lv_f       TYPE string.
    DATA lt_ips     TYPE SORTED TABLE OF ty_ip WITH UNIQUE KEY usuario ip.
    DATA ls_ip      TYPE ty_ip.
    DATA lv_ult     TYPE c LENGTH 40.
    DATA lv_qtd     TYPE i.
    DATA lv_lista   TYPE string.
    DATA lv_item    TYPE string.
    DATA lv_tsl     TYPE c LENGTH 14.
    " L18: os passos de dialogo de cada usuario, em segundos desde o inicio da leitura
    TYPES: BEGIN OF ty_passo,
             usuario TYPE c LENGTH 40,
             ini     TYPE i,
             fim     TYPE i,
             ip      TYPE c LENGTH 45,
             ts      TYPE c LENGTH 14,
             tcode   TYPE c LENGTH 20,
           END OF ty_passo.
    DATA lt_passos  TYPE STANDARD TABLE OF ty_passo WITH EMPTY KEY.

    CLEAR: ev_registros, et_achados, et_perfil.
    GET TIME STAMP FIELD lv_agora.
    CONVERT DATE sy-datum TIME sy-uzeit INTO TIME STAMP lv_local TIME ZONE 'UTC'.
    lv_dif = cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = lv_local ).
    CONVERT DATE iv_de TIME iv_hora_de INTO TIME STAMP lv_ts_de TIME ZONE 'UTC'.
    CONVERT DATE iv_ate TIME iv_hora_ate INTO TIME STAMP lv_ts_ate TIME ZONE 'UTC'.
    lv_ts_de  = cl_abap_tstmp=>add( tstmp = lv_ts_de  secs = lv_dif ).
    lv_ts_ate = cl_abap_tstmp=>add( tstmp = lv_ts_ate secs = lv_dif ).
    CONVERT TIME STAMP lv_ts_de  TIME ZONE 'UTC' INTO DATE lv_d0 TIME lv_t0.
    CONVERT TIME STAMP lv_ts_ate TIME ZONE 'UTC' INTO DATE lv_d1 TIME lv_t1.
    " O leitor so devolve registros quando a janela comeca horas antes (a escolha do arquivo
    " de cada hora usa o fuso do sistema, CET): le a partir de 6 h antes e filtra aqui o periodo.
    DATA lv_ts_ler TYPE timestamp.
    DATA lv_dl     TYPE d.
    DATA lv_tl     TYPE t.
    DATA lv_ini_c  TYPE c LENGTH 14.
    lv_ts_ler = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts_de secs = 21600 ).
    CONVERT TIME STAMP lv_ts_ler TIME ZONE 'UTC' INTO DATE lv_dl TIME lv_tl.
    lv_ini_c = |{ lv_d0 }{ lv_t0 }|.

    CALL FUNCTION 'SWNC_STATREC_READ'
      EXPORTING
        read_timezone       = 'UTC'
        read_start_date     = lv_dl
        read_start_time     = lv_tl
        read_end_date       = lv_d1
        read_end_time       = lv_t1
      IMPORTING
        normal_records      = lt_main
        rfc_server_records  = lt_rfcs
        http_server_records = lt_http
        subrecord_index     = lt_idx
      EXCEPTIONS
        read_error          = 1
        OTHERS              = 2.
    IF sy-subrc <> 0.
      ev_registros = -1000 - sy-subrc.
      RETURN.
    ENDIF.
    ev_registros = lines( lt_main ).
    SORT lt_idx BY recordno.
    IF ev_registros = 0.
      " Diagnostico: devolve a janela UTC usada (HHMM inicio * 10000 + HHMM fim) como negativo
      ev_registros = -1 * ( lv_t0(4) * 10000 + lv_t1(4) ).
    ENDIF.

    LOOP AT lt_main INTO ls_m.
      lv_n = sy-tabix.
      " So o mandante em que o Raio-X roda: o mesmo nome de usuario em outro mandante e outra pessoa
      IF ls_m-mandt <> sy-mandt.
        CONTINUE.
      ENDIF.
      IF it_r_user IS NOT INITIAL AND ls_m-account NOT IN it_r_user.
        CONTINUE.
      ENDIF.
      IF |{ ls_m-startdate }{ ls_m-starttime }| < lv_ini_c.
        CONTINUE.
      ENDIF.
      CLEAR ls_ev.
      ls_ev-slguser   = ls_m-account.
      ls_ev-term_ipv6 = ls_m-terminalid.
      ls_ev-slgltrm2  = ls_m-terminalid.
      " A estatistica esta em UTC: volta para a hora do sistema, igual ao SAL
      DATA lv_ts_m TYPE timestamp.
      CONVERT DATE ls_m-startdate TIME ls_m-starttime INTO TIME STAMP lv_ts_m TIME ZONE 'UTC'.
      lv_ts_m = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts_m secs = lv_dif ).
      CONVERT TIME STAMP lv_ts_m TIME ZONE 'UTC' INTO DATE ls_ev-sal_date TIME ls_ev-sal_time.
      lv_tsl = |{ ls_ev-sal_date }{ ls_ev-sal_time }|.
      " O perfil da janela (L17): o total de passos e o IP de cada usuario
      IF ls_m-account IS NOT INITIAL.
        perfil_somar( EXPORTING iv_usuario = ls_m-account iv_tipo = 'T' iv_item = '(passos)'
                                iv_ip = ls_m-terminalid iv_ts = lv_tsl CHANGING ct_perfil = et_perfil ).
        IF ls_m-terminalid IS NOT INITIAL.
          perfil_somar( EXPORTING iv_usuario = ls_m-account iv_tipo = 'I' iv_item = ls_m-terminalid
                                  iv_ip = ls_m-terminalid iv_ts = lv_tsl CHANGING ct_perfil = et_perfil ).
        ENDIF.
      ENDIF.
      " L18: passo de dialogo (tipo de tarefa 01), para medir a cadencia
      IF ls_m-tasktype = '01' AND ls_m-account IS NOT INITIAL.
        APPEND VALUE ty_passo( usuario = ls_m-account
                               ini = ( ls_m-startdate - lv_dl ) * 86400 + CONV i( ls_m-starttime )
                               fim = ( ls_m-enddate - lv_dl ) * 86400 + CONV i( ls_m-endtime )
                               ip = ls_m-terminalid ts = lv_tsl tcode = ls_m-tcode ) TO lt_passos.
      ENDIF.
      " L12 conta so IP publico: a rede local (10.x, 172.16-31.x, 192.168.x, 127.x) e o mesmo PC atras do roteador
      IF ls_m-terminalid CA '.:' AND ls_m-account IS NOT INITIAL.
        FIND REGEX '^(10\.|127\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)' IN ls_m-terminalid.
        IF sy-subrc <> 0.
          INSERT VALUE ty_ip( usuario = ls_m-account ip = ls_m-terminalid ) INTO TABLE lt_ips.
        ENDIF.
      ENDIF.
      " O indice liga pelo RECORDNO = posicao do registro principal (o indice tem menos linhas)
      READ TABLE lt_idx INTO ls_i WITH KEY recordno = lv_n BINARY SEARCH.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      " L10: as chamadas HTTP deste passo
      lv_b = ls_i-htp_srv_b.
      lv_e = ls_i-htp_srv_e.
      IF lv_b > 0 AND lv_e >= lv_b.
        LOOP AT lt_http INTO ls_h FROM lv_b TO lv_e.
          lv_item = caminho_normalizado( ls_h-path ).
          IF ls_m-account IS NOT INITIAL AND lv_item IS NOT INITIAL.
            perfil_somar( EXPORTING iv_usuario = ls_m-account iv_tipo = 'H' iv_item = lv_item
                                    iv_ip = ls_m-terminalid iv_ts = lv_tsl CHANGING ct_perfil = et_perfil ).
          ENDIF.
          IF ls_h-path CS '/sap/bc/adt/datapreview'.
            ls_ev-msg = 'STH'.
            lv_f = ls_h-path.
            REPLACE '/sap/bc/adt/datapreview/' IN lv_f WITH ''.
            somar( EXPORTING iv_regra = 'L10' iv_forte = abap_true is_log = ls_ev iv_detalhe = lv_f
                   CHANGING ct_acum = lt_acum ).
          ELSEIF ls_h-path CS '/sap/bc/adt/abapunit'.
            ls_ev-msg = 'STH'.
            somar( EXPORTING iv_regra = 'L13' iv_forte = abap_true is_log = ls_ev iv_detalhe = 'ABAP Unit'
                   CHANGING ct_acum = lt_acum ).
          ELSEIF ls_h-path CS '/sap/bc/adt/activation'.
            ls_ev-msg = 'STH'.
            somar( EXPORTING iv_regra = 'L14' iv_forte = abap_true is_log = ls_ev iv_detalhe = 'ativacao'
                   CHANGING ct_acum = lt_acum ).
          ELSEIF ls_h-path CS '/sap/bc/adt/oo/classrun' OR ls_h-path CS '/sap/bc/adt/programs/programrun'.
            " Rodar uma classe de console ou um programa pelo ADT: o mesmo caminho do ABAP Unit, sem teste
            ls_ev-msg = 'STH'.
            somar( EXPORTING iv_regra = 'L13' iv_forte = abap_true is_log = ls_ev iv_detalhe = 'classe ou programa rodado'
                   CHANGING ct_acum = lt_acum ).
          ELSEIF ls_h-path CS '/sap/bc/soap/rfc'.
            " RFC por SOAP: qualquer funcao, inclusive as de ler tabela, sem passar pelo RFC classico
            ls_ev-msg = 'STR'.
            somar( EXPORTING iv_regra = 'L11' iv_forte = abap_true is_log = ls_ev iv_detalhe = 'RFC por SOAP'
                   CHANGING ct_acum = lt_acum ).
          ELSEIF ls_h-path CS '/sap/opu/odata'.
            " L16: leitura por OData. O servico com dado de pessoa vira achado na hora; o comum, por volume.
            " O servico do proprio Monitor MCP (ZUI_AIG_MONITOR*; e o antigo ZUI_RIEVO_RAIOX*) e do auditor, que ja precisa da AUDD: fica de fora.
            lv_f = lv_item.
            REPLACE 'odata:' IN lv_f WITH ''.
            IF lv_f NP 'ZUI_RIEVO_RAIOX*' AND lv_f NP 'ZUI_AIG_MONITOR*'.
              ls_ev-msg = 'STH'.
              somar( EXPORTING iv_regra = 'L16' iv_forte = servico_sensivel( lv_f ) is_log = ls_ev iv_detalhe = lv_f
                     CHANGING ct_acum = lt_acum ).
            ENDIF.
          ENDIF.
        ENDLOOP.
      ENDIF.
      " L11: as funcoes RFC deste passo
      lv_b = ls_i-rfc_serv_b.
      lv_e = ls_i-rfc_serv_e.
      IF lv_b > 0 AND lv_e >= lv_b.
        LOOP AT lt_rfcs INTO ls_r FROM lv_b TO lv_e.
          lv_f = to_upper( ls_r-function_name ).
          IF ls_m-account IS NOT INITIAL AND lv_f IS NOT INITIAL.
            perfil_somar( EXPORTING iv_usuario = ls_m-account iv_tipo = 'F' iv_item = lv_f
                                    iv_ip = ls_m-terminalid iv_ts = lv_tsl CHANGING ct_perfil = et_perfil ).
          ENDIF.
          IF lv_f CP '*RFC_READ_TABLE*' OR lv_f = 'RFC_GET_TABLE_ENTRIES'
             OR lv_f = 'TABLE_ENTRIES_GET_VIA_RFC' OR lv_f = 'SE16N_INTERFACE'
             OR lv_f CP '*READ_TABLE_DATA*' OR lv_f = 'RFC_READ_TEXT'.
            ls_ev-msg = 'STR'.
            somar( EXPORTING iv_regra = 'L11' iv_forte = abap_true is_log = ls_ev iv_detalhe = lv_f
                   CHANGING ct_acum = lt_acum ).
          ELSEIF lv_f = 'RFC_ABAP_INSTALL_AND_RUN' OR lv_f CP 'SXPG_*' OR lv_f = 'RPY_PROGRAM_INSERT'
             OR lv_f = 'RS_FUNCTION_POOL_INSERT' OR lv_f = 'RFC_ABAP_INSTALL_AND_RUN_SUBMIT'.
            " L15: gera e roda codigo, ou roda comando do sistema operacional, por RFC
            ls_ev-msg = 'STR'.
            somar( EXPORTING iv_regra = 'L15' iv_forte = abap_true is_log = ls_ev iv_detalhe = lv_f
                   CHANGING ct_acum = lt_acum ).
          ENDIF.
        ENDLOOP.
      ENDIF.
    ENDLOOP.

    " L11 com usuario tecnico (B, S, C) tambem conta, como MEDIA: o MCP costuma usar usuario tecnico,
    " e a interface legitima tambem; o cliente confere se a funcao e o IP sao da interface
    TYPES: BEGIN OF ty_tec,
             bname TYPE xubname,
           END OF ty_tec.
    DATA lt_cand TYPE SORTED TABLE OF ty_tec WITH UNIQUE KEY bname.
    DATA lt_tec  TYPE SORTED TABLE OF xubname WITH UNIQUE KEY table_line.
    LOOP AT lt_acum INTO ls_acum WHERE regra = 'L11'.
      INSERT VALUE ty_tec( bname = ls_acum-usuario ) INTO TABLE lt_cand.
    ENDLOOP.
    IF lt_cand IS NOT INITIAL.
      SELECT bname FROM usr02 FOR ALL ENTRIES IN @lt_cand
             WHERE bname = @lt_cand-bname AND ustyp <> 'A'
             INTO TABLE @lt_tec.
    ENDIF.
    LOOP AT lt_acum INTO ls_acum.
      DATA(ls_out) = ls_acum-achado.
      " L16 sem servico sensivel: so vira achado por volume, e como MEDIA
      IF ls_acum-regra = 'L16' AND ls_acum-forte = abap_false.
        IF ls_acum-achado-qtd < zcl_aig_catalogo=>par_i( iv_id = 'L16' iv_nome = 'LIMIAR' iv_padrao = c_limiar_odata ).
          CONTINUE.
        ENDIF.
        ls_out-gravidade = 'MEDIA'.
        ls_out-detalhe   = |volume: { ls_out-detalhe }|.
      ENDIF.
      IF ls_acum-regra = 'L11'.
        READ TABLE lt_tec TRANSPORTING NO FIELDS WITH TABLE KEY table_line = CONV xubname( ls_acum-usuario ).
        IF sy-subrc = 0.
          ls_out-gravidade = 'MEDIA'.
          ls_out-detalhe   = |usuario tecnico: { ls_out-detalhe }|.
        ENDIF.
      ENDIF.
      APPEND ls_out TO et_achados.
    ENDLOOP.

    " L12: o mesmo usuario vindo de 2 ou mais IPs na janela
    LOOP AT lt_ips INTO ls_ip.
      IF ls_ip-usuario <> lv_ult AND lv_ult IS NOT INITIAL.
        IF lv_qtd >= 2.
          APPEND VALUE ty_achado( regra = 'L12' nome = 'Mesmo usuario vindo de varios IPs' gravidade = 'MEDIA'
                                  usuario = lv_ult qtd = lv_qtd eventos = 'STAT' detalhe = lv_lista ) TO et_achados.
        ENDIF.
        CLEAR: lv_qtd, lv_lista.
      ENDIF.
      lv_ult = ls_ip-usuario.
      lv_qtd = lv_qtd + 1.
      lv_lista = condense( |{ lv_lista } { ls_ip-ip }| ).
    ENDLOOP.
    IF lv_qtd >= 2.
      APPEND VALUE ty_achado( regra = 'L12' nome = 'Mesmo usuario vindo de varios IPs' gravidade = 'MEDIA'
                              usuario = lv_ult qtd = lv_qtd eventos = 'STAT' detalhe = lv_lista ) TO et_achados.
    ENDIF.

    " L18: cadencia de robo nos passos de dialogo. Uma pessoa le a tela antes do proximo Enter;
    " o script (SAP GUI scripting, robo de tela) emenda um passo no outro. Conta a pausa entre o fim
    " de um passo e o inicio do proximo, por usuario: muitos passos com a pausa mediana de ate 1 s.
    DATA lt_pausas TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lv_ant    TYPE ty_passo.
    DATA ls_p      TYPE ty_passo.
    DATA ls_robo   TYPE ty_achado.
    DATA lv_curtas TYPE i.
    DATA lv_tcs    TYPE string.
    SORT lt_passos BY usuario ini.
    APPEND VALUE ty_passo( usuario = '~fim~' ) TO lt_passos.
    LOOP AT lt_passos INTO ls_p.
      IF ls_p-usuario <> lv_ant-usuario AND lv_ant-usuario IS NOT INITIAL.
        IF lines( lt_pausas ) + 1 >= zcl_aig_catalogo=>par_i( iv_id = 'L18' iv_nome = 'PASSOS' iv_padrao = c_robo_passos ).
          SORT lt_pausas.
          DATA(lv_mediana) = lt_pausas[ ( lines( lt_pausas ) + 1 ) / 2 ].
          IF lv_mediana <= zcl_aig_catalogo=>par_i( iv_id = 'L18' iv_nome = 'PAUSA' iv_padrao = c_robo_pausa ) AND lv_curtas * 10 >= lines( lt_pausas ) * 8.
            ls_robo-qtd = lines( lt_pausas ) + 1.
            ls_robo-ultimo = lv_ant-ts.
            ls_robo-detalhe = |robo: { ls_robo-qtd } passos de dialogo, pausa mediana { lv_mediana } s, | &&
                              |{ lv_curtas * 100 / lines( lt_pausas ) }% ate 2 s: { lv_tcs }|.
            APPEND ls_robo TO et_achados.
          ENDIF.
        ENDIF.
        CLEAR: lt_pausas, lv_curtas, lv_tcs, ls_robo, lv_ant.
      ENDIF.
      IF ls_p-usuario = '~fim~'.
        EXIT.
      ENDIF.
      IF lv_ant-usuario IS INITIAL.
        ls_robo-regra = 'L18'.
        ls_robo-nome = 'Passos de dialogo em cadencia de robo'.
        ls_robo-gravidade = 'ALTA'.
        ls_robo-usuario = ls_p-usuario.
        ls_robo-ip = ls_p-ip.
        ls_robo-terminal = ls_p-ip.
        ls_robo-eventos = 'STAT'.
        ls_robo-primeiro = ls_p-ts.
      ELSE.
        DATA(lv_pausa) = nmax( val1 = 0 val2 = ls_p-ini - lv_ant-fim ).
        APPEND lv_pausa TO lt_pausas.
        IF lv_pausa <= 2.
          lv_curtas = lv_curtas + 1.
        ENDIF.
      ENDIF.
      IF ls_p-tcode IS NOT INITIAL AND lv_tcs NS ls_p-tcode AND strlen( lv_tcs ) < 120.
        lv_tcs = condense( |{ lv_tcs } { ls_p-tcode }| ).
      ENDIF.
      lv_ant = ls_p.
    ENDLOOP.
  ENDMETHOD.


  METHOD perfil_somar.
    DATA lv_item TYPE c LENGTH 80.
    lv_item = iv_item.
    READ TABLE ct_perfil ASSIGNING FIELD-SYMBOL(<p>)
         WITH TABLE KEY usuario = iv_usuario tipo = iv_tipo item = lv_item.
    IF sy-subrc <> 0.
      INSERT VALUE ty_perfil( usuario = iv_usuario tipo = iv_tipo item = lv_item ip = iv_ip
                              primeiro = iv_ts ultimo = iv_ts ) INTO TABLE ct_perfil ASSIGNING <p>.
    ENDIF.
    <p>-qtd = <p>-qtd + 1.
    IF iv_ts < <p>-primeiro.
      <p>-primeiro = iv_ts.
      <p>-ip = iv_ip.
    ENDIF.
    IF iv_ts > <p>-ultimo.
      <p>-ultimo = iv_ts.
    ENDIF.
  ENDMETHOD.


  METHOD caminho_normalizado.
    " /sap/opu/odata/sap/API_BUSINESS_PARTNER/A_BusinessPartner -> odata:API_BUSINESS_PARTNER
    " /sap/bc/adt/oo/classes/zcl_x/source/main                  -> adt:oo/classes
    " o resto: os 4 primeiros pedacos do caminho
    DATA lv_c   TYPE string.
    DATA lv_svc TYPE string.
    DATA lt_p   TYPE STANDARD TABLE OF string WITH EMPTY KEY.
    lv_c = to_lower( iv_caminho ).
    IF lv_c IS INITIAL.
      RETURN.
    ENDIF.
    IF lv_c CS '/sap/opu/odata'.
      FIND REGEX '/sap/opu/odata4?/[^/]+/([^/?;(]+)' IN lv_c SUBMATCHES lv_svc.
      IF lv_svc IS INITIAL.
        FIND REGEX '/sap/opu/odata4?/([^/?;(]+)' IN lv_c SUBMATCHES lv_svc.
      ENDIF.
      rv_item = |odata:{ to_upper( lv_svc ) }|.
    ELSEIF lv_c CP '/sap/bc/adt/*'.
      SPLIT substring( val = lv_c off = 12 ) AT '/' INTO TABLE lt_p.
      rv_item = |adt:{ VALUE string( lt_p[ 1 ] OPTIONAL ) }/{ VALUE string( lt_p[ 2 ] OPTIONAL ) }|.
    ELSE.
      SPLIT lv_c AT '/' INTO TABLE lt_p.
      rv_item = |{ VALUE string( lt_p[ 2 ] OPTIONAL ) }/{ VALUE string( lt_p[ 3 ] OPTIONAL ) }/{ VALUE string( lt_p[ 4 ] OPTIONAL ) }/{ VALUE string( lt_p[ 5 ] OPTIONAL ) }|.
      rv_item = |/{ rv_item }|.
    ENDIF.
    IF strlen( rv_item ) > 80.
      rv_item = rv_item(80).
    ENDIF.
  ENDMETHOD.


  METHOD servico_sensivel.
    DATA lv TYPE string.
    lv = to_upper( iv_servico ).
    " O que o proprio launchpad chama para todo usuario nao conta (UI2, IWFND, parametros do usuario)
    IF lv CP '/UI2/*' OR lv CP '/IWFND/*' OR lv CP '/IWBEP/*' OR lv CP 'ESH_*'
       OR lv = 'FIN_USER_DEFAULTPARAMETER_SRV' OR lv CP 'ZUI_RIEVO_RAIOX*' OR lv CP 'ZUI_AIG_MONITOR*'.
      RETURN.
    ENDIF.
    rv_s = xsdbool( lv CS 'BUSINESS_PARTNER' OR lv CS 'BUSINESSPARTNER' OR lv CS 'BUPA'
                    OR lv CS 'CUSTOMER' OR lv CS 'SUPPLIER' OR lv CS 'VENDOR'
                    OR lv CS 'USER' OR lv CS 'EMPLOYEE' OR lv CS 'PERSON' OR lv CS 'WORKFORCE'
                    OR lv CS 'HCM' OR lv CS 'PAYROLL' OR lv CS 'PAYSLIP' OR lv CS 'BANK'
                    OR lv CS 'IDENTITY' OR lv CS 'CONTACT' OR lv CS 'ADDRESS' ).
  ENDMETHOD.


  METHOD scripting_no_perfil.
    " Leitura do parametro de perfil, sem mudar nada. Ligado (TRUE), qualquer usuario com a
    " autorizacao S_SCR pode automatizar o SAP GUI: a tela vira API para robo e para IA.
    DATA lv_scr  TYPE c LENGTH 60.
    DATA lv_por  TYPE c LENGTH 60.
    DATA lv_ro   TYPE c LENGTH 60.
    DATA lv_rec  TYPE c LENGTH 60.
    DATA lv_nome TYPE c LENGTH 60.
    lv_nome = 'sapgui/user_scripting'.
    CALL 'C_SAPGPARAM' ID 'NAME' FIELD lv_nome ID 'VALUE' FIELD lv_scr.
    lv_nome = 'sapgui/user_scripting_per_user'.
    CALL 'C_SAPGPARAM' ID 'NAME' FIELD lv_nome ID 'VALUE' FIELD lv_por.
    lv_nome = 'sapgui/user_scripting_set_readonly'.
    CALL 'C_SAPGPARAM' ID 'NAME' FIELD lv_nome ID 'VALUE' FIELD lv_ro.
    lv_nome = 'sapgui/user_scripting_disable_recording'.
    CALL 'C_SAPGPARAM' ID 'NAME' FIELD lv_nome ID 'VALUE' FIELD lv_rec.
    IF to_upper( condense( lv_scr ) ) = 'TRUE'.
      APPEND VALUE ty_achado( regra = 'L18' nome = 'SAP GUI scripting ligado no perfil do sistema'
                              gravidade = COND #( WHEN to_upper( condense( lv_por ) ) = 'TRUE' THEN 'MEDIA' ELSE 'ALTA' )
                              usuario = '(sistema)' ip = 'sapgui/user_scripting' eventos = 'PERFIL' qtd = 1
                              detalhe = |scripting: user_scripting={ condense( lv_scr ) } per_user={ condense( lv_por ) } | &&
                                        |set_readonly={ condense( lv_ro ) } disable_recording={ condense( lv_rec ) }; | &&
                                        |desligar ou restringir e pedido ao Basis (RZ11)| ) TO rt_achados.
    ENDIF.
  ENDMETHOD.


  METHOD comparar_com_a_base.
    " A linha de base do usuario: o que ele usou nos ultimos 30 dias, ANTES da janela (ZAIG_RX_PERFIL).
    " Item novo (funcao RFC, caminho HTTP, IP) de quem ja tem base = achado; volume muito acima da media = achado.
    " Lista de nomes ruins nunca fecha; o normal de cada usuario fecha.
    TYPES: BEGIN OF ty_us,
             usuario TYPE zaig_rx_perfil-usuario,
           END OF ty_us.
    TYPES: BEGIN OF ty_base,
             usuario TYPE zaig_rx_perfil-usuario,
             tipo    TYPE zaig_rx_perfil-tipo,
             item    TYPE zaig_rx_perfil-item,
           END OF ty_base.
    TYPES: BEGIN OF ty_horas,
             usuario TYPE zaig_rx_perfil-usuario,
             horas   TYPE i,
             passos  TYPE i,
           END OF ty_horas.
    DATA lt_us    TYPE SORTED TABLE OF ty_us WITH UNIQUE KEY usuario.
    DATA lt_base  TYPE HASHED TABLE OF ty_base WITH UNIQUE KEY usuario tipo item.
    DATA lt_horas TYPE HASHED TABLE OF ty_horas WITH UNIQUE KEY usuario.
    DATA lv_desde TYPE d.
    DATA ls_p     TYPE ty_perfil.
    DATA ls_a     TYPE ty_achado.
    DATA lv_hjan  TYPE i.

    LOOP AT it_perfil INTO ls_p WHERE tipo = 'T'.
      INSERT VALUE ty_us( usuario = ls_p-usuario ) INTO TABLE lt_us.
    ENDLOOP.
    IF lt_us IS INITIAL.
      RETURN.
    ENDIF.
    lv_desde = iv_de - c_dias_perfil.
    DATA lt_h_todos TYPE STANDARD TABLE OF ty_horas WITH EMPTY KEY.
    SELECT usuario, COUNT( * ) AS horas, SUM( qtd ) AS passos FROM zaig_rx_perfil
           WHERE tipo = 'T' AND dia >= @lv_desde
             AND ( dia < @iv_de OR ( dia = @iv_de AND hora < @iv_hora_de ) )
           GROUP BY usuario
           INTO CORRESPONDING FIELDS OF TABLE @lt_h_todos.
    DATA(lv_base_horas) = zcl_aig_catalogo=>par_i( iv_id = 'L17' iv_nome = 'BASE_HORAS' iv_padrao = c_base_horas ).
    LOOP AT lt_h_todos INTO DATA(ls_ht) WHERE horas >= lv_base_horas.
      IF line_exists( lt_us[ usuario = ls_ht-usuario ] ).
        INSERT ls_ht INTO TABLE lt_horas.
      ENDIF.
    ENDLOOP.
    IF lt_horas IS INITIAL.
      RETURN.
    ENDIF.
    DATA lt_b_lido TYPE STANDARD TABLE OF ty_base WITH EMPTY KEY.
    SELECT usuario, tipo, item FROM zaig_rx_perfil
           FOR ALL ENTRIES IN @lt_horas
           WHERE usuario = @lt_horas-usuario AND tipo <> 'T' AND dia >= @lv_desde
             AND ( dia < @iv_de OR ( dia = @iv_de AND hora < @iv_hora_de ) )
           INTO TABLE @lt_b_lido.
    LOOP AT lt_b_lido INTO DATA(ls_bl).
      INSERT ls_bl INTO TABLE lt_base.
    ENDLOOP.
    " As horas da janela, para comparar o volume com a media por hora
    lv_hjan = ( ( iv_ate - iv_de ) * 86400 + CONV i( iv_hora_ate ) - CONV i( iv_hora_de ) + 3599 ) DIV 3600.
    IF lv_hjan < 1.
      lv_hjan = 1.
    ENDIF.

    LOOP AT lt_horas INTO DATA(ls_h).
      CLEAR ls_a.
      " No detalhe, primeiro as funcoes RFC, depois os caminhos HTTP, depois os IPs (o campo tem 255)
      DO 3 TIMES.
        DATA(lv_tipo) = substring( val = 'FHI' off = sy-index - 1 len = 1 ).
        LOOP AT it_perfil INTO ls_p WHERE usuario = ls_h-usuario AND tipo = lv_tipo.
          IF line_exists( lt_base[ usuario = ls_p-usuario tipo = ls_p-tipo item = ls_p-item ] ).
            CONTINUE.
          ENDIF.
          IF ls_a-regra IS INITIAL.
            ls_a = VALUE #( regra = 'L17' nome = 'Uso novo para o usuario (fora da linha de base)' gravidade = 'MEDIA'
                            usuario = ls_p-usuario ip = ls_p-ip terminal = ls_p-ip eventos = 'STAT'
                            primeiro = ls_p-primeiro ultimo = ls_p-ultimo ).
          ENDIF.
          ls_a-qtd = ls_a-qtd + 1.
          IF ls_p-primeiro < ls_a-primeiro. ls_a-primeiro = ls_p-primeiro. ENDIF.
          IF ls_p-ultimo > ls_a-ultimo.     ls_a-ultimo = ls_p-ultimo.     ENDIF.
          IF strlen( ls_a-detalhe ) < 220.
            ls_a-detalhe = condense( |{ ls_a-detalhe } { ls_p-tipo }:{ ls_p-item }| ).
          ENDIF.
        ENDLOOP.
      ENDDO.
      IF ls_a-regra IS NOT INITIAL.
        ls_a-detalhe = |novo: { ls_a-detalhe }|.
        APPEND ls_a TO rt_achados.
      ENDIF.
      " Volume: os passos da janela contra a media por hora da base
      READ TABLE it_perfil INTO ls_p WITH TABLE KEY usuario = ls_h-usuario tipo = 'T' item = '(passos)'.
      IF sy-subrc = 0 AND ls_h-horas > 0.
        DATA(lv_media) = ls_h-passos / ls_h-horas.
        IF ls_p-qtd >= zcl_aig_catalogo=>par_i( iv_id = 'L17' iv_nome = 'MINIMO' iv_padrao = c_volume_minimo )
           AND ls_p-qtd > zcl_aig_catalogo=>par_i( iv_id = 'L17' iv_nome = 'FATOR' iv_padrao = c_volume_fator ) * nmax( val1 = 1 val2 = lv_media ) * lv_hjan.
          APPEND VALUE ty_achado( regra = 'L17' nome = 'Volume muito acima do normal do usuario' gravidade = 'ALTA'
                                  usuario = ls_h-usuario ip = '(volume)' terminal = ls_p-ip eventos = 'STAT'
                                  qtd = ls_p-qtd primeiro = ls_p-primeiro ultimo = ls_p-ultimo
                                  detalhe = |volume: { ls_p-qtd } passos em { lv_hjan } h; media { lv_media } por hora em { ls_h-horas } h de base| )
                 TO rt_achados.
        ENDIF.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.



  METHOD dossie.
    " A lupa sem mudar configuracao: tudo o que o S/4 ja registrou sobre um usuario na janela.
    " O dossie e dado pessoal: so quem pode ler o Security Audit Log (SM20)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      CLEAR et_linhas.
      ev_filtro_sal = 'Sem autorizacao para o dossie: precisa de S_ADMI_FCD = AUDD (a mesma da SM20)'.
      RETURN.
    ENDIF.
    DATA lt_log    TYPE rsau_t_result.
    DATA lt_arq    TYPE rsau_t_file_info.
    DATA lt_ret    TYPE bapiret2_t.
    DATA ls_l      TYPE rsau_s_result.
    DATA lt_r_user TYPE susr_t_range_4_xubname.
    DATA lv_agora  TYPE timestamp.
    DATA lv_local  TYPE timestamp.
    DATA lv_dif    TYPE tzntstmpl.
    DATA lv_ts_de  TYPE timestamp.
    DATA lv_ts_ate TYPE timestamp.
    DATA lv_ts_ler TYPE timestamp.
    DATA lv_ts_m   TYPE timestamp.
    DATA lv_d0     TYPE d.
    DATA lv_t0     TYPE t.
    DATA lv_d1     TYPE d.
    DATA lv_t1     TYPE t.
    DATA lv_dl     TYPE d.
    DATA lv_tl     TYPE t.
    DATA lv_ini_c  TYPE c LENGTH 14.
    DATA lv_dq     TYPE d.
    DATA lv_tq     TYPE t.
    DATA lt_main   TYPE swnc_t_mainrec.
    DATA lt_rfcs   TYPE swnc_t_subrfcs.
    DATA lt_http   TYPE swnc_t_subhttps.
    DATA lt_idx    TYPE swnc_t_statindex.
    DATA ls_m      TYPE swncmainrec.
    DATA ls_i      TYPE swncstatindex.
    DATA ls_r      TYPE swncsubrfcs.
    DATA ls_h      TYPE swncsubhttps.
    DATA lv_n      TYPE i.
    DATA lv_b      TYPE i.
    DATA lv_e      TYPE i.

    CLEAR et_linhas.
    " 1. O SAL: todos os eventos do usuario, sem filtro de evento
    APPEND VALUE #( sign = 'I' option = 'EQ' low = iv_usuario ) TO lt_r_user.
    ler_sal( EXPORTING iv_de = iv_de iv_ate = iv_ate iv_hora_de = iv_hora_de iv_hora_ate = iv_hora_ate
                       it_r_user = lt_r_user
             IMPORTING et_log = lt_log et_arquivos = lt_arq et_retorno = lt_ret ).
    LOOP AT lt_log INTO ls_l.
      APPEND VALUE ty_linha_dossie( quando = |{ ls_l-sal_date }{ ls_l-sal_time }| fonte = 'SAL'
                                    ip = ls_l-term_ipv6
                                    o_que = |{ ls_l-msg } { ls_l-slgtc } { ls_l-slgrepna } { ls_l-param1 } { ls_l-param2 }| )
             TO et_linhas.
    ENDLOOP.

    " 2. A estatistica: cada passo do usuario, com os caminhos HTTP e as funcoes RFC
    GET TIME STAMP FIELD lv_agora.
    CONVERT DATE sy-datum TIME sy-uzeit INTO TIME STAMP lv_local TIME ZONE 'UTC'.
    lv_dif = cl_abap_tstmp=>subtract( tstmp1 = lv_agora tstmp2 = lv_local ).
    CONVERT DATE iv_de TIME iv_hora_de INTO TIME STAMP lv_ts_de TIME ZONE 'UTC'.
    CONVERT DATE iv_ate TIME iv_hora_ate INTO TIME STAMP lv_ts_ate TIME ZONE 'UTC'.
    lv_ts_de  = cl_abap_tstmp=>add( tstmp = lv_ts_de  secs = lv_dif ).
    lv_ts_ate = cl_abap_tstmp=>add( tstmp = lv_ts_ate secs = lv_dif ).
    CONVERT TIME STAMP lv_ts_de  TIME ZONE 'UTC' INTO DATE lv_d0 TIME lv_t0.
    CONVERT TIME STAMP lv_ts_ate TIME ZONE 'UTC' INTO DATE lv_d1 TIME lv_t1.
    lv_ts_ler = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts_de secs = 21600 ).
    CONVERT TIME STAMP lv_ts_ler TIME ZONE 'UTC' INTO DATE lv_dl TIME lv_tl.
    lv_ini_c = |{ lv_d0 }{ lv_t0 }|.
    CALL FUNCTION 'SWNC_STATREC_READ'
      EXPORTING
        read_timezone       = 'UTC'
        read_start_date     = lv_dl
        read_start_time     = lv_tl
        read_end_date       = lv_d1
        read_end_time       = lv_t1
      IMPORTING
        normal_records      = lt_main
        rfc_server_records  = lt_rfcs
        http_server_records = lt_http
        subrecord_index     = lt_idx
      EXCEPTIONS
        OTHERS              = 1.
    IF sy-subrc = 0.
      SORT lt_idx BY recordno.
      LOOP AT lt_main INTO ls_m.
        lv_n = sy-tabix.
        IF ls_m-account <> iv_usuario OR |{ ls_m-startdate }{ ls_m-starttime }| < lv_ini_c.
          CONTINUE.
        ENDIF.
        CONVERT DATE ls_m-startdate TIME ls_m-starttime INTO TIME STAMP lv_ts_m TIME ZONE 'UTC'.
        lv_ts_m = cl_abap_tstmp=>subtractsecs( tstmp = lv_ts_m secs = lv_dif ).
        CONVERT TIME STAMP lv_ts_m TIME ZONE 'UTC' INTO DATE lv_dq TIME lv_tq.
        APPEND VALUE ty_linha_dossie( quando = |{ lv_dq }{ lv_tq }| fonte = 'STAT' ip = ls_m-terminalid
                                      o_que = |passo { ls_m-report } { ls_m-tcode } tipo { ls_m-tasktype } gui { ls_m-guicnt }| ) TO et_linhas.
        READ TABLE lt_idx INTO ls_i WITH KEY recordno = lv_n BINARY SEARCH.
        IF sy-subrc <> 0.
          CONTINUE.
        ENDIF.
        lv_b = ls_i-htp_srv_b.
        lv_e = ls_i-htp_srv_e.
        IF lv_b > 0 AND lv_e >= lv_b.
          LOOP AT lt_http INTO ls_h FROM lv_b TO lv_e.
            APPEND VALUE ty_linha_dossie( quando = |{ lv_dq }{ lv_tq }| fonte = 'HTTP' ip = ls_m-terminalid
                                          o_que = ls_h-path ) TO et_linhas.
          ENDLOOP.
        ENDIF.
        lv_b = ls_i-rfc_serv_b.
        lv_e = ls_i-rfc_serv_e.
        IF lv_b > 0 AND lv_e >= lv_b.
          LOOP AT lt_rfcs INTO ls_r FROM lv_b TO lv_e.
            APPEND VALUE ty_linha_dossie( quando = |{ lv_dq }{ lv_tq }| fonte = 'RFC' ip = ls_m-terminalid
                                          o_que = |funcao { ls_r-function_name }| ) TO et_linhas.
          ENDLOOP.
        ENDIF.
      ENDLOOP.
    ENDIF.
    SORT et_linhas BY quando fonte.

    " 3. O pedido ao Basis: o filtro do SAL so para este usuario
    ev_filtro_sal = pedido_do_filtro( iv_usuario ).
  ENDMETHOD.

  METHOD pedido_do_filtro.
    rv_pedido = |SM19/RSAU_CONFIG: filtro novo, mandante { sy-mandt }, usuario { iv_usuario }, | &&
                |todas as classes de evento, todas as severidades; prazo de 7 dias; depois desligar.|.
  ENDMETHOD.


  METHOD executar.
    DATA lv_d     TYPE d.
    DATA lv_h     TYPE t.
    DATA lv_hfim  TYPE t.
    DATA lt_parte TYPE rsau_t_result.
    DATA lt_tudo  TYPE rsau_t_result.
    DATA lt_arq   TYPE rsau_t_file_info.
    DATA lt_ret   TYPE bapiret2_t.
    DATA lt_r_msg TYPE rsau_sel_opt_t_evts.

    CLEAR: et_achados, ev_eventos, et_retorno.
    " Quem ve o Raio-X precisa da mesma autorizacao de quem le o Security Audit Log (SM20)
    AUTHORITY-CHECK OBJECT 'S_ADMI_FCD' ID 'S_ADMI_FCD' FIELD 'AUDD'.
    IF sy-subrc <> 0.
      APPEND VALUE ty_achado( regra = 'L00' nome = 'Sem autorizacao para ver o Raio-X' gravidade = 'AVISO'
                              usuario = sy-uname
                              detalhe = 'Precisa de S_ADMI_FCD = AUDD, a mesma autorizacao da SM20' ) TO et_achados.
      RETURN.
    ENDIF.
    lt_r_msg = eventos_das_regras( ).
    lv_d = iv_de.
    lv_h = iv_hora_de.
    DO 2000 TIMES.
      IF lv_d > iv_ate OR ( lv_d = iv_ate AND lv_h > iv_hora_ate ).
        EXIT.
      ENDIF.
      lv_hfim = lv_h + 3599.
      IF lv_hfim < lv_h.
        lv_hfim = '235959'.
      ENDIF.
      IF lv_d = iv_ate AND lv_hfim > iv_hora_ate.
        lv_hfim = iv_hora_ate.
      ENDIF.
      ler_sal( EXPORTING iv_de = lv_d iv_ate = lv_d iv_hora_de = lv_h iv_hora_ate = lv_hfim
                         it_r_user = it_r_user it_r_msg = lt_r_msg
               IMPORTING et_log = lt_parte et_arquivos = lt_arq et_retorno = lt_ret ).
      APPEND LINES OF lt_parte TO lt_tudo.
      LOOP AT lt_ret INTO DATA(ls_ret) WHERE type = 'E' OR type = 'A'.
        APPEND ls_ret TO et_retorno.
      ENDLOOP.
      IF lv_hfim = '235959'.
        lv_d = lv_d + 1.
        lv_h = '000000'.
      ELSE.
        lv_h = lv_hfim + 1.
      ENDIF.
    ENDDO.
    ev_eventos = lines( lt_tudo ).
    et_achados = analisar( lt_tudo ).
    DATA lv_regs TYPE i.
    DATA lt_stat TYPE ty_t_achados.
    analisar_estatistica( EXPORTING iv_de = iv_de iv_hora_de = iv_hora_de
                                    iv_ate = iv_ate iv_hora_ate = iv_hora_ate
                                    it_r_user = it_r_user
                          IMPORTING ev_registros = lv_regs et_achados = lt_stat et_perfil = et_perfil ).
    APPEND LINES OF lt_stat TO et_achados.
    " L17: o perfil da janela contra a linha de base de cada usuario
    APPEND LINES OF comparar_com_a_base( it_perfil = et_perfil iv_de = iv_de iv_hora_de = iv_hora_de
                                         iv_ate = iv_ate iv_hora_ate = iv_hora_ate ) TO et_achados.
    " L18: o scripting do SAP GUI no perfil do sistema (configuracao, vale para todos)
    APPEND LINES OF scripting_no_perfil( ) TO et_achados.
    IF lv_regs > 0.
      ev_eventos = ev_eventos + lv_regs.
    ELSE.
      " L00: sem estatistica o Raio-X fica cego para o ADT e o RFC; dizer, nunca mostrar "nenhum achado"
      APPEND VALUE ty_achado( regra = 'L00' nome = 'Fonte cega: a estatistica de workload veio vazia' gravidade = 'CRITICA'
                              usuario = '(todos)' eventos = 'STAT'
                              detalhe = 'L10, L11, L13, L14 e L15 nao foram avaliadas nesta janela' ) TO et_achados.
    ENDIF.
    IF et_retorno IS NOT INITIAL.
      READ TABLE et_retorno INTO DATA(ls_r0) INDEX 1.
      APPEND VALUE ty_achado( regra = 'L00' nome = 'Fonte cega: o Security Audit Log nao foi lido' gravidade = 'CRITICA'
                              usuario = '(todos)' eventos = 'SAL' qtd = lines( et_retorno )
                              detalhe = ls_r0-message ) TO et_achados.
    ENDIF.
    " O interruptor do catalogo unico (ZAIG_RG_EST): a regra desligada no app Regras nao vira achado
    LOOP AT et_achados INTO DATA(ls_ach).
      IF zcl_aig_catalogo=>ligada( ls_ach-regra ) = abap_false.
        DELETE et_achados.
      ENDIF.
    ENDLOOP.
    SORT et_achados BY gravidade regra usuario.
  ENDMETHOD.

ENDCLASS.
